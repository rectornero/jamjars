# Contrary Quest: Crew Shift: licences

Rows point at the Starchasers register (`rectornero/starchasers` LICENSES.md, read-only; checked 7 Dec 2026 at 525410b) and at `/mnt/project-files/jamjars/REUSABLE-ART.md`.

| id | asset | kind | source | licence | status | into AI | notes |
|---|---|---|---|---|---|---|---|
| CS-001 | Godot Engine 4.5.1 | engine | godotengine.org | MIT | clear | n/a | Credit on the credits screen. |
| CS-002 | Jam Jars kit (`addons/jj_kit`) | code | jamjars `kit/`, written by Claude for Nero | studio-owned | clear | allowlist | Synced, not edited here. |
| CS-003 | Kit theme art (`assets/ui/*`: pennant cards, thorn panels, buttons, sigils) | images | jamjars `kit/demo/theme/`, Contrary Garden look thread, code-drawn | studio-owned | clear | allowlist | Grimgor banner left out. |
| CS-010 | Ship rooms: bridge, galley, hold, engine, pumphouse (`assets/rooms/*.jpg`, 960x540) | images | Starchasers `assets/story/bg_px/`, SC-104 | AI output (ChatGPT Images, Nero's account), Nero's | clear | allowlist | REUSABLE-ART row 2. Downscaled only. |
| CS-011 | Crew heads: Nero, Laura, Mara, Charlotte, Aria, Zephir, Matilda, Nadir, Wilhelm, Martin (Wilhelm and Martin added in v0.4) (`assets/crew/*.png`) | images | Starchasers `assets/heads/`, SC-103 + SC-101 (v3 redesign looks) | AI output, Nero's | clear with condition | allowlist (v3 only) | REUSABLE-ART row 11: v3 redesign only (old looks were removed from Starchasers at 0.2.0). Keep the Tsuyuki credit line until Licensing confirms (SC-304/305). |
| CS-012 | Crew busts: Laura, Mara, Charlotte, Nero (`assets/busts/*.png`, half size) | images | Starchasers `assets/busts/`, SC-103 | AI output, Nero's | clear with condition | allowlist (v3 only) | As CS-011. |
| CS-013 | Props for the stalls (`assets/props/*.png`) | images | Starchasers `assets/props/`, SC-107 | AI output, Nero's | clear | allowlist | REUSABLE-ART row 4. |
| CS-020 | Music: home, halcyon, lantern, tender (`assets/audio/music_*.ogg`) | music | Starchasers `assets/music/`, SC-201 | in-house code, Nero's | clear | allowlist | REUSABLE-ART row 12. |
| CS-021 | Sounds and the Dawn horizon jingle (`assets/audio/*.wav`, `artache_jingle.ogg`) | sfx | Starchasers `assets/sfx/`, SC-202, SC-010 | in-house code, Nero's | clear | allowlist | Credit "Dawn horizon motif: Artache". |
| CS-030 | Fonts: Oxanium, Nunito, Caveat (`assets/fonts/`) | fonts | Starchasers SC-009, SC-003, SC-004 | SIL OFL 1.1 | clear | n/a | OFL files shipped next to the exe. |
| CS-031 | Symbol fallback `assets/fonts/SymbolsDejaVu.ttf` (DejaVu Sans cut to ★ ☆ ✓ ☺ ⚠ × · •) | font | DejaVu Sans 2.37 (Debian fonts-dejavu-core) | Bitstream Vera licence + public-domain changes (free, redistributable; renamed file as the licence asks) | clear | n/a | `LICENSE-DejaVu.txt` shipped next to the exe. Added by the QA thread, 7 Dec. |
| CS-040 | Bunks room, hull, tokens, cards | code-drawn | this jar (`scripts/main.gd`) | studio-owned | clear | n/a | No AI. |

Not used: Dimwick art, old MV / Storybook-ink busts, any pack art (REUSABLE-ART rows 16-18). No new AI images were made, so no GPT Images lock was taken and no provenance lines were needed.

Credits screen carries: AI-art note, "Original designs of the crew from the Popular Fantasy Character Pack, (C) Yutaro Tsuyuki.", OFL fonts, Godot MIT, Dawn horizon motif. A store page needs the AI-content disclosure (SC-902).
