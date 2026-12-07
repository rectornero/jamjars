#!/usr/bin/env python3
"""Nonna's kitchen waltz: an original 16-bar waltz in F major, made in code (accordion-ish reed tone,
oom-pah-pah bass). Writes assets/music/kitchen_waltz.wav (mono, 22.05 kHz). Melody by Claude, 2026-12-07."""
import math, struct, wave
from pathlib import Path
SR = 22050
BPM = 104
BEAT = 60 / BPM
OUT = Path(__file__).resolve().parent.parent / "assets" / "music"
NOTES = {"C": 0, "C#": 1, "D": 2, "Eb": 3, "E": 4, "F": 5, "F#": 6, "G": 7, "Ab": 8, "A": 9, "Bb": 10, "B": 11}


def hz(n):
    name, octv = n[:-1], int(n[-1])
    return 440 * 2 ** ((NOTES[name] + 12 * (octv + 1) - 69) / 12)


MELODY = [
    [("A4", 1), ("C5", 1), ("F5", 1)], [("E5", 2), ("D5", 1)], [("C5", 1), ("A4", 1), ("F4", 1)], [("G4", 3)],
    [("Bb4", 1), ("D5", 1), ("G5", 1)], [("F5", 2), ("E5", 1)], [("D5", 1), ("C5", 1), ("Bb4", 1)], [("A4", 3)],
    [("A4", 1), ("C5", 1), ("F5", 1)], [("A5", 2), ("G5", 1)], [("F5", 1), ("D5", 1), ("Bb4", 1)], [("A4", 2), ("C5", 1)],
    [("G4", 1), ("Bb4", 1), ("E5", 1)], [("D5", 1), ("C5", 1), ("Bb4", 1)], [("A4", 1), ("G4", 1), ("E4", 1)], [("F4", 3)],
]
CHORDS = ["F", "C", "F", "C", "Gm", "C", "Gm", "F", "F", "F", "Bb", "F", "C", "Gm", "C", "F"]
CH = {"F": ("F2", ["A3", "C4", "F4"]), "C": ("C3", ["G3", "C4", "E4"]), "Gm": ("G2", ["Bb3", "D4", "G4"]), "Bb": ("Bb2", ["D4", "F4", "Bb4"])}


def reed(f, t, dur, gain):
    # accordion-ish: a few odd/even harmonics, two slightly detuned reeds, soft attack and release
    a = min(1, t / 0.03) * min(1, max(0, (dur - t)) / 0.06)
    v = 0
    for k, amp in ((1, 1), (2, 0.45), (3, 0.3), (4, 0.12), (5, 0.08)):
        v += amp * (math.sin(2 * math.pi * f * k * t) + math.sin(2 * math.pi * f * 1.004 * k * t)) * 0.5
    return v * a * gain * (0.85 + 0.15 * math.sin(2 * math.pi * 5.2 * t))


total = int(SR * BEAT * 3 * len(MELODY)) + 1
buf = [0.0] * total
pos = 0.0
for bar, notes in enumerate(MELODY):
    bstart = bar * 3 * BEAT
    t = bstart
    for n, beats in notes:
        dur = beats * BEAT * 0.95
        f = hz(n)
        s0 = int(t * SR)
        for i in range(int(dur * SR)):
            if s0 + i < total:
                buf[s0 + i] += reed(f, i / SR, dur, 0.22)
        t += beats * BEAT
    root, triad = CH[CHORDS[bar]]
    for beat in range(3):
        s0 = int((bstart + beat * BEAT) * SR)
        dur = BEAT * (0.5 if beat == 0 else 0.3)
        freqs = [hz(root)] if beat == 0 else [hz(x) for x in triad]
        g = 0.2 if beat == 0 else 0.07
        for i in range(int(dur * SR)):
            if s0 + i < total:
                tt = i / SR
                buf[s0 + i] += sum(math.sin(2 * math.pi * fr * tt) + 0.3 * math.sin(4 * math.pi * fr * tt) for fr in freqs) * g * math.exp(-tt / (dur * 0.6))
peak = max(abs(x) for x in buf) or 1
OUT.mkdir(parents=True, exist_ok=True)
with wave.open(str(OUT / "kitchen_waltz.wav"), "w") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes(b"".join(struct.pack("<h", int(x / peak * 0.8 * 32767)) for x in buf))
print("waltz", len(buf) / SR, "s")
