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
- The Showdown (two-phase idea) is **on hold** until Nero confirms, per the interaction thread.
