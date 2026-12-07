# QA: Shooting Stars v0.17, power-up cards (headless, Godot 4.5.1, 60 fps fixed step)

Harnesses: /tmp/v17/games/shooting-stars/tests/qa/cards_{all,weights,each,probe,space,parcel}.gd
Logs: /tmp/qa/cards_each.log, /tmp/qa/cards_bot.log, /tmp/qa/cards_bot_s4.log
Run any with: `cd /tmp/v17/games/shooting-stars && timeout 120 godot --headless --path . -s tests/qa/cards_<name>.gd`
No SCRIPT ERROR / Invalid in any game code path (0 in all logs). Main scene boots (XDG_DATA_HOME=/tmp/qa/cards_xdg); only "2 resources still in use at exit" on --quit-after.

## Pass/fail
1. Pick trigger and input: PASS with notes. Star falls at exactly 8 kills (not 7). Game time frozen while picking. 5000 offers, all 3 distinct. Keys 1/2/3, Right/Right/Left+Enter, click card 1 and 2, pad A, pad d-pad + A all take the right card. Spacing does not match DECISIONS (bug 4). Space and pad A also take a card by accident (bug 1).
2. Weighting: PASS. Weights measured from 60k first-slot draws per build, against general = x1. contrary/nero: gun x3.50, yard x2.98, pilot x3.00. parcel/charlotte/nap_cushion: x3.52, x3.03, x3.05, gear x2.94. rateup/laura/gold_contract+pocket_star: gun x3.56, pilot x3.03, gear x3.01. duet/lucene/spare_match: x3.53, x2.96, x2.98, x3.02. No off-build card is ever offered. Knock-off is never offered with an empty hand. Maxed cards are dropped from the pool, and an offer with every card maxed is empty (handled: next_pick += 999).
3. All 47 cards: PASS (no errors). Each card was taken to its max on a matching build, and a 90 s sortie was flown on stage 4 with the bot also picking. Effects measured: rate, damage, barrels/fan/waves/seekers/lance/side/rear guns, pierce (tips, form_7c), frag (parcels), hull (patch, spare_wick), shield (deflector), gold (gold_plating), nap speed (feather_pillow), escort homing, warm (ramp doubles), triplicate (+1 star per 3 volleys), good_bones (clears bullets), lantern_glow (2 HP/s), biscuit_tin, fine_print, deflector at boss arrival, dice (152/400 zero-damage shots, then 0/400), and all 10 pilot cards on their specials (compound 6 to 9 s, thicker_wall 5 to 7, longer_charge 1.1 to 2.2, second_cup 1 to 2 shields, second_biscuit +1, spare_seconds +1, encore 12 to 18 notes, more_friends 1 to 2 allies, bigger_fire 3 to 5 foes hit). Caps hold: Knock-off x3 never pushed Hot Barrels past 4. Nothing carries over: card state lives in the per-sortie node (main.gd:506 makes a new Sortie each time) and rerolls reset in _ready (sortie.gd:129). Not measured numerically: thrusters, magnet, skeleton_key, spark_plugs, highlighter, lucky, slipstream, bigger_wrench, star_map (code read only: sortie.gd:245, 912, 778, 782, 833, 292, 1091).
4. HP scaling: PASS. Moth 3.0, 3.3, 3.9, 4.5 at 0, 1, 3, 5 picks (+10% each). Boss 220, 237.6, 272.8, 308 (+8% each).
5. Redraw: PASS with a note. R, pad Y and the button each work once (twice for Laura), then nothing happens and the pick stays open. The count is not refilled for the next pick in the same sortie. About 1% of redraws return the same three cards (bug 5).
6. Bot sims (bot takes offer[0], a weighted random card): PASS for errors, FAIL against the DECISIONS number. Clears out of 8, pilot Nero:
   stage 0: contrary 7, parcel 4, jackpot 8, duet 8
   stage 1: 8, **0**, 5, 6
   stage 2: 8, 4, 8, 8
   stage 3: 4, 2, 7, 8
   stage 4 ("stage 5"): 7, 2, 8, 8. A second run, 10 each: contrary 9, cutter 10, sloop 10, raider 9, express 10, rateup 9.
   Starfall: 0 clears (endless, as designed). Mean survival 181 s (contrary), 204 (jackpot), 190 (duet), 63 (parcel).
   Stage-5 clear rate is 89% overall, or 95% without the Parcel Drop. DECISIONS says about 78%.
   New enemies: a slime dies and splits into 2 slimelets. A nest hatches drips (2 in 10 s). A thief steals 5 loose Terasparks and drops them again when killed. The Harbour Leviathan is Starfall's first boss (400 HP), fires its spit fans for 20 s, dies, and bosses_down becomes 1. No errors.
7. v0.12 regressions: FAIL, both bugs are still there (bugs 2 and 3).

## Bugs
1. MEDIUM, special input takes a card by accident. When the star falls, Space (the special key, which the stage-1 banner teaches) or pad A (also special) takes the highlighted card at once, unread. X, K and Shift do not. There is no grace delay before input is read.
   Repro: `timeout 30 godot --headless --path . -s tests/qa/cards_space.gd`. Expected: special keys are ignored during the pick, or there is a short delay. Actual: "Space during pick: picking=false took={heavy_rounds}". Cause: sortie.gd:1043 (`ui_accept` includes Space; JOY_BUTTON_A) against _is_special at sortie.gd:188-192.
2. MEDIUM (regression from v0.12, still open), fire_cd = 1.0 / rate drops the leftover time (sortie.gd:324). Shots land on whole frames, so guns fire slower than stated, and some Hot Barrels stacks do nothing. Measured at 60 fps: Contrary 5.5/s against 6.0. Cutter 10/s against 12. Cutter with Hot Barrels x2, x3 and x4 all fire 15/s (nominal 15.6 and 19.2), so stacks 3 and 4 (and Matchbook) are wasted on fast guns.
   Repro: `timeout 60 godot --headless --path . -s tests/qa/cards_probe.gd` (FIRE lines). Fix idea: `fire_cd += 1.0 / rate`.
3. MEDIUM (regression from v0.12, still open), the Parcel Drop parcel never bursts on contact. It bursts only when its fuse ends (sortie.gd:851-857). With a foe at 80 or 200 px, one parcel deals 0.5 damage; at 400 px it deals 4.0. Bigger Parcels makes it no better up close. The Parcel Drop is the weakest ship by far (bot 0/8 on stage 1, 2/8 on stage 4, 63 s in Starfall).
   Repro: `timeout 60 godot --headless --path . -s tests/qa/cards_parcel.gd`.
4. LOW, pick spacing does not match DECISIONS. Code: `next_pick = kills + 12 + 6 * picks` (sortie.gd:986), so the gaps are 8, 18, 24, 30, 36, 42. DECISIONS says "each one 6 kills further apart than the last", which gives 8, 14, 20, 26. Either the code or the doc is wrong. Repro: cards_all.gd ("gaps between picks").
5. LOW, a redraw can show the same three cards again (5 of 500 seeds), which wastes the only redraw. _reroll only sorts the old cards last and never leaves them out (sortie.gd:1020-1023). Repro: cards_all.gd ("redraw gave the very same 3 cards").
6. LOW (doc), the DECISIONS v0.13 bot claim of about 78% on stage 5 is stale. Measured 89% overall (95% without the Parcel Drop) over 92 runs. Repro: `timeout 600 godot --headless --path . -s tests/bot.gd -- runs=10 ships=contrary,cutter,sloop,raider,express,rateup pilots=nero stage=4`.
7. LOW (design note), the Bootleg yard card (Knock-off) is left out until you hold a card, so a Bootleg ship's first offer never has a yard card. The hangar still lists Knock-off as favoured.
