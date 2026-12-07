# Why crosses (hybrids) are rare: handoff note, 7 Dec 2026 17:57 UTC

Stopped at the time limit. Read the code only; tests/sim.gd was NOT run (no Godot binary
in this container yet; it downloads in about 20 s from the 4.5.1 GitHub release).

## What a cross needs today (garden.gd `_pollinate`, line ~790)
1. A flower in its final form "BL" (bloom), `playing()` = BL and not `touched`.
2. At least two ORTHOGONAL (4-cell) neighbours that are adult plants (stage >= 1),
   of two DIFFERENT species. Flowers never count as neighbours.
3. Once per flower per season.

## Likely causes (to confirm with the sim)
- Bloom is a flower's final form, so a flower plays only late in its life.
- 4 orthogonal cells, two of them different-species adults, is a tight geometry.
- Bands (v0.9.2) reward the opposite layout: same-type plants touching. A greedy bot
  packs same species together, so a flower's neighbours are often one species.
- Pit bands: touching plants Struggle at night (`tonight_contests`); Pit plants are the
  fighters, so two touching Pit plants likely kill each other before the band pays.
  Check in sim.gd how many Pit pairs exist at dusk vs. survive the night.

## Tuning to try (one at a time, 300 sim years each, target ~1 cross per 3-5 years)
A. Count diagonal neighbours (8 cells) in `_pollinate` only. Smallest change.
B. Let a bud form (stage 1 flower) pollinate too, not only bloom.
C. "Touched" blocks pollination only on the day it was touched, not for life.
D. Pit band: band members do not Struggle each other (same-type band = truce).
   This makes Pit bands possible at all; then re-check Pit win rates.
E. If still rare: two of the same species but different TYPES of hybrid partner? No,
   keep "two different plants"; instead add 1 to the season cap (twice per season).

## How to measure
Add counters to tests/sim.gd: crosses per year, flowers reaching BL, BL flowers with
>=2 adult neighbours, of which >=2 species; Pit pairs at dusk and at dawn.
Do not touch showdown.gd / Requiem Orchid / thorn_toss (another thread owns those bugs).
