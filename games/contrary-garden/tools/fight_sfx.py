"""Battle and Merch Stand sound pass (15 Dec, Nero 01:04 "Refine audio things for battle and gacha",
01:05 "We just need it to sound good"). Code-made, numpy only, no samples, no tunes (single strikes and
chords only, never a melody), nothing harsh or detuned.

Every sound is built in layers (transient + body + texture + air), comes in a few seeded variants
(<name>_0.wav, _1, _2: the game picks one at random and never the same twice in a row), and is
loudness-matched (same short-term level, peaks under -1 dBFS) so the mix lives in code
(battle_screen.MIX / merch_rip.MIX), not in the files.

Writes assets/audio/fx/*.wav (44.1 kHz mono 16-bit). Run: python3 tools/fight_sfx.py [out_dir]"""
import numpy as np, wave, os, sys, zlib

SR = 44100
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio", "fx")
os.makedirs(OUT, exist_ok=True)
R = np.random.default_rng(1)

# ------------------------------------------------------------------ building blocks
def T(d): return np.arange(int(SR * d)) / SR
def Z(d): return np.zeros(int(SR * d))
def noise(d): return R.standard_normal(int(SR * d))
def expd(d, dec, att=0.001):
    x = T(d)
    return np.minimum(1.0, x / max(att, 1e-4)) * np.exp(-x / dec)
def adsr(d, a, h, r):
    """attack a, hold h, exponential-ish release over the rest"""
    x = T(d); e = np.ones_like(x)
    e[x < a] = x[x < a] / a
    rel = x > a + h
    e[rel] = np.exp(-(x[rel] - a - h) / max(r, 1e-4))
    return e
def swell(d, p=1.0):
    x = T(d) / d
    return np.sin(np.pi * x) ** p
def tone(f, d, ph=0.0):
    """f may be a number or an array (glide)"""
    if np.isscalar(f):
        return np.sin(2 * np.pi * f * T(d) + ph)
    return np.sin(2 * np.pi * np.cumsum(f) / SR + ph)
def glide(f0, f1, d, curve=1.0):
    x = (T(d) / d) ** curve
    return f0 * (f1 / f0) ** x
def biquad(x, kind, f, q=0.707):
    """RBJ cookbook filter. f may be an array (swept, coefficients per block)."""
    y = np.zeros_like(x)
    fs = np.broadcast_to(np.asarray(f, dtype=float), x.shape) if not np.isscalar(f) else None
    x1 = x2 = y1 = y2 = 0.0
    B = 64
    for s in range(0, len(x), B):
        fc = float(fs[s]) if fs is not None else float(f)
        fc = min(max(fc, 20.0), SR * 0.45)
        w = 2 * np.pi * fc / SR; cw = np.cos(w); al = np.sin(w) / (2 * q)
        if kind == "lp":   b0, b1, b2 = (1 - cw) / 2, 1 - cw, (1 - cw) / 2
        elif kind == "hp": b0, b1, b2 = (1 + cw) / 2, -(1 + cw), (1 + cw) / 2
        else:              b0, b1, b2 = al, 0.0, -al          # band-pass, 0 dB peak
        a0, a1, a2 = 1 + al, -2 * cw, 1 - al
        b0 /= a0; b1 /= a0; b2 /= a0; a1 /= a0; a2 /= a0
        for i in range(s, min(s + B, len(x))):
            v = x[i]
            o = b0 * v + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
            x2, x1, y2, y1 = x1, v, y1, o
            y[i] = o
    return y
def lp(x, f, q=0.707): return biquad(x, "lp", f, q)
def hp(x, f, q=0.707): return biquad(x, "hp", f, q)
def bp(x, f, q=1.0): return biquad(x, "bp", f, q)
def sat(x, g=2.0): return np.tanh(x * g) / np.tanh(g)
def place(buf, s, at, g=1.0):
    i = int(at * SR)
    if i >= len(buf): return
    s = np.array(s, dtype=float)
    k = min(len(s) // 4, int(SR * 0.004))
    if k > 8:
        s[-k:] *= np.linspace(1, 0, k) ** 2          # every layer ends at zero: no clicks when it stops
    n = min(len(s), len(buf) - i)
    buf[i:i + n] += s[:n] * g
def room(x, size=0.6, mix=0.18, tone_hz=5000, seed=3):
    """Small convolution room: a decaying, darkening noise tail. Gives synth sounds a place to live."""
    rr = np.random.default_rng(seed)
    n = int(SR * size)
    ir = rr.standard_normal(n) * np.exp(-np.arange(n) / (SR * size / 5.5))
    ir = lp(lp(ir, min(tone_hz, 4500)), min(tone_hz, 4500)); ir[: int(SR * 0.008)] = 0.0   # a dark room, never a hiss
    ir /= np.sqrt(np.sum(ir ** 2)) + 1e-9
    L = len(x) + n
    nf = 1 << (L - 1).bit_length()
    wet = np.fft.irfft(np.fft.rfft(x, nf) * np.fft.rfft(ir, nf), nf)[:L]
    out = np.zeros(L); out[: len(x)] += x * (1 - mix)
    return out + wet * mix * 1.6
def click(d=0.004, f=3500):
    return hp(noise(d), f) * expd(d, d / 3, 0.0002)
def thump(f0, f1, dec, d=None):
    d = d or dec * 6
    return tone(glide(f0, f1, d, 0.35), d) * expd(d, dec, 0.0015)
def bell(f, d, dec=0.5, bright=1.0):
    """Soft struck bar: harmonic-ish partials only (no clangy detune)."""
    x = T(d)
    s = np.zeros_like(x)
    for r, a, q in [(1, 1.0, 1.0), (2.0, 0.35 * bright, 0.55), (3.0, 0.12 * bright, 0.35), (4.16, 0.06 * bright, 0.2)]:
        s += a * np.sin(2 * np.pi * f * r * x) * np.exp(-x / (dec * q))
    return s * np.minimum(1, x / 0.003)
def pad(fs, d, att=0.02, rel=0.5, bright=2500):
    """A chord bloom: each note a few slightly spread saws, low-passed. One strike, no melody."""
    x = T(d); s = np.zeros_like(x)
    for f in fs:
        for det in (-0.004, 0.0, 0.0045):
            ph = R.random() * 2 * np.pi
            ff = f * (1 + det)
            for h in range(1, int(min(bright * 2.5, 12000) / ff) + 1):   # band-limited saw: no aliasing
                s += np.sin(2 * np.pi * ff * h * x + ph * h) / h
    s /= 3 * len(fs) * 1.5
    return lp(s, bright) * adsr(d, att, 0.05, rel)
def shimmer(d, f_lo=3000, f_hi=9000, dens=60, dec=0.05):
    """Sparkle dust: tiny high sine pings scattered across d."""
    b = Z(d)
    for _ in range(int(dens * d)):
        f = R.uniform(f_lo, f_hi); at = R.uniform(0, d * 0.85)
        place(b, tone(f, 0.12) * expd(0.12, dec * R.uniform(0.6, 1.4), 0.004), at, R.uniform(0.2, 1.0))
    return b * np.linspace(1.0, 0.4, len(b))
def whoosh(d, f0, f1, q=1.2, p=1.5):
    return bp(noise(d), glide(f0, f1, d)) * swell(d, p)
def grains(d, rate, dur=0.012, f=1800, jitter=0.5, decay=True):
    b = Z(d); at = 0.0
    while at < d:
        g = hp(noise(dur), f * R.uniform(0.7, 1.3)) * expd(dur, dur / 3, 0.0003)
        place(b, g, at, R.uniform(0.4, 1.0) * ((1 - at / d) if decay else 1.0))
        at += (1.0 / rate) * R.uniform(1 - jitter, 1 + jitter)
    return b

# ------------------------------------------------------------------ write
ST_TARGET = -14.0   # dBFS, loudest 50 ms window: every file the same, the mix is in code
def save(name, x, level=0.0):
    x = np.asarray(x, dtype=float)
    x = x - np.mean(x)
    n = int(SR * 0.05)
    st = max(np.sqrt(np.mean(x[i:i + n] ** 2)) for i in range(0, max(1, len(x) - n), n // 2)) + 1e-9
    x = x * (10 ** ((ST_TARGET + level) / 20) / st)
    pk = np.max(np.abs(x))
    if pk > 0.89:                     # soft-limit only the peaks above -1 dBFS
        over = np.abs(x) > 0.7
        x[over] = np.sign(x[over]) * (0.7 + 0.19 * np.tanh((np.abs(x[over]) - 0.7) / 0.19))
    fi = int(SR * 0.0015); x[:fi] *= np.linspace(0, 1, fi)         # never a click in
    # trim the silent tail, then a short fade out
    thr = 10 ** (-66 / 20); nz = np.nonzero(np.abs(x) > thr)[0]
    if len(nz): x = x[: min(len(x), nz[-1] + int(SR * 0.02))]
    fo = min(len(x), int(SR * 0.03)); x[-fo:] *= np.linspace(1, 0, fo)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((np.clip(x, -1, 1) * 32767).astype(np.int16).tobytes())
    return x
def variants(name, n, fn, level=0.0):
    global R
    for v in range(n):
        R = np.random.default_rng(zlib.crc32(name.encode()) % 10000 + v * 101)
        save("%s_%d" % (name, v), fn(v, R), level)

def jit(r, a=0.08): return 1.0 + r.uniform(-a, a)

# ================================================================== BATTLE: hits per band
# Each band its own material. Overgrowth (doom): heavy wood. Blight (grim): wet, dark thud.
# Mosh (pit): tight snare-like smack. Choir (epic): bright struck metal.
def hit_doom(v, r):
    b = Z(0.45); j = jit(r)
    place(b, click(0.004, 2500), 0, 0.6)
    place(b, thump(150 * j, 48, 0.09), 0, 1.0)
    place(b, sat(bp(noise(0.18), 320 * j, 1.4) * expd(0.18, 0.05), 2.5), 0.002, 0.9)
    place(b, bp(noise(0.06), 1400 * j, 2.0) * expd(0.06, 0.012), 0.0, 0.5)      # bark crack
    return room(b, 0.35, 0.12, 3500)
def hit_grim(v, r):
    b = Z(0.5); j = jit(r)
    place(b, click(0.003, 1800), 0, 0.4)
    place(b, thump(120 * j, 42, 0.11), 0, 1.0)
    place(b, lp(noise(0.25), 700 * j) * expd(0.25, 0.06), 0.003, 1.0)           # wet, dark body
    place(b, bell(196 * j, 0.4, 0.12, 0.5), 0.004, 0.22)                         # low dull ring
    return room(b, 0.45, 0.16, 2500)
def hit_pit(v, r):
    b = Z(0.35); j = jit(r)
    place(b, click(0.005, 4000), 0, 0.8)
    place(b, thump(210 * j, 90, 0.05), 0, 0.9)
    place(b, bp(noise(0.16), 2100 * j, 0.9) * expd(0.16, 0.035), 0.001, 1.0)     # snare-ish smack
    return room(b, 0.3, 0.12, 6000)
def hit_epic(v, r):
    b = Z(0.6); j = jit(r, 0.05)
    place(b, click(0.004, 5000), 0, 0.7)
    place(b, thump(170 * j, 70, 0.06), 0, 0.8)
    place(b, bell(880 * j, 0.5, 0.09, 0.8), 0.002, 0.35)                         # struck plate
    place(b, hp(noise(0.08), 6000) * expd(0.08, 0.015), 0, 0.15)
    return room(b, 0.5, 0.18, 7000)
for k, fn in [("doom", hit_doom), ("grim", hit_grim), ("pit", hit_pit), ("epic", hit_epic)]:
    variants("hit_" + k, 3, fn)

# a big hit (ultimates, stage dives): a sub boom and a short air blast, layered under the band hit
def hit_big(v, r):
    b = Z(1.1)
    place(b, thump(90 * jit(r), 34, 0.22, 1.0), 0, 1.0)
    place(b, lp(noise(0.7), glide(4000, 300, 0.7)) * expd(0.7, 0.16, 0.003), 0, 0.5)
    place(b, click(0.006, 2000), 0, 0.5)
    return room(b, 0.8, 0.2, 3000)
variants("hit_big", 2, hit_big)

# a plant goes down: a sappy pop and a leafy crunch (cartoon, never gory)
def ko(v, r):
    b = Z(0.7); j = jit(r)
    place(b, thump(180 * j, 60, 0.07), 0, 0.8)
    place(b, tone(glide(900 * j, 250, 0.08), 0.08) * expd(0.08, 0.03), 0.0, 0.5)          # the pop
    place(b, bp(noise(0.3), glide(1800, 500, 0.3), 1.5) * expd(0.3, 0.07), 0.01, 0.8)        # squelch
    place(b, grains(0.35, 55, 0.008, 2500), 0.03, 0.45)                                    # leaf crunch
    return room(b, 0.4, 0.14, 4000)
variants("ko", 3, ko)

# ------------------------------------------------------------------ ranged shots: one per throw style
def shot(style):
    def fn(v, r):
        j = jit(r)
        if style == "throw":
            b = Z(0.3); place(b, whoosh(0.22, 500 * j, 1500, 1.0), 0, 1.0)
        elif style == "whip":
            b = Z(0.3); place(b, whoosh(0.12, 600, 3000 * j, 0.8, 1.0), 0, 0.7)
            place(b, click(0.006, 3000), 0.11, 1.2); place(b, bp(noise(0.03), 2500, 1.2) * expd(0.03, 0.006), 0.11, 1.2)
        elif style == "scythe":
            b = Z(0.35); place(b, whoosh(0.25, 1200 * j, 4000, 2.0, 1.2), 0, 1.0)
            place(b, bell(2400 * j, 0.25, 0.05, 0.5), 0.12, 0.15)
        elif style == "flare":
            b = Z(0.4); place(b, hp(noise(0.3), 2500) * adsr(0.3, 0.01, 0.05, 0.08), 0, 0.6)
            place(b, lp(noise(0.3), 900) * expd(0.3, 0.07, 0.004), 0, 0.8)                       # fwoomp
        elif style == "fist":
            b = Z(0.25); place(b, whoosh(0.16, 250 * j, 800, 0.9), 0, 1.0)
        elif style == "spit":
            b = Z(0.3); place(b, tone(glide(500 * j, 180, 0.07), 0.07) * expd(0.07, 0.025), 0, 0.8)
            place(b, bp(noise(0.12), 1400 * j, 1.5) * expd(0.12, 0.03, 0.002), 0.005, 0.9)
        elif style == "jaws":
            b = Z(0.3); place(b, click(0.006, 2500), 0, 1.0); place(b, click(0.006, 2000), 0.06, 1.2)
            place(b, thump(260 * j, 120, 0.03), 0.06, 0.6)
        else:  # darts
            b = Z(0.25)
            for i in range(2):
                place(b, tone(glide(1800 * j, 900, 0.05), 0.05) * expd(0.05, 0.015), i * 0.045, 0.5)
                place(b, hp(noise(0.05), 3000) * swell(0.05), i * 0.045, 0.5)
        return room(b, 0.25, 0.1, 6000)
    return fn
for s in ["throw", "whip", "scythe", "flare", "fist", "spit", "jaws", "darts"]:
    variants("shot_" + s, 2, shot(s))

# a ranged hit pops like confetti: a small party pop and paper flutter
def conf_pop(v, r):
    b = Z(0.5); j = jit(r, 0.1)
    place(b, click(0.004, 3000), 0, 1.0)
    place(b, tone(glide(700 * j, 300, 0.05), 0.05) * expd(0.05, 0.015), 0, 0.6)
    place(b, grains(0.4, 70, 0.006, 5000), 0.03, 0.35)
    return b
variants("conf_pop", 3, conf_pop)

# ------------------------------------------------------------------ brawl moves (Nero 00:46: "each feel unique")
def mv_leap(v, r):
    b = Z(0.5); place(b, bp(noise(0.08), 400, 1.0) * expd(0.08, 0.02), 0, 0.6)                  # push-off
    place(b, whoosh(0.4, 350 * jit(r), 1600, 1.2, 1.3), 0.02, 1.0)
    return b
def mv_burrow(v, r):
    b = Z(0.75)
    place(b, bp(noise(0.12), 900, 1.0) * expd(0.12, 0.03), 0, 0.9)                              # digs in
    rum = lp(noise(0.65), 220 * jit(r)) * swell(0.65, 0.7) * (0.7 + 0.3 * np.sin(2 * np.pi * 11 * T(0.65)))
    place(b, rum, 0.05, 1.0); place(b, grains(0.6, 35, 0.01, 900), 0.08, 0.4)
    return b
def mv_burst(v, r):
    b = Z(0.6); place(b, thump(130 * jit(r), 45, 0.1), 0, 1.0)
    place(b, lp(noise(0.3), 1200) * expd(0.3, 0.06, 0.002), 0, 0.8)
    place(b, grains(0.45, 60, 0.008, 1500), 0.04, 0.6)
    return room(b, 0.35, 0.12, 3000)
def mv_swing(v, r):
    b = Z(0.65); x = T(0.18)
    creak = lp(np.sign(np.sin(2 * np.pi * (95 + 30 * np.sin(2 * np.pi * 7 * x)) * x)), 900) * expd(0.18, 0.06, 0.01)
    place(b, creak, 0, 0.35)
    d = 0.5; sw = bp(noise(d), 300 + 1400 * np.sin(np.pi * T(d) / d), 1.6) * swell(d, 1.2)          # swoops down and up
    place(b, sw, 0.06, 1.0)
    return b
def mv_morph(v, r):
    b = Z(0.8)
    place(b, lp(noise(0.7), 500) * swell(0.7, 1.0) * (0.6 + 0.4 * np.sin(2 * np.pi * 5 * T(0.7))), 0, 0.6)  # slosh
    for i in range(7):
        f = R.uniform(260, 520); dd = R.uniform(0.04, 0.07)
        place(b, tone(glide(f, f * 2.1, dd), dd) * expd(dd, dd / 2.5, 0.003), 0.04 + i * 0.09 + R.uniform(0, 0.03), 0.5)
    place(b, tone(glide(300, 700, 0.06), 0.06) * expd(0.06, 0.02), 0.66, 0.7)                  # reforms: blip
    return b
def mv_dash(v, r):
    b = Z(0.5); at = 0.0; gap = 0.07
    while at < 0.42:
        place(b, lp(noise(0.03), 1200) * expd(0.03, 0.008, 0.001), at, R.uniform(0.6, 1.0)); at += gap; gap *= 0.86
    place(b, whoosh(0.35, 300, 1100, 1.0, 1.0), 0.08, 0.7)
    return b
def mv_hop(v, r):
    b = Z(0.22); place(b, click(0.005, 2200), 0, 0.9)
    place(b, thump(300 * jit(r), 140, 0.025), 0.0, 0.6); place(b, whoosh(0.15, 600, 1600, 1.0), 0.02, 0.4)
    return b
def mv_fling(v, r):
    b = Z(0.6); d = 0.5
    whr = bp(noise(d), glide(500, 1600 * jit(r), d), 2.0) * (0.55 + 0.45 * np.sin(2 * np.pi * glide(14, 26, d).cumsum() / SR)) * swell(d, 0.8)
    place(b, whr, 0, 1.0)
    return b
def mv_land(v, r):
    b = Z(0.4); place(b, thump(110 * jit(r), 45, 0.07), 0, 1.0)
    place(b, grains(0.25, 50, 0.008, 1200), 0.01, 0.5)
    return room(b, 0.3, 0.1, 3000)
for nm, fn, n in [("mv_leap", mv_leap, 2), ("mv_burrow", mv_burrow, 2), ("mv_burst", mv_burst, 2), ("mv_swing", mv_swing, 2),
                  ("mv_morph", mv_morph, 2), ("mv_dash", mv_dash, 2), ("mv_hop", mv_hop, 3), ("mv_fling", mv_fling, 2), ("mv_land", mv_land, 3)]:
    variants(nm, n, fn)

# brawl contact: plant fibre tearing, layered with the band hit
def rip(v, r):
    b = Z(0.3); d = 0.2
    place(b, bp(noise(d), glide(2500, 900, d), 1.2) * (0.5 + 0.5 * (R.random(int(SR * d)) > 0.7)) * expd(d, 0.06, 0.003), 0, 1.0)
    place(b, click(0.004, 1500), 0, 0.5)
    return b
variants("rip", 3, rip)
# 21 Dec fight feel: a melee blow whipping through the air just before it lands (short, airy, rising)
def swish(v, r):
    d = 0.17; b = Z(0.24)
    x = T(d) / d
    env = (x ** 2.2) * np.exp(-((x - 0.78) ** 2) / 0.02)
    env = env / (env.max() + 1e-9)
    place(b, bp(noise(d), glide(600 * jit(r, 0.15), 3400 * jit(r, 0.1), d, 1.6), 1.8) * env, 0, 1.0)
    place(b, hp(noise(0.03), 4000) * expd(0.03, 0.008, 0.001), d * 0.8, 0.35)           # the tip snapping past
    return b
variants("swish", 3, swish)

# ------------------------------------------------------------------ support
def sup_heal(v, r):
    root = [784.0, 698.5][v]                           # one soft chord strike (root + fifth + octave)
    b = Z(1.2)
    place(b, hp(noise(0.9), 4000) * adsr(0.9, 0.15, 0.1, 0.25), 0, 0.05)                       # air
    for f, a in [(root, 1.0), (root * 1.5, 0.6), (root * 2, 0.35)]:
        place(b, tone(f, 1.0) * adsr(1.0, 0.04, 0.05, 0.3), 0.01, a * 0.4)
    place(b, shimmer(0.8, 3500, 7500, 25, 0.06), 0.05, 0.25)
    return room(b, 0.7, 0.25, 8000)
variants("sup_heal", 2, sup_heal)
def sup_shield(v, r):
    b = Z(0.7)
    place(b, tone(glide(220, 660 * jit(r, 0.05), 0.12, 0.5), 0.12) * expd(0.12, 0.08, 0.005), 0, 0.8)   # bubble up
    place(b, bell(1320 * jit(r, 0.03), 0.6, 0.18, 0.4), 0.08, 0.3)                                       # glassy
    place(b, lp(noise(0.2), 400) * expd(0.2, 0.05), 0, 0.4)
    return room(b, 0.5, 0.2, 7000)
variants("sup_shield", 2, sup_shield)

# ------------------------------------------------------------------ ultimate ticket cut-in (Nero 00:59)
def ult_in(v, r):
    b = Z(0.45); place(b, whoosh(0.4, 300, 3500, 1.3, 2.0), 0, 1.0)
    place(b, hp(noise(0.4), 5000) * swell(0.4, 3.0), 0, 0.3)
    return b
variants("ult_in", 2, ult_in)
def ult_slam(side):
    def fn(v, r):
        b = Z(1.6)
        place(b, thump(95, 32, 0.25, 1.2), 0, 1.0)                                    # sub boom
        place(b, click(0.008, 1500), 0, 0.7)
        place(b, lp(noise(0.06), 1500) * expd(0.06, 0.015), 0, 0.8)                    # the stamp
        if side == "you":   # bright major stab, one strike
            fs = [329.6, 415.3, 493.9, 659.3]; bright = 4200
            place(b, shimmer(1.2, 4000, 9000, 30, 0.07), 0.03, 0.25)
        else:               # dark power chord, one strike (root + fifth), heavier
            fs = [110.0, 164.8, 220.0]; bright = 1600
        st = sat(pad(fs, 1.3, 0.004, 0.32, bright), 1.6)
        place(b, st, 0.0, 0.8)
        return room(b, 1.0, 0.22, 5000)
    return fn
variants("ult_slam_you", 1, ult_slam("you"))
variants("ult_slam_rival", 1, ult_slam("rival"))
def ult_tear(v, r):
    b = Z(0.35); d = 0.25
    place(b, bp(noise(d), glide(1500, 3500, d), 1.0) * (0.4 + 0.6 * (R.random(int(SR * d)) > 0.55)) * adsr(d, 0.01, 0.12, 0.05), 0, 1.0)
    return b
variants("ult_tear", 2, ult_tear)

# fight start (each round): an iron bell strike and a low hit, instead of the 2.6 s riff
def fight_bell(v, r):
    b = Z(1.6)
    place(b, bell(523.3, 1.5, 0.35, 0.8), 0, 0.6)
    place(b, bell(523.3, 1.2, 0.3, 0.8), 0.16, 0.45)                                # ding-ding, same note
    place(b, thump(110, 45, 0.12), 0, 0.8)
    return room(b, 0.9, 0.22, 6000)
variants("fight_bell", 1, fight_bell)

# ================================================================== MERCH STAND (gacha)
def dig(v, r):
    b = Z(0.4); place(b, lp(noise(0.25), 1400 * jit(r)) * expd(0.25, 0.05, 0.004), 0, 1.0)
    place(b, grains(0.3, 60, 0.008, 1800), 0.01, 0.5); place(b, thump(140, 60, 0.04), 0, 0.4)
    return b
variants("gacha_dig", 3, dig)
def land(v, r):
    b = Z(0.15); place(b, click(0.004, 2000), 0, 0.6); place(b, thump(420 * jit(r), 260, 0.02), 0, 0.5)
    return b
variants("gacha_land", 2, land)
# tease: the soil cracks and light leaks; the best card in the haul sets how long and bright the rise is
def tease(level):
    L = {"rare": 0.5, "epic": 0.85, "legend": 1.2}[level]
    def fn(v, r):
        b = Z(L + 0.3)
        place(b, whoosh(L, 300, {"rare": 2500, "epic": 4500, "legend": 7000}[level], 1.5, 0.6) * np.linspace(0.3, 1, int(SR * L)), 0, 1.0)
        place(b, shimmer(L, 3000, 9000, {"rare": 15, "epic": 35, "legend": 60}[level], 0.05) * np.linspace(0.2, 1, int(SR * L)), 0, 0.4)
        if level != "rare":
            place(b, lp(noise(L), 120) * np.linspace(0, 1, int(SR * L)) ** 2, 0, 0.8)   # sub rumble builds
        return b
    return fn
for lv in ["rare", "epic", "legend"]:
    variants("gacha_tease_" + lv, 1, tease(lv))
# reveals (flip/dig up). Commons keep the quiet paper flip (Nero 14 Dec 15:34 "noisy").
def rev_rare(v, r):
    b = Z(1.0)
    place(b, click(0.004, 3000), 0, 0.5)
    place(b, bell(1318.5 * jit(r, 0.02), 0.9, 0.35, 0.6), 0.0, 0.6)
    place(b, bell(1975.5 * jit(r, 0.02), 0.8, 0.28, 0.5), 0.0, 0.35)              # struck together: a dyad, not a tune
    place(b, shimmer(0.6, 4000, 9000, 30, 0.05), 0.02, 0.35)
    return room(b, 0.7, 0.22, 8000)
variants("gacha_rare", 2, rev_rare)
def rev_epic(v, r):
    b = Z(1.8)
    place(b, thump(120, 45, 0.15), 0, 0.8)
    place(b, pad([392.0, 493.9, 587.3, 784.0], 1.5, 0.01, 0.5, 4000), 0, 0.7)
    place(b, bell(1568, 1.2, 0.4, 0.5), 0.0, 0.35)
    place(b, shimmer(1.2, 3500, 9500, 45, 0.06), 0.02, 0.4)
    return room(b, 1.1, 0.25, 7000)
variants("gacha_epic", 2, rev_epic)
def rev_legend(v, r):
    b = Z(2.6)
    place(b, thump(85, 30, 0.3, 1.4), 0, 1.0)
    place(b, lp(noise(0.9), glide(5000, 400, 0.9)) * expd(0.9, 0.2, 0.002), 0, 0.5)
    place(b, pad([261.6, 329.6, 392.0, 523.3, 659.3], 2.2, 0.01, 0.8, 5000), 0, 0.8)
    place(b, bell(1046.5, 1.8, 0.6, 0.6), 0.0, 0.3); place(b, bell(2093, 1.4, 0.45, 0.4), 0.0, 0.2)
    place(b, shimmer(2.0, 3000, 10000, 60, 0.07), 0.02, 0.5)
    return room(b, 1.6, 0.28, 7000)
variants("gacha_legend", 1, rev_legend)
# the full-screen 5-star moment: a short rise into one big slam with a long shining tail
def sting(level):
    def fn(v, r):
        rise = 0.45 if level == "legend" else 0.3
        d = 3.2 if level == "legend" else 2.3
        b = Z(d)
        place(b, whoosh(rise, 400, 6000, 1.4, 0.5) * np.linspace(0.2, 1, int(SR * rise)) ** 1.5, 0, 0.8)
        t0 = rise
        place(b, thump(80, 28, 0.35 if level == "legend" else 0.25, 1.6), t0, 1.0)
        place(b, click(0.008, 1500), t0, 0.6)
        fs = [261.6, 329.6, 392.0, 523.3, 659.3, 784.0] if level == "legend" else [293.7, 370.0, 440.0, 587.3]
        place(b, sat(pad(fs, d - t0, 0.005, 1.0 if level == "legend" else 0.7, 5000), 1.3), t0, 0.9)
        place(b, hp(noise(d - t0), 6000) * expd(d - t0, 0.5 if level == "legend" else 0.3, 0.02), t0, 0.1)   # cymbal-like air
        place(b, shimmer(d - t0 - 0.2, 3000, 10000, 50, 0.08), t0 + 0.05, 0.45)
        return room(b, 1.8, 0.3, 7000)
    return fn
variants("sting_epic", 1, sting("epic"))
variants("sting_legend", 1, sting("legend"))
print("wrote", len([f for f in os.listdir(OUT) if f.endswith(".wav")]), "files to", os.path.abspath(OUT))
