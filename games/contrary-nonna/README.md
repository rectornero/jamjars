# Contrary Nonna: Let Her Win

A Jam Jar by Artache. Card night at Nonna's. She has to win. Lose by a little, and don't get caught.

Godot 4.5.1 (GL Compatibility), 1280x720, everything drawn in code. Open `project.godot`, or `godot --path games/contrary-nonna`.

- Tests: `godot --headless --path . -s tests/rules_test.gd`; `xvfb-run godot --path . -s tests/flow_test.gd` (plays a whole evening through the screens).
- Sim: `godot --headless --path . -s tests/sim.gd -- n=300 skill=1.0` (skill=0 plays honestly).
- Screens to PNG: `xvfb-run godot --path . --resolution 1280x720 -s tests/shot.gd -- out=/tmp/shots`.
- Art and sound generators: `python3 tools/make_ui.py`, `python3 tools/make_sfx.py`.
- Windows build: `godot --headless --path . --export-release Windows ../../export/contrary-nonna/ContraryNonna.exe`.

Files: `scripts/rules.gd` (rules, eyebrow, verdict), `bot.gd` (the good grandchild), `evenings.gd`, `lines.gd`, `table.gd` (play screen), `main.gd` (other screens, save, gacha), `art.gd` + `riso.gd` (drawing), `banners.gd` (Biscuit Tin). Decisions: `DECISIONS.md`. Licences: `LICENSES.md`.
