# Contrary Quest: Shooting Stars: decision log

Every call, newest at the bottom of its section. **Nero** = Nero's own words (final). *Provisional* = Claude's call (Nero busy, asked for no questions), open to veto. Claude's mistakes are recorded as Claude's.

## Brief

- **Nero, 2026-12-07 15:21 UTC:** "a ship fighting action game, where you pull for ships, equip them with gear, then play a 2D game where you need to shoot and progress. Use known Contrary Quest: Starchasers factions, like the Constellation, Megistus, and invent others. Use existing characters as pilots." Follows the JJ template (free gacha). Reuse as much artwork as possible; license check thoroughly. Priority title.
- **Nero, 15:26:** hard stop 19:00 Rome; playable build on the PC by 18:30 Rome.

## Scope (JJ rule)

- **Nero, 2026-12-07:** every Jam Jar keeps a focused, manageable scope and grows only if it succeeds.
- *Provisional:* the jam build is 4 stages (about 2 minutes each, boss included), 16 ships, 10 pilots, 8 gear, one banner.
- Cut for now, extend if it succeeds: more stages and bosses, ship levels, gear crafting, a story between stages, co-op, music of its own, a painted ship per pulled hull (GPT Images), controller rumble, online anything.

## Core loop (all provisional)

1. **Hangar:** pick a ship you own, a pilot (any crew member) and up to two gear.
2. **Sortie:** a horizontal shooter over the Great Space Ocean (ships face right, as the Contrary's painting does). Guns fire on their own (no mashing; template accessibility). You move and fire your pilot's special when the meter is full (Space). Waves for 70-85 s, then a boss.
3. **Pay-out per finished sortie**, cleared or not: the Terasparks you picked up. First clear of a stage also gives two gear. Nothing per day, nothing on a timer.
4. **Rescue Call:** spend Terasparks to pull ships (kit gacha), or Take one directly.
- Why horizontal: the Contrary's art is a side view facing right, and Starchasers already has a side-scroller (Cometchasers) whose Sonnet backdrops we reuse as parallax.
- Why auto-fire: the template's "no mashing" rule. Specials are the decision.

## Free gacha and fairness (provisional, flagged for Nero)

- **The template says gacha items are cosmetic only. Nero asked to "pull for ships", which changes play.** Claude's way to keep it fair: (1) every ship has the same firepower budget, about 12 damage a second (damage x shots x rate; homing and piercing a bit lower because they never miss), traded against hull and speed; rarer means stranger, not stronger. (2) The starter ship, the Contrary, clears every stage (bot: see Sim). (3) Every ship can be Taken directly (1/3/10/30 pulls by rarity, kit rule). (4) "Open the hangar" unlocks everything. (5) No pity, no rate-ups, no money; odds printed. If Nero wants the template rule kept strictly, the fallback is ship *paint jobs* in the gacha and hulls earned by stages.
- **Gear is never pulled.** It's earned by first clears (two per stage), so the numbers that do change come only from play.
- Pull resource: **Terasparks** (canon: the currency the whole Starchasers story is about). They drop from foes and are kept on every finished sortie, win or lose. 15 a pull (bot income ~70-120 per sortie, so 5-8 pulls a sortie; a Legend Take is 450, about 4-6 sorties). Lumens: 1 a pull through the stub wallet; the game never grants them.
- Banner: **Rescue Call**, art = the Starchasers dock. Canon: a pull is a call for help that a ship answers at the dock, and Aria meets it. Aria's lines run the ceremony. The collection is called **The Dock**.
- Jackpot Cannon (Bootleg legend) rolls its damage per shot from a printed table (0/1x/2x/5x at 40/30/20/10%, average 1.2x). It's the gag: the one ship that gambles, with its odds painted on the side, and nothing to buy.

## World and canon (provisional)

- Source of canon: `rectornero/starchasers` (story/, LICENSES.md), The Tabletop Book, Chronicle II and Concept Codex II artifacts. Nothing here changes Starchasers canon; jar-only ideas are marked JJ-only in `scripts/data.gd`.
- **Canon factions used:** the Constellation (survey navy; blue coats, silver star pins, stamps, form 7-B), Megistus (three rulers, one empire beyond the Great Space Ocean; black ships trimmed in gold; "gold is Megistus property"; a Megimander leads raids), the Contrary's crew, Jimmy and Jesse (canon bootleg summoners), the Creep (gold sheen on creatures), Terasparks.
- **Invented, JJ-only:** Chestra Canal Racers (off-duty gondoliers who race into the Ocean and sing), the Lantern Post (night-mail couriers), and the Bootleg Yard as a ship yard (Jimmy and Jesse's knock-offs). Every ship name is JJ-only.
- Megistus in Starchasers can be fought or joined (story Note 4). Here they are a raid stage, and their ships can also be pulled ("a raider that ended up on no list"); the Megimander stays unnamed (open question son-n04-officer in Starchasers).
- The Gold Contract gear echoes the Megistus clause (pay to stand on gold). The "Megistus property" gold zones in stage 3 cost Terasparks, never hull.
- Pilots: every crew member with an approved v3 redesign flies, free from the start (starting choices are never gated by chance). Specials echo their canon "call a friend" cards and roles: Nero befriends a foe, Laura audits, Charlotte's Matchstick, Zephir's Tick Back, Aria's Warm Welcome, Mara's Shoulder Charge, Matilda pockets the enemy's shots, Lucene's lanterns, Wilhelm's "Sorry, Coming Through", Martin's Small Blessing (plus a biscuit).
- Bosses are Starchasers monster art with JJ-only names: The Gilded Puffer, The Sealed Vault, a Megimander's flagship, and "Something that drinks the light" (the leech art). The Stamina Leech is befriended in canon, so this one is left unnamed on purpose.

## Art (provisional)

- No GPT Images used (images are scarce today; Nero's PC was offline, so the ChatGPT route was closed). Everything is reused or drawn in code. See LICENSES.md.
- Pilot pictures: square crops of the v3 banner splashes (SC-305). The old pack-derived crew art is never used.
- Ships: the Contrary is the Starchasers painting; the other 15 are drawn in code (faction silhouettes and parts in `scripts/ship_art.gd`).
- Backdrops: Cometchasers Sonnet layers (harbour, rooftops, market, gardens) in parallax under a veil, plus the Great Space Ocean's falling sheets drawn in code.

## Sim (tests/bot.gd)

- 7 Dec 15:44, dumb dodging bot, 3 runs each, no gear: stage 1 clears 2-3/3, stage 2 1-2/3, stage 3 1-3/3, stage 4 1-3/3 with the Contrary and Serenade. Sparks 70-130 a sortie. A person should do better; Gentle adds 2 hull and slows shots.
- Tuning after the sim: raiders fire one aimed shot every 2.4 s and leave after 4.5 s; foe HP grows 15% a stage; the flagship calls one raider every 8 s; leech boss HP 420.

## Kit change

- `kit/addons/jj_kit/jj_gacha_panel.gd`: optional look keys `icons` (item name to Texture2D, drawn on cards) and `words` (`collection`, `unlocked`) so jars don't all say "The Fence" and "Greenhouse". Backwards compatible; Contrary Garden's copy is untouched until it syncs.

## Conduct gate

- [x] No timers, countdowns, energy, daily rewards, streaks or growth while away
- [x] No money on chance; nothing random is sold; Lumens never sold or granted by the game
- [x] Odds printed; Take and Open the hangar work; pulled items untradeable (kit)
- [x] Settings honoured: text size, reduce motion (no shake or flash), volumes; rarity readable without colour (shape + word)
- [x] DECISIONS, LICENSES and DEVLOG up to date
- [x] Scope focused
- [ ] Hosting: not yet (itch.io or Cloudflare Pages, free)

## v0.6 (2026-12-07 16:31 UTC)
- **Fifth stage, "The Long Way Home"** (JJ-only): the flight back to Sonnet's harbour at dusk, reusing the harbour backdrop with a plum veil. Boss: **The Tally Engine** (the Starchasers `meter` creature, already on the register as SS-012). It counts: 1, 2, 3 aimed shots, then a ring with a gap, again; past 60% damage it drops drips. First clear gives two new gear: **Spare Biscuit** (Martin: specials start half full) and **Pocket Star** (Nero: a second sleeping star per stage).
- **Sleeping stars** (the Starchasers `sleeping_star` creature): one drifts by in every stage at 45% of the way. It is never an enemy and can't be shot. Fly close and it wakes, adds 50 to the special and drops 6 Terasparks. A friendly, optional thing to steer for, not a timer.
- Foe HP and speed scaling stop at the fourth stage's level, so the last stage is hard through its boss, not through bullet sponges. Bot clear rate on stage 5: about 58% (stage 4: about 83%). Gentle mode still applies.
- Juice: a shockwave ring on every kill, a light shake on kills, and six chained bursts when a boss falls. Shake stays off with Reduce motion.

## v0.7 (2026-12-07 16:34 UTC)
- **HOME AGAIN**: clearing the fifth stage shows its own ending card (the crew docks at Sonnet). Every stage stays open afterwards.
- **Logbook**: each stage keeps your best clear (fewest hits, then fastest), with ship and pilot, shown when you hover the stage in the hangar. A record to chase, with no reward attached and no time limit.

## v0.8 (2026-12-07 16:38 UTC)
- **Wingmates** (JJ-only flavour): a quarter of the way into every stage a friendly ship from the local yard flies beside you for 14 s and shoots with you (Constellation cutter, Forecast Sloop, Chestra canal racer, Lantern Post courier, Jimmy & Jesse's Repeater), each with one line. It's the same help for everyone, can't be pulled and isn't a reward, so the gacha stays out of it. It also shows off ships before you own them.
- Web build: the gacha seed now lives in the save, because OS.get_unique_id() errors in browsers.

## v0.9 (2026-12-07 16:40 UTC)
- **The Yards**: a codex screen from the title with the six factions, their colours, canon or Jam-Jar-only tag, and their ships (dark until you own them). It makes the canon/invented split visible to players, as the JJ rules ask.
- Juice: engine trails in each faction's glow colour, a jolt and flash when a boss arrives (flash and shake off with Reduce motion).

## v0.10 (2026-12-07 16:42 UTC)
- **Tithe drones** (JJ-only Megistus foe, code-drawn black-and-gold diamonds) in Gold on the Water and The Long Way Home. They fly to loose Terasparks and take them, showing a +N count. Shoot one and it pays back double what it took ("Refund!"). If it escapes, its takings show on the result as paid to Megistus. It gives the player a reason to chase, and it fits the canon joke that gold is Megistus property. Sparks per run on stage 3 went from about 110 to 100-200, which is fine at 15 a pull.

## v0.11 (2026-12-07 16:45 UTC)
- Loose Terasparks now drift toward you after 1.2 s, so fewer are lost off-screen and the drones have something to race you for. Sparks per sortie are about 115-170.
- Every pilot gets their own result line for a clear and for a loss (JJ-only lines, gentle, in the canon voices), and the extra crew cheer never repeats the pilot.
- The player ship can't slide half off the left edge.

## v0.12 (2026-12-07 16:48 UTC)
- **Starfall** (sixth stage, endless, opens after The Long Way Home): every foe kind, heat rising over 5 minutes, and the five bosses coming round in turn (first at 70 s, then 60 s after each falls), each lap with 20% more HP. It ends when the hull gives out, or by retreating (a retreat isn't logged). No gear. The logbook keeps your longest run and bosses downed, and the result stamp reads STARFALL: N. This gives the shooter a "progress" goal after the story stages, with no timers and nothing to lose.
- Boss code now reads each boss's own data (it used to read the stage's), so any boss can appear anywhere. tests/endless_test.gd checks the rotation.
- Hangar fits 1280 px again: pilot tiles 66 px, a six-stage route bar.

## v0.13 (2026-12-07 17:06 UTC), Nero 16:48: "add power-ups... cards to choose among three... based on how you build the ship", "use sonnet creatures", "we need more enemies"
- **Shooting star cards** (scripts/cards.gd, 47 cards). A gold meter under the hull fills with kills. When it's full a shooting star falls, the game pauses, and you pick one of three cards (1/2/3, arrows and Enter, click, or pad A). Cards last until the sortie ends, so nothing carries over, nothing is pulled and nothing is bought. Offers are weighted toward your build: cards for your gun type x3.5, your ship's yard, your pilot and your gear x3 each, general cards x1. Cards stack up to a cap. The card shows why it was offered ("For your spread guns", "Charlotte flying", "With your Nap Cushion").
- Picks come at 8 kills, then each one 6 kills further apart than the last. Each card taken adds 10% to foe HP and 8% to boss HP, so a strong build meets a tougher ocean. Bot clear rate on stage 5 is about 78%.
- **New enemies**: 8 Sonnet and Starchasers creatures (slime splits into slimelets, seal lobs big slow balls, hermit crab walks the floor and shoots up, crystal goat charges, nest hatches drips, ferret thief steals Terasparks, Megistus hound dives, Megistus dogs run in packs). Plus the art desk's 5 (gilded skate glides, lantern angler shoots, bell beetle is armoured and rings, swarmlings come in schools, and the Harbour Leviathan boss sweeps fans of spit). Every stage now mixes 6-9 kinds; Starfall has all of them, with the Leviathan first in its boss rotation.
- GPT Images: the account was out of image credits today (the art desk checked), so the 5 new sprites are code-drawn. Painted versions can replace them later.
- Left out of the enemy list: the people-like sprites (aurora_module, megi_soldier, delia_champion, john_spar), to keep the shooting at creatures and machines.

## v0.15-v0.16 (2026-12-07 17:11 UTC)
- The hangar lists the cards your current ship, pilot and gear favour, so you can see how the build shapes the offers before you launch.
- **Redraw**: once per sortie (twice when Laura flies: she always has a plan B) you can swap the three cards for three new ones (R, pad Y, or the button). It's the usual roguelite safety valve, so a bad hand never ruins a run.

## v0.18 (2026-12-07 17:21 UTC), last push
- **Combo cards** (8): offered only once you hold their parts, with weight 5 and a pink frame naming the recipe. Overdrive (Hot Barrels x2), Comet Tail (Thrusters + Hull Patch), Broadside (Side + Rear Gun), Gold Rush (Lucky Star + Magnet Sails), Full House (Heavy Rounds x2 + Sharp Tips), Starlit (Spark Plugs x2), Iron Lung (Hull Patch x2 + Deflector), Jackpot Night (Loaded Dice + Lucky Star). 55 cards in all.
- **Pilot banter**: each pilot says one line at the start, when a boss arrives, at their last hull, and at the first falling star (40 JJ-only lines). They show in a small box under the HUD, so the ship stays visible.
- Juice: muzzle flashes, and gold sparks when you hit a boss (off with Reduce motion).
- Bot sim on 4 ships x 2 pilots: stages 1-5 cleared 69-94% (Starfall is endless).

## v0.19 (2026-12-07 17:24 UTC), final build today
- Six more general cards: Afterburner (guns +50% for 4 s after a special), Second Wind (once per sortie, a hit that would end you leaves you on 1 hull), Scatter Stars (fallen foes burst into little shots), Bounty (+15 Terasparks per boss), Shield Battery (a shield after 20 s with no hit), Cool Head (+0.6 s safe after a hit). That makes 61 cards. Final bot sim: stages 1-5 cleared 63-94%.

## v0.20 (2026-12-07 17:28 UTC), QA fixes (from the QA thread's report on v0.12/v0.17)
- Parcel Drop bursts on contact, not only at the end of its fuse (it used to be spent for 0.5 damage). The bot's Parcel now clears stages 3-4.
- Fire rate no longer depends on frame rate (fire_cd += 1/rate, keeping the leftover time), so Hot Barrels stacks always count.
- Right-click special and card clicks now go through _input; the menu's Control root was eating mouse clicks.
- Pad: Start pauses, B or Start resumes, Y or Back heads home from pause, and A/B work in menus.
- When a star falls, input is ignored for 0.45 s, so a held Space or pad A can't grab a card. The result screen takes focus after 1.2 s, so a held Space can't launch the next sortie.
- Starfall boss HP grows 20% per lap of the six bosses, not per boss. A special's own hits no longer refill its meter (Charlotte refilled herself).
- At text sizes above 100%, the route bar shows stage numbers only (names stay in the tooltips), so LAUNCH stays on screen.
- Balance: the Rate-Up Repeater tops out at 12 shots/s (was 16, +33% over budget). Form 7-B's lance does 3.0 per hit (was 2.2, -27%). Both now sit at about 12 damage per second.
- The version shows in the title footer.
- Corrected: card picks come at 8 kills, then at kills + 12 + 6 x cards taken (8, 20, 34, 50...).
- Not fixed today: minor log noise (reduce-motion title tween, a second Rescue Call visit reconnecting a signal), partial or mistyped saves, the kit charging Take for a ship you already own, and the clipped Take label.

## v0.21 (2026-12-07 17:50 UTC), last minutes
- Enemy formations built from the creatures we already have: **Swarm Wall** (eight swarmlings in a column with one two-wide gap to fly through) in Harbour Lights, The Long Way Home and Starfall; **Dog Vee** (five Megistus dogs in a V) in Gold on the Water and Starfall; **Skate Ring** (six skates circling in) in The Long Way Home and Starfall.
- Two more general cards: Big Bullets (shots 40% bigger) and Bulwark (+1 gold shield). That makes 63 cards.
- STOPPED HERE at 18:00 UTC. Next ideas: painted versions of the 5 code-drawn enemies once image credits reset; more formations; the open minor bugs from v0.20.

## After v0.21 (2026-12-07 17:57 UTC), minor bugs thread, branch claude/project-thread-4rutds (not built, not merged)
- Fixed (log noise): with Reduce motion on, the title no longer starts a looping tween with nothing in it. The tween is only made when the logo bobs.
- Fixed (log noise): a second Rescue Call visit no longer connects `gacha.changed` to the save again.
- Fixed: Take never charges for a ship you already own (or once the hangar is open). The guard is in this game's copy of the kit (`addons/jj_kit/jj_gacha.gd`, `take()`), not yet in the shared `kit/`.

## After v0.21, continued (2026-12-07 18:21 UTC), branch claude/project-thread-hob2td (not built, not merged)
- The three fixes above are cherry-picked onto v0.21 (no Contrary Garden history) and now tested with Godot 4.5.1: `tests/fixes_test.gd` checks each one, and fails on the old code for the title tween.
- Fixed: partial or mistyped saves. Every field of a loaded save is checked; a missing or wrong-typed one falls back to its default instead of crashing the hangar (it used to crash on a `sel` without `ship`, `gear` as text, `best` as a list, `gacha` as a list, owned ships stored as numbers, and more). Unknown ships, pilots, gear and stages are dropped; a selected stage is clamped. The kit's `from_dict` (game copy) does the same for the gacha part and keeps the RNG state, so save-scumming stays blocked.
- Fixed: torn saves. The save is written to `shooting_stars_save.json.tmp` and then swapped in, so a crash mid-write leaves the last whole save. If the main file is missing or unreadable at load, the `.tmp` is used. Corrupt saves no longer log a JSON error.
- Fixed: the clipped Take label. "450 Terasparks" did not fit a 100 px card at any text size (65 of 65 buttons clipped across 100/125/150%). Take buttons now show the price and the currency's icon (the same icons the wallet lists by name); the full words are in the tooltip. *Provisional, Claude:* number + icon rather than smaller type, so the 125% and 150% text sizes still mean bigger text. Kit change in this game's copy only (`addons/jj_kit/jj_gacha_panel.gd`).
- New tests: `tests/save_test.gd` (21 save cases, one per run), `tests/fence_shot.gd` (Take buttons at each text size, with PNGs), `tests/fixes_test.gd`.
- Ran: bot sim all 16 ships x 6 stages, endless rotation, shot.gd (13 screens), result_shot.gd: no script errors.
- Not done: the shared `kit/` still has none of these four kit fixes (Take guard, from_dict checks, Take icons). Port them if every JJ should behave the same.
