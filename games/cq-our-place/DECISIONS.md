# Contrary Quest: Our Place: decision log

Every call, newest at the bottom of its section. **Nero** = final, *provisional* = Claude's call, open to veto. Claude's mistakes are recorded as Claude's.

## Brief

- **Nero, 2026-12-07 15:21 UTC:** "a game where the player talks with Contrary Quest: Starchasers characters. They interact by talking about their lives, and asking about the player's. You build bonds with them." Follows the JJ template with a gacha. Reuse artwork, license-check everything. Priority title. Hard stop 19:00 Rome.

## Scope (JJ rule)

- **Nero, 2026-12-07:** focused scope; grow only if it succeeds.
- *Provisional:* eight crew: Nero, Laura, Charlotte, Aria (the first team), Zephir, Lucene, Mara, Matilda. Rivals (Alfred's party) and Wilhelm/Martin parked.
- *Provisional:* 4 story talks + 1 last visit per crew member (32 talks + 8 visits), 10 questions about the player, small talk between stories.
- Cut for now: voice, music per room, choosing where decor sits, photo mode, more crew, romance (that's "Our Date", a separate jar).

## Core loop (provisional)

- An **evening** is a turn the player ends ("Turn in for the night"). Three seats per evening. No real clock anywhere.
- Crew move between six rooms by evening number (`SCHEDULE` in data.gd), so each evening has a different mix.
- A **story talk**: hello, maybe a memory, the story, then *How do you listen?* (Ask more / Share something of yours / Tease them a little / Just stay with them), then they ask *you* a question with four answers.
- **Warmth** only goes up. Every way of listening and every answer gives 1-3; each person has their own taste (Nero loves teasing and lazy answers, Laura loves questions and plans, Charlotte wants quiet and bold answers, Aria wants you to share, Zephir wants quiet, Lucene wants questions, Mara wants you to share, Matilda wants quiet). A "wrong" choice is never a loss, just a smaller warmth and a shy face.
- **Lanterns** (five per person) light per story finished, plus one for the last visit. Next story opens at warmth 5/11/18, last visit at 26. Small talk (one question, +1) fills the gaps.
- **Memory:** the crew quote your earlier answers back ("You told me you…"), and **gossip**: others repeat what you told someone else ("Laura mentioned you…"), once each.
- **Last visit:** each person brings a keepsake to Our Place (earned, shown on a shelf). Keepsakes are earned items, so tradeable under the kit rule.
- **Our Place** is the old cargo hold (Starchasers `hold` backdrop). Owned decor shows up in it automatically.
- Leaving a talk early keeps the warmth already shared and still uses the seat. Nothing is lost.
- Sim (`tests/sim.gd`, 200 runs each): attentive bot finishes all eight in 17 evenings, random bot in 23-29 (median 26). About 10 Barley per evening, one pull per evening.

## Free gacha (from the kit)

- **The Little Contract**: Aria's off-duty stall, a parody of the Hall's Contract. Two banners: The Little Contract (13 items) and Sonnet Post (8 items). All decor for Our Place, cosmetic only, never changes warmth or talks.
- Pull resource: **Barley** (the crew's drink, canon), earned per finished evening: 4 + 2 per seat used + 1 per question answered for the first time. Never per day. Lumens convert in at 1 per pull (kit placeholder).
- Odds on the banner, no pity, Take directly at 1/3/10/30 pulls by rarity, greenhouse switch from the kit. Sonnet Post has an ended highlight so the kit's "...if we were evil!" gag shows once.

## Friendship only

- **Nero via the coordinator, 15:42 UTC:** this jar is strictly friendship and companionship; Nero and other crew of uncertain age are in it, so nothing romantic. Romance lives in "Our Date" (adults only).
- Claude rewrote the lines that read as flirting (blushing jokes, Zephir's "it's you", Lucene's passenger as a romance lead, the balcony scene) into friendship. Lucene's serial stays (canon) but is "sappy", about two best-friend mages, and the player appears in it as the trusted friend.

## Lore (JJ-only, marks)

- *Provisional, JJ-only:* the player is a passenger who came aboard at Sonnet; the crew cleared the cargo hold for them ("Ours," Laura corrected). Not Starchasers canon.
- Built on Starchasers canon, not contradicting it: barley over coffee, chamomile in the city, Laura's log and Round Numbers (160 to 150), Charlotte's match and empty mana, Lucene as her implement and secret serial writer, Zephir's rewinds and the ancients, Aria's Hall and double shift, Nero's two coats and the first pull, the Leech asleep in the engine room, the black guide cat, Mara and Nadir being family, Matilda's keys and the staff door. The finale of Starchasers is not touched.
- The talks' details (Nero's "best 'oh'", Laura's "Ours" section, Zephir's crossed-out list, Aria's leaf, Lucene's passenger character) are new and JJ-only.

## Art and licences (provisional)

- Crew: the approved v3 redesign sheets (Starchasers `assets/art/sheets/`, 1920x1080, three poses each = neutral, happy, shy), cut and keyed by `tools/cut_crew.py`. Lucene from the Starchasers showcase page (original character, not pack-derived). Faces from the same showcase page.
- **Changed after the coordinator's REUSABLE-ART rules (15:32):** Dimwick art (room backdrop and Dimwick postcards) was swapped out because row 16 says Dimwick art isn't reusable until its removal reason is known. Replaced by Sonnet gardens and Sonnet postcards from `assets/story/sonnet/`. Claude had used them for about 20 minutes in a local build only; nothing shipped.
- Credits screen carries the Tsuyuki line (REUSABLE-ART row 11), the AI-art note, OFL fonts and Godot MIT.
- No new AI images: GPT Images not used, so no Switchboard lock taken.
- Name check: a 2017 itch.io horror game is called "Our Place" (approductions.itch.io/our-place). Ours is always "Contrary Quest: Our Place"; low risk, note for a store page.
- Similar games checked so the loop stays our own: Persona's Confidants (no ranks tied to calendar days or tarot), Fire Emblem supports (no C/B/A letters), Stardew Valley hearts (lanterns, no decay, no gifts), Coffee Talk (no drink-mixing), Spiritfarer (ship of friends, but no hugs, no farewells). Words avoided: "Social Link", "Confidant", "Support", "hearts".

## Conduct gate

- [x] No timers, countdowns, energy, daily rewards, streaks or growth while away (evenings are turns)
- [x] No money on chance; Lumens never granted by the game
- [x] Odds printed; Take and greenhouse from the kit; pulled items untradeable, keepsakes earned
- [x] Settings: text size, reduce motion (no typing, no bobbing), high contrast, volumes
- [x] DECISIONS, LICENSES, DEVLOG up to date; kit synced
- [x] Scope focused
- [ ] Hosting: not yet (prototype on Nero's PC)

## v0.3 polish (7 Dec, 16:05 UTC, Claude's calls)
- **Duo scenes.** When two crew share a room, "Sit with X and Y" plays a short scene between them that includes you. 11 pairs, one scene each, shown once. It costs one seat, gives each of them 2 warmth and the same Barley as a seat, and does NOT count as sitting with them, so their own stories stay available that evening. All JJ-only, friendship only, built from facts already in the talks (Laura's round numbers, Lucene's secret serial stays secret, Mara's quiet hugs, Matilda's night walk).
- **Evening summary** shows the faces and lanterns of who you sat with, and where everyone will be tomorrow, so the next evening can be planned without guessing.
- **Voice blips** while words type out: one code-made 40 ms tone, pitched per person. Off with Reduce motion (no typing), quiet (22% of master).
- **The empty frame** from the Little Contract holds a tiny photo of the whole crew once you've gathered everyone in Our Place.
- **Bonds** lists every answer the crew know about you and who you told.
- **Chatter and Ask them** (16:15). Ordinary visits now open with one small thing the person mentions (6 per person, in order), then you can ask them one of five questions (best part of the day, looking forward to, who surprised them, what they miss, what you should try; 40 answers). Asking gives 1 warmth the first time per topic; "Let them ask you instead" skips. This is the "talk about their lives" half of Nero's brief, so it matters as much as their questions to you. All JJ-only; Mara's family dinners with Nadir and Nero's summons while napping are reused from the talks, nothing new about canon.
- **Memories** (16:20). Each Bonds card opens "Memories with X": replay any story they've told (and the Our Place visit), see their answers when you asked them, and the keepsake note. Replays cost no seat and give nothing; they're for rereading.
- **Six more questions about you** (16:25): morning person, bad-day food, what makes you laugh, favourite spot aboard, what you'd like to learn, best present. 16 in all, same four answer styles, so every person's taste still applies. Fixed Nero's recall line ("You told me you ...").
- **Second reactions** (16:28): each person has a second reaction per answer style (32 lines), alternating, so later visits don't repeat.
- **Web build: built, not published** (16:20). `export_presets.cfg` has a Web preset (no threads) and `tools/make_web.py` wraps the export for a claude.ai artifact (gzip in wasm custom sections + a fetch shim, because the host caps files at 32 MiB and won't serve .pck). Tested locally in headless Chromium: title and intro run. Not published, because the artifact rules ask Claude to read every file it didn't write before publishing, and Godot's 300 KB engine script and wasm can't be read that way. The web export template (web_nothreads_release.zip) was range-fetched from the official 4.5.1 release on GitHub. On the web build, Quit is hidden.
- **The toast** (16:30). After the first gathering, "Gather everyone for a toast" replays as a toast: each of the eight raises a cup to something you told them (or the crew), never your fear, then Nero and Laura close. Turns your answers into the payoff of the whole game.
- **Crew edge clean-up** (16:35): `tools/clean_edges.py` clears bits of the neighbouring pose that the widened crops pulled in at the side edges (checked on a red-overlay contact sheet before applying; the match flame and staffs stay).
