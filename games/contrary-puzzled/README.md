# Contrary Puzzled

A Jam Jar from Artache. **Hornwall is the bravest Skulled One alive. He is terrified of very small things.**

A turn-based pixel-art puzzle road. Hornwall carries the Horn Tithe to the Bone Altar through ten rooms full of crumbs, buttons, ants, ladybugs and one very determined moth. He will not stand next to anything small, not even diagonally.

## Rules
- Red hatching = too close to something small. He refuses to step there.
- He acts, then the small things move. If one ends next to him he panics and backs off the way he came; if he can't, he freezes (undo).
- Crates cover still small things (out of sight, out of mind). Jam jars catch anything, then can't be touched. Ants walk straight and turn at blocks, ladybugs walk toward him, moths fly to the nearest lit lamp (bump a lamp to switch it), or to him.
- Undo, restart and Hint (next step of a real shortest solution) are always free. No timers.

## Run
Godot 4.5.1 (GL Compatibility): `godot --path games/contrary-puzzled`.
Keys: arrows/WASD move, Space waits, Z undo, R restart, H hint, Esc back.

## Tests
- `godot --headless --path . -s tests/solve.gd`: proves every room solvable, prints par.
- `godot --headless --path . -s tests/play_test.gd`: plays every room through the screens, checks Nerve and the gacha.
- `godot --headless --path . -s tests/gen.gd -- theme=picnic tries=200 seed=1`: room finder.
- `xvfb-run godot --path . -s tests/shot.gd -- out=/tmp/cp`: screenshots.

Decisions: `DECISIONS.md`. Licences: `LICENSES.md`.
