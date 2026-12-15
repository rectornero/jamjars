#!/usr/bin/env python3
"""Copy the art desk's cel UI art into the game (15 Dec). Usage: python3 tools/wire_ui.py [relpath ...]
Source: project files quiet-art/cel/ui/<relpath> (relpath as under assets/, e.g. battle/cards/frost.jpg).
With no args, copies every file found there. JPGs are re-saved at q88; PNGs copied as they are.
Old files are backed up once to project files battle-art/_painterly/<relpath>."""
import os, sys, shutil, glob
from PIL import Image
PF = "/mnt/project-files/jamjars/contrary-garden"
SRC = f"{PF}/quiet-art/cel/ui"
rels = sys.argv[1:] or sorted(os.path.relpath(p, SRC) for p in glob.glob(f"{SRC}/**/*.*", recursive=True) if not p.endswith(".import") and not any(seg.startswith("_") for seg in os.path.relpath(p, SRC).split(os.sep)))
for rel in rels:
    src, dst = f"{SRC}/{rel}", f"assets/{rel}"
    if not os.path.exists(src):
        print("missing", rel); continue
    bk = f"{PF}/battle-art/_painterly/{rel}"
    if os.path.exists(dst) and not os.path.exists(bk):
        os.makedirs(os.path.dirname(bk), exist_ok=True); shutil.copy2(dst, bk)
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    if rel.endswith(".jpg"):
        Image.open(src).convert("RGB").save(dst, quality=88)
    else:
        shutil.copy2(src, dst)
    print("wired", rel, Image.open(dst).size)
