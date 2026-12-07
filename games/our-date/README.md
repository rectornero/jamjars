# Contrary Quest: Our Date

A Jam Jar by Artache. An 18+ dating sim with five grown-ups aboard the Contrary: four of the crew, and Clem from Dimwick, aboard for shore leave. Godot 4.5.1, GL Compatibility, 1280x720.

**Pitch**
1. Shore leave on the Contrary, and you've finally got the nerve to ask someone out.
2. Five adults (four of the crew and Clem), their own evenings each: pick the place, say the right thing, earn the hearts, and maybe they'll ask you to stay.
3. What happens next stays off screen: the porthole glows, the stars draw a heart, and the Ship's Log reads "Nothing to report."

- Play: open in Godot 4.5.1 and press Play. Decisions: `DECISIONS.md`. Licences: `LICENSES.md`.
- Tests: `godot --headless --path . -s tests/route_test.gd`; screens: `xvfb-run godot --path . -s tests/shots.gd -- --shot` (PNGs in /tmp).
- All words: `scripts/data.gd`. Screens: `scripts/main.gd`. Night scene: `scripts/lights_out.gd`.
