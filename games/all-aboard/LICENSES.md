# Contrary Quest: All Aboard: licences

One row per asset or group. Everything visual and audible is reused from **rectornero/starchasers** (commit 525410b, 7 Dec 2026) under the studio inventory `/mnt/project-files/jamjars/REUSABLE-ART.md`; each row points at its Starchasers row. Nothing here was made with or sent to an AI tool by this jar (no GPT Images used, no uploads, so no provenance lines were needed).

| id | asset | kind | source | licence | status | into AI | notes |
|---|---|---|---|---|---|---|---|
| AA-001 | Godot Engine 4.5.1 | engine | godotengine.org | MIT | clear | n/a | Notice in Credits. |
| AA-002 | `addons/jj_kit/` | code | Jam Jars kit (Artache) | Nero's | clear | allowlist | Synced from `kit/`. |
| AA-003 | `scripts/`, `tests/`, `main.tscn` | code | written for this jar by Claude for Nero | Nero's | clear | allowlist | Hats, route, sparks, hearts, beams and UI are drawn in code. |
| AA-010 | Crew walk-idle sprites: Nero, Laura, Charlotte, Zephir, Aria (`assets/crew/*_idle.png`, `*_walk.png`) | images | starchasers `assets/sprites/cast/` | AI output, Nero's (SC-105) | clear, with credit | never from here | v3 redesign looks (REUSABLE-ART row 11; patch notes 0.2.0/0.2.1: "every crew picture is the redesign, all 207 checked"). Credit line kept: "Original designs ... Popular Fantasy Character Pack, (C) Yutaro Tsuyuki". Walk sheets copied but unused in 0.1. |
| AA-011 | Lucene sprites (`assets/crew/lucene_*.png`) | images | starchasers `assets/sprites/cast/` | AI output, Nero's (SC-101/SC-105) | check | never from here | Lucene is a new character (Chronicle II, 11 Nov), not one of the fifteen pack-derived designs, so no Tsuyuki line; confirm with Licensing that her design never used a pack reference. |
| AA-012 | Guide cat walk sheet and doze sprite (`assets/crew/guide_cat_*.png`) | images | starchasers `assets/sprites/cast/` | Nero's (SC-105 / SC-114) | clear | n/a | |
| AA-020 | Fauna and the Stamina Leech (`assets/fauna/*.png`) | images | starchasers `assets/monsters/` | AI output, Nero's (SC-108) | clear | allowlist | REUSABLE-ART row 5. |
| AA-030 | Weary Reach maps (`assets/maps/landing_s0.jpg`, `mossway_s0.jpg`, `hollow_s0.jpg`) | images | starchasers `assets/maps/weary_reach/` (PNG, re-encoded JPEG q88) | AI output, Nero's (SC-106) | clear | allowlist | Row 3. Not Dimwick. |
| AA-031 | The Contrary (`assets/art/ship.png`), the dock (`assets/art/dock.jpg`) | images | starchasers `assets/art/` | AI output, Nero's (SC-102) | clear | allowlist | Row 1. |
| AA-032 | Story CGs `sit_with_leech.jpg`, `leech_engine.jpg` | images | starchasers `assets/story/cg_px/` (re-encoded JPEG) | AI output, Nero's (SC-104) | check | never from here | Row 2. They show the crew (Nero, Charlotte, Laura, Aria, Zephir, Lucene): confirm they are post-11 Nov redesign pictures (they sit in the 0.2.x game files, which the patch notes say are all redesign). |
| AA-033 | App icon (`icon.png`) | image | starchasers `assets/app_icon/main_192.png` | AI output, Nero's (SC-111) | clear | allowlist | Ship emblem; swap for a jar icon later. |
| AA-040 | Music: `music_explore`, `music_showdown`, `music_home`, `music_tender` (OGG) | music | starchasers `assets/music/` | Nero's, synthesised in house (SC-201) | clear | allowlist | |
| AA-041 | Sound effects (`assets/sfx/*.wav`) | sfx | starchasers `assets/sfx/` | Nero's (SC-202) | clear | allowlist | |
| AA-042 | Dawn horizon jingle (`assets/sfx/artache_jingle.ogg`) | music | starchasers (SC-010, studio LIC-027) | Artache | clear | allowlist | Credit "Dawn horizon motif: Artache". Copied, not played in 0.1. |
| AA-050 | Oxanium, Nunito, Caveat (`assets/fonts/`) | fonts | google/fonts via starchasers | SIL OFL 1.1 | clear | n/a | OFL texts shipped. |

## Audit

- 7 Dec 2026, Claude: every file in `assets/` traced to a Starchasers row above; no old pack-derived looks (no MV busts, no Storybook ink, no art dated before 11 Nov of the fifteen); no Dimwick art; no third-party packs; nothing sent to an AI tool. Two rows left at **check** (AA-011 Lucene, AA-032 CGs) for Licensing to confirm.
