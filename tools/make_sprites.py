"""Build Contrary Garden's pixel sprites, Fury crown, tileset and FX sheets (studio-owned, drawn in code).

Run: python3 tools/make_sprites.py
Out: games/contrary-garden/assets/sprites/*.png + sprites.json, assets/tiles/garden_tiles.png + tiles.json
Native sizes: plant frames 48x48 (feet at 24,46), tiles 41x41. Draw everything at 2x with nearest filtering.
"""
import json
import math
import os
import random
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
from pixkit import Frame, P, INK, mix, outline_all  # noqa: E402
from plantart import draw, PLANTS, FLOWERS, spiky_ring  # noqa: E402

ROOT = os.path.join(os.path.dirname(__file__), "..", "games", "contrary-garden", "assets")
SPR = os.path.join(ROOT, "sprites")
TIL = os.path.join(ROOT, "tiles")
os.makedirs(SPR, exist_ok=True)
os.makedirs(TIL, exist_ok=True)
FW = 48
FOOT = (24, 46)

# ---------------------------------------------------------------- post effects on a finished frame
def shift(img, dx, dy):
    out = np.zeros_like(img)
    h, w = img.shape[:2]
    xs, xd = (slice(0, w - dx), slice(dx, w)) if dx >= 0 else (slice(-dx, w), slice(0, w + dx))
    ys, yd = (slice(0, h - dy), slice(dy, h)) if dy >= 0 else (slice(-dy, h), slice(0, h + dy))
    out[yd, xd] = img[ys, xs]
    return out


def rotate_foot(img, deg):
    im = Image.fromarray(img, "RGBA")
    im = im.rotate(-deg, resample=Image.NEAREST, center=FOOT)
    return np.array(im)


def tint(img, col, t):
    out = img.copy()
    a = out[..., 3] > 0
    out[a, :3] = (out[a, :3] * (1 - t) + np.array(col[:3]) * t).astype(np.uint8)
    return out


def fade(img, a):
    out = img.copy()
    out[..., 3] = (out[..., 3] * a).astype(np.uint8)
    return out


def sink(img, dy):
    """Slide down into the soil: everything below the foot line is cut."""
    out = shift(img, 0, dy)
    out[FOOT[1] + 1:, :, 3] = 0
    return out


# ---------------------------------------------------------------- animations
PLANT_ANIMS = [  # name, fps, loop, frames as (pose, post)
    ("idle", 6, True, [({"hx": -1}, {}), ({"hx": 0, "bob": 1}, {}), ({"hx": 1}, {}), ({"hx": 0, "bob": 1}, {})]),
    ("hover", 8, True, [({"weapon": 1, "bristle": True, "hx": 1}, {}), ({"weapon": .85, "bristle": True, "hx": 1, "bob": 1}, {})]),
    ("lunge", 12, False, [({"weapon": .4, "hx": -1, "face": "fury"}, {"dx": -3}), ({"weapon": 1, "hx": 2, "face": "fury", "bristle": True}, {"dx": 5}),
                          ({"weapon": 1, "hx": 3, "face": "fury", "bristle": True, "spin": .4}, {"dx": 8}), ({"weapon": .4, "hx": 1}, {"dx": 2})]),
    ("hit", 10, False, [({"face": "hurt", "hx": -2}, {"dx": -3, "tint": ("spectre", .55)}), ({"face": "hurt", "hx": -1}, {"dx": -1})]),
    ("fury", 10, True, [({"face": "fury", "bristle": True, "weapon": .6, "hx": -1}, {}), ({"face": "fury", "bristle": True, "weapon": .7, "hx": 1, "bob": 1}, {}),
                        ({"face": "fury", "bristle": True, "weapon": .6, "hx": -1}, {}), ({"face": "fury", "bristle": True, "weapon": .8, "hx": 1, "bob": 1}, {})]),
    ("wilt", 4, False, [({"face": "wilt", "droop": .35}, {"desat": .15}), ({"face": "wilt", "droop": .7, "bob": 1}, {"desat": .3}), ({"face": "wilt", "droop": 1, "bob": 1}, {"desat": .45})]),
    ("death", 8, False, [({"face": "dead", "droop": .5}, {"rot": 15, "desat": .3}), ({"face": "dead", "droop": .8}, {"rot": 45, "desat": .4}),
                         ({"face": "dead", "droop": 1}, {"rot": 60, "sink": 8, "desat": .5}), ({"face": "dead", "droop": 1}, {"rot": 70, "sink": 20, "desat": .6, "alpha": .6})]),
]
FLOWER_ANIMS = {
    "S": [("bud_idle", 4, True, [({}, {}), ({"bob": 1}, {})])],
    "BL": [
        ("bloom_idle", 6, True, [({"hx": -1}, {}), ({"bob": 1, "open": .3}, {}), ({"hx": 1}, {}), ({"bob": 1, "open": .3}, {})]),
        ("silenced", 3, True, [({"face": "hush", "droop": .4}, {"desat": .3}), ({"face": "hush", "droop": .5, "bob": 1}, {"desat": .3})]),
        ("anthem", 8, True, [({"face": "sing", "open": .2}, {}), ({"face": "sing", "open": 1, "bob": 1, "hx": -1}, {}),
                             ({"face": "sing", "open": .5}, {}), ({"face": "sing", "open": 1, "bob": 1, "hx": 1}, {})]),
    ],
}


def frame(species, form, pose, post):
    img = draw(species, form, pose)
    if "desat" in post:
        img = tint(img, P["bruise"], post["desat"])
    if "rot" in post:
        img = rotate_foot(img, post["rot"])
    if "sink" in post:
        img = sink(img, post["sink"])
    if "dx" in post:
        img = shift(img, post["dx"], 0)
    if "tint" in post:
        img = tint(img, P[post["tint"][0]], post["tint"][1])
    if "alpha" in post:
        img = fade(img, post["alpha"])
    return img


def sheet(rows, cols=4):
    out = np.zeros((FW * len(rows), FW * cols, 4), np.uint8)
    for r, imgs in enumerate(rows):
        for c, im in enumerate(imgs):
            out[r * FW:(r + 1) * FW, c * FW:(c + 1) * FW] = im
    return out


def save(arr, path):
    Image.fromarray(arr, "RGBA").save(path, optimize=True)


meta = {"frame": [FW, FW], "foot": list(FOOT), "draw_scale": 2, "filter": "nearest", "faces": "on by default (Nero 7 Dec)",
        "facing": "right; flip_h for plants facing left", "plants": {}, "flowers": {}, "overlays": {}, "fx": {}}

GAME_SPECIES = {"daisy": "daisy", "fern": "fern", "thistle": "thistle", "rose": "rose", "moss": "moss", "nightshade": "nightshade",
                "lily": "amp_lily", "poppy": "riot_poppy", "tulip": "hush_tulip", "iris": "ballad_iris", "orchid": "requiem_orchid"}

for sp in PLANTS:
    meta["plants"][sp] = {}
    for form in ["S", "A", "B", "AF", "BF", "W"]:
        rows, anims = [], {}
        for r, (name, fps, loop, frames) in enumerate(PLANT_ANIMS):
            rows.append([frame(sp, form, dict(p), post) for p, post in frames])
            anims[name] = {"row": r, "frames": len(frames), "fps": fps, "loop": loop}
        fn = f"plant_{sp}_{form}.png"
        save(sheet(rows), os.path.join(SPR, fn))
        meta["plants"][sp][form] = {"file": fn, "anims": anims}

for sp in sorted(FLOWERS):
    meta["flowers"][GAME_SPECIES[sp]] = {}
    for form in ["S", "BL"]:
        rows, anims = [], {}
        for r, (name, fps, loop, frames) in enumerate(FLOWER_ANIMS[form]):
            rows.append([frame(sp, form, dict(p), post) for p, post in frames])
            anims[name] = {"row": r, "frames": len(frames), "fps": fps, "loop": loop}
        fn = f"flower_{GAME_SPECIES[sp]}_{form}.png"
        save(sheet(rows), os.path.join(SPR, fn))
        meta["flowers"][GAME_SPECIES[sp]][form] = {"file": fn, "anims": anims}


# ---------------------------------------------------------------- Fury thorn crown (Nero 15:05: red aura with sparks)
# Rooted thorns rising from the soil, Blood Oath with Thorn Black outline, a ground glow and a faint dome.
# Not a flame shape on the body, no lightning, no gold or blue (licensing check LIC-031).
def crown_layers(level, f):
    rng = random.Random(level * 31 + f * 7)
    n = {1: 5, 2: 9, 3: 13}[level]
    hmax = {1: 13, 2: 19, 3: 27}[level]
    grow = [0.85, 1.0, 0.95, 1.0][f]
    back, front = Frame(), Frame()
    # faint dome and ground glow (back layer)
    dome = Frame()
    dome.flat([("ell", 24, 30, 18, 17)], P["blood"])
    back.img[dome.img[..., 3] > 0] = (*P["blood"][:3], int(255 * (0.10 + 0.05 * level)))
    glow = Frame()
    glow.flat([("ell", 24, 45, 18 + level, 3 + (level > 1))], P["blood"])
    m = glow.img[..., 3] > 0
    back.img[m] = (*mix(P["blood"], P["ember"], 0.25)[:3], int(255 * 0.55))
    # spikes on a ring around the foot (seen in perspective): back half behind the plant, front half short and in front
    spikes = []
    for i in range(n):
        ang = math.pi * 2 * (i + 0.5) / n + math.pi / 2
        bx, by = 24 + math.cos(ang) * 16, 43 + math.sin(ang) * 3.5
        side = abs(math.cos(ang))
        frontish = math.sin(ang) > 0.2
        h = hmax * (0.45 + 0.55 * side) * grow * (0.45 if frontish else 1.0)
        spikes.append((by, bx, h, math.cos(ang), frontish))
    for by, bx, h, c, frontish in sorted(spikes):
        lean = c * 5
        w = 2.4
        pts = [(bx - w, by), (bx + lean * .25 - .8, by - h * .55), (bx + lean, by - h), (bx + lean * .25 + 1, by - h * .5), (bx + w, by)]
        target = front if frontish else back
        target.part([("poly", pts)], P["blood"], light=mix(P["blood"], P["ember"], .35), dark=mix(P["blood"], INK, .4))
        if h > 9:  # a barb halfway up, pointing out
            d = 1 if c > 0 else -1
            target.px(bx + lean * .35 + d * 2, by - h * .45, P["blood"])
            target.px(bx + lean * .35 + d * 3, by - h * .45 - 1, INK)
    # grinder sparks thrown sideways (level 2+)
    if level >= 2:
        for k in range(4 if level == 2 else 8):
            d = -1 if k % 2 else 1
            x = 24 + d * (12 + rng.random() * 10 + f * 2)
            y = 30 + rng.random() * 12 + f * 1.5
            front.px(x, y, P["ember"]); front.px(x + d, y, P["molten"]); front.px(x, y + 1, P["ember"])
            front.px(x - d, y + 1, INK); front.px(x - d, y, INK); front.px(x + d * 2, y - 1, P["ember"])
    return back.img, front.img


crown_back = np.zeros((FW * 3, FW * 4, 4), np.uint8)
crown_front = np.zeros_like(crown_back)
for lv in (1, 2, 3):
    for f in range(4):
        b, fr_ = crown_layers(lv, f)
        crown_back[(lv - 1) * FW:lv * FW, f * FW:(f + 1) * FW] = b
        crown_front[(lv - 1) * FW:lv * FW, f * FW:(f + 1) * FW] = fr_
save(crown_back, os.path.join(SPR, "fury_crown_back.png"))
save(crown_front, os.path.join(SPR, "fury_crown_front.png"))
meta["overlays"]["fury_crown"] = {"back": "fury_crown_back.png", "front": "fury_crown_front.png", "rows": "Fury 1, 2, 3", "frames": 4, "fps": 8,
                                  "note": "Draw back under the plant and front over it, same position as the plant frame. Grow in over 150 ms on each Fury gain; sink when spent."}


# ---------------------------------------------------------------- FX: evolution cocoon, lightning, fury pips, scar rivet
def cocoon(f):
    fr = Frame()
    k = (f + 1) / 4
    for i in range(int(3 + f * 2)):
        y = 44 - i * 7 * k
        fr.part([("line", 10 + (i % 2) * 4, y, 38 - (i % 2) * 4, y - 6, 2)], P["abyss"], light=P["bruise"])
        fr.px(24, y - 3, P["bone"])
    if f >= 2:
        fr.flat([("ell", 24, 26, 3, 3)], P["void"])
    if f == 3:
        for a in range(0, 360, 45):
            fr.px(24 + math.cos(math.radians(a)) * 16, 26 + math.sin(math.radians(a)) * 16, P["spectre"])
    outline_all(fr.img)
    return fr.img


def bolt(f):
    fr = Frame(24, 96)
    if f < 3:
        rng = random.Random(5 + f)
        x, y = 12, 0
        pts = []
        while y < 92:
            nx = min(20, max(4, x + rng.choice([-4, -3, 3, 4])))
            pts.append((x, y, nx, y + 8))
            x, y = nx, y + 8
        for x0, y0, x1, y1 in pts:
            fr.part([("line", x0, y0, x1, y1, 3 if f == 1 else 2)], P["void"], light=P["spectre"], dark=P["void"])
        for x0, y0, x1, y1 in pts:
            fr.flat([("line", x0, y0, x1, y1, 1)], P["spectre"])
    else:
        fr.flat([("ell", 12, 90, 10, 4)], (*P["void"][:3], 160))
    return fr.img


coc = np.zeros((FW, FW * 4, 4), np.uint8)
for f in range(4):
    coc[:, f * FW:(f + 1) * FW] = cocoon(f)
save(coc, os.path.join(SPR, "fx_evolve_cocoon.png"))
bl = np.zeros((96, 24 * 4, 4), np.uint8)
for f in range(4):
    bl[:, f * 24:(f + 1) * 24] = bolt(f)
save(bl, os.path.join(SPR, "fx_evolve_bolt.png"))
# small icons, 9x9: fury pip (a red thorn), scar rivet, abstain skull
icons = np.zeros((9, 27, 4), np.uint8)
pip = Frame(9, 9); pip.part([("poly", [(2, 8), (4.5, 0), (7, 8)])], P["blood"], light=P["ember"])
riv = Frame(9, 9); riv.part([("ell", 4, 4, 3, 3)], P["chrome"], light=P["ghost"], dark=P["stone2"])
sk = Frame(9, 9); sk.part([("ell", 4, 4, 3.5, 3)], P["bone"], light=P["ghost"]); sk.px(3, 4, INK); sk.px(5, 4, INK); sk.px(4, 6, INK)
for i, f in enumerate((pip, riv, sk)):
    icons[:, i * 9:(i + 1) * 9] = f.img
save(icons, os.path.join(SPR, "icons_9.png"))
meta["fx"] = {
    "evolve_cocoon": {"file": "fx_evolve_cocoon.png", "frame": [48, 48], "frames": 4, "fps": 8, "note": "Beat 2 of the evolution show, over the plant."},
    "evolve_bolt": {"file": "fx_evolve_bolt.png", "frame": [24, 96], "frames": 4, "fps": 16, "note": "Beat 3 strike; bottom of the bolt on the plant's foot."},
    "icons": {"file": "icons_9.png", "frame": [9, 9], "names": ["fury_pip", "scar_rivet", "abstain_skull"]},
}


# ---------------------------------------------------------------- tileset (41x41 = CELL 82 at 2x)
TW = 41


def soil_tile(base, seed, crack=False, tilled=True):
    rng = random.Random(seed)
    fr = Frame(TW, TW)
    fr.img[:, :] = base
    dark = mix(base, INK, .25)
    lite = mix(base, P["peach"], .18)
    if tilled:
        for y in range(6, TW, 8):
            for x in range(1, TW - 1):
                if rng.random() < .85:
                    fr.px(x, y, dark, False)
                    if rng.random() < .5:
                        fr.px(x, y - 1, lite, False)
    for _ in range(10):  # pebbles and bone bits
        x, y = rng.randrange(2, TW - 2), rng.randrange(2, TW - 2)
        c = rng.choice([P["stone"], P["bone"], dark, lite])
        fr.px(x, y, c, False)
        if c == P["bone"]:
            fr.px(x + 1, y, c, False)
    if crack:
        x, y = 20, 2
        while y < TW - 2:
            fr.px(x, y, INK, False); fr.px(x + 1, y, P["void"] if y % 5 == 0 else INK, False)
            x += rng.choice([-1, 0, 1]); y += 1
            if y % 9 == 0:
                bx = x
                for k in range(5):
                    bx += rng.choice([-1, 1]); fr.px(bx, y + k // 2, INK, False)
    # 1 px gap lines like the game's grow(-2), shaded
    fr.img[0, :] = mix(base, INK, .45); fr.img[:, 0] = mix(base, INK, .45)
    fr.img[TW - 1, :] = mix(base, P["peach"], .25); fr.img[:, TW - 1] = mix(base, P["peach"], .25)
    return fr.img


def stone_tile():
    fr = Frame(TW, TW)
    fr.part([("poly", [(6, 36), (8, 18), (15, 8), (27, 7), (34, 16), (36, 36)])], P["stone"], light=P["chrome"], dark=P["stone2"])
    fr.part([("poly", [(15, 16), (22, 11), (27, 18), (21, 24)])], P["stone2"], light=P["stone"])
    for x, y in ((12, 28), (29, 26), (20, 32)):
        fr.px(x, y, P["stone2"], False)
    for x in range(8, 35, 5):  # moss at the foot
        fr.px(x, 35, P["hedge"], False); fr.px(x + 1, 35, P["mint"], False)
    outline_all(fr.img)
    return fr.img


def grave_tile():
    fr = Frame(TW, TW)
    fr.flat([("ell", 20, 36, 14, 3)], mix(P["soil2"], INK, .3))
    fr.part([("poly", [(11, 36), (11, 14), (14, 9), (20, 7), (26, 9), (29, 14), (29, 36)])], P["stone"], light=P["chrome"], dark=P["stone2"])
    # little goat skull carved on it
    fr.part([("ell", 20, 18, 4, 3.5)], P["bone"], light=P["ghost"], outline=False)
    fr.px(19, 18, INK, False); fr.px(21, 18, INK, False); fr.px(20, 20, INK, False)
    for d in (-1, 1):
        fr.px(20 + d * 4, 15, P["bone"], False); fr.px(20 + d * 5, 14, P["bone"], False); fr.px(20 + d * 6, 14, INK, False)
    for y in (26, 29, 32):
        for x in range(15, 26):
            if (x + y) % 3:
                fr.px(x, y, P["stone2"], False)
    outline_all(fr.img)
    return fr.img


def frost_tile():
    fr = Frame(TW, TW)
    fr.img[:, :] = (*P["frost"][:3], 50)
    rng = random.Random(9)
    for x in range(0, TW, 5):  # icicles hanging from the top
        L = rng.randrange(3, 8)
        for y in range(L):
            fr.px(x + 2, y, P["rime"] if y < L - 1 else P["frost"], False)
    for _ in range(14):
        fr.px(rng.randrange(TW), rng.randrange(8, TW), P["rime"], False)
    return fr.img


def hover_tile(col=None, w=2):
    col = col or P["lilac"]
    fr = Frame(TW, TW)
    for i in range(w):
        fr.img[i, :] = col; fr.img[TW - 1 - i, :] = col; fr.img[:, i] = col; fr.img[:, TW - 1 - i] = col
    for x, y in ((0, 0), (TW - 1, 0), (0, TW - 1), (TW - 1, TW - 1)):  # thorn corners
        for k in range(5):
            fr.px(x + (k if x == 0 else -k), y + (k if y == 0 else -k), INK, False)
    fr.img[w:TW - w, w:TW - w] = (*col[:3], 40)
    return fr.img


def ripple_tile(f):
    fr = Frame(TW, TW)
    r = 4 + f * 5
    a = [255, 230, 170, 90][f]
    m = fr.mask([("ell", 20, 20, r, r)]) & ~fr.mask([("ell", 20, 20, max(0, r - 2), max(0, r - 2))])
    fr.img[m] = (*P["mint"][:3], a)
    return fr.img


def hedge_tile(vertical=False):
    fr = Frame(TW, 12)
    fr.img[:, :] = P["hedge"]
    rng = random.Random(4)
    for x in range(TW):
        fr.px(x, 0, P["mint"] if x % 3 else P["hedge"], False)
        fr.px(x, 11, P["blade"], False)
    for x in range(1, TW, 6):  # bone thorns sticking up
        fr.px(x, 0, P["bone"], False); fr.px(x + 1, 1, P["bone"], False)
    for _ in range(18):
        fr.px(rng.randrange(TW), rng.randrange(2, 10), rng.choice([P["blade"], P["mint"]]), False)
    img = fr.img
    if vertical:
        img = np.ascontiguousarray(np.rot90(img, 1))
    return img


def fence_tile(vertical=False):
    fr = Frame(TW, 26)
    for x in (4, 20, 36):  # bone pickets with spikes
        fr.part([("poly", [(x - 2, 25), (x - 2, 6), (x, 1), (x + 2, 6), (x + 2, 25)])], P["bone"], light=P["ghost"], dark=P["stone"])
    fr.part([("line", 0, 12, 40, 12, 2)], P["abyss"], light=P["bruise"])
    fr.part([("line", 0, 20, 40, 20, 2)], P["abyss"], light=P["bruise"])
    fr.part([("ell", 20, 8, 3.5, 3)], P["bone"], light=P["ghost"])  # skull on the middle post
    fr.px(19, 8, INK, False); fr.px(21, 8, INK, False)
    img = fr.img
    if vertical:
        img = np.ascontiguousarray(np.rot90(img, 1))
    return img


tiles = [
    ("soil_a", soil_tile(P["soil"], 1)), ("soil_b", soil_tile(P["soil2"], 2)), ("soil_a2", soil_tile(P["soil"], 3)), ("soil_b2", soil_tile(P["soil2"], 4)),
    ("soil_cracked", soil_tile(P["soil"], 5, crack=True)), ("path", soil_tile(P["bone"], 6, tilled=False)),
    ("stone", stone_tile()), ("grave", grave_tile()), ("frost", frost_tile()), ("hover", hover_tile()),
    ("preview_ripple", hover_tile(P["lilac"], 1)), ("ripple_0", ripple_tile(0)), ("ripple_1", ripple_tile(1)), ("ripple_2", ripple_tile(2)), ("ripple_3", ripple_tile(3)),
]
COLS = 6
rows_n = (len(tiles) + COLS - 1) // COLS
ts = np.zeros((rows_n * TW, COLS * TW, 4), np.uint8)
tmeta = {"tile": [TW, TW], "draw_scale": 2, "filter": "nearest", "tiles": {}, "strips": {}}
for i, (name, im) in enumerate(tiles):
    r, c = divmod(i, COLS)
    ts[r * TW:(r + 1) * TW, c * TW:(c + 1) * TW] = im
    tmeta["tiles"][name] = {"col": c, "row": r}
save(ts, os.path.join(TIL, "garden_tiles.png"))
save(hedge_tile(), os.path.join(TIL, "hedge_h.png")); save(hedge_tile(True), os.path.join(TIL, "hedge_v.png"))
save(fence_tile(), os.path.join(TIL, "fence_h.png")); save(fence_tile(True), os.path.join(TIL, "fence_v.png"))
tmeta["strips"] = {"hedge_h": "hedge_h.png (41x12, repeats along the plot frame)", "hedge_v": "hedge_v.png (12x41)",
                   "fence_h": "fence_h.png (41x26, Sister Vex's north border)", "fence_v": "fence_v.png (26x41, Grimgor's east border)"}
tmeta["notes"] = {"soil": "Checker soil_a/soil_b like the current (x+y)%2; *2 variants break repetition.",
                  "soil_cracked": "Evolution beat 1 (tremble).", "stone/grave": "Objects on transparent, drawn over soil.",
                  "frost": "Overlay for the Long Frost.", "hover": "Thorn Lilac hover frame.", "preview_ripple": "Thin pulse on ripple tiles while hovering a gesture.",
                  "ripple_0..3": "Ripple ring, 60 ms per frame, played on each tile in turn (drum fill)."}

with open(os.path.join(SPR, "sprites.json"), "w") as f:
    json.dump(meta, f, indent=1)
with open(os.path.join(TIL, "tiles.json"), "w") as f:
    json.dump(tmeta, f, indent=1)
print("sprites:", len(os.listdir(SPR)), "tiles:", len(os.listdir(TIL)))
