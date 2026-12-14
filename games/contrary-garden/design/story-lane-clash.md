# The Greenhorn Trials on the lane clash (story rewrite plan, 14 Dec)

The Card Run is becoming a lane clash (rules: project files `contrary-garden/lane-clash/`): five lanes, four setup
turns (water 3, 4, 5, 6, carried over), one showdown, 24-card band decks, merges up to God, an Altar lane whose
surviving God raises the Overgod, and one three-card combo per band:

| Band | Rival | Combo | Lane-clash identity |
|---|---|---|---|
| Mosh (pit) | Grimgor | Mosh + Fuse + Circle Pit | Scars everything, stacks one lane huge, swaps lanes at the last second (Wall of Death). Loud, honest, telegraphs. |
| Choir (epic) | Sister Vex | Seed Burst + Ballad Iris + Grand Chorus | Goes WIDE: a plant in every lane, then sings the whole garden up at once. Punishes empty lanes. |
| Overgrowth (doom) | Kettlebrand | Overgrow + Ripen + Crowning Night | Builds one thing on the Altar and waits. The only band that reaches God (sim: God 16%, Overgod 15%). |
| Blight (grim) | Mother Mildew | Nightshade + Spore Cloud + Rot Bloom | Never wins the board early: Weeds your squares, poisons a lane, and Rot Bloom halves it when the showdown starts. |

Sim note (500 per pair): Overgrowth wins 54%, the others 45-48%. Story duels lean on that: Kettlebrand's act is the
hard wall, and the finale lets the player carry Overgrowth into it.

## What changes in the story

- **"Rounds" go away.** Best-of-5 rounds become one showdown. Every `rounds_lost` star becomes a LANE star
  (`lanes_won>=N` or `lanes_lost<=N`). New facts the battle must send in `match_over(info)`:
  `lanes_won, lanes_lost, combo (bool, you landed your band combo), rival_combo (bool), god (bool), overgod,
  merges, scars, poisoned, empty_lanes`. Old keys `giants, lost, ults` can stay if cheap.
- **The four setup turns are the dialogue beats.** Rival barks fire on `turn_1..turn_4`, on `rival_combo_ready`
  (rival's hand glows, a warning), `combo` (rival lands it), `your_combo`, `fight` (FIGHT pressed, rival's hidden
  last move revealed), `lane_won` / `lane_lost` during the showdown, then `match_won` / `match_lost` / `overgod`.
  `scripts/story/rival_lines.gd` now has these events for all four rivals.
- **Each act teaches one rule, then one combo**, and the boss duel of the act is the rival landing their combo on
  you, with the scene stopping for a CG at that exact moment.

## Duel sequence (stage by stage)

| Stage | Duel setup (battle_screen.story) | What it teaches | Combo beat in the scene | Stars (clear / 2 / 3) |
|---|---|---|---|---|
| e1 Under the Tarp | You: Mosh starter, Grimgor: Mosh, Circle Pit removed from his deck | Lanes: front fights front; more lanes wins | none: Grimgor shouts which lane he'll stack, and does | win · lanes_won>=3 · lanes_lost<=1 |
| e2 Twins | same, merges seeded in hand | Sowing on a twin merges | `[cg twins_merge]` stays on the first merge | win · merges>=2 · lanes_won>=3 |
| e3 Your Own Tarp | lesson (garden) | unchanged | | unchanged |
| e4 Grimgor's Beard | Grimgor full Mosh deck, combo stacked by turn 3 | Fuse, scars, the hidden last move | turn 3: Grimgor's hand glows (`rival_combo_ready`), he TELLS you. FIGHT reveals Circle Pit, `[cg grimgor_beard]` | win · lanes_won>=3 · rival_combo false (stop him: Frost/Uproot the scarred lane or Wall of Death him) |
| n1 The Culling | Vex Choir, you get Mosh + 4 Choir cards | Empty lanes are free lanes for her | Vex counts your empty lanes aloud on every turn | win · empty_lanes==0 · lanes_lost<=1 |
| n2 The Merch Stand | lesson (merch) | unchanged | | unchanged |
| n3 Hymn of Teeth | You: Choir starter deck (unlocked here). Vex Choir | YOUR combo: Seed Burst + Ballad Iris + Grand Chorus | `your_combo` cuts to `[cg vex_choir_ult]` with Vex singing harmony, scandalised | win · combo · lanes_won>=4 |
| n4 The Quince | Vex full Choir, combo early | Answer a wide board | Vex lands Grand Chorus on turn 4; the quince window CG plays on `fight` | win · lanes_lost<=1 · combo |
| k1 Slow Iron | Kettlebrand Overgrowth, Altar on lane 3 | The Altar lane; merges climb | Kettlebrand says one word per turn ("Water." "Wait." "Grow." "Now.") | win · god (any of yours) · lanes_won>=3 |
| k2 The Ladder | lesson (garden) | unchanged | | unchanged |
| k3 The Altar Square | You: Overgrowth starter (unlocked). Kettlebrand Overgrowth | YOUR combo: Overgrow + Ripen + Crowning Night | `[cg altar_square]` on your Crowning Night | win · combo · merges>=4 |
| k4 The Kettle Boils | Kettlebrand full deck, Altar ready | The Overgod win | His Crowning Night on turn 4; `[cg kettlebrand_god]` on `rival_combo`; win by killing his God in the Altar lane or by your own Overgod | win · god · overgod |
| d1 Wet Rot | Mildew Blight | Poison and Weeds; the board lies until the showdown | Mildew says sweet things while poisoning; the lane meter "winning" flips at FIGHT | win · lanes_lost<=1 · poisoned==0 at showdown (Baptise/spread out) |
| d2 Fog Is Cancelled | Mildew Blight, fog bg | Read the hidden last move | `fight` reveal is Spore Cloud on your best lane | win · lanes_won>=3 · combo |
| d3 Black Hail | Mildew with Black Hail | Flowers die too (only Black Hail/Reaper) | `[cg gods_cards]` before; Black Hail on your flower lane | win · lanes_won>=3 · god |
| d4 Mother's Lantern | Mildew full Blight, combo stacked | Rot Bloom | `rival_combo` = `[cg mildew_lantern]`; she apologises while it lands | win · rival_combo false · lanes_lost<=1 |
| finale The Inquiry | gauntlet of 4, any band you own, one deck for all four | everything | each rival lands or misses their combo once; Vorga comments between duels | win · gauntlet_lanes_lost<=6 · gauntlet_overgod |

Deck unlocks: Mosh at the start, Choir after n3, Overgrowth after k3, Blight after d4. The finale lets you pick.

## Rival dialogue rewrite (scene lines to change)

- Grimgor (e1_intro): "Five lanes, sprout. Front fights front. Win three and you win the drill. I'll tell you
  which lane I'm stacking. I'm stacking the middle. I'm ALWAYS stacking the middle."
- Grimgor (e4 at turn 3): "My hand's glowing. You know what that means? It means MOSH, FUSE, CIRCLE PIT. I'm not
  supposed to tell you. I can't help it. I'm so EXCITED."
- Vex (n1_intro): "An empty lane is a lane that has stopped singing. I will sing in it for you."
- Vex (n3, your combo): "Seed Burst. Iris. Chorus. That is OUR hymn. Who taught you- oh. I did. Sing it louder."
- Kettlebrand (k1_intro): "Altar." (He points at the middle lane.) "Mine." (Four turns later:) "God."
- Kettlebrand (k4 after a loss): "You killed my God. ...Good. Tea."
- Mildew (d1_intro): "Your garden looks lovely, dear. It will look lovely right up until the fight."
- Mildew (d4, Rot Bloom): "Half of everything, dear. Halves are cosy. Everyone shares."
- Vorga (finale_between): "One deck, four Inquisitors, no breaks. Hush says that's cruel. I say that's a Tuesday."

## Build thread asks (do not edit battle files from here)

1. Send the new facts in `match_over(info)` (list above) and fire the bark events.
2. `battle_screen.story` keys for the lane clash: `rival, band, rival_deck (24 ids), stack (forced order, as in
   the grey-box SCN), you_deck_band or you_deck, altar_lane, no_combo_cards (e1)`.
3. When those land, this thread switches campaign.json stars and the scene lines above, and updates story_test.

## Switch-over (ready to run)

`python3 tools/apply_lane_drafts.py` applies the 13 scene patches in `story/lane_drafts/scene_patches.json` and swaps
`campaign_lane.json` in. Dry run 14 Dec: the scenes parse, but the 5 progress tests in story_test still use e1
`rounds_lost` facts. At switch-over, change them to `lanes_lost`. The four `combo_beats` (e4, n3, k4, d4) are played
by story_screen when the battle fires `combo` or `your_combo`, and need CGs circle_pit, grand_chorus, crowning_night,
rot_bloom (briefs sent to art desk 3 on 14 Dec).
