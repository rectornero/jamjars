# Warm UI: Contrary Quest: Our Place

Built 2026-12-07 by the warm UI thread (branch `claude/project-thread-8vexqq`). Nero's brief: the UI should be fun, interactable and original, feel warm, and be able to make a player blush in a warm way. Everything here is drawn or synthesised in code. No images, no samples, nothing sent to an AI image tool.

## What the player feels

- **They stand closer.** The figure is larger than before (head to hips above the page), breathes, and leans a little toward the cursor.
- **They notice you looking.** Rest the cursor on their face for a moment and they glance away, blush, and a small handwritten aside appears ("caught you looking").
- **Choices are paper cards, and some are gestures.** A plain answer is a tap. A touch ("Take her hand", "Kiss his cheek") is a press-and-hold: two drawn hands slide together while a ring fills, the lamp warms and they blush while you hold. Letting go early costs nothing. Moving nearer ("Sit next to him") is a small heart you drag along a track. After a gesture they stay a step closer for the rest of the evening.
- **Your own heart is on the page.** A heart rests on the corner of the dialogue page (a small "your heart" caption names it the first time, then fades). It beats faster as the evening warms, thumps when hearts are gained, and can be heard for a few seconds after anything that matters.
- **Notes arrive sealed.** A folded note with a wax heart seal: break it, it unfolds and writes itself in their hand, with an ink nib.
- **Lamp light.** A lamp glow, a plum vignette and slow motes sit over the scene and grow rosier with the bond.
- **Each person's life is a place.** `life_<id>.gd` draws their needs as objects in their own world: Wilhelm's workbench and pegboard, Martin's chapel shelf, Matilda's duty desk, Aria's Summoning Hall counter. The two shared needs look the same for everyone, so the player learns them once: Rest is a small lamp under a moon, Closeness is two cups that slide together. Below it, "What tonight needs" is a handwritten checklist with a wax seal that turns gold when the night is possible, and says "not tonight, and that's all right" when it is not.
- **Two hearts in step.** `two_hearts.gd`: two heartbeats start apart and at different tempos, drift together and fall into one beat. Meant for the off-screen night.

Reduce motion (Settings) turns off lean, breathing, hops, tilt, flicker and write-on. Number keys 1 to 9 pick a card; holding the key performs a hold or a drag.

## Files (all in `scripts/warm/`)

| file | what | API |
|---|---|---|
| `warm.gd` | facade main.gd talks to | `build_date(root, id, bond)`, `make_choices(root)`, `show_choices(opts, on_pick)`, `set_mood(tex_path, mood)`, `hearts(n)`, `note(root, title, body, accent, on_close)` |
| `warm_portrait.gd` | figure that leans, breathes, blushes, gets shy | `setup(tex, id, reduced)`, `set_texture(tex)`, `set_blush(0..1)`, `react(mood)`, signal `noticed` |
| `heartbeat.gd` | the player's heart | `setup(reduced)`, `set_level(0..1)`, `thump(n)`, signal `beat` |
| `tactile_choices.gd` | paper-card choices | `setup(fonts, reduced, font_scale)`, `show_options(opts, on_pick, txt)`, `clear()`, `kind_for(text)`, signals `warmth(level)`, `hover_option(o)` |
| `note_card.gd` | sealed handwritten note | `show_note(title, body, accent, reduced, on_close)`, signal `sound(name)` |
| `warm_light.gd` | lamp glow, vignette, motes | `setup(reduced)`, `set_warmth(0..1)` |
| `warm_sfx.gd` | sounds synthesised at run time | `play("thump"|"chime"|"rustle"|"pop"|"hum"|"seal", pitch)` |
| `life_panel.gd` + `life_{wilhelm,martin,matilda,aria}.gd` | life and needs panel | `setup(id, needs, defs, gate)`, `set_values(needs)`, `gate_met()` |
| `two_hearts.gd` | two heartbeats falling into step | `setup(their_color, reduced)`, `start(seconds)`, signals `beat(which)`, `in_step` |

### Needs the life panels know (build thread's keys, v1.1)

| person | need key | drawn as |
|---|---|---|
| everyone | `rest` | a small lamp under a porthole moon |
| everyone | `closeness` | two cups that slide together |
| everyone | `intimacy` | a jar of kept hearts with a ribbon |
| Wilhelm | `hands` | tools on the pegboard, outlines where one is missing |
| Wilhelm | `gentle` | the small brass flower, finished petal by petal |
| Martin | `quiet` | candles: height and flame |
| Martin | `flock` | the sermon book, gathering small gold hearts |
| Matilda | `orders` | ledger lines stamped DONE |
| Matilda | `kit` | picks sliding home into their roll, boots upright by the door |
| Aria | `timeoff` | the OPEN / CLOSED sign and a bell nobody rings |
| Aria | `notes` | the pile of treaty notes, shrinking as she catches up |

Any other key still gets an in-world object (or a jar) and the label from `defs`. The gate from `scripts/needs.gd` (`{"open", "lines": [[text, met]]}`) is drawn as "What tonight needs".

### Choice options

`opts = [[text, hearts, steps], ...]` as before. An optional fourth element is read: `{"feel": "tap"|"hold"|"drag"}` sets the gesture by hand, and `{"gate": "when he's rested", "met": false}` shows the card sealed with its condition in handwriting (`"met": true` shows an "unlocked" ribbon). Without `feel`, the gesture is guessed from what the player does (words inside '...' are speech and are ignored): touching words give a hold, moving-nearer words give a drag.

Cards also answer `emit_signal("pressed")` like a Button, so the existing tests keep working.

### Hooks in `scripts/main.gd` (the only edits outside `scripts/warm/`)

`const Warm`, `var warm` and its creation in `_ready`; `_build_date_screen` (figure and choices come from `warm`); `_set_mood`; `_show_choices`; `_add_hearts` (one line); `_show_note`. `_figure` is now typed `Control`.

## Tests

- `tests/warm_place_shot.gd` (run with `-- --shot`): the "who and where" page for all four people, with the life panels in place, `/tmp/warm_place_<id>.png`.
- `tests/warm_trailer.gd`: the 50-second preview, recorded with Godot's movie maker (command in the file header).
- `tests/warm_date_shot.gd` (run with `-- --shot`): plays to a hold choice on the real date screen, holds it, checks it picks, writes `/tmp/warm_date_*.png`.
- `tests/warm_choices_test.gd`, `warm_portrait_test.gd`, `warm_fx_test.gd`, `warm_life_test.gd`, `warm_two_hearts_test.gd`: each piece alone, with a screenshot in `/tmp`.
- `route_test`, `play_test` and `last_night_test` pass unchanged.

## Decisions (Claude's calls, Nero away)

- The heart on the page is the player's own, not a meter of the other person.
- A gesture never changes the hearts an answer gives. It only changes how the answer feels. Letting go early has no penalty and no timer.
- "Not tonight, and that's all right" is the closed-gate line: a closed gate is never shown as failure.
- Needs are objects, never bars, and never carry a stat name from another game.

## Licence and prior-art check (2026-12-07, web check, not legal advice)

Game ideas and mechanics are not protected by copyright; specific art, text, sound and distinctive look are. Sources: US Copyright Office FL-108; Tetris v. Xio (D.N.J. 2012) on copied look and feel. Closest prior art per feature, with what we avoid:

| feature | closest prior art | we do not copy | verdict |
|---|---|---|---|
| Hold and drag choices | Florence (Mountains, 2018), Tokimeki Girl's Side touch | Florence's puzzle-piece speech bubbles, torn-photo puzzle, flat watercolour look | clear |
| Portrait that leans, blushes, gets shy | Live2D look-at-cursor, Ren'Py recipes | Live2D sample models, any known character's face or blush art | clear with conditions: patent search before launch (closest found: US 6798426, about a display change when the player gives NO input, likely expired, unconfirmed) |
| Heartbeat heart and sound | Tokimeki Memorial (heartbeat theme) | Konami heart meters, the word "Tokimeki"; sound is synthesised, never sampled | clear |
| Sealed note that writes itself | Animal Crossing letters, Kind Words | Animal Crossing stationery and letter layout, Kind Words' mail deer and paper planes | clear |
| Lamp glow, vignette, motes | standard effects | another game's shaders or textures | clear |
| Life panels, needs that gate the night | The Sims needs, Spiritfarer (needs, hugs), Needy Streamer Overload (stress, affection, mental darkness), Monster Prom stats, Persona social links | NSO's stat names and desktop-OS windows, Spiritfarer's hug animation and art, Monster Prom's stat names, Persona's "Social Link" / "Confidant" names and rank cards | clear with conditions: keep our own names and visuals |
| Two hearts in step (for the off-screen night) | cutaway convention, see OD-020 | as OD-020 | clear with conditions |

Fonts are the game's existing Caveat, Nunito and Cinzel (SIL OFL 1.1, OD-015). No new fonts, images or recordings were added.

### Register rows (continue `LICENSES.md`; studio register row LIC-040)

| id | asset | kind | source | license | status | into AI | notes |
|---|---|---|---|---|---|---|---|
| OD-030 | Hold and drag choice cards (`scripts/warm/tactile_choices.gd`) | design, code | Claude for Nero, 2026-12-07 | studio-owned | clear | n/a | Generic hold-to-confirm and slider; hands, ring, cards drawn in code. Not Florence's puzzle bubbles or art. |
| OD-031 | Leaning, blushing portrait (`scripts/warm/warm_portrait.gd`) | design, code | Claude for Nero, 2026-12-07 | studio-owned | clear with conditions | n/a | Draws the existing figures (OD-010). No Live2D assets. Patent search before any commercial launch (closest: US 6798426). |
| OD-032 | Heartbeat heart (`scripts/warm/heartbeat.gd`) and two hearts in step (`scripts/warm/two_hearts.gd`) | design, code | Claude for Nero, 2026-12-07 | studio-owned | clear | n/a | Generic symbol, drawn in code. |
| OD-033 | Sounds: thump, chime, rustle, pop, hum, seal (`scripts/warm/warm_sfx.gd`) | audio | synthesised at run time, Claude for Nero, 2026-12-07 | studio-owned | clear | n/a | Sines and filtered noise. No recordings, no samples. |
| OD-034 | Sealed note that writes itself (`scripts/warm/note_card.gd`) | design, code | Claude for Nero, 2026-12-07 | studio-owned | clear | n/a | Paper, seal and nib drawn in code. Not Animal Crossing stationery or letter layout. |
| OD-035 | Lamp glow, vignette, motes (`scripts/warm/warm_light.gd`) | code | Claude for Nero, 2026-12-07 | studio-owned | clear | n/a | Gradient textures made at run time. |
| OD-036 | Life panels (`scripts/warm/life_panel.gd`, `life_*.gd`): workbench, chapel shelf, duty desk, hall counter; Rest lamp and Closeness cups | design, code | Claude for Nero, 2026-12-07 | studio-owned | clear with conditions | n/a | Needs as objects, own names. No NSO, Monster Prom or Persona stat names, no OS-window look, no Spiritfarer art. |
| OD-037 | Warm UI facade and tests (`scripts/warm/warm.gd`, `tests/warm_*.gd`) | code | Claude for Nero, 2026-12-07 | studio-owned | clear | n/a | |


## Depth prototypes: licence check against Danganronpa (2026-12-14, Nero asked; web check, not legal advice)

Nero 14 Dec 10:37 UTC asked for depth on the evening page ("Danganronpa was creative") and 10:47 for a licence check
against Danganronpa (Spike Chunsoft). Prototypes in commit 92462c5, behind `Hub.depth_mode` (default flat).
Game ideas and techniques are free to use; the protected part is the specific expression (art, characters, text, music,
UI layout, logos) and the overall look and feel when copied closely (US Copyright Office FL-108; Tetris v. Xio, D.N.J. 2012).
Danganronpa's own description of its look is "2.5D": 2D illustrations of characters and objects placed in a 3D space,
with its own camera work (store listing, Danganronpa V3).

| our piece | what it really is | prior art far older than Danganronpa | too close to Danganronpa? | verdict |
|---|---|---|---|---|
| A: three flat layers (room, her, cut front) sliding with pointer or tilt | multiplane parallax | Disney multiplane camera (1937), parallax scrolling (Moon Patrol, 1982), toy theatre and kamishibai paper sets (19th century) | no: ours is one painted 2D room cut into layers, seen from a fixed front view; theirs is a 3D-modelled room with 2D figures in it and a moving 3D camera | clear |
| A: paper shadows under the cut layers and behind her | drop shadow | standard 2D technique | no | clear |
| A: the view leans in toward what you point at | camera zoom to a point of interest | VN zoom commands (Ren'Py), point-and-click adventures | no, as long as there is no aiming reticle (see below) | clear |
| A: a tap flexes the paper and she glances at it | touch feedback plus look-at | Live2D look-at, OD-031 | no | clear (OD-031's patent condition still applies) |
| B: room softens behind her while she speaks | depth-of-field blur | photography, film, every engine's DoF | no | clear |
| Small things (21 Dec): tap a thing in her room, a pink-pen ring circles it, she glances at it and says a line | look-at hotspots with a character comment | point-and-click adventures ("Look at", Maniac Mansion 1987), Snatcher (1988) and Ace Attorney examine, Ren'Py imagemaps | no, as long as nothing is collected or scored and there is no aiming cursor: nothing hides coins or items, the ring appears only after a tap, in our soft pink pen (not a reticle, not the psycho-pop pink), and the words are never "investigate", "evidence" or "examine" | clear |
| Small things: she glances at one of her things on her own; tap the same thing and you share the moment | idle gaze animation, joint attention | Live2D idle motions, The Sims, every VN's idle blink and glance | no | clear |
| Small things: three quick taps on her and she looks away, flustered | poke reaction | Tamagotchi, home-screen tap reactions in many mobile games | no (and it changes no number: no affection points for tapping) | clear |

What we never add, so the look stays ours (Danganronpa's signature expression): first-person free look around a 3D
classroom; a crosshair or reticle investigation cursor; flat character standees that rotate to face the camera inside a
3D room; rooms that unfold like a pop-up book; hidden collectible coins; its black, white and hot-pink "psycho-pop"
palette or pink blood; its mascot bear, characters, fonts, UI frames, trial screens or terms (Truth Bullets, Nonstop
Debate, Class Trial). No Danganronpa name or comparison in store text or marketing (trademark).
Patents: this web check found no Spike Chunsoft patent on presentation; parallax and depth of field are decades old.
A J-PlatPat / Google Patents search on assignee Spike Chunsoft (and Spike, Chunsoft) stays on the pre-launch list with
OD-031's.

## The evening page: the character is the interface (built 2026-12-07 for all eight)

Nero (18:53 UTC): "Work on new dates' UI/UX." Built from the plan below, first for Clem, Delia, Charlotte and Mara (build v1.3.1), then the same evening for Wilhelm, Martin, Matilda and Aria. The life panels now show only on the list page ("List view").

What the player sees, for every one of them:
- They stand in their own room and take the middle of the page. Everything you can do tonight sits on something of theirs: Clem's chalkboard (OUT for places, IN for help and the game together), Delia's bread tags tied to the loaves and tins, Charlotte's scorched pages on the chalk circle and the shelf, Mara's wrap tape on her medals, on Gerald and on the mat.
- Pointing at an option makes them look at it and react (bright at a favourite place or the game together, dozing at rest, flustered at an open night). A small card says what it is and what it does; it never sits on their face.
- Needs are objects, not bars, with the plain name on hover: Rest is the room's own light (how steadily it burns), Closeness is a pair of their things and how near they sit, Intimacy is small kept things that add up, their two own needs are two objects of their trade. The night is a second, warmer light somewhere in the room.
- A closed night answers in their voice with the first condition still missing ("not yet" on the option, the three conditions on the card). An open night glows, your heart (the same player's heartbeat) beats faster when you point at it.
- The small things (21 Dec, `scripts/warm/nooks.gd`, 77 in the 15 painted places): things in the painting that are not options. Tap one: the paper flexes there, a pink-pen ring circles it, she glances at it and says her line about it (lines go in turn and are remembered across evenings in `save.nooks`; a close line joins at 12 hearts). Left alone she glances at one now and then (not with Reduce motion); tap that same thing within a few seconds and you share the moment. Three quick taps on her and she looks away, flustered. No lens, no counts, nothing to collect. "Show what I can touch" puts a pen dot on each; the N key walks through them.
- Small things that change no number: rest the pointer on their face and they notice; click them for another hello; each room has a toy (Clem's last-orders bell, Rosa's apron, Charlotte's small flame that goes out if you stare, Gerald the sandbag). Keep the pointer still for a few seconds and the room settles (Gerald stops swinging, Charlotte's flame steadies).
- Keys: Tab or the arrows show numbers, 1 to 9 choose, Enter chooses the focused option, Esc goes back. "List view" (top right) switches to the old list page and is remembered (`save.hub_list`); a "Room view" chip there switches back. "Wearing" cycles their outfits. N touches her small things one by one.
- Text size: the words written on their things grow to 1.25 and then stop (they would no longer fit the object); long names widen their slot; the card beside them always uses the full size and names the option at 1.5. High contrast draws focus rings and solid cards. Reduce motion stops breathing, swinging, flicker and fades.

| person | room | options are | Rest | Closeness | Intimacy | own needs (keys) | the night |
|---|---|---|---|---|---|---|---|
| Clem | her counter after last orders | chalk on the board, a slate under the lamp | the hanging lamp | two mugs on the counter | tally on her little slate | the board: jokes tallied (`board`); new places: a dotted route (`places`) | a candle she lights by the counter |
| Delia | her table before the first batch | kraft bread tags on strings | the brick oven | two rolls on the end-crust plate | star rolls on the tray | the batch rack (`batch`); Rosa's plait (`table`) | the lamp up the stairs |
| Charlotte | the spell room, lights low | scorched pages on the chalk circle and the shelf | the lab lamp, steady when rested | two barley cups on the crate | small flames kept in jars | the mana vial (`mana`); practice candles lit small (`flame`) | the hand lantern at the end of the shelf |
| Mara | the training deck after lights-out | wrap tape on medals, Gerald and the mat | the caged deck lamp and floor strips | two pairs of gloves on their pegs | THE LIST, where your name climbs | Gerald swings when she is restless (`still`); letters to Nadir on the bench (`letters`) | warm light under her cabin door |
| Wilhelm | the workbench, lamp still warm | burned oak planks on his coat hooks and the bench | the hanging lamp | two mugs (his big one, yours) | small carved birds on the bench | tools back on the pegboard (`hands`); petals of a brass flower finished one by one (`gentle`) | a warm sliver of light at the door; the hinge is his toy |
| Martin | the chapel alcove, one candle short | altar linen under a candle in each niche, cloth on the rail | the moon in the window slit | two face-down cards, his and yours | kept chips, his sure things | the hourglass of his quiet hour (`quiet`); votives lit for his people, and the bell (`flock`) | every niche candle dims but the one by his hand; the two-headed coin is his toy |
| Matilda | the duty desk, last shift nearly done | index slips pinned on her board, in a grid that loosens with closeness | the desk lamp, steady when rested | two mugs, nearer as you grow closer | folded notes kept in a tin | the roster with ticks and a DONE stamp (`orders`); picks oiled bright and boots laced by the door (`kit`) | the desk lamp goes out, the lantern by the door is lit; her pen click is the toy |
| Aria | the hall after closing | brass-ruled velvet labels under posters on the far wall; the empty floor is "In Step" | the chandelier and the master switch | two barley cups on the counter | ticket stubs on the spike | the clock's rose wedge of an evening kept for herself (`timeoff`); the treaty-notes pile that shrinks (`notes`) | the door sign turns to CLOSED, the hall dims and one lamp lights over the counter; the service bell is the toy |

Figures: a painted figure is used as it is (Clem, Delia, Wilhelm, Martin, Matilda, Aria: the same art as the date screen; all six still read youthful and wait for the art desk's adult repaint). A flat "art coming" placeholder (Charlotte, Mara, OD-026) is treated as no figure, and the room draws its own stand-in: a faceless adult shadow lit by the room's lamps (`hub_standin.gd`). The cut is measured, not named: a 46 x 100 sample of a painting has 1,200 to 2,000 colours, a placeholder 137 to 187; under 500 counts as a placeholder. The adult repaint replaces the PNGs and appears with no code change.

### Files

| file | what |
|---|---|
| `scripts/warm/hub.gd` | the page: top bar, options, need spots, hover card, figure, heart, keys. Emits only: `go_out(place)`, `care("help"/"rest")`, `minigame`, `night`, `outfit(id)`, `back`, `list_view`, `sound(name, pitch)` |
| `scripts/warm/hub_room.gd` | base of a room: two paint passes, `layout()`, `need_spots()`, `person()`, `person_lights()`, `touch()`, paint helpers, `need_v(key)`, `own_v(slot)` |
| `scripts/warm/rooms/room_<id>.gd` | one room per person: palette, option style, where things sit, the lines only they say |
| `scripts/warm/hub_option.gd` | one option drawn as chalk, tag, page, tape, burned (Wilhelm), cloth (Martin), index (Matilda) or brass (Aria); mouse, focus, number keys; a blocked option still explains itself |
| `scripts/warm/hub_figure.gd` | painted figure or the stand-in; breathing, lean, mood cross-fade, "noticed"; room light clipped to the figure |
| `scripts/warm/hub_standin.gd` | the stand-in adult shadow (poses hips, cup, table, bar; hair bun, beret, pinned, ponytail) |
| `scripts/warm/warm.gd` | `hub(id) -> bool`, `hub_ctx(id)`: builds the page from the game's data and connects it to main's own functions |

Hook (agreed with the build thread, 19:06 UTC): one line in `main._pick_place`, right after `_clear()`: `if warm.hub(id): return`. `warm.hub` reads `D.CAST`, `D.PLACES`/`PLACE_ORDER`, `E.CARE`, `MINI`, `N.defs/get_needs/gate/conditions/nights/opps`, `O.list/label/path`, `_outfit_of`, and calls `_start_date`, `_start_care`, `_minigame`, `_start_night`, `_set_outfit`, `_pick_date`. It writes only `save.hub_list`. Optional per person: `const HUB` in `scripts/extra/<id>.gd` overrides the room's lines (`hello` [..], `open`, `closed`, `caught` [..], `still`).

Room lines are UI copy taken or adapted from Starchasers canon (`story/talk/dw_clem.txt`, `dw_delia.txt`, `charlotte.txt`, `mara.txt` and their heart, unfade and romance files), read first-hand in a read-only clone. The lines for Wilhelm, Martin, Matilda and Aria are new, written from this game's own data (`scripts/extra/<id>.gd` needs, care and dates).

### Tests

- `tests/warm_hub_test.gd` (headless, `-- --shot`): through the real `main`: Clem's page, one option per place, numbers, blocked night shows the first missing condition and starts nothing, Tab focus and number hints, List view and Room view, open night by number key, Help, a date at her favourite place, Aria opens her own room, Esc; all eight open their rooms with the right figure; layout of every room at text 1.0, 1.25 and 1.5, night open and closed (on screen, clear of the face, names fit, no two options overlapping more than a fifth).
- `tests/warm_hub_live.gd` (xvfb): pictures inside the real game, `/tmp/hub_live_<id>_{a,b}.png`, the list view and text 1.5 with high contrast.
- `tests/warm_hub_shot.gd` (xvfb): each room alone with stand-in data (`tests/warm_hub_stub.gd`).
- Passing on the merged branch: route, play, night, story, last_night, outfit, place_exit, warm_choices, warm_fx, warm_life.

### Decisions (Claude's calls, Nero away)

- Flat placeholders give way to the room's stand-in on this page only; the date screen keeps the build thread's figures.
- The list page stays one click away and is remembered, so nobody is stuck with a page they find harder to read.
- No new fonts: Caveat for chalk and pages (and Martin's linen), Cinzel for Delia's tags and Aria's brass labels, a heavier Nunito in capitals for Mara's tape, Wilhelm's planks and Matilda's index slips.
- The room ideas in `/mnt/project-files/jamjars/cq-our-place/redesign/` were followed where they fit the game's real options (go out, help, rest, the game together, the night). Where a plan option does not exist in the game (Aria's "tease", Matilda's "ask how she is"), the object stays as set dressing (the bell, the photo on the board).
- Words on objects stop growing at text 1.25; the card carries the larger size.

### Register rows (studio register LIC-042, LIC-043)

| id | asset | kind | source | license | status | into AI | notes |
|---|---|---|---|---|---|---|---|
| OD-038 | Evening page (`scripts/warm/hub.gd`, `hub_option.gd`, `hub_figure.gd`, `hub_room.gd`, `warm.gd` `hub`) | design, code | Claude for Nero, 2026-12-07 | studio-owned | clear | n/a | Ideas only from the research table above (character-home hub, options around a reacting person, the interface as an object from their life, kept objects). No layout, shape, name, icon or palette copied; no screenshot of another game used. |
| OD-039 | Rooms for Clem, Delia, Charlotte, Mara (`scripts/warm/rooms/`) | design, code | Claude for Nero, 2026-12-07; objects from Nero's Starchasers canon | studio-owned | clear | n/a | Drawn in code. The bell, the board, Rosa's apron and plait, the misc. jar, the giant match, Gerald, THE LIST, letters to Nadir are Starchasers canon. |
| OD-040 | Stand-in adult figures (`scripts/warm/hub_standin.gd`) | design, code | Claude for Nero, 2026-12-07 | studio-owned | clear | n/a | Faceless flat shadows, drawn in code; placeholders until the art desk's adult repaint. |
| OD-041 | Room lines (hello, open, closed, caught, still, toy lines in each room) | text | adapted from Starchasers canon talk files (Nero's) | studio-owned | clear | n/a | Override per person with `const HUB` in `scripts/extra/<id>.gd`. |
| OD-042 | Rooms for Wilhelm, Martin, Matilda, Aria (`scripts/warm/rooms/`) and option styles burned, cloth, index, brass | design, code | Claude for Nero, 2026-12-07; objects from this game's own data | studio-owned | clear | n/a | Drawn in code, no images. Generic objects (pegboard, coat hooks, chapel niches, cork board, padlock, chandelier, service bell, posters with no text). No layout, name or look of another game. |
| OD-043 | Room lines for Wilhelm, Martin, Matilda, Aria | text | Claude for Nero, 2026-12-07 | studio-owned | clear | n/a | New lines in each room's `look()`; override with `const HUB`. |
| OD-044 | Talks about things near them, diary entries and talks (`keepsakes.gd`, `diary_text.gd`) | text | Claude for Nero, 2026-12-07; from Nero's Starchasers canon (guest book, apron, flat stone, key, quilt, Hedda, Rosa's tin, wheat pin, beret, bucket, Nadir's letters, THE LIST) | studio-owned | clear | n/a | New writing in their canon voices. Nothing explicit; nights written the morning after. |
| OD-045 | Diary screens and the sneak (`diary.gd`, `talk_card.gd`) | design, code | Claude for Nero, 2026-12-07 | studio-owned | clear | n/a | Drawn in code. Reading someone's diary is a common story idea; footsteps gauge, distractions and handover are our own; no layout or look of another game. |
| OD-046 | Night covers and shore places (`night_places.gd`, `door_night.gd` covers, `shore.gd`, `assets/scenes/greybox_*.png`) | design, code, image | Claude for Nero, 2026-12-07 | studio-owned | clear | n/a | All drawn in code or made by script (PIL) as placeholders; no third-party images. Painted backgrounds come later from the art desk with their own rows. |
| OD-048 | Door-night bounce sound ("bump" pof + "flick", `warm_sfx.gd`, `door_night.gd` `_bounce_sound`) | sound, code | Claude for Nero, 2026-12-08 | studio-owned | clear | n/a | Synthesised at runtime from sine and noise; no samples or recordings. Checked against Needy Streamer Overload (Nero 23:25): its music (Aiobahn, peposoft) and its Windose UI sounds are the publisher's recordings, so none are copied, sampled or imitated note for note; only the shared idea of short, cute, bright UI blips is used, which is not protectable. Our own five-note step for the flicks. |
| OD-049 | Each person's night sounds: tuned thuds (`bump_low/_spring/_firm/_warm`), backgrounds (`chimes`, `rain`, `stove`, `surf`, `spring`), morning sounds (`kettle`, `glass`, `match`, `rope`) in `warm_sfx.gd`; `door_night.gd` THUD_OF / LOOP_OF / MORNING_SFX / LAST_WORDS | sound, code | Claude for Nero, 2026-12-09 | studio-owned | clear | n/a | All synthesised at runtime from sine and noise, no samples or recordings, same basis as OD-048. Generic everyday sounds (rain, a kettle, a match), nothing taken from another game. Aria stays the v7 baseline (her sea, bump and bell). |

## The screen is the place (Nero, 2026-12-07 22:11 onward; started)

Plan: https://claude.ai/artifact/HHLu34fZvEvbfXvr4psCMw. Each person is three places, one need each: their life (help, the game together, their two own needs), their rest (rest; the night; intimacy) and together (closeness; the way out to the ship's places). The thing in the picture is the button. Imbalance pays off and balance gets the plain ending (Nero 22:20); the diary is sneaked first, then shared (Nero 22:15).

Built so far (greybox until the art desk paints `assets/scenes/<id>_<scene>.png`, 1920 x 1080, empty of people and words):
- `scripts/warm/scenes.gd`: names of the three places and their things per person, and one shared layout per kind of place.
- `scripts/warm/scene_room.gd`: draws a place (painting or greybox), its things, the ship's places written on the board, the doorways to the other two places. Lines, palette and stand-in still come from `rooms/room_<id>.gd`.
- `hub.gd`: options only where the place has them; `move` options walk between places (`go_to`), remembered in `save.hub_scene`. `hub_option.gd` style `spot`: a breathing ring at rest, a glowing edge and a name tag when pointed at.
- `scripts/door_night.gd` (agreed with the build thread): a rhythm per person (`RHYTHM`), 2 to 5 phases by `fullness` (closeness most, then rest and their life, then intimacy; read from the save when not set), talk balloons in the lulls (`LULL_LINES`), the same fast last phase for everyone with medium bounces, then a slow fade to white (Nero 22:28, 22:31). Hearts come only from the room: the gap, the keyhole, the hinge side (Nero 22:35). Skip, reduced motion and the safety rules unchanged.
- Tests: `tests/warm_hub_test.gd` (three places, walking, remembered place, every place at text 1.0/1.25/1.5), `tests/door_rhythm_test.gd` (`-- --shot` for pictures).

First prototype (Nero OK'd Claude's picks "up to the first prototype", 23:02 UTC; setting from 23:11: the whole crew is on vacation at a seaside resort with hot springs, so the three places are resort places):
- `scripts/warm/keepsakes.gd` + `talk_card.gd`: one thing near them in each place (the six women first). Touch it: a short talk with a memory, from their canon. Gives no hearts, changes no need; heard talks in `save.keepsakes_seen`.
- `scripts/warm/diary.gd` + `diary_text.gd`: at the end of each day they write (main hooks `warm.diary_beat` before `_result_card`); after a night, a second entry in the morning light. Before trust they tuck it away (the hiding spot is named); in their rest place you can sneak a read: footsteps fill faster the longer you stay, three distractions (each once, each weaker), put it back any time. Seen: closeness -10 (`N.nudge`), a short honest talk, locked three evenings. Closeness 80 + 8 hearts: the handover, then it opens freely. Entries change with a need at 15 or less (worried; after three evenings, coping) or 90+ (once per need, `save.overflow`). Save: `save.diary[id]`.
- `scripts/warm/shore.gd`: their own seaside spot and hot spring on the go board (7 slots). main reads every date place through `warm.place(id, place)` / `warm.place_line(id, place)`, so the five places are unchanged and the two new ones use `assets/scenes/<id>_<seaside|springs>.png` or the greyboxes.
- `scripts/warm/night_places.gd` + `door_night.gd`: once a night is open it can happen in their life place, together place (door, or by the sea, or at the springs) or rest place; `save.night_place[id]`. 40 variations as data: cover (door, cloth, shutter, steam, water), sign, set (resort, beach, hills), the place's own particles on top of the hearts. Hearts still come from where they are hidden. Nothing behind a cover is drawn.
- Painted door night (art desk, LIC-044, 8 Dec): `assets/night/` (wall, door, both sign faces, PROVENANCE.md). `door_night.gd` uses them when present: the painted wall behind every indoor variation, the painted door for `door` covers, the painted card for DO NOT DISTURB / GOOD MORNING (other words stay on the code-drawn card, hung from the painted hook). Without the files the code-drawn night is unchanged.
- Tests: `tests/warm_prototype_test.gd` (`-- --shot`: talk, beat, sneak, caught, seaside, night choice), `door_rhythm_test.gd` checks all 40 variations.
- Delia and Clem on the Sonnet canon (8 Dec, after the build thread's v1.7 rewrite of `scripts/extra/delia.gd` and `clem.gd`; Our Place is an "after the tour" side story, so both are dates here). Need keys: Delia `forks`, `gardens`; Clem `board`, `job`. Delia: the dock garden at dawn, the fountain court, her room by the sea wall; Clem: the bar after closing, the bar terrace, the back room two steps down. Lines, toy lines, keepsakes, diary, shore spots and night covers rewritten from their canon; door nights gained a `notes` particle (little music notes) for Delia. Their old bakery and galley life panels (`life_delia.gd`, `life_clem.gd`) are removed, so the List view uses the game's own needs panel for them.
- Background list for the art desk (8 Dec): `/mnt/project-files/jamjars/cq-our-place/warm-ui/backgrounds-spec.md` (five per person: life, together, rest, seaside, springs; boxes for every interactive thing in the 1920 x 1080 frame).

Licence: same reading as OD-038..043 and LIC-041; the Needy Streamer Overload check is in the plan (clear: shared idea only, no look, names, desktop or stats window). Rows OD-044..046 below.

## Redesign: the character is the interface (plan, 2026-12-07; built for the four new dates, see above)

Nero's review (17:45 to 17:46 UTC): the four life panels are "bad prototypes". "Shouldn't characters be part of that interface? Research, and make them more mature. You can do the button layout, style, palette, and delay image creation." So the life panels (`life_panel.gd`, `life_*.gd`, row OD-036) are to be replaced, not polished.

Decided by Nero (decision card, 17:56 UTC): "more mature" covers both the screens (calmer, adult tone) and the look of the four people on them (clearly adult styling and poses, Aria above all). The screens are designed now; the people are repainted later by the art desk, with Nero's sign-off on the images.

### Research (limits first)

One search pass by a research helper. The two article pages it tried to open were blocked by this session's network settings, so every fact below rests on search-result summaries, not on pages read in full. Points marked (ours) are our own judgement, not a source. Nothing usable was found on what makes a romance interface read as adult instead of cute.

| Pattern | What we take (the idea only) | What we do not take | Source |
|---|---|---|---|
| The character's home is the hub | Options are things done together in their room, not a list | Any game's room, furniture, 3D look, names | Love and Deepspace store listing (marketing copy): https://apps.apple.com/gb/app/id6443467666 |
| One identity colour, strict composition | One colour per person, the pose anchors the layout, test legibility early | Red, black and white scheme, cut-out lettering, star shapes | Persona 5 (Atlus talk, as reported): https://www.pcgamer.com/games/rpg/persona-series-director-says-atluss-flashy-menus-are-actually-really-annoying-to-design |
| Options around a reacting person | Every option gets a visible reaction, every person has a different option set | Tea-table staging, topic wording, result labels | Fire Emblem: Three Houses tea time: https://www.rpgsite.net/feature/8778-fire-emblem-three-houses-tea-party-guide-tea-time-answers-favorite-tea-and-the-tea-for-two-quest |
| The interface is an object from their life | The screen is something this person owns and uses | Messenger skin, chat layout, emblems | Mystic Messenger: https://sidequest.zone/2018/05/01/mystic-messenger-trash-intimacy-in-gameplay/ |
| An action instead of a choice list | Care shown through a small task | Bar layout, drink names, pixel frame | VA-11 HALL-A (search summary of a Game Developer article) |
| Adult tone through pace (ours) | Calm pacing, night light, adult talk; not explicit content | Cafe staging, cast | Coffee Talk review: https://www.pushsquare.com/reviews/ps4/coffee_talk |
| The relationship kept as objects | The objects are the record; each need stated in the person's own terms | Keepsake designs, heart rows, codex layout | Hades: https://www.rpgsite.net/feature/10266-hades-nectar-guide-who-to-gift-nectar-to-for-keepsakes |

Licence reading: ideas and mechanics are free to use; every layout, shape, name, icon and palette here is new, and no screenshot of another game is used as reference or sent to an image tool. This is general guidance, not legal advice.

### The plan

Layouts, palettes and type per person are specified in `/mnt/project-files/jamjars/cq-our-place/redesign/` (README.md, wilhelm.md, martin.md, matilda.md, aria.md), written by the thread "Plan Our Place screens per character". This section adopts those files as the layout source so there is one plan, and adds what the game and the warm code need.

Shared grammar (the common threads):
- The person stands or sits in the middle of the 1280x720 page and takes the largest area. The 590x590 panel at (650, 70) and the left-hand button column both go.
- Every option sits on something in their space. Hovering an option makes them glance at it; choosing it gets a visible reaction (`warm_portrait.gd` `react`).
- A need is read on the person and their objects (posture, light, the thing itself), with the plain name on hover. No bars, no percentages.
- The gate is spoken by the person in their own words; the list of conditions appears on hover, not as a checklist.
- Mature tone: low-saturation palette with one warm accent per person, slow ease-out motion, no bounce, no sparkles, no decorative hearts, straight plain type. Handwriting only for the person's own hand.
- Kept from the warm UI: blush, the player's heartbeat, lamp light, tap / hold / drag gestures, sounds, the sealed note.

What each page must carry (the real options in `main.gd` `_pick_place` today), mapped per person:

| Option in the game | Wilhelm, workbench | Martin, chapel alcove | Matilda, duty desk | Aria, hall counter |
|---|---|---|---|---|
| Go out (each place, favourite marked) | tags on the coat hooks by the door | candles in the wall niches | slips pinned on the board | posters on the far wall |
| Help (care) | the unrolled tool roll | the folded cloth | the stack of folders | the guest book |
| Let them rest (care) | the lamp on its hook | the window slit with the moon | the desk lamp switch | the hall lights' switch |
| Do something together (once a week) | the half-finished carving | the open book on his knee | the cold mug | the empty floor |
| Spend the night (gated) | workshop door, a sliver of light | all candles dim but one | lamp off, notes fall out of grid | sign turned to Closed |
| Own needs (from `needs.gd`) | hands, gentle | quiet, flock | orders, kit | timeoff, notes |
| Shape of an option | label burned into wood | cloth panel, stitched edge | tabbed index label | text with a brass dot |
| Accent | lamp amber #e09a3e | candle gold #d9a441 | warm tea #c97b4a | rose #d9757e |

Differences from the redesign files, to settle before building:
- Their option names (Talk, Gift, Confess, Tease, Dance) were guesses written without reading the game. The table above uses the options that exist. New options would be a rules change, which belongs to the build thread.
- Fonts: the game ships Cinzel, Nunito and Caveat (OFL, already in the register). The files propose six more (Cormorant Garamond, Inter, Spectral SC, IBM Plex Serif and Mono, Playfair Display). Recommendation: build with the three we have and add at most one display face per person once Nero has seen the pages, each with a register row first.
- Character readings in those files are Claude's guesses and need Nero's eye, Martin's most of all.

### Build order (next session)

1. `scripts/warm/hub.gd` (shared grammar: anchors, glance, hover text, gate in their voice) and `hub_<id>.gd` for the four, drawn in code with a flat silhouette where art is missing. `_pick_place` belongs to the build thread, so the swap is one hook line agreed with them, with the current page as fallback.
2. Tests `tests/warm_hub_test.gd` (every option reachable by mouse and keys, gate closed and open) and four screenshots for Nero.
3. After Nero picks a direction: a brief to the art desk for adult-proportioned figures and the four rooms, under the Switchboard lock, each with a provenance line.
4. Retire `life_panel.gd` and its wrappers once the hubs are in a build; mark OD-036 as removed and add rows for the hubs and any new font.

Status: built for all eight (section "The evening page" above; `hub_<id>.gd` became `rooms/room_<id>.gd`). Left: retire `life_panel.gd` once the build thread agrees the list page can lose the panels (OD-036), and the art desk brief for adult figures after Nero has seen the rooms.
