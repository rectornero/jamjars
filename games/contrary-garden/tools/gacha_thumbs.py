#!/usr/bin/env python3
"""Gacha small card art (Nero 15 Dec 00:42 "the gacha doesn't have small arts for cards, still uses
temporary props"): every Merch Stand item gets a mini card in the frame v2 look.
New species (5 stars) = the species' card art in the gold frame, skins (4 stars) = the outfit's
full art in the alt frame, coins (3 stars) = the coin on dark velvet in the iron frame. The band
crest sits in the top socket. Writes assets/merch/thumbs/<id>.png (coins: coin_<n>.png), 300x443.
Usage: python3 tools/gacha_thumbs.py   (run from games/contrary-garden; reads /tmp/items.txt lines
IT|id|rarity|art|species|coins, made by a godot print of featured.all_items())"""
import os, sys
from PIL import Image, ImageDraw, ImageFilter
A = "assets"
TYPE = {"daisy": "epic", "pitcher": "doom", "dandelion": "pit", "flytrap": "epic", "snowdrop": "grim",
        "cactus": "pit", "sunflower": "doom", "thistle": "pit", "rose": "epic", "moss": "grim",
        "nightshade": "grim", "hush_tulip": "epic", "ballad_iris": "epic", "fern": "pit"}
FW, FH = 452, 668
WIN = (76, 58, 425, 638)          # the frame's window, a little under its edges
SOCK = (245, 36, 23)
OUT = (300, 443)
def res(p):
    return p.replace("res://", "")
def cover(im, box):
    w, h = box[2] - box[0], box[3] - box[1]
    k = max(w / im.width, h / im.height)
    im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
    x0 = (im.width - w) // 2
    y0 = max(0, min(im.height - h, round((im.height - h) * 0.25)))
    return im.crop((x0, y0, x0 + w, y0 + h))
def card(art, frame, crest=None, coin=None):
    can = Image.new("RGBA", (FW, FH), (0, 0, 0, 0))
    w, h = WIN[2] - WIN[0], WIN[3] - WIN[1]
    if art is not None:
        can.paste(cover(art.convert("RGB"), WIN), WIN[:2])
    else:
        bg = Image.new("RGB", (w, h), (34, 20, 38))
        d = ImageDraw.Draw(bg)
        for i in range(12, 0, -1):
            c = (34 + i * 9, 20 + i * 6, 38 + i * 5)
            r = int(w * 0.05 * i)
            d.ellipse((w / 2 - r, h * 0.45 - r, w / 2 + r, h * 0.45 + r), fill=c)
        bg = bg.filter(ImageFilter.GaussianBlur(18))
        can.paste(bg, WIN[:2])
        if coin is not None:
            cw = int(w * 0.8)
            ci = coin.convert("RGBA")
            ci = ci.resize((cw, round(ci.height * cw / ci.width)), Image.LANCZOS)
            can.alpha_composite(ci, (WIN[0] + (w - cw) // 2, WIN[1] + int(h * 0.45) - ci.height // 2))
    can.alpha_composite(Image.open(frame).convert("RGBA"))
    cx, cy, r = SOCK
    d = ImageDraw.Draw(can)
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(13, 8, 13, 255))
    if crest:
        b = Image.open(crest).convert("RGBA").resize((2 * r - 2, 2 * r - 2), Image.LANCZOS)
        can.alpha_composite(b, (cx - r + 1, cy - r + 1))
    return can.resize(OUT, Image.LANCZOS)
def main():
    os.makedirs(f"{A}/merch/thumbs", exist_ok=True)
    done = set()
    for ln in open("/tmp/items.txt"):
        _, iid, rar, art, sp, coins = ln.strip().split("|")
        crest = f"{A}/battle/cards_ui/badge_{TYPE[sp]}.png" if sp in TYPE else None
        if int(coins) > 0:
            name = f"coin_{coins}"
            if name in done:
                continue
            im = card(None, f"{A}/battle/cards_ui/frame_v2.png", None, Image.open(res(art)))
        elif rar == "legend" and sp:
            cp = f"{A}/merch/cards/{sp}.jpg"
            src = cp if os.path.exists(cp) else res(art)
            name = iid
            im = card(Image.open(src), f"{A}/battle/cards_ui/frame_v2_gold.png", crest)
        elif art:
            name = iid
            im = card(Image.open(res(art)), f"{A}/battle/cards_ui/frame_v2_alt.png", crest)
        else:
            continue
        im.save(f"{A}/merch/thumbs/{name}.png", optimize=True)
        done.add(name)
        print(name)
if __name__ == "__main__":
    main()
