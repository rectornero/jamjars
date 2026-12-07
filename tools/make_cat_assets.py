#!/usr/bin/env python3
"""Contrary Cat: code-made assets (no AI, no samples). Banner art for the Mystery Parcel, and synth sounds.
Run from the repo root: python3 tools/make_cat_assets.py"""
import math, random, struct, wave
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / "games" / "contrary-cat" / "assets"
INK = (29, 16, 36); LAV = (233, 220, 242); PEACH = (247, 227, 215); MINT = (191, 227, 200)
CARD = (214, 172, 120); CARD_D = (176, 132, 86); TAPE = (240, 226, 190); BLOOD = (194, 36, 59); EYE = (255, 214, 90)


def banner():
    W, H = 1920, 800
    im = Image.new("RGB", (W, H), LAV)
    d = ImageDraw.Draw(im)
    for y in range(H):  # lavender to peach
        t = y / H
        d.line([(0, y), (W, y)], fill=tuple(int(LAV[i] * (1 - t) + PEACH[i] * t) for i in range(3)))
    # floorboards
    for i in range(0, W, 160):
        d.line([(i, 640), (i - 120, H)], fill=(222, 196, 186), width=4)
    d.rectangle([0, 630, W, 640], fill=(214, 190, 200))
    # the parcel
    bx0, by0, bx1, by1 = 620, 300, 1300, 700
    d.polygon([(bx0, by0), (bx1, by0), (bx1 + 70, by0 - 60), (bx0 + 70, by0 - 60)], fill=CARD_D, outline=INK, width=6)
    d.rectangle([bx0, by0, bx1, by1], fill=CARD, outline=INK, width=6)
    d.polygon([(bx1, by0), (bx1 + 70, by0 - 60), (bx1 + 70, by1 - 60), (bx1, by1)], fill=CARD_D, outline=INK, width=6)
    d.rectangle([bx0 + 300, by0, bx0 + 380, by1], fill=TAPE, outline=INK, width=3)
    # stamp: FRAGILE crossed out, CAT written over
    d.rounded_rectangle([bx0 + 40, by0 + 220, bx0 + 270, by0 + 300], 12, outline=BLOOD, width=6)
    d.line([(bx0 + 50, by0 + 290), (bx0 + 260, by0 + 230)], fill=BLOOD, width=8)
    # the cat: black head and ears out of a torn hole in the top, big eyes
    cx, cy = 1000, 235
    d.ellipse([cx - 120, cy - 110, cx + 120, cy + 70], fill=INK)
    d.polygon([(cx - 115, cy - 40), (cx - 90, cy - 190), (cx - 20, cy - 95)], fill=INK)
    d.polygon([(cx + 115, cy - 40), (cx + 90, cy - 190), (cx + 20, cy - 95)], fill=INK)
    d.polygon([(cx - 95, cy - 70), (cx - 85, cy - 150), (cx - 45, cy - 95)], fill=(120, 80, 120))
    d.polygon([(cx + 95, cy - 70), (cx + 85, cy - 150), (cx + 45, cy - 95)], fill=(120, 80, 120))
    for ex in (cx - 50, cx + 50):
        d.ellipse([ex - 32, cy - 48, ex + 32, cy + 8], fill=EYE)
        d.ellipse([ex - 8, cy - 44, ex + 8, cy + 4], fill=INK)
        d.ellipse([ex - 20, cy - 38, ex - 10, cy - 28], fill=(255, 255, 255))
    # torn cardboard flaps in front of the cat's chin
    d.polygon([(850, 300), (900, 282), (950, 304), (1010, 286), (1070, 304), (1150, 300), (1150, 330), (850, 330)], fill=CARD, outline=INK)
    d.rectangle([620, 300, 1300, 330], fill=CARD)
    d.line([(620, 300), (1300, 300)], fill=INK, width=6)
    # the shipping label: blank, the panel writes the banner title here (theme sign rect)
    sx0, sy0, sx1, sy1 = int(0.396 * W), int(0.15 * H), int(0.688 * W), int(0.26 * H)
    d.rounded_rectangle([sx0 - 10, sy0 - 10, sx1 + 10, sy1 + 10], 14, fill=(250, 246, 238), outline=INK, width=5)
    for x in range(sx0 + 20, sx1 - 20, 34):
        d.line([(x, sy1 + 2), (x + 14, sy1 + 2)], fill=(200, 190, 200), width=3)
    # little background parcels and a bow of yarn
    for (x, y, s) in [(180, 470, 150), (330, 530, 110), (1560, 480, 160), (1720, 540, 100)]:
        d.rectangle([x, y, x + s, y + s * 0.8], fill=CARD, outline=INK, width=4)
        d.rectangle([x + s * 0.42, y, x + s * 0.58, y + s * 0.8], fill=TAPE)
    d.ellipse([1430, 600, 1520, 680], fill=MINT, outline=INK, width=4)
    d.arc([1380, 560, 1480, 700], 200, 320, fill=INK, width=4)
    im.save(OUT / "ui" / "parcel_banner.png")


def tone(path, dur, fn, rate=22050, vol=0.6):
    n = int(dur * rate)
    with wave.open(str(path), "w") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate)
        frames = bytearray()
        ph = 0.0
        for i in range(n):
            t = i / rate
            f, a = fn(t / dur)
            ph += 2 * math.pi * f / rate
            v = a * (0.6 * math.sin(ph) + 0.25 * math.sin(2 * ph) + 0.15 * math.sin(3 * ph))
            frames += struct.pack("<h", int(max(-1, min(1, v * vol)) * 32767))
        w.writeframes(bytes(frames))


def sounds():
    a = OUT / "audio"
    env = lambda p: min(1, p * 12) * min(1, (1 - p) * 4)
    # meow: rising then falling glide
    tone(a / "meow.wav", 0.55, lambda p: (520 + 520 * math.sin(math.pi * min(1, p * 1.3)) * (1 - p * 0.4), env(p)))
    # mrrp: short trill up
    tone(a / "mrrp.wav", 0.22, lambda p: (420 + 380 * p + 40 * math.sin(p * 90), env(p)))
    # no: two low falling notes
    tone(a / "no.wav", 0.35, lambda p: (300 if p < 0.45 else 220, env(p) * (0 if 0.45 < p < 0.52 else 1)), vol=0.5)
    # purr: low rumble
    random.seed(4)
    tone(a / "purr.wav", 0.9, lambda p: (55 + 8 * math.sin(p * 150), (0.5 + 0.5 * math.sin(p * 2 * math.pi * 22)) * env(p)), vol=0.5)
    # step: a soft paw tick
    tone(a / "step.wav", 0.05, lambda p: (900 - 600 * p, 1 - p), vol=0.25)


if __name__ == "__main__":
    banner(); sounds(); print("ok")
