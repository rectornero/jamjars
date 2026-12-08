#!/usr/bin/env python3
"""Copy the art desk's finished place paintings and night pictures into the game.
  /mnt/project-files/jamjars/cq-our-place/art/scenes/<id>_<scene>.png -> assets/scenes/   (scene: life, together, rest, seaside, springs)
  /mnt/project-files/jamjars/cq-our-place/art/night/<id>_<place>.png, <id>_before.png, <id>_after.png -> assets/night/
Only final folders are read (never _incoming/ or _on-hold/). People on hold (Nero 8 Dec 20:11: after Aria, Delia and Clem,
hold the others) are skipped unless named on the command line. After copying, run godot --import, then this script
again with --lossy to switch the big paintings to lossy import (keeps the build small), then --import once more."""
import os, re, shutil, sys
ART = "/mnt/project-files/jamjars/cq-our-place/art"
HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
WHO = {"aria", "delia", "clem"} | {a for a in sys.argv[1:] if not a.startswith("--")}
SCENE = re.compile(r"([a-z]+)_(life|together|rest|seaside|springs)\.png")
NIGHT = re.compile(r"([a-z]+)_([a-z0-9_]+)\.png")
n = 0
for sub, rx, dst in [("scenes", SCENE, "assets/scenes"), ("night", NIGHT, "assets/night")]:
    src = os.path.join(ART, sub)
    if not os.path.isdir(src):
        continue
    for f in sorted(os.listdir(src)):
        m = rx.fullmatch(f)
        if not m or m.group(1) not in WHO:
            continue
        out = os.path.join(HERE, dst, f)
        if os.path.exists(out) and os.path.getmtime(out) >= os.path.getmtime(os.path.join(src, f)):
            continue
        shutil.copy2(os.path.join(src, f), out)
        print("copied", sub + "/" + f)
        n += 1
if "--lossy" in sys.argv:
    for d in ["assets/scenes", "assets/night"]:
        for f in os.listdir(os.path.join(HERE, d)):
            if f.endswith(".png.import") and (SCENE.fullmatch(f[:-7]) or d.endswith("night")):
                p = os.path.join(HERE, d, f)
                s = open(p).read()
                if "compress/mode=0" in s:
                    s = s.replace("compress/mode=0", "compress/mode=1").replace("compress/lossy_quality=0.7", "compress/lossy_quality=0.88")
                    open(p, "w").write(s)
                    print("lossy", d + "/" + f)
print("copied", n)
