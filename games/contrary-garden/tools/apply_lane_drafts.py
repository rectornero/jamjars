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
print("applied", len(d["patches"]), "patches; campaign swapped")
