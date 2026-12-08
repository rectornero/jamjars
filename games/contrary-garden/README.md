# Contrary Garden: My Grass Looks Darker

A still, turn-based, very hard garden roguelike with a heavy-metal-parody look, set among the Skulled Ones (see `../../LORE.md`). The only enemy in this garden is the gardener.

Concept page (private): https://claude.ai/artifact/6UmbzVi23fimBWpGwbWW9d

## The Card Run (main mode, v0.10, 8 Dec 2026)
Each touch you see 3 cards from your deck and play one, mostly on a garden square (3 touches a day). Grown plants earn their power in Fans every night; each week ends with a gig that needs enough Fans that week. After each night you may add a card; after each gig you pick a passive. Gold rings hint the best squares (H turns them off). Rules: `scripts/cards/card_rules.gd`; tests `tests/card_test.gd`; balance `tests/card_sim.gd -- runs=40 bot=greedy|mixed|random`.

## Rules of the classic year (as built)
- A year is 40 days, four seasons. Each day you make one gesture; skipping costs an Abstain (3 per season).
- Every gesture disturbs the squares in its shape: those plants lose their stillness. Baptise waters at the roots, so its target stays still; the splash disturbs the four around it.
- Plants evolve after enough still days. Seedlings become an adult form: the A form beside a stone, the B form otherwise (Coax swaps it). Adults reach a final form only with a scar.
- Each night, touching plants fight (the Struggle). Power = base + 2 per stage + scars (max 2) + 1 if watered (2+). The loser drinks less and, if it lives, earns a scar. A big gap (3+) makes it wilt. Two wilts and it dies.
- Two stones beside a plant shelter it from ripples.
- Neighbours over the fence (Grimgor east, Sister Vex north) announce tomorrow's move; their border plants join the Struggle. Vex offers seeds for an Abstain.
- On night 40 the Long Frost kills every seedling. Then the **Shout-Off**: up to 3 of your plants out-shout a Neighbour's, one verse each (call and response, Space or click, or "Let them sing"). Volume = power + rarity + type edge + timing. Verdict: MASTER CARETAKER (commission and Shout-Off), CARETAKER (one), GREENHORN (neither).
- Hardcore (no undo) or Gentle (undo). "Open the greenhouse" unlocks everything.

## Run
Godot 4.5.1 (GL Compatibility). Open `project.godot`, or: `godot --path games/contrary-garden`.

Tests (headless): `godot --headless --path games/contrary-garden -s tests/rules_test.gd`, `tests/feature_test.gd`, `tests/shout_test.gd`, `tests/bot_test.gd`. Sim: `tests/sim.gd -- years=300 greedy=0 oath=0`.
Screens to PNG: `xvfb-run godot --path games/contrary-garden -s tests/shot.gd`.

Keys: 1-6 gestures, A abstain, Ctrl+Z undo (Gentle), Space or click to skip an evolution.

## Sound
Placeholder sounds are synthesised in code by `tools/make_audio.py` (no samples).

## v0.2, the lunch build (7 Dec 2026)

- 6 plants with traits and wild forms, 5 heavy-metal flowers (anthems, never fight), 15 hybrids bred by flowers.
- Up to 3 gestures a day (Encores), touch count and stamps, End the day button.
- Free Shed tools: Listen (plant talk), planning marks, Herbarium sheets with silhouettes.
- Watch a Ghost Year (bot plays a year in about a minute), fast nights (F), Oath of Hurt (harder).
- Three judges on the result screen, copyable result card.
- The Perfect Plant: optional, tend-only, about an hour to Perfection; no timers, no effect on runs.
- Simulator: `godot --headless --path . -s tests/sim.gd -- years=300 greedy=1 oath=1`.
- Tests: `tests/rules_test.gd`, `tests/feature_test.gd`, `tests/ghost_test.gd`.
- Every decision: `DECISIONS.md`.
