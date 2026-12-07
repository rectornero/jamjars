# Contrary Cat: balance notes (sim, 7 Dec 2026)

`godot --headless --path . -s tests/sim.gd -- weeks=20 noise=0.1` (the cat bot plays 280 days in ~16 s).

The bot is a fair-but-not-clever player: it avoids being seen on forbidden things unless it can finish before Ines arrives, hops down when chased, waits near Wants that open at her next stop, meows to pull her out of a room, scratches the shut bedroom door, and sticks to one target. It doesn't plan around her whole timetable or use lamps, so its numbers are a floor for a human with undo.

Latest run (v0.6):

| Want | Bot % | Notes |
|---|---|---|
| box, plant, door | 96-100 | Warm-ups. Fine as day openers. |
| cup, tap | 68-80 | Two swats after the "slide" twist. |
| shadow, psst, doorway, laptop, pillow, vacuum | 35-60 | The core: timing her rounds. |
| sun, keyboard, chair | 23-36 | Narrow windows (blinds at noon; the call; 8 turns of warm chair). Read her timetable on the day card. |
| stare, lap, laundry | 6-13 | Planning Wants: the dark hall after her evening tidy, her lap during read/TV, laundry behind a shut door. The bot is weak here; a human with the timetable does better. |

Average Wants per day (of 4): day 1 is 4.0 (tutorial-easy), then 1-3 with the house learning, week 2 days ~0.6-2.5.

## Changes made from these runs (Claude, provisional)

1. Ines's timetable is fixed per day; interruptions eat into stops instead of shifting the day; each stop gets at least 5 turns unless the next one is also due. (Before: one meow at the front door could wipe out laundry day.)
2. Turns are 15 minutes (64 a day) so stops last long enough to plan around.
3. She steps over a cat sitting in a doorway after one turn (no deadlocks), and a scratched bedroom door brings her to open it for 6 turns.
4. Laptop stays warm 8 turns after work or a call; her chair 8 turns.
5. Lap needs 2 turns; the vacuum counts within two steps (she now vacuums 1 tile a turn).
6. Smug: ~6 a day for the bot (8-11 for a good day), so two weeks buy ~20 pulls or a Legend Take (150). Pull price stays 5.

## v0.7: can every Want be done? (`tests/reach.gd`)

`godot --headless --path . -s tests/reach.gd -- weeks=8 tries=6 noise=0.25`: for every day, restore the day's start and send the bot after each Want alone (6 tries, some noisy). Before the fixes 5 pairs were never managed (laundry days 3 and 10, stare day 5, lap days 12 and 14); all were bot blind spots (a shut bedroom door, no prep for the dark hall, no prep next to her on the sofa), not impossible Wants. After: every pair managed; lowest are doorway day 9 (50%) and psst day 11 (37%).

Full-play bot after v0.7 (20 weeks): 6.0 Smug a day, 0.4 scoops a day; days 5, 12 and 14 are the hard ones (bot ~0.7-0.9 Wants), which suits them: two bedroom Wants behind the door, and the finale.

## v0.8: hand-played hard days

- Found by playing day 5 move by move: the "watch" twists sent Ines to the checked room at every change of stop, about 4 turns each, so by evening she skipped stops (dinner vanished, so no psst-psst). Fix: she checks only when on time. Bot after the fix: 6.4 Smug a day (was 6.0); day 5 1.9 Wants (was 0.9), psst 41%, vacuum 77%, lap 33%.
- Day 5 by hand: 3 of 4 (scratch the bedroom door while she works, hide in the shadow under the bed, she folds and leaves, pillow then laundry while she calls you, psst done because she never saw you). Stare can't fit: the door shuts you in. Choose three.
- Day 12 by hand: shadow under the sofa during the vacuum, then the dark hall, then her lap while she reads (2-3 of 4 depending on timing).
