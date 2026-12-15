#!/usr/bin/env python3
"""anim_ingest.py - turn an AI animator's output into game-ready frames for Contrary Garden.

Takes whatever the tool gives back:
  * a video (mp4/webm/mov) on a flat background (green, cyan, white...)  -> keyed
  * an animated GIF / WebP                                               -> keyed if no alpha
  * a sprite sheet PNG (--grid COLSxROWS)                                -> alpha kept
  * a folder of PNG frames                                               -> alpha kept

and writes, next to --out:
  <name>.png        horizontal strip, transparent, every frame the same size
  <name>.json       {frames, fps, w, h, pivot:[x,y], loop}  (pivot = feet, bottom centre)
  <name>_check.gif  preview on the battle-field dark colour, for a quick look

Rules it follows (studio art rules):
  * defringe: edge pixels take the colour of the nearest solid interior pixel
    (the build saw a cyan fringe on keyed art, 14 Dec)
  * the camera stays fixed: all frames are cropped by ONE shared box, so jumps
    and lunges keep their travel; the pivot is the feet of the FIRST frame
  * --loop finds the later frame most like frame 0 and cuts there (clean idles)

Usage:
  python3 -I anim_ingest.py IN --out DIR --name thistle_idle --height 384 --fps 12 [--loop]
          [--grid 4x2] [--key auto|#00b140|none] [--tol 60] [--start 0 --end 9]
Needs: Pillow, numpy, ffmpeg on PATH (videos only).
"""
import argparse, glob, json, os, subprocess, sys, tempfile
import numpy as np
from PIL import Image, ImageFilter, ImageSequence

FIELD_BG = (34, 28, 40)


def load_frames(src, grid, fps):
    ext = os.path.splitext(src)[1].lower()
    if os.path.isdir(src):
        return [Image.open(f).convert("RGBA") for f in sorted(glob.glob(os.path.join(src, "*.png")))], None
    if ext in (".mp4", ".webm", ".mov", ".mkv"):
        tmp = tempfile.mkdtemp()
        subprocess.run(["ffmpeg", "-v", "error", "-i", src, "-vf", f"fps={fps}", os.path.join(tmp, "f%04d.png")], check=True)
        return [Image.open(f).convert("RGBA") for f in sorted(glob.glob(os.path.join(tmp, "*.png")))], fps
    im = Image.open(src)
    if grid:
        c, r = [int(v) for v in grid.lower().split("x")]
        im = im.convert("RGBA")
        w, h = im.width // c, im.height // r
        out = [im.crop((x * w, y * h, x * w + w, y * h + h)) for y in range(r) for x in range(c)]
        return [f for f in out if f.getbbox()], None
    frames = [f.convert("RGBA") for f in ImageSequence.Iterator(im)]
    d = im.info.get("duration")
    return frames, (round(1000.0 / d) if d else None)


def bg_colour(fr):
    a = np.asarray(fr.convert("RGB")).astype(np.int32)
    k = 6
    corners = np.concatenate([a[:k, :k].reshape(-1, 3), a[:k, -k:].reshape(-1, 3), a[-k:, :k].reshape(-1, 3), a[-k:, -k:].reshape(-1, 3)])
    return np.median(corners, axis=0)


def key(fr, col, tol):
    a = np.asarray(fr).astype(np.float32)
    if a[..., 3].min() < 250:  # already has alpha
        return fr
    rgb = a[..., :3]
    d = np.sqrt(((rgb - col) ** 2).sum(-1))
    alpha = np.clip((d - tol * 0.55) / (tol * 0.45), 0, 1)  # soft ramp
    # despill: pull the key colour's dominant channel down on semi-edges
    dom = int(np.argmax(col))
    others = [i for i in range(3) if i != dom]
    cap = np.maximum(rgb[..., others[0]], rgb[..., others[1]])
    spill = (alpha < 1) | (d < tol * 2.2)
    rgb[..., dom] = np.where(spill, np.minimum(rgb[..., dom], cap + 8), rgb[..., dom])
    out = np.dstack([rgb, alpha * 255]).clip(0, 255).astype(np.uint8)
    # drop specks: keep alpha only where a small blur still sees body
    im = Image.fromarray(out, "RGBA")
    return im


def defringe(fr, rounds=2):
    a = np.asarray(fr).astype(np.float32)
    rgb, al = a[..., :3], a[..., 3]
    solid = al > 235
    for _ in range(rounds):
        edge = (al > 8) & ~solid
        if not edge.any():
            break
        acc = np.zeros_like(rgb)
        n = np.zeros(al.shape, np.float32)
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                if dx == 0 and dy == 0:
                    continue
                s = np.roll(np.roll(solid, dy, 0), dx, 1)
                c = np.roll(np.roll(rgb, dy, 0), dx, 1)
                acc += c * s[..., None]
                n += s
        fix = edge & (n > 0)
        rgb[fix] = acc[fix] / n[fix][:, None]
        solid = solid | fix
    return Image.fromarray(np.dstack([rgb, al]).clip(0, 255).astype(np.uint8), "RGBA")


def clean_specks(fr):
    al = fr.getchannel("A")
    body = al.filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MinFilter(9))
    grown = body.filter(ImageFilter.MaxFilter(11))
    m = np.minimum(np.asarray(al), np.asarray(grown))
    out = fr.copy()
    out.putalpha(Image.fromarray(m))
    return out


def loop_cut(frames):
    if len(frames) < 6:
        return frames
    small = [np.asarray(f.resize((64, 64))).astype(np.float32) for f in frames]
    errs = [(np.abs(small[i] - small[0]).mean(), i) for i in range(len(frames) // 2, len(frames))]
    _, best = min(errs)
    return frames[:best]  # frame `best` looks like 0, so stop just before it


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("src")
    ap.add_argument("--out", required=True)
    ap.add_argument("--name", required=True)
    ap.add_argument("--height", type=int, default=384)
    ap.add_argument("--fps", type=int, default=12)
    ap.add_argument("--grid")
    ap.add_argument("--key", default="auto")
    ap.add_argument("--tol", type=float, default=60)
    ap.add_argument("--loop", action="store_true")
    ap.add_argument("--start", type=int, default=0)
    ap.add_argument("--end", type=int)
    a = ap.parse_args()

    frames, src_fps = load_frames(a.src, a.grid, a.fps)
    frames = frames[a.start:a.end]
    if not frames:
        sys.exit("no frames")
    if a.key != "none":
        col = bg_colour(frames[0]) if a.key == "auto" else np.array([int(a.key[i:i + 2], 16) for i in (1, 3, 5)], np.float32)
        frames = [clean_specks(key(f, col, a.tol)) for f in frames]
    frames = [defringe(f) for f in frames]
    if a.loop:
        frames = loop_cut(frames)
    # one shared crop box keeps the camera fixed
    boxes = [f.getchannel("A").point(lambda v: 255 if v > 16 else 0).getbbox() for f in frames]
    boxes = [b for b in boxes if b]
    box = (min(b[0] for b in boxes), min(b[1] for b in boxes), max(b[2] for b in boxes), max(b[3] for b in boxes))
    pad = 4
    box = (max(0, box[0] - pad), max(0, box[1] - pad), min(frames[0].width, box[2] + pad), min(frames[0].height, box[3] + pad))
    frames = [f.crop(box) for f in frames]
    s = a.height / frames[0].height
    w = max(1, round(frames[0].width * s))
    frames = [f.resize((w, a.height), Image.LANCZOS) for f in frames]
    # pivot = feet of frame 0: bottom row of body, centre of its opaque pixels there
    al = np.asarray(frames[0].getchannel("A"))
    rows = np.where((al > 128).any(1))[0]
    foot_y = int(rows.max())
    band = al[max(0, foot_y - 12):foot_y + 1] > 128
    xs = np.where(band.any(0))[0]
    pivot = [int((xs.min() + xs.max()) / 2), foot_y]

    os.makedirs(a.out, exist_ok=True)
    strip = Image.new("RGBA", (w * len(frames), a.height))
    for i, f in enumerate(frames):
        strip.alpha_composite(f, (i * w, 0))
    strip.save(os.path.join(a.out, a.name + ".png"), optimize=True)
    meta = {"frames": len(frames), "fps": a.fps, "w": w, "h": a.height, "pivot": pivot, "loop": bool(a.loop), "source": os.path.basename(a.src)}
    json.dump(meta, open(os.path.join(a.out, a.name + ".json"), "w"), indent=1)
    prev = []
    for f in frames:
        c = Image.new("RGBA", f.size, FIELD_BG + (255,))
        c.alpha_composite(f)
        prev.append(c.convert("RGB"))
    prev[0].save(os.path.join(a.out, a.name + "_check.gif"), save_all=True, append_images=prev[1:], duration=int(1000 / a.fps), loop=0)
    print(json.dumps(meta))


if __name__ == "__main__":
    main()
