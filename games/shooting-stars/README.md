# Contrary Quest: Shooting Stars

A Jam Jar by Artache: a side-scrolling ship shooter set in Contrary Quest: Starchasers. Pull ships at the dock, pick a crew member to fly, equip gear, then shoot your way across the Great Space Ocean.

## Play
Godot 4.5.1 (GL Compatibility): `godot --path games/shooting-stars`.
Keys: arrows/WASD or stick to move; guns fire on their own; Space, K, X, right click or pad A for the pilot's special; Esc to pause (R in pause to head home with what you carry).

## Tests
- Sim: `godot --headless --path . -s tests/bot.gd -- runs=3 ships=all pilots=nero stage=all`
- Screens: `xvfb-run godot --path . -s tests/shot.gd` (PNGs in /tmp/ss-shots; SS_STAGE, SS_SHIP pick the sortie)

Decisions: DECISIONS.md. Licences: LICENSES.md and CREDITS.txt.
