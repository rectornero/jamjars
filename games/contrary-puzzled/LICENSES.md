# Licenses: Contrary Puzzled

| id | asset | kind | source | license | status | into AI | notes |
|---|---|---|---|---|---|---|---|
| CP-001 | Godot Engine 4.5.1 | Engine | godotengine.org | MIT | clear | n/a | Credited on the Credits screen. |
| CP-002 | Jam Jars kit (`addons/jj_kit`) | Code | Written by Claude for Nero, 2026-12-07 | Studio-owned | clear | allowlist | Synced from `kit/` with `tools/sync_kit.py`. |
| CP-003 | Pixel art: Hornwall, small things, crate, jar, lamp, gate, tiles (`scripts/pix.gd`, `scripts/board_view.gd`) | Art (code) | Drawn as code by Claude, 2026-12-07 | Studio-owned | clear | allowlist | No AI images, no references traced. Hornwall is an original Skulled One. |
| CP-004 | Wardrobe banner (`assets/ui/wardrobe_banner.png`) | Art (code) | `tools/make_banner.py`, reads the sprites above | Studio-owned | clear | allowlist | Generated, not painted. |
| CP-005 | Gacha cards, sigils, panels, buttons (`assets/ui/pennant_*`, `sigil_*`, `panel_thorn_*`, `button_*`) | Art (code) | Jam Jars kit demo theme, made in code for Contrary Garden (look thread, 2026-12-07) | Studio-owned | clear | allowlist | Reused as-is (CG register CG-011/012 family). Not AI. |
| CP-006 | Sounds (`assets/sfx/*.wav`) | Audio (code) | `tools/make_sfx.py`, square/triangle synthesis | Studio-owned | clear | allowlist | No samples. |
| CP-011 | Music loop (`assets/sfx/music_road.wav`) | Audio (code) | `tools/make_music.py` | Studio-owned | clear | allowlist | Opens with the studio's Dawn horizon motif (F5 C6 Bb5 A5), register LIC-027; original, not a quote of any game. |
| CP-012 | Music loop 2 (`assets/sfx/music_altar.wav`) | Audio (code) | `tools/make_music_altar.py` | Studio-owned | clear | allowlist | Dawn horizon motif (LIC-027) turned to D minor at 96 bpm with a code chip chug; plays from room 14 to the ending. Original. |
| CP-013 | Wardrobe cards (`assets/ui/pennant_card_*.png`) | Image (code) | `tools/make_cards.py` re-dresses the Jam Jars kit cards (code-drawn for Contrary Garden, studio-owned; originals kept in `tools/kit_cards_orig/`) | Studio-owned | clear | allowlist | Pennant swapped for a cape on a hanger; frames, rail and sigils kept. |
| CP-007 | Pixelify Sans | Font | github.com/google/fonts (ofl/pixelifysans), by the Pixelify Sans Project Authors | SIL OFL 1.1 | clear | n/a | Licence text in `assets/fonts/OFL-PixelifySans.txt`. Embedded, not sold alone. |
| CP-008 | Metal Mania | Font | Contrary Garden assets (Google Fonts) | SIL OFL 1.1 | clear | n/a | `assets/fonts/OFL-MetalMania.txt`. |
| CP-009 | Inter | Font | Contrary Garden assets | SIL OFL 1.1 | clear | n/a | Kept for the kit panel fallback. |
| CP-010 | Skulled Ones lore, Grimgor, Sister Vex, Mother Vorga, Wellbreaker | Writing | Artache studio lore (`LORE.md`, Contrary Garden) | Studio-owned | clear | allowlist | Hornwall is new for this jar. |

## Name and concept checks (2026-12-07, Claude)

- **"Contrary Puzzled"**: part of Nero's Contrary family. No game with this name found in a web search on 7 Dec 2026 (see DECISIONS.md).
- **"Hornwall"**: character name. Search found no game character by that name; it is also a plain English compound. Re-check before a store page.
- **Mechanics** (grid moves, pushing crates, undo) are genre conventions (Sokoban, 1982 onward) and not protectable. The fear-radius rule, panic retreat, jarring and moth lamps are this jar's own.
- **Look**: no sprites, tiles or palettes copied from any game. Palette is the studio's Pastel Metal sheet.
- Third-party art never went into any AI. No AI images were made for this jar, so there are no provenance lines.
