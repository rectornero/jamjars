#!/usr/bin/env python3
"""Code-drawn placeholders for the four resort places (assets/bg/resort_<id>.png, 1280x720) until the art desk paints them.
Flat shapes in evening colours, an "art coming" tag, nothing traced or copied."""
import os, math, random
from PIL import Image, ImageDraw, ImageFilter, ImageFont
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "bg")
W, H = 1280, 720
def grad(d, top, bot, y0=0, y1=H):
    for y in range(y0, y1):
        t = (y - y0) / max(1, y1 - y0 - 1)
        d.line([(0, y), (W, y)], fill=tuple(int(a + (b - a) * t) for a, b in zip(top, bot)))
def tag(im, text):
    d = ImageDraw.Draw(im)
    try:
        f = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 12)
    except Exception:
        f = ImageFont.load_default()
    d.rectangle([860, 690, 1272, 714], fill=(20, 16, 22))
    d.text((870, 694), text, fill=(235, 228, 220), font=f)
def stars(d, n, seed, ymax):
    r = random.Random(seed)
    for _ in range(n):
        x, y = r.randrange(W), r.randrange(ymax)
        d.ellipse([x, y, x + 2, y + 2], fill=(255, 245, 220))
def glow(im, pts, col, rad):
    g = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(g)
    for (x, y) in pts:
        gd.ellipse([x - rad, y - rad, x + rad, y + rad], fill=col + (90,))
    g = g.filter(ImageFilter.GaussianBlur(rad * 0.6))
    im.alpha_composite(g)

def market():
    im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
    grad(d, (34, 28, 64), (196, 112, 96), 0, 430); grad(d, (92, 60, 52), (58, 38, 34), 430, H)
    stars(d, 60, 1, 260)
    lights = []
    for i in range(7):  # stalls with striped awnings
        x = 40 + i * 180; c = [(214, 120, 110), (230, 190, 120), (150, 170, 200), (200, 140, 190)][i % 4]
        d.rectangle([x, 380, x + 150, 520], fill=(70, 46, 40))
        for k in range(6):
            d.polygon([(x - 10 + k * 28, 360), (x + 18 + k * 28, 360), (x + 14 + k * 28, 392), (x - 6 + k * 28, 392)], fill=c if k % 2 == 0 else (245, 236, 220))
        d.rectangle([x + 8, 470, x + 142, 488], fill=(120, 84, 62))
    for i in range(22):  # lantern string
        x = 20 + i * 60; y = 300 + 18 * math.sin(i * 0.9)
        d.line([(x, y), (x + 60, 300 + 18 * math.sin((i + 1) * 0.9))], fill=(40, 30, 30), width=2)
        d.ellipse([x - 9, y, x + 9, y + 22], fill=(255, 196, 120)); lights.append((x, y + 11))
    glow(im, lights, (255, 190, 110), 26)
    tag(im, "Placeholder: The Lantern Market (art coming)"); return im

def pier():
    im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
    grad(d, (16, 18, 44), (52, 50, 96), 0, 380); grad(d, (30, 44, 78), (14, 22, 42), 380, H)
    stars(d, 120, 2, 360)
    d.ellipse([980, 80, 1040, 140], fill=(250, 240, 210))
    # pier in perspective
    d.polygon([(560, 380), (720, 380), (1100, H), (180, H)], fill=(78, 58, 48))
    for k in range(18):
        y = 380 + (k ** 1.6) * 3.2
        if y > H: break
        d.line([(640 - (y - 380) * 1.35, y), (640 + (y - 380) * 1.35, y)], fill=(60, 44, 36), width=2)
    lamps = []
    for k in range(6):
        t = k / 5; y = 380 + t * 300; dx = 90 + (y - 380) * 1.35
        for sx in (-1, 1):
            x = 640 + sx * dx; d.line([(x, y), (x, y - 60 - t * 90)], fill=(30, 24, 24), width=3 + k)
            lamps.append((x, y - 60 - t * 90))
    glow(im, lamps, (255, 210, 140), 22)
    for x in (150, 300, 1040, 1180):  # boats
        d.polygon([(x - 50, 470), (x + 50, 470), (x + 35, 495), (x - 35, 495)], fill=(40, 34, 40))
        d.line([(x, 470), (x, 400)], fill=(40, 34, 40), width=3)
    tag(im, "Placeholder: The Night Pier (art coming)"); return im

def lighthouse():
    im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
    grad(d, (24, 26, 60), (120, 90, 140), 0, H)
    stars(d, 90, 3, 500)
    beam = Image.new("RGBA", (W, H), (0, 0, 0, 0)); bd = ImageDraw.Draw(beam)
    bd.polygon([(640, 250), (W, 80), (W, 330)], fill=(255, 236, 180, 70)); beam = beam.filter(ImageFilter.GaussianBlur(18)); im.alpha_composite(beam)
    d.rectangle([520, 200, 760, 330], fill=(250, 226, 170))  # lamp room glass
    for x in range(520, 761, 40): d.line([(x, 200), (x, 330)], fill=(60, 50, 60), width=4)
    d.polygon([(500, 200), (780, 200), (640, 130)], fill=(70, 40, 50))
    d.rectangle([0, 470, W, 490], fill=(40, 34, 44))  # gallery rail
    for x in range(0, W, 46): d.line([(x, 490), (x, 640)], fill=(40, 34, 44), width=5)
    d.rectangle([0, 640, W, H], fill=(52, 44, 56))
    glow(im, [(640, 265)], (255, 220, 150), 110)
    tag(im, "Placeholder: The Lighthouse Gallery (art coming)"); return im

def cliff():
    im = Image.new("RGBA", (W, H)); d = ImageDraw.Draw(im)
    grad(d, (60, 60, 120), (240, 160, 120), 0, 360); grad(d, (70, 100, 140), (40, 64, 96), 360, H)
    d.ellipse([200, 260, 320, 380], fill=(255, 214, 160))
    d.polygon([(560, H), (760, 300), (W, 260), (W, H)], fill=(78, 104, 72))   # the headland
    d.polygon([(660, H), (820, 360), (860, 360), (760, H)], fill=(196, 170, 130))  # path
    r = random.Random(4)
    for _ in range(160):  # wildflowers
        x = r.randrange(780, W); y = r.randrange(300, H)
        d.ellipse([x, y, x + 5, y + 5], fill=r.choice([(250, 220, 240), (255, 240, 160), (220, 200, 255)]))
    d.rectangle([980, 250, 1120, 262], fill=(90, 64, 48)); d.rectangle([990, 262, 998, 290], fill=(90, 64, 48)); d.rectangle([1102, 262, 1110, 290], fill=(90, 64, 48))
    tag(im, "Placeholder: The Cliff Path (art coming)"); return im

for name, fn in [("market", market), ("pier", pier), ("lighthouse", lighthouse), ("cliff", cliff)]:
    fn().convert("RGB").save(os.path.join(OUT, f"resort_{name}.png"))
    print("made", name)
