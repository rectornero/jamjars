#!/usr/bin/env python3
"""Write 'Play Contrary Garden.cmd' for a Windows build split into parts (17 Dec).
Usage: python3 tools/pc_cmd.py <dir with ContraryGarden-windows.zip.part*> <version>
The .cmd joins every part found (part0, part1, ... in number order), so a build that grows a part
never needs the launcher edited by hand again."""
import os, re, sys
d, v = sys.argv[1], sys.argv[2]
parts = sorted((p for p in os.listdir(d) if re.fullmatch(r"ContraryGarden-windows\.zip\.part\d+", p)),
               key=lambda p: int(p.rsplit("part", 1)[1]))
if not parts:
    sys.exit("no parts in " + d)
cmd = "\r\n".join([
    "@echo off",
    f"rem Contrary Garden {v} for PC: card battles, Showcase, story. Wide PC window. Joins the {len(parts)} parts, unpacks and starts it.",
    'cd /d "%~dp0"',
    "if not exist ContraryGarden.exe (",
    "  copy /b " + "+".join(parts) + " ContraryGarden-windows.zip >nul",
    '  powershell -NoProfile -Command "Expand-Archive -Force ContraryGarden-windows.zip ."',
    "  del ContraryGarden-windows.zip",
    ")",
    'start "" ContraryGarden.exe',
    ""])
open(os.path.join(d, "Play Contrary Garden.cmd"), "w", newline="").write(cmd)
print(f"cmd joins {len(parts)} parts")
