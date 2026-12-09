#!/usr/bin/env python3
"""Copy art desk outfits into the game: /mnt/project-files/jamjars/cq-our-place/outfits/<id>/ -> assets/figures/outfits/<id>/.
Pajama sheets <id>_pajama_<variant>.png (neutral only) become <id>_pajamas-<variant>_neutral.png, the name scripts/outfits.gd reads;
<id>_pajama_<mood>.png (one set in four moods) become <id>_pajamas-neat_<mood>.png."""
import os, re, shutil, sys
SRC = "/mnt/project-files/jamjars/cq-our-place/outfits"
DST = os.path.join(os.path.dirname(__file__), "..", "assets", "figures", "outfits")
# Only sets that passed the art desk gate (gate/nero_ok.txt: "<id> <outfit>") or were accepted before the gate (8 Dec).
PREGATE = {"lanternmarket", "offduty", "galley", "stargazing", "workshop", "rainy", "festival", "deck", "cosyknit", "seaside", "pajama"}
# Sets Nero dropped: never copied, and removed from the game if they were.
DROPPED = {"aria galley", "aria lanternmarket"}   # galley: Nero 8 Dec 19:52 "not really interesting"; lanternmarket: the old pre-style set, replaced by the gated "lantern" (9 Dec)
MOODS = {"neutral", "bright", "flustered", "dozing"}
OK_FILE = "/mnt/project-files/jamjars/_art-desk/gate/nero_ok.txt"
ok = set()
if os.path.exists(OK_FILE):
    ok = {l.strip() for l in open(OK_FILE) if l.strip()}
n = 0
skipped = set()
for pid in sorted(os.listdir(SRC)):
    d = os.path.join(SRC, pid)
    if not os.path.isdir(d):
        continue
    for f in sorted(os.listdir(d)):
        if not f.endswith(".png"):
            continue
        outfit = f[len(pid) + 1:].split("_")[0]
        if f"{pid} {outfit}" in DROPPED:
            for old in os.listdir(os.path.join(DST, pid)) if os.path.isdir(os.path.join(DST, pid)) else []:
                if old.startswith(f"{pid}_{outfit}_"):
                    os.remove(os.path.join(DST, pid, old))
            continue
        if outfit not in PREGATE and f"{pid} {outfit}" not in ok:
            skipped.add(f"{pid} {outfit}")
            continue
        m = re.fullmatch(pid + r"_pajama_([a-z]+)\.png", f)
        out = f
        if m and m.group(1) in MOODS:     # one pajama set drawn in the four moods (Clem, 9 Dec): her "neat" set
            out = f"{pid}_pajamas-neat_{m.group(1)}.png"
        elif m:
            out = f"{pid}_pajamas-{m.group(1)}_neutral.png"
        os.makedirs(os.path.join(DST, pid), exist_ok=True)
        shutil.copy2(os.path.join(d, f), os.path.join(DST, pid, out))
        n += 1
print("copied", n, "held until gated:", sorted(skipped))
