# Licenses: Contrary Quest: Shooting Stars

Rows point at the Starchasers register (`rectornero/starchasers` LICENSES.md, SC-nnn) where an asset was copied from there, per /mnt/project-files/jamjars/REUSABLE-ART.md. Checked 2026-12-07 by Claude.

| id | asset | kind | source | license | status | into AI | notes |
|---|---|---|---|---|---|---|---|
| SS-001 | Godot Engine 4.5.1 | engine | godotengine.org | MIT | clear | n/a | Notice in CREDITS.txt (credits screen). |
| SS-002 | Jam Jars kit (`addons/jj_kit`) | code | Claude for Nero, 2026-12-07 | studio-owned | clear | allowlist | Synced from `kit/`. |
| SS-003 | Game code (`scripts/`, `tests/`) and code-drawn art (15 ships, bullets, sky, sheets, HUD) | code + images | Claude for Nero, 2026-12-07 | studio-owned | clear | allowlist | No AI, no references. |
| SS-010 | Pilot pictures `assets/pilots/*.jpg` (10) | images | square crops of Starchasers `assets/art/banners/<name>.png`, v3 redesign splashes of 11 Nov | AI output, Nero's (SC-305, SC-101) | clear (with credit) | allowlist | Only v3 redesign art. Credit line "(C) Yutaro Tsuyuki" kept in CREDITS.txt until Licensing confirms the redesign is free of the pack (REUSABLE-ART row 11). Lucene is not pack-derived. |
| SS-014 | App icon `icon.png` | image | Starchasers `assets/app_icon/icon_1024.png` (downscaled) | AI output, Nero's (SC-111) | clear | allowlist | |
| SS-011 | The Contrary `assets/ships/contrary*.png`, dock `assets/dock.jpg`, bridge `assets/bridge.jpg` | images | Starchasers `assets/art/ship.png`, `dock.png`, `bridge_bg.png` (downscaled) | AI output, Nero's (SC-102) | clear | allowlist | |
| SS-012 | Creatures and bosses `assets/enemies/*.png` (moth, jelly, drip, eel, armadillo, puffer, forge_vault, leech, sleeping_star, meter, megi_commander, slime, seal, hermit, goat, nest, thief, mawgistus, megi_dog; thief and megi_dog mirrored) | images | Starchasers `assets/monsters/` (downscaled) | AI output, Nero's (SC-108) | clear | allowlist | Studio's own designs. Names in this game are JJ-only. |
| SS-013 | Backdrops `assets/bg/*` (harbour, rooftops, market, gardens; layers 0 and 1) | images | Starchasers `assets/scroller/sonnet_*/back_0,1.png` (Cometchasers) | AI output, Nero's (SC-118, provenance.log 7 Dec) | clear | allowlist | |
| SS-004 | Rescue Call look `assets/ui/*` (cards, sigils, panels, buttons) and the sign plate on `rescue_banner.jpg` | images | `tools/make_ui.py` (Pillow, code-drawn) over the Starchasers dock (SS-011) | studio-owned | clear | allowlist | No AI, no references. |
| SS-020 | Music `assets/music/` (music_battle, music_bridge, music_duel) | music | Starchasers, synthesised in house | Nero's (SC-201) | clear | allowlist | |
| SS-021 | Sound effects `assets/sfx/` (incl. kv_megimander_0 voice line) | sfx | Starchasers, synthesised in house | Nero's (SC-202) | clear | allowlist | |
| SS-030 | Oxanium, Nunito `assets/fonts/` | fonts | Starchasers `assets/fonts/` (Google Fonts) | SIL OFL 1.1 | clear | n/a | OFL texts shipped. |

## Not used (checked)

- Old crew art of the fifteen pack-derived characters (SC-303/304, RPG Maker only): none.
- Third-party packs, game screenshots, web references: none. Nothing was sent to any AI tool, so `provenance.log` has no new line.

## Similar games check (7 Dec)

- Genre: horizontal shoot 'em up with a gacha hangar. Conventions used are genre-wide (side-scrolling waves, a boss with a health bar, a bomb-like special, spread/homing/piercing shots). Checked against well-known shooters (R-Type, Gradius, Darius, Sky Force, Touhou, the Azur Lane shooter mode): no names, ships, power-up systems (no option capsules, no power bar, no Force pod), stage layouts, enemy designs, UI or music taken. Our signature mechanics are canon-driven: specials from the crew's own cards, Megistus gold zones that cost currency, a pilot that befriends a foe, the jackpot gun with printed odds.
- Starchasers "Keep Distance" rules: no banned words on screen (no Warp/Wish/Pass/etc.; a pull is a "Rescue Call", currency is Terasparks).
| SS-031 | Enemy sprites `assets/enemies/` skate, angler, bell_beetle, swarmling, leviathan | image (code) | Claude art desk 2026-12-07, generator jamjars/shooting-stars/art-in/src/enemies.py | Studio-owned, no AI | clear | n/a | Studio register LIC-038. Downscaled for the game. |
