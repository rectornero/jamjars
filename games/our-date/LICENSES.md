# Licenses: Contrary Quest: Our Date

Every asset here is copied from `rectornero/starchasers` (main at 525410b) and checked against its `LICENSES.md` and the studio inventory `/mnt/project-files/jamjars/REUSABLE-ART.md` (2026-12-07). Nothing was sent to any AI tool for this jar, and no new AI images were made.

Warm UI (2026-12-07, studio LIC-040): rows OD-030 to OD-037 and the prior-art check for the tactile choices, blushing portrait, heartbeat, sealed note, lamp light, life panels and code-made sounds are in `WARM-UI.md`. All drawn or synthesised in code; no new third-party assets.

| id | asset | kind | source | license | status | into AI | notes |
|---|---|---|---|---|---|---|---|
| OD-001 | Godot Engine 4.5.1 | engine | godotengine.org | MIT | clear | n/a | Credit in the credits screen. |
| OD-002 | Jam Jars kit (`addons/jj_kit`) | code | written by Claude for Nero, 2026-12-07 | studio-owned | clear | allowlist | Synced from `kit/` by `tools/sync_kit.py`. |
| OD-003 | Game code and words (`scripts/`, all dialogue) | code, text | written by Claude for Nero, 2026-12-07 | studio-owned | clear | allowlist | Characters' traits from Starchasers canon; scenes are new. |
| OD-010 (studio LIC-036) | Crew figures, 4 moods (`assets/figures/{aria,matilda,wilhelm,martin}_*.png`) | images | Starchasers `assets/story/figures_px/` | AI output, Nero's (SC-103); v3 redesign (SC-101, SC-305) | clear with conditions | allowlist | Inventory row 11: v3 looks only. Checked visually against the v3 banner splashes (SC-305): same designs. Credit line "Original designs ... Popular Fantasy Character Pack, (C) Yutaro Tsuyuki" kept in credits until Licensing confirms. |
| OD-011 | Crew banner splashes (`assets/art/banner_*.jpg`, downscaled) | images | Starchasers `assets/art/banners/` | AI output, Nero's (SC-305, v3) | clear with conditions | allowlist | As OD-010. |
| OD-012 | Backdrops: bridge, dock, galley, hall, beach, beach_night (`assets/bg/`, downscaled) | images | Starchasers `assets/story/bg_px/` | AI output, Nero's (SC-104) | clear | allowlist | No Dimwick art (inventory row 16). |
| OD-013 | The ship (`assets/art/ship.png`, downscaled) | image | Starchasers `assets/art/ship.png` | AI output, Nero's (SC-102) | clear | allowlist | Used in Lights Out. |
| OD-014 | Music: `music_home`, `music_tender`, `music_lantern` | audio | Starchasers `assets/music/` | synthesised in house (SC-201) | clear | allowlist | |
| OD-015 | Fonts: Cinzel, Nunito, Caveat | fonts | Starchasers `assets/fonts/` (Google Fonts) | SIL OFL 1.1 | clear | n/a | `assets/fonts/OFL-*.txt` shipped. |
| OD-016 | App icon (`icon.png`) | image | drawn by script (heart curve and dots), Claude | studio-owned | clear | allowlist | |
| OD-020 (studio LIC-037) | "Lights Out on the Contrary" off-screen device | design | Claude for Nero, 2026-12-07, after Nero's brief | studio-owned | clear | n/a | Checked against Needy Streamer Overload (WSS Playground / Xemono, 2022) and other dating games. The cutaway-to-imply-intimacy idea is a long-standing convention and not protectable; we copy none of NSO's expression (OS-window frame, pink pixel UI, characters, sounds, timing). Ours: exterior ship shot, rose porthole, heart constellation, star-hearts, the Pigeon gag, a Ship's Log stamp, all drawn in code. |
| OD-022 (studio LIC-039) | Warm Night sequence, Closer hands beat, Ship's Log book frame | design/code | Claude for Nero, 2026-12-07 | studio-owned | clear | n/a | Checked vs Needy Streamer Overload: only the genre convention (cut away, gentle motion, hearts) is shared; expression is ours (cabin painting, lamp, per-character objects, log book). Closer frames hands and a lamp, never a face close-up. Replaces OD-020 in play (lights_out.gd kept, unused). |
| OD-023 (studio LIC-041) | 'Do Not Disturb' door night (scripts/door_night.gd) | design/code | Claude for Nero, 2026-12-07 | studio-owned | clear | n/a | Avoids NSO's empty-room-with-shaking-screen-and-hearts combination: we show the closed door from the corridor, a swinging sign, hearts from under the door, a passing crewmate's reaction (verified adults only), and a Ship's Log morning card. Code-drawn. |
| OD-021 | Names "Contrary Quest", the crew, the Interstellar Pigeon, Halcyon, the Summoning Hall | names | Nero's own canon | Nero's | clear | n/a | Title name check not done (prototype). |

## Evenings with the crew (ported from Contrary Quest: Our Place)

Rows from `games/cq-our-place/LICENSES.md` (checked 2026-12-07 against `rectornero/starchasers` LICENSES.md and `jamjars/REUSABLE-ART.md`), with paths moved under `assets/place/` and `scripts/place/`. The cutting and drawing tools stay in `games/cq-our-place/tools/`. Friendship layer only: no romance lines.

| id | asset | kind | source | licence | status | into AI | notes |
|---|---|---|---|---|---|---|---|
| OP-001 | Godot Engine 4.5.1 | engine | godotengine.org | MIT | clear | n/a | Credit in the credits screen. |
| OP-002 | Crew poses `assets/place/crew/{nero,laura,charlotte,aria,zephir,mara,matilda}_*.png` | images | Starchasers `assets/place/art/sheets/*.png` (approved v3 redesign, 11 Nov), cut by `games/cq-our-place/tools/cut_crew.py` | AI output, Nero's (SC-101, SC-305) | clear with credit | allowlist only | Keep "Original designs of the crew from the Popular Fantasy Character Pack, (C) Yutaro Tsuyuki" in credits (REUSABLE-ART row 11). Never the OLD looks (SC-304). |
| OP-003 | Lucene poses `assets/place/crew/lucene_*.png` | images | Starchasers showcase artifact JxStQfPz4TAuhrBMmSg6DH `img/crew/lucene.webp` (Starchasers `assets/place/art/banners/lucene.png` family) | AI output, Nero's (SC-102/103) | clear | allowlist only | Lucene is an original character (10-11 Nov), not pack-derived. |
| OP-004 | Face busts `assets/place/faces/*.png` | images | Starchasers showcase artifact `img/face/*` (v3 looks), circle-cropped by `games/cq-our-place/tools/cut_crew.py` | AI output, Nero's (SC-103) | clear with credit | allowlist only | Same credit as OP-002. |
| OP-005 | Rooms `assets/place/rooms/{ourplace,galley,bridge,engine,beach}.jpg` | images | Starchasers `assets/place/story/bg_px/{hold,galley,bridge,engine,beach_night}.png` | AI output, Nero's (SC-104) | clear | allowlist | Resized to 1280x720. |
| OP-006 | Room `assets/place/rooms/gardens.jpg`, postcards `assets/place/decor/postcard_*.jpg`, `print_aurora_balcony.jpg` | images | Starchasers `assets/place/story/sonnet/*.jpg` | AI output, Nero's (SC-104) | clear | allowlist | Replaced Dimwick art (REUSABLE-ART row 16). |
| OP-007 | Props `assets/place/decor/prop_*.png` | images | Starchasers `assets/place/props/` | AI output, Nero's (SC-107) | clear | allowlist | Pixel props, drawn at 3x nearest. |
| OP-008 | Items `assets/place/decor/{keepsake,wish,gear}_*.png` (incl. Mara's gloves, the guard badge) | images | Starchasers `assets/place/items/` | AI output, Nero's (SC-117) | clear | allowlist | Resized to 192 px. |
| OP-009 | Music and UI sounds `assets/place/audio/*` | audio | Starchasers `assets/place/music/music_home.ogg`, `music_bridge.ogg`, `music_break.ogg`, `music_halcyon.ogg`, `assets/place/sfx/ui_*.wav`, `amb_chime.wav`, `artache_jingle.ogg` | in-house synth (SC-201, SC-202, SC-010) | clear | n/a | Credit "Dawn horizon motif: Artache". |
| OP-010 | Fonts Oxanium, Nunito, Caveat `assets/place/fonts/` | fonts | Starchasers `assets/place/fonts/` (google/fonts) | SIL OFL 1.1 | clear | n/a | OFL texts shipped beside them. |
| OP-011 | Guide cat drawing, UI panels, lanterns | code | `scripts/place/place_root.gd` | ours | clear | n/a | Drawn in code, no AI, no references. |
| OP-012 | All words in `scripts/place/data.gd` | text | written by Claude for Nero, 2026-12-07 | Nero's | clear | yes | JJ-only lore; Starchasers canon facts reused without changing them. |
| OP-013 | Gacha look `assets/place/ui/*` (cards, sigils, panels, buttons, stall scenes) | code | `games/cq-our-place/tools/make_ui.py`; stall scenes composed from OP-002 rooms (galley, Sonnet gardens) and OP-001 crew poses (Aria, Laura) | ours + the source rows | clear | n/a | Awning, sign plank, cards and sigils drawn in code; no AI, no references. Keep the Tsuyuki credit for the crew poses. |
| OP-014 | Voice blips (talk tone) | audio | `scripts/place/place_root.gd` `_make_blip()`, a sine made at run time | ours | clear | n/a | No recordings, no samples. |
