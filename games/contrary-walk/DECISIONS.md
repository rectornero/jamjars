# Contrary Walk: decision log

Every call, newest at the bottom of its section. Mark who made it: **Nero** (final) or *provisional* (Claude's call, open to veto). Claude's mistakes are recorded as Claude's. All times UTC, 2026-12-07.

## Brief

- **Nero, 15:21:** "Contrary Walk: a game about this guy walking around the house everyday. It's boring, until you connect pieces together, and find out a lot of dark truths about your neighborhood. 2D explorer + dialogues. Art: drawn by hand. Pastel colored, then it shifts to dark." Follows the JJ template (free gacha). Reuse artwork where possible; license check thoroughly.
- **Coordinator note, 15:22:** teen-rated; "every day" means turns, never the real clock. **Nero, 15:26:** hard stop 19:00 Rome; playable on the PC by 18:30 Rome.

## Scope (JJ rule)

- **Nero, 2026-12-07:** every Jam Jar keeps a focused, manageable scope and grows only if it succeeds.
- *provisional:* one street (Linden Row), six neighbours, three places to look at, one mystery with five truths, two endings. About 20 to 40 minutes.
- *provisional (v0.4):* the template's "Watch a Ghost Year" becomes a **Ghost walk** on the title: Ned walks home to pond on his own while the five truths land every two seconds, so anyone can see the whole pastel-to-dark arc in 16 seconds without spoilers in text. It doesn't touch the save.
- *provisional (v0.4):* so nobody feels lost (Nero's feedback on Contrary Garden), the Notebook button reads "something fits" whenever two held pieces tie, the first piece says "press N", and the first tie-able piece says "open the notebook and tie two pieces".
- Cut for now, extend if it succeeds: inside of houses, more streets, Ned's own house and back story, voice blips, a second mystery, controller support, keyboard menu navigation.

## World and story

- *provisional:* "this guy" is **Ned Lark**, retired, walks daily because his knees and his doctor say so. The walk runs along one street from his door (No. 1) to the pond and back. Walking the whole street takes about 12 seconds; the boring part is the sameness, not the distance.
- *provisional:* the dark truths are ordinary crimes on one street, teen-rated: the cheerful Committee chair, **Mr. Fairweather**, has been sending unsigned typed letters to scare families out, buying their houses cheap through his own company, cashing the pension of **Mr. Hollis** at No. 9, who "moved to his sister's in March" and in fact never left (something was buried behind No. 9's hedge). A death is implied, never shown.
- *provisional:* five truths, each from two pieces: He never went to Saltby; The monthly donation; Who buys the Row; The sticking 'e'; Behind the hedge. Seven decoy pieces (sourdough Gerald, the roses, the newsletter, the Queen of No. 6, Rafi's bag, Constance's walk, the ducks) so tying is a real choice.
- *provisional:* each person says one new thing a day at most (the first unsaid line whose day and truths have come), otherwise a filler line that gets more guarded as the Row darkens. This keeps the "same walk every day" feel and paces the mystery: the sim's perfect walk takes 5 days.
- *provisional:* ending at No. 9's back hedge once all five truths are known: **tell** (write to the police in town; palette settles at "true" rather than pastel; stamp THE ONE WHO KNEW) or **walk** (put the notebook in a drawer; palette snaps back to a forced pastel; stamp JUST A WALK). Neither is punished; telling gives 6 more Pebbles.
- *provisional (v0.3, after Nero asked for maximum progress before 19:00 Rome):* a third ending, **pin** (Ned pins every piece to the Committee noticeboard; the whole Row reads it; stamp LINDEN ROW KNOWS; same Pebbles as telling). Fairweather's own board turned against him felt like the Row's ending, not only Ned's.
- *provisional (v0.3):* neighbours react once to truths they'd care about (13 short reactions), said before the day's line so they never cost a piece. Mr. Fairweather moves to stand by No. 9 once four truths are known. Going home shows an evening diary page with the day's pieces and truths before the next morning.
- *provisional (v0.6, Nero 18:07 Rome "Can't we improve content too?"):* a seventh neighbour, **Ruth Hollis**, Arthur Hollis's sister, waits outside No. 9 once Ned knows "He never went to Saltby". Her piece (the pension is still paid out) is a second way into "The monthly donation". Daily **walk events** from day 2 to 7 (day 1 stays boring on purpose): a balloon in a tree, a lost-cat flyer (decoy piece), the L.R. Homes van taking the Abaras' piano, a "Loveliest Row" banner, a skip with a shoebox of typed letters, smoke behind No. 9. A second street section was considered and parked (scope rule, and 35 minutes left).
- *provisional:* no fail state, no limit on days. Wrong ties cost nothing (counted as "threads cut" on the result card). "Mull it over" gives a hint that names whose words fit together.

## Look and sound

- *provisional:* **no GPT Images in v0.1.** Images are scarce today and the brief wants a hand-drawn look, so everything is drawn in code with hand-drawn rules: wobbly double strokes, uneven fills, scribble hatching, and a "boil" (lines redrawn slightly differently six times a second, like animation on paper). The Switchboard lock was not taken because nothing was generated.
- *provisional:* reuse: nothing in the studio's painted or pixel art fits a hand-drawn pastel street, so the reuse is the kit (gacha, theme, settings, Lumens stub) and the studio's "Dawn horizon" motif (LIC-027) as the first four notes of the walk tune.
- *provisional:* darkness = truths known / 5, eased over about 2.5 seconds after each truth. It drives every colour (sky, houses, people, UI cork), line wobble, hatching, crows on the wires (2 bluebirds become 8 crows), wilting roses, bare trees, a moon instead of the sun, lamp glow, No. 9's twitching curtains, the ducks all facing No. 9, and the music crossfade (music box in F major to the same tune in F minor over a drone).
- *provisional:* fonts Patrick Hand (body) and Gloria Hallelujah (titles), both OFL.
- *provisional:* the dialogue box sits at the top of the screen so the people stay visible below it.
- *provisional (v0.2):* Ned thinks out loud once per walk at six spots (roses, No. 4, bakery, noticeboard, No. 9, pond), three moods each, so the boring walk has a voice that turns. Paper grain over the street; a vignette closes in as darkness rises.

## Free gacha (from the kit)

- *provisional:* banner **The Lost & Found Box** at the Committee Hall, kept by Mrs. Dabney. The joke under the joke: "Everything in here belonged to someone who moved away" (a bobble hat tagged ABARA, Hollis's lantern handed in by Mr. Fairweather).
- *provisional:* 12 cosmetic items in four slots (hat, neck, in hand, company). Legend: "A Small Dog That Isn't Pudding", who follows Ned. Nothing changes a line of the story. Wardrobe screen on the title.
- *provisional:* pull resource **Pebbles**: 12 per finished walk, +3 per truth, +6 for telling, + up to 6 for a short walk (14 minus days, never negative). A one-time welcome of 15 so the box can be tried before the first ending. 5 Pebbles or 1 Lumen a pull. Kit defaults otherwise (odds printed, Take directly at 1/3/10/30 pulls, no pity, Open the greenhouse via the kit).
- Known kit gap: the kit panel's collection column is titled "The Fence" (Contrary Garden's name). Left as is; a kit change would belong to the template thread.

## Controls and accessibility

- *provisional:* A/D or arrows to walk, or click where to go (clicking a person walks there and talks). E/Space/Enter to talk or read, N or Tab for the notebook, Esc for the menu.
- *provisional:* buttons don't take keyboard focus, so Space and E always act on the walk, never on a remembered button. Cost: menus are mouse-only in v0.1.
- Settings honoured: text size (all labels), reduce motion (no boil, no camera slide, no typewriter text, instant palette change, no bobbing), high contrast (black ink), volume and music. "Odds always shown" is listed as locked.

## Tests

- `tests/sim.gd`: four bots, 300 walks each, ~3 s. Perfect: 5 days. Thorough (meets everyone, spots 60% of pairs a day): median 7. Casual: 13. Lazy: 17. Nobody gets stuck. Pebbles 33 to 39 a walk (so a Legend Take, 150 Pebbles, is about four walks).
- `tests/play_test.gd`: plays a whole walk through the real screens with key presses. 0 fails.
- `tests/shot.gd`: 13 screens to PNG (xvfb-run). `tests/wardrobe_shot.gd`: wardrobe with everything unlocked.

## Conduct gate

- [x] No timers, countdowns, energy, daily rewards, streaks or growth while away (days are walks)
- [x] No money on chance; Lumens never sold or granted by the game
- [x] Odds printed; Take and greenhouse from the kit; pulled items untradeable
- [x] Every setting honoured; rarity readable without colour (kit shapes)
- [x] DECISIONS, LICENSES and DEVLOG up to date; kit synced
- [x] Scope focused
- [ ] Hosting: not published (prototype on Nero's PC only)
