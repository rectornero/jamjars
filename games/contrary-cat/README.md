# Contrary Cat

A Jam Jars game by Artache. You are a black cat. Ines has House Rules. You have Wants. Do whatever you want, even if she disagrees; the house learns what you did and counters it the next day.

## Play
Godot 4.5.1 (GL Compatibility): `godot --path games/contrary-cat`. Keys: arrows/WASD move (or click a tile), Space loaf, X swat, M meow, Z undo, F1 help, Esc menu.

## Rules (as built)
- Two weeks of 7 days; a day is 64 turns (08:00 to midnight). Each day has four Wants; red ✗ ones break the House Rules.
- Ines walks her rounds (3 tiles a turn, footprints show her next steps). She sees her whole room unless you're in a hatched shadow; next to her she always sees you. From 18:00 only her room is lit, and only if its lamp still stands.
- Seen on something forbidden: she says NO and tiptoes over (1 tile a turn). Get down and she lets it go; if she reaches you, you're scooped into the bed she bought.
- Swat is loud (she comes to look). Meow brings her to you; then she ignores meows for 8 turns. Meow by the front door, then walk off: "Ask to go out, then don't".
- The house learns: each Want you did gets a counter next time (blinds, lids, the bedroom door, the cup moved back, extra checks).
- Smug per finished day pays for the Mystery Parcel (free parody gacha from the JJ kit, cosmetics only).

## Tests
- `godot --headless --path . -s tests/rules_test.gd`
- `godot --headless --path . -s tests/sim.gd -- weeks=20 verbose=0`
- Screens: `xvfb-run godot --path . -s tests/shot.gd -- out=/tmp/cc`

Every call: `DECISIONS.md`. Licences: `LICENSES.md`.
