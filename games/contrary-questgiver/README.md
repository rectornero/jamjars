# Contrary Questgiver

A warm, hand-drawn matching puzzle. Laura, the Starchasers crew's ledger keeper, minds the Errand Desk in Dimwick while the ship is docked: give every request on the board the one adventurer on the bench who fits. The huge knight bakes and fears mice; the barbarian sings lullabies and hates noise; nobody goes where they're scared.

## Rules
- A match is right when the adventurer has every underlined talent, none of the crossed-out ones, and isn't scared of the request's place. Each day has exactly one way to match everyone right.
- "?" facts: Chat reveals them (free). Ask Laura pencils in a right pair (free). Wrong matches come back as gentle mishap letters; replay any day.
- Thank-you notes per finished day (3 per right match, 1 per other, +3 for a perfect day) pay for the Unclaimed Drawer and Laura's Sticker Tin (kit gacha, cosmetic only, odds printed, Take directly).

## Screens
Title, Laura's Ledger (14 days + free counter), morning page, the Desk, Off they go (the walk), Evening letters (each with a drawn snapshot), Laura's Who's Who, the Unclaimed Drawer, Laura's last page, Settings, Credits. "Watch Laura work" plays a free day by itself.

## Run
Godot 4.5.1 (GL Compatibility): `godot --path games/contrary-questgiver`.
Tests: `godot --headless --path games/contrary-questgiver -s tests/puzzle_test.gd`; sim `-s tests/sim.gd -- days=300`.
Monkey test: `godot --headless --path games/contrary-questgiver -s tests/fuzz.gd` (set FUZZ_SEED for other runs).
Preview video: `xvfb-run godot --path games/contrary-questgiver --write-movie /tmp/qgt/qg.avi --fixed-fps 30 -s tests/trailer.gd`, then ffmpeg to mp4.
Screens: `xvfb-run godot --path games/contrary-questgiver -s tests/shot.gd -- out=/tmp/qg`.
Generated assets: `python3 tools/make_assets.py <path to starchasers repo>`.

Keys: Esc back, F1 help on the Desk.

Every call: `DECISIONS.md`. Licences: `LICENSES.md`.
