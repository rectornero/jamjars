#!/usr/bin/env python3
"""Shrink Contrary Garden art in the export without touching the source files.

Godot never packs the source PNG or JPG into the APK, exe or web build: it packs
the imported .ctex, built from the settings in each <image>.import file. So the
originals stay in the repo at full size and quality, and this script only
changes how they are imported:

  * process/size_limit = LIMIT for any image whose long side is larger
    (default 1280, the long side of the 720x1280 canvas);
  * compress/mode = 1 (lossy WebP, alpha kept) at QUALITY for large art that is
    still lossless only because it had no committed .import (Godot's default);
  * compress/lossy_quality = QUALITY for art already lossy (default 0.75; the
    project used 0.82 before 14 Dec, pass --quality 0.82 to keep that).

Left alone: explicit lossless choices (compress/mode=0 in a committed .import),
VRAM-compressed textures, and the icon, font, ui and tile folders.

New .import files are written with only [remap] importer/type and [params];
Godot fills the rest (uid, dest path) on the next import and keeps these params.
They are gitignored here, so commit them with `git add -f`.

Usage (from games/contrary-garden):
  python3 tools/shrink_art.py                 # plan only
  python3 tools/shrink_art.py --estimate      # plan + Pillow WebP size estimate
  python3 tools/shrink_art.py --write         # write the .import files
  options: --limit 1280 --quality 0.75 --min-kb 64
"""
import argparse
import os
import sys
from concurrent.futures import ProcessPoolExecutor
from io import BytesIO

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SKIP_DIRS = ("assets/icon", "assets/fonts", "assets/ui", "assets/tiles_painted")
EXTS = (".png", ".jpg", ".jpeg", ".webp")
# Full-screen paintings (Quiet Plot reveals, card art, ultimates): Nero 14 Dec 22:59 "blurry are
# the full arts in the Quiet Plot". A phone draws these at 1.5-2x the 720 canvas, so they keep
# their full size (cap 2048) and a higher lossy quality.
import fnmatch
FULL_ART = ("assets/quiet/tiers/*_cg.*", "assets/quiet/tiers/*_t[345].png", "assets/merch/cards/*.jpg",
            "assets/quiet/fusions/*.png", "assets/battle/ult/*.jpg", "assets/quiet/tiers/*_hd.*")
FULL_LIMIT = 2048
FULL_Q = 0.9


def is_full_art(rel):
    return any(fnmatch.fnmatch(rel, g) for g in FULL_ART)


def read_params(imp_path):
    params = {}
    if not os.path.exists(imp_path):
        return None
    section = None
    with open(imp_path, encoding="utf-8") as f:
        for line in f:
            s = line.strip()
            if s.startswith("["):
                section = s
            elif section == "[params]" and "=" in s:
                k, v = s.split("=", 1)
                params[k] = v
    return params


def set_params(imp_path, new):
    """Patch [params] keys in place, or write a minimal .import file."""
    if not os.path.exists(imp_path):
        lines = ['[remap]\n', '\n', 'importer="texture"\n',
                 'type="CompressedTexture2D"\n', '\n', '[params]\n', '\n']
        lines += ["%s=%s\n" % (k, v) for k, v in new.items()]
        with open(imp_path, "w", encoding="utf-8") as f:
            f.writelines(lines)
        return
    with open(imp_path, encoding="utf-8") as f:
        lines = f.readlines()
    done = set()
    section = None
    for i, line in enumerate(lines):
        s = line.strip()
        if s.startswith("["):
            section = s
        elif section == "[params]" and "=" in s:
            k = s.split("=", 1)[0]
            if k in new:
                lines[i] = "%s=%s\n" % (k, new[k])
                done.add(k)
    missing = [k for k in new if k not in done]
    if missing:
        if not lines[-1].endswith("\n"):
            lines[-1] += "\n"
        lines += ["%s=%s\n" % (k, new[k]) for k in missing]
    with open(imp_path, "w", encoding="utf-8") as f:
        f.writelines(lines)


def plan(limit, quality, min_kb):
    out = []
    for root, dirs, files in os.walk(os.path.join(ROOT, "assets")):
        rel_root = os.path.relpath(root, ROOT).replace(os.sep, "/")
        if rel_root.startswith(SKIP_DIRS):
            continue
        for name in sorted(files):
            if not name.lower().endswith(EXTS):
                continue
            path = os.path.join(root, name)
            rel = os.path.relpath(path, ROOT).replace(os.sep, "/")
            size = os.path.getsize(path)
            with Image.open(path) as im:
                w, h = im.size
            params = read_params(path + ".import")
            limit_in, quality_in = limit, quality
            if is_full_art(rel):
                limit, quality = FULL_LIMIT, FULL_Q
            mode = None if params is None else params.get("compress/mode", "0")
            new = {}
            if mode == "1":
                if max(w, h) > limit:
                    new["process/size_limit"] = str(limit)
                elif is_full_art(rel) and params.get("process/size_limit", "0") not in ("0", str(FULL_LIMIT)):
                    new["process/size_limit"] = "0"
                if params.get("compress/lossy_quality") != str(quality):
                    new["compress/lossy_quality"] = str(quality)
            elif mode is None and size >= min_kb * 1024 and max(w, h) >= 256:
                new = {"compress/mode": "1", "compress/lossy_quality": str(quality),
                       "mipmaps/generate": "false"}
                if max(w, h) > limit:
                    new["process/size_limit"] = str(limit)
            limit, quality = limit_in, quality_in
            if new:
                out.append({"rel": rel, "path": path, "bytes": size, "w": w, "h": h,
                            "old_mode": mode, "old_q": (params or {}).get("compress/lossy_quality"),
                            "new": new})
    return out


def _webp_bytes(path, limit, quality, lossless):
    with Image.open(path) as im:
        im.load()
        has_alpha = im.mode in ("RGBA", "LA", "PA") or "transparency" in im.info
        im = im.convert("RGBA" if has_alpha else "RGB")
        if has_alpha and im.getchannel("A").getextrema()[0] == 255:
            im = im.convert("RGB")  # Godot drops an all-opaque alpha too
        if limit and max(im.size) > limit:
            s = limit / max(im.size)
            im = im.resize((max(1, round(im.width * s)), max(1, round(im.height * s))),
                           Image.LANCZOS)
        buf = BytesIO()
        if lossless:
            im.save(buf, "WEBP", lossless=True, quality=0, method=0)
        else:
            im.save(buf, "WEBP", quality=int(round(quality * 100)), method=4)
        return buf.tell()


def _estimate(item):
    old_lossless = item["old_mode"] != "1"
    old_q = float(item["old_q"] or 0.82)
    before = _webp_bytes(item["path"], 0, old_q, old_lossless)
    new = item["new"]
    lim = int(new.get("process/size_limit", 0))
    q = float(new.get("compress/lossy_quality", old_q))
    after = _webp_bytes(item["path"], lim, q, False)
    return item["rel"], before, after


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--limit", type=int, default=1280)
    ap.add_argument("--quality", type=float, default=0.75)
    ap.add_argument("--min-kb", type=int, default=64)
    ap.add_argument("--write", action="store_true")
    ap.add_argument("--estimate", action="store_true")
    ap.add_argument("--report", default="")
    a = ap.parse_args()

    items = plan(a.limit, a.quality, a.min_kb)
    capped = sum(1 for i in items if "process/size_limit" in i["new"])
    to_lossy = sum(1 for i in items if i["old_mode"] is None)
    print("images changed: %d (size cap %d px: %d, new lossy: %d)" %
          (len(items), a.limit, capped, to_lossy))

    lines = []
    if a.estimate:
        with ProcessPoolExecutor() as ex:
            res = list(ex.map(_estimate, items, chunksize=4))
        tb = sum(r[1] for r in res)
        ta = sum(r[2] for r in res)
        print("estimated texture bytes for these images: before %.1f MB, after %.1f MB, saved %.1f MB (%.0f%%)"
              % (tb / 1e6, ta / 1e6, (tb - ta) / 1e6, 100 * (tb - ta) / max(tb, 1)))
        for rel, b, af in sorted(res, key=lambda r: r[1] - r[2], reverse=True):
            lines.append("%s\t%d\t%d" % (rel, b, af))

    if a.report:
        with open(a.report, "w", encoding="utf-8") as f:
            f.write("image\tbefore_bytes\tafter_bytes\n" if lines else "image\tchanges\n")
            if lines:
                f.write("\n".join(lines) + "\n")
            else:
                for i in items:
                    f.write("%s\t%s\n" % (i["rel"], i["new"]))

    if a.write:
        for i in items:
            set_params(i["path"] + ".import", i["new"])
        print("wrote %d .import files" % len(items))
    return 0


if __name__ == "__main__":
    sys.exit(main())
