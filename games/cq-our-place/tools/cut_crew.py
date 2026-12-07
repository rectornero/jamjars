#!/usr/bin/env python3
"""Cut the Starchasers crew sheets (3 poses on a dark field) into transparent pose PNGs,
make round face busts, and resize the room backgrounds. No AI: only crops, keys and resizes.

  python tools/cut_crew.py <src_dir> <game_dir>
src_dir holds crew/<id>.png|webp, face/<id>.png|webp and bg/<room>.webp, copied from the
Starchasers showcase and style board artifacts (see LICENSES.md, OP-001..003).
"""
import sys
from collections import deque
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

POSES = ["neutral", "happy", "shy"]
CREW = ["nero", "laura", "charlotte", "aria", "zephir", "lucene", "mara", "matilda"]
ROOMS = {"hold.png": "ourplace", "galley.png": "galley", "bridge.png": "bridge", "engine.png": "engine",
         "beach_night.png": "beach", "dimwick_dusk.jpg": "dimwick"}


def key_out(im: Image.Image, tol: int = 22) -> Image.Image:
    """Flood-fill the dark field from the border; only pixels joined to the edge go clear."""
    im = im.convert("RGBA")
    w, h = im.size
    px = im.load()
    bg = [px[2, 2][:3], px[w - 3, 2][:3], px[2, h - 3][:3], px[w - 3, h - 3][:3]]
    ref = tuple(sum(c[i] for c in bg) // 4 for i in range(3))

    def near(p):
        return (abs(p[0] - ref[0]) + abs(p[1] - ref[1]) + abs(p[2] - ref[2]) <= tol * 2
                and p[2] - p[0] >= (ref[2] - ref[0]) * 0.5 and max(p[:3]) < 52)

    seen = bytearray(w * h)
    q = deque()
    for x in range(w):
        q.append((x, 0)); q.append((x, h - 1))
    for y in range(h):
        q.append((0, y)); q.append((w - 1, y))
    while q:
        x, y = q.popleft()
        i = y * w + x
        if seen[i]:
            continue
        seen[i] = 1
        if not near(px[x, y]):
            continue
        px[x, y] = (0, 0, 0, 0)
        if x > 0: q.append((x - 1, y))
        if x < w - 1: q.append((x + 1, y))
        if y > 0: q.append((x, y - 1))
        if y < h - 1: q.append((x, y + 1))
    # second pass: pockets of the field enclosed by the figure (between a hammer and a leg)
    for y in range(h):
        for x in range(w):
            p = px[x, y]
            if p[3] and abs(p[0] - ref[0]) + abs(p[1] - ref[1]) + abs(p[2] - ref[2]) <= 9:
                px[x, y] = (0, 0, 0, 0)
    # soften the cut edge by one pixel
    a = im.getchannel("A").filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.8))
    a = Image.composite(a, im.getchannel("A"), im.getchannel("A"))
    im.putalpha(a)
    return im


def cut_sheet(path: Path, out: Path, cid: str):
    im = Image.open(path).convert("RGB")
    w, h = im.size
    third = w // 3
    for i, pose in enumerate(POSES):
        part = im.crop((max(0, i * third - 40), 0, min(w, (i + 1) * third + 40), h))
        k = key_out(part)
        bbox = k.getchannel("A").point(lambda v: 255 if v > 40 else 0).getbbox()
        k = k.crop(bbox)
        # normalise height so every crew member stands about the same size on screen
        target = 620
        s = target / k.height
        k = k.resize((max(1, int(k.width * s)), target), Image.LANCZOS)
        k.save(out / f"{cid}_{pose}.png")


def bust(path: Path, out: Path, cid: str, size: int = 160):
    im = Image.open(path).convert("RGBA").resize((size, size), Image.LANCZOS)
    mask = Image.new("L", (size * 4, size * 4), 0)
    ImageDraw.Draw(mask).ellipse((8, 8, size * 4 - 8, size * 4 - 8), fill=255)
    mask = mask.resize((size, size), Image.LANCZOS)
    res = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    res.paste(im, (0, 0), mask)
    ring = Image.new("RGBA", (size * 4, size * 4), (0, 0, 0, 0))
    ImageDraw.Draw(ring).ellipse((6, 6, size * 4 - 6, size * 4 - 6), outline=(226, 167, 46, 255), width=14)
    res.alpha_composite(ring.resize((size, size), Image.LANCZOS))
    res.save(out / f"{cid}.png")


def main(src: Path, game: Path):
    for cid in CREW:
        sheet = src / "crew" / f"{cid}.png"
        if not sheet.exists():
            sheet = src / "crew" / f"{cid}.webp"
        cut_sheet(sheet, game / "assets" / "crew", cid)
        f = src / "face" / f"{cid}.png"
        if not f.exists():
            f = src / "face" / f"{cid}.webp"
        bust(f, game / "assets" / "faces", cid)
        print("crew", cid)
    for src_name, room in ROOMS.items():
        im = Image.open(src / "bg" / src_name).convert("RGB")
        im = im.resize((1280, int(1280 * im.height / im.width)), Image.LANCZOS)
        if im.height < 720:
            im = im.resize((int(im.width * 720 / im.height), 720), Image.LANCZOS)
        x = (im.width - 1280) // 2
        y = (im.height - 720) // 2
        im.crop((x, y, x + 1280, y + 720)).save(game / "assets" / "rooms" / f"{room}.jpg", quality=90)
        print("room", room)


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
