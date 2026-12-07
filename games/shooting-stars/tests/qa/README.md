# Shooting Stars QA (2026-12-07)

Headless test harnesses and reports from the QA thread. Game code untouched.

- `reports/`: play.md (stages, ships, specials, gear, firepower, balance), meta.md (gacha, Take, save, settings, keys, screens), perf.md (bullets, Starfall soak, web and Windows builds), cards.md (power-up cards, tested on v0.17).
- `play_*`, `meta_*`, `perf_*`: written against v0.12. `cards/cards_*`: written against v0.17; copy into tests/qa/ of a v0.13+ checkout to run.
- Run: `godot --headless --path . -s tests/qa/<script>.gd -- <args>`. Use `XDG_DATA_HOME=/tmp/qa_xdg` for meta_* so your real save and Lumens wallet are not touched.
