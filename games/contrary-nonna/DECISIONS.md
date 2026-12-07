# Contrary Nonna: Let Her Win: decision log

Every call, newest at the bottom of its section. Mark who made it: **Nero** (final) or *provisional* (Claude's call, open to veto). Claude's mistakes are recorded as Claude's.

## Origin

- **Nero, 2026-12-07 15:21 UTC:** after listing seven jars, Nero asked for "two extra ones on your own, based on my choice style". This is one of the two (the other is the Contrary Quest jar in its own thread).
- *provisional, 15:24:* concept picked by Claude: card night at Nonna's, you must lose by a little without being caught. Nero's pattern: an everyday premise turned inside out (Garden: the gardener is the enemy; here: winning means losing). Genre chosen to avoid the seven listed jars (puzzle adventure, matching, explorer, talk/bonds, sandbox cat, dating sim, shmup) and the sibling thread (reverse tower defence).
- **Nero, 15:27:** "we already have Contrary Cards in another Project". Renamed (coordinator's pick) to **Contrary Nonna: Let Her Win**. Nothing from that project is used.

## Scope (JJ rule)

- **Nero, 2026-12-07:** every Jam Jar keeps a focused, manageable scope and grows only if it succeeds.
- *provisional:* one opponent (Nonna Ines), one card game, a week of 7 evenings with one twist each, one banner. Cut for now: other relatives as opponents, 4-player Briscola, Scopa, story mode across weeks, music, online.

## Core loop

- *provisional:* rules are Briscola (public-domain Italian classic): 40 cards, 3-card hands, trump under the deck, Ace 11 / Three 10 / King 4 / Knight 3 / Jack 2, 120 points. You deal, she leads first. No need to follow suit.
- *provisional:* the goal is inverted: Nonna must reach 61+. **Perfect evening** = she ends 61 to 68 (Sunday: 61 to 64). **Lovely** 69-80, **Too easy** 81+, **Draw** 60-60, **You won**, **Caught**.
- *provisional:* **her eyebrow** (suspicion, 0-100). Each of your plays is compared with what a fair, decent player would do. The gap in points, minus 3 points of slack, times 2.2, times the evening's attention and a late-game factor (0.8 to 1.2), is added. Handing her an Ace or Three on a trick you could have won counts x1.5 (x3 on Teo's evening); passing a trick with a zero-point card counts x0.6. Leading an Ace or Three while holding a plain card counts a little. Winning a trick yourself lowers it by 5, every trick by 1. At 100 she asks "Are you letting me win?" and the evening ends (Caught).
- *provisional:* hints on by default: hover a card (or press 1-3) to see what it wins or gives and the eyebrow rise. Setting to turn off.
- *provisional:* the seven evenings: Monday glasses on the dresser (attention 0.6), Tuesday normal, Wednesday cousin Teo watching (gift plays x2), Thursday lucky cardigan (she barely errs, attention 1.25), Friday shaky hands (40% careless plays, so losing is hard), Saturday Signora Pia visits (attention 1.4), Sunday her birthday (perfect = 64 max). All open from the start (studio rule: everything easy to unlock).
- *provisional, v0.2:* the fair-player baseline now uses the same judgement as Nonna's own play (spending a big trump on a small trick is wasteful: cost 2 + 0.9 x strength), so declining to waste your trump Ace is no longer read as a throw. Found by Claude in a test evening: a Jack played instead of a trump Ace on a 3-point trick cost +42 eyebrow (Claude's slip in v0.1, fixed before Nero played).
- Sim v0.2 (tests/sim.gd, 200 evenings each): honest play wins ~57% of evenings. The "good grandchild" bot: Perfect 7-17%, Lovely 15-29%, Caught 0-1%, still wins 32-43% (the deal decides a lot; a human with hints should do better). A brazen bot (gives everything away) is caught 65-96% (Monday 23%, glasses off). Tune after Nero plays.
- *provisional, v0.2:* the result screen names the loudest moment (the play that raised her eyebrow most), so players learn what she notices. First-ever evening shows 3 click-through tips.

- *provisional, v0.3:* a play that still takes the trick counts only 40% of its gap (seen in a test: winning with a Seven instead of banking a Three cost +15; nobody calls taking a trick a throw).
- *provisional, v0.3:* her brow twitches a little (up to 12%) while you hover a card that would raise it: a readable tell, on top of the hint text. Guests get their own lines on their evenings (Teo, Pia), shown in purple with their name.

- *provisional, v0.4:* **smarter Nonna**: once the deck is out she has counted every card, so she plays the last tricks perfectly for herself (exhaustive search over at most 3 cards each). Sim: the good-grandchild bot's Perfect rose to 10-19%, still wins fell to 23-34%. Honest play still beats her most evenings.
- *provisional, v0.4:* more evenings and twists were suggested; **not added** because of the JJ scope rule (Nero, 12:26: extend only if the jar succeeds). Instead: ~40 new lines (stories, trump wins, last cards, calming down, more results), juice (her card flips as it lands, the eyebrow meter pulses when it rises, the result stamp slams with a small jolt, biscuits count up, biscuit confetti on Perfect and Lovely). All motion is off with Reduce motion.

## Free gacha (from the kit)

- *provisional:* pull resource **Biscuits**, per finished evening only: Perfect 10, Lovely 7, Draw 5, Too easy 3, You won 2, Caught 1. Ghost evenings give none. Never per day, streak or login.
- *provisional:* one banner, **Nonna's Biscuit Tin** ("There are never biscuits in the biscuit tin"), 5 Biscuits or 1 Lumen a pull, default kit rates 70/22/7/1. 16 items, cosmetic only: 8 card backs, 4 tablecloths, 4 cups (legend: Nonno's Deck). Take prices from the kit (5/15/50/150 Biscuits). ~1 pull per evening at the sim's ~4.5 Biscuits/evening; a Legend Take is ~30 evenings.
- *provisional:* the kit's collection label "The Fence" is renamed "The Cupboard" from the jar (label swap at runtime, kit untouched).
- *provisional:* "Table setting" screen equips owned looks; nothing there changes a number.

## Look

- *provisional:* two-ink risograph print: fluorescent pink #ff48b0 and blue #3255a4 (ink #1f2f6e) on paper #f4ede0, yellow #ffe14d as a spot accent; halftone dot fills, a 2 px misregistered pink plate, paper grain shader (off in High contrast). All drawn in code (scripts/riso.gd, art.gd), no AI images, no GPT Images lock needed.
- *provisional:* fonts: Bagel Fat One (titles), Atkinson Hyperlegible (body, chosen for legibility), Caveat (Nonna's handwriting in the speech bubble). All OFL.
- *provisional:* Nonna Ines is original: bun with a yellow hairpin, round glasses, pink cardigan, pearls. Her left eyebrow IS the meter (rises and arches), her right eye narrows.

## Conduct gate

- [x] No timers, countdowns, energy, daily rewards, streaks or growth while away (the week's days are evenings you pick, not real days)
- [x] No money on chance; nothing random is sold; Lumens never granted
- [x] Odds printed; Take and Open the greenhouse work (kit); pulled items untradeable (kit)
- [x] Settings honoured: text size, reduce motion, high contrast, volume, hints; rarity readable without colour (kit shapes)
- [x] DECISIONS, LICENSES, DEVLOG; sync_kit --check passes
- [x] Scope focused
- [ ] Hosting: not yet (itch.io or Cloudflare Pages when Nero says). A web build exists from v0.3 (38 MB wasm, too big for an Artifact page's 32 MB file limit).
- 2026-12-07 v0.4.1 (Claude's call): guests get their own small bubble at the bottom left instead of sharing Nonna's, so her line and theirs can both be read; their bubble clears after two tricks. Guests only react, they never change the eyebrow or the score.
- 2026-12-07 v0.4.3 (Claude's call): a perfect week puts an UNDEFEATED sash on Nonna on the title screen. It is earned only, never sold or pulled, and changes nothing in play. Guests "ooh" (code-made sound) when you hand her something big and grin when you take a big trick yourself.
- 2026-12-07 v0.5 (coordinator lifted the scope caution for today: "Nero wants more content"): Week two adds 7 evenings, all open from the start like week one. Each twist uses one or two rule knobs so it reads in one line: Franco (she forgets fast, he spots Aces), power cut (no hints, she sees less), Pia's bet (perfect = 70 to 76), she heard (eyebrow starts at 35%), Carla (winning a trick calms her less), Teo's rematch (gifts much louder), lunch for twelve (everyone watches, perfect = 64 max, starts at 10%). Relatives are drawn in code like Teo and Pia; no AI images.
