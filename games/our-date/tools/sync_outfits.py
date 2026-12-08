#!/usr/bin/env python3
"""Copy art desk outfits into the game: /mnt/project-files/jamjars/cq-our-place/outfits/<id>/ -> assets/figures/outfits/<id>/.
Pajama sheets <id>_pajama_<variant>.png (neutral only) become <id>_pajamas-<variant>_neutral.png, the name scripts/outfits.gd reads."""
import os, re, shutil, sys
SRC = "/mnt/project-files/jamjars/cq-our-place/outfits"
DST = os.path.join(os.path.dirname(__file__), "..", "assets", "figures", "outfits")
n = 0
for pid in sorted(os.listdir(SRC)):
    d = os.path.join(SRC, pid)
    if not os.path.isdir(d):
        continue
    for f in sorted(os.listdir(d)):
        if not f.endswith(".png"):
            continue
        m = re.fullmatch(pid + r"_pajama_([a-z]+)\.png", f)
        out = f"{pid}_pajamas-{m.group(1)}_neutral.png" if m else f
        os.makedirs(os.path.join(DST, pid), exist_ok=True)
        shutil.copy2(os.path.join(d, f), os.path.join(DST, pid, out))
        n += 1
print("copied", n)
