#!/usr/bin/env python3
"""Number-tuning runs (balance thread). python3 tools/balance_tune.py BASE.gd NAME 'old=>new' ... writes tests/balance/NAME.gd"""
import sys, pathlib
ROOT = pathlib.Path(__file__).resolve().parent.parent
base = (ROOT / sys.argv[1]).read_text()
for r in sys.argv[3:]:
    old, new = r.split("=>")
    old = old.encode().decode("unicode_escape"); new = new.encode().decode("unicode_escape")
    assert base.count(old) == 1, ("no single match", old)
    base = base.replace(old, new)
(ROOT / "tests/balance" / (sys.argv[2] + ".gd")).write_text(base)
