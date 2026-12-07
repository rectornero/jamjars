# Contrary Quest: All Aboard: licences

One row per asset or group. Everything visual and audible is reused from **rectornero/starchasers** (commit 525410b, 7 Dec 2026) under the studio inventory `/mnt/project-files/jamjars/REUSABLE-ART.md`; each row points at its Starchasers row. Nothing here was made with or sent to an AI tool by this jar (no GPT Images used, no uploads, so no provenance lines were needed).

| id | asset | kind | source | licence | status | into AI | notes |
|---|---|---|---|---|---|---|---|
| AA-001 | Godot Engine 4.5.1 | engine | godotengine.org | MIT | clear | n/a | Notice in Credits. |
| AA-002 | `addons/jj_kit/` | code | Jam Jars kit (Artache) | Nero's | clear | allowlist | Synced from `kit/`. |
| AA-003 | `scripts/`, `tests/`, `main.tscn` | code | written for this jar by Claude for Nero | Nero's | clear | allowlist | Hats, route, sparks, hearts, beams and UI are drawn in code. |
| AA-010 | Crew walk-idle sprites: Nero, Laura, Charlotte, Zephir, Aria (`assets/crew/*_idle.png`, `*_walk.png`) | images | starchasers `assets/sprites/cast/` | AI output, Nero's (SC-105) | clear, with credit | never from here | v3 redesign looks (REUSABLE-ART row 11; patch notes 0.2.0/0.2.1: "every crew picture is the redesign, all 207 checked"). Credit line kept: "Original designs ... Popular Fantasy Character Pack, (C) Yutaro Tsuyuki". Walk sheets copied but unused in 0.1. |
| AA-011 | Lucene sprites (`assets/crew/lucene_*.png`) | images | starchasers `assets/sprites/cast/` | AI output, Nero's (SC-101/SC-105) | clear | never from here | Checked 7 Dec 15:55: Lucene is not among the fifteen pack-derived designs in SC-303/SC-304; her sprite matches the own-work sheet `ai-allowlist/lucene_v6_fit_sheet_2026-11-11.png` (allowlist, dated 11 Nov) and is cut by `tools/art/redesign_cut/cut.py` from `lucene-v6-fit.png`. No Tsuyuki line needed for her. |
| AA-012 | Guide cat walk sheet and doze sprite (`assets/crew/guide_cat_*.png`) | images | starchasers `assets/sprites/cast/` | Nero's (SC-105 / SC-114) | clear | n/a | |
| AA-020 | Fauna and the Stamina Leech (`assets/fauna/*.png`) | images | starchasers `assets/monsters/` | AI output, Nero's (SC-108) | clear | allowlist | REUSABLE-ART row 5. |
| AA-030 | Weary Reach maps (`assets/maps/landing_s0.jpg`, `mossway_s0.jpg`, `hollow_s0.jpg`) | images | starchasers `assets/maps/weary_reach/` (PNG, re-encoded JPEG q88) | AI output, Nero's (SC-106) | clear | allowlist | Row 3. Not Dimwick. |
| AA-031 | The Contrary (`assets/art/ship.png`); the stall banner (`assets/art/stall.jpg`) = Starchasers `assets/art/dock.png` with a code-drawn awning, counter, sign and lettering added by our own PIL script (v0.2) | images | starchasers `assets/art/` | AI output, Nero's (SC-102) + our drawing | clear | allowlist | Row 1. Lettering in Oxanium and Caveat (OFL). |
| AA-032 | Story CGs `sit_with_leech.jpg`, `leech_engine.jpg` | images | starchasers `assets/story/cg_px/` (re-encoded JPEG) | AI output, Nero's (SC-104) | clear, with credit | never from here | Row 2 (SC-104 clear). Checked 7 Dec 15:55: both pictures show Lucene (created 11 Nov) and the v3 looks of the crew (Nero's goggles and black coat, Charlotte's beret and striped stockings, Laura's red coat and book, Zephir's star hood), compared side by side with the v3 lineup and Lucene's 11 Nov sheet; no old pack look. Used by the Chronicle's ch1 finale (`story/ch1_finale.txt`). Tsuyuki credit line covers the crew in them. |
| AA-033 | App icon (`icon.png`) | image | starchasers `assets/app_icon/main_192.png` | AI output, Nero's (SC-111) | clear | allowlist | Ship emblem; swap for a jar icon later. |
| AA-040 | Music: `music_explore`, `music_showdown`, `music_home`, `music_tender` (OGG) | music | starchasers `assets/music/` | Nero's, synthesised in house (SC-201) | clear | allowlist | |
| AA-041 | Sound effects (`assets/sfx/*.wav`) | sfx | starchasers `assets/sfx/` | Nero's (SC-202) | clear | allowlist | |
| AA-042 | Dawn horizon jingle (`assets/sfx/artache_jingle.ogg`) | music | starchasers (SC-010, studio LIC-027) | Artache | clear | allowlist | Credit "Dawn horizon motif: Artache". Copied, not played in 0.1. |
| AA-050 | Oxanium, Nunito, Caveat (`assets/fonts/`) | fonts | google/fonts via starchasers | SIL OFL 1.1 | clear | n/a | OFL texts shipped. |
| AA-051 | Pumphouse map (`assets/maps/pumphouse_s1.jpg`) | images | starchasers `assets/maps/weary_reach/hollow_s1.png` (canon Pumphouse backdrop in `scripts/screens/story.gd`), resized to 1280x720 JPEG q90 | AI output, Nero's (SC-106) | clear | allowlist | Added v0.4. Not Dimwick. |
| AA-052 | Tap Drip (`assets/fauna/drip.png`) | images | starchasers `assets/monsters/drip.png` (canon Weary Reach pump foe, `td_stages.gd`, `battle_gimmicks.gd`) | AI output, Nero's (SC-108) | clear | allowlist | Added v0.4. |

## Audit

- 7 Dec 2026, Claude: every file in `assets/` traced to a Starchasers row above; no old pack-derived looks (no MV busts, no Storybook ink, no art dated before 11 Nov of the fifteen); no Dimwick art; no third-party packs; nothing sent to an AI tool. AA-011 (Lucene) and AA-032 (CGs) were checked against the Starchasers register, allowlist sheets and the v3 lineup at 15:55 and set to clear.
