# Contrary Quest: Crew Shift: decision log

Every call, newest at the bottom of its section. **Nero** = final, *provisional* = Claude's call, open to veto. Claude's mistakes are recorded as Claude's.

## Brief

- **Nero, 2026-12-07 15:56 UTC** (via the coordinator, after the art-inventory thread pitched it): build "Crew Shift" as fully as possible before the 19:00 Rome hard stop. A one-screen management puzzle aboard the Contrary in the galley, hold, engine room, bridge and pumphouse backdrops; each night you place the redesigned crew into rooms and their quirks clash or click (Laura counts, Mara kicks the leak, Charlotte sleeps through it). Short, replayable, full of character jokes. JJ template, days are turns, art only per REUSABLE-ART.md, teen-safe, no romance.
- Must not overlap All Aboard (tower defence), Our Place (talking/friendship), Shooting Stars (shooter). It also stays clear of Contrary Questgiver (one right answer per day, matching requests to talents): Crew Shift has many good answers, the numbers show live, and the puzzle is about rest and noise over a week.

## Scope (JJ rule)

- **Nero, 2026-12-07:** focused scope; grow only if it succeeds.
- *Provisional:* eight crew (Nero, Laura, Mara, Charlotte, Aria, Zephir, Matilda, Nadir), five work rooms plus the Bunks, one seven-night week plus an endless Free Shift. Parked: more crew (Wilhelm, Martin, Alfred's party), events with choices, crew lines that react to the player's history, voice, ship upgrades.

## Core loop (provisional)

- A **night** is a turn. You place crew (two per work room; everyone else is in the Bunks) and press **Ring the bell**. No clock anywhere.
- Each room needs an amount of its job: Bridge = Watch, Galley = Cook, Hold = Stow, Engine room = Hush (keep the Leech asleep), Pumphouse = Pump. Everyone does 1 at anything, more at their skills.
- **Live numbers:** every token shows its output and every door shows out/need while you move people, so the puzzle is planning, not guessing. Ring the bell to read Laura's log (the jokes) and score the night.
- **Noise** starts at Mara kicking the leak (Pumphouse), Mara's pans (Galley), a Mara-Nadir squabble, or thunder (Squall night), and travels one room. It wakes Nero (good), wakes the Leech (+2 Hush needed) and spoils rest in the Bunks.
- **Tired:** whoever works tonight, or rests in noisy Bunks, is tired tomorrow (-1). Aria works double shifts (never tired); Charlotte sleeps through anything; Matilda cancels tiredness in her room.
- **Leftovers:** a missed job comes back the next night with +1. Nothing is lost for good.
- **Stars:** 3 for every job done, 2 for one missed, 1 otherwise. Week verdict: 20+ SMOOTH SAILING (19+ in v0.1), 14+ LOGGED, OF COURSE, else WE GOT THERE (always a happy arrival).
- **Redo this night** is free and always offered, and **Ask Laura for a plan** pencils in a strong placement (the sim's bot). No-pressure rule: the puzzle is the fun, not the punishment.
- Ship layout (who shares a wall): Bridge over Galley, Bunks and Hold; Galley and Engine room on the left; Hold and Pumphouse on the right; Engine room beside Pumphouse. The Bunks touch the Bridge, Galley and Hold only.

## v0.2 additions (provisional, 7 Dec ~16:30 UTC)

- **Captain's orders:** each night offers two of six orders (fixed per night number, so a redo shows the same two). Give one or none; each helps one way and costs another: Lights out (noise stays in its room, Bridge +1), Hot barley for all (nobody tired, Galley +1), Batten the hatches (Pumphouse -1, Hold +1), Pillow fort (Bunks always quiet, Bridge +1), Galley sing-along (Galley crew +1, Galley loud), Captain's inspection (Nero 3 anywhere, Hold +1). Why: a second lever each night, so the same crew puzzle plays differently.
- **Crew wishes:** one per night (a fixed one per week night, a random one in Free Shift). Granting it pays +3 Shift Chits and a thank-you line; never a star, so ignoring it is fine. Some wishes are gentle traps (Nero asking for the Bridge alone).
- **The Ship's Notebook:** 21 clashes and clicks, each with a clue; seen ones get a title. A collection only. New ones are tagged in Laura's log.
- **Line variants:** the main jokes have two or three versions, picked by night number, so replays read fresh.
- Sim after orders: strong bot 20-21/21, weak bot 17-20. Orders make the week a little kinder; a perfect 21 is now possible, so the top verdict moved to 20+.

## v0.3 (provisional, 7 Dec ~16:25 UTC)

- Ringing the bell first plays the night on the ship (rooms light green or red one after another, noisy rooms shake), then Laura's log opens. Reduce motion skips straight to the log.
- Missed-job mark is "×" (Oxanium has no ✗ glyph; the web build showed a box). Claude's miss, fixed.
- `tests/flow_test.gd` drives the real screens through a whole week, three Free Shift nights and a pull. The web build was opened in headless Chromium with no console errors.

## v0.4 content (provisional, 7 Dec ~17:25 UTC; Nero 17:07: "Can't we improve content too?")

- QA thread's fixes merged (commit 074ea9e): symbol font fallback for the web build, keys handled before buttons, Esc closes overlays, Enter turns Laura's log, order kept on Continue.
- **Two new crew, all modes:** Wilhelm (old mercenary: Watch 3, Stow 2; noise in the Bunks never tires him; grumbles -1 if noise reaches his work room) and Martin (ship's priest: Hush 2, Cook 2; noise that starts in his room stays there; hums Nero to sleep, 0). v3 heads from Starchasers. Canon used: Wilhelm's twenty years as a mercenary, Martin as a priest; the quirks are JJ-only. Roster cards shrank to fit ten; keys 1-9 and 0.
- **The Week Home:** seven new nights back from Sonnet, with new twists Souvenirs (Hold +2, Laura enjoys it), Band practice (the Galley is noisy all night) and Meteor shower (Bridge crew +1, nobody naps), plus Fog and Calm sea. Seven new wishes. Open from the start (everything easy to unlock); harder than the way out. Free Shift also draws the new twists.
- **Two more orders:** Story hour (Nadir reads in the Bunks, everyone there wakes fresh; Nadir can't work) and Double watch (two on the Bridge each +1; Engine room +1). Eight orders now; the pairs rotate by a stride of 3, so all eight show up across a week (QA flagged that only 3 pairs repeated).
- Inspection card now says "before the Leech's drain" (QA flag: Nero gives 2 in the Engine room).
- Notebook grows to 27 (Back in my day, A lullaby, Indoor voices, Story hour, Look up, Forty-one souvenirs).
- Balance with ten crew: the Week to Sonnet got easier, so nights 5-7 need 1 more on the Bridge. Sim: Week to Sonnet strong 21, weak 16-19; Week Home strong 18-20, weak 15-19.

## Crew quirks (provisional, JJ-only, built on Starchasers canon)

- Nero: naps on watch (0) unless Matilda or Laura is beside him or noise comes through the wall; awake he's the best lookout (3). Canon: lazy lookout, naps.
- Laura: Stow 3; rounds her room's total up to an even number ("Logged, of course."); beside Nero she logs his naps (-1); beside Nadir, he tidies the crates she just counted (-2). Canon: ledger keeper, Round Numbers.
- Mara: Pump 2, Cook 2; kicks the leak in the Pumphouse (+2, loud); loud pans; squabbles with Nadir in the same room (-1 each, loud), cheers him through a wall (+1 each). Canon: brawler, Mara and Nadir are family.
- Charlotte: Cook 3 (flame), Hush 2; immune to the Leech's drain, and the Leech copies her and dozes off, noise or not; sleeps through noise in the Bunks; alone she nods off (-1). Canon: flame mage, Leech-drain immune (as in All Aboard).
- Aria: Watch 2; lantern gives +1 to roommates; never tired (Hall double shifts). Canon: lantern, double shift.
- Zephir: Pump 3 (tide); Rewind: the first job one short in his room or next door gets +1. Canon: tide mage, rewinds.
- Matilda: Watch 2, Stow 2; keeps Nero awake; no one in her room works tired. Canon: keys, seven years in the Empire.
- Nadir: Hush 2 (reads to the Leech), Watch 2; Mara pairing above. "Quiet reader" is a JJ-only flavour line.
- The Leech asleep in the engine room is Starchasers canon; it drains everyone in the room by 1 here.
- Night lines and morning lines are new and JJ-only. Teen-safe, no romance anywhere.

## Balance (sim, 7 Dec)

- `tests/rules_test.gd`: 24 checks, including "every night can be fully done when everyone is fresh". All pass.
- `tests/sim.gd`: strong bot (40 hill-climb tries a night) 20/21 stars every week; weak bot (2 tries) 16-19. Free Shift needs 10-14 a night (raised from 8-12 after the first sim gave 2.95 stars average). About 90 Shift Chits per week, 2-3 laughs a night.

## Free gacha (from the kit)

- *Provisional:* two stalls, decor only. **Lost Property Locker** (Matilda, 12 props) and **Galley Leftovers** (Mara, 8 props, has an ended highlight so the kit's "...if we were evil!" gag shows once). Owned props appear in their room on the ship (up to 3 per room). Nothing changes a number.
- Pull resource: **Shift Chits**, per finished night: 2 + 3 per star + laughs (up to 4). Never per day. 10 Chits or 1 Lumen a pull (kit placeholder). Kit rules unchanged: printed odds, no pity, Take at 1/3/10/30 pulls, greenhouse, pulled items untradeable.
- The kit panel's right column still says "The Fence" (Contrary Garden's word), because the kit has no label key on this branch. Shooting Stars added optional look keys on its branch; use them once that kit change is merged.
- The kit's demo theme art (pennant cards, thorn panels, sigils) is reused as is.

## Name and prior art

- "Crew Shift": a 7 Dec web search found no game with that name (nearest: The Crew, Cargo Crew Driver, CrashOut Crew). Always shown as "Contrary Quest: Crew Shift".
- Genre kin: putting crew into ship rooms is a known idea (FTL's crew stations, Sunless Sea's officers). Ours has no combat or real-time, and its own rules: noise through walls, the Leech, rest in the Bunks, quirk pairs.

## Conduct gate

- [x] No timers, countdowns, energy, daily rewards, streaks or growth while away (nights are turns)
- [x] No money on chance; Lumens never granted by the game
- [x] Odds printed; Take and greenhouse from the kit; pulled items untradeable
- [x] Settings: text size, reduce motion (log lines at once), high contrast, volumes; odds always shown
- [x] DECISIONS, LICENSES, DEVLOG up to date; `python tools/sync_kit.py --check` passes
- [x] Scope focused
- [ ] Hosting: web build ready for itch.io or Cloudflare Pages; not uploaded (needs Nero)
