# Painted small models and tiles (replace the pixel art)

Nero, 7 Dec 14:44: drop pixel art; the small in-game plants are simplified versions of the full painted models, and the ground needs real tiles. Faces on. Licensing CG-013 (studio LIC-035).

## Models (`models/`)
- One PNG per species and form: `<species>_<S|A|B|AF|BF|W>.png` for daisy, fern, thistle, rose, moss and nightshade, and `flowers_<species>_<S|BL>.png` for amp_lily, riot_poppy, hush_tulip, ballad_iris and requiem_orchid. `models.json` maps them.
- Canvas 192x192 with the feet at (96, 186). Draw at half size (96 px) or a bit more (about 110 px reads better on the 82 px cell), with linear filtering and mipmaps on, feet on the cell's soil point.
- Every form of a species shares one scale, so a seedling is visibly small and a final form big. Flowers share one scale across all ten.
- Final forms have their evolution aura (void for A, flame for B) painted in. The Fury aura is separate: keep the code-drawn thorn crown and grinder sparks from the look spec (LIC-031).
- Animation is done in code on the single image, since there are no frames now. Use a boxer rock (rotate about ±3 degrees around the feet on the beat), a squash and stretch on hits and pops, a lunge (offset 8 to 16 px), and a Spectre flash and modulate for hits. Wilting is a droop (scale y 0.9 with skew) plus a Bruise modulate. Death topples and sinks. Flowers pulse their scale on the anthem.

## Tiles (`tiles_painted/`)
- 164x164 PNGs, drawn at 82 px (half size): soil, soil_deep, soil_wet, soil_cracked, path, frost, scorched, soil_moss (all seamless), plus stone and grave (on soil) and `stone_object.png` and `grave_object.png` on transparent to stand on any soil.
- `hedge_strip.png` and `fence_strip.png` repeat along the plot frame and the neighbours' borders.
- Suggested use: checker soil/soil_deep, soil_wet for a Baptised tile that day, soil_cracked for evolution beat 1, frost during the Long Frost, scorched after a Fury win, soil_moss near moss.

## Cut-ins
- `cutins/` is unchanged: painted busts from the v3 sheets, plus Fury variants.
