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

## Redesign: the character is the interface (plan, 2026-12-07, not built yet)

Nero's review (17:45 to 17:46 UTC): the four life panels are "bad prototypes". "Shouldn't characters be part of that interface? Research, and make them more mature. You can do the button layout, style, palette, and delay image creation." So the life panels (`life_panel.gd`, `life_*.gd`, row OD-036) are to be replaced, not polished.

Reading taken for "more mature": both the screens (calmer, adult tone) and the look of the four people on them (clearly adult styling and poses, Aria above all). The screens are designed now; the people are repainted later by the art desk, with Nero's sign-off. If Nero meant only one of the two, the plan below still holds.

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

Status: nothing in this section is built. No mockups were made today.
