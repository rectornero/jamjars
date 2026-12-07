# Night conversations pass (7 Dec, 17:53 UTC, branch claude/project-thread-9nieod)

Base: claude/project-thread-1zx0yv. Only `NIGHTS` in scripts/extra/{wilhelm,martin,matilda,aria}.gd changed.

Done: 2 new morning-after scenes per romance (5 each, was 3). main.gd picks `ns[cnt % ns.size()]`, so they slot in with no code change. Still off-screen; warmer and more grown-up (what last night meant, trust, care), nothing explicit.

Also: one warmer closing line added to each "intimacy" ending in `FOCUS_ENDINGS` (before the next ending key, so it plays near the end). Not done (time ran out): the other endings, `ASK_NIGHT`, night talks 4-10, `NOT_TONIGHT`. Not parse-tested in Godot: run tests under `timeout` before merging.
