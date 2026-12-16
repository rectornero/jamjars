"""Dark keyboard voices for the Skulled Ones (story thread, Nero 10 Dec 12:37: "Use keyboard voices for the
Skulled Ones, and make them dark").

Ported from the Starchasers keyboard voices (rectornero/starchasers tools/audio/voices.py, 29 Nov): each speaker
hums in a short syllable at their own note, three vowel colours per voice, and the game picks colour and pitch step
from each letter so the same word always sounds the same. The Starchasers lesson kept: harmonic partials, a soft
attack and a little upward "boop" at the start, so the voices stay cute and readable over the music.
What makes these dark: low notes, minor-key steps (in story_voices.gd), a sub-octave under every syllable, a touch
of soft saturation (grit, never square-wave buzz), and a per-character texture: Grimgor's gravel, Vex's clipped
bell, Kettlebrand's anvil ring, Mildew's wet wobble, Vorga's two-voice choir.
NO whisper voice (Nero: the Starchasers whisper "sounds bad"). Everything is synthesised; no samples.
Run: python3 tools/story_voices.py assets/story/voices  ->  kv_<who>_<0..2>.wav
"""
import os, sys, wave
import numpy as np

SR = 22050
out = sys.argv[1] if len(sys.argv) > 1 else "assets/story/voices"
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
    "grimgor":     ("G3", .12, dict(sub=.55, grit=.45, scoop=2.0)),             # big, warm gravel; loud uncle
    "vex":         ("B4", .07, dict(sub=.25, grit=.12, scoop=4.5, decay=.35, ring=.25, bright=1.3)),  # clipped, a bell in it
    "kettlebrand": ("D3", .16, dict(sub=.7, grit=.3, scoop=1.0, ring=.5, decay=.7)),   # slow iron, anvil ring
    "mildew":      ("E4", .11, dict(sub=.35, grit=.15, scoop=2.5, wobble=.9)),         # wet, wobbling, sweet
    "vorga":       ("A3", .15, dict(sub=.45, grit=.1, scoop=1.5, choir=.55)),          # a grandmother and a choir
    "thirteen":    ("D5", .08, dict(sub=.3, grit=.08, scoop=4.0, bright=1.2)),         # you: small, eager, still dark
    "hush":        ("F3", .2, dict(sub=.6, grit=.0, scoop=.5, choir=.3, decay=.8)),     # the Unbroken Hush: low, not a whisper
}

for who, (note, d, kw) in VOICE.items():
    for k in range(3):
        save("kv_%s_%d" % (who, k), syll(midi(note), d, k, **kw))
print("wrote", len(VOICE) * 3, "voices to", out)
