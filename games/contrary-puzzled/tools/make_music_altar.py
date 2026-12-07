"""Second chiptune loop for Contrary Puzzled: the late road and the Bone Altar (code-made, studio-owned).
The Dawn horizon motif (LIC-027) turned to D minor and slowed into a tiptoeing dirge with a palm-muted
chip chug under it. Run: python3 tools/make_music_altar.py -> assets/sfx/music_altar.wav"""
import numpy as np, wave, os
SR = 22050; BPM = 96; E = 60 / BPM / 2
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "sfx")
def hz(n): return 440 * 2 ** ((n - 69) / 12)
N = {"C": 60, "D": 62, "E": 64, "F": 65, "G": 67, "A": 69, "Bb": 70, "C#": 61}
def note(s):
    o = 5
    if s[-1].isdigit(): o = int(s[-1]); s = s[:-1]
    return N[s] + (o - 4) * 12
mel = [
    ("D5", 2), ("A5", 2), ("G5", 1), ("F5", 3),
    ("E5", 1), ("F5", 1), ("G5", 2), ("F5", 1), ("E5", 1), ("D5", 2),
    (None, 2), ("F5", 1), (None, 1), ("A5", 1), ("G5", 1), ("F5", 1), ("E5", 1),
    ("C#5", 4), (None, 4),
    ("D5", 2), ("A5", 2), ("G5", 1), ("F5", 3),
    ("Bb5", 1), ("A5", 1), ("G5", 1), ("F5", 1), ("E5", 2), ("C#5", 2),
    ("D5", 1), (None, 1), ("E5", 1), (None, 1), ("F5", 1), ("E5", 1), ("C#5", 1), ("A4", 1),
    ("D5", 6), (None, 2),
]
chords = ["D", "D", "Bb", "A", "D", "G", "A", "D"]
ROOT = {"D": 38, "Bb": 34, "A": 33, "G": 31}
total = sum(d for _, d in mel); L = int(total * E * SR); out = np.zeros(L)
def sq(f, n, duty): t = np.arange(n) / SR; return np.where((t * f) % 1 < duty, 1.0, -1.0)
def saw(f, n): t = np.arange(n) / SR; return 2 * ((t * f) % 1) - 1
pos = 0
for name, d in mel:
    n = int(d * E * SR)
    if name:
        f = hz(note(name))
        t = np.arange(n) / SR
        vib = 1 + 0.006 * np.sin(2 * np.pi * 5.5 * t) * np.minimum(t / 0.3, 1)
        env = np.minimum(np.arange(n) / 150, 1) * np.exp(-np.arange(n) / (SR * 0.6))
        ph = np.cumsum(f * vib / SR)
        out[pos:pos + n] += np.where(ph % 1 < 0.125, 1.0, -1.0) * env * 0.14
    pos += n
bar = int(8 * E * SR)
for i, c in enumerate(chords):
    r = ROOT[c]
    for k in range(8):  # palm-muted chug: root + fifth, short, gallop on beats 3-4
        hits = [0] if k % 2 == 0 else ([0, 0.5] if k in (5, 7) else [])
        for off in hits:
            s = i * bar + int((k + off) * E * SR); n = int(E * SR * 0.38)
            if s + n <= L:
                env = np.exp(-np.arange(n) / (SR * 0.05))
                out[s:s + n] += (saw(hz(r), n) + saw(hz(r + 7), n) * 0.6) * env * 0.13
    for k in (0, 4):  # kick thump
        s = i * bar + int(k * E * SR); n = int(SR * 0.09)
        if s + n <= L:
            t = np.arange(n) / SR
            out[s:s + n] += np.sin(2 * np.pi * (90 - 400 * t) * t) * np.exp(-t / 0.04) * 0.45
    for k in (2, 6):  # snare hiss
        s = i * bar + int(k * E * SR); n = int(SR * 0.07)
        if s + n <= L:
            out[s:s + n] += np.random.default_rng(i * 7 + k).uniform(-1, 1, n) * np.exp(-np.arange(n) / (SR * 0.02)) * 0.16
out = np.clip(out, -1, 1)
with wave.open(os.path.join(OUT, "music_altar.wav"), "wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((out * 26000).astype(np.int16).tobytes())
print("ok", round(L / SR, 1), "s")
