#!/usr/bin/env python3
"""Applies story/lane_drafts/scene_patches.json to story/*.txt and swaps story/campaign_lane.json in for
story/campaign.json. Run from games/contrary-garden once the battle sends lane facts, then run story_test.
combo_beats are played by story_screen on the battle's combo events (see design/story-lane-clash.md)."""
import json, shutil
d = json.load(open("story/lane_drafts/scene_patches.json"))
for p in d["patches"]:
    path = "story/" + p["file"]
    s = open(path).read()
    assert s.count(p["old"]) == 1, (p["file"], p["old"][:50])
    open(path, "w").write(s.replace(p["old"], p["new"]))
shutil.copy("story/campaign_lane.json", "story/campaign.json")
# story_test progress checks: e1 stars are now win / lanes_won>=3 / lanes_lost<=1.
t = open("tests/story_test.gd").read()
for a, b in [('"score": [1, 3]', '"lanes": [1, 3]'), ('"score": [3, 2]', '"lanes": [2, 2]'),
             ('"score": [3, 0]', '"lanes": [4, 0]'), ('"score": [0, 3]', '"lanes": [0, 4]')]:
    assert a in t, a
    t = t.replace(a, b)
open("tests/story_test.gd", "w").write(t)
print("applied", len(d["patches"]), "patches; campaign swapped")
