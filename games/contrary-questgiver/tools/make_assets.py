#!/usr/bin/env python3
"""Contrary Questgiver: makes every generated asset. No AI, no third-party material.
  assets/sfx/*.wav            synthesised (pen, page, stamp, chime, pop)
  assets/ui/*.png             the Lost & Found panel look in ink and watercolour (jj_gacha_theme names)
  assets/ui/title_laura_sketch.png   pencil-sketch treatment of Starchasers' Laura banner (SC-305, row 11)
Run from the jar folder: python3 tools/make_assets.py [path to starchasers repo]
"""
import math, random, struct, sys, wave
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageOps, ImageChops, ImageEnhance

ROOT = Path(__file__).resolve().parent.parent
SFX = ROOT / "assets/sfx"; UI = ROOT / "assets/ui"
SFX.mkdir(parents=True, exist_ok=True); UI.mkdir(parents=True, exist_ok=True)
SR = 44100
INK = (59, 47, 42, 255); PAPER = (246, 239, 225, 255)
RAR = {"common": (143, 181, 138), "rare": (111, 159, 204), "epic": (167, 127, 196), "legend": (217, 164, 65)}

def wav(name, x):
    x = np.clip(x, -1, 1); d = (x * 32000).astype(np.int16)
    with wave.open(str(SFX / f"{name}.wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(d.tobytes())

def env(n, a=0.005, r=0.1):
    t = np.arange(n) / SR
    return np.minimum(1, t / a) * np.exp(-t / r)

def sounds():
    rng = np.random.default_rng(3)
    n = int(SR * 0.22); t = np.arange(n) / SR
    noise = rng.standard_normal(n)
    hp = np.diff(noise, prepend=0)
    scratch = hp * (0.5 + 0.5 * np.sin(2 * np.pi * 38 * t) ** 2) * env(n, 0.01, 0.08)
    wav("pen", scratch * 0.25)
    n = int(SR * 0.35); t = np.arange(n) / SR
    lp = np.convolve(rng.standard_normal(n), np.ones(30) / 30, mode="same")
    wav("page", lp * np.sin(np.pi * np.minimum(1, t / 0.35)) * 1.4)
    n = int(SR * 0.3); t = np.arange(n) / SR
    thump = np.sin(2 * np.pi * (90 - 40 * t) * t) * env(n, 0.002, 0.06) + rng.standard_normal(n) * env(n, 0.001, 0.015) * 0.4
    wav("stamp", thump * 0.8)
    n = int(SR * 1.0); t = np.arange(n) / SR
    bell = sum(np.sin(2 * np.pi * f * t) * a for f, a in [(880, 0.5), (1320, 0.25), (1760, 0.12)]) * env(n, 0.003, 0.35)
    wav("chime", bell * 0.35)
    n = int(SR * 0.12); t = np.arange(n) / SR
    wav("pop", np.sin(2 * np.pi * (500 + 900 * t) * t) * env(n, 0.002, 0.03) * 0.4)

# --- wobbly ink in Pillow ---
def wob(pts, rnd, amp=1.4, step=12):
    out = []
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        d = math.hypot(x1 - x0, y1 - y0); k = max(1, int(d / step))
        nx, ny = (-(y1 - y0) / (d or 1), (x1 - x0) / (d or 1)); bow = rnd.uniform(-amp, amp) * 1.5
        for i in range(k):
            t = i / k; b = math.sin(t * math.pi) * bow + rnd.uniform(-amp, amp) * 0.5
            out.append((x0 + (x1 - x0) * t + nx * b, y0 + (y1 - y0) * t + ny * b))
    out.append(pts[-1]); return out

def line(dr, a, b, rnd, w=4, col=INK, amp=1.4):
    dr.line(wob([a, b], rnd, amp), fill=col, width=w, joint="curve")

def box(dr, x0, y0, x1, y1, rnd, w=4, col=INK, over=8):
    o = lambda: rnd.uniform(0.3, 1) * over
    line(dr, (x0 - o(), y0), (x1 + o(), y0 + rnd.uniform(-2, 2)), rnd, w, col)
    line(dr, (x1, y0 - o()), (x1 + rnd.uniform(-2, 2), y1 + o()), rnd, w, col)
    line(dr, (x1 + o(), y1), (x0 - o(), y1 + rnd.uniform(-2, 2)), rnd, w, col)
    line(dr, (x0, y1 + o()), (x0 + rnd.uniform(-2, 2), y0 - o()), rnd, w, col)

def washed(size, col, rnd, inset=6, alpha=(110, 80), base=None):
    im = Image.new("RGBA", size, (0, 0, 0, 0)) if base is None else Image.new("RGBA", size, base)
    for a in alpha:
        lay = Image.new("RGBA", size, (0, 0, 0, 0)); d = ImageDraw.Draw(lay)
        j = lambda: rnd.uniform(-3, 3)
        pts = [(inset + j(), inset + j()), (size[0] - inset + j(), inset + j()), (size[0] - inset + j(), size[1] - inset + j()), (inset + j(), size[1] - inset + j())]
        d.polygon(pts, fill=col[:3] + (a,))
        lay = lay.filter(ImageFilter.GaussianBlur(1.2)); im = Image.alpha_composite(im, lay)
    return im

def paper_panel(name, size, fill, edge=INK, dark=False):
    rnd = random.Random(name)
    im = Image.new("RGBA", size, (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.rectangle([10, 10, size[0] - 10, size[1] - 10], fill=fill)
    im = Image.alpha_composite(im, washed(size, (255, 255, 255) if not dark else (40, 30, 24), rnd, 14, (30,)))
    d = ImageDraw.Draw(im)
    box(d, 12, 12, size[0] - 12, size[1] - 12, rnd, 5, edge, 6)
    box(d, 22, 22, size[0] - 22, size[1] - 22, rnd, 2, edge[:3] + (120,), 3)
    im.save(UI / f"{name}.png")

def buttons():
    for prim in (False, True):
        for st in ["normal", "hover", "pressed", "disabled"]:
            rnd = random.Random(st + str(prim))
            size = (240, 96); im = Image.new("RGBA", size, (0, 0, 0, 0))
            col = (243, 217, 139) if prim else (156, 195, 224)
            if st == "disabled": col = (220, 210, 195)
            alpha = {"normal": (110, 70) if prim else (60, 40), "hover": (150, 110), "pressed": (190, 150), "disabled": (60, 40)}[st]
            # an opaque paper base, so buttons read as paper on the kit's dark wood too
            ImageDraw.Draw(im).rectangle([10, 10, size[0] - 10, size[1] - 10], fill=(251, 247, 238, 255) if st != "disabled" else (226, 218, 204, 255))
            im = Image.alpha_composite(im, washed(size, col, rnd, 8, alpha))
            d = ImageDraw.Draw(im)
            box(d, 8, 8, size[0] - 8, size[1] - 8, rnd, 5 if prim else 4, INK if st != "disabled" else (122, 106, 94, 255), 5)
            im.save(UI / (f"button_primary_{st}.png" if prim else f"button_{st}.png"))

def sigil(r, d, c, s, rnd, col):
    if r == "common":
        pts = [(c + s * math.cos(t / 20 * 2 * math.pi), c + s * math.sin(t / 20 * 2 * math.pi)) for t in range(22)]
    elif r == "rare":
        pts = [(c, c - s), (c + s, c), (c, c + s), (c - s, c), (c, c - s)]
    elif r == "epic":
        pts = [(c, c - s), (c + s, c + s * 0.8), (c - s, c + s * 0.8), (c, c - s)]
    else:
        pts = [(c + (s if i % 2 == 0 else s * 0.45) * math.cos(-math.pi / 2 + i * math.pi / 5), c + (s if i % 2 == 0 else s * 0.45) * math.sin(-math.pi / 2 + i * math.pi / 5)) for i in range(11)]
    d.polygon(pts, fill=col + (200,))
    d.line(wob(pts, rnd, 0.8, 6), fill=INK, width=4, joint="curve")

def cards():
    for r, col in RAR.items():
        for unknown in (False, True):
            rnd = random.Random(r + str(unknown)); size = (200, 300)
            im = Image.new("RGBA", size, (0, 0, 0, 0)); d = ImageDraw.Draw(im)
            d.rectangle([8, 8, 192, 292], fill=(255, 250, 240, 255))
            im = Image.alpha_composite(im, washed(size, col, rnd, 10, (70, 40) if not unknown else (25,)))
            d = ImageDraw.Draw(im)
            # index-card rules
            for y in range(70, 290, 26):
                d.line([(14, y), (186, y)], fill=(156, 183, 212, 110), width=2)
            d.line([(14, 52), (186, 52)], fill=(215, 122, 122, 160), width=3)
            box(d, 8, 8, 192, 292, rnd, 4, INK, 4)
            sigil(r, d, 30, 14, rnd, col)
            if unknown:
                d.text((84, 120), "?", fill=(122, 106, 94, 255), font_size=72)
            im.save(UI / (f"pennant_card_{r}_unknown.png" if unknown else f"pennant_card_{r}.png"))
        rnd = random.Random("sig" + r); im = Image.new("RGBA", (64, 64), (0, 0, 0, 0)); sigil(r, ImageDraw.Draw(im), 32, 26, rnd, col); im.save(UI / f"sigil_{r}.png")
    rnd = random.Random("back"); size = (200, 300)
    im = Image.new("RGBA", size, (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.rectangle([8, 8, 192, 292], fill=(196, 160, 118, 255))
    for i in range(-300, 300, 14):
        d.line(wob([(i, 300), (i + 300, 0)], rnd, 1.0, 20), fill=(120, 88, 60, 120), width=2)
    box(d, 8, 8, 192, 292, rnd, 4, INK, 4)
    d.ellipse([70, 120, 130, 180], outline=INK, width=4)
    d.text((86, 128), "L", fill=INK, font_size=40)
    im.save(UI / "pennant_card_back.png")

def banner():
    """Laura's Unclaimed Drawer (a box on the desk), with a blank paper label across the top for the title."""
    rnd = random.Random("banner"); W, H = 1280, 760
    im = Image.new("RGBA", (W, H), PAPER); d = ImageDraw.Draw(im)
    # wall and desk
    im = Image.alpha_composite(im, washed((W, H), (230, 214, 184), rnd, 0, (90,)))
    desk = Image.new("RGBA", (W, H), (0, 0, 0, 0)); dd = ImageDraw.Draw(desk)
    dd.rectangle([0, 520, W, H], fill=(184, 138, 94, 200)); im = Image.alpha_composite(im, desk); d = ImageDraw.Draw(im)
    line(d, (0, 520), (W, 516), rnd, 5)
    for x in range(-200, W, 60):
        d.line(wob([(x, H), (x + 240, 520)], rnd, 1, 30), fill=(140, 100, 66, 80), width=2)
    # the box
    bx0, by0, bx1, by1 = 400, 330, 880, 600
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0)); ld = ImageDraw.Draw(lay)
    ld.polygon([(bx0, by0), (bx1, by0), (bx1 + 30, by1), (bx0 - 30, by1)], fill=(214, 170, 110, 230))
    ld.polygon([(bx0 - 20, by0 - 70), (bx1 + 20, by0 - 70), (bx1, by0), (bx0, by0)], fill=(196, 150, 96, 230))
    im = Image.alpha_composite(im, lay.filter(ImageFilter.GaussianBlur(1))); d = ImageDraw.Draw(im)
    for a, b in [((bx0, by0), (bx1, by0)), ((bx1, by0), (bx1 + 30, by1)), ((bx1 + 30, by1), (bx0 - 30, by1)), ((bx0 - 30, by1), (bx0, by0)),
                 ((bx0 - 20, by0 - 70), (bx1 + 20, by0 - 70)), ((bx0 - 20, by0 - 70), (bx0, by0)), ((bx1 + 20, by0 - 70), (bx1, by0))]:
        line(d, a, b, rnd, 5)
    # things poking out: mitten, sock, spoon, a plume
    d.ellipse([470, 230, 560, 330], fill=(233, 166, 161, 230), outline=INK, width=4)
    d.rectangle([600, 200, 640, 320], fill=(243, 217, 139, 230), outline=INK, width=4)
    line(d, (720, 190), (700, 320), rnd, 8, (201, 155, 98, 255)); d.ellipse([705, 160, 745, 210], fill=(201, 155, 98, 255), outline=INK, width=4)
    d.polygon([(780, 320), (800, 180), (830, 170), (812, 320)], fill=(233, 166, 161, 220), outline=INK)
    # hand-lettered sign on the box front
    from PIL import ImageFont
    hand = ImageFont.truetype(str(ROOT / "assets/fonts/GochiHand-Regular.ttf"), 64)
    small = ImageFont.truetype(str(ROOT / "assets/fonts/PatrickHand-Regular.ttf"), 28)
    d.text((bx0 + 100, by0 + 80), "UNCLAIMED", fill=INK, font=hand)
    d.text((bx0 + 40, by0 + 170), "please take what's yours (or ask Laura)", fill=(122, 106, 94, 255), font=small)
    # blank paper label at top for the banner title
    lay = Image.new("RGBA", (W, H), (0, 0, 0, 0)); ld = ImageDraw.Draw(lay)
    ld.rectangle([256, 60, 1024, 182], fill=(255, 252, 244, 240)); im = Image.alpha_composite(im, lay); d = ImageDraw.Draw(im)
    box(d, 256, 60, 1024, 182, rnd, 4, INK, 6)
    for cx in (300, 980):
        d.polygon([(cx - 50, 52), (cx + 50, 44), (cx + 54, 70), (cx - 46, 78)], fill=(239, 226, 176, 190))
    im.convert("RGB").save(UI / "lostfound_banner.png")

def title_sketch(sc_repo):
    """Pencil sketch of Laura's Starchasers banner splash (SC-305): colour-dodge sketch + soft watercolour wash."""
    src = Path(sc_repo) / "assets/art/banners/laura.png"
    if not src.exists():
        print("skip title sketch: no", src); return
    im = Image.open(src).convert("RGB").resize((960, 540), Image.LANCZOS)
    g = ImageOps.grayscale(im)
    inv = ImageOps.invert(g).filter(ImageFilter.GaussianBlur(10))
    a = np.asarray(g, dtype=np.float32); b = np.asarray(inv, dtype=np.float32)
    sketch = np.clip(a * 255.0 / np.maximum(1, 255.0 - b), 0, 255)
    sketch = np.clip((sketch - 60) * 1.25, 0, 255)  # darker pencil
    sk = Image.fromarray(sketch.astype(np.uint8)).convert("RGB")
    paper = Image.new("RGB", sk.size, PAPER[:3])
    pencil = ImageChops.multiply(paper, sk)
    wash = ImageEnhance.Color(im.filter(ImageFilter.GaussianBlur(6))).enhance(0.75)
    wash = ImageEnhance.Brightness(wash).enhance(1.35)
    out = Image.blend(pencil, ImageChops.multiply(pencil, wash), 0.55)
    # tint the ink brown
    arr = np.asarray(out, dtype=np.float32)
    tint = np.array([1.0, 0.95, 0.88]); arr = arr * tint + (1 - tint) * 255 * 0.15
    Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8)).save(UI / "title_laura_sketch.png")



def music():
    """'The Desk Waltz': a slow music-box waltz in F built on the studio's Dawn horizon motif (F5 C6 Bb5 A5, LIC-027),
    with a soft pad. Synthesised here; loops seamlessly (whole bars, tails folded back to the start)."""
    bpm = 84; beat = 60 / bpm; bars = 16; n = int(SR * beat * 3 * bars)
    out = np.zeros(n)
    def note(f, t0, dur, amp, kind="box"):
        i0 = int(t0 * SR); m = int(dur * SR); t = np.arange(m) / SR
        if kind == "box":
            w = (np.sin(2 * np.pi * f * t) + 0.35 * np.sin(2 * np.pi * f * 2.0 * t) + 0.12 * np.sin(2 * np.pi * f * 4.2 * t)) * np.exp(-t / 0.9) * np.minimum(1, t / 0.003)
        else:
            w = (np.sin(2 * np.pi * f * t) + 0.3 * np.sin(2 * np.pi * f * 2 * t)) * np.sin(np.pi * np.minimum(1, t / dur)) ** 1.5
        idx = (np.arange(m) + i0) % n
        np.add.at(out, idx, w * amp)
    hz = lambda m: 440 * 2 ** ((m - 69) / 12)
    F4, A4, C5, D5, E5, F5, G5, A5, Bb5, C6, D6 = 65, 69, 72, 74, 76, 77, 79, 81, 82, 84, 86
    Bb4, G4, E4 = 70, 67, 64
    # melody: two 8-bar phrases, the motif opening each
    mel = [(F5, 0, 1), (C6, 1, 1), (Bb5, 2, 1), (A5, 3, 3),
           (G5, 6, 1), (A5, 7, 1), (Bb5, 8, 1), (C6, 9, 2), (A5, 11, 1),
           (G5, 12, 2), (F5, 14, 1), (E5, 15, 1.5), (G5, 16.5, 0.5), (F5, 17, 1),
           (D5, 18, 2), (E5, 20, 1), (F5, 21, 3),
           (F5, 24, 1), (C6, 25, 1), (Bb5, 26, 1), (A5, 27, 2), (C6, 29, 1),
           (D6, 30, 1.5), (C6, 31.5, 0.5), (Bb5, 32, 1), (A5, 33, 3),
           (G5, 36, 1), (Bb5, 37, 1), (A5, 38, 1), (G5, 39, 2), (E5, 41, 1),
           (F5, 42, 6)]
    for m, b, d in mel:
        note(hz(m), b * beat, max(1.2, d * beat + 0.8), 0.20)
    chords = [[F4 - 12, A4 - 12, C5 - 12], [Bb4 - 12, D5 - 12, F5 - 12], [F4 - 12, A4 - 12, C5 - 12], [C5 - 24, E5 - 24, G5 - 24],
              [D5 - 24, F4 - 12, A4 - 12], [Bb4 - 24, D5 - 24, F4 - 12], [C5 - 24, E5 - 24, G5 - 24], [F4 - 12, A4 - 12, C5 - 12]] * 2
    for bar, ch in enumerate(chords):
        t0 = bar * 3 * beat
        note(hz(ch[0] - 12), t0, 3 * beat + 1.0, 0.09)            # oom
        for k in (1, 2):
            for c in ch[1:]:
                note(hz(c + 12), t0 + k * beat, 1.2, 0.045)      # pah pah
        for c in ch:
            note(hz(c), t0, 3 * beat, 0.035, "pad")
    out = np.convolve(out, np.ones(3) / 3, mode="same")
    out = out / np.max(np.abs(out)) * 0.6
    mdir = ROOT / "assets/music"; mdir.mkdir(parents=True, exist_ok=True)
    d = (out * 32000).astype(np.int16)
    with wave.open(str(mdir / "desk_waltz.wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes(d.tobytes())


if __name__ == "__main__":
    sounds()
    paper_panel("panel_thorn_paper", (160, 160), (251, 247, 238, 255))
    paper_panel("panel_thorn_dark", (160, 160), (120, 92, 70, 255), (40, 28, 20, 255), True)
    buttons(); cards(); banner()
    title_sketch(sys.argv[1] if len(sys.argv) > 1 and not sys.argv[1].startswith("--") else str(ROOT.parent.parent.parent / "starchasers"))
    music()
    print("done")
