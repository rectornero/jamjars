"""Painted cut-in busts for Contrary Garden's Fury and evolution shows.

Source: the v2 concept sheets (GPT Images, text prompts only, register CG-010 / LIC-028..030).
Each bust is a 640x360 crop on a 15-degree slanted band mask (transparent outside).
The Fury variant is made here in code from the same crop: a red grade, ember rim light, eye flare
and the Fury thorn crown with grinder sparks (red, black and ember only; no flames on the body,
no lightning, no gold or blue: licensing check LIC-031).

Run: python3 tools/make_cutins.py [concept-art v2 folder]
Out: games/contrary-garden/assets/cutins/bust_<species>.webp, bust_<species>_fury.webp, cutins.json
"""
import json
import math
import os
import random
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

V = sys.argv[1] if len(sys.argv) > 1 else "/mnt/project-files/jamjars/contrary-garden/concept-art/plants/v2/"
OUT = os.path.join(os.path.dirname(__file__), "..", "games", "contrary-garden", "assets", "cutins")
os.makedirs(OUT, exist_ok=True)
BW, BH = 640, 360
SLANT = int(BH * math.tan(math.radians(15)))

# file, centre x, centre y (fractions), crop width fraction, eyes in bust pixels (faces only), has_face
CROPS = {
    "daisy": ("tests/daisy-face.png", .245, .29, .46, [(352, 120), (412, 140)], True),
    "thistle": ("tests/thistle-face.png", .20, .30, .42, [(322, 76), (376, 88)], True),
    "fern": ("cg-plant-fern-of-the-screaming-spiral.png", .18, .45, .40, [], False),
    "rose": ("cg-plant-rose-of-a-hundred-duels.png", .25, .42, .50, [], False),
    "moss": ("cg-plant-moss-that-became-the-floor.png", .35, .45, .55, [], False),
    "nightshade": ("cg-plant-nightshade-of-the-dry-hymn.png", .25, .45, .50, [], False),
    "amp_lily": ("cg-flower-lily-of-the-wall-of-sound.png", .30, .40, .50, [], False),
    "riot_poppy": ("cg-flower-poppy-of-the-endless-riot.png", .33, .35, .50, [], False),
    "hush_tulip": ("cg-flower-tulip-of-the-black-veil.png", .28, .34, .45, [], False),
    "ballad_iris": ("cg-flower-iris-of-the-slow-ballad.png", .28, .38, .50, [], False),
    "requiem_orchid": ("cg-flower-orchid-of-the-last-requiem.png", .30, .38, .50, [], False),
}
PLANTS = {"daisy", "thistle", "fern", "rose", "moss", "nightshade"}
BLOOD, EMBER, INK, MOLTEN = (194, 36, 59), (255, 154, 60), (29, 16, 36), (255, 179, 138)


def crop(f, cx, cy, wf):
    im = Image.open(os.path.join(V, f)).convert("RGB")
    W, H = im.size
    w = wf * W
    h = w * 9 / 16
    x0 = min(max(0, cx * W - w / 2), W - w)
    y0 = min(max(0, cy * H - h / 2), H - h)
    return im.crop((int(x0), int(y0), int(x0 + w), int(y0 + h))).resize((BW, BH), Image.LANCZOS)


def band_mask():
    m = Image.new("L", (BW * 2, BH * 2), 0)
    ImageDraw.Draw(m).polygon([(SLANT * 2, 0), (BW * 2, 0), (BW * 2 - SLANT * 2, BH * 2), (0, BH * 2)], fill=255)
    return m.resize((BW, BH), Image.LANCZOS).filter(ImageFilter.GaussianBlur(1.2))


def thorn_crown(seed=3):
    """Red thorns rising from the bottom edge, drawn at 2x for smooth edges."""
    S = 2
    lay = Image.new("RGBA", (BW * S, BH * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(lay)
    rng = random.Random(seed)
    n = 15
    for i in range(n):
        t = (i + 0.5) / n
        x = (SLANT * (1 - 1.0) + t * (BW - SLANT * 0.2)) * S
        side = abs(t - 0.45) * 2
        h = (70 + 150 * side) * (1.0 if i % 2 == 0 else 0.6) * S
        lean = (t - 0.45) * 90 * S
        w = 15 * S
        base = BH * S + 4
        pts = [(x - w, base), (x + lean * .3 - w * .35, base - h * .55), (x + lean, base - h), (x + lean * .3 + w * .45, base - h * .5), (x + w, base)]
        d.polygon(pts, fill=INK + (255,))
        inner = [(px + (x - px) * 0.18 + (lean * 0.02), py + (base - py) * 0.06) for px, py in pts]
        d.polygon(inner, fill=BLOOD + (255,))
        hl = [inner[0], inner[1], inner[2], ((inner[1][0] + inner[2][0]) / 2 + 3 * S, (inner[1][1] + inner[2][1]) / 2)]
        d.polygon(hl, fill=(225, 90, 70, 255))
    # grinder sparks: ember arcs thrown sideways, falling with gravity, with a soft glow
    sp = Image.new("RGBA", lay.size, (0, 0, 0, 0))
    ds = ImageDraw.Draw(sp)
    for bx, by in ((0.22, 0.78), (0.55, 0.7), (0.86, 0.62)):
        ox, oy = bx * BW * S, by * BH * S
        for _ in range(12):
            d_ = rng.choice([-1, 1])
            ang = rng.uniform(-1.0, 0.35)
            L = rng.uniform(40, 120) * S
            r0 = rng.uniform(4, 25) * S
            x0, y0 = ox + d_ * math.cos(ang) * r0, oy + math.sin(ang) * r0
            x1, y1 = ox + d_ * math.cos(ang) * (r0 + L), oy + math.sin(ang) * (r0 + L) + (L * L) / (900 * S)
            ds.line([(x0, y0), (x1, y1)], fill=EMBER + (255,), width=3 * S)
            ds.line([(x0 + (x1 - x0) * .6, y0 + (y1 - y0) * .6), (x1, y1)], fill=(255, 236, 210, 255), width=3 * S)
    glow = sp.filter(ImageFilter.GaussianBlur(5 * S))
    lay = Image.alpha_composite(lay, glow)
    lay = Image.alpha_composite(lay, sp)
    return lay.resize((BW, BH), Image.LANCZOS)


def fury(img, eyes):
    a = np.asarray(img).astype(np.float32) / 255
    lum = a.mean(axis=2, keepdims=True)
    red = np.array(BLOOD, np.float32) / 255
    # red grade: shadows to Blood Oath, a touch more contrast
    graded = a * 0.62 + (lum * red * 1.25) * 0.38
    graded = np.clip((graded - 0.5) * 1.15 + 0.5, 0, 1)
    out = Image.fromarray((graded * 255).astype(np.uint8))
    # ember rim light on edges
    edges = img.convert("L").filter(ImageFilter.FIND_EDGES).filter(ImageFilter.GaussianBlur(1.5))
    e = np.asarray(edges).astype(np.float32)[..., None] / 255
    o = np.asarray(out).astype(np.float32) / 255
    o = 1 - (1 - o) * (1 - np.clip(e * 1.6, 0, 1) * np.array(EMBER, np.float32) / 255 * 0.55)
    out = Image.fromarray((np.clip(o, 0, 1) * 255).astype(np.uint8)).convert("RGBA")
    # red dome glow from below
    glow = Image.new("RGBA", (BW, BH), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse((-80, BH * 0.45, BW + 80, BH * 1.6), fill=BLOOD + (110,))
    out = Image.alpha_composite(out, glow.filter(ImageFilter.GaussianBlur(40)))
    # eye flare (only where the art has a face)
    if eyes:
        fl = Image.new("RGBA", (BW, BH), (0, 0, 0, 0))
        d = ImageDraw.Draw(fl)
        for x, y in eyes:
            d.ellipse((x - 16, y - 9, x + 16, y + 9), fill=EMBER + (140,))
            d.ellipse((x - 5, y - 3, x + 5, y + 3), fill=(255, 236, 210, 255))
        out = Image.alpha_composite(out, fl.filter(ImageFilter.GaussianBlur(3)))
    out = Image.alpha_composite(out, thorn_crown())
    return out


def main():
    mask = band_mask()
    meta = {"size": [BW, BH], "slant_deg": 15, "slant_px": SLANT, "busts": {},
            "note": "Bust sits inside a slanted band (Blood Oath to Ember Riff for Fury; Eternal Void or Ember for evolution A/B; Thorn Black with a Spectre edge for wild forms). Not on the pixel grid: draw with linear filtering."}
    for k, (f, cx, cy, wf, eyes, has_face) in CROPS.items():
        img = crop(f, cx, cy, wf)
        b = img.convert("RGBA")
        b.putalpha(mask)
        b.save(os.path.join(OUT, f"bust_{k}.webp"), quality=88, method=6)
        entry = {"bust": f"bust_{k}.webp", "source": f"concept-art/plants/v2/{f}", "face": has_face}
        if k in PLANTS:
            fu = fury(img, eyes)
            al = np.minimum(np.asarray(fu)[..., 3], np.asarray(mask))
            fu.putalpha(Image.fromarray(al))
            fu.save(os.path.join(OUT, f"bust_{k}_fury.webp"), quality=88, method=6)
            entry["fury"] = f"bust_{k}_fury.webp"
        meta["busts"][k] = entry
    with open(os.path.join(OUT, "cutins.json"), "w") as fh:
        json.dump(meta, fh, indent=1)
    print("busts:", len(meta["busts"]))


if __name__ == "__main__":
    main()
