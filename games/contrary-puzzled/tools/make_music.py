"""Chiptune loop for Contrary Puzzled (code-made, studio-owned). Opens with the studio's Dawn horizon
motif (F5 C6 Bb5 A5, LIC-027), then tiptoes. Run: python3 tools/make_music.py -> assets/sfx/music_road.wav"""
import numpy as np, wave, os
SR = 22050; BPM = 112; E = 60 / BPM / 2  # eighth note
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "sfx")
def hz(n): return 440 * 2 ** ((n - 69) / 12)
N = {"F": 65, "G": 67, "A": 69, "Bb": 70, "C": 72, "D": 74, "E": 76}
def m(name, octv=5):
    return N[name] + (octv - 5) * 12
# melody: (note or None, eighths)
mel = [
    ("F", 2), ("C6", 2), ("Bb", 1), ("A", 3),
    ("G", 1), ("A", 1), ("Bb", 2), ("A", 1), ("G", 1), ("F", 2),
    ("A", 1), (None, 1), ("A", 1), (None, 1), ("C6", 1), ("Bb", 1), ("A", 1), ("G", 1),
    ("A", 4), (None, 4),
    ("F", 2), ("C6", 2), ("Bb", 1), ("A", 3),
    ("D6", 1), ("C6", 1), ("Bb", 1), ("A", 1), ("G", 2), ("E", 2),
    ("F", 1), (None, 1), ("E", 1), (None, 1), ("D", 1), ("E", 1), ("G", 1), ("E", 1),
    ("F", 6), (None, 2),
]
bass = ["F", "F", "C", "C", "Bb", "Bb", "C", "C"]  # one chord per half bar? one per bar below
chords = ["F", "C", "Bb", "C", "F", "Bb", "C", "F"]
total = sum(d for _, d in mel)
L = int(total * E * SR)
out = np.zeros(L)
def sq(f, n, duty): t = np.arange(n) / SR; return np.where((t * f) % 1 < duty, 1.0, -1.0)
def tri(f, n): t = np.arange(n) / SR; return 2 * np.abs(2 * ((t * f) % 1) - 1) - 1
pos = 0
for name, d in mel:
    n = int(d * E * SR)
    if name:
        nn = m(name[:-1], 6) if name.endswith("6") else m(name)
        env = np.minimum(np.arange(n) / 200, 1) * np.exp(-np.arange(n) / (SR * 0.35))
        out[pos:pos + n] += sq(hz(nn), n, 0.25) * env * 0.16
    pos += n
bar = int(8 * E * SR)
for i, c in enumerate(chords):
    root = N[c] - 24
    for k in range(8):  # tiptoe bass: root, fifth alternating, staccato
        nn = root if k % 2 == 0 else root + 7
        s = i * bar + int(k * E * SR); n = int(E * SR * 0.5)
        if s + n <= L:
            env = np.exp(-np.arange(n) / (SR * 0.06))
            out[s:s + n] += tri(hz(nn), n) * env * 0.35
    for k in (2, 6):  # off-beat tick
        s = i * bar + int(k * E * SR); n = int(SR * 0.02)
        if s + n <= L:
            out[s:s + n] += np.random.default_rng(i * 10 + k).uniform(-1, 1, n) * np.exp(-np.arange(n) / (SR * 0.004)) * 0.12
out = np.clip(out, -1, 1)
with wave.open(os.path.join(OUT, "music_road.wav"), "wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((out * 26000).astype(np.int16).tobytes())
print("ok", round(L / SR, 1), "s")
