"""Code-made sound effects for the Quiet Plot juice pass (10 Dec). No samples: numpy only.
Writes assets/audio/q_*.wav (44.1 kHz mono 16-bit). Sugary bells on top, a little metal underneath."""
import numpy as np, wave, os, sys
SR = 44100
OUT = sys.argv[1] if len(sys.argv) > 1 else "assets/audio"
rng = np.random.default_rng(7)

def t(d): return np.arange(int(SR * d)) / SR
def env(n, a=0.005, d=0.3):
    x = np.arange(n) / SR
    return np.minimum(1, x / a) * np.exp(-x / d)
def sine(f, d, ph=0): return np.sin(2 * np.pi * f * t(d) + ph)
def sweep(f0, f1, d):
    x = t(d); f = f0 * (f1 / f0) ** (x / d)
    return np.sin(2 * np.pi * np.cumsum(f) / SR)
def noise(d): return rng.standard_normal(int(SR * d))
def lp(x, k):  # one-pole low-pass, k in 0..1 (smaller = darker)
    y = np.zeros_like(x); acc = 0.0
    for i, v in enumerate(x):
        acc += k * (v - acc); y[i] = acc
    return y
def hp(x, k): return x - lp(x, k)
def bell(f, d, dec=0.35):
    x = t(d)
    s = sum(a * np.sin(2 * np.pi * f * r * x) * np.exp(-x / (dec * q)) for r, a, q in [(1, 1, 1), (2.76, .4, .6), (5.4, .2, .35), (8.9, .1, .2)])
    return s * np.minimum(1, x / 0.002)
def place(buf, s, at):
    i = int(at * SR); n = min(len(s), len(buf) - i)
    buf[i:i + n] += s[:n]
def dist(x, g=4): return np.tanh(x * g) / np.tanh(g)
def chord(root, d, g=5):
    x = t(d)
    s = sum(np.sign(np.sin(2 * np.pi * root * r * x)) * 0.5 + np.sin(2 * np.pi * root * r * x) * 0.5 for r in (1, 1.5, 2))
    return lp(dist(s * 0.4, g), 0.18)
def kick(d=0.4):
    x = t(d); f = 50 + 120 * np.exp(-x * 30)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-x * 9)
def save(name, x, gain=0.8):
    x = x / (np.max(np.abs(x)) + 1e-9) * gain
    fade = min(len(x), int(SR * 0.02)); x[-fade:] *= np.linspace(1, 0, fade)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype(np.int16).tobytes())

# tap: a soft wooden tick
b = np.zeros(int(SR * 0.09)); place(b, lp(noise(0.02), 0.3) * env(int(SR * 0.02), 0.001, 0.006), 0); place(b, sine(1800, 0.05) * env(int(SR * 0.05), 0.001, 0.012) * 0.5, 0)
save("q_tap", b, 0.5)
# sow: earthy thump, a spray of dirt, a tiny bell
b = np.zeros(int(SR * 0.7)); place(b, kick(0.3) * 0.8, 0); place(b, lp(noise(0.25), 0.08) * env(int(SR * 0.25), 0.002, 0.07) * 0.7, 0.01); place(b, bell(1568, 0.5, 0.25) * 0.35, 0.12); place(b, bell(2093, 0.4, 0.2) * 0.25, 0.2)
save("q_sow", b, 0.7)
# water: a splash and bubbles rising
b = np.zeros(int(SR * 0.9)); place(b, hp(lp(noise(0.35), 0.35), 0.05) * env(int(SR * 0.35), 0.004, 0.09), 0)
for i in range(7):
    f0 = rng.uniform(500, 900); place(b, sweep(f0, f0 * 2.2, 0.06) * env(int(SR * 0.06), 0.002, 0.03) * 0.35, 0.08 + i * 0.07 + rng.uniform(0, 0.03))
save("q_water", b, 0.65)
# grow: a sparkly rising arpeggio
b = np.zeros(int(SR * 1.2))
for i, f in enumerate([1046.5, 1318.5, 1568, 2093]): place(b, bell(f, 0.8, 0.3) * (0.6 + 0.1 * i), i * 0.07)
place(b, hp(noise(0.8), 0.6) * env(int(SR * 0.8), 0.2, 0.25) * 0.08, 0.1)
save("q_grow", b, 0.7)
# merge: whoosh in, impact (kick + chord stab), glitter
b = np.zeros(int(SR * 1.5)); w = lp(noise(0.35), 0.25) * np.linspace(0, 1, int(SR * 0.35)) ** 2; place(b, w * 0.6, 0)
place(b, kick(0.5), 0.33); place(b, chord(110, 0.5) * env(int(SR * 0.5), 0.003, 0.18) * 0.6, 0.33)
for i, f in enumerate([1568, 2093, 2637, 3136]): place(b, bell(f, 0.6, 0.25) * 0.3, 0.38 + i * 0.05)
save("q_merge", b, 0.8)
# titan: a sub boom, a long chord, a crash and a bright bell fanfare
b = np.zeros(int(SR * 2.6)); place(b, lp(noise(0.5), 0.2) * np.linspace(0, 1, int(SR * 0.5)) ** 2 * 0.6, 0)
place(b, kick(0.9) * 1.2, 0.48); place(b, sine(41, 1.4) * env(int(SR * 1.4), 0.01, 0.6) * 0.8, 0.48)
place(b, chord(82.4, 1.6) * env(int(SR * 1.6), 0.004, 0.6) * 0.7, 0.48); place(b, hp(noise(1.5), 0.3) * env(int(SR * 1.5), 0.002, 0.5) * 0.25, 0.48)
for i, f in enumerate([1318.5, 1568, 1975.5, 2637]): place(b, bell(f, 1.0, 0.4) * 0.35, 0.6 + i * 0.09)
save("q_titan", b, 0.9)
# fuse: two tones glide into one, then a bloom
b = np.zeros(int(SR * 1.6)); x = t(0.6)
place(b, (sweep(330, 523, 0.6) + sweep(784, 523, 0.6)) * np.minimum(1, x / 0.3) * 0.4, 0)
for f in [523.25, 659.25, 784, 1046.5]: place(b, bell(f, 1.0, 0.45) * 0.3, 0.58)
place(b, kick(0.4) * 0.5, 0.58)
save("q_fuse", b, 0.75)
# lift: dirt crumble and a pop
b = np.zeros(int(SR * 0.5)); place(b, lp(noise(0.2), 0.1) * env(int(SR * 0.2), 0.002, 0.06) * 0.6, 0); place(b, sweep(300, 900, 0.08) * env(int(SR * 0.08), 0.001, 0.04), 0.08)
save("q_lift", b, 0.6)
# feed: three crunches and a happy ding
b = np.zeros(int(SR * 0.8))
for i in range(3): place(b, hp(noise(0.06), 0.2) * env(int(SR * 0.06), 0.001, 0.02) * 0.8, i * 0.09)
place(b, bell(1760, 0.5, 0.25) * 0.5, 0.3)
save("q_feed", b, 0.6)
# open: a soft iron clank for panels
b = np.zeros(int(SR * 0.5)); x = t(0.5)
place(b, sum(np.sin(2 * np.pi * f * x) * np.exp(-x / d) * a for f, d, a in [(220, 0.25, 1), (563, 0.12, 0.5), (1187, 0.06, 0.3), (1904, 0.04, 0.2)]), 0)
save("q_open", b, 0.35)
