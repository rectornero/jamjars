#!/usr/bin/env python3
"""Code-made sound effects for Contrary Nonna (no samples). Writes assets/sfx/*.wav."""
import math, random, struct, wave
from pathlib import Path
OUT = Path(__file__).resolve().parent.parent / "assets" / "sfx"
SR = 22050
random.seed(7)

def write(name, samples):
    OUT.mkdir(parents=True, exist_ok=True)
    with wave.open(str(OUT / f"{name}.wav"), "w") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 30000)) for s in samples))

def env(i, n, a=0.002, d=None):
    t = i / SR
    return min(1, t / a) * (math.exp(-t / d) if d else 1)

def noise_burst(dur, decay, lp=0.5, gain=0.6):
    n = int(SR * dur); out = []; prev = 0
    for i in range(n):
        x = random.uniform(-1, 1); prev = prev + lp * (x - prev)
        out.append(prev * env(i, n, 0.001, decay) * gain)
    return out

def tone(freqs, dur, decay, gain=0.3):
    n = int(SR * dur)
    return [sum(math.sin(2 * math.pi * f * i / SR) for f in freqs) / len(freqs) * env(i, n, 0.004, decay) * gain for i in range(n)]

def mix(*parts):
    n = max(len(p) for p in parts)
    return [sum(p[i] if i < len(p) else 0 for p in parts) for i in range(n)]

write("card", noise_burst(0.12, 0.025, 0.6, 0.7))
write("sweep", noise_burst(0.3, 0.09, 0.2, 0.5))
write("click", noise_burst(0.05, 0.01, 0.8, 0.4))
write("stamp", mix(noise_burst(0.35, 0.06, 0.15, 0.9), tone([70, 105], 0.35, 0.08, 0.6)))
write("tin", mix(*[[0] * int(SR * k * 0.05) + tone([1800 + k * 220, 2600 + k * 90], 0.25, 0.05, 0.18) for k in range(6)]))
# "hm": a low two-step hum like a raised eyebrow
hm = []
for i in range(int(SR * 0.45)):
    t = i / SR; f = 150 if t < 0.18 else 125
    hm.append(math.sin(2 * math.pi * f * t) * 0.35 * min(1, t / 0.03) * (1 if t < 0.35 else max(0, (0.45 - t) / 0.1)) * (0.6 + 0.4 * math.sin(2 * math.pi * 6 * t)))
write("hm", hm)
write("gasp", mix(noise_burst(0.4, 0.15, 0.3, 0.5), tone([440, 554, 659], 0.5, 0.2, 0.25)))
# "ooh": a guest's rising "oooh" when you hand Nonna something big
ooh = []
ph = 0.0
for i in range(int(SR * 0.5)):
    t = i / SR; f = 260 + 260 * min(1, t / 0.3) + 8 * math.sin(2 * math.pi * 7 * t)
    ph += 2 * math.pi * f / SR
    amp = 0.3 * min(1, t / 0.04) * (1 if t < 0.38 else max(0, (0.5 - t) / 0.12))
    ooh.append((math.sin(ph) + 0.35 * math.sin(2 * ph) + 0.15 * math.sin(3 * ph)) / 1.5 * amp)
write("ooh", ooh)
print("sfx written to", OUT)
