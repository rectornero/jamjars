#!/usr/bin/env python3
"""Wire the art desk's cel tier paintings (t3-t5) into assets/quiet/tiers/ (15 Dec).
Usage: python3 tools/wire_tiers.py <species> [...]
Every draw site fits the texture to its rect (battle square, showcase window, card art), so
pixel size never changes the drawn size: we crop to the painted alpha (like the old tight crops)
and cap the long side at 768 px to keep the APK small. t5_cg portraits are not touched.
Old files are backed up once to project files battle-art/_painterly/quiet/tiers/."""
import os, sys, shutil
from PIL import Image
PF = "/mnt/project-files/jamjars/contrary-garden"
CAP = 768
# the art desk names some files by short key
SHORT = {"amp_lily": "lily", "ballad_iris": "iris", "requiem_orchid": "orchid", "riot_poppy": "poppy", "hush_tulip": "tulip"}
for sp in sys.argv[1:]:
    done = []
    for k in (3, 4, 5):
        src = f"{PF}/quiet-art/tiers/{sp}_t{k}.png"
        if not os.path.exists(src):
            src = f"{PF}/quiet-art/tiers/{SHORT.get(sp, sp)}_t{k}.png"
        dst = f"assets/quiet/tiers/{sp}_t{k}.png"
        if not os.path.exists(src):
            continue
        bk = f"{PF}/battle-art/_painterly/quiet/tiers/{sp}_t{k}.png"
        if os.path.exists(dst) and not os.path.exists(bk):
            os.makedirs(os.path.dirname(bk), exist_ok=True)
            shutil.copy2(dst, bk)
        im = Image.open(src).convert("RGBA")
        im = im.crop(im.split()[3].getbbox())
        s = min(1.0, CAP / max(im.size))
        if s < 1.0:
            im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
        im.save(dst, optimize=True)
        done.append(f"t{k} {im.size[0]}x{im.size[1]}")
    print(sp, "->", ", ".join(done) if done else "nothing found")
