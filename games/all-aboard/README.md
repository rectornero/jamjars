# Contrary Quest: All Aboard

A Jam Jar in the Starchasers world: a tower defence where nobody gets defeated. The Creep's gold-shined creatures charge the Contrary; place the lazy crew beside the route to take the shine off; everyone who arrives calm moves in.

- Godot 4.5.1, GL Compatibility, 1280x720. Open `project.godot` and press Play.
- Rules: `scripts/rules.gd` (no drawing). Numbers and words: `scripts/data.gd`. Screens: `scripts/main.gd`. Stall: `scripts/banners.gd` + `addons/jj_kit`.
- Sim: `godot --headless --path . -s tests/sim.gd -- runs=40 diff=standard` (calm, standard, double).
- Screens: `xvfb-run godot --path . -s tests/shot.gd -- out=/tmp`.
- Keys: Space call wave, 2 speed, P pause, Esc cancel/menu, right click cancel.
