# Contrary Puzzled devlog

- 2026-12-07 v0.1 (jam build): rules, solver, 10 rooms on the Road to the Bone Altar, story cards, Wardrobe gacha from the kit, Windows build on Nero's PC.
- 2026-12-07 v0.2: 14 rooms (Button Hall, March of the Ants, Two Moths, The Chase), juice (squash, dust, sparkles, sweat, confetti, ladybug hearts), chiptune loop with the Dawn horizon motif, naive playtest bot, par written by tools/set_par.py.
- 2026-12-07 v0.3: 18 rooms (Lantern Garden, Coat Closet, Picnic Leftovers, Vorga's Sewing Room), Ghost walk (G, never pays), road map, rule cards, animated small things, pitched sounds, title crumb gag, web build.
- 2026-12-07 v0.4: mouse/touch steps, ending screen with stats, Brave assist tested and rejected.
- 2026-12-07 v0.5: new Hornwall sprite (tapered goat skull, ram horns, open-mouth scared face), banner regenerated.

## v0.6 (7 Dec 2026, 16:36 UTC)
- Four new rooms before the Bone Altar, found with tests/gen.gd and proven by the solver: The Pantry Run (par 25), Under the Table (32), The Thimble Drawer (40), Night Light (51). 22 rooms now.
- Intros and outros for each (Grimgor, Wellbreaker, Mother Vorga, Sister Vex).
- Cast portraits: Vex wears her mint veil, Grimgor has the broken horn and sack, Vorga the bone crown, Wellbreaker the eye scar.
- Road map relaid for 22 rooms: labels alternate above and below the path; Hornwall stands on the free side; the gate icon sits before the Bone Altar.
- Old saves: the Bone Altar's clear moves from room 18 to room 22 (save key rooms_v).
- Play test: all 22 rooms by solver through the real screens, PLAY TEST OK.

## v0.7 (7 Dec 2026, ~16:50 UTC)
- Altar dirge: a second code-made chip loop (Dawn horizon motif in D minor, chip chug) from The Chase to the ending.
- Field Notes (N in a room, button on the road): every rule card met so far with its pixel icons, plus the panic rule.
- Idle line after 15 s without a move (flavour only).
- Gacha words are this jar's own now: Brave Face stall, Open the wardrobe, The Rail.
- Top bar trimmed (Nerve lives on the road and title) so long room names fit.

## v0.8 (7 Dec 2026, ~16:55 UTC)
- The Way Home: four harder bonus rooms after the Tithe (Back Through the Market 34, The Long Way Round 36, Rush Hour 45, Wellbreaker's Doorstep 30), solver-proven, with intros, outros and a homecoming scene. The ending screen offers them; the road loop plays on the way home.
- Mother Vorga's top verdict still counts only the road to the altar.
- Road map fits 26 rooms (wrapped names, fixed-height labels).
- Wardrobe cards re-dressed as capes on a hanger (tools/make_cards.py), so the Rail no longer shows Contrary Garden's fence pennants.

## v0.9 (7 Dec 2026, ~17:00 UTC)
- Result screen counts this run's tactical retreats and undos ("No retreats, no undos. Unsettlingly calm." when both are 0); the ending adds the lifetime retreat count. Ghost walks don't count.
- Wardrobe cards are capes on hangers.
- License audit (16:56 UTC, end of session): every file under assets/ has a LICENSES.md row (CP-001..013); no AI images, no third-party art, no GPT Images lock taken.

## v1.0 (7 Dec 2026, ~17:15 UTC)
- Bad Dreams (title): endless rooms from a five-letter code (scripts/roomgen.gd). Same code, same room on any computer, so codes can be shared. Each dream is built one candidate per frame (keeps the web build drawing) and solved before it is offered; par = the solver's shortest. Hint and Ghost work in dreams. Waking pays 1 Nerve; best moves per code kept; no clock, no streaks, no daily code.
- tests/dream_test.gd: 8 codes all produce solvable rooms, codes are deterministic.
- Title hero moved right so the wider button row fits.

## v1.1 (7 Dec 2026, ~17:10 UTC)
- Wellbreaker's Night: a 3-room chapter after the homecoming (Lights Out 17, The Moth Problem 25, Bugs After Dark 25). Second hero, flipped fear: Wellbreaker ignores small things but won't stand anywhere without a lit lamp within 2 squares; a moth sitting beside a lamp smothers it, so moths become the enemy and jars the cure. Rules flag `dark` set by the W legend; the solver, hint, ghost and generator work unchanged. Darkness drawn over unlit squares; rule card, Field Notes entry, own refusal lines, Dawn scene.
- 29 rooms. Road map fits 29.

## v1.2 (7 Dec 2026, ~17:15 UTC)
- Accessibility: "Story scenes: skipped" (rule cards still show) and "Fear zones at start" in Settings; settings page laid out wide so Back is never pushed off screen.
- Kit gacha panel synced from the QA thread's fix (e228b77): a direct buy with Lumens now asks first (No focused); Nerve takes stay one click. CP v1.3.
- v1.3.1: kit panel ceremony tweens bound to their card nodes (QA thread 7333fc3), so no freed-lambda errors after leaving the stall.
