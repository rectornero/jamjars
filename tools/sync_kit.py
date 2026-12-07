#!/usr/bin/env python3
"""Copy the shared Jam Jars kit (kit/addons/jj_kit) into every jar, or check that copies match.

  python tools/sync_kit.py            copy into every games/*/ that has addons/jj_kit or project.godot
  python tools/sync_kit.py contrary-garden   copy into one jar
  python tools/sync_kit.py --check    exit 1 if any jar's copy differs from kit/

Godot can't load files outside a project folder, so each jar keeps a copy. kit/ is the source of truth:
edit there, then sync. Never edit a jar's copy by hand.
"""
import filecmp
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "kit" / "addons" / "jj_kit"


def files(d: Path):
    return sorted(p.relative_to(d) for p in d.rglob("*") if p.is_file() and p.suffix != ".uid")


def differs(dst: Path) -> bool:
    if not dst.exists() or files(SRC) != files(dst):
        return True
    return any(not filecmp.cmp(SRC / f, dst / f, shallow=False) for f in files(SRC))


def main(argv):
    check = "--check" in argv
    names = [a for a in argv if not a.startswith("--")]
    games = [ROOT / "games" / n for n in names] if names else [p.parent for p in (ROOT / "games").glob("*/project.godot")]
    bad = 0
    for g in games:
        dst = g / "addons" / "jj_kit"
        if check:
            if dst.exists() and differs(dst):
                print(f"DIFFERS: {dst.relative_to(ROOT)}")
                bad += 1
            continue
        if names or dst.exists():
            if dst.exists():
                shutil.rmtree(dst)
            shutil.copytree(SRC, dst, ignore=shutil.ignore_patterns("*.uid"))
            print(f"synced {dst.relative_to(ROOT)}")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
