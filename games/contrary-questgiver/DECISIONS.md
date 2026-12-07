# Contrary Questgiver: decision log

Every call, newest at the bottom of its section. **Nero** = final; *provisional* = Claude's call, open to veto. Claude's mistakes are recorded as Claude's.

## Brief

- **Nero, 2026-12-07 15:21 UTC:** "Contrary Questgiver: a game about Laura giving quests to the right adventurer. Warm, kind, slice of life, puzzle, matching. Everything that happens is drawn by hand. The interface too." Follows the JJ template, with its gacha. Reuse artwork, licence-check everything. Hard stop 19:00 Rome; playable on the PC by 18:30.

## Scope (JJ rule)

- **Nero, 2026-12-07:** every Jam Jar keeps a focused scope and grows only if it succeeds.
- Cut for now: animated hand-drawn cut-scenes, voiced barks, Laura's own story arc, more than one location, music (only short synthesised sounds), a sticker-placing editor, web build.

## Canon

- *provisional, 15:24:* **Laura is the Starchasers crew's Laura** (canon: `rectornero/starchasers`, bond scenes, `scripts/bonds_data.gd`): the ledger keeper who counts and logs everything ("Logged, of course."). Her voice in the game follows those lines. She minds an **Errand Desk in Dimwick** while the ship is docked. Why: "giving quests to the right adventurer" fits a meticulous record keeper; Dimwick already has errands in canon (README: "Dimwick's side stories and Reach errands").
- *provisional:* the 14 adventurers and the townsfolk who post requests are new for this jar (no canon claims). Nero appears once, in a day note, as the Captain asking for a job that's "mostly sitting".
- *provisional:* Laura's look in code follows her v3 redesign (honey-blond wavy hair with a braid, quill, crimson coat with gold trim, white cravat), from the SC-305 banner splash.

## Look

- *provisional:* "drawn by hand" is done **in code**: every line wobbles and overshoots its corners like a pen, fills are two soft offset watercolour layers, and the drawing "boils" (redraws with a new wobble about 4 times a second, as in hand-drawn animation). Reduce motion stops the boil. Fonts are handwriting faces (Patrick Hand, Gochi Hand, OFL). No GPT Images were used, so the Switchboard lock was never taken.
- *provisional:* the title picture is the one reused asset: Laura's Starchasers banner splash (SC-305, reusable per `jamjars/REUSABLE-ART.md` row 11) turned into a pencil sketch with a light wash by `tools/make_assets.py` (colour-dodge sketch, no AI, no upload). Credit line for the crew design lineage kept in Credits.
- *provisional:* the Unclaimed Drawer panel (kit gacha) is reskinned with code-drawn index cards, sigils (circle, diamond, triangle, star, so rarity reads without colour), paper panels, ink buttons and a box-on-the-desk banner, all from `tools/make_assets.py`.

## Core loop

- *provisional:* a day = N requests pinned on the board, N adventurers on the bench (3 to 5). A match is **right** when the adventurer has every talent the request underlines and isn't scared of its place. Every day has **exactly one** way to match everyone right (checked by the generator and `tests/puzzle_test.gd`).
- *provisional:* "contrary" = the cast reads against type (the huge knight bakes and fears mice, the barbarian sings lullabies and hates noise, the dragon-slayer can't stand a racket).
- *provisional:* some facts on cards start as "?"; **Chat** reveals one with a line from that adventurer. Free, unlimited: it's being nice, not a resource.
- *provisional:* **Ask Laura** pencils in one right pair, unlimited, no penalty (kindness game; the score is your own).
- *provisional:* from four requests up, the day must defeat "give each request the first adventurer who fits" (generator rule), so it stays a small puzzle. Sim: that naive player gets ~76% of matches right; 300/300 days unique.
- *provisional:* wrong matches never fail anyone: the evening letter is a gentle mishap and the day can be replayed at once. Verdict stamps: KINDLY MATCHED / MOSTLY MATCHED / MUDDLED (but everyone got tea).
- *provisional:* 14 ledger days (3, 3, 3, 4 ... 5 requests), all open from the start; the next one is highlighted. Free counter with 3, 4 or 5 requests on fresh seeds. Days are pages, never the real clock.

## Free gacha (from the kit)

- *provisional:* pull resource = **Thank-you notes**, paid per finished day: 3 per right match, 1 per other, +3 when all are right (perfect day 12 to 18). Replays pay too; nothing per real day.
- *provisional:* banners **The Unclaimed Drawer** (11 desk keepsakes, 5 notes or 1 Lumen a pull; they appear on Laura's shelf on the title) and **Laura's Sticker Tin** (8 ledger stickers, 4 notes; they decorate the ledger margins). Cosmetic only. Kit rules unchanged: odds printed, Take directly, no pity, Open the whole box (greenhouse) in Settings, pulls_enabled switch in Settings.
- Sim pricing: a Legend Take (150 notes) is ~10 perfect days or ~14 naive ones.

## Conduct gate

- No timers, energy, daily rewards, streaks or growth while away: passed (boil is animation only).
- No money on chance; Lumens never granted: passed (kit asserts).
- Odds printed; Take and Open the whole box work; pulled items untradeable: kit.
- Settings honoured: text size, reduce motion (boil, stamp tween; the kit handles its reveal), high contrast (darker ink, flat paper), volume.
- `python tools/sync_kit.py --check`: passes (kit copied, not edited).

## Polish (v0.2, 7 Dec 2026 afternoon)

- *provisional:* gacha renamed **The Unclaimed Drawer** because Contrary Walk already has a "Lost & Found Box" (two jars, one banner name, would blur).
- *provisional:* drag and drop both ways (adventurer onto request, request onto adventurer), plus click-click. Hover outline so cards feel picked up.
- *provisional:* music: "The Desk Waltz", a 34-second music-box waltz in F that opens with the studio's Dawn horizon motif; synthesised, loops. Music volume in Settings.
- *provisional:* the evening letters arrive one by one (page sound); reduce motion shows them at once.
- *provisional:* finishing day 14 opens **Laura's last page** (her farewell letter with your counts) and grants her Gold Star sticker as an **earned** item (a surprise thank-you, per the Lumens brief's "kindness thanked by surprise"; earned items keep their seal and are the only tradeable kind).
- *provisional:* **Contrary requests**: six requests cross a word out ("NOT a cook: the cooks always start a fight"). A match is wrong if the adventurer has the crossed-out talent. Shown as struck-through text and a red-crossed icon. Their own mishap letters. Ledger days 1-2 have none (learning days).
- *provisional:* ledger days are generated in order and avoid requests already used when a unique day still exists, so the 14 days show as many different requests as possible.
- *provisional:* tall adventurer cards (3-4 request days) show the adventurer's own hello line.
- *provisional:* a **morning page** opens each ledger day: Laura's note in big handwriting, the day's pins, "Open the Desk".
- *provisional:* **Watch Laura work** on the title: Laura plays a 4-request free day herself (chats every "?", then matches), the template's "watch the bot" pattern. Any click on the board or bench takes over.

## Polish (v0.3, 7 Dec 2026 evening)

- *provisional:* four more Dimwick regulars (Odessa, Bruno, Carla, Remo), 18 in all, each with three talents, a fear and chat lines; ten more requests (46 in all), including a lullaby for ducklings, the Duchess's tea and a storytime that crosses out "singer".
- *provisional:* matching feels like Laura's pen: a green check mark is drawn onto the note, the note pops, the adventurer's card hops. Reduce motion skips the hop and the pop.
- *provisional:* **Laura's Who's Who** (title screen): the 18 regulars, greyed until met, with the facts you have learned. Facts you see on the desk or learn by Chat are written down; the evening fills in the rest of that day's people (the letters tell). It is a notebook you open from the title, so the "?" puzzle on the desk is unchanged.
- *provisional:* every evening letter has a small drawn snapshot of the errand (the place, the adventurer, hearts when right, sweat when scared, a "?" when a talent was missing, a red crash when the crossed-out talent showed up), so what happens is drawn, not only written (Nero's brief).
- Fixed: a crossed-out mismatch stamped the wrong icon on its letter.
- *provisional:* the Unclaimed Drawer screen: buttons get an opaque paper base (they read as grey on the kit's dark wood), pull buttons use ink lettering, and the kit's "The Fence" rail is renamed "Laura's List" from this jar's code (the kit itself is untouched).
- *provisional:* each snapshot also shows what the errand was about (the first underlined talent beside the adventurer, faint when it was the missing one).
- Big text (150%) checked on the new screens: Who's Who trims long names (full name in the tooltip), evening letters make room for two-line titles, the evening button row squeezes to stay on screen, the score line drops its explanation.
- *provisional:* the morning page shows the day's adventurers sitting on a bench (faces only, nothing hidden is shown).
- *provisional:* `tests/trailer.gd` records a 30-second preview with Godot's movie maker (title, Laura plays a free day, evening, Who's Who, Drawer), converted to mp4 for review on a phone.
- *provisional:* Chat plays three soft pops at the adventurer's own pitch (a voice under the words) instead of the shared chime.
- `tests/fuzz.gd`: 400 random actions across every screen and text size; no script errors.
- *provisional:* **Off they go**: after Send them off, a 3-second drawn interlude shows Laura at her desk while each adventurer walks a dashed path to a signpost for their errand (click skips; reduce motion goes straight to the evening). The last page is signed by Laura and counts the regulars you got to know. Free counter choice reads "a fresh page of 3 / 4 / 5 requests".
- *provisional:* Who's Who gives each regular a gold star per errand they did right (up to three drawn, then "N×"), counted once per finished day like the notes. Looks only.
- *provisional:* on Day 3, Mustard the cat (from Laura's day 3 note) sits in the corner of the board, drawn in code. Hover: "Mustard. Logged, of course."
- *provisional:* days 8-14 pin a small doodle from Laura's morning note in the board's free corner (the ship's lamps, four pencils, Old Gus's dragon in both sizes, the kept thank-you note, the 'people who smiled' column, the crowded stars, the ship). Hover shows the note.

## Content (v0.9, Nero 18:07 Rome: "Can't we improve content too?")

- *provisional:* four more regulars (22): Captain Wenna (retired pirate, knits; fears noise), Rina Ironfoot (the smallest blacksmith; fears the dark), Baron Ugo (a nobleman who would rather cook; fears critters), Old Mags (retired hedge witch who reads everything; fears water). Who's Who now has two pages.
- *provisional:* twelve more requests (58), including two more crossed-out ones (NOT clever for the vicar's fence, NOT a cook at the cheese stall).
- *provisional:* every fear and missing-talent mishap now has two versions, four more crossed-out mishaps, and three more letter endings. The version is picked from the adventurer and the request, so a replay reads the same.
- *provisional:* **the second ledger**: the ship is delayed a week (a rudder and a goat), so Laura keeps the Desk open for days 15-21: five requests, two "?" facts per card, seven new morning notes, doodles on days 18, 20 and 21. Laura's last page and her Gold Star move to the end of day 21. The ledger has two tabs and opens on the second once the first is done.
- *provisional:* six more requests (64 in all), one more crossed-out (NOT a singer: the parrot copies songs). Laura's desk tips (10) now show on every free counter page.
- Fixed (QA thread's report): hover outlines no longer leave a lambda holding a freed node (connected to the outline's own show/hide), and the evening's letter and stamp tweens belong to their nodes. `tests/mash.gd` clicks randomly through the real input path: the jar's own screens are now silent; the remaining "Lambda capture" noise comes from the kit panel's card-flight tween (jj_gacha_panel.gd, tween_method capturing the card), fixed by the QA thread in the kit (commit 7333fc3, synced, includes the Lumens confirm); mash now prints no errors.

## v1.0.1 (17:51 UTC, last minutes before the 19:00 Rome stop)
- 8 more requests (72 total): bell tower rope, eel traps, twins' lullaby, goose parade, forge lunch, library cat (NOT strong), cellar barrels, kite day. Givers renamed where they clashed with adventurers (Nell, Pip, Rosa): Fisher Corra, Alderman Pell, Mother Lise; the barrels go to Innkeeper Bea's inn, which already has a cellar.
- 3 more kind endings for wrong matches (MISMATCH_END).
- Tests: puzzle_test PASS, sim 300/300 unique solutions, fuzz done without errors.
