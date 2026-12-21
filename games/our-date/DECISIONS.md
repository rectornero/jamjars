# Contrary Quest: Our Date: decision log

Every call, newest at the bottom of its section. **Nero** = final; *provisional* = Claude's call, open to veto. Claude's mistakes are recorded as Claude's.

## Brief

- **Nero, 2026-12-07 15:21 UTC:** "Contrary Quest: Our Date": a proper dating sim. You date characters and build an intimate relationship with them. All of them must be checked to be grown up. 18+. Follows the JJ template (free parody gacha). Reuse artwork, license-check thoroughly. Contrary Quest titles are the priority.
- **Nero, 15:22 / 15:24 UTC (intimacy line):** first asked about intimacy "on the lines of Needy Streamer Overload", then: "We don't need those hard themes. Intimacy can be done with something similar to the off screen bouncy screen and hearts, but our own, and properly License-checked." So: flirting, innuendo, romance and closeness are in; no dependency, mental-health or self-harm material; nothing explicit; intimate nights happen off screen with our own device.
- **Nero, 15:26 UTC:** hard stop at 19:00 Rome. Playable on the PC by 18:30 Rome.

## Who can be dated (adult check)

Rule (coordinator brief, from Nero's "checked to be grown up"): only characters whose adulthood is evidenced in canon; anyone unclear is left out. Canon source: `rectornero/starchasers` main at commit 525410b (read-only), story files quoted below. No crew file states a numeric age, so evidence is what canon says they have lived through.

| Character | Verdict | Evidence in canon |
|---|---|---|
| **Wilhelm** | Adult, dateable | "Twenty years of mercenary work." (`story/bond/wilhelm_romance_1..8.txt`, also "I've been a mercenary twenty years") → at least mid-thirties. |
| **Martin** | Adult, dateable | "Twenty years of hearing everyone" as a priest (`story/bond/martin_romance_*.txt`); grew up in his father's gambling house, then joined the priesthood. |
| **Matilda** | Adult, dateable | "Seven years in the Empire's colours" before deserting (`story/bond/matilda_romance_*.txt`, "Seven years of it. I left the uniform"), then left two towns and an inn. |
| **Aria** | Adult, dateable, **24** | **Nero, 2026-12-07 16:12 UTC (JJ canon call): "Aria should be 24, considering she is a new worker for the Constellation."** Also holds two adult posts aboard (Hostess of the Summoning Hall, treaty notes for the Bridge) and already has romance routes in Starchasers' PC-only 18+ DLC "Unfade From Black". Her age is shown on her card in game. |
| Nero | Left out | The only number on record is "about 18" (ContraryQuest handoff 2026-10-21, pre-redesign). Too close to the line. He stays the Captain, mentioned, never dated. |
| **Charlotte** | Adult, dateable, **25** (v1.3) | **Nero, 2026-12-07 18:49 UTC: canon adult ages, Charlotte 25.** Was left out at first (academy, first-years, no age on record). Shown on her card. |
| Zephir | Left out | Speaks of "the academy" and first-years; no evidence of age after it. |
| **Mara** | Adult, dateable, **26** (v1.3) | **Nero, 18:49 UTC: Mara 26.** Was left out at first (no age on record, "after school" with her brother). Shown on her card. |
| Laura | Left out | No age evidence found. |
| Alfred, Friedrich, Elisebeth, Wilfred, Nadir, Asha, John, Lucene | Left out | Not romance routes in canon, and no evidence checked in the time. |
| Dimwick folk with stated ages (Tally 31, Lark 26, Brann 22, Clem 23+) | Left out for now | Adults, but Dimwick art is "not reusable" in the studio art inventory, so no figures. Candidates for later. |
| **Clem** | Adult, dateable, **23** (v1.3) | Canon "twenty-three years in one building"; art from the original cast (REUSABLE-ART row 10). See "v1.3 Clem". |
| **Delia** | Adult, dateable, **24** (v1.3) | **Nero, 18:49 UTC: Delia 24** (canon: twelve years at Rosa's table since she was twelve). Nero's original cast, art reusable (row 10). |

**Since v1.3 (7 Dec, after Nero 18:49 UTC):** dates are Aria, Matilda, Wilhelm, Martin, Clem, Delia, Charlotte and Mara (`D.ORDER`, checked by `tests/qa/qa_gate_friends.gd`). Friendship only, in "Evenings with the crew": Nero, Laura, Zephir and Lucene. Charlotte and Mara are friends there too; that mode is unchanged.

The player character is written as an adult crewmate ("signed on just in time for shore leave"), and the age gate says so.

## Content line

- **Nero (15:24):** no heavy themes. *Provisional (Claude):* the writing is warm, flirty and teasing (innuendo, kisses, hand-holding, lingering), every date is consenting and sober, and the morning-after scenes are sweet and funny. Nothing explicit, no nudity, no sexual descriptions.
- Age gate at every launch (no "remember me"), with an "under 18: leave" button that quits. *provisional*
- "Off the record" framing: like Starchasers' own Unfade From Black, nothing here changes the main game; the routes are written for "you", not for Captain Nero or Aria as avatar. *provisional*

## The off-screen device: "Lights Out on the Contrary"

- **Nero (15:24):** in the spirit of an off-screen bouncy screen with hearts, but our own, license-checked.
- *Provisional (Claude):* when you choose "Stay", the camera leaves the room. We see the Contrary from outside at anchor, rocking gently; one porthole glows rose; the stars join into a heart constellation; little star-hearts drift out of the porthole; "Somewhere aft, the Interstellar Pigeon turns, very politely, to face the wall."; then a Ship's Log stamp: "Cabin lights out at 23:52. Nothing to report. (Everything to report.)". Then the morning after. About 9 s, click to hurry, reduced motion removes the rocking and particles. All drawn in code over our own ship art.
- Licence check: see LICENSES.md, row OD-020. Summary: the idea "imply intimacy off screen with a playful cutaway" is an old film and game convention (fade to black, the camera panning away, fireworks, a rocking vehicle) and not protectable. What we avoid copying from Needy Streamer Overload is its expression: its desktop-OS window frame, its pink pixel UI, its characters, its sound and its exact on-screen treatment. Ours uses a different camera (exterior of a ship in space), different symbols (a constellation, a porthole, a log stamp, the Pigeon gag from our own canon), our own art and words. Also compared: Persona-series "spent the night" cuts, Monster Prom's fades, Coffee Talk (none), Boyfriend Dungeon's fades; ours matches none of their specific presentations.

## Core loop

- *provisional:* an evening is a turn: pick who to ask out, then where (Galley, Bridge, Dock, Summoning Hall, Halcyon Shore). Favourite places come from Starchasers' `FAV_PLACE` (Aria, Matilda, Martin: the shore; Wilhelm: the dock) and add 1 heart.
- *provisional (v0.3, longer routes after Nero's "maximum progress" at 16:02):* each route has 6 evenings: 5 dates with 2 choices each (0, 1 or 2 hearts), then the finale "Stay a while?" which needs 14 hearts, then one epilogue evening as a couple, then quiet evenings. A note arrives under your door after every evening. Dates 4-5 and the epilogues were drafted by four parallel Claude writers from the same brief and edited in. (v0.1-0.2 had 4 evenings and needed 8 hearts.)
- *provisional (v0.1):* each route had 4 evenings: 3 dates with 2 choices each, then the finale which needed 8 hearts. Below 8 you get a quiet evening (+1) instead, so nobody gets locked out. Choices are shuffled so the warmest answer isn't always first.
- *provisional:* the finale offers "Stay" (Lights Out, then the morning after) or a goodnight kiss at the door. Both clear the route and are remembered on the shelf.
- No real clock anywhere: no days, no timers, no decay. Hearts never go down.

## Free gacha (from the kit)

- *provisional:* pull resource **Postcards**: 2 per finished date plus 1 per heart earned that evening (play only, never per day). Pull = 5 Postcards or 1 Lumen.
- Banner "The Keepsake Capsule": 11 keepsakes for your cabin shelf, cosmetic only. Odds printed by the kit (70/22/7/1 by rarity). Take directly, Open the greenhouse, never closes, no pity or spark (kit rules).
- Banner art: Starchasers' Halcyon beach backdrop.

## Scope (JJ rule)

- **Nero, 2026-12-07:** every Jam Jar keeps a focused, manageable scope.
- Cut for now: more dateable characters, gifts, painted date CGs, a phone or letter system, voice, the pajama outfits.

## Conduct gate

- [x] No timers, countdowns, energy, daily rewards, streaks or growth while away
- [x] No money on chance; Lumens never sold or granted by the game
- [x] Odds printed; Take and Open the greenhouse work (kit); pulled items untradeable (kit)
- [x] Settings: text size, reduce motion, high contrast, music volume
- [x] Age gate, adult-only cast with evidence above
- [ ] Hosting/price: not decided (prototype)

## v0.4 (7 Dec, 16:45 UTC): merged with Our Place, endings, closer intimacy, games together
- **Name (Nero, card 16:42):** the merged game is **Contrary Quest: Our Place**. The folder stays games/our-date for now so the merge doesn't break paths.
- **Merge (Nero 16:26):** Our Place is ported whole as "Evenings with the crew" (scripts/place/, assets/place/, own save user://our_place.json). It is friendship-only for everyone. Romance stays only on the four verified adults (Wilhelm, Martin, Matilda, Aria at 24). Nero, Charlotte, Laura, Mara, Zephir and Lucene are never dateable. *(Superseded in v1.3 for Charlotte and Mara once Nero confirmed their adult ages: see "Who can be dated".)*
- **Endings (Nero 16:18, "different options lead to different results"), Claude's design:** every choice worth hearts also carries a tone (tender, bold or playful; extra/<id>.gd TONES). Each route has 5 endings:
  - **Friends:** reach the last evening under FINALE_HEARTS (now 18).
  - **Not yet:** the goodnight-kiss answer.
  - **Three morning-after codas:** Stay, chosen by your most-used tone.
  - That makes 20 endings in all, with an Endings gallery on the shelf and hints.
  - "Start a new shore leave" resets hearts and routes, but keeps keepsakes, Postcards and found endings, so the 20 endings are the replay goal.
- **FINALE_HEARTS 14 → 18:** a middling date alone now ends in friendship. Middling dates plus the favourite place and the games together reach Stay (tests/route_test.gd checks both).
- **Games together (Nero 16:17):** one per dateable character: Aria In Step, Matilda Hold Still, Wilhelm Two Cups, Martin Sure Things. Each can be played once per route step. A game gives 0–3 hearts and 2 + hearts Postcards, counts as an evening, and never advances the route.
- **Intimacy (Nero 16:17, "bland"):**
  - A new interactive "Closer" beat (scripts/closer.gd) plays before Lights Out: three gestures with per-character reactions, a heartbeat that rises from 72 to 172 bpm, the vignette closing in, and a lamp going out.
  - Lights Out now has a bouncing, rocking ship, a DO NOT DISTURB sign, a gag for each character (banner flips to CLOSED, padlock clicks, cups clink, bell dings) and a clock that spins from 23:52 to 06:15.
  - All of it is our own device and nothing is explicit. The licence reasoning is unchanged from LIC-037.
- **Shore leave calendar (Nero, card 16:45, "14 evenings, Unchain time"):** a shore leave lasts 14 evenings. Dates and games together each use an evening; the crew-evenings mode keeps its own count for now. After evening 14 comes the last night, scripts/last_night.gd, with 5 overall endings picked from how the routes ended:
  - Someone to Come Home To: one Stay.
  - A Very Busy Shore Leave: two or more Stays. A comic farewell dinner; nothing heavy.
  - Slow Burn: a goodnight at the door.
  - Good Company: only friends endings.
  - The Pigeon's Plus-One: no route finished.

  "Unchain time" removes the limit, per the studio rule, and adds a "Spend the last night now" button. A new shore leave resets the calendar. Test: tests/last_night_test.gd.
- **Frame (Nero, card 16:49, "Your Ship's Log"):** the game is framed as your Ship's Log, an open leather book drawn in code (scripts/log_book.gd).
  - The evening picker spreads the crew across its two pages.
  - Each result is a log page: past entries on the left, tonight's stamp on the right.
  - The shelf is a log spread: keepsakes on the left, memories and endings on the right.
  - Entries are kept in save.log (the last 40).
  - It's our answer to NSO's desktop and copies nothing of it. The cabin comms panel option was rejected because it sat too close to NSO.

## v1.1 (7 Dec, 17:20 UTC): nights together as a mechanic, needs, warm night
- **Nero 17:01 / 17:03:** intimacy should be a mechanic, not a late-game prize. It raises the bond and is only available under conditions, which turns the game into dialogue-led resource management. Each character has their own life and needs, with some common threads.
- **Needs (scripts/needs.gd):** each dateable adult has 4 needs from 0 to 100. Two are shared by everyone, Rest and Closeness. Two belong to the character's own life:
  - Aria: Time off, Treaty notes
  - Matilda: Orders done, Kit
  - Wilhelm: Useful hands, Gentle
  - Martin: Quiet, Flock
- **Evenings:** one evening is one activity with one person. Activities change needs as follows:
  - Date: closeness +20, rest -6
  - Game: closeness +12
  - Help with their life: both own needs +30
  - Let them rest: rest +35
  - Night together: closeness +30, rest -20, +3 hearts

  Everyone you don't see drifts down (rest -5, closeness -4, own needs -7). The drift counts in turns only and never uses the real clock. Bonds (hearts) never drop.
- **Night together gate:** at least 8 hearts, rest 50+, closeness 60+, and both of their own needs at 45+. Each unmet condition shows a warm line in their voice (NOT_TONIGHT). Nights are repeatable, with 3 morning-after vignettes per character. Choices made while asking give no hearts, so the ask can't be farmed. The finale Stay still exists as the story beat.
- **Safety (test thread, 17:12):**
  - Closer no longer shows a face close-up. It frames two code-drawn hands and a large lamp.
  - "Not tonight after all" is always available in Closer. It costs nothing: on the finale it becomes the goodnight-kiss ending, and on a night it becomes a cup of tea.
- **Warm Night (Nero 16:59, "our own way is colder"):** scripts/warm_night.gd replaces Lights Out in play. It shows a painted cabin, a lamp glow, a soft bounce, hearts rising in the character's colour, one tender object per character and a cosy dawn. Licence row OD-022 / studio LIC-039 (vs NSO).
- **QA fixes:**
  - Leaving a date rolls back that evening's hearts.
  - The epilogue only follows a Stay, not a Not yet.
  - The favourite-place heart now counts before the finale check.
  - At larger text sizes the evening cards drop the pitch text (it moves to a tooltip).
  - Games together unlock again after a route ends.
- **UI split with the "Design warm UI for Our Place" thread:**
  - It owns scripts/warm/* and the per-character life panels (scripts/warm/life_<id>.gd, setup(id, needs, defs, gate)).
  - _pick_place falls back to code-drawn bars when no panel exists.

## v1.2 (7 Dec, 17:45 UTC): Intimacy need, refillable opportunities, ten-night stories, the door night
- **Nero 17:27:** opportunities refill. When all three conditions are met at the end of an evening, you earn one opportunity, and you can hold one at a time. The conditions are Rest 50+, Closeness 60+ with at least 8 hearts, and Their life (both own needs at 45+). A night spends the opportunity and drains their rest and own needs by 40, so you refill before the next.
- **Nero 17:29:** Intimacy is its own shared need. Each romance story has 10 opportunities (ASKS + ASKS_MORE, a special conversation for each). After the 10th night comes the story's ending, picked by the need you focused on most:
  - rest, from rest evenings
  - closeness, from dates and games
  - their life, from help evenings
  - intimacy, from nights, which count half

  That's 4 FOCUS_ENDINGS per character, 16 in all, and tests/story_test.gd reaches every one. Each night also leaves a keepsake in your pocket that shows on the next evening and stays in save.night_keeps.
- **Shore leave length 14 → 30 evenings** (Claude's call), so that 10 opportunities can fit. Nero's 14 was picked before the 10-opportunity ask. Unchain time is still there.
- **Night scene (Nero 17:38, "Let's try this"; "Are we against screen bounce?" No):** scripts/door_night.gd replaces Warm Night in play.
  - The whole screen bounces with the rattling door and the swinging DO NOT DISTURB sign, getting faster.
  - Hearts puff out from under the door.
  - A crewmate walks past, freezes and backs away. Who it is rotates each night.
  - Then a Ship's Log morning card.
- **Passer-by safety (Claude's call):** passers-by are ONLY the verified adults other than your date (Wilhelm, Martin, Matilda, Aria). Friendship-only characters never appear in this scene.
- Licence row OD-023 / studio LIC-041.
- **Polish pass (17:50 UTC, Nero "multithread as much as you can"):** five parallel passes.
  - **The 10 special conversations per character:** fixed repeats, voice drift and the night counts, and toned down "needing" lines (no dependency themes).
  - **Passers-by at the door:** each now has 8 lines instead of 3.
  - **Where we stopped:** the order of the 10 conversations was not rebuilt so each goes a step deeper. Martin's #4 and #5 are still lighter than his #3. None of the 10 conversations has been played through by hand yet.

## v1.3 (7 Dec 18:20 UTC, after Nero: "as many outfits for the dates as possible", pajama variations around nights)

| Call | Choice | Why |
|---|---|---|
| Where outfit art lives | `assets/figures/outfits/<id>/<id>_<outfit>_<mood>.png`, 458x998 like the base figures; the art desk drops them in `/mnt/project-files/jamjars/cq-our-place/outfits/<id>/` | One folder per person; the game lists whatever is there, so new outfits need no code. |
| Picking | "Wearing:" chips on the evening screen (Usual + each outfit), saved per person in `save.outfits` | One click, no menus; shows only when art exists. |
| Pajamas | One set per date with variants (neat, robe, cardigan before; rumpled after), worn during the night conversation | Nero's idea. Only for verified adult dates (`O.ROMANCE`), never Charlotte, Mara or anyone friendship-only. |
| Charlotte, Mara, Delia | Friendship outfits only until Nero confirms canon adult ages (card asked) | Romance and pajama scenes are for verified adults only. *(Confirmed 18:49 UTC: all three are in `O.ROMANCE` since v1.3.)* |
| Night scenes + Martin's lines | Merged from claude/project-thread-omwka0 (f43ec51) and 5kqlwl (22d2582) | Other threads' polish; night, story, route tests pass. |

## v1.3 Clem (7 Dec, Claude for Nero via the coordinator): a fifth dateable character

| Call | Choice | Why |
|---|---|---|
| Adult check | Clem is **23**, shown on her card | Canon: "Twenty-three years in one building" (`story/talk/dw_unfade_clem_2.txt`); she already has an Unfade From Black route in Starchasers. The "Who can be dated" table above left her out only for lack of art. |
| Pronouns, voice | she/her, as in canon. Keeps The Long Sit "since Mum"; Hedda minds it while she's away | Running jokes kept from canon: the chalkboard and its marks, Mum's forty-one and the goose joke, innkeeper's tax, the "1st TIP" bottle cap, the inn-roof hatch, Mum's knitted socks, the leak over table six, "your tab's open". Canon lines are reworded or reused only where they are her catchphrases. |
| Framing | Clem has come aboard the Contrary for the shore leave (Hedda: "borrow theirs, dear") and has taken over the galley counter | Fits the shore-leave-aboard-the-Contrary frame of the other four routes. Favourite place: the Galley. |
| Route | 3 dates + 2 extra dates + finale "Last orders" + epilogue "Two columns", 7 notes, FRIENDS "Your tab's open" (Worst Joke in the Galaxy), NOT_YET "Chalk on Both Noses", codas One Mark / Kidnapped Twice / Goose Two | Same shape and heart balance as the others (route_test: best 20, middling 11). |
| Needs | Rest, Closeness + **The board** (a room that heckles back) and **New places** (somewhere she's never been) | Her canon: she kept a tired town awake with jokes, and has "never been anywhere". Help evening "The galley rush", rest evening "Chairs up". |
| Ten nights | ASKS 3 + ASKS_MORE 7, each a step deeper: no joke left → Mum → one mark a night (the ritual) → her list of you → seen together → "only the funny one" → places column → the bottle cap lent "indefinitely" → Hedda's letter asking to meet you → "what are we?" | Mirrors the depth order of the other routes. 4 FOCUS_ENDINGS: Up Before the Bread? Never / Your Seat's Always Free / One Mark Every Night / Two Bars, One Board. story_test reaches all four. |
| Family secret | One light line only, in a morning vignette: the inn's back stair "goes down further than you'd think" and Mum's rule was not after dark; "up here there's nothing under the bunk but stars" | Brief: at most a light hint of the Fade to Dark episode. No horror, never explained. |
| Game together | **Last Orders** (`scripts/minigames/clem.gd`): hold to pour each crew order to the chalk line, let go; over the rim is a spill. Three nights take turns (A Quiet Night, The Rush, Crew Specials) | Inn-themed, same contract as the other four (0-3 hearts, once per route step). minigames_qa covers best 3 / worst 0. |
| Door night | Clem is a date and a passer-by (8 lines, 6 Ship's Log mornings). On Clem's door, every other round of passers-by first reacts to the chalk on it (`DOOR_REACT`) | Brief: the others react to Clem's door. Passers stay verified adults only. |
| Per-character tables | Clem added everywhere: data CAST/ORDER/PLACE_LINES/ROUTES/NOTES/EXTRA, MINI, KEEPS, door_night, outfits ROMANCE, last_night TOGETHER_LINE, closer BEATS, warm_portrait FACE, life panel (galley-counter backdrop, chalkboard and pinned-map drawings, `life_clem.gd`), and the unused lights_out/warm_night tables | So nothing falls back or breaks. Not added to "Evenings with the crew" (friendship mode has no Clem art) or to the Keepsake Capsule pool (odds and counts unchanged). |
| Five cards | The evening picker sizes cards from D.ORDER (285 px for four, 225 for five) and wraps the card buttons | Five cards at 285 px ran off the page. |
| Art | Placeholder figures copied from Starchasers `story/figures_px/clem_*` (already 458x998, same foot line as Aria's, so no rescale; dozing = neutral) and the Halcyon CG as banner. LICENSES row OD-024 | Inventory row 10 (original cast). Not `clem_changing`. Replace when the art desk's figures arrive. |
| Small fix | `_next_title` no longer indexes past the route when a route ended at the door | Pre-existing out-of-bounds error that tests/qa/a_edges.gd hit once per character. |

## v1.3 Delia, Charlotte, Mara (7 Dec, Claude for Nero via the coordinator): three more dates, eight in all

| Call | Choice | Why |
|---|---|---|
| Adult check | **Nero, 7 Dec 18:49 UTC: canon adult ages Charlotte 25, Mara 26, Delia 24.** Each age leads the pitch on their card | The rule stays "only canon-evidenced adults"; Nero's call is the evidence. Friendship-only now: Nero, Laura, Zephir, Lucene. `qa_gate_friends` checks D.ORDER is exactly the eight, every card age is 18+, and every crew member is either a date or friendship-only. |
| Crew evenings | Charlotte and Mara stay friends in "Evenings with the crew" (`scripts/place/`), untouched, including Charlotte's amber there | Two modes, two promises: dates mode is romance, crew mode is friendship for everyone. |
| Routes | Same shape as the other five (3 dates + 2 extra + finale + epilogue, 7 notes, friends and not-yet endings, codas, needs, care, 3+7 nights, 4 focus endings), content from `scripts/extra/<id>.gd` | route_test: best 20 each; middling 10/10/11. story_test reaches all four focus endings for each. |
| Favourite places | Delia the Galley (like Clem), Charlotte the Bridge, Mara the Dock | From the content; two galley regulars is fine, the place lines differ. |
| Games together | Delia **Over, Under, Breathe** (plait on the beat), Charlotte **Small On Purpose** (hold the flame to the soot line), Mara **Gerald's Rhythm** (hit on the swing, keep still between) | Same contract as the others (0-3 hearts, once per route step). minigames_qa: best 3, worst 0 for each. |
| Life panels | `life_<id>.gd` extend `life_panel.gd` and draw their own room and two needs (Delia: the batch, Rosa's table; Charlotte: a bit of mana, the small flame; Mara: still minutes, letters to Nadir). life_panel.gd only gets the table values (colour, name, place, needs, gate) | main.gd already loads `life_<id>.gd` when it exists; keeps the shared file from growing three more match arms. |
| Door night | All eight are dates and passers-by. Every date has 8 pass lines; each new door has a reaction from each of the 7 others (flour handprint, warm scorched handle, wraps on the handle), and Clem's door gained Delia's, Charlotte's and Mara's | Brief: every passer has lines at every door. |
| Colours | Charlotte moved from amber `#e0a03a` to flame orange-red `#ec5d1c` (door and warm night `#f2743a`) in dates mode | Amber sat next to Delia's `#b5803e` on the picker (CIE76 distance 21); the new one is 35+ from every other date. Mara keeps her canon green `#6f9a5c` (23 from Matilda, but they are not neighbours). |
| Picker | Eight cards in two rows of four (285 x 300), figure on the left, text on the right; the note button sits under the figure; long names step down a size at large text | Eight cards in one row were 136 px wide and ran off the screen at every text size. Checked at 1280x720 at text 1.0, 1.25 and 1.5: nothing past the bottom bar. |
| Shared tables | Every per-character table Clem's commit touched now has all eight; the content files' "shared table entries" were copied in and removed from `extra/<id>.gd` so there is one copy | data.gd keeps its per-table shape. |
| Art | Delia: canon figures (`story/figures_px/delia_*`, dozing = neutral) and the hot-springs full-body CG as banner (OD-025). Charlotte and Mara: **code-drawn placeholder silhouettes and banners** (OD-026) until the art desk's adult repaint from the v3 sheet | Delia is Nero's original cast (row 10). Charlotte's and Mara's existing art is the crew-mode look; the art desk queue already has "new adult base figures" for both. Delia's banner is swimwear at the springs: non-explicit canon art, but Nero may prefer a cosier CG. |
| Version | 1.3 | |

## v1.3.4 contrary care (7 Dec 23:20 UTC; spec warm-ui/prototype/needs-spec.md, Nero OK 23:02 "all your recommended up to the first prototype")

| Call | Choice |
|---|---|
| Intimacy their own way | INTIMACY_WAY per person in extra/<id>.gd, added on top of EFFECTS for that evening's activity. |
| Easier unlock | Every gate drops by round(intimacy x 0.2) (at 100: rest 30, closeness 40, own 25). NIGHT_HEARTS stays 8. |
| Plain ending | No need above 34% of the focus total -> story_plain (PLAIN_ENDING, 4-5 steps, on purpose the smallest), no coda. |
| Contrary coda | Named CONTRARY_CODAS (CODAS was already the finale tone codas). Goes to the need that frayed 3+ evenings in a row most often, else the least-focused need; never the ending's own need. Found codas count as endings (coda_<need>), so each person has 14. |
| Fray | save.fray[id][need] = consecutive evenings at 15 or less; save.fray_runs counts streaks that reached 3. No penalty. |
| nudge() | Public wrapper of _apply for the warm UI diary. |
| Tests | tests/contrary_test.gd (all 8 people). |

## v1.4 breakfast, mysteries, gifts, calendar, milestones, callbacks, album

Seven modules in `scripts/features/` (Nero approved, 7 Dec), wired into `scripts/main.gd` (VERSION 1.4). The hook notes that came with them (`hooks/*.md`, written against 500c140) are folded in here and in main.gd, so the `hooks/` notes for these five are gone. Nothing runs on the real clock: every module counts `save.leaves` and `save.evenings`. Words live in each `*_data.gd`; tests are `tests/<module>_test.gd` (mysteries: `mystery_test.gd`), plus `tests/leave_sim_test.gd` (a whole shore leave with all of them on).

### Where they hook in main.gd

| Place | Calls (in this order) |
|---|---|
| Preloads | `Breakfast`, `Mysteries`, `Gifts`, `Calendar`, `Milestones`, `Callbacks`, `Album`, after `const O`. |
| `ENDING_KEYS` / `ending_name` | `"mystery"` added at the end (15 endings a date, 120 in all); `ending_name(id, "mystery")` = `Mysteries.ending_name(id)`. |
| `_pick_date` | After the leave-over check: `Breakfast.due(save)` -> full-screen `Breakfast.make(save, {text_scale, reduced})`; on `finished` save and `_pick_date()` again. Next to Unchain / last night: the `Calendar.button_label` button opening `Calendar.make_page`. |
| `_start_date` | Calendar beat, arrival lines, fav heart, `Mysteries.extra_steps(save, id, "date", nights)`, `Callbacks.extra_steps(save, id, "date:<step>")` (route and epilogue only), the scene, then `Milestones.check(save, id, "date").steps`. The beat goes in front through `Calendar.wrap(save, id, queue)`. |
| `_start_care` | `Calendar.wrap(Mysteries.extra_steps(save, id, which, nights) + scene)` + `Milestones.check(save, id, which).steps`. |
| `_start_night` | `_scene.steps` = mystery steps + `Callbacks.extra_steps(save, id, "night:<n>")` + the ask + night; then `Calendar.wrap(save, id, queue, false)` (no hearts from the beat on a night, like the ask). |
| `_choose` | `Callbacks.record(save, id, Callbacks.scene_key(_kind, step, nights), label)` unless replaying. |
| `_lights_out` | Story ending + `Callbacks.extra_steps(save, id, "ending")` + `Mysteries.ending_beat(save, id)`, then the contrary coda. After a finale Stay: the morning + an ending callback (not on replays) + the tone coda. |
| `_leave_date` | `Calendar.rollback(save)` and `Milestones.rollback(save)`: the beat and the milestone come back next evening. A left date never commits its clue, so it comes back too. |
| `_end_date` | First line `if _gift_offer(): return`. After the replay / last-night returns: `Mysteries.commit` (a log line when a clue is kept or a mystery solved). After `N.evening`: `_gift_found = Gifts.find_after(save, act)`. After the evening is counted: `Milestones.settle`, then `Album.add` for `first_date`, `first_night`, `story_end`. All of it before the warm UI `warm.diary_beat` / `_result_card`. |
| `_mini_done` | Unchanged except that `_mini_title` is now also cleared after the warm diary path (it stuck before, so later evenings counted as games for the breakfast gossip). |
| `_result_card` | `Breakfast.note_evening(save, id, "game" or _kind, _finale_choice)`; the gift found tonight (`Gifts.found_text`). |
| `_shelf` | `Milestones.list(save, id)` under each person in Memories. One "Log pages:" row beside Back: Clues (`_clues`, `Mysteries.make_page`), What they like (`_gift_page`, `Gifts.make_page`), Calendar (`Calendar.make_page`), Moments album (n) (`_album`, `Album.make_page`). |
| `_new_leave` | `Callbacks.reset(save)`. Breakfast, calendar and milestones start over by themselves (they read `save.leaves`); clues, tastes and the album stay. |

### The modules

- **Breakfast** (`breakfast.gd`): once a day (`breakfast_day` = "leaves:evenings") the whole crew at one table, 4-8 lines, always skippable. 47 beats, none repeats until all have played. The crew notices one thing: a new ending, last evening, a ready opportunity (odd days), running nights, or kind teasing. Double-booking farce (two ready opportunities, or both closeness 80+), at most every 3 days: the seat you take gives +2 closeness, the other loses nothing. Keys `breakfast_*`. API `due`, `make`, `note_evening`, `plan`, `apply`.
- **Mysteries** (`mysteries.gd`): one small mystery per date, 4 clues in order. A clue turns up at the start of an evening of its kind (date, help, rest, night) once you've shared its `from` nights; one a night at most; the reveal plays the evening after the last clue. Solved = gallery key `mystery`, a log line, and a beat after their story ending. Keys `mystery_clues`, `mystery_solved`, `mystery_pending`. Mysteries and solved names: Aria Who Booked the Hostess? (Welcome Back, Hostess), Matilda The Letter in the Lining (Leave Approved), Wilhelm The Thank-You Notes (The Stitchers' Big Chair), Martin Heads, Every Time, Clem The Door Behind the Ice Chest (A Door That Stops), Delia The Card Between Rye and Twist (On Loan to the Sea), Charlotte Pool Three Runs Warm (Warm When She's Happy), Mara Who Keeps Moving Gerald? (Sit Where the Bear Sits). Canon darkness: only Clem's existing light stair line.
- **Gifts** (`gifts.gd`): 24 things found (dates always, help/rest every other time, games and nights never) go in your pocket; at the end of an evening with someone the pocket opens once (`_gift_offer`): give one or keep it. Love +1 heart (through `_add_hearts`, so it pops, counts for Postcards and leaving a date takes it back) and closeness +8, like closeness +4, shrug a kind line. Tastes are learned by giving and kept across shore leaves. Keys `gift_*`. For the warm rooms (`scripts/warm/`, the other thread): `Gifts.favourites(save, id)`, `Gifts.given`, `Gifts.known`, `Gifts.item(it).name`, `Gifts.draw_item(canvas, it, centre, radius)`.
- **Calendar** (`calendar.gd`): beats on evenings 3-27 of 30: birthdays (Aria 3, Matilda 6, Wilhelm 8, Martin 12, Clem 14, Delia 19, Charlotte 22, Mara 27) and crew nights (Lantern Festival 10, Storm Night 17, Hot-Springs Night 25). That evening a crew or birthday scene plays first, then your date's line with a +1 heart choice. A beat on a game evening or a left date moves to the next evening. Past 30 (time unchained) it comes round again as half-birthdays and crew nights "again". Keys `cal_seen`, `cal_live`.
- **Milestones** (`milestones.gd`): at the end of an evening, at most one, never on a beat evening, a finale, a night or after a friends ending: first kiss (a date at 6+ hearts), a small tiff made up in the same scene (3+ evenings later), ten evenings (10+ after your first date, after the kiss). Each goes to the album. Keys `ms_done`, `ms_first`, `ms_live`, `ms_leave`, `ms_ever`. Tunables `KISS_HEARTS`, `TIFF_AFTER`, `ANNIV_EVENINGS`.
- **Callbacks** (`callbacks.gd`): records every choice label per scene and quotes it back later in the person's own voice: 63 lines, 7-8 a person, at most one an evening, each once per shore leave. Contexts `date:<step>`, `night:<n>`, `ending`. Keys `cb_picks`, `cb_used`. Lines name exact choice labels, so `callbacks_test` fails if a label is renamed.
- **Album** (`album.gd`): moments `first_date`, `first_night`, `story_end`, `first_kiss`, `anniversary`, once per person per shore leave, kept across leaves. 8 to a spread with its own Earlier / Later. A picture at `res://assets/album/<id>_<key>.png` (about 460x280) replaces the code-drawn card with no code change; add a LICENSES row for it. Key `album`.

### Calls made while wiring (provisional, Claude)

| Call | Choice |
|---|---|
| Order of extra steps | Calendar beat first (the whole evening is wrapped), then the arrival, mystery clue, callback, the evening itself, and a milestone last. |
| Shelf | The four new pages share one "Log pages:" row at the bottom instead of four loose buttons on the same spot. The calendar also stays on the date picker. |
| Tests | `gifts_test` now checks the gift lines in main.gd itself (it used to patch them in from the hook note) and closes the warm diary before reading the result card. `calendar_test`, `milestones_test`, `night_test` and `play_test` keep the gift when the pocket opens, since it now opens at the end of evenings. |
| Not wired | The warm UI's rooms showing favourite gifts belong to the warm thread (`scripts/warm/`). |

## v1.4 guest card and resort

### Your guest card (player profile)

Nero (23:13 UTC): "make the player make their own profile, so that many things will come up personalized, from each character." `scripts/features/profile.gd` (API and the code-drawn screen) and `profile_data.gd` (all words); test `tests/profile_test.gd`. After the name entry on a new game, before the first breakfast, the Halcyon Springs guest card opens inside the Ship's Log: 7 short pages, 40 questions (chips, 4 typed answers, 3 questions borrowed from the crew evenings), pronouns she/he/they (default they; old lines are not rewritten). Every page has "Ask me later"; once, from evening 3, the desk asks again about pages left for later. The card opens again from the shelf ("Guest card" in the "Log pages:" row). Personal lines: 64 for the dates (5 on dates, 1 before a night, 1 after a gift, 1 at an ending, per person) and 12 for the crew at breakfast, each tied to one answer, each once per shore leave; the typed private wish is never quoted. No clock, no randomness. Save key `profile`; a new shore leave keeps the card and the used lines reset by themselves. The hook note (`hooks/profile.md`) is folded in here and the `hooks/` folder is gone.

| Place in main.gd | Call |
|---|---|
| Preload | `Profile` after `Album`. |
| `_name_entry` | After saving the name: `_guest_card(true)` instead of `_pick_date()`. |
| `_begin` | A save with a name, no evenings yet and the card not through (`Profile.due`) opens the card first. Older saves find it on the shelf. |
| `_guest_card(first, nudge)` | New. `Profile.make(save, {text_scale, reduced, edit, nudge})`; on `finished` save, then `_pick_date()` (first or nudge) or `_shelf()`. |
| `_pick_date` | Breakfast: `bf.plan_d.lines.append_array(Profile.lines(save, "", "breakfast"))` before it is added (the crew's line, every other morning). Breakfast.gd itself is unchanged: `make()` fills `plan_d` and `_ready()` reads it. After breakfast: `Profile.nudge_due` opens the card once with `nudge`. |
| `_personal_line(id, context, callbacks, profile)` | New. **One personal line per scene, at most**: a callback if one fits, otherwise a guest-card line, never both. Used by `_start_date` (callbacks on route and epilogue only, guest-card lines on everything but the friends finale), `_start_night`, and both endings in `_lights_out` (not on replays). Sets `_personal`. |
| `_gift_offer` | After the gift's own steps, `Profile.lines(save, id, "gift")` (they give one back), only if the evening had no personal line yet (`_personal`, reset in `_start_care`). |
| `_shelf` | "Guest card" button after the Moments album. |

Order of extra steps is now: calendar beat (wraps the whole evening), arrival, mystery clue, one personal line (callback or guest card), the evening, milestone. Calendar beats, clues and milestones are story beats, not personal lines, so they are not limited by the one-line rule.

### Resort setting text pass

Nero (23:11 UTC): "they are all on vacation on a seaside resort, that also has hot springs." The Contrary is tied up at the pier of Halcyon Springs; shore leave is the crew's holiday; Halcyon Shore is the resort's beach. The Ship's Log frame stays. Place ids and every choice label are unchanged (callbacks_test quotes labels), and `warm.place` still passes `D.PLACES` through, so the edits below show in the warm UI too.

| File | Edit |
|---|---|
| `main.gd` title | "Shore leave on the Contrary." -> "Shore leave at a seaside resort with hot springs." |
| `main.gd` name entry | Adds: the ship is tied up at the pier of Halcyon Springs, a seaside resort with hot springs, and the whole crew is on holiday. |
| `data.gd` Aria's pitch | "Never takes a day off, not even on holiday." |
| `data.gd` PLACES | Bridge: "Moored at the resort pier for the night. The stars do all the work." (was night shift on autopilot). Dock: "Loading doors open onto the pier. Somebody left barley on a crate." Names unchanged. |
| `data.gd` Charlotte's Bridge evening | "The Bridge, moored for the night." (was night shift on autopilot). |
| `last_night.gd` | Steam rising off the springs up the hill; the farewell dinner is on the resort terrace; the Pigeon's bench is on the boardwalk. |
| `extra/clem.gd` | The engine blister looks down on the lights of the resort (the stars no longer go past underneath); morning after, she watches the gulls on the pier rail (not stars sliding past). |
| `extra/aria.gd` note | "the ship is still flying" -> "the sky didn't fall ... the sky got bigger". |
| `extra/wilhelm.gd` | "the ship's still flying" -> "the ship's still in one piece". |
| `README.md` | Intro and pitch 1 name the resort. |
| `tests/warm_hub_stub.gd` | Its copy of the Bridge and Dock lines follows data.gd. |

Left as they are: lines about work on holiday (Aria's shifts, Matilda's duty roster) are character, not setting; "the night shift has gone to bed" works for a harbour watch; epilogues set after the leave can fly.

## v1.5 closeness: messages, calls, notes, questions, glimpses, photos

Six modules in `scripts/features/` (Nero approved, 8 Dec), wired into `scripts/main.gd` (VERSION 1.5): the pocket slate (`pocket.gd`), late calls (`calls.gd`), notes under your door (`notes.gd`), they ask about you (`asks.gd`), glimpses (`glimpses.gd`) and photos they send (`photos.gd`). Words live in each `*_data.gd`; tests are `tests/<module>_test.gd`, plus `tests/leave_sim_test.gd` (a whole shore leave that now also picks up and lets ring calls, reads notes, answers the slate and joins or leaves glimpses) and `tests/bar_layout_test.gd` (the bottom bars below). The four hook notes (`hooks/*.md`, each written against 7d87027 on its own) are folded in here and in main.gd, and `hooks/` is gone.

Rules for all six:

- **No real clock.** Everything counts `save.leaves` and `save.evenings`; there are no timestamps, timers or polling. A message, call, note or glimpse arrives because an evening ended or a morning came, never because time passed outside the game.
- **Nothing expires.** Unread messages wait on the slate (caps of 5 unread Pier Post evenings and 4 private threads stop new ones from starting; nothing already sent is lost). A call you let ring leaves a voicemail that keeps. Notes are all kept on their log page. A glimpse you don't open comes round again. A question you left before answering is asked again later.
- **Nothing punishes.** Picking up a call gives closeness +3; letting it ring costs nothing. A slate reply only nudges a need up (+2 to +4, never negative). Joining a glimpse gives closeness +4 and does not use up the evening; leaving them to it is a kind line and a smile at a later breakfast. A question has no wrong answer and no hearts.
- **Our own look.** The phone-dating-sim idea (messages, calls between evenings) is borrowed as a genre; the screens are not Mystic Messenger's. Everything is drawn in code in the Ship's Log style: a sea-glass slate with a brass rim, wax-seal dots and paper slips (dated by evening, not by time); a bedside phone with a paper name tag on the cradle and the caller's voice as a soft line in their colour; notes on each person's own paper in their own ink and hand; glimpses as small vignette cards; photos as prints that go into the Moments album.

### Where they hook in main.gd

| Place | Calls (in this order) |
|---|---|
| Preloads | `Pocket`, `Calls`, `Notes`, `Asks`, `Glimpses`, `Photos`, after `Profile`. State `_photo` (tonight's photo for the result card). |
| `_pick_date`, the morning | After the leave-over check, in order: **late call** (`Calls.due` -> `Calls.make`; it rang the night before) -> **note under the door** (`Notes.morning` -> `Notes.make`, at most one a morning) -> **breakfast** -> the guest-card nudge -> the picker. Each screen saves and calls `_pick_date()` again on `finished`. |
| Breakfast lines | After the crew's guest-card line: **one closeness line at most** a breakfast. Last night's caller (`Calls.breakfast_steps`, only good for that morning) wins; otherwise someone you left to a glimpse smiles (`Glimpses.breakfast_line`), and a smile that had to wait keeps for a later breakfast. |
| `_pick_date`, the bottom bar (`_bottom_bar`) | Left to right: Back to title, the keepsake line ("In your pocket: ..."), glimpse chips (`Glimpses.make_strip`, an eye and a name each), the pocket slate button (`Pocket.button`, only once something has arrived), Postcards · Lumens. The right-hand group is placed first from the right edge; the keepsake line gets the room left and trims with an ellipsis (full text in its tooltip). The hook notes placed the slate and chips at fixed offsets, so the slate could cover the keepsake line and the chips touch it at text 1.5; `bar_layout_test` checks every pair apart at text 1.0, 1.25 and 1.5. |
| `_glimpse(g)`, `_pocket()` | New. `Glimpses.make` over the picker; `Pocket.make` full screen. Both save and go back to `_pick_date()`. |
| `_personal_line` | **One personal line per scene, still.** On date and night scenes a remembered answer comes first (`Asks.remember_steps`, 6+ evenings after you gave it), else a callback, else a guest-card line. Gift and ending contexts are unchanged. |
| `_start_date` | After the personal line, on quiet evenings, epilogues and route scenes that are not a finale: `Asks.steps(save, id, evenings)` (usually `[]`; at most once every 3 evenings a person, never the evening an old answer came back). |
| `_choose` | A choice with `{"ask", "opt"}` as its 4th element stores the answer (`Asks.answer`), not on replays. |
| `_end_date` | After the album entries: `_photo = Photos.after_evening(save, id, act)` (so a first kiss can bring the springs photo). After `save.dates` goes up: `Pocket.after_evening(save, {id, act, place, finale, story})`. |
| `_mini_done` | After the evening is counted: `Photos.after_evening(save, id, "game")` and `Pocket.after_evening(save, {id, "game", game})`. |
| `_result_card` | After the gift found: the photo note (`Photos.make_note`, with "Look at it") and, when the slate lit up, `Pocket.lit_text`. |
| `_shelf` | "Log pages:" now holds Notes (n) (`_notes`, `Notes.make_page`), Voicemails (`Calls.make_voicemail_page`, closes itself), Clues, What they like, Calendar, Moments album (n), Guest card. They flow left to right from beside Back; when they don't fit (text 1.5) they wrap into two balanced rows, the upper one on the log's paper (its label turns to ink), and the memories list ends above them. |
| Not wired, on purpose | `_leave_date`, replays and the last night send no messages or photos (only counted evenings do). `_new_leave` needs nothing: each module reads `save.leaves`; `Callbacks.reset` already clears the slate's `pocket:<thread>` picks. |

### The modules

- **Pocket slate** (`pocket.gd`, save key `pocket_chat`; `save.pocket`, the night keepsake, is untouched): after every counted evening one Pier Post entry (crew banter: breakfast, a calendar beat, where you went, an ending, then 68 rotating beats) and 1-2 private threads (tonight's date about tonight, or a kind "haven't seen you" after 3+ evenings apart). 6 threads a date, 48 in all, 2-3 replies each; replies are remembered and later threads recall them. Nights are only hinted at, and only by the eight verified adults.
- **Late calls** (`calls.gd`, key `calls`): only between an evening's end and the next breakfast, from evening 2, never two nights running, never after a night together, at most one a night. Caller: tonight's date if a milestone happened tonight, else the date you're closest to (closeness 60+) on an evening spent with someone else; hearts 2/5/8/11/14 for their 1st-5th call; never after a friends ending. Five calls a date, in order, kept across shore leaves. **Pick up: closeness +3** and their line at the next breakfast ("Say goodnight" ends early and still counts). **Let it ring: costs nothing**, a voicemail in the log.
- **Notes under your door** (`notes.gd`, key `notes`): 64 notes, 8 a person, each once ever, set off by something that happened (birthday tomorrow, the morning after a night, a gift they loved, a game, an evening together, a clue, 12+ hearts, 5+ evenings apart). At most one every 3 mornings, except a birthday or a morning after a night.
- **They ask about you** (`asks.gd`, key `asks`): a small question on a date (no hearts, no wrong answer); weeks later the same person brings the answer back in their own voice, as that scene's personal line. The answers live in the guest card's answers as `ask_<id>_<key>`: `Profile.set_answer` only takes the card's own 40 questions, so `Asks.answer` writes them into `save.profile.a` directly and reads them back through `Profile.answer`. The card's counts and pages (`Profile.answered`, `page_answered`) only count its own 40, so the asks never change them. Leaving a date keeps an answer already given (it's about you).
- **Glimpses** (`glimpses.gd`, key `glimpses`): 48 vignettes (6 a date) of someone doing their own thing around the resort, 1-2 a day from day two, deterministic from the save. Join in: a short scene, closeness +4, the evening is still yours. Leave them to it: a kind line, a smile at a later breakfast. Closing with Esc before answering records nothing and the chip stays.
- **Photos they send** (`photos.gd`, key `photos`): 32 (4 a date) after the 2nd evening with them, a help or rest evening (3rd+), the first kiss (a shoulders-up hot-springs selfie) and the 7th evening; at most one an evening, each once per shore leave. They go into the Moments album as `photo_<key>` with `res://assets/album/<id>_photo_<key>.png` when the art desk draws it (add a LICENSES row per batch), else the album's placeholder card.

### Calls made while wiring (provisional, Claude)

| Call | Choice |
|---|---|
| Morning order | Call, note, breakfast, picker: the call rang in the night, the note was there when you woke, then the crew. |
| One line at breakfast | The call's line is only good the morning after, so it goes first; a glimpse smile waits rather than stacking two closeness lines on one breakfast. |
| Bottom bar | Laid out from the right edge with measured widths instead of the notes' fixed offsets; the keepsake line trims rather than wraps (the cards end just above the bar). |
| `glimpses.gd` | The deferred `grab_focus` on its buttons now checks the button is still in the tree (two quick steps in one frame used to log an error). No other module code changed. |
| Tests | `leave_sim_test` closes the new screens (call, note, slate, glimpse) and checks they all came up in 30 evenings; new `bar_layout_test`. |

## v1.6.1 Delia and Clem from Sonnet canon (8 Dec, Claude for Nero via the coordinator)

Delia and Clem were first written (v1.3) from the old Dimwick canon: Delia the baker of the Half-Batch with Rosa's tin, Clem the innkeeper of The Long Sit. Current Starchasers canon puts both in Sonnet, so every line and data entry of theirs was rewritten. This side story keeps its own continuity (a holiday after the tour); ages are unchanged (Clem 23, Delia 24).

| Call | Choice | Why |
|---|---|---|
| Sources | Read only: `starchasers/story/sonnet/` (s1_delia, s3_clem, n06_*, n08_deck, n09_masks, n10_*, n12_pre, n13_*, n15_dawn, e_leave) and `story/talk/sn_*`. Exact files are listed in the headers of `extra/delia.gd` and `extra/clem.gd` | One place to check them against. |
| Delia | Warden-conductor of the resonance hall (about 200 forks and the sphere), hears a wrong note across the city, home spot the Gardens. Running jokes: the tired Tuesday E (LET IT BE TIRED / FIX IT), checking twice, the ship a quarter-tone flat, nine forks "just in case", "strike, listen, let it ring". Arc: learning to be off duty | Brief. Her favourite place moved from the Galley to the **Dock** (her pots and shell chimes), so she no longer shares Clem's. |
| Grief | Her father's death is said **once**, gently (ASKS #2). Elsewhere he is a warm, funny memory (the hall log, the pipes he tapped with a teaspoon). The governor built on his data gets one light hint only (the "Rest." pause in the epilogue) | Brief: grief gentle and brief, no heavy beats. |
| Clem | Barkeep of the back rooms, two flights down behind Chestra's concert hall, who was secretly the Constellation's spy on "one last job" (the gala on The Fermata). The masks are off: warm, funny, guarded, quick. Kept: the chalk board and marks (it once spelled coded reports down the side), barkeep's tax, "your tab's open". New: the forecaster joke she never finishes (for the goose), the silver sun pin, Laura, the band, the small dream of a bar with a little sign | Brief. Dimwick, The Long Sit, the inn, Mum, Hedda, the goose and "twenty-three years in one building" are gone from every file outside `scripts/warm/`. |
| Need keys | Delia `batch`/`table` → **`forks`** ("The forks") and **`gardens`** ("The Gardens"); Clem `places` → **`job`** ("The last job"); `board` stays (now the bar's chalk board). NOT_TONIGHT and everything keyed by them follow | Brief. |
| Old saves | `needs.gd` `RENAMED` moves a saved value from an old key to the new one the first time `get_needs` reads it, then drops the old key | An old save keeps its numbers instead of resetting two needs to the default. |
| Games together | Delia: **Let It Ring** (was Over, Under, Breathe): the same beat mechanics, now keeping a tuning fork's note steady on the dock; variants The Morning Round, A Chime for Everyone, The Fountain Song. Clem: **Last Orders** keeps its pouring, plus a spy wink: one order a night is secretly coded (Martin, Laura, Captain Nero), owned up to after it is served, and the board gets a crossed sun | Brief: same mechanics and contract; function names unchanged so tests and minigames_qa still drive them. |
| Mysteries | Clem: **The Final Report** (her sealed, never-sent report goes missing; Laura has filed it in the ship's log under CREW). Delia: **For the Springs. Not Yet.** (her father's score in numbers turns out to be the bathhouse pipes, with a second line "for whoever she brings") | Brief's examples. Both light; nobody is punished either way. |
| Notes | Delia writes on **staff paper** (new `staff` paper kind in `notes.gd`, replacing `greaseproof`: staves, a ruled margin, a small fork). Clem keeps the chalk slate in block capitals; her clue and fond notes are coded, the first letters spelling HELP and YOU | Brief: neat staff-paper notes; chalk-quick capitals or coded margins. |
| Everything else | Rewritten for both: data.gd CAST/PLACE_LINES/ROUTES/NOTES, main.gd MINI/KEEPS, door_night, closer, last_night, warm_night, lights_out, and every `features/*_data.gd` entry (asks, breakfast, calendar, callbacks, calls, gifts, glimpses, milestones, mysteries, notes, photos, pocket, profile). Breakfast beat ids `hedda` → `home_post`, `lamp_buns` → `chimes`; Delia's photo keys are now `fork_case`, `sand_score`, `springs`, `hat_nap` | Callbacks labels match the scenes (callbacks_test). The art desk's photo brief (`art-requests/photos.md`, not on this machine) still lists Delia's old keys and needs the new four. |
| Left alone | `scripts/warm/*` (rooms, life panels, keepsakes, diary text, scenes) still uses the old Delia/Clem content and the old need keys | Another thread owns the warm UI and is updating the rooms itself. `WARM-UI.md` rows for Delia and Clem also still describe the bakery and the inn. |
| Small fix | `tests/outfit_test.gd` expected no pajamas for Charlotte; she has been a verified adult date since v1.3 and has pajama art, so it now checks a friendship-only crew member (Laura) instead | It failed at HEAD for that reason only. |

## 9 to 13 Dec (backfilled 13 Dec 2026 from the handoff codex, chapter VII, and the commit log)

This log stopped at v1.6.1 while the build went on. The calls below are copied from the handoff codex (https://claude.ai/artifact/StdSJfUoCgqikrTXwUodB9) and the commits they shipped in. Times are UTC. The calls of 8 to 9 Dec on the warm UI and the phone are in `WARM-UI.md` and `PHONE.md`.

| When (UTC) | Call | Who |
|---|---|---|
| 9 Dec 00:02 | Aria's night v7 is "perfect" and the baseline for every night scene. | **Nero** |
| 9 Dec 00:13 | All the dating-sim ideas approved: relationship stages, phone messages and calls, keyboard voices (details in `PHONE.md`). | **Nero** |
| 9 Dec | Music tunes in nights rejected ("unsettling, botched"). Approved and built: notes under the door, pillow talk, photo booth, rain, first-kiss callback. | **Nero** |
| 10 Dec 09:57-09:59 | "Optimize all": the UI felt bland and like a cheap web game. Design questions go one at a time as option cards. | **Nero** |
| 10 Dec 10:09 | Every design question comes with real side-by-side screenshots of each option. | **Nero** |
| 10 Dec 10:03 / 10:30 | Text box: cream letter paper, centred, full width, with pink-pen Hide (plus Auto, Log, Skip). Shipped in aa2ab10, 40460d0. | **Nero** |
| 10 Dec 10:36 | GPT Images for the UI art upgrade. | **Nero** |
| 10 Dec 13:25 | "Always keep working when I am not around!" Build the recommended option while a card waits. | **Nero** |
| 10 Dec 13:25 | Painted Lantern Market and Night Pier OK (2cb8731). | **Nero** |
| 10 Dec 13:33 | Screen transitions: warm dissolve (49a343a). | **Nero** |
| 10 Dec 13:34 | "I don't like long bland lists on the UI." | **Nero** |
| 10 Dec ~16:00 | Story flow: day cards plus bridge lines (A+B), Claude's recommendation, built while Q3 waited (798e681, 0c74f77). Bridge lines not yet seen by Nero. | *provisional* |
| 10 Dec 18:52 | Dates and crew evenings merge into one game: friends by day, dates at night, one title, one save, one settings screen. | **Nero** |
| 10 Dec 18:55 | Two versions, girls' and guys'. Finish the girls' version, adding only Charlotte. Matilda paused. Garden minigames hidden. Paused people are hidden, never deleted (`D.ORDER = ORDER_GIRLS`, `ORDER_ALL` kept). | **Nero** |
| 10 Dec 18:58 | Two crew visits each afternoon on the ship, skippable. | **Nero** |
| 10 Dec 18:58 | Starchasers releases first; the first goal is one sale. | **Nero** |
| 10 Dec | In the girls' version the guys stay as friends at breakfast and on the ship. | *provisional* (open) |
| 13 Dec 16:59 | Breakfast: no face bubbles and no heart bubble; VN figures over the table; keep the two-page layout. 17:08: "Much better!" (24d7033) | **Nero** |
| 13 Dec 17:02 | Nano Banana (Gemini) is for marketing art in a deliberately different style and for retouching finished GPT paintings. GPT Images paints all new in-game art. | **Nero** |
| 13 Dec 17:15 | Q5 places: A postcards on her board / B swipe cards / C a handwritten note. A built as a preview (ade3a45, `Scenes.POSTCARDS`). | asked |
| 13 Dec 17:58 | **Q5: A, postcards on her board** (re-asked in the new project with side-by-side screenshots of all three). B and C stay in code as non-default previews (`Hub.q5_mode`, `tests/q5_shots.gd`). Follow-up fix (Claude): with 7+ places the board gets a third column and steps right of her figure, and long names go on two lines instead of shrinking. | **Nero** |
| 13 Dec 17:30 | Breakfast terrace repainted in GPT Images (3c2197c), in line with the 17:02 call. Waits for Nero's OK. | *provisional* |
| 13 Dec 17:42 | Our Place moves to its own project; the codex is the handoff. | **Nero** |
| 13 Dec 17:49 | Starchasers' Teen rating and its "Aria and Delia get no romance scenes" rule apply only to Starchasers: "Our Place is a separate game exactly for this reason." Aria and Delia stay full dates here. | **Nero** |
| 13 Dec 18:06 | **Q4: A, a short card at check-in, the rest asked on dates.** A new game opens one "Checking in" page of six questions (pronouns, nickname, favourite food, place missed, first thing at the resort, favourite sound: the ones most lines use). The full seven-page card stays in the Ship's Log. | **Nero** |

### Q4 build (13 Dec, Claude's calls inside Nero's pick)

| Call | Choice |
|---|---|
| Who asks what | `scripts/features/card_asks_data.gd`: each of the five asks 13 to 16 card questions in her own words; every card question except the six and the private `wish_words` is asked by at least two of them (`tests/card_asks_test.gd`). The answers offered are the card's own, so a pick goes straight onto the card and the existing personal lines read it. |
| How often | Same rules as `asks.gd`: no hearts, no wrong answer, from her second date, at most one question an evening; a card question at most every 2 evenings per person. Her own "about you" questions and the card's take turns (whichever was asked longer ago goes first). An unanswered question comes round again. |
| Her question stays | When the choices are answers to a question about you (asks or card), her question stays on the letter instead of "What do you do?". |
| She remembered | While a line uses your answers (a guest-card line from `Profile.lines`, or `Asks.remember_steps` bringing back an answer you gave her), the letter shows "♥ Clem remembered" in pink pen in its top corner; the next line clears it. Steps carry `{"remembered": true}` as a 4th element. *provisional* |
| minigames_qa | Its 32 failures at 3c2197c were the test looking only for the old list-view buttons; the game blocked and reopened the game together correctly. The test now checks her life place in the warm hub and the list view (0 fails). |

## 14 Dec: depth on the evening page

| When (UTC) | Call | Who |
|---|---|---|
| 14 Dec 10:37 | "The game is now a traditional VN with no field depth ... Danganronpa was creative: can we be creative too?" | Nero |
| 14 Dec 10:41 | "Not only field depth, but also interaction depth: the small things" | Nero |
| 14 Dec 10:47 | Licence check against Danganronpa: clear, general techniques only; never-list in WARM-UI.md, row OD-055 | Nero asked, Claude checked |
| 14 Dec 12:49 | **Paper theatre, no lens**: "I don't like lens. The rest is fine." The room, her and the painting's cut front layer are three paper planes that slide with the pointer or the phone's tilt; paper shadows; the view leans in toward what you point at; a tap on the room flexes the paper and she glances there. The lens (blur while she talks) is removed. | Nero |
| 21 Dec 16:40 | Q5 follow-up asked (Nero 21 Dec 15:53 "extend its functions"; 10 Dec "I don't like long bland lists on the UI"): the Ship's Log front spread was the longest list in the game (keepsakes one per line, a column of "Replay: ..." buttons, 15 endings per date as text). Built as pinned things: keepsakes as luggage tags, shore leave endings as wax seals (tap: name or hint), one painted postcard per date (her together place, hearts, evenings, a postmark once an ending is found) that turns over. Q6 asks how her evenings show on the back: **A written in her hand, one line each (recommended, the default)** or B small photos of her places. `scripts/ui/log_board.gd`, `LogBoard.mode`, `tests/log_board_shots.gd`. "Start a new shore leave" moved to the top right (like "Unchain time"); its "Are you sure?" now reads on the left page. | asked |
| 21 Dec 17:30 | Same treatment, no card needed (one obvious way each): the resort calendar shows one beat at a time on a pinned note (tap a marked evening, the pen arrows or Left/Right) instead of a side list; the gift picker lays the pocket out as tiles on a cloth (thing drawn big, name, count, what you know; keys 1-9 still pick); What they like pins the five of them as postcards; the Ship's Log page buttons are coloured index tabs in pen. The pocket slate and the phone keep their message lists (a list is what a message app is). | Claude |

## 21 Dec: Charlotte's door night (*provisional*, Nero has not seen it)

Brief: bring Charlotte's night up to Aria's night v7 (the baseline) in her small, deliberate voice. No new art.

| What | Built | Why |
|---|---|---|
| Where | Her rest, life and together nights now play over her own painted places (OD-053), borrowed through `NIGHT_FIT` in `scripts/door_night.gd` (`scene`, `shift`, `night`, `words`): life and together at the furnace-room door from the porch (`charlotte_together.png`), rest at the door off her reading nook (`charlotte_rest.png`). The door is already shut in the painting; the sign hangs on its top band (porch) or its knob (nook); the painting is dimmed to night and warms with the morning. Seaside and springs keep their drawn sets, as for everyone. | Aria's night is the only painted one; this gives Charlotte hers with art we already have. Her old covers were the shared corridor door and a drawn curtain. |
| Words gather by the door | Both doors sit at the right edge, so the night words gather in the room beside them (`words`) instead of on the door itself. | Centred on an edge door they ran off the screen. |
| Openings | Rest: "The reading nook, empty now. The door beside it closes slowly, on purpose..." Life: the ward runes drawn one at a time. Together: two cups on the crate and her match beside them, "Tonight it isn't needed." (`night_places.gd`) | Each now matches what the painting shows (the cups and the match are in it). |
| Her lines | Whispers reworked ("Slowly...", "There."); moment pairs 3 → 5 ("I meant this. All of it. On purpose." / "So did I."; "Nothing's on fire. I checked. ...Only me, a little."); good-night pairs 3 → 5 (a slip for the jar; "I wanted to say it first", after the match that "nobody says it first" in her pillow talk); mornings 6 → 8. Last word kept. | Her voice: small, deliberate, feelings leaking as warmth; callbacks to the jar, the match and "small, on purpose". Nothing explicit; everything stays behind the door. |
| Tests | `tests/charlotte_night_test.gd` (new); `door_rhythm_test` now checks hearts against the night's own cover instead of the middle door. Stills: `tests/charlotte_night_shots.gd -- <id> <night>` → `/tmp/shots/night_<id>_<place>_<moment>.png`. | |

## 21 Dec: Clem's phone deep chats

| When (UTC) | Call | Who |
|---|---|---|
| 21 Dec 15:53 | "Can you work on Our Place, via extending its functions?" The next-work item taken here: phone deep chats for Clem at the dating and together stages (PHONE.md). | Nero asked; coordinator picked the item |
| 21 Dec | Reading: Clem already had one deep chat per stage (9 Dec), so "deep chats at the dating and together stages" is taken as *more* of them: four new ones per stage, five each in all, arriving in order, then short notes again. Topics, order and photo captions in PHONE.md. Marked `"draft"` in `data/chats.json`. | *provisional* (Claude) |
| 21 Dec | Five new photo keys stay code-drawn captioned cards until GPT Images paints them (no art made, no Switchboard claim). | *provisional* (Claude) |

## 21 Dec: Mara's phone chats

| When (UTC) | Call | Who |
|---|---|---|
| 21 Dec 15:53 | Extend Our Place's functions (the coordinator picked Mara's deep phone chats from the next-work list) | Nero asked |
| 21 Dec | *provisional:* three more deep chats for Mara at the dating stage and three at the together stage, in her bouncy voice (lowercase bursts, capitals when excited), built on her canon running jokes (Gerald, Nadir's two lines and underlines, Sir the toaster, the pie ribbon, Gerald's Gym, the same hook for two pairs of wraps). Nights are not mentioned. Four new photos wait for GPT Images (briefs in PHONE.md). | Claude |

## 21 Dec: the card steers (guest-card answers change places, finds, flirting and her gift)

Next work after Q4: the answers now change what happens, not only what is said. Code `scripts/features/leanings.gd`, words `leanings_data.gd`, test `tests/leanings_test.gd`, pictures `tests/leanings_shots.gd` (copies in `/mnt/project-files/our-place/leanings/`). All of it is Claude's call inside the Q4 pick, *provisional* until Nero has seen it.

| Call | Choice |
|---|---|
| Your sort of place | 45 answers point at places (rowing: the dock and the pier; waves at night: the shore and her seaside spot). The open place two or more answers point at most is yours (ties: first on her board). A date there gives +3 closeness (never hearts, so her favourite stays the heart place), and the first time each leave she says why she thought of you there, with the "she remembered" mark. |
| How her board shows it | `Leanings.mark_mode`: "A" a pink pen star on its postcard (default, recommended), "B" she suggests it in her hello, "" nothing on the board. Asked on a card, 21 Dec. |
| Finds | Among the things you've found least, the ones your answers lean to come first (keep pebbles: pebbles, sea glass, warm stones). Finds still spread across all 24. |
| Her flirting | Your "tease", "compliment" and "touch" answers pick her flirt lines: one every 2 evenings from her second date, each once a leave, in turn. Tease has a before- and after-first-kiss line; touch (a walking-back narration and her line) only after the first kiss. 80 lines across the five. |
| Her gift back | Once a leave, after your first kiss and two things you've given her, she gives you something in the shape your "gift" answer asked for (handmade, your favourite food, a note, a thing with a story). 20 beats. |
| Rules | No wrong answer, nothing lost, no clock, no randomness. Lines don't say "your card says": the pen mark already does. |

## 21 Dec: the small things

| When (UTC) | Call | Who |
|---|---|---|
| 21 Dec 15:53 | "Can you work on Our Place, via extending its functions?" Read as: carry on Nero's 14 Dec 10:41 ask ("interaction depth: the small things") inside the paper theatre he picked, no new art, no lens outside overflow moments | Nero asked, the coordinator scoped |
| 21 Dec | **Built, waiting for Nero's look**: 77 small things in the 15 painted places (`scripts/warm/nooks.gd`), each with her lines (plus a close line at 12 hearts); tap = paper flex + pink-pen ring + her glance + her line; her own glances when left alone, a shared moment when you tap what she looked at; three quick taps and she looks away, flustered. Nothing counted or collected. Licence check added to OD-055 (clear). Test `tests/nooks_test.gd`, shots `tests/nooks_shots.gd` | Claude |
