#!/usr/bin/env python3
"""Cut the front layer out of a painted place, for the paper-theatre depth (Nero 14 Dec: "the game is a flat VN").

The front layer is what stands between you and her: the counter she is behind, the things on it.
Shapes are polygons in the 1280 x 720 game frame (FRONT below); the painting is 1920 x 1080.
Writes assets/scenes/<id>_<scene>_front.png (the painting's own pixels inside the shapes, clear elsewhere,
1 px feather) and <id>_<scene>_front_shadow.png (the same shape, soft, black), which the hub draws offset
so the cut paper casts a shadow on her and on the room.
  python3 tools/art/cut_front.py [name ...]
"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
SC = 1.5

FRONT = {
    # the front desk: the counter's back edge runs a little uphill to the right, then what stands on it
    "aria_life": [
        [(0, 565), (320, 558), (640, 548), (960, 539), (1280, 527), (1280, 720), (0, 720)],
        [(160, 562), (166, 524), (442, 522), (448, 562)],                                   # the treaty notes
        [(996, 562), (998, 500), (1032, 470), (1036, 414), (1162, 414), (1166, 470), (1142, 498), (1142, 572)],  # music box
        [(0, 222), (40, 222), (62, 236), (62, 300), (142, 372), (130, 392), (60, 392), (52, 560), (98, 600), (0, 610)],  # lamp
        [(36, 400), (100, 392), (190, 420), (186, 470), (120, 500), (118, 585), (40, 590)],  # flowers in the vase
    ],
}


def cut(name: str) -> None:
    src = ROOT / "assets" / "scenes" / f"{name}.png"
    im = Image.open(src).convert("RGBA")
    mask = Image.new("L", im.size, 0)
    d = ImageDraw.Draw(mask)
    for poly in FRONT[name]:
        d.polygon([(x * SC, y * SC) for x, y in poly], fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(1.0))
    front = im.copy()
    front.putalpha(mask)
    front.save(ROOT / "assets" / "scenes" / f"{name}_front.png", optimize=True)
    # only the first shape (the big cut edge) throws the paper shadow; the small things on it are loose cut-outs
    edge = Image.new("L", im.size, 0)
    ImageDraw.Draw(edge).polygon([(x * SC, y * SC) for x, y in FRONT[name][0]], fill=255)
    sh = Image.new("RGBA", im.size, (0, 0, 0, 0))
    sh.putalpha(edge.filter(ImageFilter.GaussianBlur(9)))
    sh.save(ROOT / "assets" / "scenes" / f"{name}_front_shadow.png", optimize=True)
    print("cut", name)


if __name__ == "__main__":
    for n in (sys.argv[1:] or list(FRONT)):
        cut(n)
