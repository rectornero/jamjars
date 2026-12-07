# Contrary Quest: Our Place (Jam Jar)

Sit with the crew of the Contrary between voyages and talk about their lives, and yours.
They ask you questions, remember your answers, and tell each other about you.
Bonds only grow. Nothing fades while you're away, and every evening ends when you say so.

- Godot 4.5.1, GL Compatibility, 1280x720. Run: `godot --path games/cq-our-place`.
- Screens: `xvfb-run -a godot --path . --rendering-driver opengl3 -s tests/shot.gd -- /tmp/op_shots`
- Bot: `godot --headless --path . -s tests/sim.gd`
- Art cutter: `python tools/cut_crew.py <src> .` (crops and keys the Starchasers sheets; no AI).
- Words: `scripts/data.gd`. Rules and save: `scripts/state.gd`. Screens: `scripts/main.gd`. Gacha banners: `scripts/banners.gd`.
- Shared kit: `addons/jj_kit` (synced copy, edit only in `kit/`).
