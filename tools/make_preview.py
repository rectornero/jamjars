"""Render a 1280x720 preview video of the sprites, Fury cut-in and evolution cut-in (for review only)."""
import json, math, os, subprocess, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
G = os.path.join(os.path.dirname(__file__), "..", "games", "contrary-garden")
A = os.path.join(G, "assets")
OUT = sys.argv[1] if len(sys.argv) > 1 else "/tmp/cg/preview.mp4"
FR = "/tmp/cg/frames"
os.makedirs(FR, exist_ok=True)
sm = json.load(open(f"{A}/sprites/sprites.json")); tm = json.load(open(f"{A}/tiles/tiles.json"))
TS = Image.open(f"{A}/tiles/garden_tiles.png")
CELL, PLOT = 82, (112, 196)
FPS = 30
font_metal = ImageFont.truetype(f"{A}/fonts/MetalMania-Regular.ttf", 56)
font_rock = ImageFont.truetype(f"{A}/fonts/NewRocker-Regular.ttf", 28)
font_rock_s = ImageFont.truetype(f"{A}/fonts/NewRocker-Regular.ttf", 22)
_cache = {}
def img(p):
    if p not in _cache: _cache[p] = Image.open(p).convert("RGBA")
    return _cache[p]
def x2(im): return im.resize((im.width * 2, im.height * 2), Image.NEAREST)
def tile(n):
    t = tm["tiles"][n]; return x2(TS.crop((t["col"] * 41, t["row"] * 41, t["col"] * 41 + 41, t["row"] * 41 + 41)))
def spr(kind, sp, form, anim, f):
    m = sm[kind][sp][form]; a = m["anims"][anim]; s = img(f"{A}/sprites/{m['file']}")
    f = f % a["frames"] if a["loop"] else min(f, a["frames"] - 1)
    return x2(s.crop((f * 48, a["row"] * 48, f * 48 + 48, a["row"] * 48 + 48)))
def crown(layer, lv, f):
    s = img(f"{A}/sprites/fury_crown_{layer}.png"); return x2(s.crop((f % 4 * 48, (lv - 1) * 48, f % 4 * 48 + 48, lv * 48)))
LAYOUT = {(0, 0): ("plants", "daisy", "S"), (1, 0): ("plants", "fern", "A"), (3, 0): ("flowers", "amp_lily", "BL"), (4, 1): ("plants", "thistle", "A"),
          (1, 2): ("plants", "rose", "B"), (2, 3): ("plants", "daisy", "BF"), (5, 3): ("plants", "moss", "W"), (0, 4): ("plants", "nightshade", "A"),
          (3, 4): ("flowers", "riot_poppy", "BL"), (2, 5): ("plants", "thistle", "S"), (4, 5): ("plants", "rose", "W"), (5, 0): ("flowers", "requiem_orchid", "S"),
          (1, 5): ("flowers", "hush_tulip", "BL"), (5, 5): ("plants", "fern", "W")}

def board(t, state):
    c = Image.new("RGBA", (1280, 720), (233, 220, 242, 255))
    g = ImageDraw.Draw(c)
    for y in range(720):  # sky gradient lilac dusk -> peach requiem
        k = y / 720; g.line([(0, y), (1280, y)], fill=(int(233 + (247 - 233) * k), int(220 + (227 - 220) * k), int(242 + (215 - 242) * k)))
    hh, hv = x2(img(f"{A}/tiles/hedge_h.png")), x2(img(f"{A}/tiles/hedge_v.png"))
    fh, fv = x2(img(f"{A}/tiles/fence_h.png")), x2(img(f"{A}/tiles/fence_v.png"))
    ox, oy = PLOT
    for i in range(6):
        c.alpha_composite(fh, (ox + i * CELL, oy - 24 - 52)); c.alpha_composite(fv, (ox + 6 * CELL + 28, oy + i * CELL))
        c.alpha_composite(hh, (ox + i * CELL, oy - 24)); c.alpha_composite(hh, (ox + i * CELL, oy + 6 * CELL))
        c.alpha_composite(hv, (ox - 24, oy + i * CELL)); c.alpha_composite(hv, (ox + 6 * CELL, oy + i * CELL))
    for y in range(6):
        for x in range(6):
            n = ["soil_a", "soil_b"][(x + y) % 2] + ("2" if (x * 7 + y * 3) % 5 == 0 else "")
            if state.get("crack") == (x, y): n = "soil_cracked"
            c.alpha_composite(tile(n), (ox + x * CELL, oy + y * CELL))
    c.alpha_composite(tile("stone"), (ox + 3 * CELL, oy + 2 * CELL)); c.alpha_composite(tile("grave"), (ox, oy + 2 * CELL))
    f6 = int(t * 6); f10 = int(t * 10)
    for (x, y), (k, sp, fm) in LAYOUT.items():
        fm = state.get("form", {}).get((x, y), fm)
        anim = "idle" if k == "plants" else ("bloom_idle" if fm == "BL" else "bud_idle")
        if sp == "amp_lily": anim = "anthem"
        fi = f6
        if state.get("fury") == (x, y): anim, fi = "fury", f10
        px, py = ox + x * CELL - 7, oy + y * CELL + 71 - 92
        jit = state.get("tremble", {}).get((x, y), 0)
        if jit: px += int(math.sin(t * 90) * jit)
        lv = state.get("crown", {}).get((x, y), 0)
        if lv: c.alpha_composite(crown("back", lv, f10), (px, py))
        s = spr(k, sp, fm, anim, fi)
        sq = state.get("squash", {}).get((x, y))
        if sq:
            s2 = s.resize((int(96 / sq), int(96 * sq)), Image.NEAREST); c.alpha_composite(s2, (px + (96 - s2.width) // 2, py + 96 - s2.height))
        elif not state.get("hide") == (x, y):
            c.alpha_composite(s, (px, py))
        if lv: c.alpha_composite(crown("front", lv, f10), (px, py))
        if state.get("cocoon") is not None and state.get("cocoon_at") == (x, y):
            cc = img(f"{A}/sprites/fx_evolve_cocoon.png"); fi2 = state["cocoon"]
            c.alpha_composite(x2(cc.crop((fi2 * 48, 0, fi2 * 48 + 48, 48))), (px, py))
    # side panel stub
    g = ImageDraw.Draw(c)
    g.rounded_rectangle((700, 196, 1180, 688), 10, fill=(255, 250, 246, 200), outline=(29, 16, 36), width=3)
    g.text((724, 214), "Contrary Garden", font=ImageFont.truetype(f"{A}/fonts/MetalMania-Regular.ttf", 44), fill=(29, 16, 36))
    g.text((726, 270), "pixel sprite preview (faces on)", font=font_rock_s, fill=(90, 68, 102))
    g.text((726, 310), state.get("caption", ""), font=font_rock, fill=(29, 16, 36))
    return c

def dim(c, a):
    ov = Image.new("RGBA", c.size, (28, 13, 36, int(255 * a))); return Image.alpha_composite(c, ov)

def band(c, x0, cols, bust=None, bust2=None, mix=0.0, edge=None, h=380, y=170, inset=0, title=None):
    """Slanted band from x0 (slides), with a bust inside."""
    sl = int(h * math.tan(math.radians(15)))
    w = 1280
    lay = Image.new("RGBA", c.size, (0, 0, 0, 0))
    m = Image.new("L", c.size, 0)
    ImageDraw.Draw(m).polygon([(x0 + sl, y), (x0 + w + sl, y), (x0 + w, y + h), (x0, y + h)], fill=255)
    grad = Image.new("RGBA", c.size)
    gd = ImageDraw.Draw(grad)
    for xx in range(1280):
        k = xx / 1279; col = tuple(int(cols[0][i] + (cols[1][i] - cols[0][i]) * k) for i in range(3))
        gd.line([(xx, 0), (xx, 720)], fill=col + (255,))
    lay.paste(grad, (0, 0), m)
    eg = ImageDraw.Draw(lay)
    ec = edge or (29, 16, 36)
    eg.line([(x0 + sl, y), (x0 + w + sl, y)], fill=ec, width=8); eg.line([(x0, y + h), (x0 + w, y + h)], fill=ec, width=8)
    # thorn teeth along the edges
    for xx in range(int(x0) + sl, int(x0) + w + sl, 38):
        eg.polygon([(xx, y), (xx + 10, y - 16), (xx + 16, y)], fill=ec)
        eg.polygon([(xx - sl, y + h), (xx - sl + 10, y + h + 16), (xx - sl + 16, y + h)], fill=ec)
    c = Image.alpha_composite(c, lay)
    if bust is not None:
        b = bust.resize((int(640 * h / 360), h), Image.LANCZOS)
        bx = int(x0 + 1280 - b.width - 40 - inset)
        c.alpha_composite(b, (bx, y))
        if bust2 is not None and mix > 0:
            b2 = bust2.resize(b.size, Image.LANCZOS); b2.putalpha(Image.eval(b2.getchannel("A"), lambda v: int(v * mix)))
            c.alpha_composite(b2, (bx, y))
    if title:
        g = ImageDraw.Draw(c)
        g.text((x0 + sl + 150, y + 40), title[0], font=ImageFont.truetype(f"{A}/fonts/MetalMania-Regular.ttf", 46), fill=(255, 250, 246), stroke_width=3, stroke_fill=(29, 16, 36))
        g.text((x0 + sl + 156, y + 100), title[1], font=font_rock, fill=(29, 16, 36))
    return c

def shake(c, amt, t):
    if amt <= 0: return c
    dx, dy = int(math.sin(t * 97) * amt), int(math.cos(t * 83) * amt)
    out = Image.new("RGBA", c.size, (28, 13, 36, 255)); out.alpha_composite(c, (dx, dy)); return out

def ease(k): return 1 - (1 - max(0, min(1, k))) ** 3

FURY_AT, EVO_AT, END = 2.0, 5.6, 9.4
DA, TH = (2, 3), (4, 1)
bust_d, bust_df = img(f"{A}/cutins/bust_daisy.webp"), img(f"{A}/cutins/bust_daisy_fury.webp")
bust_t = img(f"{A}/cutins/bust_thistle.webp")
n = int(END * FPS)
for i in range(n):
    t = i / FPS
    st = {"crown": {}, "form": {}, "tremble": {}, "squash": {}, "caption": "Idle: boxer rock on the beat"}
    sh = 0
    if t >= FURY_AT - 0.9:
        lv = 1 + min(2, int((t - (FURY_AT - 0.9)) / 0.3)); st["crown"][DA] = lv; st["fury"] = DA
        st["caption"] = f"Fury {lv}: thorn crown rises"
    c = None
    if FURY_AT <= t < FURY_AT + 0.9:  # Fury cut-in
        k = t - FURY_AT
        st["caption"] = "Fury cut-in (0.9 s)"
        c = dim(board(t, st), 0.4)
        x0 = -1280 + 1280 * ease(k / 0.12) if k < 0.75 else -1280 * ease((k - 0.75) / 0.15)
        mix = 0.0 if k < 0.35 else min(1, (k - 0.35) / 0.1)
        c = band(c, x0 - 60, [(194, 36, 59), (255, 154, 60)], bust_d, bust_df, mix, inset=60, title=("Daisy Who Devoured the Dawn", "Fury 3: it holds a grudge"))
        if mix >= 1: sh = 8 * max(0, 1 - (k - 0.45) / 0.3)
        c = shake(c, sh, t)
    elif t >= FURY_AT + 0.9 and t < EVO_AT:
        st["caption"] = "Fury pose: roar, crown, sparks"
    if t >= EVO_AT:  # evolution show, thistle A -> AF
        k = t - EVO_AT
        st["fury"] = None; st["crown"] = {}
        st["caption"] = "Evolution show (2.6 s)"
        if k < 0.5:
            st["tremble"][TH] = 1 + k * 10; st["crack"] = TH; c = board(t, st)
        elif k < 1.0:
            st["crack"] = TH; st["cocoon_at"] = TH; st["cocoon"] = min(3, int((k - 0.5) / 0.125)); c = dim(board(t, st), 0.88 * ease((k - 0.5) / 0.3))
        elif k < 2.1:  # strike + cut-in hold
            st["crack"] = TH; st["cocoon_at"] = TH; st["cocoon"] = 3
            c = dim(board(t, st), 0.88)
            if k < 1.15:
                bolt = img(f"{A}/sprites/fx_evolve_bolt.png"); bf = int((k - 1.0) / 0.05) % 3
                b = bolt.crop((bf * 24, 0, bf * 24 + 24, 96)).resize((72, 288), Image.NEAREST)
                c.alpha_composite(b, (PLOT[0] + TH[0] * CELL + 5, PLOT[1] + TH[1] * CELL + 70 - 288))
                sh = 18 * (1 - (k - 1.0) / 0.15)
            if k >= 1.1:
                kk = k - 1.1
                x0 = 1280 - 1280 * ease(kk / 0.14) if kk < 0.75 else 0
                c = band(c, x0 + 400, [(43, 29, 64), (123, 63, 228)], bust_t, h=420, y=110, inset=400)
                if kk >= 0.12:
                    g = ImageDraw.Draw(c)
                    a = int(255 * min(1, (kk - 0.12) / 0.08))
                    ty = 590 - int(30 * (1 - ease((kk - 0.12) / 0.12)))
                    g.text((470, ty), "Throne of a Thousand Thorns", font=font_metal, fill=(241, 214, 255, a), stroke_width=3, stroke_fill=(29, 16, 36, a))
                    g.text((476, ty + 66), "common thistle  ·  thrash", font=font_rock, fill=(233, 220, 242, a))
            c = shake(c, sh, t)
        else:  # shrink into the tile, new sprite pops
            kk = k - 2.1
            st["form"][TH] = "AF"
            if kk < 0.25:
                st["hide"] = TH
                c = dim(board(t, st), 0.88 * (1 - kk / 0.25))
                s = 1 - ease(kk / 0.25)
                b = bust_t.resize((max(8, int(747 * s)), max(4, int(420 * s))), Image.LANCZOS)
                tx = PLOT[0] + TH[0] * CELL + 41; ty = PLOT[1] + TH[1] * CELL + 41
                cx = int(tx + (870 - tx) * s - b.width / 2); cy = int(ty + (360 - ty) * s - b.height / 2)
                c.alpha_composite(b, (cx, cy))
            else:
                sq = 1.2 - 0.2 * ease((kk - 0.25) / 0.2) if kk < 0.45 else None
                if sq: st["squash"][TH] = sq
                st["caption"] = "New form pops in (squash 1.2 to 1.0)"
                c = board(t, st)
    if c is None:
        c = board(t, st)
    c.convert("RGB").save(f"{FR}/f{i:04d}.png")
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", str(FPS), "-i", f"{FR}/f%04d.png", "-pix_fmt", "yuv420p", "-crf", "20", OUT], check=True)
print("wrote", OUT, n, "frames")
