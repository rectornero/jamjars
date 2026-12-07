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

# ---------------------------------------------------------------- Shout-Off songs
# Must match SONGS in scripts/showdown.gd: bpm, count-in beats, phrase beats, notes [beat, hold].
SONGS = {
    "pit": (180, 4, 8, [(0, 0), (1, 0), (2, 0), (2.5, 0), (3, 0), (4, 0), (5, 0), (6, 0), (6.5, 0), (7, 0)], 40),
    "epic": (160, 4, 8, [(b + o, 0) for b in (0, 2, 4, 6) for o in (0, 0.333, 0.667)], 45),
    "grim": (200, 4, 8, [(0, 1.5), (2, 1.5), (4, 1.0), (5.5, 2.0)], 42),
    "doom": (60, 2, 4, [(0, 0), (1, 0), (2, 0), (3, 0)], 28),
}
rng = np.random.default_rng(11)

def place(buf, i, x):
    j = min(len(buf), i + len(x))
    if i < len(buf):
        buf[i:j] += x[: j - i]

def kick_s():
    kt = t(0.22)
    return np.sin(2 * np.pi * (50 + 90 * np.exp(-kt * 30)) * kt) * np.exp(-kt * 14)

def snare_s():
    kt = t(0.18)
    return (rng.normal(0, 1, len(kt)) * 0.6 + np.sin(2 * np.pi * 190 * kt) * 0.5) * np.exp(-kt * 22)

def hat_s():
    kt = t(0.05)
    return rng.normal(0, 1, len(kt)) * np.exp(-kt * 90) * 0.25

def click_s():
    kt = t(0.06)
    return np.sin(2 * np.pi * 1760 * kt) * np.exp(-kt * 60) * 0.7

def song(ty, with_notes):
    bpm, count, beats, notes, root = SONGS[ty]
    b = 60.0 / bpm
    total = (count + beats) * b + 0.6
    buf = np.zeros(int(SR * total))
    for k in range(count):
        place(buf, int(k * b * SR), click_s())
    for k in range(beats):
        s0 = (count + k) * b
        place(buf, int(s0 * SR), kick_s() * (1.3 if ty == "doom" else 0.9))
        if k % 2 == 1 and ty != "doom":
            place(buf, int(s0 * SR), snare_s())
        if ty == "doom" and k % 2 == 1:
            place(buf, int(s0 * SR), snare_s() * 1.4)
        for h in (0, 0.5):
            place(buf, int((s0 + h * b) * SR), hat_s())
        if ty == "grim":   # blast-beat kick rolls under the tremolo
            for h in (0.25, 0.5, 0.75):
                place(buf, int((s0 + h * b) * SR), kick_s() * 0.4)
    if with_notes:
        for i, (nb, hold) in enumerate(notes):
            s0 = (count + nb) * b
            n = root + (0 if i % 4 != 3 else 3)
            if hold > 0:
                d = hold * b
                ch = power_chord(n, d + 0.05, 10.0)
                trem = 0.6 + 0.4 * np.abs(np.sin(2 * np.pi * 16 * t(len(ch) / SR)))
                place(buf, int(s0 * SR), ch * trem * 1.2)
            else:
                d = min(1.2, b * (0.9 if ty == "doom" else 0.45))
                place(buf, int(s0 * SR), power_chord(n, d, 10.0))
    return buf

for ty in SONGS:
    save("call_" + ty, song(ty, True) * 0.7)
    save("back_" + ty, song(ty, False) * 0.7)
# one hit chord per song type (short, for your own presses)
for ty, (_, _, _, _, root) in SONGS.items():
    save("hit_" + ty, power_chord(root + 12 if ty != "doom" else root + 12, 0.35, 10.0) * 0.9)
# voice crack: a squeal that slides up and breaks
tt = t(0.4)
f = 500 + 900 * tt / 0.4
sq = np.sin(2 * np.pi * np.cumsum(f) / SR) * (0.5 + 0.5 * (rng.random(len(tt)) > 0.3))
save("crack", dist(sq, 3) * np.exp(-tt * 6) * 0.4)
# crowd roar: filtered noise swell
tt = t(1.6)
roar = np.convolve(rng.normal(0, 1, len(tt)), np.ones(25) / 25, mode="same")
roar *= np.minimum(1, tt * 4) * np.exp(-np.maximum(0, tt - 0.6) * 3)
save("crowd", roar * 2.0)
print("shout-off ok")
