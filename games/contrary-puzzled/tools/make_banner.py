"""Pixel banner for the Wardrobe gacha (code-drawn, studio-owned). Reads sprites from scripts/pix.gd.
Run: python3 tools/make_banner.py  -> assets/ui/wardrobe_banner.png (1920x800, 4x pixels)"""
import re, os
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, "..", "scripts", "pix.gd")).read()
PAL = dict(re.findall(r'"(\w)": "([0-9a-f]{6})"', src.split("const HERO")[0]))
def grid(name):
    m = re.search(r'const %s := \[(.*?)\]' % name, src, re.S)
    return re.findall(r'"([^"]{16})"', m.group(1))
def small(name):
    m = re.search(r'"%s": \[(.*?)\]' % name, src, re.S)
    return re.findall(r'"([^"]{16})"', m.group(1))
def col(h): return tuple(int(h[i:i+2], 16) for i in (0, 2, 4)) + (255,)
W, H = 480, 200
im = Image.new("RGBA", (W, H), col("e9dcf2"))
d = ImageDraw.Draw(im)
for y in range(H):  # sky to peach
    t = y / H
    c = tuple(int(a + (b - a) * t) for a, b in zip(col("e9dcf2")[:3], col("f7e3d7")[:3]))
    d.line([(0, y), (W, y)], fill=c + (255,))
d.rectangle([0, 160, W, H], fill=col("e2d2ee"))
for x in range(0, W, 12): d.line([(x, 160), (x, H)], fill=col("d3c0e3"))
# stall
d.rectangle([110, 40, 370, 160], fill=col("8a5a44"), outline=col("1d1024"))
d.rectangle([118, 48, 362, 152], fill=col("5d3a2b"))
for x in range(110, 372, 20):
    d.rectangle([x, 30, x + 9, 42], fill=col("c2243b")); d.rectangle([x + 10, 30, x + 19, 42], fill=col("f3e8f7"))
d.rectangle([108, 28, 372, 30], fill=col("1d1024"))
# sign plank (title goes here: 0.30..0.70 x, 0.08..0.22 y)
d.rectangle([146, 14, 334, 46], fill=col("e0b9a3"), outline=col("1d1024"))
d.rectangle([150, 18, 330, 42], fill=col("f7e3d7"))
# rail with capes
d.line([(124, 64), (356, 64)], fill=col("1d1024"), width=2)
capes = ["c2243b", "8f8496", "9fd8b4", "ff7a2c", "7b3fe4", "e8475f", "f3e8f7"]
for i, c in enumerate(capes):
    x = 132 + i * 32
    d.rectangle([x + 9, 62, x + 11, 66], fill=col("1d1024"))
    d.polygon([(x, 68), (x + 20, 68), (x + 24, 110), (x - 4, 110)], fill=col(c), outline=col("1d1024"))
    if c == "e8475f":
        for yy in range(72, 110, 8): d.rectangle([x - 2, yy, x + 22, yy + 3], fill=col("f3e8f7"))
# plates on shelf
plates = ["6b6470", "8fcca2", "f0b394", "c9a6dc", "e8dccb", "ff9a3c", "3b1f6e", "e8c34a"]
d.rectangle([124, 132, 356, 136], fill=col("1d1024"))
for i, c in enumerate(plates):
    x = 128 + i * 29
    d.rectangle([x, 116, x + 22, 131], fill=col(c), outline=col("1d1024"))
def stamp(rows, x0, y0, s):
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch not in ". ":
                d.rectangle([x0 + x * s, y0 + y * s, x0 + x * s + s - 1, y0 + y * s + s - 1], fill=col(PAL[ch]))
stamp(grid("HERO_SCARED"), 386, 84, 5)
stamp(small("crumb"), 40, 140, 2)
d.text((22, 136), "", fill=col("5a4466"))
im = im.resize((W * 4, H * 4), Image.NEAREST)
im.save(os.path.join(HERE, "..", "assets", "ui", "wardrobe_banner.png"))
print("ok")
