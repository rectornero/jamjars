#!/usr/bin/env python3
"""Cut the front layer out of a painted place, for the paper-theatre depth (Nero 14 Dec: "the game is a flat VN").

The front layer is what stands between you and her: the counter she is behind, the things on it.
Shapes are polygons in the 1280 x 720 game frame (FRONT below); the painting is 1920 x 1080.
Also writes <id>_<scene>_back.png: the painting with those things painted out (inpainted), drawn as the room
plane, so no copy of them peeks out from behind when the planes slide.
Writes assets/scenes/<id>_<scene>_front.png (the painting's own pixels inside the shapes, clear elsewhere,
1 px feather) and <id>_<scene>_front_shadow.png (the same shape, soft, black), which the hub draws offset
so the cut paper casts a shadow on her and on the room.
  python3 tools/art/cut_front.py [name ...]
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
try:
    import cv2           # pip install opencv-python-headless: GrabCut keeps only the object inside a loose shape
except ImportError:
    cv2 = None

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
    "aria_together": [
        [(0, 525), (150, 527), (450, 532), (560, 545), (590, 575), (560, 620), (545, 720), (0, 720)],   # the counter
        [(45, 465), (240, 465), (240, 578), (45, 578)],                                                   # two mugs
        [(255, 478), (372, 478), (372, 578), (255, 578)],                                                 # the bell
        [(540, 600), (600, 582), (745, 615), (745, 720), (540, 720)],                                     # the plant
        [(0, 195), (150, 195), (150, 362), (58, 362), (58, 545), (0, 545)],                               # the lamp
    ],
    "aria_rest": [
        [(25, 140), (62, 140), (58, 600), (108, 625), (108, 668), (0, 668), (0, 600), (22, 590)],         # lamp pole
        [(22, 48), (138, 48), (205, 110), (205, 162), (78, 162), (22, 140)],                              # lamp head
    ],
    "clem_life": [
        [(0, 592), (350, 546), (800, 528), (1280, 514), (1280, 720), (0, 720)],                           # the bar counter
        [(5, 478), (348, 478), (348, 602), (5, 602)],                                                     # glass rack
        [(1085, 308), (1218, 308), (1268, 545), (1108, 548), (1048, 442), (1050, 398)],                   # the taps
    ],
    "clem_together": [
        [(0, 585), (160, 580), (330, 590), (465, 620), (470, 720), (0, 720)],                             # the table
        [(0, 428), (142, 428), (142, 642), (0, 642)],                                                     # jug and flowers
        [(158, 510), (336, 510), (336, 628), (158, 628)],                                                 # two mugs
        [(328, 572), (417, 572), (417, 642), (328, 642)],                                                 # the bell
        [(460, 575), (495, 553), (597, 558), (588, 720), (455, 720)],                                     # chair in front
        [(1090, 650), (1150, 613), (1280, 610), (1280, 720), (1090, 720)],                                # chair, right
    ],
    "clem_rest": [
        [(150, 545), (170, 510), (355, 518), (377, 590), (357, 720), (150, 720)],                         # stool and book
        [(70, 225), (85, 225), (92, 262), (120, 265), (140, 290), (152, 345), (150, 365), (110, 368), (100, 390),
         (108, 420), (108, 470), (120, 485), (200, 490), (207, 520), (180, 520), (140, 540), (130, 590), (95, 600),
         (60, 560), (45, 525), (0, 515), (0, 290), (20, 270), (62, 262)],                                 # lamp and side table
    ],
    "delia_together": [
        [(0, 450), (150, 452), (262, 476), (352, 512), (402, 562), (402, 642), (382, 720), (0, 720)],     # fountain rim, cups
        [(365, 598), (497, 640), (497, 720), (365, 720)],                                                 # roses
    ],
    "delia_rest": [
        [(0, 160), (25, 140), (95, 140), (110, 165), (125, 220), (145, 270), (140, 300), (70, 300), (70, 345),
         (62, 355), (58, 690), (80, 700), (80, 720), (20, 720), (25, 695), (42, 690), (40, 355), (30, 345),
         (30, 300), (0, 300)],                                                                            # floor lamp
    ],
    "charlotte_life": [
        [(0, 522), (1280, 520), (1280, 720), (0, 720)],                                                   # the worktable
        [(14, 485), (552, 485), (552, 670), (14, 670)],                                                   # the grimoire
        [(1084, 438), (1242, 438), (1242, 607), (1084, 607)],                                             # practice candle
    ],
    "charlotte_together": [
        [(0, 565), (195, 590), (352, 590), (357, 720), (0, 720)],                                         # the crate
        [(48, 503), (197, 503), (197, 602), (48, 602)],                                                   # two cups
        [(108, 568), (297, 568), (297, 627), (108, 627)],                                                 # the giant match
    ],
    "charlotte_rest": [
        [(55, 543), (197, 543), (257, 610), (252, 672), (55, 672)],                                       # books
        [(0, 98), (62, 52), (187, 138), (187, 217), (62, 217), (52, 640), (107, 692), (0, 692)],          # the lamp
    ],
    "mara_life": [
        [(0, 632), (1280, 632), (1280, 720), (0, 720)],                                                   # the ring apron
        [(0, 384), (640, 390), (1280, 383), (1280, 403), (640, 409), (0, 403)],                           # top rope
        [(0, 476), (640, 479), (1280, 474), (1280, 493), (640, 498), (0, 496)],                           # middle rope
        [(0, 563), (640, 567), (1280, 551), (1280, 570), (640, 582), (0, 582)],                           # bottom rope
        [(20, 325), (118, 325), (118, 640), (20, 640)],                                                   # post, left
        [(1150, 338), (1246, 338), (1246, 640), (1150, 640)],                                             # post, right
        [(52, 542), (272, 542), (272, 658), (52, 658)],                                                   # the mat
    ],
    "mara_rest": [
        [(8, 0), (112, 0), (237, 108), (237, 232), (100, 232), (96, 700), (0, 700)],                      # the lamp post
    ],
    "mara_together": [
        [(0, 352), (78, 352), (78, 720), (0, 720)],                                                       # rope post
        [(596, 500), (812, 560), (812, 720), (596, 720)],                                                 # dune grass
    ],
}


# Rooms whose first shape is a drawn edge (a counter or table top traced by hand): it is cut exactly. Every other
# shape is a loose outline around a thing (lamp, mugs, bell...) and GrabCut keeps only the thing, so no patch
# of wall moves with it when the planes slide.
# Shapes traced tightly by hand, cut exactly (GrabCut lost them against a background of the same colours).
EXACT = {("delia_rest", 0), ("clem_rest", 1), ("mara_life", 1), ("mara_life", 2), ("mara_life", 3),
         ("mara_life", 4), ("mara_life", 5)}
EDGE = {"aria_life", "aria_together", "clem_life", "clem_together", "charlotte_life", "charlotte_together",
        "delia_together", "mara_life"}


def _tight(rgb: np.ndarray, poly) -> np.ndarray:
    h, w = rgb.shape[:2]
    pts = np.array([(x * SC, y * SC) for x, y in poly], np.int32)
    inside = np.zeros((h, w), np.uint8)
    cv2.fillPoly(inside, [pts], 1)
    if cv2 is None:
        return inside * 255
    x0, y0, bw, bh = cv2.boundingRect(pts)
    pad = 24
    x0, y0 = max(0, x0 - pad), max(0, y0 - pad)
    x1, y1 = min(w, x0 + bw + 2 * pad), min(h, y0 + bh + 2 * pad)
    sub = np.ascontiguousarray(rgb[y0:y1, x0:x1, ::-1])
    m = np.where(inside[y0:y1, x0:x1] > 0, cv2.GC_PR_FGD, cv2.GC_BGD).astype(np.uint8)
    bgd, fgd = np.zeros((1, 65), np.float64), np.zeros((1, 65), np.float64)
    cv2.grabCut(sub, m, None, bgd, fgd, 6, cv2.GC_INIT_WITH_MASK)
    keep = np.isin(m, (cv2.GC_FGD, cv2.GC_PR_FGD)).astype(np.uint8)
    keep = cv2.morphologyEx(keep, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
    out = np.zeros((h, w), np.uint8)
    out[y0:y1, x0:x1] = keep * 255
    return out


def cut(name: str) -> None:
    src = ROOT / "assets" / "scenes" / f"{name}.png"
    im = Image.open(src).convert("RGBA")
    rgb = np.asarray(im.convert("RGB"))
    acc = np.zeros(rgb.shape[:2], np.uint8)
    for i, poly in enumerate(FRONT[name]):
        if (i == 0 and name in EDGE) or (name, i) in EXACT:
            m = Image.new("L", im.size, 0)
            ImageDraw.Draw(m).polygon([(x * SC, y * SC) for x, y in poly], fill=255)
            part = np.asarray(m)
        else:
            part = _tight(rgb, poly)
        acc = np.maximum(acc, part)
    mask = Image.fromarray(acc).filter(ImageFilter.GaussianBlur(1.0))
    front = im.copy()
    front.putalpha(mask)
    front.save(ROOT / "assets" / "scenes" / f"{name}_front.png", optimize=True)
    # only the first shape (the big cut edge) throws the paper shadow; the small things on it are loose cut-outs
    edge = Image.new("L", im.size, 0)
    if name in EDGE:
        ImageDraw.Draw(edge).polygon([(x * SC, y * SC) for x, y in FRONT[name][0]], fill=255)
    else:
        edge = mask
    sh = Image.new("RGBA", im.size, (0, 0, 0, 0))
    sh.putalpha(edge.filter(ImageFilter.GaussianBlur(9)))
    sh.save(ROOT / "assets" / "scenes" / f"{name}_front_shadow.png", optimize=True)
    if cv2 is not None:
        hole = cv2.dilate((acc > 127).astype(np.uint8) * 255, np.ones((7, 7), np.uint8))
        back = cv2.inpaint(np.ascontiguousarray(rgb[:, :, ::-1]), hole, 9, cv2.INPAINT_TELEA)
        Image.fromarray(back[:, :, ::-1]).save(ROOT / "assets" / "scenes" / f"{name}_back.png", optimize=True)
    print("cut", name)


if __name__ == "__main__":
    for n in (sys.argv[1:] or list(FRONT)):
        cut(n)
