# Contrary Quest: Our Date

A Jam Jar by Artache. An 18+ dating sim with eight grown-ups aboard the Contrary: six of the crew (Aria, Matilda, Wilhelm, Martin, Charlotte, Mara), and Clem and Delia from Sonnet (the back-rooms barkeep and the warden of the resonance hall), aboard for shore leave. The Contrary is tied up at Halcyon Springs, a seaside resort with hot springs, and shore leave is the crew's holiday. Godot 4.5.1, GL Compatibility, 1280x720.

**Pitch**
1. Shore leave at a seaside resort with hot springs, and you've finally got the nerve to ask someone out.
2. Eight adults (six of the crew, Clem and Delia), their own evenings each: pick the place, say the right thing, earn the hearts, and maybe they'll ask you to stay.
3. What happens next stays off screen: the porthole glows, the stars draw a heart, and the Ship's Log reads "Nothing to report."

- Play: open in Godot 4.5.1 and press Play. Decisions: `DECISIONS.md`. Licences: `LICENSES.md`.
- Tests: `godot --headless --path . -s tests/route_test.gd`; screens: `xvfb-run godot --path . -s tests/shots.gd -- --shot` (PNGs in /tmp).
- All words: `scripts/data.gd`. Screens: `scripts/main.gd`. Night scene: `scripts/lights_out.gd`.
