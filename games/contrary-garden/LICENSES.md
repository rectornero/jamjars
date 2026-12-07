# Licenses

| id | asset | kind | source | license | status | into AI | notes |
|---|---|---|---|---|---|---|---|
| CG-001 | Godot Engine 4.5.1 | Engine | godotengine.org | MIT | clear | n/a | Credit in about screen when there is one. |
| CG-002 | Metal Mania | Font | Google Fonts (Open Window) | SIL OFL 1.1 | clear | n/a | `assets/fonts/OFL-MetalMania.txt` |
| CG-003 | New Rocker | Font | Google Fonts (Pablo Impallari) | SIL OFL 1.1 | clear | n/a | `assets/fonts/OFL-NewRocker.txt` |
| CG-004 | Inter | Font | Google Fonts (Rasmus Andersson) | SIL OFL 1.1 | clear | n/a | `assets/fonts/OFL-Inter.txt` |
| CG-005 | chord, riff, slam, ambient, frost (.wav) | Sound | Synthesised in code by Claude for Nero, 2026-12-07 (`tools/make_audio.py`) | Studio-owned | clear | allowlist | No samples. |
| CG-006 | Concept art v1 (key art, gameplay mock, Eternal Void daisy) | AI image | GPT Images on Nero's ChatGPT account, 2026-12-07, text prompts only | OpenAI terms: output belongs to the user | clear | yes | Mood only, not in the build. Studio copies in the shared folder `spinoffs/hands-off/concept-art/`. |
| CG-007 | All code, plant drawings and effects | Code | Written by Claude for Nero | Studio-owned | clear | allowlist | |
| CG-008 | Plant and flower data, sub-genre flavour, plant talk and Perfect Plant lines | Text | Written by Claude threads for Nero (lore, look, sub-genre threads), 2026-12-07 | Studio-owned | clear | allowlist | Real band names appear only in design notes (`metal-genres.json` refs), never in the game. |
| CG-009 | Perfect Plant mechanic | Design | Genre idea (incremental clicker); ritual names and text original | Studio-owned | clear | n/a | Nothing taken from Cookie Clicker, Cow Clicker or other games. |
| CG-010 | Plant and flower concept sheets v1 and v2 (11 each) | AI image | GPT Images on Nero's ChatGPT account, 2026-12-07, text prompts only (JJ art thread); provenance in `/mnt/project-files/jamjars/contrary-garden/concept-art/plants/v2/PROVENANCE.md` | OpenAI terms: output belongs to the user | clear | yes | Reference only, not in the build. No uploads, no third-party art, no artist, game or band named. |
| CG-011 | (retired 7 Dec, not in the build) Pixel sprites (11 species, all forms and animations, faces on), Fury thorn crown, evolution FX, icons, garden tileset | Image (code) | Drawn in code by Claude for Nero, 2026-12-07 (`tools/pixkit.py`, `plantart.py`, `make_sprites.py`). Concept sheets used only as a visual reference by eye. | Studio-owned | clear | allowlist | Studio register LIC-032. Fury crown follows the LIC-031 design check. |
| CG-012 | Cut-in busts (11 painted busts, 6 Fury variants, 640x360) | AI image, derived | Cropped in code from the v3 concept sheets with faces (art thread, GPT Images, text-only prompts; `tools/make_cutins.py`); Fury variants add a code-made red grade, rim light, eye flare, thorn crown and sparks. Provenance in `assets/cutins/PROVENANCE.md`. | OpenAI terms: output belongs to the user; edits studio-owned | clear | yes | Studio register LIC-033. First AI-made art in the build. All 11 have faces (v3). |
| CG-013 | Shout-Off shouts, stage lines and judge verse lines (`scripts/shout_lines.gd`) | Text | Written by the Claude lore thread for Nero, 2026-12-07 | Studio-owned | clear | allowlist | Original, teen-rated; no real lyrics or band names. |
| CG-014 | Shout-Off songs, hit chords, crack and crowd sounds | Audio | Synthesised in code by `tools/make_audio.py` (Claude), 2026-12-07 | Studio-owned | clear | n/a | No samples. |
| CG-015 | Painted small models (6 plants x 6 forms, 5 flowers bud and bloom) and painted tileset (12 tiles, hedge and fence strips, stone and grave objects) | AI image | GPT Images on Nero's ChatGPT account, 2026-12-07, text prompts only, under the Switchboard lock; sheets and provenance in `/mnt/project-files/jamjars/contrary-garden/concept-art/models-v4/`. Cut in code (`tools/cut_models.py`, `tools/cut_tiles.py`); stone and grave backgrounds removed with rembg (MIT). | OpenAI terms: output belongs to the user | clear | yes | Studio register LIC-035. Replaces CG-011. |

## UI overhaul (UI thread, 7 Dec 2026)
- `assets/ui/*.png` (buttons, panels, sigils): the look thread's code-drawn kit (look/ui, LIC-032), downscaled to 1x and trimmed by Claude. No AI, no third-party art.
- `assets/ui/icons/*.png`: gesture and Shed icons drawn by Claude as SVG in code (source: /mnt/project-files/jamjars/contrary-garden/ui-overhaul/mockups/src/index.html). No AI, no third-party art.
