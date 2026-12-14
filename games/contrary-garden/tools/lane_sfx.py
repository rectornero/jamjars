"""Lane clash sound effects (14 Dec 2026). Code-made, no samples: numpy only (scipy is used for speed if present).
Writes assets/audio/lane/*.wav (44.1 kHz mono 16-bit), the same format as tools/quiet_sfx.py.

Flavour: metal underneath (kicks, double-kick rolls, distorted power-chord stabs, crashes, one growl) and sugar
on top (bell chords struck all at once, glitter). These are sound effects, not tunes: no melodies, no note
sequences. Bell notes come from one pentatonic set so any cluster stays sweet.

Run from games/contrary-garden:  python3 tools/lane_sfx.py [out_dir]
Play in game with battle_screen._sfx("lane/<name>")."""
import os, sys
import numpy as np

here = os.path.dirname(os.path.abspath(__file__))
OUT_ARG = sys.argv[1] if len(sys.argv) > 1 else "assets/audio/lane"
sys.argv = sys.argv[:1]  # quiet_sfx.py reads argv[1] as its own output folder
exec(open(os.path.join(here, "quiet_sfx.py")).read().split("\n# tap:")[0])
OUT = OUT_ARG
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(1214)

try:
    from scipy.signal import lfilter
except ImportError:
    lfilter = None

if lfilter is not None:
    def lp(x, k): return lfilter([k], [1, -(1 - k)], x)

def _biquad(b, a, x):
    if lfilter is not None:
        return lfilter(b, a, x)
    y = np.zeros_like(x); x1 = x2 = y1 = y2 = 0.0
    for i, v in enumerate(x):
        o = b[0] * v + b[1] * x1 + b[2] * x2 - a[1] * y1 - a[2] * y2
        x2, x1 = x1, v; y2, y1 = y1, o; y[i] = o
    return y

def n_(d): return int(SR * d)
def buf(d): return np.zeros(n_(d))
def bp(x, f, q=4.0):  # band-pass (RBJ), used for vowel formants
    w0 = 2 * np.pi * f / SR; al = np.sin(w0) / (2 * q); a0 = 1 + al
    return _biquad(np.array([al, 0, -al]) / a0, np.array([1, -2 * np.cos(w0) / a0, (1 - al) / a0]), x)
def lp_sweep(x, k0, k1):  # low-pass whose cutoff glides from k0 to k1 (risers, swells)
    k = k0 * (k1 / k0) ** (np.arange(len(x)) / max(1, len(x) - 1))
    y = np.zeros_like(x); acc = 0.0
    for i, v in enumerate(x):
        acc += k[i] * (v - acc); y[i] = acc
    return y
def saw_f(freq):  # naive saw from a per-sample frequency array (filtered afterwards)
    ph = np.cumsum(freq) / SR
    return 2 * (ph - np.floor(ph + 0.5))
def bell2(f, d, dec=0.3):  # quiet_sfx bell without partials above 18 kHz (no aliasing on high notes)
    x = t(d); s = np.zeros(len(x))
    for r, a, q in [(1, 1, 1), (2.76, .4, .6), (5.4, .2, .35), (8.9, .1, .2)]:
        if f * r < 18000:
            s += a * np.sin(2 * np.pi * f * r * x) * np.exp(-x / (dec * q))
    return s * np.minimum(1, x / 0.002)
def kick2(d=0.45, f0=170, f1=50, drop=28, dec=8, click=0.5):  # punchier kick with a beater click
    x = t(d); f = f1 + (f0 - f1) * np.exp(-x * drop)
    s = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-x * dec)
    c = n_(0.004); s[:c] += hp(noise(0.004), 0.5) * click * np.linspace(1, 0, c)
    return s
def power(root, d, drive=6.0, bend=0.0, k=0.16, detune=0.004):  # distorted power chord: root, fifth, octave
    x = t(d); f = root * (1 + bend * (x / d)); s = np.zeros(len(x))
    for r in (1, 1.4983, 2):
        for dt in (-detune, detune):
            s += saw_f(f * r * (1 + dt))
    return lp(lp(dist(s / 6, drive), k), min(0.9, k * 1.6))
def crash(d, dec=0.6, k=0.35):  # cymbal: bright noise plus a few metal partials
    x = t(d)
    metal = sum(np.sin(2 * np.pi * f * x + rng.uniform(0, 6.28)) for f in (3150, 4270, 5340, 6810, 7930)) * 0.15
    return (hp(noise(d), k) + metal) * env(n_(d), 0.001, dec)
def snap(gain=1.0, bright=0.45):  # the click of two pieces locking together
    d = 0.06; x = t(d)
    s = hp(noise(d), bright) * env(n_(d), 0.0003, 0.006)
    s += (np.sin(2 * np.pi * 2400 * x) * 0.5 + np.sin(2 * np.pi * 3900 * x) * 0.3) * np.exp(-x / 0.008)
    return s * gain
PENTA = [1046.5, 1174.7, 1318.5, 1568.0, 1760.0]
def glitter(d, count, gain=0.3, dec=0.18):  # sugar: a shower of small bells, densest at the start
    b = buf(d)
    for _ in range(count):
        at = (rng.random() ** 2) * d * 0.7
        f = rng.choice(PENTA) * rng.choice([1, 2, 2]) * (1 + rng.uniform(-0.003, 0.003))
        place(b, bell2(f, min(0.5, d - at), dec) * gain * rng.uniform(0.5, 1.0), at)
    return b
def riser(d, k0=0.01, k1=0.45, f0=180, f1=1400):
    ramp = np.linspace(0, 1, n_(d))
    return lp_sweep(noise(d), k0, k1) * ramp ** 2 + sweep(f0, f1, d) * ramp ** 3 * 0.25
def roll(b, start, end, step0, step1, gain=0.6, f0=150):  # double-kick roll that can speed up
    at = start
    while at < end:
        fr = (at - start) / max(1e-6, end - start)
        place(b, kick2(0.12, f0=f0, f1=55, drop=40, dec=22, click=0.8) * gain * (0.6 + 0.4 * fr), at)
        at += step0 + (step1 - step0) * fr
def choir(d, root=146.8):  # an open "ah" chord (root, fifth, octave, twelfth): a pad, not a line
    x = t(d); s = np.zeros(len(x))
    for r in (1, 1.5, 2, 3):
        for dt in (-0.006, -0.002, 0.003, 0.007):
            vib = 1 + 0.004 * np.sin(2 * np.pi * (5 + rng.uniform(-.5, .5)) * x + rng.uniform(0, 6.28))
            s += saw_f(np.full(len(x), root * r * (1 + dt)) * vib) / (1 + r)
    return bp(s, 800, 3) + bp(s, 1150, 4) * 0.8 + bp(s, 2900, 6) * 0.4
def growl(d, f_lo=55, f_hi=95):  # monster roar: rough distorted buzz + breath through vowel formants
    x = t(d)
    cont = np.interp(x, [0, 0.25 * d, 0.6 * d, d], [f_lo * 1.1, f_hi, f_hi * 0.92, f_lo * 0.8])
    jit = lp(rng.standard_normal(len(x)), 0.002); jit /= np.max(np.abs(jit)) + 1e-9
    f = cont * (1 + 0.06 * jit)
    src = saw_f(f) + 0.6 * saw_f(f * 1.01) + 0.5 * np.sign(np.sin(2 * np.pi * np.cumsum(f * 0.5) / SR))
    src *= 1 + 4 * lp(rng.standard_normal(len(x)), 0.02)  # vocal-fry roughness
    s = dist((src + noise(d) * 0.5) * 0.5, 5)
    y = bp(s, 600, 3) + bp(s, 1100, 4) * 0.7 + bp(s, 2500, 6) * 0.3 + lp(s, 0.03) * 0.8
    shape = np.minimum(1, x / 0.12) * np.clip((d - x) / (0.5 * d), 0, 1) ** 1.2
    return dist(y * shape * 2, 2)
def out(name, x, gain):
    save(name, hp(x, 0.003), gain)  # 20 Hz DC block, then quiet_sfx.save (peak-normalised, 20 ms tail fade)
    print("wrote", name)

# lane_tick: one lane resolves. Short and dry so it can fire five times in a row.
b = buf(0.16)
place(b, snap(1.0, 0.45), 0)
place(b, kick2(0.12, f0=220, f1=90, drop=60, dec=30, click=0.3) * 0.7, 0)
x = t(0.1)
place(b, sum(a * np.sin(2 * np.pi * f * x) * np.exp(-x / dd) for f, a, dd in [(880, .5, .03), (1320, .35, .02), (2650, .25, .012)]), 0.002)
out("lane_tick", b, 0.55)

# lane_won: kick + bright power stab + a sugar bell chord, all on the same instant, short glitter tail.
b = buf(1.0)
place(b, kick2(0.45, f0=180, f1=55) * 1.0, 0)
place(b, power(110, 0.5, drive=7, k=0.22) * env(n_(0.5), 0.002, 0.16) * 0.75, 0)
for f in (1318.5, 1661.2, 1975.5): place(b, bell2(f, 0.8, 0.32) * 0.3, 0.01)
place(b, glitter(0.8, 7, gain=0.16), 0.05)
place(b, crash(0.5, 0.15) * 0.25, 0)
out("lane_won", b, 0.8)

# lane_lost: a dull thud, a sagging detuned chord, a sour clank, dust. Quieter than the win.
b = buf(1.0)
place(b, lp(kick2(0.4, f0=120, f1=42, dec=10, click=0.1), 0.2) * 0.9, 0)
place(b, power(87.3, 0.7, drive=4, bend=-0.12, k=0.1, detune=0.012) * env(n_(0.7), 0.004, 0.22) * 0.7, 0)
place(b, (bell2(196, 0.6, 0.25) + bell2(207.7, 0.6, 0.25)) * 0.25, 0.02)
place(b, lp(noise(0.5), 0.06) * env(n_(0.5), 0.01, 0.12) * 0.6, 0.03)
out("lane_lost", b, 0.62)

# combo_ready: the hand starts to glow. A reverse-swelled chord and an airy shimmer lead into one bright ting.
b = buf(1.3)
place(b, power(82.4, 0.55, drive=5, k=0.2) * np.linspace(0, 1, n_(0.55)) ** 3 * 0.35, 0)
place(b, lp_sweep(hp(noise(0.7), 0.2), 0.05, 0.6) * np.sin(np.pi * np.linspace(0, 1, n_(0.7))) ** 2 * 0.35, 0.05)
x = t(1.0)
sh = sum(np.sin(2 * np.pi * f * x) + np.sin(2 * np.pi * (f + 4.5) * x) for f in (2093, 2637, 3136)) / 6
place(b, sh * (0.6 + 0.4 * np.sin(2 * np.pi * 11 * x)) * np.minimum(1, x / 0.45) * np.exp(-np.maximum(0, x - 0.45) / 0.25) * 0.35, 0.1)
place(b, bell2(3136, 0.7, 0.28) * 0.45 + bell2(4186, 0.7, 0.2) * 0.2, 0.55)
place(b, kick2(0.25, f0=140, f1=60, dec=14, click=0.2) * 0.35, 0.55)
out("combo_ready", b, 0.6)

# combo_payoff: riser with a double-kick fill, then the big hit: sub, distorted chord, crash, sugar burst.
H = 0.42; b = buf(2.6)
place(b, riser(H, 0.01, 0.45, 180, 1500) * 0.5, 0)
roll(b, 0.18, H - 0.01, 0.06, 0.035, 0.5)
place(b, kick2(0.6, f0=190, f1=45, dec=6) * 1.3, H)
place(b, sine(41, 1.5) * env(n_(1.5), 0.005, 0.5) * 0.8, H)
place(b, power(82.4, 1.6, drive=8, k=0.2) * env(n_(1.6), 0.002, 0.5) * 0.8, H)
place(b, crash(1.8, 0.6) * 0.4, H)
for f in (1318.5, 1661.2, 1975.5, 2637): place(b, bell2(f, 1.2, 0.45) * 0.28, H + 0.01)
place(b, glitter(1.6, 22, gain=0.18), H + 0.03)
out("combo_payoff", b, 0.92)

# merge_<stage>: one snap family that gets heavier per stage reached (Grown, Final, Titan, Colossus).
for k, name in enumerate(["grown", "final", "titan", "colossus"], 1):
    pre = 0.05 * k; b = buf(pre + 0.45 + 0.3 * k)
    place(b, lp_sweep(noise(pre), 0.02, 0.4) * np.linspace(0, 1, n_(pre)) ** 2 * 0.5, 0)
    place(b, snap(1.0, 0.4), pre)
    place(b, kick2(0.3 + 0.1 * k, f0=200 - 15 * k, f1=70 - 8 * k, dec=14 - 2 * k) * (0.7 + 0.1 * k), pre)
    if k >= 2:
        dd = 0.25 + 0.15 * k
        place(b, power(110 / (1.122 ** (k - 2)), dd, drive=4 + k, k=0.2) * env(n_(dd), 0.002, 0.07 * k) * 0.6, pre)
    if k >= 3:
        place(b, sine(55 - 6 * k, 0.9) * env(n_(0.9), 0.005, 0.3) * 0.7, pre)
        place(b, crash(0.8, 0.12 * k) * 0.2, pre)
    for f in (np.array([1568, 1975.5, 2349.3]) / (1.06 ** (k - 1)))[:min(3, k + 1)]:
        place(b, bell2(f, 0.6, 0.25) * 0.25, pre + 0.01)
    place(b, glitter(0.3 + 0.2 * k, 2 + 3 * k, gain=0.12), pre + 0.02)
    out("merge_" + name, b, 0.62 + 0.07 * k)

# god_rise: choir swell, a rising distorted slide and a speeding double-kick roll, then a giant hit and a rain of glitter.
H = 1.45; d = 3.6; b = buf(d)
place(b, choir(d, 146.8) * np.interp(t(d), [0, H, H + 0.05, d], [0, 1, 0.8, 0]) ** 1.3 * 0.5, 0)
place(b, riser(H, 0.005, 0.5, 90, 900) * 0.45, 0)
place(b, lp(dist(saw_f(80 * 8 ** (t(H) / H)) * 0.6, 3), 0.25) * np.linspace(0, 1, n_(H)) ** 2 * 0.3, 0)
roll(b, 0.75, H - 0.02, 0.09, 0.03, 0.55)
place(b, kick2(0.9, f0=200, f1=38, dec=4.5) * 1.4, H)
place(b, sine(36.7, 2.1) * env(n_(2.1), 0.005, 0.8) * 0.9, H)
place(b, power(73.4, 2.1, drive=9, k=0.22) * env(n_(2.1), 0.002, 0.8) * 0.8, H)
place(b, crash(2.1, 0.9) * 0.45, H)
for f in (1174.7, 1480, 1760, 2349.3): place(b, bell2(f, 1.6, 0.6) * 0.3, H + 0.01)
place(b, glitter(2.0, 34, gain=0.17, dec=0.25), H + 0.04)
out("god_rise", b, 0.95)

# overgod_roar: a growl over a double-kick gallop, sub boom and crash; sugar breaks through as it fades.
b = buf(3.2)
place(b, growl(2.0) * 0.8, 0.05)
place(b, kick2(0.9, f0=190, f1=36, dec=4) * 1.3, 0)
place(b, sine(34, 2.4) * env(n_(2.4), 0.005, 0.9) * 0.9, 0)
place(b, crash(2.4, 0.9) * 0.35, 0)
roll(b, 0.15, 1.5, 0.07, 0.07, 0.45)
place(b, power(61.7, 1.9, drive=10, k=0.18) * env(n_(1.9), 0.01, 0.7) * 0.5, 0)
place(b, glitter(1.4, 26, gain=0.2, dec=0.25), 1.55)
for f in (1568, 1975.5, 2349.3, 3136): place(b, bell2(f, 1.4, 0.5) * 0.3, 1.55)
out("overgod_roar", b, 0.95)

# dig_crack: the mound cracks (fire on each pulse). dig_reveal / dig_reveal_rare: it bursts open.
b = buf(0.4)
place(b, hp(noise(0.03), 0.3) * env(n_(0.03), 0.0005, 0.008) * 0.9, 0)
for i in range(5):
    place(b, lp(noise(0.05), 0.15) * env(n_(0.05), 0.001, 0.015) * rng.uniform(0.3, 0.7), 0.01 + i * 0.025 + rng.uniform(0, 0.01))
place(b, kick2(0.2, f0=150, f1=70, dec=20, click=0.2) * 0.6, 0)
out("dig_crack", b, 0.5)

def burst(d, big):
    b = buf(d)
    place(b, kick2(0.45, f0=170, f1=50, dec=9) * 1.0, 0)
    place(b, lp(noise(0.6), 0.12) * env(n_(0.6), 0.001, 0.14) * 0.9, 0)  # dirt spray
    for _ in range(12 + 10 * big):  # pebbles
        place(b, hp(noise(0.02), 0.25) * env(n_(0.02), 0.0005, 0.006) * rng.uniform(0.2, 0.5), rng.uniform(0.02, 0.45))
    place(b, sweep(260, 1300, 0.09) * env(n_(0.09), 0.001, 0.05) * 0.6, 0)  # pop
    for f in (1568, 1975.5, 2349.3): place(b, bell2(f, 0.9, 0.35) * 0.28, 0.04)
    place(b, glitter(d - 0.1, 8 + 16 * big, gain=0.15), 0.06)
    if big:
        place(b, power(98, 0.9, drive=7, k=0.22) * env(n_(0.9), 0.002, 0.3) * 0.6, 0)
        place(b, crash(1.2, 0.5) * 0.3, 0)
        place(b, sine(49, 1.0) * env(n_(1.0), 0.005, 0.35) * 0.7, 0)
    return b
out("dig_reveal", burst(1.2, 0), 0.75)
out("dig_reveal_rare", burst(1.8, 1), 0.88)
