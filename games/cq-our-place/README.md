# Contrary Quest: Our Place (Jam Jar)

Sit with the crew of the Contrary between voyages and talk about their lives, and yours.
They ask you questions, remember your answers, and tell each other about you.
Bonds only grow. Nothing fades while you're away, and every evening ends when you say so.

- Godot 4.5.1, GL Compatibility, 1280x720. Run: `godot --path games/cq-our-place`.
- Screens: `xvfb-run -a godot --path . --rendering-driver opengl3 -s tests/shot.gd -- /tmp/op_shots`
- Bot: `godot --headless --path . -s tests/sim.gd`
- Button-press run of 20 evenings: `godot --headless --path . -s tests/play.gd` (prints PLAY OK). Typing and voices on: `tests/live.gd`.
- Always wrap test runs in `timeout`: a parse error makes Godot wait forever instead of exiting.
- UI art: `python tools/make_ui.py` draws the gacha cards, sigils, panels, buttons and the two stall scenes.

What's in a visit: hello, something they remember or heard about you, then either a story (4 each + a last visit to Our Place), or chatter + "Ask them" + their question for you. Two people in a room = a duo scene (11 pairs, once each). Bonds -> Memories rereads any story.
- Art cutter: `python tools/cut_crew.py <src> .` (crops and keys the Starchasers sheets; no AI).
- Words: `scripts/data.gd`. Rules and save: `scripts/state.gd`. Screens: `scripts/main.gd`. Gacha banners: `scripts/banners.gd`.
- Shared kit: `addons/jj_kit` (synced copy, edit only in `kit/`).
