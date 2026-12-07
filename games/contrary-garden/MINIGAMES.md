# Shed minigames 4 to 6: Thorn Toss, Crowd Surf, Glass Scream

Built 7 Dec 2026 by the minigames thread, from `minigames-spec.md` v3 (Nero 14:52 to 14:53: six
simple minigames, played with a living plant from your garden, gameplay varies with the plant,
pays pull currency for cosmetic skins). Games 1 to 3 (Thorn Duel, Rehearsal, Headbang) are the
build thread's. Fold this into DECISIONS.md when merging.

## Contract (agreed with the build thread, 14:55)

- Files: `scripts/minigames/<id>.gd`, one Control each. Ids: `thorn_toss`, `crowd_surf`, `glass_scream`.
- Host: `var mg = load("res://scripts/minigames/%s.gd" % id).new(); add_child(mg); mg.setup(main, plant)`.
  `plant` is the garden cell Dictionary. `mg.finished(result)` gives
  `{game, grade (-1..2), grade_name, mulch, score, quit}`. The host adds `result.mulch` to the
  "mulch" resource, saves and frees the node. Quitting (Esc or the Shed chip) pays 0.
- A minigame never touches the garden: it only reads the plant.
- `mini_kit.gd`: shared static knobs (type_of, lives, scar_bonus, is_wild, pay, grade_from_ratio,
  grade_name, form_title, result, plant_seed). Names are stable; the build thread uses them too.
- `mini_base.gd`: shared screen (header, HUD chips, intro and end card, fx, input). Optional for 1 to 3.

## Calls made (Claude's, provisional; Nero was away)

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

## Tests

- `godot --headless --path . -s tests/minigames_test.gd`: kit knobs, and bots playing every game
  with every type (all reach PERFECT or LOUD, no gap is impossible, lives and twists work).
- `xvfb-run godot --path . -s tests/minigames_shot.gd -- out=/tmp`: intro, play and end screens of
  all three inside the real main scene.

Tune after playtest: ammo counts, course gaps, zone widths.
