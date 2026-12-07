"""Synthesise Contrary Garden's placeholder sounds in code (studio-owned, no samples).
Run: python3 tools/make_audio.py  -> games/contrary-garden/assets/audio/*.wav"""
import numpy as np, wave, os
SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "games", "contrary-garden", "assets", "audio")
os.makedirs(OUT, exist_ok=True)

def save(name, x):
    x = np.clip(x, -1, 1)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32000).astype(np.int16).tobytes())

def t(d): return np.arange(int(SR * d)) / SR
def saw(f, tt): return 2 * ((tt * f) % 1.0) - 1
def env(tt, a, d):
    e = np.minimum(tt / a, 1.0) * np.exp(-tt / d)
    return e
def dist(x, g): return np.tanh(x * g) / np.tanh(g)
def hz(n): return 440 * 2 ** ((n - 69) / 12)

def power_chord(root, d, g=8.0):
    tt = t(d)
    x = sum(saw(hz(root + k) * (1 + det), tt) for k in (0, 7, 12) for det in (-0.003, 0.003))
    x = dist(x * 0.3, g) * env(tt, 0.005, d * 0.5)
    # low-pass-ish smoothing
    k = np.ones(6) / 6
    return np.convolve(x, k, mode="same") * 0.8

# one distorted power chord per touch (E2)
save("chord", power_chord(40, 0.9))
# doom riff for evolutions: E, E, G, F#, E (slow)
parts = []
for n, d in [(40, .35), (40, .35), (43, .45), (42, .45), (40, 1.0)]:
    parts.append(power_chord(n, d, 10.0))
riff = np.concatenate(parts)
tt = t(len(riff) / SR)
kick = np.zeros_like(riff)
for s in [0, .35, .7, 1.15, 1.6]:
    i = int(s * SR); kt = t(0.25)
    kick[i:i + len(kt)] += np.sin(2 * np.pi * (50 + 80 * np.exp(-kt * 30)) * kt) * np.exp(-kt * 12)
save("riff", riff * 0.8 + kick * 0.6)
# slam: low boom + noise crack
tt = t(0.8)
slam = np.sin(2 * np.pi * (40 + 60 * np.exp(-tt * 20)) * tt) * np.exp(-tt * 5)
slam += np.random.default_rng(1).normal(0, 1, len(tt)) * np.exp(-tt * 30) * 0.5
save("slam", dist(slam, 3) * 0.9)
# ambient: soft pad, mint-calm, loops at 8 s
tt = t(8.0)
pad = sum(np.sin(2 * np.pi * hz(n) * tt + np.sin(2 * np.pi * 0.25 * tt) * 0.5) for n in (52, 59, 64, 66, 71)) / 5
pad *= 0.5 + 0.5 * np.sin(2 * np.pi * tt / 8.0 - np.pi / 2) ** 2
save("ambient", pad * 0.35)
# frost: descending icy shimmer + low chord
tt = t(3.0)
ice = sum(np.sin(2 * np.pi * hz(n) * tt) * np.exp(-tt * (1 + i)) for i, n in enumerate((88, 84, 81, 76, 72))) / 3
save("frost", ice * 0.6 + np.concatenate([power_chord(28, 3.0, 4.0)]) * 0.5)
# growl: a low rumble when a plant bares its teeth at your hand
tt = t(0.45)
rng = np.random.default_rng(7)
noise = np.convolve(rng.normal(0, 1, len(tt)), np.ones(40) / 40, mode="same")
gr = (saw(55, tt) * 0.6 + saw(55.7, tt) * 0.4) * (0.6 + 0.4 * np.abs(np.sin(2 * np.pi * 18 * tt)))
gr = dist(gr + noise * 3, 4) * np.minimum(1, tt * 20) * np.exp(-tt * 4)
save("growl", gr * 0.5)
print("ok")
