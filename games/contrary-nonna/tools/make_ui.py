#!/usr/bin/env python3
"""Riso-look UI art for the Biscuit Tin (jj_kit gacha theme) and the app icon, drawn in code with PIL.
Writes assets/ui/*.png with the kit's file names, plus icon.png."""
import math, random
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont, ImageChops

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "ui"; OUT.mkdir(parents=True, exist_ok=True)
PAPER = (244, 237, 224); PAPER_D = (230, 220, 203)
PINK = (255, 72, 176); BLUE = (50, 85, 164); INK = (31, 47, 110); YELLOW = (255, 225, 77); PURPLE = (122, 63, 158)
TITLE = str(ROOT / "assets/fonts/BagelFatOne-Regular.ttf")
random.seed(3)


def mul(base, layer):
    return ImageChops.multiply(base, layer)


def plate(size):
    return Image.new("RGB", size, (255, 255, 255))


def halftone(d, box, col, step=12, share=0.6):
    x0, y0, x1, y1 = box
    r = step * share * 0.5
    y = y0; row = 0
    while y < y1:
        x = x0 + (step / 2 if row % 2 else 0)
        while x < x1:
            d.ellipse([x - r, y - r, x + r, y + r], fill=col)
            x += step
        y += step * 0.87; row += 1


def grain(img, amount=0.03):
    px = img.load(); w, h = img.size
    for _ in range(int(w * h * amount)):
        x, y = random.randrange(w), random.randrange(h)
        px[x, y] = tuple(int(c * 0.85) for c in px[x, y][:3]) + ((px[x, y][3],) if len(px[x, y]) == 4 else ())
    return img


def two_ink(size, draw_blue, draw_pink, shift=(4, 3)):
    base = Image.new("RGB", size, PAPER)
    pk = plate(size); draw_pink(ImageDraw.Draw(pk))
    pk = ImageChops.offset(pk, *shift)
    bl = plate(size); draw_blue(ImageDraw.Draw(bl))
    return grain(mul(mul(base, pk), bl))


def banner():
    W, H = 1920, 800
    def pink(d):
        halftone(d, (0, 0, W, H), PINK, 22, 0.35)
        d.rounded_rectangle([300, 230, 1620, 760], 80, fill=PINK)   # tin body
        for i in range(14):
            a = i / 14 * math.tau
            d.ellipse([960 + math.cos(a) * 520 - 18, 520 + math.sin(a) * 160 - 18, 960 + math.cos(a) * 520 + 18, 520 + math.sin(a) * 160 + 18], fill=(255, 150, 210))
    def blue(d):
        d.rounded_rectangle([260, 40, 1660, 250], 70, fill=BLUE)   # lid
        d.rounded_rectangle([380, 70, 1540, 200], 40, fill=(255, 255, 255))   # blank plank for the title
        d.rounded_rectangle([300, 230, 1620, 760], 80, outline=BLUE, width=10)
        for x in range(360, 1600, 90):
            d.line([x, 260, x, 740], fill=(150, 170, 220), width=4)
        # a cup and a card peeking out of the tin
        d.rectangle([1380, 300, 1520, 500], outline=BLUE, width=8)
        halftone(d, (1390, 310, 1510, 490), BLUE, 12, 0.7)
        d.ellipse([420, 330, 600, 420], outline=BLUE, width=8)
        d.rectangle([450, 380, 570, 470], outline=BLUE, width=8)
        f = ImageFont.truetype(TITLE, 54)
        d.text((960, 680), "NO BISCUITS INSIDE", font=f, fill=BLUE, anchor="mm")
    img = two_ink((W, H), blue, pink, (6, 5))
    img.save(OUT / "biscuit_banner.png")


RAR = {"common": ((159, 184, 232), "circle"), "rare": (PINK, "diamond"), "epic": (PURPLE, "triangle"), "legend": (YELLOW, "star")}


def shape(d, kind, c, r, fill, outline=None, width=0):
    x, y = c
    if kind == "circle":
        d.ellipse([x - r, y - r, x + r, y + r], fill=fill, outline=outline, width=width)
    elif kind == "diamond":
        d.polygon([(x, y - r), (x + r, y), (x, y + r), (x - r, y)], fill=fill, outline=outline, width=width)
    elif kind == "triangle":
        d.polygon([(x, y - r), (x + r, y + r * 0.8), (x - r, y + r * 0.8)], fill=fill, outline=outline, width=width)
    else:
        pts = []
        for i in range(10):
            a = -math.pi / 2 + i * math.pi / 5
            rr = r if i % 2 == 0 else r * 0.45
            pts.append((x + math.cos(a) * rr, y + math.sin(a) * rr))
        d.polygon(pts, fill=fill, outline=outline, width=width)


def card(rarity, unknown=False, back=False):
    W, H = 400, 600
    col, kind = RAR[rarity] if rarity else (BLUE, "circle")
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    body = Image.new("RGB", (W, H), PAPER)
    d = ImageDraw.Draw(body)
    if back:
        halftone(d, (20, 20, W - 20, H - 20), BLUE, 16, 0.75)
        d.ellipse([110, 210, 290, 390], fill=PINK)
        f = ImageFont.truetype(TITLE, 110)
        d.text((200, 300), "N", font=f, fill=PAPER, anchor="mm")
    else:
        d.rectangle([0, 0, W, 120], fill=col)
        halftone(d, (0, 120, W, H), col if not unknown else PAPER_D, 18, 0.45)
        shape(d, kind, (200, 60), 38, PAPER, INK, 5)
        if unknown:
            f = ImageFont.truetype(TITLE, 160)
            d.text((200, 360), "?", font=f, fill=BLUE, anchor="mm")
    m = Image.new("L", (W, H), 0)
    ImageDraw.Draw(m).rounded_rectangle([6, 6, W - 6, H - 6], 30, fill=255)
    shadow = Image.new("L", (W, H), 0)
    ImageDraw.Draw(shadow).rounded_rectangle([14, 14, W - 2, H - 2], 30, fill=200)
    img.paste(Image.new("RGBA", (W, H), PINK + (255,)), (0, 0), shadow)
    img.paste(grain(body.convert("RGBA"), 0.02), (0, 0), m)
    d2 = ImageDraw.Draw(img)
    d2.rounded_rectangle([6, 6, W - 10, H - 10], 30, outline=BLUE, width=8)
    return img


def sigil(rarity):
    col, kind = RAR[rarity]
    img = Image.new("RGBA", (96, 96), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    shape(d, kind, (51, 51), 36, PINK)
    shape(d, kind, (48, 48), 36, col, INK, 4)
    return img


def panel(dark):
    S = 256
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    bg = (42, 35, 80) if dark else PAPER
    d.rounded_rectangle([10, 10, S - 2, S - 2], 36, fill=PINK)
    d.rounded_rectangle([2, 2, S - 10, S - 10], 36, fill=bg, outline=BLUE if not dark else PINK, width=8)
    return img


def button(state, primary=False):
    W, H = 192, 112
    img = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    fill = {"normal": PAPER, "hover": (255, 227, 242), "pressed": PINK, "disabled": PAPER_D}[state]
    if primary and state != "disabled":
        fill = {"normal": YELLOW, "hover": (255, 236, 140), "pressed": PINK}[state]
    off = 0 if state == "pressed" else 8
    if state != "disabled":
        d.rounded_rectangle([off + 2, off + 2, W - 2, H - 2], 22, fill=PINK if state != "pressed" else BLUE)
    d.rounded_rectangle([2, 2, W - 10, H - 10], 22, fill=fill, outline=BLUE if state != "disabled" else (150, 160, 200), width=6)
    return img


def icon():
    S = 256
    img = Image.new("RGB", (S, S), PAPER)
    d = ImageDraw.Draw(img)
    halftone(d, (0, 0, S, S), PINK, 14, 0.5)
    d.rounded_rectangle([46, 30, 210, 230], 20, fill=PAPER, outline=BLUE, width=8)
    # the eyebrow
    d.arc([70, 70, 190, 190], 200, 340, fill=INK, width=18)
    d.ellipse([112, 140, 146, 174], fill=INK)
    img.save(ROOT / "icon.png")


banner()
for r in RAR:
    card(r).save(OUT / f"pennant_card_{r}.png")
    card(r, unknown=True).save(OUT / f"pennant_card_{r}_unknown.png")
    sigil(r).save(OUT / f"sigil_{r}.png")
card(None, back=True).save(OUT / "pennant_card_back.png")
panel(True).save(OUT / "panel_thorn_dark.png")
panel(False).save(OUT / "panel_thorn_paper.png")
for s in ["normal", "hover", "pressed", "disabled"]:
    button(s).save(OUT / f"button_{s}.png")
    if s != "disabled":
        button(s, True).save(OUT / f"button_primary_{s}.png")
icon()
print("ui written")
