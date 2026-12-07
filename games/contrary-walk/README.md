# Contrary Walk

A Jam Jar. Ned Lark walks the same street every day: past Mrs. Pell's roses, the bakery, the Committee Hall, Bea's chalk drawings, to the pond and back. It is very boring. Then the pieces start to fit, and Linden Row stops being pastel.

- Engine: Godot 4.5.1, GL Compatibility, 1280x720. Everything is drawn in code (hand-drawn rules in `scripts/sketch.gd`).
- Run: `godot --path games/contrary-walk`
- Tests: `godot --headless --path . -s tests/sim.gd`, `godot --headless --path . -s tests/play_test.gd`, screens `xvfb-run godot --path . -s tests/shot.gd -- out=/tmp/cw`
- Music and sounds: `python3 tools/make_audio.py`
- Calls: [DECISIONS.md](DECISIONS.md). Licences and originality check: [LICENSES.md](LICENSES.md).

| File | What |
|---|---|
| `scripts/story.gd` | every line, piece, truth and ending |
| `scripts/walk_state.gd` | rules of one walk (headless) |
| `scripts/street.gd` | the street |
| `scripts/figures.gd` | people and dogs |
| `scripts/sketch.gd` | hand-drawn look and the pastel-to-dark palette |
| `scripts/main.gd` | screens and input |
| `scripts/banners.gd`, `scripts/stall.gd` | the Lost & Found Box gacha and its banner art |
