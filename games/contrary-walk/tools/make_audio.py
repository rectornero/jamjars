"""Contrary Walk's music and sounds, made in code (studio-owned, no samples).
Run: python3 tools/make_audio.py   -> assets/audio/walk_light.ogg, walk_dark.ogg, *.wav (needs numpy, ffmpeg)

The walk tune opens with the studio's "Dawn horizon" motif (F5 C6 Bb5 A5, LIC-027) as a music-box waltz.
The dark loop is the same tune in F minor, an octave down, slower, out of tune, over a low drone.
Both loops are the same length in bars so the game can crossfade them by how dark the Row is."""
import numpy as np, wave, os, subprocess

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio")
os.makedirs(OUT, exist_ok=True)
N = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}


def midi(s):
    acc = 1 if "#" in s else -1 if "b" in s[1:] else 0
    return N[s[0]] + acc + 12 * (int(s[-1]) + 1)


def hz(n, detune=0.0):
    return 440 * 2 ** ((n - 69 + detune) / 12)


def box(f, dur, amp=0.3, decay=3.5):
    t = np.arange(int(SR * dur)) / SR
    w = sum(a * np.sin(2 * np.pi * f * k * t) * np.exp(-t * d * decay / 4) for k, a, d in [(1, 1, 4), (3, 0.28, 9), (5.4, 0.1, 13)])
    return amp * w * np.minimum(1, t / 0.003)


def pad(f, dur, amp=0.05):
    t = np.arange(int(SR * dur)) / SR
    w = sum(a * np.sin(2 * np.pi * f * k * t + 0.3 * np.sin(2 * np.pi * 0.3 * t)) for k, a in [(1, 1), (2, 0.2)])
    return amp * w * np.minimum(1, t / 0.6) * np.minimum(1, (dur - t) / 0.6).clip(0)


def reverb(x, mix=1.0):
    y = np.copy(x)
    for d, g in [(0.031, 0.32), (0.047, 0.28), (0.071, 0.22), (0.113, 0.18), (0.167, 0.13), (0.241, 0.09)]:
        k = int(d * SR)
        z = np.zeros_like(y)
        z[k:] = y[:-k] * g * mix
        y = y + z
    return y


# melody in 3/4, (note, beats); 16 bars of 3 beats = 48 beats
LIGHT = [("F5", 1), ("C6", 1), ("Bb5", 1), ("A5", 3),
         ("G5", 1), ("A5", 1), ("Bb5", 1), ("C6", 3),
         ("A5", 1), ("F5", 1), ("G5", 1), ("A5", 2), ("C5", 1),
         ("D5", 1), ("E5", 1), ("G5", 1), ("F5", 3),
         ("F5", 1), ("C6", 1), ("Bb5", 1), ("A5", 3),
         ("Bb5", 1), ("D6", 1), ("C6", 1), ("A5", 3),
         ("G5", 1), ("Bb5", 1), ("A5", 1), ("G5", 1), ("E5", 1), ("C5", 1),
         ("F5", 3), ("F5", 3)]
CHORDS_L = [["F3", "A3", "C4"], ["C3", "G3", "Bb3"], ["F3", "A3", "C4"], ["C3", "E3", "G3"],
            ["F3", "A3", "C4"], ["Bb2", "D3", "F3"], ["C3", "E3", "G3"], ["F3", "A3", "C4"]]


def to_minor(n):
    # F major -> F minor: A -> Ab, D -> Db, E -> E stays (harmonic minor feel)
    return {"A": "Ab", "D": "Db"}.get(n[:-1], n[:-1]) + n[-1]


def render(melody, chords, bpm, octave, detune, drone, minor):
    beat = 60 / bpm
    total_beats = sum(b for _, b in melody)
    length = int(SR * total_beats * beat)
    out = np.zeros(length + SR * 3)
    pos = 0.0
    rng = np.random.default_rng(3)
    for n, b in melody:
        name = to_minor(n) if minor else n
        m = midi(name) + 12 * octave
        x = box(hz(m, detune * rng.uniform(-1, 1)), b * beat + 1.4, 0.3, 3.0 if not minor else 1.8)
        i = int(pos * SR)
        out[i:i + len(x)] += x
        pos += b * beat
    bar = 6 * beat  # chords change every two bars
    for ci, ch in enumerate(chords):
        for n in ch:
            name = to_minor(n) if minor else n
            x = pad(hz(midi(name) + (12 * octave if minor else 0), detune * 0.5), bar + 0.4, 0.045)
            i = int(ci * bar * SR)
            out[i:i + len(x)] += x[: len(out) - i]
    if drone:
        t = np.arange(len(out)) / SR
        out += 0.06 * np.sin(2 * np.pi * hz(midi("F2")) * t) * (0.7 + 0.3 * np.sin(2 * np.pi * 0.11 * t))
        out += 0.03 * np.sin(2 * np.pi * hz(midi("C3") + 0.3) * t)
    # fold the tail back over the start so the loop is seamless
    tail = out[length:]
    out = out[:length]
    out[: len(tail)] += tail
    return reverb(out)


def save_wav(path, y, peak=0.8):
    y = y / max(1e-9, np.abs(y).max()) * peak
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((y * 32767).astype(np.int16).tobytes())


def save_ogg(name, y):
    tmp = os.path.join(OUT, name + ".tmp.wav")
    save_wav(tmp, y, 0.7)
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp, "-c:a", "libvorbis", "-q:a", "4", os.path.join(OUT, name + ".ogg")], check=True)
    os.remove(tmp)


def tt(d):
    return np.arange(int(SR * d)) / SR


light = render(LIGHT, CHORDS_L, 96, 0, 0.0, False, False)
dark = render(LIGHT, CHORDS_L, 96, -1, 0.35, True, True)  # same tempo so both loops share one length
save_ogg("walk_light", light)
save_ogg("walk_dark", dark)

noise = np.random.default_rng(5).standard_normal
t = tt(0.09)
save_wav(os.path.join(OUT, "step.wav"), noise(len(t)) * np.exp(-t * 60) * 0.4, 0.35)
t = tt(0.35)
scr = noise(len(t)) * (0.5 + 0.5 * np.sin(2 * np.pi * 22 * t)) * np.exp(-t * 6)
save_wav(os.path.join(OUT, "note.wav"), np.convolve(scr, np.ones(8) / 8, "same"), 0.4)
t = tt(0.25)
save_wav(os.path.join(OUT, "page.wav"), np.convolve(noise(len(t)) * np.exp(-t * 18), np.ones(20) / 20, "same"), 0.35)
save_wav(os.path.join(OUT, "wrong.wav"), box(hz(midi("E4")), 0.5, 0.3) * 0.6 + box(hz(midi("F4")), 0.5, 0.3) * 0.6, 0.4)
save_wav(os.path.join(OUT, "tie.wav"), box(hz(midi("C6")), 0.6), 0.5)
truth = sum(box(hz(midi(n)), 2.5, 0.3, 1.2) for n in ["F3", "Ab3", "C4", "Db5"]) + np.pad(box(hz(midi("C5")), 2.0, 0.3, 1.2), (int(SR * 0.5), 0))[: int(SR * 2.5)]
save_wav(os.path.join(OUT, "truth.wav"), reverb(truth), 0.6)
t = tt(0.4)
door = np.sin(2 * np.pi * 90 * t) * np.exp(-t * 14) + 0.3 * noise(len(t)) * np.exp(-t * 40)
save_wav(os.path.join(OUT, "door.wav"), door, 0.5)
print("ok", sorted(os.listdir(OUT)))

# voice blips: a short three-syllable mumble per person (pitch and colour differ), played as each line opens
VOICES = {"ned": (118, 0.9), "pell": (232, 1.1), "okafor": (104, 0.8), "rafi": (150, 1.0),
          "fairweather": (170, 1.3), "bea": (330, 1.2), "constance": (205, 0.95), "ruth": (215, 0.85)}
for who, (f0, bright) in VOICES.items():
    parts = []
    rng = np.random.default_rng(len(who))
    for i in range(3):
        d = 0.07 + rng.uniform(0, 0.04)
        t = tt(d)
        f = f0 * (1 + rng.uniform(-0.12, 0.12))
        w = sum((bright ** k) / k * np.sin(2 * np.pi * f * k * t) for k in range(1, 6))
        env = np.sin(np.pi * t / d) ** 2
        parts += [w * env, np.zeros(int(SR * 0.025))]
    save_wav(os.path.join(OUT, "voice_%s.wav" % who), np.concatenate(parts), 0.3)
print("voices ok")
