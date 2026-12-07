# Contrary Quest: Crew Shift

A Jam Jar in the Starchasers world: a one-screen management puzzle aboard the Contrary. Each night, put eight crew into the Bridge, Galley, Hold, Engine room and Pumphouse; their quirks clash or click. Nights are turns.

- Godot 4.5.1, GL Compatibility, 1280x720. Open `project.godot` and press Play.
- Rules: `scripts/rules.gd` (no drawing). Numbers and words: `scripts/data.gd`. Screens: `scripts/main.gd`. Stalls: `scripts/banners.gd` + `addons/jj_kit`.
- Tests: `godot --headless --path . -s tests/rules_test.gd`; sim `godot --headless --path . -s tests/sim.gd -- runs=10 tries=40`.
- Flow: `xvfb-run godot --path . -s tests/flow_test.gd` (plays a full week through the real screens).
- Screens: `xvfb-run godot --path . -s tests/shot.gd -- out=/tmp/cs`.
- Builds: `tools/package.sh v0.1 /mnt/project-files/jamjars/crew-shift/builds`.
- Keys: 1-8 (or numpad) pick crew, Enter rings the bell and turns Laura's page, Esc drops the pick or closes a panel, right-click sends to the Bunks.
- QA: `godot --headless --path . -s tests/qa_rules.gd`; `xvfb-run godot --path . -s tests/qa_screens.gd`.
