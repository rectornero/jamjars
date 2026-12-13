# Contrary Quest: Our Place

A Jam Jar by Artache: an 18+ dating sim, nothing explicit, in the Contrary Quest: Starchasers universe but its own continuity. The Contrary's crew is on shore leave at Halcyon Springs, a seaside resort with hot springs. Days go to the crew as friends; evenings go to the woman you choose. Godot 4.5.1, GL Compatibility, 1280x720, Android and desktop. The folder is still `games/our-date` so paths don't break.

The girls' version is being finished: Aria 24, Delia 24, Clem 23, Charlotte 25, Mara 26. Matilda, Wilhelm and Martin are hidden for a later guys' version (`D.ORDER = ORDER_GIRLS`; `ORDER_ALL` keeps everyone). Nero, Laura, Zephir and Lucene are friends only.

- Play: open in Godot 4.5.1 and press Play.
- Read first: `DECISIONS.md` (every call, with who made it), `WARM-UI.md`, `PHONE.md`, `LICENSES.md`, `DEVLOG.md`. Full handoff: https://claude.ai/artifact/StdSJfUoCgqikrTXwUodB9
- Tests (in `tests/`): `xvfb-run -a godot --headless --path . -s tests/NAME.gd`. Display tests (`warm_*`) need a screen: `xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution 1280x720 -s tests/NAME.gd`.
- Staged talks: edit `data/talks.json`, then `python3 tools/import_talks.py` (rewrites `scripts/features/talks_data.gd` and `scripts/phone/chats_data.gd`).
- Day flow and VERSION: `scripts/main.gd`. Cast and words: `scripts/data.gd`, `scripts/extra/<id>.gd`. Warm UI: `scripts/warm/`. Night scene: `scripts/door_night.gd`.
