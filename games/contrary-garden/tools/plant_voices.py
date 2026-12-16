"""Keyboard voices for the plants in a fight (Nero 14 Dec 18:37: "Small voices for buds, rough voices for plants.
All keyboard voices."). Same synth as tools/story_voices.py (Starchasers keyboard voices); no whisper voice.
Run: python3 tools/plant_voices.py assets/battle/voices  ->  kv_<who>_<0..2>.wav
"""
import os, sys, wave
import numpy as np

SR = 22050
out = sys.argv[1] if len(sys.argv) > 1 else "assets/battle/voices"
os.makedirs(out, exist_ok=True)

def midi(n):
    names = {"C": 0, "C#": 1, "D": 2, "D#": 3, "E": 4, "F": 5, "F#": 6, "G": 7, "G#": 8, "A": 9, "A#": 10, "B": 11}
    o = int(n[-1]); k = names[n[:-1]]
    return 440.0 * 2 ** ((k + 12 * (o + 1) - 69) / 12)

def lp(x, fc):
    # one-pole low pass, run twice
    a = np.exp(-2 * np.pi * fc / SR)
    for _ in range(2):
        y = np.zeros_like(x); z = 0.0
        for i in range(len(x)):
            z = (1 - a) * x[i] + a * z; y[i] = z
        x = y
    return x

def save(name, x, peak=.62):
    x = x - np.mean(x)
    x = x / (np.max(np.abs(x)) + 1e-9) * peak
    f = min(len(x), 160); x[-f:] *= np.linspace(1, 0, f)
    with wave.open(os.path.join(out, name + ".wav"), "w") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype(np.int16).tobytes())

VOWELS = [(520, 900), (640, 1050), (780, 1250)]   # u, o, a: darker than the Starchasers set

def syll(f, d, k, sub=.5, grit=.0, scoop=3.0, wobble=0.0, ring=0.0, choir=0.0, bright=1.0, decay=.6, top=2600.0):
    n = int(SR * d); t = np.arange(n) / SR
    f1, f2 = VOWELS[k]
    semis = -scoop * np.exp(-t / .014) + wobble * np.sin(2 * np.pi * 7.5 * t)
    fr = f * 2 ** (semis / 12)
    ph = 2 * np.pi * np.cumsum(fr) / SR
    x = np.zeros(n)
    kk = 1
    while f * kk < top:
        fk = f * kk
        shape = np.exp(-((fk - f1) / 260) ** 2) + .45 * np.exp(-((fk - f2) / 380) ** 2) * bright + .5 / kk
        x += np.sin(kk * ph) * shape / kk ** .5
        kk += 1
    x += sub * np.sin(.5 * ph)                                  # the sub-octave: the dark floor under every word
    if choir > 0:                                               # a second voice a fifth below (Vorga)
        x += choir * np.sin(ph * 2 / 3) + choir * .4 * np.sin(ph * 4 / 3)
    if ring > 0:                                                # anvil ring: inharmonic partials that fade fast
        for r, a in ((2.76, 1.0), (5.4, .5), (8.9, .25)):
            x += ring * a * np.sin(2 * np.pi * f * r * t) * np.exp(-t / .035)
    if grit > 0:                                                # soft saturation: gravel, not buzz
        x = np.tanh(x * (1 + grit * 3)) / np.tanh(1 + grit * 3)
    att = .009
    e = np.clip(t / att, 0, 1) ** 2 * np.where(t < d * decay, 1.0, np.exp(-(t - d * decay) / (d * .2)))
    return lp(x * e, top)

# who: note, length, kwargs
VOICE = {
    "bud":    ("A5", .055, dict(sub=.12, grit=.0, scoop=5.0, bright=1.4, decay=.4)),     # buds: tiny, squeaky, quick
    "rough":  ("A2", .11, dict(sub=.7, grit=.85, scoop=1.5, decay=.55)),              # grown plants: gravel growl
    "rough2": ("D3", .1, dict(sub=.55, grit=.65, scoop=2.0, ring=.2, decay=.5)),       # a second growl, a little iron
}

for who, (note, d, kw) in VOICE.items():
    for k in range(3):
        save("kv_%s_%d" % (who, k), syll(midi(note), d, k, **kw))
print("wrote", len(VOICE) * 3, "voices to", out)
