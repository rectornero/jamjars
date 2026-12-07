"""Chiptune placeholder sounds for Contrary Puzzled, synthesised in code (studio-owned, no samples).
Run: python3 games/contrary-puzzled/tools/make_sfx.py"""
import numpy as np, wave, os
SR = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "sfx")
os.makedirs(OUT, exist_ok=True)

def save(name, x):
    x = np.clip(x, -1, 1)
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 26000).astype(np.int16).tobytes())

def t(d): return np.arange(int(SR * d)) / SR
def sq(f, tt, duty=0.5): return np.where((tt * f) % 1.0 < duty, 1.0, -1.0)
def tri(f, tt): return 2 * np.abs(2 * ((tt * f) % 1.0) - 1) - 1
def env(tt, d): return np.exp(-tt / d) * np.minimum(tt / 0.003, 1)
def hz(n): return 440 * 2 ** ((n - 69) / 12)

def note(n, d, kind="sq", duty=0.5, decay=None):
    tt = t(d)
    w = sq(hz(n), tt, duty) if kind == "sq" else tri(hz(n), tt)
    return w * env(tt, decay or d * 0.5) * 0.35

def seq(notes, d, **k): return np.concatenate([note(n, d, **k) for n in notes])

save("step", note(48, 0.05, "tri", decay=0.02) * 1.2)
save("nope", np.concatenate([note(55, 0.07, duty=0.25), note(50, 0.12, duty=0.25)]))
tt = t(0.45)
f = hz(72) * (1 + 1.2 * tt / 0.45) + 40 * np.sin(2 * np.pi * 30 * tt)
save("panic", np.sign(np.sin(2 * np.pi * np.cumsum(f) / SR)) * env(tt, 0.3) * 0.3)
save("push", note(36, 0.09, "tri", decay=0.05) * 1.5 + np.random.default_rng(1).uniform(-1, 1, int(SR * 0.09)) * env(t(0.09), 0.02) * 0.2)
save("jar", seq([79, 84, 91], 0.06, duty=0.125))
save("lamp", seq([67, 74], 0.05, duty=0.25))
save("crawl", note(96, 0.015, duty=0.5, decay=0.006) * 0.5)
save("win", seq([60, 64, 67, 72, 67, 72], 0.09, duty=0.25))
save("frozen", seq([55, 54, 53, 52], 0.12, duty=0.5))
save("click", note(84, 0.03, duty=0.25, decay=0.01))
print("ok")
