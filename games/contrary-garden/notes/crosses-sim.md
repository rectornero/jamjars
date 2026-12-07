# Crosses and bands, measured: handoff note, 7 Dec 2026 17:58 UTC

Branch claude/project-thread-jzgun8, off the build branch claude/project-thread-lcn91y at f447982 (v0.9.5).
Follows notes/crosses-rarity.md on branch claude/project-thread-vgnrct. Stopped at the time limit.

## What changed
- tests/sim.gd: new lines "crosses ..." (total, one every N years, years that had a cross) and
  "band pit/doom/grim/epic" (banded plant-days per year, years the band was seen). New switch diag=1.
- scripts/garden.gd: `cross_diagonals` (default false, so the game rule is UNCHANGED) and `_cross_cells(p)`,
  used by `_pollinate` and `cross_preview`. With the switch on, a flower also breeds from its 4 diagonals.

Run: godot --headless --path . -s tests/sim.gd -- years=300 greedy=1 diag=1

## Results, 300 sim years each, greenhouse, seed 7000
| rule | bot | crosses | one every | years with a cross |
| 4 cells (today) | greedy | 12 | 25.0 years | 3 of 300 |
| 4 cells (today) | careful | 8 | 37.5 years | 2 of 300 |
| option A, diagonals | greedy | 55 | 5.5 years | 18 of 300 |
| option A, diagonals | careful | 49 | 6.1 years | 16 of 300 |

Win rate (58% / 54%), graves and blooms (0.89 / 0.98 per year) are the same with the switch on.

Bands (greedy; same with or without diagonals): Pit seen in 12 of 300 years (2.1 banded plant-days
per year), Doom 20 (4.5), Grim 23 (3.1), Epic 42 (7.5). Pit is the rarest, as suspected.

## Reading
- Option A is 4.6 times more crosses but still short of the goal (one every 3 to 5 years).
- Crosses clump: about 3 in each year that has any. Only 6% of years see a cross with option A.
  If the goal means "a year with a cross every 3 to 5 years", option A is far off (1 year in 17).
- The cap is blooms: under 1 flower a year reaches Bloom, so few flowers can ever sing.

## Not done (next)
- Options B (bud pollinates), C (touched blocks only that day), D (Pit band truce): not measured.
  B is the likely next step, since blooms are the cap. Measure A+B together.
- Counters still missing: untouched Bloom flower-days, of which with 2 adults / 2 species; Pit pairs at dusk vs dawn.
- Only tests/sim.gd was run. The other test scripts were NOT run on this branch.
- Only one seed (7000) was run, so the 5.5 and 6.1 are single runs.
