#!/usr/bin/env python3
"""Draw the Little Contract's stall look in code (no AI): cards, sigils, panels, buttons, and two
banner scenes composed from our own Starchasers rooms and crew poses. Writes assets/ui/*.png.
  python tools/make_ui.py
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont
import math

UI = Path("assets/ui")
UI.mkdir(parents=True, exist_ok=True)
NIGHT = (18, 12, 46); CREAM = (251, 244, 228); CREAM2 = (243, 230, 200); GOLD = (226, 167, 46)
GOLD_DEEP = (169, 120, 20); INK = (42, 33, 64)
RAR = {"common": (143, 198, 160), "rare": (111, 168, 220), "epic": (156, 127, 214), "legend": (226, 167, 46)}
FONT = "assets/fonts/Oxanium.ttf"


def shape(d, kind, cx, cy, r, fill, outline=None, w=0):
    if kind == "common":
        d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=fill, outline=outline, width=w)
        return
    if kind == "rare":
        pts = [(cx, cy - r), (cx + r, cy), (cx, cy + r), (cx - r, cy)]
    elif kind == "epic":
        pts = [(cx, cy - r), (cx + r * 0.92, cy + r * 0.72), (cx - r * 0.92, cy + r * 0.72)]
    else:
        pts = []
        for i in range(10):
            a = -math.pi / 2 + i * math.pi / 5
            rr = r if i % 2 == 0 else r * 0.45
            pts.append((cx + rr * math.cos(a), cy + rr * math.sin(a)))
    d.polygon(pts, fill=fill, outline=outline, width=w)


def rrect(size, radius, fill, border, bw):
    im = Image.new("RGBA", size, (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((0, 0, size[0] - 1, size[1] - 1), radius, fill=border)
    d.rounded_rectangle((bw, bw, size[0] - 1 - bw, size[1] - 1 - bw), max(1, radius - bw), fill=fill)
    return im


def card(r, known=True):
    w, h = 200, 300
    im = rrect((w, h), 18, ((52, 38, 96) if r == "epic" else CREAM) if known else (58, 48, 92), GOLD if r == "legend" else RAR[r], 8)
    d = ImageDraw.Draw(im)
    d.rectangle((8, 8, w - 9, 46), fill=RAR[r])
    shape(d, r, w // 2, 27, 13, CREAM, INK, 2)
    if known:
        # little starfield at the bottom: the Contract's paper
        for i in range(14):
            x = 20 + (i * 37) % (w - 40); y = h - 40 + (i * 13) % 24
            d.ellipse((x, y, x + 3, y + 3), fill=GOLD_DEEP)
    else:
        f = ImageFont.truetype(FONT, 90)
        d.text((w // 2, h // 2 + 10), "?", font=f, fill=(*CREAM, 120), anchor="mm")
    return im


def back():
    w, h = 200, 300
    im = rrect((w, h), 18, NIGHT, GOLD, 8)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle((22, 22, w - 23, h - 23), 10, outline=GOLD_DEEP, width=3)
    shape(d, "legend", w // 2, h // 2, 46, GOLD, CREAM, 3)
    return im


for r in RAR:
    card(r, True).save(UI / f"pennant_card_{r}.png")
    card(r, False).save(UI / f"pennant_card_{r}_unknown.png")
    s = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    shape(ImageDraw.Draw(s), r, 32, 33, 26, RAR[r], INK, 3)
    s.save(UI / f"sigil_{r}.png")
back().save(UI / "pennant_card_back.png")
rrect((240, 240), 40, (*NIGHT, 240), GOLD, 6).save(UI / "panel_thorn_dark.png")
rrect((240, 240), 40, CREAM, GOLD, 6).save(UI / "panel_thorn_paper.png")
for state, fill, border in [("normal", CREAM, GOLD_DEEP), ("hover", (255, 253, 247), GOLD), ("pressed", CREAM2, GOLD_DEEP), ("disabled", (190, 182, 170), (150, 140, 120))]:
    rrect((120, 72), 36, fill, border, 5).save(UI / f"button_{state}.png")
for state, fill in [("normal", GOLD), ("hover", (240, 190, 80)), ("pressed", GOLD_DEEP)]:
    rrect((120, 72), 36, fill, GOLD_DEEP, 5).save(UI / f"button_primary_{state}.png")


def banner(room, who, out):
    bg = Image.open(f"assets/rooms/{room}.jpg").convert("RGBA")
    d = ImageDraw.Draw(bg)
    # striped awning
    stripe = 80
    for i in range(0, 1280, stripe):
        col = (*CREAM, 255) if (i // stripe) % 2 == 0 else (*RAR["epic"], 255)
        d.rectangle((i, 0, i + stripe, 70), fill=col)
        d.pieslice((i, 40, i + stripe, 100), 0, 180, fill=col)
    # counter
    d.rectangle((0, 600, 1280, 720), fill=(92, 58, 38, 255))
    d.rectangle((0, 600, 1280, 614), fill=(*GOLD_DEEP, 255))
    # sign plank where the title goes (theme sign rect 0.30..0.70 x 0.13..0.25)
    d.rounded_rectangle((380, 92, 900, 186), 18, fill=(*CREAM, 255), outline=(*GOLD, 255), width=6)
    for x in (420, 860):
        d.line((x, 70, x, 94), fill=(*GOLD_DEEP, 255), width=5)
    # the host
    p = Image.open(f"assets/crew/{who}_happy.png").convert("RGBA")
    k = 520 / p.height
    p = p.resize((int(p.width * k), 520), Image.LANCZOS)
    bg.alpha_composite(p, (1280 - p.width - 70, 620 - 520))
    bg.convert("RGB").save(out, quality=90)


banner("galley", "aria", UI / "stall_little_contract.jpg")
banner("gardens", "laura", UI / "stall_sonnet_post.jpg")
print("ui ok")
