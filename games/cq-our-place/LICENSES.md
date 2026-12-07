# Contrary Quest: Our Place: licences and provenance

Every asset, where it came from and whether it may go into AI. Starchasers rows point at `rectornero/starchasers` LICENSES.md (checked 2026-12-07 at commit 525410b) and the studio inventory `jamjars/REUSABLE-ART.md`.

| id | asset | kind | source | licence | status | into AI | notes |
|---|---|---|---|---|---|---|---|
| OP-001 | Godot Engine 4.5.1 | engine | godotengine.org | MIT | clear | n/a | Credit in the credits screen. |
| OP-002 | Crew poses `assets/crew/{nero,laura,charlotte,aria,zephir,mara,matilda}_*.png` | images | Starchasers `assets/art/sheets/*.png` (approved v3 redesign, 11 Nov), cut by `tools/cut_crew.py` | AI output, Nero's (SC-101, SC-305) | clear with credit | allowlist only | Keep "Original designs of the crew from the Popular Fantasy Character Pack, (C) Yutaro Tsuyuki" in credits (REUSABLE-ART row 11). Never the OLD looks (SC-304). |
| OP-003 | Lucene poses `assets/crew/lucene_*.png` | images | Starchasers showcase artifact JxStQfPz4TAuhrBMmSg6DH `img/crew/lucene.webp` (Starchasers `assets/art/banners/lucene.png` family) | AI output, Nero's (SC-102/103) | clear | allowlist only | Lucene is an original character (10-11 Nov), not pack-derived. |
| OP-004 | Face busts `assets/faces/*.png` | images | Starchasers showcase artifact `img/face/*` (v3 looks), circle-cropped by `tools/cut_crew.py` | AI output, Nero's (SC-103) | clear with credit | allowlist only | Same credit as OP-002. |
| OP-005 | Rooms `assets/rooms/{ourplace,galley,bridge,engine,beach}.jpg` | images | Starchasers `assets/story/bg_px/{hold,galley,bridge,engine,beach_night}.png` | AI output, Nero's (SC-104) | clear | allowlist | Resized to 1280x720. |
| OP-006 | Room `assets/rooms/gardens.jpg`, postcards `assets/decor/postcard_*.jpg`, `print_aurora_balcony.jpg` | images | Starchasers `assets/story/sonnet/*.jpg` | AI output, Nero's (SC-104) | clear | allowlist | Replaced Dimwick art (REUSABLE-ART row 16). |
| OP-007 | Props `assets/decor/prop_*.png` | images | Starchasers `assets/props/` | AI output, Nero's (SC-107) | clear | allowlist | Pixel props, drawn at 3x nearest. |
| OP-008 | Items `assets/decor/{keepsake,wish,gear}_*.png` (incl. Mara's gloves, the guard badge) | images | Starchasers `assets/items/` | AI output, Nero's (SC-117) | clear | allowlist | Resized to 192 px. |
| OP-009 | Music and UI sounds `assets/audio/*` | audio | Starchasers `assets/music/music_home.ogg`, `music_bridge.ogg`, `music_break.ogg`, `music_halcyon.ogg`, `assets/sfx/ui_*.wav`, `amb_chime.wav`, `artache_jingle.ogg` | in-house synth (SC-201, SC-202, SC-010) | clear | n/a | Credit "Dawn horizon motif: Artache". |
| OP-010 | Fonts Oxanium, Nunito, Caveat `assets/fonts/` | fonts | Starchasers `assets/fonts/` (google/fonts) | SIL OFL 1.1 | clear | n/a | OFL texts shipped beside them. |
| OP-011 | Guide cat drawing, UI panels, lanterns | code | `scripts/main.gd` | ours | clear | n/a | Drawn in code, no AI, no references. |
| OP-013 | Gacha look `assets/ui/*` (cards, sigils, panels, buttons, stall scenes) | code | `tools/make_ui.py`; stall scenes composed from OP-002 rooms (galley, Sonnet gardens) and OP-001 crew poses (Aria, Laura) | ours + the source rows | clear | n/a | Awning, sign plank, cards and sigils drawn in code; no AI, no references. Keep the Tsuyuki credit for the crew poses. |
| OP-014 | Voice blips (talk tone) | audio | `scripts/main.gd` `_make_blip()`, a sine made at run time | ours | clear | n/a | No recordings, no samples. |
| OP-012 | All words in `scripts/data.gd` | text | written by Claude for Nero, 2026-12-07 | Nero's | clear | yes | JJ-only lore; Starchasers canon facts reused without changing them. |

No GPT Images were used for this jar, so no provenance lines and no Switchboard lock were needed.
