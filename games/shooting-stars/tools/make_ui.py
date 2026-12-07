"""Code-drawn Rescue Call look for the kit gacha panel (no AI, no references).
Writes assets/ui/: cards per rarity (owned, unknown), card back, sigils, panels, buttons, and the dock banner with a sign plate.
Run: python3 tools/make_ui.py  (needs Pillow; reads assets/dock.jpg)"""
from PIL import Image, ImageDraw, ImageFilter
import math, os
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'ui')
os.makedirs(OUT, exist_ok=True)
PLUM = (43, 35, 80); INK = (18, 12, 34); GOLD = (231, 180, 90); PAPER = (244, 234, 216)
RAR = {'common': (191, 227, 200), 'rare': (159, 208, 255), 'epic': (176, 123, 255), 'legend': (255, 207, 90)}

def star(d, c, r, col, n=4, inner=0.38):
    pts = []
    for i in range(n * 2):
        a = i * math.pi / n - math.pi / 2
        rr = r if i % 2 == 0 else r * inner
        pts.append((c[0] + math.cos(a) * rr, c[1] + math.sin(a) * rr))
    d.polygon(pts, fill=col)

def sigil(r, size=64):
    im = Image.new('RGBA', (size, size), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    c = size / 2; col = RAR[r] + (255,)
    if r == 'common': d.ellipse((10, 10, size - 10, size - 10), fill=col, outline=INK + (255,), width=3)
    elif r == 'rare': d.polygon([(c, 6), (size - 8, c), (c, size - 6), (8, c)], fill=col, outline=INK + (255,))
    elif r == 'epic': d.polygon([(c, 6), (size - 6, size - 10), (6, size - 10)], fill=col, outline=INK + (255,))
    else: star(d, (c, c), size / 2 - 3, col, 5, 0.45)
    im.save(f'{OUT}/sigil_{r}.png')

def card(r, known, w=200, h=300):
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    top = (64, 46, 110) if known else (30, 22, 52)
    for y in range(h):
        t = y / h
        col = tuple(int(top[i] * (1 - t) + INK[i] * t) for i in range(3))
        d.line([(6, y), (w - 6, y)], fill=col + (255,))
    rc = RAR[r]
    if known:
        glow = Image.new('RGBA', (w, h), (0, 0, 0, 0)); gd = ImageDraw.Draw(glow)
        gd.ellipse((20, 30, w - 20, 170), fill=rc + (90,))
        glow = glow.filter(ImageFilter.GaussianBlur(18)); im.alpha_composite(glow); d = ImageDraw.Draw(im)
    d.rounded_rectangle((3, 3, w - 4, h - 4), 14, outline=GOLD + (255,), width=5)
    d.rounded_rectangle((12, 12, w - 13, h - 13), 10, outline=rc + (255,), width=3)
    for (x, y) in [(20, 20), (w - 20, 20), (20, h - 20), (w - 20, h - 20)]:
        star(d, (x, y), 9, GOLD + (255,))
    if not known:
        d.text((w / 2 - 12, h / 2 - 40), '?', fill=rc + (255,), font_size=72) if hasattr(d, 'text') else None
    # rarity band at the bottom
    d.rectangle((24, h - 52, w - 24, h - 30), fill=rc + (230,))
    im.save(f'{OUT}/pennant_card_{r}{"" if known else "_unknown"}.png')

def back(w=200, h=300):
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.rounded_rectangle((3, 3, w - 4, h - 4), 14, fill=PLUM + (255,), outline=GOLD + (255,), width=5)
    for i in range(40):
        x = (i * 73) % (w - 30) + 15; y = (i * 131) % (h - 30) + 15
        d.ellipse((x, y, x + 3, y + 3), fill=(255, 255, 255, 140))
    star(d, (w / 2, h / 2), 60, GOLD + (255,), 4, 0.3)
    star(d, (w / 2, h / 2), 30, PAPER + (255,), 4, 0.3)
    d.ellipse((w / 2 - 74, h / 2 - 74, w / 2 + 74, h / 2 + 74), outline=GOLD + (255,), width=3)
    im.save(f'{OUT}/pennant_card_back.png')

def panel(name, fill, border, size=256, m=80):
    im = Image.new('RGBA', (size, size), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.rounded_rectangle((4, 4, size - 5, size - 5), 28, fill=fill, outline=border, width=6)
    d.rounded_rectangle((16, 16, size - 17, size - 17), 20, outline=border[:3] + (110,), width=2)
    for (x, y) in [(30, 30), (size - 30, 30), (30, size - 30), (size - 30, size - 30)]:
        star(d, (x, y), 10, border)
    im.save(f'{OUT}/{name}.png')

def button(name, fill, border, w=160, h=72):
    im = Image.new('RGBA', (w, h), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
    d.rounded_rectangle((2, 2, w - 3, h - 3), 14, fill=fill, outline=border, width=4)
    d.line([(18, 12), (w - 18, 12)], fill=(255, 255, 255, 50), width=3)
    im.save(f'{OUT}/{name}.png')

for r in RAR:
    sigil(r); card(r, True); card(r, False)
back()
panel('panel_thorn_dark', (18, 12, 34, 240), GOLD + (255,))
panel('panel_thorn_paper', (36, 28, 64, 245), GOLD + (255,))
button('button_normal', PLUM + (255,), GOLD + (255,))
button('button_hover', (70, 58, 120, 255), GOLD + (255,))
button('button_pressed', (30, 24, 58, 255), GOLD + (255,))
button('button_disabled', (40, 36, 52, 255), (110, 100, 90, 255))
button('button_primary_normal', GOLD + (255,), PAPER + (255,))
button('button_primary_hover', (245, 200, 120, 255), PAPER + (255,))
button('button_primary_pressed', (200, 150, 70, 255), PAPER + (255,))
# Dock banner with a sign plate for the title.
dock = Image.open(os.path.join(OUT, '..', 'dock.jpg')).convert('RGBA')
W, H = dock.size
d = ImageDraw.Draw(dock)
pw, ph = int(W * 0.42), int(H * 0.13)
x0, y0 = (W - pw) // 2, int(H * 0.06)
d.rounded_rectangle((x0, y0, x0 + pw, y0 + ph), 16, fill=INK + (235,), outline=GOLD + (255,), width=5)
star(d, (x0 + 22, y0 + ph / 2), 12, GOLD + (255,)); star(d, (x0 + pw - 22, y0 + ph / 2), 12, GOLD + (255,))
dock.convert('RGB').save(os.path.join(OUT, 'rescue_banner.jpg'), quality=88)
print('sign', (x0 / W, y0 / H, pw / W, ph / H))
