# Contrary Cat: decision log

Every call, newest at the bottom of its section. **Nero** = Nero's call (final). *provisional* = Claude's call, open to veto. Claude's mistakes are recorded as Claude's.

## Brief

- **Nero, 2026-12-07 15:21 UTC:** "Contrary Cat: a game about a black cat that lives in the house. The objective is to do whatever you want, even if your owner disagrees." Follow the JJ template (free parody gacha), reuse artwork, license check thoroughly. Hard stop 19:00 Rome, playable on the PC by 18:30 Rome.

## Scope (JJ rule)

- **Nero, 2026-12-07:** every Jam Jar keeps a focused, manageable scope and grows only if it succeeds.
- *provisional:* one house (5 rooms), one owner (Ines), one week (7 days), 12 Wants, 12 cosmetics. Cut for now: more houses, a second pet, outdoor trips, voiced lines, photo mode, real-clock anything.

## Core loop (all *provisional*, Claude 15:25–15:45 UTC)

1. **Turn-based, not real-time.** Every other cat-mischief game we checked (Untitled Goose Game, Bad Cat, I Am Cat, Catlateral Damage, Little Kitty Big City, Cat Chaos) is real-time physics or stealth. A still, readable puzzle fits the Contrary family (Contrary Garden is turn-based too) and stands apart. A day is 64 turns of 15 minutes, 08:00 to midnight; nothing moves unless you act.
2. **Wants, not a to-do list of pranks.** Each day has four Wants (nap in the sunbeam, push her cup off the counter, sleep on her pillow...). Some break the House Rules (red ✗): more Smug, and she'll come to scoop you if she sees you.
3. **Ines is not an enemy.** She never punishes. If she sees you on something forbidden she says NO and tiptoes over (1 tile a turn); get down and she lets it go; reach you and she carries you to the nice bed she bought. On her rounds she walks 4 tiles a turn and keeps a timetable (coffee 09:00, then 11:00, 13:40, 16:00, dinner 18:20, 20:20, bed 22:40); interruptions eat into her stops but never shift the day, and she always gets at least a turn at each stop unless the one after is due too (Claude, after the sim showed a single meow could wipe out laundry day). Her next steps are shown as footprints (the "neighbours announce their move" idea from Contrary Garden).
4. **Black cat mechanics.** Hatched shadows (under the table, sofa, bed, desk, coat rack) hide you anywhere. From 18:00, rooms are dark unless she's in them with the lamp on; you can knock lamps over. In the dark you're two yellow eyes.
5. **Tools:** Swat (cups, the plant, lamps, lids: loud, she comes to look), Meow (she comes to you, then ignores meows for 8 turns). Moving Ines around the house is the puzzle.
6. **The house learns.** Every Want you do, she counters next time: blinds at noon, lids, a shut bedroom door, the cup pushed back from the edge, more checks of a room. One twist per completion, shown on the day card.
7. **Defiance bonus:** a rude Want finished while she's watching (or coming) earns +1 Smug, "She saw. You held eye contact."
8. **Undo** by default (it's a puzzle); "Proper Cat" toggle on the title turns it off. Replay a day from its result screen (takes back that day's Smug and learning).
9. Owner name **Ines**, cat called **"Pumpkin"** by her ("You disagree"). Ines's fridge notes carry the warmth: she disagrees, she adores you.
10. **Cross-jar nods:** the spiky houseplant is a painted Contrary Garden thistle ("from the neighbour with horns"); the epic box is "Grimgor's merch crate".

11. **Week 2, "She's onto you"** (*provisional*, after the coordinator relayed "more days"): days 8-14 add the vacuum (Ines vacuums the living room in a loop), her warm chair, her lap, doorways and watching her from the shadows. What the house learned in week 1 stays. A verdict after each week.
12. **Balance from the sim:** see `BALANCE.md` (timetable, 15-minute turns, step-over, door scratching, windows).
14. **Every Want can be done on every day** (Claude, 7 Dec 16:15): `tests/reach.gd` replays each day from its start and sends a bot after one Want at a time; all 56 (day, Want) pairs were managed at least once over 8 weeks of play. The bedroom door twist now lingers 5 turns after she walks through (was 3), so following her in is a fair plan.
15. **A late Ines skips her checks** (Claude, 7 Dec, from playing the hard days by hand): with the "checks the kitchen/living room more often" twist she detoured to that room at every change of stop, which made her so late that some evenings she skipped dinner (no psst-psst at all). Now she only checks when she's on time. Her panel says "Running late" when a stop is overdue. Hand-played: day 5 gets 3 of 4 (hide under her bed while she folds, then pillow and laundry while she calls you for dinner), day 12 gets 2-3 of 4. Hard days are choose-three days, by design.
13. **Feel:** day and night music loops (synthesised), hops, paw trail, the scoop carry, Ines's faces, loaf pose, one-time tips, an end-of-week picture.

## Free gacha (from the kit)

- **The Mystery Parcel** (*provisional*): Ines ordered you something; you want the box. Pull resource **Smug**, earned per finished day from that day's Wants (2 per Want, 3 if rude, +1 if she watched, +1 never scooped; minimum 2). Never per real day, streak or login.
- 5 Smug or 1 Lumen a pull, kit rates 70/22/7/1, odds printed, Take directly at kit prices, Open the greenhouse, dupes only count, no pity/spark.
- 12 cosmetics: collars, a name tag ("NOT PUMPKIN"), boxes for the box spot, and the legend **Crown of House Rules**. Looks only; worn in the Closet. No hats (Little Kitty, Big City's signature).
- Reused the kit's code-drawn cards, sigils, panels and buttons; new code-drawn banner (parcel with a cat in it).

## Conduct gate

See `TEMPLATE.md` section 9. Checked 2026-12-07 (Claude): no timers, energy, streaks, daily rewards or real-clock mechanics (rules test checks `house.gd` never reads the clock); no money; odds printed; cosmetics only; settings honoured (text size, reduce motion, high contrast, hold to repeat, volume).
