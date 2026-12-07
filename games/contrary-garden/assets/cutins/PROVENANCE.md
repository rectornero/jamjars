# Cut-in busts: provenance

Made 2026-12-07 by Claude (Contrary Garden sprites thread) for Nero, with `tools/make_cutins.py`. Nothing was sent to any AI tool: each bust is a crop of a concept sheet that GPT Images made from a text-only prompt (studio register LIC-030, game CG-010). The Fury variants are the same crop with a red grade, ember rim light, eye flare, a thorn crown and grinder sparks, all drawn in code (design check LIC-031: no flames on the body, no lightning, no gold or blue). Register rows: LIC-033 (studio), CG-012 (game).

| bust | source sheet (concept-art/plants/v2/) | face |
|---|---|---|
| daisy | tests/daisy-face.png | yes |
| thistle | tests/thistle-face.png | yes |
| fern | cg-plant-fern-of-the-screaming-spiral.png | no, swap when a face version exists |
| rose | cg-plant-rose-of-a-hundred-duels.png | no, swap when a face version exists |
| moss | cg-plant-moss-that-became-the-floor.png | no, swap when a face version exists |
| nightshade | cg-plant-nightshade-of-the-dry-hymn.png | no, swap when a face version exists |
| amp_lily | cg-flower-lily-of-the-wall-of-sound.png | no |
| riot_poppy | cg-flower-poppy-of-the-endless-riot.png | no |
| hush_tulip | cg-flower-tulip-of-the-black-veil.png | no |
| ballad_iris | cg-flower-iris-of-the-slow-ballad.png | no |
| requiem_orchid | cg-flower-orchid-of-the-last-requiem.png | no |

To swap in a face version: put the new sheet in the v2 folder, change its row in `CROPS` (file, centre, width, eye positions) and run `python3 tools/make_cutins.py`.
