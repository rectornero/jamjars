# Contrary Garden: decision log

Nero was at lunch (7 Dec 2026, 12:23 CET) and asked Claude to work alone, without questions, and to log every decision. Entries marked **provisional** are Claude's call and are open to Nero's veto. Nero's own decisions are marked **Nero**.

## Scope (JJ rule)

- **Nero, 12:26:** every Jam Jar keeps a focused, manageable scope, and grows only if it succeeds.
- **Cut for now, extend if it succeeds** (provisional): the Boneyard build mode, Graft cards (cross with friends), Bone-White rare blooms, fence ornaments and hats, photo mode, plant naming, the 4 "jam candidate" sub-genre families (pitcher plant, dandelion, echeveria, fiddle heather), and online PvP.
- **Kept, because they were cheap:** the copyable result card (a text-only part of the Fence), planning marks and the Listen tool (Shed), and the Perfect Plant (about 200 lines, and asked for by Nero).

## Plants, flowers and the index

- Provisional: 6 plants (daisy, fern, thistle, rose, moss, nightshade). Each now has one **trait** (Martyr, Shade-born, Spite, Bloodthirst, Soft, Venom) and one **wild form**. The source is `scripts/data.gd`. The readable index is `/mnt/project-files/jamjars/contrary-garden/design/plant-index.md`, and the codex page is https://claude.ai/artifact/T33qBJ5kSup6eojwKWz9Dt (look thread).
- **Nero, 12:27:** include heavy-metal flowers that do something different. Provisional: 5 **flowers** (Amp Lily, Riot Poppy, Hush Tulip, Ballad Iris, Requiem Orchid). They never fight, go from bud to bloom, and play an **anthem** on the 4 squares around them every night they are left untouched (a touch silences them). Flowers are also the only way to breed.
- Provisional: **breeding**. A blooming, untouched flower with two different adult plants beside it gives one hybrid seed, once per flower per season. There are 15 hybrids, each named as prefix + suffix (Dawncurl, Bloodbell). A hybrid grows as the first plant with the second's colours, the higher power, the lower thirst and both traits. This is deterministic, with no dice.
- Provisional: **evolution**. Scarred adults take the grand forms (as before). **Unscarred** adults that meet an odd condition take the wild form instead, and the wild form changes the garden on arrival. The Herbarium shows riddles. A lilac "?" badge says something stirs. Wild never steals a commission, because scars come first.
- **Nero, 12:28:** use metal sub-genres. Every species carries a sub-genre from the sub-genre thread (`design/metal-genres.json`; e.g. thistle = thrash, fern = doom, requiem orchid = funeral doom). Each one shows on sheets and hovers, and changes its evolution show (daisy pyro row, nightshade black-metal frost, thistle circle-pit shards, rose curtain rings, and so on). Real band names stay out of the game.
- Unlocks: you start with daisy, fern, thistle and amp lily. Each first final or wild form unlocks the next species in this order: rose, ballad iris, moss, riot poppy, nightshade, hush tulip, requiem orchid. "Open the greenhouse" still unlocks everything.

## Daily play

- Encores (from the research thread, 12:24): a day has up to **3 gestures**, the first required or Abstain. There is an **End the day** button (Enter). Skull pips show the day's gestures. Encore 2 and 3 escalate the show ("ENCORE!", fire ring, riff).
- **Touch count** is the brag. It's shown live in the header and on the result as a stamp: under 30 UNTOUCHED, under 45 HANDS OF STONE, under 60 ASCETIC, otherwise MEDDLER. The best won year is saved.
- Limitless and free (the Shed): **Listen** to any plant, flower, grave or stone, which gives 3 lines per species per state from the lore thread, with neighbours chiming in. Hovering previews ripples and graves. Right-click pins planning marks. The Herbarium is always open.

## Simulate months in minutes

- `tests/sim.gd` plays whole years with a bot. 300 years (12,000 days) take about 5 s. It reports win rate, forms reached, deaths by cause, touches, crosses and commission outcomes. Example: `godot --headless --path . -s tests/sim.gd -- years=500 greedy=1 oath=1`.
- In game: **Watch a Ghost Year** on the title screen. A bot plays a full year at about 1 day per 0.8 s (F for about 0.2 s). Nothing it discovers is saved. **F** speeds up every night's show.

## Difficulty

- Provisional: final forms need 1 more still night than before (each species +1).
- Bot results (careful / greedy-with-Encores, all seeds): about 40% / 55% on Hardcore. Nero asked for super hard, so the new **Oath of Hurt** toggle (2 Abstains a season, +1 thirst in summer and winter) brings both bots to about 30%. A first-time human should expect to lose most years. The tuning is open after playtests.

## The Perfect Plant (Nero's grind meme), evaluated

- Verdict: **include it, completely optional**. It's reached from the title screen only and never mentioned during a run. It follows the research page's section XI.
- Ethics check against the studio rule (no time pressure, no money on chance, everything unlockable):
  - It grows only while you tend it: click, or hold for 10 tends a second.
  - There are no timers, no growth while away, no streaks, no reminders, nothing for sale and no chance.
  - It has no effect on runs.
  - "Open the greenhouse" offers "Perfect it now", and only a hand-tended one gets the GROWN seal.
- 9 rituals bought with Devotion multiply each tend. Perfection is at 1,000,000,000 tends, which simulates to about 53 to 66 minutes of active holding. The pot grows horns at every power of ten, a fire ring from 10,000 and moons from 1,000,000. Neighbours mock it (lore thread lines), and the plaque ends "It is perfect. It does nothing."
- Licensing check: the clicker idea is a genre and isn't owned. The ritual names, text, art and sounds are original, with nothing from Cookie Clicker, Cow Clicker or any other game. The art is drawn in code.

## Dialogue

- From the lore thread: plant talk (11 species × 3 to 7 states × 3 lines), wild riddles, 9 cross announcements, new neighbour reactions (encore, bloom, pollinate, wild, listen), touch stamps, Perfect Plant lines and the plaque. These sit alongside the 40 daily dispatches, season lines, epitaphs and the three **judges** (Mother Vorga scores scars, the Unbroken Hush scores unbeaten plants, Saint Seldom scores the rarest form), who now speak on the result screen.

## Art

- Flowers are drawn in code from the look thread's notes (`design/flower-look.md`): speaker-cone lily, studded poppy, veiled tulip, lighter-and-pick iris, skull-lipped orchid. Wild forms get an open eye, longer horns and a lilac aura. Unknown Herbarium forms show as black silhouettes.
- GPT Images plant ideas go to a sibling thread (coordinator). None are in the build. Every image gets a provenance line and a LICENSES.md row before it's used anywhere.

## Plant look v2: built for fighting (13:37 to 13:41, look thread, from Nero's feedback)

- **Nero:** the plants looked harmless and nice. They must look heavy metal and made for fights, within teen limits and with no gore.
- Every plant now carries a weapon. The daisy has a ring of blade petals. The fern has sickle fronds and a whip curl. The thistle has a spiked mace on a riveted cuirass. The rose's bloom is a fanged jaw with a studded collar. The moss is a hunched golem with fists and a spiked crown. The nightshade has fanged war bells on a chain.
- Shared kit: bone thorns along the stem, serrated blade leaves in `#3f6b3a` and chrome rivets. Final forms add ridged horns, a chain, a spiked aura (void for A, flame for B) and armour. Wild forms are dark and asymmetric, with one oversized weapon.
- **Faceless by default** (look thread correction at 13:41, to match the concept art). Two ember slit eyes and brows fade in over 120 ms only while a plant holds Fury or fights, and during the evolution show. Wild forms always show the face, in Spectre. Seedlings are armed (a big thorn, blade leaves, a spiked bud and a hunched stance) and have no face. Flower buds get spikes.
- Motion: the idle is a boxer's rock on the beat. On hover, plants raise their weapon toward your hand and their thorns bristle, and you hear a low growl (new synthesised `growl.wav`). In the Struggle, both plants lunge at each other.
- **Nero, 14:03 (overrides faceless):** "I like them the most with faces: they are funnier." From v0.4, every plant scowls by default: ember slit eyes, angled brows, and a dark mouth with bone fangs. Seedlings scowl too. Fury and fights open the mouth wider, and hovering bares the fangs. Wild forms keep Spectre eyes. The faceless concept sheets stay as the base designs.

## Metal types and the Fury aura (14:03 to 14:07)

- **Nero, 14:03:** "the metal types can be plant / flower types". The sub-genre thread's ring (metal-genres.json v3) is built: Pit beats Epic, Epic beats Grim, Grim beats Doom, Doom beats Pit. In each Struggle contest a plant adds matchup(self, foe) to its power: +1 against a type it beats, -1 against a type that beats it, 0 otherwise. Hybrids take the better of their two types. Flowers carry a type only as a label. A type sigil sits on every square, the bolt preview shows +1 or -1, and hover, the Herbarium and hybrid crossover liner notes (for example "epic doom") explain the rule. Bots after the change: 43% careful, 50% greedy, 34% under the Oath.
- Parked under the JJ rule: type changes, type-favouring anthems, multipliers, more types, and the "SUPER HEAVY" stamp and ring-line flash.
- **Nero, 14:05:** Fury gets a strong red aura with sparks. It's built to the look spec and Licensing (LIC-031): a crown of curved blood-red thorns from the soil (5, 9 or 13 spikes for 1 to 3 Fury), a ground glow, a faint dome, and grinder sparks from 2 Fury. There's no flame teardrop, no lightning, no gold or blue, and no power numbers. The face's eyes get an ember halo when raging. Wild forms always roar.
- The Showdown (two-phase idea) was on hold until Nero confirmed it. He did at 14:06 (see below).

## The Shout-Off (v0.5; Nero 14:06 to 14:07, interaction thread spec v2.1)

- **Nero:** "Maybe the God of Death make them fight, but the fight is metal songs they shout to each other. And you need to do timed things and whatnot." / "Of course the result still depend on matching, typing, stats, rarity of the plant, etc."
- **Built:** the morning after the Long Frost, the year goes to the fence, now a stage with a crowd of headbanging Skulled Ones. Grimgor sings on odd year codes and Vex on even ones. Each verse has a call (the Neighbour's plant shouts its song while the notes scroll on a lane) and a response (your plant sings its own type's song, using Space or click, and you hold the long notes). The songs are Pit, 10 fast taps at 180 bpm; Epic, 4 gallop triplets at 160; Grim, 4 tremolo holds at 200; and Doom, 4 huge hits at 60. Each song is synthesised in `tools/make_audio.py`, with a count-in and a backing track.
- **Volume** = power() without Fury + rarity (seedling 0, adult 1, grand 2, wild 3, hybrid +1) + type edge (-1/0/+1) + timing grade (CRACKED -1, SOLID 0, LOUD +1, PERFECT +2). The Neighbour sings at a fixed SOLID. On a tie, the plant with more scars wins, and if scars are equal too, the Neighbour wins. The line-up shows each pairing's Volume, everything except your timing. You can swap plants, field them from the bench, or let "Best guess" pair them.
- **Restraint pays:** the timing window comes from a plant's untouched nights over the whole year (a new `calm` counter). Up to 4 nights gives a tight window (60 ms), 5 to 9 normal (100 ms), and 10 or more wide (150 ms).
- **Grading:** each press matches the nearest open note in the window. A note scores 2 for perfect (within 40% of the window), 1 for a hit, and a hold loses a point if it's released more than 1.5 windows off. Every stray press costs a point, so mashing never reaches LOUD. The grade comes from the share of points: 85% or more is PERFECT, 60% LOUD, 30% SOLID, and anything lower is CRACKED.
- **Let them sing (Assist):** a button on the stage, saved between years. Your plants sing alone at SOLID, so only the garden decides. It's labelled plainly and never shamed. Ghost Years always use it.
- **Clock:** time is read from `get_playback_position() + get_time_since_last_mix() - get_output_latency()`, minus a calibration offset. The system clock is the fallback when no audio device runs. "Calibrate timing" plays 2 clicks and 4 drums, takes the median offset of your taps (clamped to -250..+400 ms), and saves it.
- **Claude's calls (deviations from spec v2.1, open to veto):**
  1. **The Neighbour brings as many plants as you have, up to 3**, instead of empty slots forfeiting. The sim showed bot gardens usually end with 1 or 2 fighters, so forfeits decided most Shout-Offs. The rule is best of the slots. On an even split, the bigger total margin wins, and if that's tied too, the Neighbour wins. With no fighters at all, it's a forfeit: "You brought nothing. Respect."
  2. **The rival line-up is scaled to your three strongest**, with fixed offsets from the year code and Grimgor's hoard (+1 on his first plant). There's no randomness. Each rival plant takes the grandest form that fits, and the rest is shown as "hoard" or "pruning".
  3. **Your plant sings its own type's song** in the response. The call shows the Neighbour's song, so you see and hear the pattern style before your turn. This follows "your plant sings in its own type's style" over "hit the same pattern".
  4. Rival species: Grimgor brings moss, fern and daisy (Grim, Doom, Epic). Vex brings rose, nightshade and thistle (Epic, Grim, Pit).
- **Sim (300 years, Assist, best matching):** Grimgor about 32%, Vex about 40%. A LOUD or PERFECT answer lifts both rates. Verdicts: MASTER CARETAKER needs both the commission and the Shout-Off, CARETAKER needs one, and GREENHORN means neither.
- **Words:** shouts, stage lines and the judges' after-verse lines come from the lore thread (`scripts/shout_lines.gd`). They're original and teen-rated, with no real lyrics. Doom's "..." beats are stripped on screen.
- **Feel:** shouted words pop on every note. Both plants rage and lunge on beats. A win brings a crowd roar and sparks, plus shake 12 and a flash on a SUPER HEAVY type win. A loss makes a voice crack, with a puff of lilac smoke and "HOARSE". Reduced motion removes the shake and flashes.
- Not built (JJ scope): the 10-day playtest gate stays open, and there's no Fence PvP and no reduced Showdown v1 fallback.

## v0.6: pixel art and the Merch Stand (14:20 to 14:35)

- **Pixel-art plants** come from the sprites thread (branch claude/project-thread-meuhys, merged). The frames are 48x48, drawn at 2x with nearest filtering, and the foot sits on the soil point. Each plant's row follows what it's doing: idle (a boxer's rock), hover when your hand is near, lunge in a fight or while singing in the Shout-Off, fury (with the red thorn crown in front and behind), and wilt. Flowers use bud, anthem when playing, and silenced when touched. The code-drawn plants stay as the fallback, and a title toggle switches back to them. Herbarium silhouettes tint the sprite.
- **The Merch Stand** is the Jam Jar kit's parody gacha (branch claude/project-thread-3kjh46, merged, then synced with `tools/sync_kit.py`). It has one banner, "Grimgor's Rusted Merch Stand", with 11 fence pennants: 5 common, 3 rare, 2 epic and 1 legend, all original text. Pennants are cosmetic only: the ones you own hang on the Shout-Off fence. A pull costs 5 Mulch or 1 Lumen. Odds are printed, and there's no pity or spark. Everything can also be taken directly at 1, 3, 10 or 30 pulls, and "Open the greenhouse" shows all of them.
- **Mulch** is earned only by finishing a year: 70 minus touches, clamped to 5 to 40, plus 10 for a met commission. A careful year gives about 35 to 50, so a Legend taken directly (150 Mulch) costs 3 or 4 good years. There's no daily, streak or login reward, and the game never grants Lumens.

## Seeds from evolution (Nero 14:45: "There's also no way to get new seeds besides of offers: am I wrong?")

- Before this, a year's seeds came only from the starting bag (2 per unlocked plant, 1 per flower, plus 1 daisy), Sister Vex's offers (2 seeds for an Abstain) and flower pollination (hybrid seeds). New species only unlocked between years. So, during a year, plain seeds came only from offers. Nero was right.
- **Added: every evolution shakes out one seed of its own kind.** That covers adult, final and wild forms and flower blooms. A hybrid drops its hybrid seed. The seed is shown on the evolution show ("+1 seed in your bag") and in the log. It rewards the stillness core (only still plants evolve) and has no chance and no timer. Sim after the change: careful bot 55% (was 43%), greedy 50%. Shout-Off with Assist: about 36% vs Grimgor, 50% vs Vex.
- Rejected: seeds from deaths, because killing plants for seeds goes against the theme.

## The Armoury: the seed shop (Nero 14:47; the design is the coordinator's, the lines are the lore thread's)

- **Nero:** "We need a way to drop new seeds of different plants: maybe you can sell your plants and go to a seed shop? We need to keep the theme going with this too."
- **Built:** Madam Kettlebrand, Quartermistress of the Armoury, runs a weapons stall at the fence that's secretly a seed shop. Open it from the Shed (it's free to open) or with the K key.
- **Selling:** collectors buy evolved plants as weapons. Adults pay 4 Mulch, final forms 10, wild forms 14, and hybrids +3. Seedlings and flowers aren't weapons. A sale uses one gesture and counts as a touch, and the plant is dug out like an Uproot (the diagonals ripple). There's no undo across a deal.
- **Buying:** seed crates stamped AMMUNITION cost 6 for a plant seed and 8 for a flower seed. A species you haven't unlocked yet is "contraband" for 6 more, and it's yours for this year only. Buying is free and has no gesture cost.
- **Prices:** fixed, with no chance and no timers. Mulch is the same purse as the Merch Stand.
- Art is placeholder (a code-drawn stall and crates) until the look thread's spec arrives.

## Audit: no pressure to play daily (Nero 14:54: "What if you feel pressured to play daily? This is against our Studio's values.")

Checked on 7 Dec at 14:56, every script plus the Jam Jar kit:
- **In-game days are turns, not calendar days.** A day ends only when you end it. Nothing reads the date or the time of day. "Tomorrow" in the dispatches and the Neighbours' plans always means the next turn.
- **Nothing grows or decays while the game is closed.** A year in progress isn't saved, so it can't rot. The Perfect Plant only grows while you hold the button.
- **No daily caps, streaks, login rewards or "come back tomorrow" anywhere.** Mulch comes from finished years and minigame grades, with no limit per day. The Armoury's prices are fixed.
- **Wall-clock uses:** the gacha's random seed on first launch, the timestamps in the Lumens stub's history log, and the minigame timing clocks (milliseconds inside a single play). None of these gates anything. The kit's banner "highlight" window isn't used by Contrary Garden, and the panel shows it only as "a shared spotlight, not a deadline".
- **Armoury change for the same value:** sales pay **requisition notes** that last for this year only, and crates cost notes, not Mulch. So Mulch, which minigames pay without limit, can never buy power in a run. This follows Nero's 14:52 rule that the gacha and the minigames never affect how well you do.
- **To watch:** the real Lumens bank plans an "automatic allowance that refills to the cap". If it refills on a timer, that's a time hook, so it needs the same review before it ships.

## v0.7: the Shed, painted art, UI overhaul, trade (14:55 to 15:15)

- **The Shed (Nero 14:51 to 14:53: six simple minigames, played with the plants in your garden; minigames-spec v3).** The "Games" icon or T opens it. You pick a game, then one living plant from your plot. The game gets a copy of the plant, so the run never changes: no stillness lost, no Fury spent, no water used (`tests/shed_shot.gd` checks this). The same three knobs work in every game. Type sets the style and tempo. Stage sets lives (seedling 1, adult 2, grand 3, wild 3). Scars widen the timing window by 15 ms each, up to 2. Wild forms add a twist. Pay is by grade: PERFECT 6 Mulch, LOUD 4, SOLID 2, CRACKED 1. There are no caps, streaks or timers. The Shed returns to the plant picker after a game, so a replay is one click.
  - **Thorn Duel:** Grimgor's old scarecrow (a code-drawn sack head with goat horns) telegraphs high or low on your plant's type rhythm, for 8 exchanges. Up or Down blocks, and a block dead on time is a counter, named by type: double jab, charged sweep, delayed feint or huge slam. Each hit costs a life. Wild twist: a counter staggers the next attack, which counts as a free block.
  - **Rehearsal:** the plant's own Shout-Off song. The riff plays, then you sing it back on the backing track, graded by the Shout-Off's own function. A missed note costs a life ("voice gives out"). This is the only game flowers can play. Wild twist: the crowd joins the chorus, and the last bar scores double.
  - **Headbang:** 20 seconds, one button on every beat while the tempo climbs 35%. It starts at Doom 60, Epic 160, Pit 180 or Grim 200 bpm, and Grim slips in off-beats. A miss costs a life ("the neck gives up"). Wild twist: every 8th beat is free.
  - Thorn Toss, Crowd Surf and Glass Scream are the minigames thread's. They show as COMING until their scripts land, as the spec allows.
- **Painted small models and tiles (sprites thread, Nero 14:44 "drop pixel art").** Each form is one painted image, so all motion is code. That covers the boxer rock, lunge, squash and red flash on hits, droop for wilt, a faster rock in Fury and a pulse for flower anthems. The images are drawn as textured quads, so they still work inside the Shout-Off and the Shed transforms. Ground per square: soil or deep soil in a checker, wet after a good watering (water 3 or more), scorched under a scarred plant in Fury, moss beside moss, and frost after the Long Frost. Stones and graves are painted objects. The plot frame is a hedge on the open sides and a thin fence on the Neighbours' sides. The Fury crown stays code-drawn (LIC-031). The "Painted plants" setting switches back to the vector plants.
- **UI overhaul (UI thread) merged.** I took their side of every layout conflict. Neighbour names now sit inside their strips, and the toast is at y 70.
- **Merch Stand** uses the template thread's themed panel and pull ceremony, with the look thread's art in `assets/merch/`. I kept it apart from the UI thread's downscaled `assets/ui/`. Grimgor gets 4 rummage lines, the Legend line "I didn't hoard it. It hoarded me.", and existing sounds for each rarity.
- **Neighbour trade (Nero 14:49: "allow Neighbor trade: it can be fun to do locally via smartphone").** The calls:
  - The Shed has an "Over the fence" screen. Giving a seed removes it from your pouch and shows an 8-character code (XXXX-XXXX) to read out or paste into a chat. Your friend types it and gets the seed for their year.
  - Everything works offline: no server, no account, $0.
  - The code packs the species (hybrids included), a random nonce and a 12-bit check that catches one-letter typos. Input is forgiving about case, dashes, O for 0, and I or L for 1.
  - The check is not security: it's a single-player game, so a forged code only cheats yourself.
  - Each code works once per garden, and your own codes are refused.
  - A gift clears today's undo history, so a seed can't be given and then taken back.
  - Trading works only during a year. It is not a gesture and doesn't count as a touch.
  - QR codes are left for later (JJ scope).

## Shed minigames 4 to 6: Thorn Toss, Crowd Surf, Glass Scream

Built 7 Dec 2026 by the minigames thread, from `minigames-spec.md` v3 (Nero 14:52 to 14:53: six
simple minigames, played with a living plant from your garden, gameplay varies with the plant,
pays pull currency for cosmetic skins). Games 1 to 3 (Thorn Duel, Rehearsal, Headbang) are the
build thread's. Fold this into DECISIONS.md when merging.

### Contract (agreed with the build thread, 14:55)

- Files: `scripts/minigames/<id>.gd`, one Control each. Ids: `thorn_toss`, `crowd_surf`, `glass_scream`.
- Host: `var mg = load("res://scripts/minigames/%s.gd" % id).new(); add_child(mg); mg.setup(main, plant)`.
  `plant` is the garden cell Dictionary. `mg.finished(result)` gives
  `{game, grade (-1..2), grade_name, mulch, score, quit}`. The host adds `result.mulch` to the
  "mulch" resource, saves and frees the node. Quitting (Esc or the Shed chip) pays 0.
- A minigame never touches the garden: it only reads the plant.
- `mini_kit.gd`: shared static knobs (type_of, lives, scar_bonus, is_wild, pay, grade_from_ratio,
  grade_name, form_title, result, plant_seed). Names are stable; the build thread uses them too.
- `mini_base.gd`: shared screen (header, HUD chips, intro and end card, fx, input). Optional for 1 to 3.

### Calls made (Claude's, provisional; Nero was away)

- **Same knobs everywhere.** Type sets style, stage sets lives (seedling 1, adult 2, final 3,
  wild 3), scars widen timing by 15 ms each (max 2), wild adds one twist. Grades use the
  Shout-Off thresholds (0.85 / 0.6 / 0.3) and pay 6 / 4 / 2 / 1 Mulch.
- **Thorn Toss:** 24 cans in three waves of 8 (the second and third have a sliding lower shelf).
  Ammo per type keeps types fair: Pit 70 small thorns (hold to spray), Epic 20 lobs that hop on to
  the next can, Grim 14 piercing bolts, Doom 7 boulder-thorns that knock a whole shelf. "Scars widen
  timing" becomes +6 px on each can per scar, the aiming version of it. Grimgor's mother's teapot
  hangs between the shelves in waves 2 and 3: hitting it costs a life (that's what lives mean here).
  A short dotted preview (a third of a second of flight) helps aim. Wild: thorns ricochet once.
- **Crowd Surf:** the crowd is laid out from the plant (same plant, same course, no dice), with
  gaps sized to that type's hop so every gap can be cleared. Points: 1 per new crowd reached, +1 for
  a last-moment jump off the edge of the hands (scars widen that window). This replaced a
  "bounce as you land" bonus, which the bot showed was often impossible to take. A drop costs a
  life and puts you back on the next crowd. Wild: the bouncer catches one drop.
- **Glass Scream:** five jars, each with its own zone height. The zone is a time window (Doom 170 ms,
  Epic and Grim 120, Pit 100, plus scars) times the meter speed, so Doom is slow and wide, Pit is
  fast. Grim's zone drifts. A release outside the zone or screaming past the top costs a life; taps
  under 8% pitch are ignored. Wild: the next jar shatters too, for the same points plus 1.
- **Real-time clock**, not the Shout-Off audio clock: none of these three follow a song, so
  latency calibration doesn't apply.
- **Chrome** follows the UI overhaul thread's conventions (Grave Velvet header, chips, Shed chip
  top right, thorn panel end card with the Blood Oath drop shadow) drawn in code, so it works
  before the theme lands.
- **Sound** reuses existing samples only (chord, hit_<type>, crack, crowd, riff, slam, growl).

### Tests

- `godot --headless --path . -s tests/minigames_test.gd`: kit knobs, and bots playing every game
  with every type (all reach PERFECT or LOUD, no gap is impossible, lives and twists work).
- `xvfb-run godot --path . -s tests/minigames_shot.gd -- out=/tmp`: intro, play and end screens of
  all three inside the real main scene.

Tune after playtest: ammo counts, course gaps, zone widths.

## v0.8 polish pass (7 Dec, 16:00 to 16:20 UTC; Nero: "do as much as possible" before 19:00 Rome)

- **Bugs fixed:**
  - The Shout-Off buttons covered the rival's opening line. They now sit at the top right.
  - Plant names in the Shout-Off hung over the pennants. They now sit on name plates.
  - Shouted words covered faces. They now fly between the two singers.
  - Toasts covered Sister Vex's strip and the overlays. They now appear at the foot of the dispatch panel and are hidden while the Herbarium, Inspect, the year's end, the Perfect Plant, the Armoury or the Shed is open.
  - In the Armoury, the hint line sat under the new taller tabs.
  - The stage cached its own sound players in the main game's list. After the stage was freed, this crashed (reported by the minigames thread). The stage now keeps its own players.
- **Balance (sim, 600 years, careful bot, Assist on):** Grimgor's lift went from [1,0,0] to [1,-1,0]. The Shout-Off with Assist is now about 49% against Grimgor (was 33%) and 51% against Vex. A player who times their verses scores above that. The year win rate is unchanged at about 51 to 55%. Headbang now climbs 25% (was 35%), because Grim at 270 bpm was brutal for a seedling with one life.
- **More Shout-Off content:**
  - 14 shouts per type (was 8).
  - More intros and lines for Grimgor and Vex.
  - Hoarse, super heavy and verdict lines.
  - New "verse won" and "forfeit" lines.
  - A rival taunt before verses 2 and 3.
  - Three variants per judge for each tier, picked from the year code. Everything is original and teen-rated, in the lore thread's canon (Marrow Country, Horn Tithe, Cold Vigil, Gardening Inquiry, greenhorn).
- **Tutorial clarity:**
  - "3/7" is explained as still nights so far and nights needed.
  - The Shed step names Games and the Armoury.
  - The last step says what the Shout-Off is and what makes a plant loud.
  - New one-time tips from Vex: Fury (the red crown), seeds from evolution and the Armoury, thirst (the blue dots), and Games.
- **Juice:**
  - Painted soil under the Shout-Off stage, the Shed minigames and the Neighbours' strips.
  - The title's hero sheet cycles through every species, 7 seconds each with a crossfade. It runs on play time, not the real clock.
  - A lineup of your grandest known form of each plant rocks on the title soil.
  - At the verdict your singers take a bow, and a Shout-Off win rains pastel petals.
  - T opens the Shed from the title and the year's end, with last year's survivors.
- **Music:** the music thread has no finished tracks yet (Suno sign-in pending), so the build still uses the code-synth sound.

## v0.9 (7 Dec, 16:20-17:55 UTC; Nero away, "do as much as possible")

- **Bug sweep** (a read-only review of v0.8, then fixes): Listen no longer throws errors on hover; Undo can't reach back across a night or after the Frost (it duplicated years and Mulch); every saved setting now reloads (tips seen, First Week done, Gentle, big text, trade codes were being dropped); keys no longer leak through the Shed, Armoury, Herbarium and the year's end; buttons don't re-press on Enter or Space; Esc on a Shed game's end card keeps the Mulch you earned; the Shed won't open during a Ghost Year; overlays close when the Shout-Off starts; a Ghost Year you take over pays nothing at its end; a traded seed survives Undo.
- **Painted flowers were never drawn.** models.json keeps them flat under `models.flowers` ("riot_poppy_BL"), and the lookup missed them, so flowers fell back to the code drawings. Fixed: the five flowers now show their painted models in the garden, Shout-Off and Shed.
- **Grimgor's Back-Room Wardrobe** (minigames-spec v3 "Skins"): the second Merch Stand banner, 11 skins (5 common, 3 rare, 2 epic, 1 legend), same rules as the pennants (printed odds, no pity, 5 Mulch or 1 Lumen, Take directly, all open with the greenhouse). Claude's calls:
  - Drawn in code over the painted models, not new images. Chrome Thistle, Bone Daisy and Pastel Corpse Paint are palette swaps made from the model once and kept; the rest are pieces drawn on top.
  - Torso pieces anchor from the feet by growth stage, because final forms carry a tall aura above the head.
  - Species-only skins (Chrome Thistle, Bone Daisy, Spotlight Rose, Flaming Fern) say so and are greyed on other species.
  - The picker is W (play, title, year's end) or the Shed's WARDROBE button. Hover tries any skin on, owned or not; only owned skins can be worn. One choice per species, saved.
  - Your plants only: Neighbours' plants (Shout-Off rival side, fence strips) and Herbarium silhouettes never wear skins. A test checks skins never change a run.
  - Gods' Favourite: while it sings at the Shout-Off, the crowd chants its name ("ROSE! ROSE! ROSE!") above the stage. Looks only.

## v0.9.2 (7 Dec, 16:40-17:30 UTC): Nero's three picks, and the field made readable

Nero (16:39): "Plants wither often, and I don't know the payoff of each while they are on the field... the more your garden grows, the less 3 actions seem enough... invent plant synergies." The sim agreed: thirst was 85% of deaths (3.5 of 4.2 graves a year), crosses happened ~0.01 a year, anthems reached 12% of plant-nights.

- **Cistern and furrows** (Nero's pick 1). A shared Cistern (max 8, starts 2) fills each night with rain: spring 2, summer 0, autumn 1, winter 1 (Oath: summer still 0). D toggles dig mode (also the Cistern chip in the top bar): digging or filling a furrow on empty soil is free, not a gesture and not a touch. Each night, after the Struggle and before thirst, furrows pour in reading order 1 water to each plant beside them that isn't full, while the Cistern lasts. Claude's calls: the numbers above; furrows take a square, so they compete with planting space and stones.
- **Rewarding destruction** (Nero 16:45, folded in): every grave drains 2 water into the Cistern.
- **Grown plants need you less** (Nero's pick 2): adults drink 1 less; final and wild forms drink nothing beside a furrow. 3 gestures stay.
- **Bands** (Nero's pick 3): touching plants that share a type band together, drawn as a chain link on their shared border: Pit +1 power, Doom drinks 1 less, Grim +1 stillness each untouched night, Epic: a bandmate with 3+ water gives 1 to a bandmate under 2. Flowers never band.
- **Clarity, no decision needed:** each plant shows its payoff (ADULT IN n, FINAL IN n, FINAL n+SCAR, NEEDS A SCAR, GROWS TONIGHT, FINAL FORM) and tonight's risk (WILTS TONIGHT, DIES TONIGHT), computed by playing the night on a copy, so it is exact. After each night, what helped or hurt whom rises off the plants (furrow water, anthems, bands, type edge, spite, venom, bloodthirst, martyr, graves into the Cistern). The plant card adds band, furrow, what it drinks tonight and the risk.
- **Balance (300 sim years, greedy bot that digs one furrow per commission plant):** commission 50% -> 58%, graves 4.2 -> 1.1 a year, thirst deaths 3.5 -> 0.6. The Shout-Off got too easy (86%) because survivors keep water (+1 power), so rival lifts went to Grimgor [2,1,1], Vex [2,1,2]: 48% / 56% with Assist.
- **Full art to feel the achievement** (Nero 16:46, picked "Both"): (1) the first time you reach a form, the evolution show crossfades into that species' full painted sheet and holds until you click or press Space; repeat evolutions stay quick cut-ins, Ghost Years never hold. (2) Before the end card, "The Year's Gallery" puts up to 5 survivors on the stage at full size, grandest first (final, then scars, wild counts high), under the full painted sheet of the best one; click or Space for the verdict. Both reuse the v3 sheets and painted models already in the game: no new images, so nothing went to the art desk.
- **Second review fixes:** Esc or K closes the Armoury; its hover resets per tab (an out-of-bounds crash); trade codes refuse hybrids that can't grow (flowers, self-crosses, wrong order); no "CRACKED" banner after quitting a game; T can't reopen the Shed mid-game from the title; Glass Scream's wild bonus now counts in the shown score.

## v0.9.3 and v0.9.4 (7 Dec, 17:00-17:45 UTC): the test campaign, the code review, the look pass

Nero (16:57): "Test as many things as possible on Contrary Garden." Three read-only testers ran in parallel (rules, balance and saves; every screen and key; the six minigames and the web build), and a separate thread reviewed the code. v0.9.3 is the fixes only. v0.9.4 is v0.9.3 plus that thread's look pass. Both are in the builds folder; v0.9.4 is the final one, v0.9.3 the fallback.

- **Four furrows at most** (Claude's call). Furrows were free and unlimited, so a ring of them fed a whole garden for nothing and the Cistern stopped being a choice. Now four at a time; the Cistern chip counts them ("D: furrows 2/4") and a fifth is refused with a line that says to fill one in first. Digging is still free and still not a gesture.
- **A furrow does not hem moss in.** The moss wild form asks for a plant with no open soil around it; furrows counted as closed, so one ditch gave the form away.
- **Undo covers furrows.** Digging now takes a snapshot first, so Undo puts the soil back.
- **Shout-Off lifts by line-up size** (Claude's call). The v0.9.2 lifts (Grimgor +2/+1/+1, Vex +2/+1/+2) are right for a full line-up of three, but a garden that reaches the Frost with one or two singers was beaten twice: fewer voices and the heavy lifts. Thin line-ups now face the v0.8 lifts (Grimgor +1/-1/0, Vex 0/0/0). 300 sim years on the final build, Assist on: Normal 67% vs Grimgor and 70% vs Vex (Master Caretaker 45% of years, Greenhorn 18%); Oath of Hurt on Hard 20% and 17% (was 10% and 13%). Commission 58% (Oath 55%), graves 1.1 a year (Oath 2.8), thirst deaths 0.6.
- **Thorn Duel: a stagger counts as a counter.** A wild plant's attacks stagger, and a press in time with a staggered attack was scored as a miss, so a wild plant could never reach PERFECT. It now scores 2, like a counter.
- **A minigame pays once.** Two inputs in the same frame on the end card counted the result twice (double Mulch). The result signal now goes out once; the Shed also refuses a second payout.
- **Small fixes from the testers:** Esc closes the Merch Stand; payoff and risk labels shrink to fit their square instead of running into the next one; Inspect and Help no longer stack; Esc in the trade-code box leaves the box and the Shed in one press; T, K and W wait until the night's show is over.
- **Kit:** the web build keeps the Lumens stub wallet in user:// (the template thread's fix, copied into this game's addons/jj_kit), so Lumens no longer refill on reload.
- **Code review fixes merged** (thread "Code review Contrary Garden", commit 82fb7d7): the night preview and the red telegraph bolts now run the Neighbours' moves first on a copy (about 2% of telegraphed fights were wrong); the Frost recounts bands and anthems after burying seedlings; Shout-Off matching scores each pairing once (1.9 s down to 44 ms on a full garden); save loading guards types, re-adds a missing starter for old saves and writes through a temp file; dig mode resets on a new year; replay resets in Thorn Toss.
- **Look pass merged** (same thread, commits 05e2368 and 8775848, all drawn in code, no images, looks only, skipped or calmed when Reduce motion is on): a seasonal backdrop (sky, sun or horned moon, the Marrow Country ridge, petals, fireflies, leaves, snow, dusk and Frost variants); field particles (water drops on Baptise, petals on Sever and for a fight's loser, dust on Raise Stone, a wisp from each grave whose water flies to the Cistern chip, notes from anthem flowers, a soft shadow under each plant); the Year's Gallery as a lit stage; Shout-Off sound waves, grade bursts, spotlights and verdict confetti; minigame hit sparks and end-card confetti.
- **Checks on the final build (v0.9.4, commit c246513):** all eleven test scripts pass; the field, backdrop, gallery, stage and juice screenshot scripts run with no script errors; the web build boots in Chromium, starts a year, takes a gesture, a night and dig mode with no console errors.
- **Looked at on screen after the build (17:45 UTC):** the hit and miss effects in Thorn Duel, Rehearsal and Headbang (ring, sparks and glints on a hit; a red edge and dust on a miss; a leaf on a CRACKED end card) and the Shout-Off effects with Reduce motion on (fewer pieces, nothing travels, they only fade). All fine. The web build also ran those three games with no console errors.
- **Known and left** (logged by the review, not fixed today): the Riot Poppy anthem's Fury still counts toward Shout-Off Volume; a Requiem Orchid touched on day 40 still wards at the Frost; an empty unlocked list would crash the commission pick (cannot happen with the starter set); a thorn's hit index carries between Thorn Toss waves; the Merch Stand's banner tabs clip long titles and say "1 Lumens" (shared kit, template thread); crosses are still rare (about one in fifty years for the bot) and Pit bands are the rarest band; tests write to the real save unless XDG_DATA_HOME is set.

## v0.9.5 (7 Dec, 17:49-17:55 UTC): the bugs left on v0.9.4

Nero (17:48): "Multithread as much as you can!" The coordinator asked for the bugs left on v0.9.4, worst first.

- **Riot Poppy Fury no longer counts at the Shout-Off.** Volume is power without Fury; the Fury a Riot Poppy lends was still counted. One line in showdown.gd.
- **A Requiem Orchid disturbed on the last day wards nothing.** The night cleared the "touched" marks before the Frost looked at them, so an Orchid touched on day 40 still sang. The night now remembers who was disturbed, and the Frost keeps those flowers silent while it decides who is warded. (The Shout-Off afterwards counts anthems as before.)
- **Thorn Toss:** a thorn still in the air when the next wave comes up can hit the new cans (its list of cans already hit is cleared with the wave).
- **Crosses** (Claude's call): the rule is not chance. A singing flower with two different adult plants beside it seeds a hybrid, once a season. The test bot scores about one cross in fifty years because it never plants for it, so the number measured the bot. The real gap was that the field never said when a cross was coming: a flower that will seed a hybrid tonight now reads **CROSS** in mint instead of "anthem". Not done: making crosses easier, or teaching the bot to plant for them so the sim can measure it.
- **Tests:** new tests/fixes_test.gd (9 checks on the three rule fixes and the CROSS preview). All 12 scripts pass.

## Crosses: reach 2 steps, once a year (7 Dec 2026, 18:47 UTC)

- **Nero's pick** (decision card, "Reach 2 steps, once a year"): a blooming flower left alone breeds two different adult plants **within 2 steps** of it (the 12 squares a 2-step walk reaches: the 4 beside it, the 4 diagonals, and 2 squares straight along each row and column) into one hybrid seed, **once a year** per flower. Before: the 4 squares beside it, once a season.
- **Why** (measured, 300 sim years x 5 seeds, both bots): the old rule gave one cross every 17 years (greedy bot) to 63 (careful), clumped into 1 year in 60 to 250. The new rule gives one every 5.2 to 5.4 years, one per year that has any, with win rate and graves unchanged. The bot never plans for crosses, so a player reading the CROSS label should land inside the 3 to 5 year goal. Full table: notes/crosses-sim.md.
- **Measured and not taken:** bud flowers crossing (adds nothing: a bud cross uses up the flower's turn), a Pit band truce (Pit bands are rare because the thistle is the only Pit plant; two thistles mostly tie), two crosses a season, the full 5x5 square (one every 2.7 years). "A touch blocks only that day" is already the rule.
- **Code:** garden.gd cross_reach 2, cross_diamond true, cross_yearly true (the other switches stay off); Herbarium, flower page and How to Play say "within 2 steps, once a year". tests/sim.gd defaults follow the game (reach=1 yearly=0 diamond=0 measures the old rule). fixes_test: 4 new checks. All 12 scripts pass.

## v0.10: the Card Run, now the main mode (8 Dec 2026)

- **Nero** (8 Dec, 10:34 UTC, patch plan step 1 approved 10:35): casual players won't learn the classic puzzle. Make a roguelike mode the main mode: each touch offers one of three random cards (sow, baptise, ...), base cards to start, new ones unlocked at the end of each day (3 touches); most cards are played on garden tiles; active and passive cards; Sow carries its own seed with a picture of the small plant; water-reserve tiles placed with cards; an optimal-placement nudge with a toggle to turn it off; simpler rules, with card choice and deck building as the real deal. Steps 2-5 (hard mode, band week, wardrobe and peaceful garden, friends) are not in this build.
- **Built** (scripts/cards/card_rules.gd for the rules, scripts/cards/card_screen.gd for the screen; the title's primary button is now "Play the Card Run"; the classic year is unchanged behind "Classic year (the puzzle)"):
  - A touch: see 3 cards from your deck, play one (click it, then a square), or Pass. The whole hand goes to the discard; the deck reshuffles when the draw pile is empty. A day is 3 touches; the night comes only when you play the third card (no timers).
  - Simpler rules (Claude's call): no stillness, ripples, Struggle or seasons. Plants drink each night; a plant that had enough water grows 1; a dry plant wilts, and 2 wilts in a row kill it (a grave). Seedling, grown (A form beside a well, B otherwise: looks only), grand form. Max water 3.
  - **Fans:** every grown, healthy plant earns its power in Fans each night (power = species base + 2 grown / 5 grand + scars + bands + anthems + perk). So a rich garden that survives every day pays, which answers "keeping more plants alive isn't rewarded" for this mode.
  - **Gigs:** a week is 5 days, ending in the Garden Band's gig (Sister Vex's chapel steps, Grimgor's back bar, the Marrow Country festival). Earn 30 / 180 / 450 Fans that week to hold the stage; miss and the run ends. Hold all three to headline. This is the slot step 3 (band week, Suno song, tap beats) will fill.
  - **Cards (starter deck of 12):** Sow Daisy x2, Sow Fern x2, Sow Thistle x2, Sow Amp Lily, Baptise x3 (+2 here, +1 around), Dig a Well (a water-reserve tile: plants beside it are filled every night), Shovel (clear a grave, which feeds the plants beside it, or pull up a plant). Offered after nights: Sow for all 11 species, Downpour, Bone Meal (+2 growth), Mosh (a scar, +1 power), Encore! (a free touch). Rarity weights 6 / 4 / 2.
  - **Passives** (picked after each gig held, one each): Drip Line, Thick Roots, Mosh Pit, Roadie (4 cards a touch), Fan Club, Compost Heap, Rain Dance, Grow Lamp, Second Wind.
  - **Species perks** (one line each, on the Sow card): daisy grows fast; fern drinks nothing once grown; thistle hits hard; rose +2 power at 2+ water; moss never drinks, +1 per plant beside it; nightshade +2 alone. Flowers never earn Fans; in bloom they lift the plants beside them (Amp Lily +1 power, Riot Poppy +2 power but +1 thirst, Hush Tulip -1 thirst, Ballad Iris +1 growth, Requiem Orchid: they never die).
  - **Bands:** a grown plant gets +1 power for each grown plant of the same metal type beside it (Mosh Pit: +2). A type-coloured stud sits on the shared border.
  - **The nudge:** with Hints on (default; H or the button; saved), picking a card rings the best squares in gold, "BEST". It plays the card on a copy for every legal square, runs tonight on the copy, and values Fans tonight, what the plants will be worth grown (bands, anthems, perks), water safety, wilts and graves. If more than 8 squares tie, it shows none. Hovering a square with a Sow card says how many Fans that plant would earn there once grown.
  - Sow cards show the seedling and the grown form side by side, plus the metal type. Other cards have code-drawn icons. No new images, no new licences.
  - End of a run: +1 Mulch per gig held, +2 for headlining (spent at the Merch Stand, as before). Best run, runs and headlines are saved (cards_best, cards_runs, cards_wins).
- **Balance** (tests/card_sim.gd, targets tuned on it): greedy bot (best card and square every touch) wins 98% of 40 runs; mixed bot (greedy 65%, random 35%) 62% of 80; random bot 0% of 300 (it fails week 1). Human numbers are unknown until a playtest; the targets are one line (WEEK_TARGET).
- **Tests:** tests/card_test.gd (33 checks: deck and hand, sowing, wells, night, growth, Fans, bands, anthems, wilts and deaths, Requiem ward, Shovel, Encore, passives, the hint never changing the run, a whole bot run ends and is the same for the same seed, a lost gig ends the run). tests/card_shot.gd makes screenshots. All 13 test scripts pass.
- **Not done here:** no web or Windows build made (the build thread cuts builds); played by bots and screenshot scripts, not by a person; the manual does not cover the Card Run yet.

### v0.10 follow-ups (8 Dec 2026, 10:54-11:30 UTC)

- **Nero 10:54:** "Do plants feel different when sown? ... make them as distinct as possible." Each plant now has a role that changes where you sow it: Daisy, the Sacrifice (grows up after one night; when it dies each plant beside it takes a scar); Fern, the Slow Burn (slow, drinks nothing once grown, +1 power for every night grown, up to +5); Thistle, the Bruiser (base 4, plants beside it drink 1 more); Rose, the Diva (drinks 2, +2 power at 2+ water, takes a scar when a plant beside it dies); Moss, the Floor (never drinks, +1 per plant beside it, the only seed that sows on a grave); Nightshade, the Loner (+3 alone, drains 1 water a night from each plant beside it).
- **Nero 10:55** asked about bands. **Typed bands** (from his classic pick "Bands of the same type"): every bandmate +1 power; Pit +1 more each; Doom drinks 1 less; Grim grows 1 extra a night. **Nero 10:56 "Epic is a bit weak":** Epic is the choir: each Epic plant counts every Epic plant in its whole linked chain as a bandmate, and Epic bandmates share water (a dry one drinks from a wet one before it wilts).
- **Targets retuned** to 60 / 180→330 / 450→800 Fans: mixed bot wins 52% and 62% over two 40-run seeds, random bot 0% of 300.
- **The card picker (Nero 11:06):** a touch and an offer now open on one card at full size in the centre (upright, as big as the screen allows, so a phone in portrait gets a tall card), with the other cards peeking at the sides. Swipe (drag past 60 px), the arrows or Left/Right turn it; Select (Enter) takes it; then the garden shows with the hint rings to place it. "See the garden" (G) looks at the garden and comes back. Cards are full-art: the picture fills the card, the name sits on a dark strip on top and the rules on a dark band at the bottom, over the picture.
- **Art slots** for the art desk's paintings, used as soon as the files exist (code-drawn fallbacks until then): res://assets/card_run/cards/<card id>.png (2:3), models/<species>_<S|B|BF|BL>.png, small/<species>_<stage>.png (garden), rare/<species>_<stage>_rare.png (loader only; rares are for the Wardrobe step). The Card Run draws only the B line (no A form beside wells).
- **Nero 11:19:** Sow cards always show the base version (the seedling you sow), never the grown one; the big card shows the seedling large.
- **Not done:** the garden screen itself is still laid out for a landscape screen (the picker adapts to portrait, the garden does not); nobody has played it by hand; no build.
- **Nero 11:37:** "make effects more easy to read to the casual player". Every card now has a gold one-line headline in plain words ("Water: +2 here, +1 on each side", "Grows in 1 night. Dies for its friends."), a 3 x 3 diagram of the squares it changes (blue drops, green growth, gold Fans, red thirst or theft), and plain detail text using one vocabulary: drops, nights, Fans a night, touching. While a picked card hovers over a legal square, the garden labels every square it would change ("+2 drops", "+1 grow", "+1 Fan", WELL, SOWN, CLEARED), computed by playing the card on a copy.
- **Nero 11:39:** "You need music notes to show plants are singing". Every plant earning Fans (and every flower in bloom) lets code-drawn notes rise in its metal type's colour; at night each earning plant sends up a burst of notes with its +Fans. Reduce motion shows one still note.
- **Android:** an Android preset (arm64, signed with a new Jam Jars release keystore kept in /mnt/project-files/jamjars/android/, passed by environment variables, never in the repo), project icon set to the daisy grand form, ETC2/ASTC import on. Landscape only.

## v0.10.2 — after Nero played the 0.10.1 APK on his phone (8 Dec 2026, 12:09-12:11 UTC)
Nero: "The game works! Thistle (double drinker) is broken with wells. Wells are completely busted. Upgrading them makes the game a breeze. When the garden is full, some cards are useless. The shovel must be weak." / "Evolution wasn't shown as an animation and with full arts. Interface was extremely hard to touch: make select touching the card and swipe reading the others. Maybe use portrait instead of landscape." / "For the entire game" / "On mobile".
- Wells are tanks (Claude's call): a new well holds 4 drops (max 6, 9 with Drip Line), +1 every night. At night a plant short of a drink takes the missing drops from the wells in reach, thirstiest first; nothing else. Water cards played on a well fill it. A well can go on soil or a grave. Thistles beside a well now empty it fast instead of drinking for free.
- Shovel (read "must be weak" as "is weak"): pulling up a GROWN plant harvests it for 2 nights of its Fans at once; a seedling just comes out; a cleared grave gives the 4 plants touching it +1 growth AND +1 drop.
- Full garden: every Sow card can also graft onto a plant of its own species (+1 night of growth, +1 drop), so it never dies in hand; Dig a Well also takes graves.
- Gig targets 60/330/800 -> 60/280/650 after the well nerf (mixed bot fell to 25% at the old targets).
- Touch: in the picker, a tap on the big card selects it; a swipe anywhere turns to the next card. On a phone a square is played with two taps: the first shows what the card does there, the second plays.
- Evolution show: the first time each species reaches a form in a run, the night ends on a full-screen reveal (old form trembles, flash, the new form bursts in over its painted sheet, name and Fans a night). Tap to finish / go on. Max 3 a night; repeats get the "grows!" pop only.
- Portrait on phones: the title and the Card Run have portrait layouts (canvas 720 wide). Android starts in portrait. Screens without a portrait layout yet (classic year, Shed, minigames, Shout-Off, shops) turn the phone to landscape while open, and back on leaving. On PC nothing changes (run with `-- --portrait` to test the phone layout).
- v0.10.3: the CLASSIC YEAR play screen has a portrait layout too (main._layout_play): plot 6 x 98 px under a two-row top bar (day track; Cistern left, Shed icons right), Neighbour strips kept north and east, one slot under the garden that shows the plant card or the fence letter (the letter wins at Dusk and with Sow; a "Card / Letter" chip flips it), gesture plates in one row of six, Gestures today / Abstain / Bring the Night in a second row. The evolution show and Abstain splash are centred for portrait. Herbarium, Shed, shops and the Shout-Off still turn the phone sideways.
- v0.10.4: the SHOUT-OFF has a portrait layout (rival sings at the top, you below, the lane under you; line-up in rows of theirs | yours; tap anywhere to sing). Field Manual, Settings and the full-model Inspect fit the phone width. Still sideways: Herbarium, the Shed and its six games, Merch Stand, Armoury, Wardrobe, the year's end and Gallery.

## v0.10.5 (8 Dec): portrait Shed, minigames, herbarium, year's end, gallery
- The Shed hub, its plant picker and the seed trade have a portrait layout (2-wide game cards, 5-wide plant cards, give/take stacked).
- The six minigames keep their 1280x720 stage, shown at full phone width in the middle; above it a big caption with the state (tap to start, grade and Mulch at the end), under it a thumb pad (HIGH/LOW for Thorn Duel) and a Leave button. Tapping the stage still works, so Thorn Toss aims where you tap. Claude's call: rebuilding six action games for a tall screen would change how they play; the frame keeps the games exact.
- Herbarium, year's end and the Year's Gallery are portrait (the gallery shows its middle 1180 px; all five survivors fit).

## v0.10.6 (8 Dec): the whole game stands upright on phones
- Armoury, Grimgor's Back-Room Wardrobe, the Merch Stand and the Perfect Plant have portrait layouts, so main._want_portrait() is now simply "on a phone" (PC stays landscape; `-- --portrait` tests it).
- Merch Stand: the shared kit panel (jj_gacha_panel.gd) gained `portrait` + set_portrait(): rail across the top, stage in the middle, the Fence below in 6 columns; the pull ceremony follows the stage. Same file copied to kit/ so the template stays in step (the game's jj_lumens_stub web fix is not in kit/ yet, so don't run sync_kit.py over the game).
- Phones have no hover: a tap on an Armoury crate buys it, a tap on a Wardrobe skin tries it on and wears it if it's yours.

## v0.11.0 (8 Dec): The Quiet Plot (Nero 13:16-13:24)
- New mode on the title, beside the Card Run: a slow real-time garden. Rules in scripts/quiet/quiet_rules.gd, screen quiet_screen.gd. Growth points: 1 a minute at full speed, adult at 12, final at 60; dry (no pond within one step, no rain, no watering) = half speed. Plants keep growing while you're away; nothing dies, wilts or is lost (long absences tick in coarser steps).
- Plant bands (2+ grown, same type, touching) repaint the ground: Pit gravel (+25% to neighbours), Doom moss (holds water), Grim fog (weather marks twice as often), Epic stage (double song pay; an Epic band shares water). Bands +50% growth.
- Songs while the screen is open, every 22-48 s: band (likelier) or solo; pay 1-6 Mulch. Weather turns every 4-7 min while open: rain waters all; frost/blood moon may leave a cosmetic look; thunder/blood moon may turn a final form wild (W).
- Breeding: a blooming flower touching two different grown plants seeds their hybrid every ~3 hours (max 5 of one kind in the pouch). Plain seeds are free and endless.
- Extensions 4x4 -> 5x5 -> 6x6 -> 6x7 -> 7x8 for 20/60/150/300 Mulch; one more pond each.
- Requests over the fence (Hay Day order board / Stardew help-wanted, without timers): up to 3 wait, a new one every 6 min of real time while fewer wait, never expire, "Set aside" is free.
- FLOWER BANDS (Nero 13:21-13:23): blooming flowers touching in a pattern = shape (duo; line/corner; line/square/bent) + how many of each flower = 295 bands. First time: they slide together, flash, full-screen band card (code-drawn from the painted models for now), then the joined small version (shared stage + name plate) stays on the plot. Band Book lists all 295; one hint opens per Merch Stand pull and per achievement (14 plain milestones, no dates or streaks).
- Dev tools (Nero 13:24): Dev button / F9 in the Quiet Plot: skip 10 min, 1 h, 6 h, 1 day, 1 week; next weather; sing now; +50 Mulch; new request; reset plot.
- Left out on purpose (studio rule): timed shop restocks, events you can miss, paid speed-ups, friend-gated expansion permits, crops that die at season's end, energy.
- Title: the Shed now has a button (it only had the T key).
- Kit: jj_gacha_panel tween lambdas hold weak refs (the monkey test caught "Lambda capture freed" when leaving mid-ceremony).
- Tests: tests/quiet_test.gd (rules), tests/quiet_sim.gd (two weeks of a casual bot), tests/monkey_test.gd (random input on 13 screens, both orientations).
- v0.11.1 (Nero 15:38): all 11 species are free seeds in the Quiet Plot from the start (it had followed the classic year's unlocks: 4 starters, only 2 of the 5 flowers).

## v0.11.2 (8 Dec): touch-first Quiet Plot, zoom, delayed evolutions, Perform (Nero 15:47-15:51)
- No tool row and no button list (Nero 15:51 "controls should appear when you touch things"): tapping a square opens a ring of big round actions beside it. Soil: Sow (the last seed), Seeds (a picker of big cards with the seedling drawn), Pond. A plant: Water, Perform, Band show (if it's in a band), Lift (tap twice). A pond: Fill in. A faint square past the fence: Extend. The card under the plot (beside it on PC) says what you touched. Fence / Band Book / More are round buttons in the header; More holds the Merch Stand, Achievements, How it works, Dev tools and Back.
- Zoom (Nero "crucial"): pinch, mouse wheel, trackpad pinch, round + / − / fit buttons, +/- /0 keys; drag pans when zoomed (a drag never counts as a tap). The plot is clipped to its frame.
- Delayed evolutions (Nero): time away and dev skips run with `hold` on: a plant that reaches a new stage is marked `wait` and does not change. Back on the plot, waiting plants twinkle and change one at a time (first after 1.5 s, then every 2-5 s; 1-2.5 s when there are many), each with a column of light, sparks and a pop. A seedling that went past adult and final while away plays both, a few seconds apart. The wait is saved, so closing the game early loses nothing.
- Perform (Nero): full-screen stage: the plant's painting as a gig poster on the back wall (stage/stage_<type>.png replaces the code-drawn stage when the art desk delivers it), lamps and sweeping light cones, the plant big and moving to its type's tempo (Pit 168, Epic 140, Grim 96, Doom 62 bpm), particles by type (sparks, confetti, ash, smoke), notes, a horned crowd throwing horns, a shouted line every 4 beats. Bands and merged flower bands play as one act (a merged flower band is selected and performed as one multi-tile plant). Song: assets/quiet/songs/<solo_species|band_type|fband_flower>.(ogg|mp3|wav), else the type's demo riff; list for Nero in design/suno-songs.md (20 songs). Stop / Next act. Pays nothing (it's for looking at them).

## v0.12.0 (8 Dec): market day, merging, garden events, compost (Nero 15:47)
- Market (Nero "grown plants must be sold or combined... a themed plant market"): Sell in a grown plant's ring opens Market Day. Grimgor (likes Pit, Grim), Sister Vex (flowers, hybrids) and Madam Kettlebrand (final and wild forms) each quote, with a line of their own; one who likes the plant pays 20-30% more. Haggle once per trader: a fan adds a fifth, anyone else says no and the offer stays. It is never a gamble, and nothing is bought. Price = stage base (adult 4, flower 5, final 10, wild 16) ×1.5 hybrid, +3 for a weather look, ×(1 + stars), × the species' mood. Moods drift ±9% every 10 minutes (open or away), lean back toward 100%, stay within 60-160%, and drop 5% per sale. A price board with arrows. Claude's call: quotes are fixed and haggling is deterministic so the market stays inside the studio's no-chance rule.
- Merge: two grown plants of one species (same graft) touching become one with a star (max 3). It takes the better form, solo songs pay 1 + stars, it sells for ×(1 + stars), and a square comes free. Stars show under the plant.
- Garden events (Nero "too still"): every 35-80 s while the plot is open, one of these turns up (at most 4): a dead leaf (prune: +3 growth, +1 compost), an Inquiry weed (pull: +1 compost), the Inquiry's crow (shoo: +2 Mulch), a groupie snail (waters its row), fan mail (a Skulled Ones dispatch, +1 Mulch), a ghost after a sale or merge (starts a song), a mosh pit on a Pit band (everyone in it +4 growth). They wait until tapped; none leaves on a timer.
- Compost (deeper gardening): from pruning, weeding and lifting a grown plant (+2), max 30. Feed in a growing plant's ring: 1 compost = 8 growth points.
- Hype: tapping a song's bubble while it plays adds +1 Mulch to that song, up to 3 times.
- 4 new achievements (Market day, Supergroup, Headliner, Encore), so 4 more Band Book hints.

## v0.13.0 (8 Dec): merge ladder, limited seeds, full-art reveal, bands as a buff (Nero 17:16-17:22)
- Full art (Nero "I still don't see the full arts"): the game has 11 painted sheets, one per species with every form on it. The Quiet Plot now shows one full screen the first time a final form or a merge level appears (grown forms just get a toast, so coming back from a long absence doesn't queue a dozen screens), and every plant's ring has Look. Per-level art loads from assets/quiet/tiers/<species>_t3|t4|t5.png when the art desk paints it.
- Merge ladder (Nero "merge and evolve... bigger and bigger... up to PLANT GODS OF DESTRUCTION"): drag a plant onto an identical one (same species, same level), or use Merge in the ring, which picks the nearest twin. Merging starts once a plant is fully grown (Nero 17:32: a final form, or a flower in bloom), so growing comes first: final+final = Titan (1 tile, drawn big, gold ring), Titan+Titan = Colossus (2x2 tiles, embers), Colossus+Colossus = Plant God of Destruction (3x3 tiles, halo, cracks, lightning). Giants need room: a free block of plain soil, no ponds. Dragging a plant onto free soil moves it (up to Titan size). Giants grow the plants around them faster (aura +25% within 1 square, +50% within 2, +100% within 3; only the strongest aura counts) and sell for 30/90/300 Mulch base.
- "Must take years" (Nero 17:18): a Titan must ripen 14 days of growth and a Colossus 365 days of growth before merging again (growth at the plant's own speed, away time counts). A God needs 8 final forms, 4 Titans, 2 Colossi and 9 squares. Achievements: Titan; Plant God of Destruction; Legend Among Gods (a God whose species wears a Legend skin from the Wardrobe).
- Seeds (Nero "limited for non-devs, 3-star pulls that show the bud"): 11 seed packets (3 seeds each) join the Merch Stand's common (3★) tier, and each card shows the seedling's painted model (kit: a pool item can carry an `art` path). Every packet can also be taken directly. Earned by play: a collected request pays 2 seeds (species by request), a sale 1, a lifted seedling returns its seed, fan mail drops 1. A new plot starts with 3 daisy, 3 thistle, 2 fern, 2 amp lily, 2 riot poppy. Unlimited in dev mode (Dev tools: Seeds) or with "Open the greenhouse".
- Bands (Nero 17:17 "make bands not bind them"): flower bands no longer turn into one unit after the ceremony. Members stay separate plants; the band is the buff while they stand together, and Band show performs them as they are.
- The 0.12 star merge (neighbours only) is replaced by the ladder; old stars become Titans on load.
- Licences: CG-021 (merge mechanic), CG-022 (Tamagotchi check), CG-023 (seed packet cards).
- Classic year off the title (Nero 17:27 "Drop the classic year, we keep the roguelite"): Classic year, The First Week and Watch a Ghost Year buttons and the Gentle year switch are hidden; the code stays. Quiet Plot Dev tools: "Classic year: shown/hidden" brings them back (save key dev_classic).

## v0.14.0 (8 Dec): the pruned first Quiet Plot: grow, merge, fuse, sing (Nero 17:35-17:44)
- Scope (Nero's cards 17:35-17:38): market, bands (plant and flower) and the giants' tile aura are behind `R.feat` switches, off; their code and tests stay (Dev tools "Later systems" turns them on). Band and market achievements and requests are hidden while off.
- Quick merge (Nero 17:38, 17:43, 17:44): two plants of the same kind merge at any stage into a fresh bud that carries stage points (seedling 1, grown 2, final 3) plus both carried bonuses: two finals = +6 bud, a +6 bud with a grown plant = +9 bud. Claude's call: past +40 (TITAN_AT) the merge makes a Titan instead (about 8 finals, or 32 seedlings, so time beats seeds). Titans > Colossus > God still by ripe pairs. No Mulch or seeds paid on merges.
- Fusion (Nero 17:30-17:32, fully grown only): a grown plant dragged onto a different grown plant fuses. Two plain kinds make their hybrid (15). Claude's tree above them: 5 second-ring fusions, each from two specific hybrids; 3 third-ring from two specific second-ring; The First Garden from Hymn + Ruin (24 entries). Flowers and giants don't fuse. Fusion Tree book (header book button) with hints that open once a parent is found. Fusion art slot: assets/quiet/fusions/<id>.png (art desk); until then the host species' model with a lilac mark.
- Animations (Nero 17:32): Settings > Evolution animations: every time / once a day per form / first time only (default). Plants shout a line by type when they grow, merge or fuse (scripts/quiet/quiet_stories.gd), at most two bubbles at once.
- Songs (Nero 17:39-17:41, "Everything"): every species stage (s, g, f, t3, t4, t5; flowers s, f, t3-t5) and every fusion has a slot: 85 songs. Reaching the plant unlocks it in the Songbook (More > Songbook, locked ones shown). Sing on a plant shows its model on stage and plays its song, or the nearest song of its kind, or the old solo, or the type riff. Performing has no stat and pays nothing beyond the old Encore achievement. The list in 6 batches: design/suno-songs.md.
- Paths (Nero 17:36: Merger and Collector only): 5 ranks each with titles, from merges/top tier and forms seen/fusions found; the header shows your higher title. Steps can be met out of order.
- Stories (Nero 17:26): 10 Skulled Ones vignettes unlocked by milestones (text now; art slot assets/quiet/stories/<id>.png).
- Friends (Nero 17:36: offline codes only): gift codes reuse the 8-character trade code; a gift is 2 seeds of a kind (or 1 hybrid seed), each code opens once per garden.
- Mulch (Nero 17:36: "by time going on, or tending the garden"): 1 Mulch per 3 hours of plot time, open or away, never capped; 1 per 5 thirsty plants watered; the Card Run, requests and garden events pay as before; Lumens at the Merch Stand.

## v0.14.1 (8 Dec): merge sparkle and evolution clues (Nero 20:11)
- Sparkle (Nero "the more you merge, the more they should be sparky, or show some other looping animations"): a merged bud shows orbiting motes at +2, a pulsing glow at +6, more motes and rising sparks at +14, a halo at +26, gold crackle from +34 (close to a Titan at +40). Colour runs lilac to gold with the bonus. Reduce motion freezes them.
- Clues (Nero "I need clues on how close they are on evolution"): growth bar under each plant (gold, blinking and "ALMOST" past 80%); a second bar toward a Titan (+p of 40) for merged plants; giants show their ripening bar. With a plant selected, every twin pulses gold with what the merge would give ("+18", or "TITAN!"), and every fusion partner pulses lilac with the result's name (or "FUSE: ???" before it is found).
- Fusion art hooks: assets/quiet/fusions/<id>_model.png (plot model) and <id>.png (reveal art); request list for the art desk in project files art-requests/quiet-plot-fusions-and-merges.md.

## v0.14.2 (8 Dec): first painted fusions
- The art desk's P1 fusion models (Dawncurl, Dawnspike, Frondspike) are on the plot and in the fusion reveal, with Dawnspike's full art. Hybrid names now read as the hybrid (e.g. "Dawnspike (final)") instead of the host's form name.
- Nero 20:33 "complete reshaping" per merge tier: the game already loads one separate picture per tier (tiers/<species>_t3|t4|t5.png), placed by its footprint, not by the base plant's outline; the request list says so.

## v0.14.3 (9 Dec 2026): the Seed Packet Rip
- Nero 09:52 "make the gacha look amazing"; picked "Seed Packet Rip" by card (09:53).
- scripts/merch_rip.gd: packet slams (shake, dust, slam), crimp leaks the TRUE rarity colour from frame one (more sparks and a tremble the rarer it is), swipe across (or tap) to tear, strip flies, light column + rarity particles (3★ leaves, 4★ petals, 5★ lightning sparks, legend embers), haul bursts out best last, name + stars + shout. 5★: pyro and a God of Destruction leans in ("NICE PULL." - the Gods are kind metal fans). 10-pull = one Ten-Pack.
- Claude's calls: stars common 3★ / rare 4★ / epic 5★ / legend 5★ (white stars); a tap rips too (no swipe needed); tapping during the burst lands everything at once.
- Kit hook: look.ceremony (a Control script with setup(panel, results, taken) + `done`). Reduce motion and direct takes keep the kit's calm Merch Toss. Copied into kit/.
- Next (Nero 09:54-09:56): weekly featured banners (one 5★ plant in fancy clothes + two 4★, new or reruns) with Unchain time; ended banners feed a Pick a Plant shop for Mulch or Lumens.

## v0.14.4 (9 Dec 2026): featured banners
- Nero 09:54-09:56: time-based banners with featured plants: one 5★ "wonderful plant with fancy clothes" + two 4★ (new plants or reruns of base ones); afterwards they're buyable for Mulch or Lumens.
- Nero 10:07 (card): NEW 4★ species appear only through banners; reruns of base plants give seeds.
- scripts/featured.gd: weekly schedule from Mon 7 Dec 2026 00:00 UTC. Week 0 = Bloodmoon Gala: 5★ Gala Diva (Rose outfit, Wardrobe skin, code-drawn gown/skull pearls/veil until the art desk paints it), 4★ Thistle and Nightshade reruns (6 seeds each), 3★ Gala packets (3 seeds). Rates 72/26/2. The new Pitcher Plant waits on art.
- Kit rules kept: banners never close (after its week the "...if we were evil!" gag shows once, then it stays open forever = the Pick a Plant shelf); every item takeable directly (5★ 150 Mulch or 30 Lumens, 4★ 15 Mulch or 3 Lumens).
- Unchain time (studio rule): Quiet Plot Settings button; opens every banner now (future ones too) and hides all dates.
- Ceremony: items may carry their own "shout".

## v0.14.5 (9 Dec 2026): painted daisy tiers + Frondspike
- Art desk (CG-025): fern_thistle.png (Frondspike full art), daisy_t3/t4/t5 cut-outs (Titan, Colossus, Plant God) and daisy_t5_cg.png. Cut-outs are the plot models (feet bottom centre, scaled to the footprint). The reveal shows tiers/<sp>_t<lv>_cg.png when it exists, with the cut-out standing in front; else the cut-out alone.

## v0.14.6 (9 Dec 2026): the Merch Stand as a gig poster
- Nero 10:15 "evolve this interface"; 10:34 "a concert poster can be tried, and we fall back on the second option (featured hero art) if it's bad". Nero 10:33: the two 4★ are on the same banner as the 5★.
- scripts/merch_poster.gd via kit hook look.screen (kit keeps rules, ceremony, results, odds; rail/stage/fence hidden). Poster per banner: "GRIMGOR'S MERCH STAND PRESENTS", title, HEADLINER (top item, big art, stars), WITH SPECIAL GUESTS (next two 4★+), ALSO ON THE BILL (the rest, small print), footer NO PITY · NO EXPIRY · odds + ODDS button, spotlight line ("ON NOW · week of … · never a deadline"). Swipe or arrows between banners, dots. Ticket stubs PULL ×1 / ×10 (Mulch), smaller Lumens buttons, THE MERCH TABLE = every item with fixed Take prices (Pick a Plant). Big wallet chips and Back; toasts explain how to earn Mulch when short.
- Landscape: poster drawn in a 790 px tall virtual space and scaled.
- Art: daisy_t5_cg.png is now the art desk's painterly v3-style God CG (Nero 10:36: focus/reveal art is v3-style CG, plot keeps cartoon models); the cartoon CG stays as daisy_t5_cg_cartoon.png.

## v0.14.7 (9 Dec 2026): thistle tier ladder
- Art desk: thistle_t3 (rolling spiked burr Titan), thistle_t4 (many-headed thorn-wall Colossus), thistle_t5 (Plant God) cut-outs + thistle_t5_cg.jpg (v3 painterly CG). Nero 11:35: tiers must not look alike across species. The reveal also loads _cg.jpg.

## v0.14.8 (9 Dec 2026): painted gacha art, the Pitcher Plant, the banner as full art
- Art desk (CG-026): painted seed packet + ten-pack (tear line at 15.2% / 14% of the height; the strip is the region above it), God of Destruction leaning in (eyes tinted by rarity), Bloodmoon Gala stage art (poster backdrop), Gala Diva full art + plot model, Pitcher Plant full art + seedling/grown/blooming/final models.
- Nero 12:17: the banner is the 5★'s FULL ART, with the 4★ guests as overlaid framed windows. Posters whose headliner has no full painting keep the classic layout.
- PITCHER PLANT = first banner-only species (D.BANNER_SPECIES, not in SPECIES_ORDER so the classic year and Card Run never deal it). Bloodmoon Gala 4★: Pitcher (new species, unlocks it in the Quiet Plot + 6 seeds) and Thistle (rerun); Nightshade rerun moved to 3★. Type Doom, genre Sludge metal (metal-genres.json candidate). No pitcher tiers, fusions or songs yet.
- A featured outfit with a "model" draws its painted plot model instead of the plant (grown forms only).
- Bug found: textures loaded inside _draw without a held reference draw white; the poster caches them.

## v0.14.9 (9 Dec 2026): realistic packets and an OP God
- Nero 12:19: the whole shop in the realistic style; the God peek "should look much more op". Art desk repainted seed_packet.png (tear line now 10.6%), seed_packet_ten.png (satchel, tear at 14%) and god_peek.png + eyes (lightning, horns sign).

## v0.15.0 (9 Dec 2026): Stadium Anthem banner, Dandelion, night stall
- Week 1 banner (Claude's call, Nero has not picked): Stadium Anthem. 5★ Daisy outfit (white-gold parade armour, cape, spike crown) with its own painted plot model; 4★ Dandelion = second banner-only species (nu metal, Pit type, Quiet Plot only, unlock + 6 seeds); 4★ Fern rerun (6 seeds); 3★ packets Daisy, Fern, Moss (no 3★ packet of a banner-only species, so the species only comes from the 4★).
- It opens Mon 14 Dec 2026 UTC; before that only with Unchain time.
- The art desk's realistic night stall (stall_backdrop.jpg) is now the backdrop behind every poster.
- Whole (uncropped) Gala Diva and Pitcher full arts re-copied (art desk capture bug).

- 9 Dec 17:37: art desk merge ladders (Titan, Colossus, Plant God + painterly God CG) for the other 8 species copied in, provisional until Nero reviews (CG-028). Every species now has its own ladder.

## PC wide layout (14 Dec 2026, thread "Give the PC version a proper layout")
- Nero 19:21: "give the PC version a proper layout". Cause: since 8 Dec the battle and story were drawn only on the 720x1280 phone canvas, and 355f955 made the PC exe open in a portrait window.
- PC builds open landscape again (16:9 window, 85% of the screen); phones and `-- --portrait` keep the phone layout.
- Battle (Nero 19:28, option 2 of 3): the board keeps its phone size in the middle; you and the rival stand big in the side wings with name plates; the rival's line and the forecast move to the wings; the garden backdrop fills the sides. Only when each side has 470+ canvas units, so phones are unchanged.
- Story: the phone stage in the middle, the scene's background (or the night sky over the map) dimmed across the sides.
- Quiet Plot (Nero 19:36, option 1 of 2): the wide plot with the card on the right, fitting any width; the whole-plot bar sits in a strip under the plot. A wide painted backdrop (plot_backdrop_landscape.png) is requested from the art desk.
- Title, Merch Stand, pulls, Shed, Wardrobe and Settings already had wide layouts and were checked on screen.
- Quiet Plot follow-ups (Nero 19:38-19:41): card on the LEFT, not the right; a Pull toggle on PC and phone (off = dragging pans and never lifts a plant; on = drag moves plants); PC buttons sit on one centred iron bar under the plot; no progress bars over plants, growth shows as rising motes (mint to gold, a glint when close); plants drawn 1.35x and the PC zoom bigger. The wide backdrop is wired (WIDE_SOIL, CG-060); a squarer repaint is on the art desk.

## Sound pass for battles and the Merch Stand (15 Dec, Nero 01:04 "Refine audio things for battle and gacha", 01:05 "We just need it to sound good")
- Audit: sounds were made at very different loudness (slam, riff, chord, crowd 10-20 dB louder than taps and shots) and all played at -4 dB, so a busy fight clipped hard (8,796 clipped samples in the brawl clip). Several files started mid-wave and clicked (slam at 42%). Every band hit was one file. The ult ticket played the 4-6 s Shout-Off song phrase (call_<band>) plus legend_moment (4.4 s, very bright) under a 1.7 s cut-in. Every round started with the 2.6 s riff. Brawl moves were a single tap. 4/5-star reveals reused lane dig sounds; epic/legend pulls played the riff/crowd.
- New code-made set (tools/fight_sfx.py, assets/audio/fx, CG-089): all files at one loudness, layered (transient + body + texture + a dark small room), 2-3 variants each; no tunes, only single strikes and chords.
- Mix lives in code: battle_screen.MIX and merch_rip.MIX (dB per sound). AudioStreamRandomizer picks variants (never the same twice running) with pitch wobble; the same sound again within 3 frames is dropped.
- Ducking: main.duck() dips a new Duckable bus (everyday sounds, sends to SFX) plus Music and Voice; ult slams, big hits and 5-star stings play on SFX and duck the rest. Hard limiter on Master (-0.8 dB) so pile-ups squash instead of clipping.
- Battle: band hits (Overgrowth wood, Blight wet thud, Mosh snare smack, Choir struck plate) + sub boom on big hits + fibre rip in brawls + confetti pop on snipes; KO = sappy pop and leaf crunch (was crack); a sound per ranged throw style; each brawl move its own crossing sound (bounce = one snap per hop), landing thud or burrow burst, quieter going home; heal chime, shield bubble. Ult ticket: whoosh in, one slam (bright major chord for yours, dark power chord for the rival's, pitched by band), stub tear, soft zip out. Round start = an iron bell instead of the riff.
- Merch Stand: soil dig crunch; when the soil cracks, a rise whose length and brightness come from the best card in the haul (4/5/5-legend); each 4/5-star card has its own reveal; the full-screen 5-star moment has sting_epic / sting_legend and ducks the music. Commons keep the quiet paper flip. In a ten, a card's close-up stays quiet (it sang when it turned over).
- Nothing deleted: the old wavs stay (call_*, riff, legend_moment, crack still used elsewhere); fallbacks remain if fx files are missing.
