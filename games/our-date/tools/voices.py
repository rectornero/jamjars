"""Our Place keyboard voices (Nero, 9 Dec 2026: bring the Starchasers keyboard voices, not the whisper one).

Ported from rectornero/starchasers tools/audio/voices.py (Nero's own synth, 29 Nov): soft hums made only of harmonic
partials, three vowel colours per person, a small upward scoop at the start of each blip. Aria and Mara keep their
Starchasers settings exactly. Delia and Clem had no keyboard voice there, so they are new, in the same synth:
  Aria soft, Delia polite, Clem lively, Mara bouncy (Nero 00:13).
Aria's and Mara's files are copied byte for byte from Starchasers assets/sfx (this script remakes them almost exactly).
No whisper file: dozing lines play the normal voice, lower and quieter (scripts/features/voices.gd).
Run: python3 tools/voices.py   ->  assets/sfx/voices/kv_<who>_<0..2>.wav   (needs numpy, scipy)
Everything is synthesised; no samples, no recorded voices.
"""
import os, pathlib, re, wave
import numpy as np
from scipy import signal as ss

SR = 32000
OUT = pathlib.Path(__file__).resolve().parent.parent / "assets" / "sfx" / "voices"
OUT.mkdir(parents=True, exist_ok=True)
rng = np.random.default_rng(7)

def hz(n): return 440.0 * 2 ** ((n - 69) / 12)
def T(d): return np.arange(max(1, int(SR * d))) / SR
def lp(x, fc, order=2): return ss.sosfilt(ss.butter(order, fc, "low", fs=SR, output="sos"), x)
def bp(x, lo, hi, order=2): return ss.sosfilt(ss.butter(order, (lo, hi), "band", fs=SR, output="sos"), x)
def wnoise(d): return rng.standard_normal(int(SR * d))
PCS = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
def midi(tok):
    m = re.fullmatch(r"([A-G])([#b]?)(-?\d)", tok)
    return PCS[m[1]] + {"#": 1, "b": -1, "": 0}[m[2]] + 12 * (int(m[3]) + 1)

def save(name, x, peak=.6):
    x = x - np.mean(x)
    x = x / (np.max(np.abs(x)) + 1e-9) * peak
    f = min(len(x), 120); x[-f:] *= np.linspace(1, 0, f)
    with wave.open(str(OUT / (name + ".wav")), "w") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype(np.int16).tobytes())

VOWELS = [(700, 1000), (800, 1150), (950, 1250)]
def hum(f, d, vowel_k, rich=1.0, breath=.08, glide=0.0, att=.008, top=3600.0, scoop=3.0, shine=2400.0):
    t = T(d); f1, f2 = VOWELS[vowel_k]
    semis = -scoop * np.exp(-t / .012) + glide * 12 * (t / d)
    ph = 2 * np.pi * np.cumsum(f * 2 ** (semis / 12)) / SR
    x = np.zeros_like(t); k = 1
    while f * k < top:
        fk = f * k
        shape = np.exp(-((fk - f1) / 320) ** 2) + .5 * np.exp(-((fk - f2) / 420) ** 2) + .5 / k
        x += np.sin(k * ph) * (shape * (rich ** (k - 1)) / k ** .5 + .4 * np.exp(-((fk - shine) / 500) ** 2))
        k += 1
    x += lp(bp(wnoise(d), 300, 1800), 1800) * breath
    e = np.clip(t / att, 0, 1) ** 2 * np.where(t < d * .6, 1.0, np.exp(-(t - d * .6) / (d * .22)))
    return lp(x * e, top, 4)

# who: (note, length s, richness, breath, glide, scoop semitones, shine Hz)
VOICE = {
    "aria":  ("A5", .1, .35, .06, .01, 2.5, 2500),    # Starchasers as is: gentle, an "oh" (soft)
    "mara":  ("E5", .08, .45, .04, .04, 5.0, 2800),   # Starchasers as is: popping, lifting (bouncy)
    "delia": ("F5", .11, .38, .05, .0, 1.5, 2300),    # new: polite, level, unhurried, a small neat pop
    "clem":  ("C6", .07, .5, .04, .03, 4.5, 3000),    # new: lively, quick and bright, a big pop
}
for who, (note, d, rich, breath, glide, scoop, shine) in VOICE.items():
    for k in range(3):
        if who in ("aria", "mara") and (OUT / f"kv_{who}_{k}.wav").exists():
            continue   # the Starchasers originals stay as they are
        save(f"kv_{who}_{k}", hum(hz(midi(note)), d, k, rich, breath, glide, scoop=scoop, shine=shine), .6)
    print("kv", who, note)
