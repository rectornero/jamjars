# Cut-in busts: provenance

Made 2026-12-07 by Claude (Contrary Garden sprites thread) for Nero, with `tools/make_cutins.py`. Nothing was sent to any AI tool: each bust is a crop of a v3 concept sheet (with faces) that GPT Images made from a text-only prompt in the art thread (see `concept-art/plants/v3/PROVENANCE.md`). The Fury variants are the same crop with a red grade, ember rim light, a thorn crown and grinder sparks, all drawn in code (design check LIC-031: no flames on the body, no lightning, no gold or blue). Register rows: LIC-033 (studio), CG-012 (game).

| bust | source sheet (concept-art/plants/v3/) | Fury variant |
|---|---|---|
| daisy | cg-plant-daisy-who-mourns-nothing.png | yes |
| thistle | cg-plant-the-thistle-alone.png | yes |
| fern | cg-plant-fern-of-the-screaming-spiral.png | yes |
| rose | cg-plant-rose-of-a-hundred-duels.png | yes |
| moss | cg-plant-moss-that-became-the-floor.png | yes |
| nightshade | cg-plant-nightshade-of-the-dry-hymn.png | yes |
| amp_lily | cg-flower-lily-of-the-wall-of-sound.png | no (flowers never fight) |
| riot_poppy | cg-flower-poppy-of-the-endless-riot.png | no (flowers never fight) |
| hush_tulip | cg-flower-tulip-of-the-black-veil.png | no (flowers never fight) |
| ballad_iris | cg-flower-iris-of-the-slow-ballad.png | no (flowers never fight) |
| requiem_orchid | cg-flower-orchid-of-the-last-requiem.png | no (flowers never fight) |

To swap a source: change its row in `CROPS` (file, centre, width) and run `python3 tools/make_cutins.py`.
