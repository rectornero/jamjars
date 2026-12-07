"""Re-dresses the kit's pennant cards (Contrary Garden look) as Brave Face capes on a hanger, for this jar's
Wardrobe stall. Reads the kit PNGs in assets/ui, keeps the frame, rail, sigils and colours, and swaps the
pennant for a cape on a hanger. Code-drawn, studio-owned. Run: python3 tools/make_cards.py"""
import os
from PIL import Image, ImageDraw
UI = os.path.join(os.path.dirname(__file__), "..", "assets", "ui")
INK = (30, 16, 36, 255)
def far(a, b, d=60):
    return sum(abs(int(x) - int(y)) for x, y in zip(a[:3], b[:3])) > d
names = ["pennant_card_back"] + ["pennant_card_%s%s" % (r, u) for r in ("common", "rare", "epic", "legend") for u in ("", "_unknown")]
for n in names:
    path = os.path.join(UI, n + ".png")
    src = Image.open(path).convert("RGBA")
    bak = os.path.join(UI, "..", "..", "tools", "kit_cards_orig", n + ".png")
    os.makedirs(os.path.dirname(bak), exist_ok=True)
    if not os.path.exists(bak):
        src.save(bak)
    src = Image.open(bak).convert("RGBA")
    im = src.copy()
    bg = src.getpixel((62, 300))
    cape = src.getpixel((110, 300))
    d = ImageDraw.Draw(im)
    d.rectangle((74, 97, 326, 488), fill=bg)
    # hanger: hook from the rail, then the shoulders
    d.line((200, 92, 200, 118), fill=INK, width=8)
    d.polygon([(200, 116), (108, 150), (292, 150)], outline=INK, fill=None, width=8)
    # cape: shoulders flaring to a scalloped hem
    hem = []
    for i in range(9):
        x = 318 - i * 29.5
        hem += [(x, 452 if i % 2 == 0 else 470)]
    poly = [(122, 150), (278, 150), (304, 300), (318, 452)] + hem[1:-1] + [(82, 452), (96, 300)]
    d.polygon(poly, fill=cape, outline=INK, width=8)
    # collar and a clasp
    d.polygon([(150, 150), (250, 150), (232, 182), (168, 182)], fill=tuple(max(0, c - 40) for c in cape[:3]) + (255,), outline=INK, width=6)
    d.ellipse((188, 170, 212, 194), fill=(255, 216, 107, 255), outline=INK, width=4)
    # fold lines
    for x0, x1 in ((150, 132), (250, 268)):
        d.line((x0, 200, x1, 440), fill=tuple(max(0, c - 30) for c in cape[:3]) + (255,), width=5)
    # keep the original sigil ("?", rarity shape or skull) on the cape
    box = (140, 130, 262, 345)
    crop = src.crop(box)
    mask = Image.new("L", crop.size, 0)
    mp = mask.load(); cp = crop.load()
    for y in range(crop.size[1]):
        for x in range(crop.size[0]):
            if far(cp[x, y], cape) and far(cp[x, y], bg, 40):
                mp[x, y] = 255
    im.paste(crop, (box[0], box[1] + 72), mask)
    im.save(path)
    print("ok", n)
