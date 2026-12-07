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
