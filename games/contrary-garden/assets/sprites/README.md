# Contrary Garden pixel art (sprites, tiles, cut-ins)

All drawn in code by `tools/make_sprites.py` and `tools/make_cutins.py` (run from the repo root). Faces are on by default (Nero, 7 Dec 14:03: "they are funnier"). Licensing: CG-011 and CG-012 in `LICENSES.md`.

## Plants and flowers (`sprites/`)
- Frames are 48x48, feet at (24, 46). Draw at 2x (96 px) with nearest filtering (`texture_filter = NEAREST`). Place the foot on the cell's soil point (the current code uses `center + (0, 30)`), so the frame's top-left is `foot - (48, 92)` at 2x.
- Sprites face right. Use `flip_h` for a plant that lunges left.
- One sheet per species and form: `plant_<species>_<S|A|B|AF|BF|W>.png`, `flower_<species>_<S|BL>.png`. Rows are animations, columns are frames (4 columns, unused cells are empty). `sprites.json` gives each animation's row, frame count, fps and whether it loops.
- Plant rows: idle 4 (boxer rock), hover 2 (weapon raised, thorns bristle), lunge 4 (shifts up to 8 px forward inside the frame, roaring; fine for the Shout-Off too), hit 2 (first frame flashes Spectre), fury 4 (roar, eyes glowing), wilt 3 (droops and greys), death 4 (topples and sinks into the soil; pop the grave after).
- Flower rows: S has bud_idle 2. BL has bloom_idle 4, silenced 2 (eyes shut, greyed) and anthem 4 (singing, petals pulse).

## Fury thorn crown (`fury_crown_back.png`, `fury_crown_front.png`)
- 3 rows (Fury 1, 2, 3) x 4 frames, same 48x48 frame and foot as the plant. Draw `back` under the plant and `front` over it. Grow it in over 150 ms on each Fury gain and sink it when Fury is spent. Add CPUParticles2D grinder sparks on top as in the spec. Red, black and ember only (LIC-031).

## FX and icons
- `fx_evolve_cocoon.png`: 4 frames of 48x48, beat 2 of the evolution show.
- `fx_evolve_bolt.png`: 4 frames of 24x96, beat 3; the bolt's bottom sits on the plant's foot.
- `icons_9.png`: 9x9 fury pip, scar rivet, abstain skull.

## Tiles (`../tiles/`)
- `garden_tiles.png`: 41x41 tiles (2x = CELL 82), named in `tiles.json`: soil_a, soil_b (checker), soil_a2, soil_b2 (variants), soil_cracked, path, stone, grave (objects on transparent), frost (overlay), hover, preview_ripple, ripple_0..3 (60 ms each).
- Strips: `hedge_h.png` 41x12 and `hedge_v.png` 12x41 for the plot frame; `fence_h.png` 41x26 (north border, Sister Vex) and `fence_v.png` 26x41 (east border, Grimgor).

## Cut-ins (`../cutins/`)
- `bust_<species>.webp` (11) and `bust_<plant>_fury.webp` (6): 640x360, transparent outside a 15-degree slanted band (`slant_px` in `cutins.json`). Use linear filtering; they are not pixel art.
- Timings and bands are in the look spec, `heavy-metal-fx-spec.md`, "Painted cut-ins". A reference render is `cutin-preview.mp4` in the shared folder.
- Only daisy and thistle busts have faces yet. The others swap in when face versions of their sheets exist (see `cutins/PROVENANCE.md`).
