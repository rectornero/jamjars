"""Tiny pixel-art kit for Contrary Garden sprites (studio-owned, drawn in code, no AI, no samples).

Every shape is drawn as a "part": a flat mask that gets a base colour, a light top-left rim,
a dark bottom-right rim and a 1 px Thorn Black outline, then is stacked on the frame.
Details (eyes, rivets, thorns) are single pixels drawn straight on the frame.
"""
import math
import numpy as np
from PIL import Image, ImageDraw


def hexc(h, a=255):
    h = h.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), a)


def mix(c1, c2, t):
    return tuple(int(round(c1[i] + (c2[i] - c1[i]) * t)) for i in range(3)) + (c1[3] if len(c1) > 3 else 255,)


# Pastel Metal sheet (https://claude.ai/artifact/LFefYvHJQBbyabBmj1mGBU) and the game's own hexes.
P = {k: hexc(v) for k, v in {
    "lav": "#e9dcf2", "peach": "#f7e3d7", "mint": "#bfe3c8", "bone": "#efe3d3", "lilac": "#c9a6dc",
    "soil": "#8a5a44", "soil2": "#7b4e3b", "hedge": "#5d8c4f", "blade": "#3f6b3a",
    "ink": "#1d1024", "bruise": "#5a4466", "ember": "#ff9a3c", "blood": "#c2243b", "void": "#7b3fe4",
    "chrome": "#c9c4e8", "abyss": "#2b1d40", "molten": "#ffb38a", "grave": "#1c0d24", "spectre": "#f1d6ff",
    "frost": "#9ec9ff", "rime": "#dff3ff", "ghost": "#f3e8f7", "tan": "#d9a77e", "stone": "#9a8ca6",
    "stone2": "#6f6380",
}.items()}
INK = P["ink"]


class Frame:
    def __init__(self, w=48, h=48):
        self.w, self.h = w, h
        self.img = np.zeros((h, w, 4), np.uint8)
        self.m = [(1, 0, 0, 0, 1, 0)]  # affine stack: x' = a x + b y + c ; y' = d x + e y + f

    # ---- transforms
    def push(self):
        self.m.append(self.m[-1])

    def pop(self):
        self.m.pop()

    def _mul(self, n):
        a, b, c, d, e, f = self.m[-1]
        A, B, C, D, E, F = n
        self.m[-1] = (a * A + b * D, a * B + b * E, a * C + b * F + c, d * A + e * D, d * B + e * E, d * C + e * F + f)

    def translate(self, x, y):
        self._mul((1, 0, x, 0, 1, y))

    def rotate(self, deg, cx=0, cy=0):
        r = math.radians(deg)
        co, si = math.cos(r), math.sin(r)
        self.translate(cx, cy)
        self._mul((co, -si, 0, si, co, 0))
        self.translate(-cx, -cy)

    def scale(self, sx, sy, cx=0, cy=0):
        self.translate(cx, cy)
        self._mul((sx, 0, 0, 0, sy, 0))
        self.translate(-cx, -cy)

    def T(self, x, y):
        a, b, c, d, e, f = self.m[-1]
        return (a * x + b * y + c, d * x + e * y + f)

    # ---- masks
    def mask(self, shapes):
        """shapes: list of ("poly", pts) / ("ell", cx, cy, rx, ry) / ("line", x0, y0, x1, y1, w)."""
        im = Image.new("L", (self.w, self.h), 0)
        dr = ImageDraw.Draw(im)
        for s in shapes:
            if s[0] == "poly":
                pts = [self.T(x, y) for x, y in s[1]]
                dr.polygon([(round(x), round(y)) for x, y in pts], fill=255)
            elif s[0] == "ell":
                _, cx, cy, rx, ry = s
                n = max(10, int((rx + ry) * 2))
                pts = [self.T(cx + rx * math.cos(2 * math.pi * i / n), cy + ry * math.sin(2 * math.pi * i / n)) for i in range(n)]
                dr.polygon([(round(x), round(y)) for x, y in pts], fill=255)
            elif s[0] == "line":
                _, x0, y0, x1, y1, w = s
                dx, dy = x1 - x0, y1 - y0
                L = math.hypot(dx, dy) or 1
                nx, ny = -dy / L * w / 2, dx / L * w / 2
                pts = [self.T(x0 + nx, y0 + ny), self.T(x1 + nx, y1 + ny), self.T(x1 - nx, y1 - ny), self.T(x0 - nx, y0 - ny)]
                dr.polygon([(round(x), round(y)) for x, y in pts], fill=255)
        return np.array(im) > 127

    def part(self, shapes, base, light=None, dark=None, outline=True, oc=INK):
        mk = self.mask(shapes) if not isinstance(shapes, np.ndarray) else shapes
        if not mk.any():
            return mk
        light = light if light is not None else mix(base, P["ghost"], 0.45)
        dark = dark if dark is not None else mix(base, INK, 0.35)
        if outline:
            o = _dilate(mk) & ~mk
            self.img[o] = oc
        self.img[mk] = base
        # dark rim on the bottom-right, light rim on the top-left
        dr = mk & ~_shift(mk, -1, -1)
        self.img[dr] = dark
        lt = mk & ~_shift(mk, 1, 1)
        self.img[lt] = light
        return mk

    def flat(self, shapes, col):
        mk = self.mask(shapes)
        self.img[mk] = col
        return mk

    def px(self, x, y, col, transform=True):
        if transform:
            x, y = self.T(x, y)
        x, y = int(round(x)), int(round(y))
        if 0 <= x < self.w and 0 <= y < self.h:
            if len(col) == 4 and col[3] < 255 and self.img[y, x, 3] > 0:
                a = col[3] / 255
                self.img[y, x, :3] = (self.img[y, x, :3] * (1 - a) + np.array(col[:3]) * a).astype(np.uint8)
            else:
                self.img[y, x] = col

    def pil(self):
        return Image.fromarray(self.img, "RGBA")


def _shift(m, dx, dy):
    out = np.zeros_like(m)
    h, w = m.shape
    xs, xd = (slice(0, w - dx), slice(dx, w)) if dx >= 0 else (slice(-dx, w), slice(0, w + dx))
    ys, yd = (slice(0, h - dy), slice(dy, h)) if dy >= 0 else (slice(-dy, h), slice(0, h + dy))
    out[yd, xd] = m[ys, xs]
    return out


def _dilate(m):
    return m | _shift(m, 1, 0) | _shift(m, -1, 0) | _shift(m, 0, 1) | _shift(m, 0, -1)


def outline_all(img, col=INK):
    """Outer outline around everything opaque (keeps silhouettes readable on soil)."""
    a = img[..., 3] > 0
    o = _dilate(a) & ~a
    img[o] = col
    return img
