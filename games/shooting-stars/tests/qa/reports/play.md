# QA: Shooting Stars, bot play and balance (tester "play")

Harness: `tests/qa/play_sim.gd` (modes: stages, endless, specials, gear, dps, jackpot), plus `tests/qa/play_parcel.gd` and `tests/qa/play_nero.gd`.
Run: `timeout 900 godot --headless --path /home/user/jamjars/games/shooting-stars -s tests/qa/play_sim.gd -- mode=<mode> [stage=0,1 ships=all pilots=all runs=3 gentle=1 fps=60]`
Raw output: `/tmp/qa/play_*.txt`. Runtime errors: **0** "SCRIPT ERROR", "ERROR" or "Invalid" lines in roughly 600 sorties.

## Pass/fail by area
1. **Stages and bosses: PASS.** All 5 story stages end. Each boss spawns, takes damage, dies, and `finished` fires with every field (cleared, retreated, sparks, lost, kills, hits, time, stage, ship, pilot, endless, bosses). Starfall runs, rotates through all 5 bosses, ends when the hull runs out (480 s immortal run, then hull-out after +10 s: `bosses=3`, fields sane), and retreats correctly (`retreated=true`, and a second `_end` call is ignored). One mismatch with the spec: the Starfall HP scaling (bug 3).
2. **16 ships x Nero: MOSTLY PASS.** Every ship clears stage 0 3/3. **Parcel Drop can't clear stages 3-4 (0/16)** (bug 1). Night Letter 0/3 on stage 2 with 3 seeds, but 7/8 and 5/8 on stages 3-4.
3. **Specials: PASS**, with one minor bug. All 10 do what DECISIONS says. The meter fills (about 32 in 5 s of play). `_special()` at 99 charge does nothing. Charlotte refunds her own meter (bug 4).
4. **Gear: PASS.** All 10 items checked one at a time, and 6 pairs in full stage-4 flights.
5. **Firepower equality: FAIL** (bugs 2 and 1; Rate-Up and Form 7-B are outliers). The jackpot table is exact.
6. **Balance: PASS, with notes.** Gentle clears 158/158. Normal story stages clear 70%. Sparks per sortie are 115-162, so about 8-11 pulls a sortie (DECISIONS says 5-8).

## 1. Story stages, Nero, normal, 3 seeds (clear / sparks / time / hits)
| ship | S0 Harbour | S1 Survey | S2 Gold | S3 Shine | S4 Home | total |
|---|---|---|---|---|---|---|
| contrary | 3/3 159 109s 0.0 | 1/3 86 124s 3.3 | 1/3 127 104s 3.7 | 3/3 154 171s 1.0 | 2/3 166 171s 1.7 | 10/15 |
| cutter | 3/3 160 119s 0.3 | 2/3 112 171s 2.7 | 2/3 184 180s 3.0 | 3/3 132 160s 1.3 | 3/3 152 168s 1.7 | 13/15 |
| sloop | 3/3 165 132s 0.7 | 1/3 87 110s 3.0 | 2/3 141 196s 2.7 | 3/3 126 194s 1.3 | 3/3 127 181s 1.7 | 12/15 |
| form7b | 3/3 160 119s 0.0 | 3/3 138 162s 0.3 | 1/3 180 190s 3.3 | 3/3 163 159s 1.7 | 2/3 163 162s 1.3 | 12/15 |
| raider | 3/3 162 120s 1.0 | 2/3 112 141s 4.3 | 1/3 164 159s 3.7 | 2/3 145 177s 3.0 | 2/3 151 165s 3.7 | 10/15 |
| collector | 3/3 161 99s 0.0 | 3/3 145 115s 0.7 | 2/3 144 118s 2.0 | 3/3 164 138s 1.3 | 3/3 164 127s 1.0 | 14/15 |
| triumvirate | 3/3 158 119s 0.0 | 1/3 83 102s 2.7 | 3/3 174 185s 1.0 | 3/3 155 171s 1.3 | 1/3 150 164s 2.3 | 11/15 |
| sprinter | 3/3 167 110s 0.7 | 2/3 118 136s 1.7 | 1/3 109 111s 2.3 | 2/3 114 129s 1.7 | 1/3 112 96s 2.3 | 9/15 |
| serenade | 3/3 159 109s 0.0 | 2/3 120 119s 1.3 | 3/3 164 164s 2.7 | 2/3 148 128s 2.3 | 3/3 159 157s 1.3 | 13/15 |
| duet | 3/3 175 103s 0.3 | 2/3 124 117s 2.0 | 3/3 180 164s 1.3 | 3/3 162 150s 1.7 | 3/3 157 137s 1.7 | 14/15 |
| letter | 3/3 162 111s 1.0 | 3/3 135 158s 0.7 | 0/3 69 73s 3.0 | 2/3 141 133s 2.3 | 1/3 122 101s 2.0 | 9/15 |
| **parcel** | 3/3 159 121s 1.3 | 2/3 78 117s 2.0 | 1/3 107 119s 3.3 | **0/3** 64 62s 4.0 | **0/3** 30 51s 4.0 | **6/15** |
| express | 3/3 177 98s 0.0 | 3/3 155 114s 0.7 | 3/3 159 137s 1.0 | 3/3 175 138s 1.3 | 2/3 140 109s 1.7 | 14/15 |
| contraryish | 3/3 158 111s 0.0 | 2/3 116 139s 2.0 | 2/3 180 188s 2.0 | 3/3 149 162s 1.3 | 2/3 142 132s 2.0 | 12/15 |
| rateup | 3/3 166 96s 0.0 | 3/3 139 136s 0.3 | 2/3 214 152s 2.3 | 3/3 192 141s 0.0 | 3/3 177 133s 0.7 | 14/15 |
| jackpot | 3/3 145 111s 1.3 | 1/3 91 106s 3.7 | 1/3 102 106s 3.7 | 1/3 106 114s 3.7 | 2/3 122 157s 2.7 | 8/15 |

Per stage, all ships: S0 48/48 (162 sparks), S1 33/48 (115), S2 28/48 (150), S3 39/48 (143), S4 33/48 (140).
Rerun with 8 seeds: parcel S3 **0/8** and S4 **0/8** (dies at about 60 s, before the boss); letter 7/8 and 5/8; contrary 8/8 and 5/8.
**Gentle mode, all 16 ships x 5 stages x 2 seeds: 158/158 clear**, sparks 127-162. Gentle cleared Parcel S3 and S4 4/4.
**Starfall, all ships (2 seeds, 240 s cap):** no errors. Bosses seen 1-2 times; collector, triumvirate, parcel, express and jackpot died before 240 s, and the rest were still alive at the cap.
**Starfall, Contrary (4 natural seeds, 600 s cap):** died at 161, 170, 162 and 291 s with 1, 1, 1 and 2 bosses down, 139-213 sparks.

## 1b. Starfall boss order (forced kills, `mode=endless`)
puffer(220), forge_vault(336), flagship(588), leech(672), meter(684), puffer(440), forge_vault(616), flagship(1008), leech(1092), meter(1064), puffer(660). The next boss always comes 60 s after the last one falls. The first boss comes at 70 s.

## 3. Pilots (Contrary, 5 stages x 3 seeds), clears out of 15
nero 10, laura 14, charlotte 13, zephir 14, aria 12, mara 11, matilda 14, lucene 11, wilhelm 8, martin 11. Wilhelm is the weakest: 0/3 on Survey Lane.
Forced specials (`mode=specials`, stage 1 at 20 s, hull 2, two foes and 6 enemy shots):
- **nero:** nearest foe turns ally=true and leaves after 10 s.
- **laura:** audit 6 s, and 1 damage becomes 2.
- **charlotte:** 28 damage to a foe 200 px away and burns shots within 300 px, but the meter ends at 25 (bug 4).
- **zephir:** position goes back to the history point and hull 2 becomes 4; enemy shots cleared, 1 s of invulnerability.
- **aria:** hull 2 becomes 3, shield 1, and the next hit is absorbed.
- **mara:** dash 1.1 s plus 1.2 s invulnerability, +516 px in 0.5 s.
- **matilda:** all 6 enemy shots turn around (vx > 0, 2 damage).
- **lucene:** 12 homing lanterns.
- **wilhelm:** wall and invulnerability for 5 s; a hit during it does nothing.
- **martin:** +2 hull, biscuit 2 s.

## 4. Gear (each against a no-gear control, same seed)
| item | result |
|---|---|
| spare_match | 134 vs 110 shots in 10 s (+22%, not +15%: see bug 2) |
| heart_lantern | max hull 5 vs 4 |
| colour_tabs | 11.7 vs 9.0 charge per 10 damage (+30%) |
| nap_cushion | enemy shots move 170 vs 200 px/s |
| form_7b | shots pierce 1 |
| gold_contract | first hit absorbed; at the end 100 sparks becomes 75, with 25 lost |
| vault_keys | a spark 250 px away is pulled at 420 px/s vs 9 |
| big_wrench | hull mended after 12 s with no hit |
| spare_biscuit | charge starts at 50 |
| pocket_star | stars at 0.45 and 0.8 of the stage (two stars seen) |

Pairs on stage 4 with Martin, 4 seeds each, all without errors: none 4/4, pocket_star 4/4, biscuit+star 4/4, lantern+contract 4/4, match+7B 4/4, keys+wrench 3/4, tabs+cushion 4/4.

## 5. Firepower (damage per second on a stationary target 500 px ahead, steady 30 s)
| ship | kind | theory | 60 fps, small target (r40) | 60 fps, big target (r90) | 144 fps, r90 |
|---|---|---|---|---|---|
| contrary | straight | 12.0 | 10.9 | 10.9 | 12.0 |
| cutter | straight | 12.0 | 10.0 | 10.0 | 12.0 |
| sloop | spread | 12.0 | 3.7 | 11.0 | 11.9 |
| form7b | pierce | **8.8 (-27%)** | 8.2 | 8.2 | 8.8 |
| raider | straight | 11.9 | 11.3 | 11.3 | 11.7 |
| collector | homing | 10.8 | 10.2 | 10.3 | 10.6 |
| triumvirate | escorts | 12.0 | 8.0 | 11.2 | 12.0 |
| sprinter | straight | 12.0 | 10.3 | 10.3 | 11.5 |
| serenade | wave | 11.9 | 11.3 | 11.3 | 11.7 |
| duet | wave | 12.0 | 10.9 | 10.9 | 12.0 |
| letter | straight | 11.7 | 11.1 | 11.1 | 11.7 |
| **parcel** | bomb | **16.25 (+35%) if all frags hit** | **7.2** | 12.0 | 12.3 |
| express | homing | 10.9 | 10.4 | 10.4 | 10.7 |
| contraryish | straight | 12.0 | 10.9 | 10.9 | 12.0 |
| **rateup** | rampup | **16.0 at full ramp (+33%)** | 15.0 | 15.0 | 16.0 |
| jackpot | jackpot | 12.24 | 11.1 | 11.7 | 11.2 |

Jackpot roll over 100,000 shots: 0x 39.99%, 1x 29.82%, 2x 20.18%, 5x 10.00%, mean 1.2019. **PASS.**
Outliers over 15%: Rate-Up at full ramp (+33%), Form 7-B (-27% against one target; it pierces), and Parcel (+35% in theory, but -40% against small targets and about 1.25 dps at close range, see bug 1). Cutter loses 17% at 60 fps (bug 2).

## 6. Economy
Normal story sorties earn 115-162 sparks on average (gentle 127-162), which is 7.7-10.8 pulls at 15 each. DECISIONS says 5-8 pulls ("bot income ~70-120"), so income runs about 30% above the plan. A Legend Take (450) takes about 3 sorties, not 4-6.

## Bugs
1. **Parcel Drop's parcel does 0.5 damage and never bursts if it touches a foe before its 0.45 s fuse.** Major (ship fairness; the rare ship is the worst).
   - Repro: `timeout 60 godot --headless --path . -s tests/qa/play_parcel.gd`.
   - Results: a foe at 80 px takes 0.5 damage, at 200 px 0.5, at 400 px 4.0.
   - Expected: it bursts into 6 letters on impact. Actual: the bullet is spent on contact (pierce 0) before the fuse check spawns the frags.
   - Result in play: Parcel clears stages 3-4 0/16 (normal), dies at about 60 s, and makes 1.25 dps at close range.
   - Cause: `scripts/sortie.gd:317-319` (parcel created with pierce 0) and `:716-722` (frags spawn only on fuse); collision at `:757` sets life 0 first.
   - Fix: spawn the frags when the parcel hits something too.
2. **Fire rate depends on frame rate: every ship loses 5-17% damage at 60 fps.** Major for the "same firepower" promise; it also makes Spare Match +22% instead of +15%.
   - Repro: `mode=dps` against `mode=dps fps=144`. Cutter 10.0 vs 12.0 dps; Sprinter 10.3 vs 11.5; Contrary 10.9 vs 12.0.
   - Cause: `scripts/sortie.gd:289` uses `fire_cd = 1.0 / rate`, which throws away the leftover time in the frame.
   - Fix: `fire_cd += 1.0 / rate` (cap it so it can't build up a big backlog).
3. **Starfall boss HP grows 20% per boss downed, not 20% per lap as DECISIONS v0.12 says.** Minor to major (Starfall difficulty).
   - Repro: `mode=endless` ("forced rotation" line). The second-lap puffer has 440 HP (2.0x), not 264 (1.2x); flagship 1008 vs 504; meter 1064 vs 456. The first lap is already 1.2-1.8x.
   - Cause: `scripts/sortie.gd:474` uses `1.0 + 0.2 * bosses_down`.
   - Fix, if the spec is right: `1.0 + 0.2 * (bosses_down / ENDLESS_BOSSES.size())`.
4. **Charlotte's Matchstick refills her own meter.** Minor.
   - Repro: `mode=specials`. The charlotte line reads "charge 100->25" (one foe within 280 px; more foes nearby means more refill: 28 damage x 0.9 per foe, 18 x 0.45 for a boss).
   - Cause: `scripts/sortie.gd:353` zeroes the charge before `_damage` at `:378`, and `_damage` adds charge.
   - Fix: don't add charge from special damage, or zero the charge after the match.
5. **Rate-Up Repeater is over the firepower budget.** Minor (balance). At full ramp it makes 16 dps (+33%); measured 15.0 at 60 fps. It is also the most reliable ship in the bot runs (14/15, fewest hits). Data: `scripts/data.gd` rateup `max_rate 16.0`. A cap of about 12 keeps it in budget.
6. **Form 7-B makes 8.8 dps against one target (-27%).** Minor (balance), at the edge of "a bit lower". Its clear rate is fine (12/15).
7. **Economy runs above DECISIONS.** Note: 115-162 sparks a sortie means 8-11 pulls, not 5-8. Either update the text or raise PULL_COST to about 20.
8. **Gear works in Starfall, though DECISIONS v0.12 says "No gear".** Note: `scripts/main.gd:495` passes `sel.gear` for every stage. It's fine if "No gear" only means no gear reward; otherwise drop the gear when `stage.endless` is set.

Harness notes:
- In `tests/bot.gd`, a run that times out (240 s cap) builds a result without the retreated/lost/kills fields. That is only the harness; it matters for Starfall runs over 240 s.
- An earlier build of my own harness keyed boss tracking on dictionaries, which made false "cleared without a boss kill" flags. That is fixed. Clear, sparks, time and hits were never affected, and the boss checks were rerun with the fixed build.
