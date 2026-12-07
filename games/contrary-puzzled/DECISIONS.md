# Contrary Puzzled: decision log

Every call, newest at the bottom of its section. **Nero** = final. *provisional* = Claude's call, open to veto. Claude's mistakes are recorded as Claude's.

## Brief

- **Nero, 2026-12-07 15:21 UTC:** "Contrary Puzzled: puzzle solving and adventure, but they are about the hero being scared of very small things, so everything becomes extremely hard. Pixel art." Follows the JJ template (free parody gacha). Reuse artwork, licence-check thoroughly.
- **Nero, 15:26:** hard stop 19:00 Rome; playable build on the PC by 18:30 Rome. Cut scope rather than overrun.

## Scope (JJ rule)

- **Nero, 2026-12-07:** every Jam Jar keeps a focused, manageable scope and grows only if it succeeds.
- *provisional:* jam scope = 18 solver-checked rooms (10 in v0.1, 14 in v0.2) on one road, story cards between rooms, one Wardrobe banner. Cut for now: overworld map you walk on, more small things (spiders, snails, dandelion seeds), courage meter, level editor, Ghost run (the solver could replay rooms like Contrary Garden's Ghost Year).

## World and hero

- *provisional:* set in the Skulled Ones' Marrow Country (studio lore, `LORE.md`), because their whole culture prizes fighting anything. The contrary joke lands harder: the champion of three hundred duels walks round a crumb. Reuses Grimgor, Sister Vex and Mother Vorga from Contrary Garden, and Wellbreaker from the lore sheet.
- *provisional:* hero **Hornwall**, a new Skulled One (name search 7 Dec: no game character found). The story: he carries the Horn Tithe to the Bone Altar. Ending: Mother Vorga says walking round a crumb was the bravest thing he did.
- *provisional:* "adventure" = a road of rooms with story cards before each room and a line after it. A walkable overworld is cut for the jam.

## Core rules (as built, `scripts/rules.gd`)

- *provisional:* **Fear radius.** Hornwall will not stand on a square next to any small thing, diagonals included. Squares are hatched red so it is always readable (toggle "Fear zones").
- *provisional:* **Turn order.** He acts; then every small thing moves; then, if one ended next to him, he **panics**: backs off the way he came until he is clear. If he can't get clear he **freezes** (undo or restart). Panic is a tool as well as a punishment.
- *provisional:* **Big things are fine.** Crates push like in any box puzzle. A crate pushed onto a still small thing covers it ("Out of sight, out of mind") and the fear goes; push the crate off and the thing is back. He will never step onto the uncovered square.
- *provisional:* **Jam jars** (a nod to the suite's name) catch anything: push one onto a small thing, or let a walking one crawl in. A full jar can't be touched again, so it becomes a wall.
- *provisional:* small things: crumb, button, pebble, thimble (still); ant (walks straight, turns at a block), ladybug (walks toward him), moth (flies to the nearest lit lamp, else to him, because his armour shines). Lamps toggle when he bumps them.
- *provisional:* no fail timer, no lives. Undo is free and unlimited, Restart is R, and **Hint** shows the next step of a real shortest solution (the solver runs from where you are). Accessibility over purity.

## Rooms

- *provisional:* every room is proven solvable by `tests/solve.gd` (breadth-first over the real rules), and par = that shortest solution. Rooms 1-5 are hand-made tutorials, one idea each. Later rooms were found by `tests/gen.gd` (random rooms of a theme, scored by how much fear lengthens the walk and how many covers, jars, lamps and panics the solution needs) and then named and checked by hand.

- *provisional (v0.2):* 14 rooms, ordered by solution length and the naive bot below. New: Button Hall, March of the Ants, Two Moths, The Chase. Story lines are keyed by room name so rooms can be reordered.
- *provisional:* `tests/bot.gd` is a naive playtester (walks at the gate, sometimes wanders, never undoes). It wins only the first room and freezes often from room 4 on, which matches the brief ("everything becomes extremely hard"). Free undo, Restart and the solver Hint are what keep that fair. A freeze shows how to undo straight away.

- *provisional (v0.3):* **Ghost walk (G)**: the solver walks the whole room from the start at about four steps a second, like Contrary Garden's Ghost Year. It never pays Nerve and any key stops it. With Hint, nobody is ever stuck.
- *provisional (v0.3):* one generated room (Vorga's Sewing Room) starts with Hornwall already next to a thimble. Kept: he starts the room shaking, which suits Mother Vorga's house.

- *provisional (v0.4):* mouse and touch: click a square to step one square toward it, click Hornwall to wait. Ending screen with totals and Mother Vorga's verdict (BRAVEST OF THE MARROW COUNTRY needs every par).
- *rejected (Claude, v0.4):* an easier "Brave Face" assist where diagonals stop scaring him. The solver showed it makes The Picnic, Lamplighter and The Bone Altar unsolvable, because those rooms use panic as a way to move. Hint and Ghost are the assists instead. (`tests/solve.gd -- brave` re-checks it.)

## Free gacha (from the kit)

- *provisional:* pull resource **Nerve**, earned per finished room only: first clear +4, first time at par +3, replays +1. Never per day, streak or login.
- *provisional:* one banner, **Hornwall's Brave Face**: 16 looks (plates, capes, horn tips) that palette-swap his sprite. Cosmetic only, never a rule. 3 Nerve or 1 Lumen a pull, kit odds 70/22/7/1 printed, Take directly at 1/3/10/30 pulls, Open the greenhouse unlocks all. The Merch Toss ceremony and cards reuse the kit theme made for Contrary Garden; only the banner scene is new (pixel Wardrobe stall).
- *provisional:* **Open the road** on the title unlocks every room (studio rule: everything easy to unlock).

## Art and sound

- *provisional:* pixel art drawn as code (16x16 palette grids in `scripts/pix.gd`) in the Pastel Metal palette. Small things are drawn really small, on purpose. No AI images were needed, so no GPT Images lock was taken.
- *provisional:* chiptune placeholder sounds synthesised in code (`tools/make_sfx.py`). One 17-second chiptune loop (`tools/make_music.py`) that opens with the studio's Dawn horizon motif (LIC-027), then tiptoes; Music volume is in Settings.
- *provisional (v0.2) juice:* squash on every step, dust when a crate moves, pink sparkles when a jar catches something, sweat spray on panic, lamp sparks, confetti and a ring from the gate on a win, and little hearts over ladybugs when he is near (they like him; that is worse). Reduce motion turns all of it off.
- *provisional:* fonts Pixelify Sans (OFL) for text, Metal Mania (OFL) for titles.

## Conduct gate

See `TEMPLATE.md` section 9. No timers, energy, streaks or daily anything; no money; odds printed; Take and greenhouse work; pulled items untradeable (kit). Checked 2026-12-07 at the jam build.

## v0.6 calls (Claude, 7 Dec 16:30 UTC)
- New rooms go BEFORE the Bone Altar so the altar stays the finale; old saves are migrated rather than wiped.
- One room ("The Thimble Drawer") had a stray void cell from the generator; it became floor and was re-solved.
- Picked by generator score (moves with smalls vs moves without) from themes not yet on the road: mixed x2, thimbles, lampjar.
- Second music loop (altar dirge, D minor) from The Chase (room 14) to the ending; menus and early rooms keep the road loop.
- Idle line: after 15 s without a move Hornwall says one flavour line. It changes nothing and repeats only after the next move, so it is not a timed mechanic.
- Garden words cleaned out: "Merch Toss" -> "Brave Face" stall, "Open the greenhouse" -> "Open the wardrobe" (same kit unlock_all), kit panel's "The Fence" collection -> "The Rail" (swapped in main.gd, kit untouched because the template thread owns it).
- The Way Home is optional and comes after the ending, so the story still ends at the altar; the verdict ignores it.
- Bad Dreams instead of a "daily puzzle": a daily seed is a clock mechanic (studio rule: none). Any code, any time, shared by hand. Reward stays tiny (1 Nerve) so dreams never beat the road for Nerve.
- Second hero (coordinator, 16:54: "a second hero or mechanic twist across a short chapter"): Wellbreaker, afraid of the dark. Kept to 3 rooms after the homecoming so the main story is untouched (JJ scope rule). Light radius 2 (Chebyshev); a moth within 1 of a lamp smothers it; the gate square always counts as lit.
