# Contrary Questgiver: licences and provenance

| id | asset | kind | source | licence | status | into AI | notes |
|---|---|---|---|---|---|---|---|
| CQG-001 | All drawing in `scripts/ink.gd`, `doodle.gd`, `ink_button.gd`, `main.gd` (portraits, Laura, icons, trinkets, stickers, paper, boards) | code-drawn images | written by Claude for Artache, 7 Dec 2026 | Nero's | clear | n/a | No AI images, no references traced. |
| CQG-002 | `assets/ui/*` except the title sketch (panels, buttons, cards, sigils, Unclaimed Drawer banner) | images | `tools/make_assets.py` (Pillow, code-drawn) | Nero's | clear | n/a | Lettering uses the OFL fonts below. |
| CQG-003 | `assets/ui/title_laura_sketch.png` | image (derived) | Starchasers `assets/art/banners/laura.png` (SC-305: ChatGPT Images, v3 redesign approved by Nero) through a code sketch filter in `tools/make_assets.py` | AI output, Nero's | clear | never sent | Reusable per `jamjars/REUSABLE-ART.md` row 11. Crew design lineage credit "(C) Yutaro Tsuyuki" kept in Credits (SC-304 rule). Store pages need the AI-content note (SC-902). |
| CQG-004 | `assets/sfx/*.wav` | sounds | synthesised by `tools/make_assets.py` | Nero's | clear | n/a | |
| CQG-010 | `assets/music/desk_waltz.wav` | music | synthesised by `tools/make_assets.py`; melody opens with the studio's Dawn horizon motif (LIC-027, SC-010) | Nero's | clear | n/a | Credit "Dawn horizon motif: Artache" in Credits. |
| CQG-011 | `builds/*/preview.mp4`, jar card page images | video, screenshots | recorded from the game with Godot movie maker (`tests/trailer.gd`) | Nero's | clear | n/a | Shows only this jar's own drawings plus the CQG-003 title sketch (same terms as CQG-003; Tsuyuki credit on the page). Not sent to any AI tool. |
| CQG-005 | Patrick Hand (`assets/fonts/PatrickHand-Regular.ttf`) | font | Patrick Wagesreiter, Google Fonts | SIL OFL 1.1 (`OFL-PatrickHand.txt`) | clear | n/a | |
| CQG-006 | Gochi Hand (`assets/fonts/GochiHand-Regular.ttf`) | font | Juan Pablo del Peral, Huerta Tipográfica, Google Fonts | SIL OFL 1.1 (`OFL-GochiHand.txt`), Reserved Font Names "Gochi", "Gochi Hand" | clear | n/a | Unmodified, so the RFN is fine. |
| CQG-007 | Laura (name, personality, v3 look) | character | Contrary Quest: Starchasers | Nero's | clear | n/a | Old pack-derived Laura art (SC-304) NOT used. |
| CQG-008 | `addons/jj_kit` | code | Jam Jars kit | Nero's | clear | n/a | Synced copy. |
| CQG-009 | Godot Engine 4.5.1 | engine | godotengine.org | MIT | clear | n/a | Notice in Credits. |

Names check (7 Dec): adventurers and townsfolk are generic Italian/English given names plus invented epithets; "Mustard" the cat, "Dimwick" (Starchasers canon). No real people. "Questgiver" is a common word, not a mark we could find in use as a game title at a glance; a store-name check comes before any release.

## Audit (end of session, 7 Dec 2026)

Rechecked 18:05 Rome after v0.6: new since v0.2 are code drawings only (snapshots, road, Who's Who, bench faces), regenerated kit buttons (same recipe), and CQG-011 (preview video, jar card images).
No file was sent to any AI tool in this session. No third-party art used. Provenance log entries: none needed.
