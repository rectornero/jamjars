# Contrary Quest: All Aboard: decision log

Every call, newest at the bottom of its section. **Nero** = final; *provisional* = Claude's call (Claude Opus 5.5, thread "Invent and prototype a Contrary Quest JJ", 7 Dec 2026), open to veto. Claude's mistakes are recorded as Claude's.

## Brief

- **Nero, 7 Dec 15:21:** build two extra Jam Jars "on your own, based on my choice style"; prioritise "Contrary Quest" titles; reuse as much art as possible; license-check everything; every JJ follows the template with a gacha.
- **Coordinator brief:** this jar is extra one: a "Contrary Quest: ..." title in the Starchasers world, a genre none of Nero's seven use (shooter, bonding talk, dating, quest matching, walking mystery, puzzle, cat), playable before 19:00 Rome.

## Pitch and genre

- *provisional:* **Reverse tower defence.** The Creep's gold-shined fauna charge the Contrary; the crew take the shine off; a creature with no shine left is calm and moves in. Nobody is ever defeated. Why: the Starchasers arc already turns every boss into a friend who moves into the ship (Chronicle: "A home for the beaten"); a tower defence is a genre none of the seven use; the inversion ("defend the ship by letting everyone in") is the Contrary joke in Nero's style.
- *provisional:* Title **"Contrary Quest: All Aboard"**. Checked: "All Aboard! The Twilight Train" and "All About All Aboard" exist on Steam, so the store name always keeps the "Contrary Quest:" prefix. A web search found no befriend-the-enemies tower defence with this shape (close ideas: a heal-the-enemy TD jam entry, a bribe-the-goblins TD). Search done 7 Dec 15:24.
- *provisional:* Hook: "A tower defence where nobody gets defeated."

## Canon (from rectornero/starchasers README and the Chronicle II codex)

- Weary Reach, its three maps (The Landing, The Mossway, The Drained Hollow), its fauna (slime, moth, armadillo, eel, goat, jelly), the Stamina Leech at the end of the Hollow, Charlotte casting from nothing so the Leech can't drain her, Nero sitting down with the Leech and offering it the engine room, Laura's Round Numbers, Zephir rewinding, Aria's heart lantern, Lucene the diligent apprentice who makes Charlotte stronger, the black guide cat walking ahead. All used as written.
- *provisional, apocrypha:* ordinary fauna moving into the ship. In canon only bosses move in; a win "calms the nest for good". This jar lets everyone in; it stays a spin-off joke and never feeds back into Starchasers canon.
- *provisional:* the crew's tower abilities are new mechanics drawn from canon traits, not canon skills.
- Jimmy and Jesse (bootleg summoners, an Office proposal in the Chronicle) run the stall. They have no art, so the stall uses the Starchasers dock painting.
- No Dimwick art (REUSABLE-ART row 16).

## Core loop

- *provisional:* **Each crew member is unique and hired once** (6 towers in all), upgraded twice ("Lazy", "Mildly bothered", "Actually trying"), and can be moved (they stroll, inactive up to 3 s). Why: the crew are people, not turrets, and few towers make placement the puzzle.
- *provisional:* Crew carry over between maps, sitting on the bench; placing them again is free.
- *provisional:* Arriving still shining = **Mess** (1, +1 per 60 shine left, at most 3; the Leech fills it). 25 Mess and Laura closes the doors: the run ends, nobody hurt. (v0.2: was 1 per 25 shine and 20 Mess; a scripted run with plain hand-picked spots closed the doors on map 2 even on Calm Seas, too harsh for a first play.)
- *provisional:* Waves are called by the player (Space). No clock anywhere. Speed 1x/2x and pause.
- *provisional:* Crew: Nero (slow, big, stops the creature, naps to charge up to double), Laura (rounds shine down to the next tidy number, capped, ignores armour), Charlotte (steady flame beam, immune to the Leech's drain, x1.5 with Lucene close), Zephir (rewinds a creature along the route, twice each, goats refuse), Aria (slowing aura, moths slowed more), Lucene (small fast hits, +20/30/40% speed to crew within 150 px).
- *provisional:* Fauna traits: slime sits down every few steps, moth fast, armadillo halves everyone but Laura, eel very fast, goat sturdy and stubborn, jelly glows back when left alone. Leech drains crew within 200 px to half speed (not Charlotte), rewind a third, Nero's stop 40%.
- *provisional:* Three maps, 11 waves: Landing 4, Mossway 4, Hollow 3 with the Leech in the last.
- *provisional:* Difficulty "shifts": Calm Seas (x0.75 shine), Standard Shift, Double Shift (x1.2).
- *provisional:* Verdicts: ALL ABOARD (everyone, including the Leech), FULL HOUSE (90%+), ROOM TO SPARE (60%+), DOORS CLOSED.
- *provisional:* Ending: two story CGs from Starchasers (sit_with_leech, leech_engine) with the Chronicle's line ("It wanted to be full. Just once." / "Honestly, same.").

## Balance (sim bot, tests/sim.gd)

- First pass was far too easy (bot 100%, 99% aboard on every shift). Cut favours per calm about in half, wave bonus 15 + 3 per wave, creatures shine 11% more each wave, Leech 2,000 shine, start 150 favours, Double Shift x1.2.
- Result (8 runs each): Calm 100% cleared; Standard 87% cleared, 97% aboard; Double Shift 0% cleared for the bot, 82% aboard. The bot places greedily by route coverage; a thoughtful player should beat Double Shift.
- **Claude's mistake (fixed):** a Leech barging in set the run to lost and then, the same tick, the empty field marked the wave and run as won. Fixed by stopping the tick once the doors close.

## Free gacha (from the kit)

- *provisional:* **Jimmy and Jesse's Rate-Up Stall**, banner "Totally Real Rate-Up". 12 hats (6 common, 3 rare, 2 epic, 1 legend) that every guest who moves in wears; pick one on the title ("Welcome hat"). Cosmetic only, odds printed, Take directly, Open the greenhouse, no pity, dupes only count (kit rules).
- *provisional:* Pull resource **Thank-you Notes**: one per eight creatures who moved in, +5 if the Leech moved in, per finished run only (sim: about 26 a Standard run). 1 note or 1 Lumen a pull.
- Lines: "Jesse, the odds are printed. We have to print them now." / Legend: "That one was real?" "They're all real, Jimmy. That's the joke."

## v0.3 calls (Claude, 7 Dec ~16:20 UTC, Nero away)

- **Shore leave**: any single map can be played from the title, all open from the start (studio rule: everything easily unlockable). Waves keep their place in the run's growth curve, so later maps get extra start favours instead (Mossway +100, Hollow +450). Sim, Standard, 12 runs each: Mossway 91% cleared, Hollow 66% cleared with the Leech moved in. Shore leave pays Thank-you Notes the same way as a full run and does not set the Best line.
- **Speech bubbles**: crew lines now show over the speaker instead of the ticker (on placing, on each coax, and now and then while working). Coax lines are new and written in each crew member's voice; Laura's uses her canon "Logged, of course."
- **Guest list**: the results card shows who moved in, by kind, with counts.

## v0.4 calls (Claude, 7 Dec ~16:40 UTC, coordinator asked for more: map, creatures, upgrade choices, Double balance, juice)

- **Fourth map, The Pumphouse**, between the Mossway and the Hollow (14 waves now). Backdrop = Starchasers `hollow_s1`, which the Starchasers story already uses as the Pumphouse. Crew chat after it.
- **Tap Drip**: canon Weary Reach pump foe. Light, quick-ish, comes in puddles; Charlotte's flame only half works on it (fire and water), so she isn't the answer to everything.
- **Habits**: the last coax is a choice per crew, named in their voice (e.g. Laura: Reading glasses = +20% range, Quick sums = +25% speed). Choices never lock anything else.
- **Double Shift was unbeatable** (the Leech scaled with the full x1.2). Now the Leech scales by the square root of the shift, and its shine went to 2700 to match the stronger crew (habits, one more map of favours). Sim, 12 runs: Calm 100%, Standard 100%, Double 75% cleared (bot places well; people will find it harder). Shore leave extra favours 100/150/550.
- **Juice**: wave banners, the Leech gets its own banner and a shake, small shake when a creature barges in, gold sparks when one calms, gold rings at the door when guests board. Shake is off with Reduce motion.

## v0.5 calls (Claude, 7 Dec ~17:15 UTC; Nero: "Can't we improve content too?")

- **Mara joins** as a 7th crew member: hammer stomp, every creature close by loses a little shine and stops, startled. Lines from her canon voice ("Me! Me! Pick me!", "Do it again!"). Habits Running jump / Again! Again!. v3 redesign sprite, Tsuyuki credit extended to her.
- **Road finds** between maps, pick one: A Jar of Moonberry Jam (+60 Favours), A Moss Pearl (-5 Mess), A Tin of Lamp Oil (Hedda's; shining creatures 12% slower for the next map). All three are canon Weary Reach finds from Starchasers.
- Leech shine 3000 to match the extra crew member. Sim, 8 runs: Calm 100%, Standard 100%, Double 75%. Shore leave Mossway extra favours 200 (Double was 3%).
- Fixes from the test thread (Test and polish All Aboard): Shore leave shows all four maps; shore wave numbers count within the map; buttons never take focus, so Space only calls the wave; DejaVu Sans fallback so the stall's rarity shapes show on the web build; Lumens saved to user:// on web (kit fix, also in kit/); Give up pays no notes; Settings > Back unpauses; Leech calm burst at the Leech; wrong-spot sound. tests/qa.gd merged from that thread (146 checks pass).

## v0.5.1 (17:25 UTC, after the test thread's casual-player sim)

- A casual bot (random spots, never moves anyone) cleared 0% of Standard and 3% of Calm; the Mossway was the wall. Calm Seas shine 0.75 -> 0.6, Mossway wave 2 has 2 goats (was 3), wave 4 has 4 goats and 8 eels (was 5 and 10). Casual Calm now 15% cleared with 97% aboard. Leech 3000 -> 2800 (smart bot: Standard and Double 100%), Shore leave on the Hollow +1000 favours (it was nearly unbeatable at 3000). Kinder on purpose: nobody gets defeated in this game, and the road finds aren't counted by the bots.

## Scope (JJ rule)

- **Nero, 7 Dec 12:26:** focused scope; extend only if the jar succeeds.
- Cut for now: Alfred's party as extra crew, crew talks between maps, a hat preview on the stall cards, a painted stall banner with Jimmy and Jesse, endless mode, gamepad.

## Conduct gate

- [x] No timers, countdowns, energy, daily rewards, streaks or growth while away (waves are called by the player)
- [x] No money on chance; nothing sold; Lumens only spent, never granted
- [x] Odds printed; Take and Open the greenhouse work; pulled items untradeable (kit)
- [x] Text size, reduce motion, high contrast, volume and music honoured; rarity shown by shape and word (kit)
- [x] DECISIONS, LICENSES and DEVLOG written; kit synced with tools/sync_kit.py
- [x] Scope focused
- [ ] Hosting: not decided (itch.io or Cloudflare Pages)
