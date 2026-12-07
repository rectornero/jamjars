# Contrary Quest: All Aboard: devlog

- **7 Dec 2026, v0.1** (Claude for Nero): first playable. Three Weary Reach maps, 11 waves, six crew, the Stamina Leech and its ending, Jimmy and Jesse's stall with 12 hats, settings, credits, sim bot and screenshot script.
- **7 Dec 2026, v0.2** (16:00 UTC): Jimmy and Jesse's stall painted over the Starchasers dock (code-drawn awning, counter and sign), creature cards on hover, crew range on hover, first-time hints, gentler Mess (1 + 1 per 60 shine, max 3; doors close at 25), frame-time clamp, full-run flow test (tests/flow.gd). Lucene and the Leech CGs checked and cleared.
- **7 Dec 2026, v0.3** (Claude for Nero): Shore leave (play any one map, all open), crew speech bubbles with new coax lines, guest list on the results card. Web build tool tools/web_artifact.py (repo root) makes a Godot web export servable as a claude.ai page.
- **7 Dec 2026, v0.3.1**: crew chat on the "map is quiet" card between maps (Laura, Nero and Charlotte after the Landing; Aria, Zephir and Lucene after the Mossway). Flow test note: the fixed-spot flow bot closes the doors on the Mossway on Calm (57 of 88 in); the placing sim bot clears Calm 100%, Standard 87%.
