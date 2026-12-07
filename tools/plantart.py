"""Contrary Garden plant and flower pixel art, drawn in code (studio-owned, no AI).

Faces are ON by default (Nero, 7 Dec 14:03: "they are funnier"). Fury pushes the face to a roar.
A plant is drawn by draw(species, form, pose) into a 48x48 frame, feet at (24, 46).
"""
import math
from pixkit import Frame, P, INK, mix, outline_all

FOOT = (24, 46)


# ---------------------------------------------------------------- faces
def face(fr, cx, cy, size, mode, eye=None):
    """size 1 = seedling face, 2 = adult face. mode: rest, fury, hurt, wilt, dead, sing, hush."""
    eye = eye or P["ember"]
    glint = P["spectre"]
    ink, bone = INK, P["bone"]
    cx, cy = fr.T(cx, cy)
    cx, cy = int(round(cx)), int(round(cy))
    put = lambda x, y, c: fr.px(cx + x, cy + y, c, transform=False)
    if size == 1:
        if mode == "dead":
            for d in (-1, 1):
                put(2 * d, -1, ink)
            put(-1, 1, ink); put(0, 1, ink); put(1, 1, ink)
            return
        if mode in ("wilt", "sing", "hush"):
            for d in (-1, 1):
                put(2 * d, -1, ink)
            if mode == "sing":
                put(0, 1, ink); put(0, 2, ink)
            else:
                put(-1, 1, ink); put(0, 1, ink); put(1, 1, ink)
            return
        for d in (-1, 1):
            put(2 * d, 0, eye if mode != "hurt" else ink)
            put(3 * d, -1, ink); put(2 * d, -1, ink); put(1 * d, 0, ink) if mode == "fury" else None
        if mode == "fury":
            put(-1, 2, ink); put(0, 2, ink); put(1, 2, ink); put(-1, 3, bone); put(1, 3, bone); put(0, 3, ink)
        else:
            put(-1, 2, ink); put(0, 2, ink); put(1, 2, ink); put(1, 3, bone)
        return
    # ---- adult face
    if mode == "dead":
        for d in (-1, 1):
            for k in (-1, 0, 1):
                put(3 * d + k, -1 + k, ink); put(3 * d + k, -1 - k, ink)
        for x in range(-2, 3):
            put(x, 3, ink)
        return
    if mode == "sing":
        for d in (-1, 1):
            put(3 * d - 1, -1, ink); put(3 * d, -2, ink); put(3 * d + 1, -1, ink)
        for x in (-1, 0, 1):
            put(x, 2, ink); put(x, 4, ink)
        put(-2, 3, ink); put(2, 3, ink); put(-1, 3, P["blood"]); put(0, 3, mix(P["blood"], ink, .4)); put(1, 3, P["blood"])
        return
    if mode == "hush":
        for d in (-1, 1):
            put(3 * d - 1, -1, ink); put(3 * d, -1, ink); put(3 * d + 1, -1, ink)
        put(-1, 3, ink); put(0, 3, ink); put(1, 3, ink)
        return
    if mode == "wilt":
        for d in (-1, 1):
            put(3 * d - 1, -1, ink); put(3 * d, -1, ink); put(3 * d + 1, 0, ink)
            put(3 * d, 0, mix(eye, ink, .5))
        put(-2, 4, ink); put(-1, 3, ink); put(0, 3, ink); put(1, 3, ink); put(2, 4, ink)
        return
    if mode == "hurt":
        for d in (-1, 1):
            put(3 * d + d, -2, ink); put(3 * d, -1, ink); put(3 * d + d, 0, ink)
            put(3 * d - d, -1, ink)
        for x in range(-2, 3):
            put(x, 2, ink); put(x, 4, ink)
            put(x, 3, bone if x % 2 == 0 else ink)
        return
    # rest and fury: slanted ember eyes, brows angled in, fangs
    for d in (-1, 1):
        # brow: outer high, inner low
        put(5 * d, -4, ink); put(4 * d, -4, ink); put(3 * d, -3, ink); put(2 * d, -3, ink); put(1 * d, -2, ink)
        # eye socket + ember slit
        put(4 * d, -2, ink); put(3 * d, -2, eye); put(2 * d, -1, eye); put(4 * d, -1, eye); put(3 * d, -1, eye)
        put(5 * d, -1, ink); put(1 * d, -1, ink); put(2 * d, 0, ink); put(3 * d, 0, ink); put(4 * d, 0, ink)
        if mode == "fury":
            put(3 * d, -1, glint)
            put(6 * d, -5, ink); put(5 * d, -5, ink)
    if mode == "fury":
        # roar: open jaw with fangs top and bottom
        for x in range(-3, 4):
            put(x, 2, ink); put(x, 6, ink)
        for y in (3, 4, 5):
            put(-3, y, ink); put(3, y, ink)
            for x in (-2, -1, 0, 1, 2):
                put(x, y, mix(P["blood"], ink, 0.35 if y < 5 else 0.1))
        put(-2, 3, bone); put(2, 3, bone); put(-1, 5, bone); put(1, 5, bone)
    else:
        # grin with two fangs down
        for x in range(-3, 4):
            put(x, 3, ink)
        put(-3, 2, ink); put(3, 2, ink)
        put(-2, 4, bone); put(2, 4, bone)


# ---------------------------------------------------------------- shared kit
def stem(fr, x0, y0, x1, y1, col=None, w=2, thorns=True, bristle=False):
    col = col or P["hedge"]
    fr.part([("line", x0, y0, x1, y1, w)], col, light=P["mint"])
    if thorns:
        n = int(abs(y0 - y1) // 5)
        for i in range(1, n):
            t = i / n
            x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
            d = 1 if i % 2 else -1
            L = 3 if bristle else 2
            for k in range(1, L + 1):
                fr.px(x + d * (w / 2 + k - 0.5), y - k + 1, P["bone"] if k < L else INK)


def blade_leaf(fr, x, y, d, L=10, col=None, lift=0.0):
    """Serrated blade leaf from (x, y) going out to side d (+1/-1)."""
    col = col or P["blade"]
    up = 4 + lift * 4
    pts = [(x, y), (x + d * L * .3, y - up * .5 - 2), (x + d * L * .45, y - up * .5), (x + d * L * .65, y - up - 1),
           (x + d * L * .75, y - up * .8), (x + d * L, y - up - 2), (x + d * L * .7, y - up * .2), (x + d * L * .35, y + 1.5)]
    fr.part([("poly", pts)], col, light=P["hedge"])


def rivet(fr, x, y):
    fr.px(x, y, P["chrome"])
    fr.px(x + 1, y + 1, INK)


def horns(fr, cx, cy, s=1.0, col=None):
    col = col or P["bone"]
    for d in (-1, 1):
        pts = [(cx + d * 3 * s, cy), (cx + d * 6 * s, cy - 3 * s), (cx + d * 7 * s, cy - 7 * s), (cx + d * 5 * s, cy - 10 * s),
               (cx + d * 8.5 * s, cy - 7 * s), (cx + d * 8.5 * s, cy - 2 * s), (cx + d * 6 * s, cy + 1.5 * s)]
        fr.part([("poly", pts)], col, light=P["ghost"], dark=P["stone"])


def chain(fr, x0, y0, x1, y1, n=6):
    for i in range(n + 1):
        t = i / n
        x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
        fr.px(x, y, P["chrome"] if i % 2 == 0 else P["stone2"])
        fr.px(x, y + 1, INK)


def aura(fr, cx, cy, r, kind, phase):
    """Spiked aura behind a final form: void (A) or flame (B). Drawn first, unoutlined."""
    col = P["void"] if kind == "A" else P["ember"]
    hi = P["lilac"] if kind == "A" else P["molten"]
    n = 10
    pts = []
    for i in range(n * 2):
        a = math.pi * 2 * i / (n * 2) + phase * 0.3
        rr = r + (4 + ((i + phase) % 3)) if i % 2 == 0 else r - 1
        pts.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr * 0.9))
    fr.flat([("poly", pts)], mix(col, INK, 0.15))
    inner = [(cx + (x - cx) * 0.8, cy + (y - cy) * 0.8) for x, y in pts]
    fr.flat([("poly", inner)], hi)


def spiky_ring(cx, cy, r_in, r_out, n, rot=0.0, jag=0.0, squash=1.0):
    pts = []
    for i in range(n * 2):
        a = math.pi * 2 * i / (n * 2) + rot
        rr = r_out + (jag if (i // 2) % 2 else 0) if i % 2 == 0 else r_in
        pts.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr * squash))
    return pts


# palette by form: A = chrome/void, B = molten/ember, W = black/spectre
def form_cols(form):
    if form in ("A", "AF"):
        return {"acc": P["chrome"], "acc2": P["void"], "aura": "A"}
    if form in ("B", "BF"):
        return {"acc": P["molten"], "acc2": P["ember"], "aura": "B"}
    if form == "W":
        return {"acc": P["abyss"], "acc2": P["spectre"], "aura": None}
    return {"acc": P["bone"], "acc2": P["peach"], "aura": None}


def eye_for(form, mode):
    if form == "W":
        return P["spectre"]
    return P["ember"]


# ---------------------------------------------------------------- plants
def daisy(fr, form, po):
    fc = form_cols(form)
    hx, hy = 24 + po["hx"], 17 + po["bob"] + po["droop"] * 6
    if form == "S":
        hy = 28 + po["bob"] + po["droop"] * 3
        stem(fr, 24, 46, hx, hy + 4, thorns=False)
        blade_leaf(fr, 24, 42, -1, 9, lift=po["weapon"]); blade_leaf(fr, 24, 42, 1, 9, lift=po["weapon"])
        # closed bud: pointed bone petals with a face peeking out
        bud = [(hx - 6, hy + 4), (hx - 7, hy - 2), (hx - 4, hy - 9 - po["weapon"] * 2), (hx - 1, hy - 5), (hx, hy - 12 - po["weapon"] * 2),
               (hx + 1, hy - 5), (hx + 4, hy - 9 - po["weapon"] * 2), (hx + 7, hy - 2), (hx + 6, hy + 4)]
        fr.part([("poly", bud)], P["bone"], dark=P["lilac"])
        fr.part([("ell", hx, hy, 4.5, 3.5)], P["tan"], light=P["peach"])
        face(fr, hx, hy, 1, po["face"], eye_for(form, po["face"]))
        return
    final = form in ("AF", "BF")
    wild = form == "W"
    if final and po["aura"] is not None:
        aura(fr, hx, hy, 14, fc["aura"], po["aura"])
    stem(fr, 24, 46, hx, hy + 4, bristle=po["bristle"], w=3 if final or wild else 2)
    blade_leaf(fr, 24, 39, -1, 12, lift=po["weapon"]); blade_leaf(fr, 24, 33, 1, 11, lift=po["weapon"])
    if final:
        chain(fr, 21, 44, 27, 30, 7)
    # blade petals
    petal = P["bone"] if form in ("A", "B") else fc["acc"]
    if form == "A":
        petal = P["chrome"]
    if form == "B":
        petal = P["molten"]
    if wild:
        petal = P["abyss"]
    r_out = 13 + po["weapon"] * 2 + (1 if final else 0)
    rot = po["spin"]
    ring = spiky_ring(hx, hy, 7, r_out, 10, rot, jag=-2, squash=0.85)
    fr.part([("poly", ring)], petal, light=P["ghost"] if not wild else P["spectre"], dark=mix(petal, INK, .45))
    if wild:
        # one oversized blade petal
        big = [(hx + 3, hy - 2), (hx + 20, hy - 12 - po["weapon"] * 3), (hx + 6, hy + 3)]
        fr.part([("poly", big)], P["abyss"], light=P["spectre"])
    # core with the face
    core = P["tan"] if not wild else P["bruise"]
    fr.part([("ell", hx, hy, 6.5, 5.5)], core, light=P["peach"])
    if final:
        horns(fr, hx, hy - 5, 0.8)
        for a in range(0, 360, 60):
            rivet(fr, hx + math.cos(math.radians(a + 30)) * 9, hy + math.sin(math.radians(a + 30)) * 7.5)
    face(fr, hx, hy, 2, po["face"], eye_for(form, po["face"]))


def fern(fr, form, po):
    fc = form_cols(form)
    final = form in ("AF", "BF")
    wild = form == "W"
    hx, hy = 24 + po["hx"], 20 + po["bob"] + po["droop"] * 6
    if form == "S":
        hy = 32 + po["bob"] + po["droop"] * 3
        stem(fr, 24, 46, hx, hy, thorns=False, w=3)
        # fiddlehead curl with a face
        fr.part([("ell", hx, hy - 3, 6, 6)], P["hedge"], light=P["mint"])
        fr.part([("ell", hx + 1, hy - 3, 3, 3)], mix(P["hedge"], P["mint"], .3))
        fr.px(hx + 6, hy - 9 - po["weapon"] * 2, P["bone"]); fr.px(hx + 5, hy - 8 - po["weapon"] * 2, P["bone"])
        blade_leaf(fr, 24, 43, -1, 8, lift=po["weapon"]); blade_leaf(fr, 24, 43, 1, 8, lift=po["weapon"])
        face(fr, hx, hy - 1, 1, po["face"], eye_for(form, po["face"]))
        return
    if final and po["aura"] is not None:
        aura(fr, hx, hy - 2, 15, fc["aura"], po["aura"])
    body = P["hedge"] if not wild else P["blade"]
    # sickle fronds, low to high
    w = po["weapon"]
    for i, (y, L) in enumerate([(40, 15), (33, 14), (26, 12)]):
        for d in (-1, 1):
            tip_up = 6 + w * 6 + (2 if d == 1 and wild else 0)
            pts = [(24, y + 2), (24 + d * L * .5, y - 2), (24 + d * L, y - tip_up), (24 + d * (L - 2), y - tip_up + 4),
                   (24 + d * L * .6, y + 1), (24 + d * 4, y + 4)]
            fr.part([("poly", pts)], P["blade"] if i % 2 else body, light=P["mint"] if not wild else P["hedge"])
            # serration
            for k in range(2, int(L * .8), 3):
                fr.px(24 + d * k, y + 2 - k * .25 + 1, P["mint"] if not wild else P["bone"])
    stem(fr, 24, 46, hx, hy + 2, col=P["blade"], w=3, bristle=po["bristle"])
    # whip curl head: spiral of thorns
    r = 8 if not wild else 9
    fr.part([("ell", hx, hy - 3, r, r)], body, light=P["mint"])
    fr.part([("ell", hx + 2, hy - 4, r * .55, r * .55)], mix(body, P["mint"], .35))
    for k in range(10):
        a = k * 0.9 + po["spin"]
        rr = r - k * 0.6
        fr.px(hx + math.cos(a) * rr, hy - 3 + math.sin(a) * rr, P["bone"] if k % 2 else INK)
    # the whip: a tail that lashes out (raised on hover)
    tail = [(hx + r - 1, hy - 4), (hx + r + 6 + w * 5, hy - 10 - w * 6), (hx + r + 2, hy - 1)]
    fr.part([("poly", tail)], P["blade"], light=P["hedge"])
    fr.px(hx + r + 6 + w * 5, hy - 11 - w * 6, P["bone"])
    if final:
        horns(fr, hx, hy - 9, 0.75)
        chain(fr, 20, 44, 27, 28, 8)
        rivet(fr, hx - 6, hy - 1); rivet(fr, hx + 6, hy + 1)
    face(fr, hx, hy - 2, 2, po["face"], eye_for(form, po["face"]))


def thistle(fr, form, po):
    fc = form_cols(form)
    final = form in ("AF", "BF")
    wild = form == "W"
    hx, hy = 24 + po["hx"], 14 + po["bob"] + po["droop"] * 6
    if form == "S":
        hy = 30 + po["bob"] + po["droop"] * 3
        blade_leaf(fr, 24, 44, -1, 10, lift=po["weapon"]); blade_leaf(fr, 24, 44, 1, 10, lift=po["weapon"])
        # spiked artichoke bud with a face
        bud = spiky_ring(hx, hy, 6, 9, 7, -math.pi / 2, squash=1.0)
        fr.part([("poly", bud)], P["hedge"], light=P["mint"])
        fr.part([("ell", hx, hy, 6, 6)], P["mint"], light=P["ghost"], dark=P["hedge"])
        tuft = [(hx - 4, hy - 5), (hx - 2, hy - 11 - po["weapon"] * 2), (hx, hy - 7), (hx + 2, hy - 12 - po["weapon"] * 2), (hx + 4, hy - 5)]
        fr.part([("poly", tuft)], P["lilac"], light=P["spectre"], dark=P["void"])
        face(fr, hx, hy + 1, 1, po["face"], eye_for(form, po["face"]))
        return
    if final and po["aura"] is not None:
        aura(fr, 24, 26, 16, fc["aura"], po["aura"])
    armour = P["chrome"] if form in ("A", "AF") else (P["molten"] if form in ("B", "BF") else (P["abyss"] if wild else P["lilac"]))
    # root legs
    for d in (-1, 1):
        fr.part([("poly", [(24 + d * 2, 36), (24 + d * 8, 46), (24 + d * 4, 46), (24, 40)])], P["bruise"], light=P["lilac"])
    # riveted cuirass of bracts
    bx = 24 + po["hx"] * 0.5
    by = 30 + po["bob"]
    body = [(bx - 9, by - 8), (bx + 9, by - 8), (bx + 8, by + 4), (bx, by + 9), (bx - 8, by + 4)]
    fr.part([("poly", body)], armour, light=P["ghost"] if not wild else P["spectre"])
    for y in (by - 4, by + 1):
        for x in (bx - 6, bx, bx + 6):
            rivet(fr, x, y)
    # spiked shoulder pads
    for d in (-1, 1):
        sp = [(bx + d * 6, by - 9), (bx + d * 14, by - 12 - (2 if final else 0)), (bx + d * 12, by - 6), (bx + d * 15, by - 4), (bx + d * 8, by - 3)]
        fr.part([("poly", sp)], armour, light=P["ghost"] if not wild else P["spectre"])
    # mace arm: spiked ball on a haft, raised on hover
    w = po["weapon"]
    mx, my = bx + 13 + w * 2, by - 2 - w * 12
    if wild:
        mx, my = bx + 15 + w * 2, by - 4 - w * 12
    fr.part([("line", bx + 7, by + 2, mx, my, 2)], P["bruise"])
    mr = 4 if not wild else 6
    fr.part([("poly", spiky_ring(mx, my, mr, mr + 3, 6, po["spin"]))], P["stone"], light=P["chrome"])
    # spiky thistle head with the face
    head = P["lilac"] if not wild else P["bruise"]
    fr.part([("ell", hx, hy + 6, 7, 5)], P["mint"] if not wild else P["blade"], light=P["ghost"])
    crown = spiky_ring(hx, hy, 4, 10 + (2 if final else 0), 9, -math.pi / 2, squash=0.8)
    crown = [(x, min(y, hy + 2)) for x, y in crown]
    fr.part([("poly", crown)], head, light=P["spectre"], dark=P["void"])
    if final:
        horns(fr, hx, hy - 2, 0.8)
        chain(fr, bx - 8, by + 4, bx + 8, by + 4, 8)
    face(fr, hx, hy + 6, 2, po["face"], eye_for(form, po["face"]))


def rose(fr, form, po):
    fc = form_cols(form)
    final = form in ("AF", "BF")
    wild = form == "W"
    hx, hy = 24 + po["hx"], 16 + po["bob"] + po["droop"] * 6
    petal = P["blood"] if form not in ("A", "AF", "W") else (mix(P["blood"], P["void"], .45) if form != "W" else P["abyss"])
    if form in ("B", "BF"):
        petal = mix(P["blood"], P["ember"], .25)
    if form == "S":
        hy = 30 + po["bob"] + po["droop"] * 3
        stem(fr, 24, 46, hx, hy + 4, thorns=True, w=2)
        blade_leaf(fr, 24, 41, -1, 9, lift=po["weapon"]); blade_leaf(fr, 24, 41, 1, 9, lift=po["weapon"])
        bud = [(hx - 6, hy + 3), (hx - 6, hy - 3), (hx - 2, hy - 9 - po["weapon"] * 2), (hx + 1, hy - 7), (hx + 3, hy - 10 - po["weapon"] * 2), (hx + 6, hy - 3), (hx + 6, hy + 3)]
        fr.part([("poly", bud)], petal, light=mix(petal, P["peach"], .5))
        fr.part([("poly", [(hx - 6, hy + 5), (hx - 3, hy + 1), (hx, hy + 4), (hx + 3, hy + 1), (hx + 6, hy + 5), (hx, hy + 7)])], P["blade"], light=P["hedge"])
        face(fr, hx, hy - 2, 1, po["face"], eye_for(form, po["face"]))
        return
    if final and po["aura"] is not None:
        aura(fr, hx, hy, 15, fc["aura"], po["aura"])
    stem(fr, 24, 46, hx, hy + 8, w=3, bristle=po["bristle"])
    blade_leaf(fr, 24, 38, -1, 12, lift=po["weapon"]); blade_leaf(fr, 24, 31, 1, 11, lift=po["weapon"])
    # studded collar
    fr.part([("ell", hx, hy + 8, 7, 2.5)], P["abyss"], light=P["bruise"])
    for x in range(-5, 6, 3):
        fr.px(hx + x, hy + 8, P["chrome"])
    # the bloom is a jaw: upper and lower petal lips lined with fangs. Weapon raised = jaw opens wide.
    gap = 2 + po["weapon"] * 3 + (3 if po["face"] == "fury" else 0)
    big = 1.15 if (final or wild) else 1.0
    up = [(hx - 10 * big, hy - 1), (hx - 9 * big, hy - 8 * big), (hx - 4, hy - 12 * big), (hx, hy - 9 * big), (hx + 4, hy - 12 * big),
          (hx + 9 * big, hy - 8 * big), (hx + 10 * big, hy - 1), (hx, hy - gap / 2)]
    lo = [(hx - 9 * big, hy + gap / 2), (hx, hy + gap / 2 + 1), (hx + 9 * big, hy + gap / 2), (hx + 6, hy + 6 + gap / 2), (hx - 6, hy + 6 + gap / 2)]
    fr.part([("poly", lo)], petal, light=mix(petal, P["peach"], .5))
    fr.part([("poly", up)], petal, light=mix(petal, P["peach"], .55))
    # mouth interior + fangs
    for x in range(-7, 8):
        fr.px(hx + x, hy, INK)
        if gap > 3:
            for y in range(1, int(gap)):
                fr.px(hx + x, hy + y - 0.5, mix(P["blood"], INK, .55))
    for x in range(-7, 8, 2):
        fr.px(hx + x, hy + 1, P["bone"])
        fr.px(hx + x + 1, hy + gap / 2 + 0.5, P["bone"])
    if final:
        horns(fr, hx, hy - 9, 0.8)
        chain(fr, 21, 44, 26, 26, 8)
    if wild:
        # one oversized thorn-whip
        fr.part([("poly", [(24, 30), (40, 10 - po["weapon"] * 4), (42, 12 - po["weapon"] * 4), (26, 33)])], P["abyss"], light=P["spectre"])
    # eyes sit on the upper petal; the jaw is the mouth
    eye_y = hy - 5
    m = po["face"]
    eye = eye_for(form, m)
    for d in (-1, 1):
        if m == "dead":
            for k in (-1, 0, 1):
                fr.px(hx + 3 * d + k, eye_y + k, INK); fr.px(hx + 3 * d + k, eye_y - k, INK)
        elif m in ("wilt", "hush", "sing"):
            fr.px(hx + 3 * d - 1, eye_y, INK); fr.px(hx + 3 * d, eye_y, INK); fr.px(hx + 3 * d + 1, eye_y, INK)
        elif m == "hurt":
            fr.px(hx + 3 * d + d, eye_y - 1, INK); fr.px(hx + 3 * d, eye_y, INK); fr.px(hx + 3 * d + d, eye_y + 1, INK)
        else:
            fr.px(hx + 4 * d, eye_y - 2, INK); fr.px(hx + 3 * d, eye_y - 2, INK); fr.px(hx + 2 * d, eye_y - 1, INK)
            fr.px(hx + 3 * d, eye_y, eye); fr.px(hx + 2 * d, eye_y, eye); fr.px(hx + 4 * d, eye_y, INK)
            if m == "fury":
                fr.px(hx + 3 * d, eye_y, P["spectre"]); fr.px(hx + 5 * d, eye_y - 3, INK)


def moss(fr, form, po):
    fc = form_cols(form)
    final = form in ("AF", "BF")
    wild = form == "W"
    green = P["mint"] if not wild else P["hedge"]
    if form == "S":
        hy = 40 + po["bob"] + po["droop"] * 2
        mound = [(13, 46), (14, hy - 1), (18, hy - 5), (24, hy - 6 - po["weapon"]), (30, hy - 5), (34, hy - 1), (35, 46)]
        fr.part([("poly", mound)], green, light=P["ghost"], dark=P["hedge"])
        for x in (18, 24, 30):
            fr.px(x, hy - 6 - (1 if x == 24 else 0) - po["weapon"] * 2, P["bone"])
            fr.px(x, hy - 7 - (1 if x == 24 else 0) - po["weapon"] * 2, INK)
        face(fr, 24 + po["hx"] * .5, hy - 1, 1, po["face"], eye_for(form, po["face"]))
        return
    if final and po["aura"] is not None:
        aura(fr, 24, 30, 16, fc["aura"], po["aura"])
    # hunched golem: mound body, two stone fists, spiked crown
    by = 30 + po["bob"] + po["droop"] * 4
    hx = 24 + po["hx"] * .5
    body = [(8, 46), (9, by + 4), (13, by - 5), (19, by - 9), (29, by - 9), (35, by - 5), (39, by + 4), (40, 46)]
    fr.part([("poly", body)], green, light=P["ghost"], dark=P["hedge"])
    # moss tufts
    for x, y in ((12, by + 6), (36, by + 3), (16, by - 3), (31, by - 4), (24, by + 9)):
        fr.px(x, y, P["hedge"]); fr.px(x + 1, y, P["hedge"]); fr.px(x, y - 1, P["ghost"])
    # fists (raised on hover)
    w = po["weapon"]
    fist_r = 5 if not wild else 7
    for d in (-1, 1):
        fx = 24 + d * 16
        fy = 41 - w * 10 + (0 if d == -1 else (-w * 2))
        if wild and d == 1:
            fx, fy = 24 + 17, 38 - w * 12
        fr.part([("ell", fx, fy, fist_r, fist_r - 1)], P["stone"], light=P["chrome"], dark=P["stone2"])
        fr.px(fx - 1, fy - 1, P["stone2"]); fr.px(fx + 1, fy - 1, P["stone2"])
        if final:
            rivet(fr, fx, fy + 1)
    # spiked crown
    cr_y = by - 9
    crown = [(15, cr_y + 2)]
    for i, x in enumerate(range(16, 33, 4)):
        crown += [(x, cr_y - 6 - (3 if final and i == 2 else 0)), (x + 2, cr_y)]
    crown += [(33, cr_y + 2)]
    fr.part([("poly", crown)], P["bone"] if not final else P["chrome"], light=P["ghost"], dark=P["stone"])
    if final:
        horns(fr, hx, cr_y - 1, 0.9)
        chain(fr, 11, by + 9, 37, by + 9, 12)
    face(fr, hx, by + 1, 2, po["face"], eye_for(form, po["face"]))


def nightshade(fr, form, po):
    fc = form_cols(form)
    final = form in ("AF", "BF")
    wild = form == "W"
    bell = P["void"] if not wild else P["abyss"]
    glow = P["mint"]
    hx, hy = 24 + po["hx"], 16 + po["bob"] + po["droop"] * 6

    def war_bell(bx, by, r, face_mode=None, sw=0.0):
        pts = [(bx - r * .55, by - r), (bx + r * .55, by - r), (bx + r, by + r * .7), (bx + r * .6, by + r), (bx, by + r * .8),
               (bx - r * .6, by + r), (bx - r, by + r * .7)]
        fr.part([("poly", pts)], bell, light=P["lilac"], dark=mix(bell, INK, .4))
        # fanged rim with a green glow inside
        for x in range(int(-r * .8), int(r * .8) + 1):
            fr.px(bx + x, by + r * .75, glow if x % 2 else P["bone"])
        if face_mode:
            face(fr, bx, by - r * .2, 2 if r >= 6 else 1, face_mode, eye_for(form, face_mode))

    if form == "S":
        hy = 32 + po["bob"] + po["droop"] * 3
        stem(fr, 24, 46, hx, hy - 4, col=P["bruise"], w=2)
        blade_leaf(fr, 24, 42, -1, 8, lift=po["weapon"]); blade_leaf(fr, 24, 42, 1, 8, lift=po["weapon"])
        war_bell(hx, hy, 5, po["face"])
        return
    if final and po["aura"] is not None:
        aura(fr, hx, hy + 2, 15, fc["aura"], po["aura"])
    stem(fr, 24, 46, hx, hy - 6, col=P["bruise"], w=3, bristle=po["bristle"])
    blade_leaf(fr, 24, 40, -1, 11, lift=po["weapon"]); blade_leaf(fr, 24, 35, 1, 10, lift=po["weapon"])
    # arching branches with chained war bells, swung on hover
    w = po["weapon"]
    for d, bx, by in ((-1, hx - 13, hy + 10 - w * 8), (1, hx + 13, hy + 9 - w * 10)):
        fr.part([("line", hx, hy - 6, bx, by - 6, 2)], P["bruise"], light=P["lilac"])
        chain(fr, bx, by - 6, bx, by - 3, 2)
        war_bell(bx, by, 4 if not wild or d == -1 else 7)
    war_bell(hx, hy, 7, po["face"])
    if final:
        horns(fr, hx, hy - 7, 0.8)
        chain(fr, hx - 13, hy + 13, hx + 13, hy + 13, 10)


# ---------------------------------------------------------------- flowers (never fight; faces too)
def flower(fr, sp, form, po):
    hx, hy = 24 + po["hx"], 17 + po["bob"] + po["droop"] * 5
    if form == "S":
        hy = 28 + po["bob"]
        stem(fr, 24, 46, hx, hy + 3, w=2)
        blade_leaf(fr, 24, 41, -1, 8); blade_leaf(fr, 24, 41, 1, 8)
        col = {"lily": P["lilac"], "poppy": mix(P["blood"], P["ember"], .4), "tulip": P["void"], "iris": P["lilac"], "orchid": P["molten"]}[sp]
        bud = [(hx - 4, hy + 3), (hx - 5, hy - 2), (hx, hy - 10), (hx + 5, hy - 2), (hx + 4, hy + 3)]
        fr.part([("poly", bud)], col, light=P["ghost"])
        for k in (-4, 0, 4):  # spiked bud
            fr.px(hx + k * .9 + (1 if k < 0 else -1 if k > 0 else 0), hy - 3 - (5 if k == 0 else 0), P["bone"])
        face(fr, hx, hy - 1, 1, po["face"], P["ember"])
        return
    stem(fr, 24, 46, hx, hy + 6, w=2)
    blade_leaf(fr, 24, 39, -1, 10); blade_leaf(fr, 24, 33, 1, 10)
    open_ = po["open"]  # 0..1 petal spread (anthem pulses)
    if sp == "lily":
        # speaker-cone lily: lilac petals around a black cone with a chrome rim
        ring = spiky_ring(hx, hy, 6, 13 + open_ * 2, 6, -math.pi / 2, squash=0.85)
        fr.part([("poly", ring)], P["lilac"], light=P["spectre"], dark=P["void"])
        fr.part([("ell", hx, hy, 7, 6)], P["chrome"], light=P["ghost"])
        fr.part([("ell", hx, hy, 5, 4.5)], P["abyss"], light=P["bruise"])
        cx, cy = hx, hy
    elif sp == "poppy":
        col = mix(P["blood"], P["ember"], .4)
        ring = spiky_ring(hx, hy, 9, 12 + open_ * 2, 5, -math.pi / 2 + .3, jag=-1, squash=0.85)
        fr.part([("poly", ring)], col, light=P["molten"])
        for a in range(0, 360, 45):
            fr.px(hx + math.cos(math.radians(a)) * 10, hy + math.sin(math.radians(a)) * 8.5, P["chrome"])
        fr.part([("ell", hx, hy, 6, 5)], P["abyss"], light=P["bruise"])
        cx, cy = hx, hy
    elif sp == "tulip":
        cup = [(hx - 8 - open_ * 2, hy - 7), (hx - 4, hy - 4), (hx, hy - 9), (hx + 4, hy - 4), (hx + 8 + open_ * 2, hy - 7), (hx + 7, hy + 4), (hx, hy + 7), (hx - 7, hy + 4)]
        fr.part([("poly", cup)], P["void"], light=P["lilac"])
        # black veil: dark lace hanging from the cup
        for x in range(-9, 10, 2):
            for y in range(int(hy + 3), int(hy + 10 + (abs(x) % 4))):
                fr.px(hx + x, y, (*INK[:3], 190))
        cx, cy = hx, hy - 1
    elif sp == "iris":
        # glam iris: ruffled falls, peach beard, a sparkle
        for d in (-1, 1):
            fall = [(hx, hy), (hx + d * 12 + d * open_ * 2, hy + 2), (hx + d * 10, hy + 9), (hx + d * 3, hy + 6)]
            fr.part([("poly", fall)], P["lilac"], light=P["spectre"], dark=P["void"])
        std = [(hx - 6, hy - 1), (hx - 7, hy - 9), (hx - 2, hy - 14 - open_ * 2), (hx, hy - 9), (hx + 2, hy - 14 - open_ * 2), (hx + 7, hy - 9), (hx + 6, hy - 1)]
        fr.part([("poly", std)], P["lilac"], light=P["spectre"], dark=P["void"])
        fr.part([("ell", hx, hy - 3, 4.5, 4)], P["molten"], light=P["peach"])
        sp_x, sp_y = hx + 11, hy - 12
        for k in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
            fr.px(sp_x + k[0], sp_y + k[1], P["spectre"] if k != (0, 0) else P["ghost"])
        cx, cy = hx, hy - 3
    else:  # orchid: peach petals, a skull-white lip
        for a in (-150, -30, -90, 160, 20):
            r = math.radians(a)
            tip = (hx + math.cos(r) * (13 + open_ * 2), hy + math.sin(r) * (11 + open_ * 2))
            side = math.radians(a + 90)
            pts = [(hx + math.cos(side) * 3, hy + math.sin(side) * 3), tip, (hx - math.cos(side) * 3, hy - math.sin(side) * 3)]
            fr.part([("poly", pts)], P["molten"], light=P["peach"], dark=P["tan"])
        fr.part([("ell", hx, hy + 1, 6, 5.5)], P["bone"], light=P["ghost"], dark=P["stone"])
        cx, cy = hx, hy + 1
    face(fr, cx, cy, 2, po["face"], P["ember"])


PLANTS = {"daisy": daisy, "fern": fern, "thistle": thistle, "rose": rose, "moss": moss, "nightshade": nightshade}
FLOWERS = {"lily", "poppy", "tulip", "iris", "orchid"}


def draw(species, form, pose):
    po = {"hx": 0, "bob": 0, "droop": 0.0, "weapon": 0.0, "face": "rest", "bristle": False, "aura": 0, "spin": 0.0, "open": 0.0}
    po.update(pose)
    if form == "W" and po["face"] == "rest":
        po["face"] = "rest"
    fr = Frame(48, 48)
    if species in PLANTS:
        PLANTS[species](fr, form, po)
    else:
        flower(fr, species, form, po)
    outline_all(fr.img)
    return fr.img
