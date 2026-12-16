#!/usr/bin/env python3
"""Wire the art desk's cel-style plant art into the game (Nero 15 Dec 00:13, rollout A).
Usage: python3 tools/wire_cel.py <species> [...]
Reads project files quiet-art/cel/<sp>_card.(jpg|png) + <sp>_model_{S,B,BF}.png (thistle: style-pilot).
Writes assets/merch/cards/<sp>.jpg (1024x1536 q90) and assets/models/<sp>_{S,B,BF}.png at 384x384,
each stage at the old model's height and footprint (bottom at 186/192, centred), so the field
reads the same. Flowers write models/flowers_<sp>_{S,BL}.png (S <- S, BL <- BF).
Old painterly files are backed up once to project files battle-art/_painterly/."""
import os, sys, shutil
from PIL import Image
PF = "/mnt/project-files/jamjars/contrary-garden"
FLOWERS = {"amp_lily", "requiem_orchid", "hush_tulip", "ballad_iris", "riot_poppy", "sunflower", "daisy"}
OUT = 384
# Project storage filled up on 15 Dec: the art desk also delivers to git (art-out/cel on its branch).
# Set CEL_DIR to an extracted copy; it is searched first.
EXTRA = os.environ.get("CEL_DIR", "")
def src(sp, name):
    if EXTRA:
        for ext in ("png", "jpg"):
            p = f"{EXTRA}/{sp}_{name}.{ext}"
            if os.path.exists(p):
                return p
    for d in ("quiet-art/cel", "quiet-art/style-pilot"):
        for ext in ("png", "jpg"):
            p = f"{PF}/{d}/{sp}_{name}.{ext}"
            if os.path.exists(p):
                if sp == "thistle" and name == "card" and d.endswith("pilot"):
                    p = f"{PF}/{d}/thistle_card_scene.png"
                return p
    return None
def backup(path):
    bk = f"{PF}/battle-art/_painterly/{path.replace('assets/', '')}"
    if os.path.exists(path) and not os.path.exists(bk):
        os.makedirs(os.path.dirname(bk), exist_ok=True)
        shutil.copy2(path, bk)
def model(srcp, old, dst):
    im = Image.open(srcp).convert("RGBA")
    im = im.crop(im.split()[3].getbbox())
    if os.path.exists(old):
        ob = Image.open(old).split()[3].getbbox()
        oh, ow = ob[3] - ob[1], ob[2] - ob[0]
    else:
        oh, ow = 170, 150
    k = OUT / 192.0
    sc = min(oh * k / im.height, max(ow, 60) * k * 1.15 / im.width)
    im = im.resize((max(1, round(im.width * sc)), max(1, round(im.height * sc))), Image.LANCZOS)
    can = Image.new("RGBA", (OUT, OUT), (0, 0, 0, 0))
    can.alpha_composite(im, (OUT // 2 - im.width // 2, round(186 * k) - im.height))
    can.save(dst)
def wire(sp):
    done = []
    c = src(sp, "card")
    if c:
        dst = f"assets/merch/cards/{sp}.jpg"
        backup(dst)
        Image.open(c).convert("RGB").resize((1024, 1536), Image.LANCZOS).save(dst, quality=90)
        done.append(dst)
    flower = sp in FLOWERS and os.path.exists(f"assets/models/flowers_{sp}_S.png")
    stages = [("S", "S"), ("BF", "BL")] if flower else [("S", "S"), ("B", "B"), ("BF", "BF"), ("A", "A"), ("AF", "AF"), ("W", "W")]
    for st, out in stages:
        m = src(sp, f"model_{st}")
        if not m:
            continue
        dst = f"assets/models/flowers_{sp}_{out}.png" if flower else f"assets/models/{sp}_{out}.png"
        backup(dst)
        model(m, f"{PF}/battle-art/_painterly/{dst.replace('assets/', '')}" if os.path.exists(f"{PF}/battle-art/_painterly/{dst.replace('assets/', '')}") else dst, dst)
        done.append(dst)
    print(sp, "->", ", ".join(done) if done else "nothing found")
for s in sys.argv[1:]:
    wire(s)
