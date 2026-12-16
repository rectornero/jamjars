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

---

# Round 2: options B, C, D and three more, 7 Dec 2026 18:25 UTC

Branch claude/project-thread-1l4s8f (jzgun8 merged in, plus build branch d98dfff). Game rule still UNCHANGED:
every switch below is off by default in scripts/garden.gd and only tests/sim.gd turns them on.

Switches (sim args): diag=1 (A, 8 cells), buds=1 (B, an untouched bud can cross), cap=N (E, crosses per
flower per season), truce=1 (D, two Pit plants do not Struggle each other), reach=2 (F, partners up to
2 cells away, the full 5x5 square), diamond=1 with reach=2 (H, only cells 2 steps away along rows and
columns, 12 cells), yearly=1 (G, a flower seeds one cross a year instead of one a season).
Night copies (forecasts, tonight_contests) carry the switches. Crosses now record "bud": true/false.
New sim counters: bloom and bud flower-days, how many of them had two adult species to breed from,
Pit pair-days, bud crosses, and a CROSSDATA line for scripts.

Method: 300 sim years x 5 seeds (1000, 2000, 3000, 4000, 5000) = 1,500 years per rule and bot,
greenhouse, both bots. 110 runs. Range in brackets = best and worst seed.

| rule | bot | one cross every | years with a cross: one every |
|---|---|---|---|
| today (4 cells) | greedy | 17.2 years [11.5-27.3] | 60 years |
| today | careful | 62.5 years [18.8-300] | 250 years |
| A diagonals | greedy | 4.7 [3.7-7.1] | 14.0 |
| A | careful | 7.1 [4.3-14.3] | 19.7 |
| A + B buds | both | same as A | same as A |
| A + B + E (2 a season) | greedy | 2.4 [1.8-3.6] | 14.0 |
| A + B + E | careful | 3.6 [2.2-7.3] | 19.7 |
| F reach 2 (square) | both | 0.9 | 2.6-2.7 |
| F + G (once a year) | greedy | 2.7 [2.5-3.2] | 2.7 |
| F + G | careful | 2.6 [2.3-2.8] | 2.6 |
| H diamond | both | 1.8-1.9 | 5.2-5.4 |
| H + G (once a year) | greedy | 5.4 [4.4-7.5] | 5.4 |
| H + G | careful | 5.2 [4.3-5.9] | 5.2 |

Win rate (56% greedy, 54% careful) and graves (1.08 / 1.30 a year) are the same under every rule.

## Findings
- Seed 7000 alone (round 1) was unlucky: over 5 seeds today's rule gives one cross every 17 years (greedy).
- B adds no crosses at all. A bud that crosses uses up its flower's season, so the bloom does not cross later
  (12% of A+B crosses came from buds, total unchanged). Buds also live only a few days.
- C is already the game's rule: `touched` is cleared for every plant each night (garden.gd, end of _night),
  so a touch only blocks that night. Nothing to measure.
- D (Pit truce) changes nothing that matters: Pit pair-days 0.61 -> 0.85 a year, years with a Pit band
  unchanged (2.3%), struggle deaths unchanged. Pit bands are rare because thistle is the only Pit plant
  (Riot Poppy is a flower, flowers never band), and two thistles have the same power, so they mostly tie anyway.
- Crosses clump. Under today's rule and A, a flower that can cross does so every season, so the few lucky years
  get 3 or 4 crosses and most years get none. The cap per season (E) only doubles the clumps.
- What limits crosses is reach, not blooms: about 28 bloom flower-days a year, but only 0.5 (today), 1.6 (A),
  4 (H) or 8.8 (F) of them have two adult species close enough.
- "Once a year" (G) makes crosses and years-with-a-cross the same number, which fits "one every 3 to 5 years".

## Reading (Claude's, Nero decides)
- Closest to the goal: H + G (5.2-5.4 years) or F + G (2.6-2.7 years). They sit either side of 3 to 5.
- The bot never plans for crosses. A player who reads the CROSS label and lays out plants on purpose will
  cross more often than the bot, so the slightly rarer H + G leaves room for skill. Claude's pick: H + G.
- If Pit bands should be less rare, the fix is supply (a second Pit plant, or a Pit graft), not a truce.

## Run
godot --headless --path . -s tests/sim.gd -- years=300 greedy=1 seed=1000 reach=2 diamond=1 yearly=1
All 12 tests/*_test.gd pass on this branch (separate XDG_DATA_HOME each). Default sim, seed 7000,
greedy: 12 crosses, 58% win, same as before.

## Raw table (tests/sim.gd CROSSDATA, 5 seeds summed; g1 greedy, g0 careful)
```
base g1 | 0.058/yr one every  17.2 [11.5-27.3] | yrs w/ cross  1.7% one every 60.0 [37.5-100.0] | 2sp bloom-days 0.46 | win 56% graves 1.08
A    g1 | 0.211/yr one every   4.7 [3.7-7.1] | yrs w/ cross  7.1% one every 14.0 [11.5-18.8] | 2sp bloom-days 1.60 | win 56% graves 1.08
B    g1 | 0.058/yr one every  17.2 [11.5-27.3] | yrs w/ cross  1.7% one every 60.0 [37.5-100.0] | 2sp bloom-days 0.46 | win 56% graves 1.08
AB   g1 | 0.211/yr one every   4.7 [3.7-7.1] | yrs w/ cross  7.1% one every 14.0 [11.5-18.8] | 2sp bloom-days 1.60 | win 56% graves 1.08
ABE  g1 | 0.417/yr one every   2.4 [1.8-3.6] | yrs w/ cross  7.1% one every 14.0 [11.5-18.8] | 2sp bloom-days 1.60 | win 56% graves 1.08
D    g1 | 0.058/yr one every  17.2 [11.5-27.3] | yrs w/ cross  1.7% one every 60.0 [37.5-100.0] | 2sp bloom-days 0.46 | win 56% graves 1.07
ABD  g1 | 0.211/yr one every   4.7 [3.7-7.1] | yrs w/ cross  7.1% one every 14.0 [11.5-18.8] | 2sp bloom-days 1.60 | win 56% graves 1.07
F    g1 | 1.139/yr one every   0.9 [0.8-1.1] | yrs w/ cross 36.7% one every 2.7 [2.5-3.2] | 2sp bloom-days 8.83 | win 56% graves 1.08
FE   g1 | 2.254/yr one every   0.4 [0.4-0.5] | yrs w/ cross 36.7% one every 2.7 [2.5-3.2] | 2sp bloom-days 8.83 | win 56% graves 1.08
FG   g1 | 0.367/yr one every   2.7 [2.5-3.2] | yrs w/ cross 36.7% one every 2.7 [2.5-3.2] | 2sp bloom-days 8.83 | win 56% graves 1.08
H    g1 | 0.550/yr one every   1.8 [1.4-2.7] | yrs w/ cross 18.6% one every 5.4 [4.4-7.5] | 2sp bloom-days 4.06 | win 56% graves 1.08
HG   g1 | 0.186/yr one every   5.4 [4.4-7.5] | yrs w/ cross 18.6% one every 5.4 [4.4-7.5] | 2sp bloom-days 4.06 | win 56% graves 1.08
base g0 | 0.016/yr one every  62.5 [18.8-300.0] | yrs w/ cross  0.4% one every 250.0 [75.0-300.0] | 2sp bloom-days 0.14 | win 54% graves 1.30
A    g0 | 0.141/yr one every   7.1 [4.3-14.3] | yrs w/ cross  5.1% one every 19.7 [13.6-27.3] | 2sp bloom-days 1.05 | win 54% graves 1.30
B    g0 | 0.016/yr one every  62.5 [18.8-300.0] | yrs w/ cross  0.4% one every 250.0 [75.0-300.0] | 2sp bloom-days 0.14 | win 54% graves 1.30
AB   g0 | 0.141/yr one every   7.1 [4.3-14.3] | yrs w/ cross  5.1% one every 19.7 [13.6-27.3] | 2sp bloom-days 1.05 | win 54% graves 1.30
ABE  g0 | 0.275/yr one every   3.6 [2.2-7.3] | yrs w/ cross  5.1% one every 19.7 [13.6-27.3] | 2sp bloom-days 1.05 | win 54% graves 1.30
D    g0 | 0.016/yr one every  62.5 [18.8-300.0] | yrs w/ cross  0.4% one every 250.0 [75.0-300.0] | 2sp bloom-days 0.14 | win 53% graves 1.26
ABD  g0 | 0.141/yr one every   7.1 [4.3-14.3] | yrs w/ cross  5.1% one every 19.7 [13.6-27.3] | 2sp bloom-days 1.05 | win 53% graves 1.26
F    g0 | 1.159/yr one every   0.9 [0.8-0.9] | yrs w/ cross 38.5% one every 2.6 [2.3-2.8] | 2sp bloom-days 8.71 | win 54% graves 1.30
FE   g0 | 2.293/yr one every   0.4 [0.4-0.5] | yrs w/ cross 38.5% one every 2.6 [2.3-2.8] | 2sp bloom-days 8.71 | win 54% graves 1.30
FG   g0 | 0.385/yr one every   2.6 [2.3-2.8] | yrs w/ cross 38.5% one every 2.6 [2.3-2.8] | 2sp bloom-days 8.71 | win 54% graves 1.30
H    g0 | 0.536/yr one every   1.9 [1.5-2.2] | yrs w/ cross 19.3% one every 5.2 [4.3-5.9] | 2sp bloom-days 3.78 | win 54% graves 1.30
HG   g0 | 0.193/yr one every   5.2 [4.3-5.9] | yrs w/ cross 19.3% one every 5.2 [4.3-5.9] | 2sp bloom-days 3.78 | win 54% graves 1.30
```
