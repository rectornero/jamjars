#!/usr/bin/env python3
"""Mini cards for the Deep Cuts banner (21 Dec): each Deep Cuts card's painting in the frame of its card
rarity (common iron, silver, gold, thorn) with its band crest. Writes assets/merch/thumbs/dk_<card>.png.
Usage: python3 tools/deep_cuts_thumbs.py   (run from games/contrary-garden)"""
import os, re, sys
sys.path.insert(0, os.path.dirname(__file__))
from PIL import Image
from gacha_thumbs import card, A
dc = open("scripts/battle/deep_cuts.gd").read()
cards = re.search(r"const CARDS := \{(.*?)\n\}", dc, re.S).group(1)
src = open("scripts/battle/battle_rules.gd").read()
rar = dict(re.findall(r'"((?:dc|sow)_[a-z_]+)": "(silver|gold|thorn)"', src))
FR = {"": "frame_v2.png", "silver": "frame_v2_silver.png", "gold": "frame_v2_gold.png", "thorn": "frame_v2_thorn.png"}
for band, ids in re.findall(r'"(\w+)": \[([^\]]*)\]', cards):
    for cid in re.findall(r'"(\w+)"', ids):
        art = f"{A}/merch/cards/{cid[4:]}.jpg" if cid.startswith("sow_") else f"{A}/battle/cards/{cid}.jpg"
        im = card(Image.open(art), f"{A}/battle/cards_ui/{FR[rar.get(cid, '')]}", f"{A}/battle/cards_ui/badge_{band}.png")
        im.save(f"{A}/merch/thumbs/dk_{cid}.png", optimize=True)
        print(cid, rar.get(cid, "common"))
