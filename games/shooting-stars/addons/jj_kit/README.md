# jj_kit

Shared code for every Jam Jar. Source of truth: `kit/addons/jj_kit/` in the jamjars repo. Jars hold a synced copy (`python tools/sync_kit.py <jar>`); never edit a jar's copy by hand.

- `jj_gacha.gd`: free parody gacha rules (odds, pulls, Take, greenhouse, highlight gag, save).
- `jj_gacha_panel.gd`: code-built banner screen and reveal.
- `jj_lumens_stub.gd`: local, spend-only Lumens wallet placeholder.
- `jj_settings.gd`: shared settings and accessibility.

Rules and wiring: `TEMPLATE.md` at the repo root. Tests: `godot --headless --path kit -s tests/gacha_test.gd`.
