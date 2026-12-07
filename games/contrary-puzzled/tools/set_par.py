"""Runs tests/solve.gd and writes each room's shortest solution length into scripts/levels.gd as par.
Run from the jar folder: python3 tools/set_par.py"""
import re, subprocess
out = subprocess.run(["godot", "--headless", "--path", ".", "-s", "tests/solve.gd"], capture_output=True, text=True).stdout
src = open("scripts/levels.gd").read()
for m in re.finditer(r"^\s*\d+ (.+?)\s+(OK |BAD)\s+moves=(\d+)", out, re.M):
    name, ok, moves = m.group(1).strip(), m.group(2), int(m.group(3))
    print(name, ok.strip(), moves)
    if ok.strip() == "OK":
        src = re.sub(r'("name": "%s",\n\t\t"par": )\d+' % re.escape(name), r"\g<1>%d" % moves, src)
open("scripts/levels.gd", "w").write(src)
