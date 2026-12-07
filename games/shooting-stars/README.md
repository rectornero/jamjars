# Contrary Quest: Shooting Stars

A Jam Jar by Artache: a side-scrolling ship shooter set in Contrary Quest: Starchasers. Pull ships at the dock, pick a crew member to fly, equip gear, then shoot your way across the Great Space Ocean.

## Play
Godot 4.5.1 (GL Compatibility): `godot --path games/shooting-stars`.
Keys: arrows/WASD or stick to move; guns fire on their own; Space, K, X, right click or pad A for the pilot's special; Esc to pause (R in pause to head home with what you carry). When a shooting star falls, pick a card with 1/2/3, arrows and Enter, a click or pad A.

Stages: Harbour Lights, Survey Lane, Gold on the Water, The Shine, The Long Way Home, then Starfall (endless, logbook only). Power-up cards: scripts/cards.gd.

## Tests
- Sim: `godot --headless --path . -s tests/bot.gd -- runs=3 ships=all pilots=nero stage=all`
- Screens: `xvfb-run godot --path . -s tests/shot.gd` (PNGs in /tmp/ss-shots; SS_STAGE, SS_SHIP, SS_PILOT pick the sortie, SS_NAP=1 adds a sleeping-star shot, SS_ONLY_MENUS=1 stops after the menus)
- Endless boss rotation: `godot --headless --path . -s tests/endless_test.gd`
- Result screen: `xvfb-run godot --path . -s tests/result_shot.gd`
- Saves (partial, mistyped, corrupt, torn): `godot --headless --path . -s tests/save_test.gd -- case=<name>` (no case lists them; run each)
- Take buttons at every text size: `xvfb-run godot --path . -s tests/fence_shot.gd`
- Post-v0.21 fixes: `godot --headless --path . -s tests/fixes_test.gd`

Decisions: DECISIONS.md. Licences: LICENSES.md and CREDITS.txt.
