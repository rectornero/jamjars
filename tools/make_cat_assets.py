#!/usr/bin/env python3
"""Contrary Cat: code-made assets (no AI, no samples). Banner art for the Mystery Parcel, and synth sounds.
Run from the repo root: python3 tools/make_cat_assets.py"""
import math, random, struct, wave
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / "games" / "contrary-cat" / "assets"
INK = (29, 16, 36); LAV = (233, 220, 242); PEACH = (247, 227, 215); MINT = (191, 227, 200)
CARD = (214, 172, 120); CARD_D = (176, 132, 86); TAPE = (240, 226, 190); BLOOD = (194, 36, 59); EYE = (255, 214, 90)


def banner():
    W, H = 1920, 800
    im = Image.new("RGB", (W, H), LAV)
    d = ImageDraw.Draw(im)
    for y in range(H):  # lavender to peach
        t = y / H
        d.line([(0, y), (W, y)], fill=tuple(int(LAV[i] * (1 - t) + PEACH[i] * t) for i in range(3)))
    # floorboards
    for i in range(0, W, 160):
        d.line([(i, 640), (i - 120, H)], fill=(222, 196, 186), width=4)
    d.rectangle([0, 630, W, 640], fill=(214, 190, 200))
    # the parcel
    bx0, by0, bx1, by1 = 620, 300, 1300, 700
    d.polygon([(bx0, by0), (bx1, by0), (bx1 + 70, by0 - 60), (bx0 + 70, by0 - 60)], fill=CARD_D, outline=INK, width=6)
    d.rectangle([bx0, by0, bx1, by1], fill=CARD, outline=INK, width=6)
    d.polygon([(bx1, by0), (bx1 + 70, by0 - 60), (bx1 + 70, by1 - 60), (bx1, by1)], fill=CARD_D, outline=INK, width=6)
    d.rectangle([bx0 + 300, by0, bx0 + 380, by1], fill=TAPE, outline=INK, width=3)
    # stamp: FRAGILE crossed out, CAT written over
    d.rounded_rectangle([bx0 + 40, by0 + 220, bx0 + 270, by0 + 300], 12, outline=BLOOD, width=6)
    d.line([(bx0 + 50, by0 + 290), (bx0 + 260, by0 + 230)], fill=BLOOD, width=8)
    # the cat: black head and ears out of a torn hole in the top, big eyes
    cx, cy = 1000, 235
    d.ellipse([cx - 120, cy - 110, cx + 120, cy + 70], fill=INK)
    d.polygon([(cx - 115, cy - 40), (cx - 90, cy - 190), (cx - 20, cy - 95)], fill=INK)
    d.polygon([(cx + 115, cy - 40), (cx + 90, cy - 190), (cx + 20, cy - 95)], fill=INK)
    d.polygon([(cx - 95, cy - 70), (cx - 85, cy - 150), (cx - 45, cy - 95)], fill=(120, 80, 120))
    d.polygon([(cx + 95, cy - 70), (cx + 85, cy - 150), (cx + 45, cy - 95)], fill=(120, 80, 120))
    for ex in (cx - 50, cx + 50):
        d.ellipse([ex - 32, cy - 48, ex + 32, cy + 8], fill=EYE)
        d.ellipse([ex - 8, cy - 44, ex + 8, cy + 4], fill=INK)
        d.ellipse([ex - 20, cy - 38, ex - 10, cy - 28], fill=(255, 255, 255))
    # torn cardboard flaps in front of the cat's chin
    d.polygon([(850, 300), (900, 282), (950, 304), (1010, 286), (1070, 304), (1150, 300), (1150, 330), (850, 330)], fill=CARD, outline=INK)
    d.rectangle([620, 300, 1300, 330], fill=CARD)
    d.line([(620, 300), (1300, 300)], fill=INK, width=6)
    # the shipping label: blank, the panel writes the banner title here (theme sign rect)
    sx0, sy0, sx1, sy1 = int(0.396 * W), int(0.15 * H), int(0.688 * W), int(0.26 * H)
    d.rounded_rectangle([sx0 - 10, sy0 - 10, sx1 + 10, sy1 + 10], 14, fill=(250, 246, 238), outline=INK, width=5)
    for x in range(sx0 + 20, sx1 - 20, 34):
        d.line([(x, sy1 + 2), (x + 14, sy1 + 2)], fill=(200, 190, 200), width=3)
    # little background parcels and a bow of yarn
    for (x, y, s) in [(180, 470, 150), (330, 530, 110), (1560, 480, 160), (1720, 540, 100)]:
        d.rectangle([x, y, x + s, y + s * 0.8], fill=CARD, outline=INK, width=4)
        d.rectangle([x + s * 0.42, y, x + s * 0.58, y + s * 0.8], fill=TAPE)
    d.ellipse([1430, 600, 1520, 680], fill=MINT, outline=INK, width=4)
    d.arc([1380, 560, 1480, 700], 200, 320, fill=INK, width=4)
    im.save(OUT / "ui" / "parcel_banner.png")


def tone(path, dur, fn, rate=22050, vol=0.6):
    n = int(dur * rate)
    with wave.open(str(path), "w") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate)
        frames = bytearray()
        ph = 0.0
        for i in range(n):
            t = i / rate
            f, a = fn(t / dur)
            ph += 2 * math.pi * f / rate
            v = a * (0.6 * math.sin(ph) + 0.25 * math.sin(2 * ph) + 0.15 * math.sin(3 * ph))
            frames += struct.pack("<h", int(max(-1, min(1, v * vol)) * 32767))
        w.writeframes(bytes(frames))


def sounds():
    a = OUT / "audio"
    env = lambda p: min(1, p * 12) * min(1, (1 - p) * 4)
    # meow: rising then falling glide
    tone(a / "meow.wav", 0.55, lambda p: (520 + 520 * math.sin(math.pi * min(1, p * 1.3)) * (1 - p * 0.4), env(p)))
    # mrrp: short trill up
    tone(a / "mrrp.wav", 0.22, lambda p: (420 + 380 * p + 40 * math.sin(p * 90), env(p)))
    # no: two low falling notes
    tone(a / "no.wav", 0.35, lambda p: (300 if p < 0.45 else 220, env(p) * (0 if 0.45 < p < 0.52 else 1)), vol=0.5)
    # purr: low rumble
    random.seed(4)
    tone(a / "purr.wav", 0.9, lambda p: (55 + 8 * math.sin(p * 150), (0.5 + 0.5 * math.sin(p * 2 * math.pi * 22)) * env(p)), vol=0.5)
    # step: a soft paw tick
    tone(a / "step.wav", 0.05, lambda p: (900 - 600 * p, 1 - p), vol=0.25)


def raw(path, dur, fn, rate=22050):
    """fn(t_seconds, i) -> sample in -1..1"""
    n = int(dur * rate)
    with wave.open(str(path), "w") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, fn(i / rate, i))) * 32767)) for i in range(n)))


def house_sounds():
    """v0.8: the vacuum's hum (seamless 2 s loop), claws on the bedroom door, the front door's creak."""
    a = OUT / "audio"
    rnd = random.Random(9)
    lp = [0.0]
    def vac(t, i):
        lp[0] = lp[0] * 0.85 + rnd.uniform(-1, 1) * 0.15          # brown-ish noise
        hum = math.sin(2 * math.pi * 120 * t) * 0.35 + math.sin(2 * math.pi * 240 * t) * 0.15
        wob = 0.8 + 0.2 * math.sin(2 * math.pi * 2 * t)            # 2 Hz wobble, whole cycles in 2 s
        return (lp[0] * 2.2 + hum) * wob * 0.45
    raw(a / "vacuum.wav", 2.0, vac)
    def scratch(t, i):
        k = (t * 9) % 1.0                                         # nine strokes a second
        env = (1 - k) ** 2 if t < 0.55 else 0
        return rnd.uniform(-1, 1) * env * (0.5 + 0.5 * math.sin(2 * math.pi * 1800 * t)) * 0.6
    raw(a / "scratch.wav", 0.6, scratch)
    def creak(t, i):
        f = 140 + 60 * math.sin(t * 7)
        env = min(1, t * 10) * min(1, (0.7 - t) * 5)
        return (math.sin(2 * math.pi * f * t) * 0.5 + math.sin(2 * math.pi * f * 2.02 * t) * 0.3) * env * (0.6 + 0.4 * math.sin(2 * math.pi * 31 * t)) * 0.6
    raw(a / "creak.wav", 0.7, creak)


if __name__ == "__main__" and "house" in __import__("sys").argv:
    house_sounds(); print("house sounds ok")
elif __name__ == "__main__" and "music" not in __import__("sys").argv:
    banner(); sounds(); print("ok")


def music():
    """Two gentle loops, written as notes and synthesised here: day (F major, music box over soft keys)
    and night (D minor, slower, with a low pad). Original progressions, no samples."""
    import array
    rate = 22050

    def render(path, bpm, chords, melody, wave_mel, pad_gain, bars_per_chord=1):
        beat = 60.0 / bpm
        total_beats = len(chords) * 4 * bars_per_chord
        n = int(total_beats * beat * rate)
        buf = [0.0] * n

        def add_note(f, start_b, dur_b, gain, kind):
            s0 = int(start_b * beat * rate)
            ln = int(dur_b * beat * rate)
            for i in range(ln):
                if s0 + i >= n:
                    break
                tt = i / rate
                if kind == "pluck":
                    env = math.exp(-tt * 4.0) * min(1, i / 60)
                    v = math.sin(2 * math.pi * f * tt) + 0.3 * math.sin(4 * math.pi * f * tt) * math.exp(-tt * 8)
                elif kind == "bell":
                    env = math.exp(-tt * 2.2) * min(1, i / 40)
                    v = math.sin(2 * math.pi * f * tt) + 0.25 * math.sin(2 * math.pi * f * 2.76 * tt) * math.exp(-tt * 6)
                else:  # pad
                    env = min(1, i / (rate * 0.4)) * min(1, (ln - i) / (rate * 0.4))
                    v = math.sin(2 * math.pi * f * tt) + 0.5 * math.sin(2 * math.pi * f * 1.003 * tt)
                buf[s0 + i] += v * env * gain

        def hz(m):
            return 440.0 * 2 ** ((m - 69) / 12)

        b = 0
        for ch in chords:
            for bar in range(bars_per_chord):
                root = ch[0]
                add_note(hz(root - 12), b, 4, 0.22, "pluck")
                if pad_gain > 0:
                    for m in ch:
                        add_note(hz(m), b, 4, pad_gain, "pad")
                for k, step in enumerate([0, 1, 2, 1, 0, 1, 2, 1]):
                    add_note(hz(ch[step]), b + k * 0.5, 0.5, 0.09, "pluck")
                b += 4
        for (m, start, dur) in melody:
            if m:
                add_note(hz(m), start, dur, 0.16, wave_mel)
        peak = max(abs(x) for x in buf) or 1
        data = array.array("h", [int(x / peak * 0.55 * 32767) for x in buf])
        with wave.open(str(path), "w") as w:
            w.setnchannels(1); w.setsampwidth(2); w.setframerate(rate)
            w.writeframes(data.tobytes())

    # Day: F  Dm  Bb  C / F  Am  Bb  C  (MIDI notes)
    F, Dm, Bb, C, Am, Gm = [65, 69, 72], [62, 65, 69], [58, 62, 65], [60, 64, 67], [57, 60, 64], [55, 58, 62]
    day_chords = [F, Dm, Bb, C, F, Am, Gm, C]
    mel = []
    tune = [(77, 0, 1), (76, 1, 0.5), (74, 1.5, 0.5), (72, 2, 2), (74, 4, 1), (77, 5, 1), (76, 6, 2),
            (74, 8, 1.5), (72, 9.5, 0.5), (70, 10, 2), (72, 12, 1), (74, 13, 1), (72, 14, 2),
            (77, 16, 1), (79, 17, 1), (81, 18, 2), (79, 20, 1), (76, 21, 1), (72, 22, 2),
            (74, 24, 1), (70, 25, 1), (69, 26, 2), (72, 28, 3), (None, 31, 1)]
    mel = [(m + 12 if m else None, s, d) for (m, s, d) in tune]
    render(OUT / "audio" / "music_day.wav", 92, day_chords, mel, "bell", 0.0)
    # Night: Dm  Bb  Gm  A
    A7 = [57, 61, 64]
    night_chords = [Dm, Bb, Gm, A7, Dm, Bb, Gm, A7]
    ntune = [(69, 0, 3), (70, 3, 1), (69, 4, 2), (65, 6, 2), (67, 8, 3), (65, 11, 1), (62, 12, 4),
             (69, 16, 3), (72, 19, 1), (70, 20, 2), (69, 22, 2), (67, 24, 2), (64, 26, 2), (62, 28, 4)]
    render(OUT / "audio" / "music_night.wav", 70, night_chords, [(m + 12, s, d) for (m, s, d) in ntune], "bell", 0.025)


if __name__ == "__main__" and "music" in __import__("sys").argv:
    music(); print("music ok")
