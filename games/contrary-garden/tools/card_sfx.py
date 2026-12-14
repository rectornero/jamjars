"""Quiet card-handling sounds for the pack (14 Dec, Nero 15:34: the pull feels "noisy"): a soft paper
flick when a card leaves the stack, a light tick when one turns over, and a small bell for a rare.
Writes assets/audio/card_{flick,flip,rare}.wav (44.1 kHz mono 16-bit)."""
import os
here = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(here, "quiet_sfx.py")).read().split("\n# tap:")[0]
exec(src)
import numpy as np
def buf(d): return np.zeros(int(SR * d))
def swish(d, f0, f1):
    n = noise(d); x = t(d)
    k = f0 + (f1 - f0) * (x / d)
    out = np.zeros_like(n); acc = 0.0
    for i, v in enumerate(n):
        acc += k[i] * (v - acc); out[i] = acc
    return out * np.sin(np.pi * x / d) ** 1.5
# flick: short airy paper swish
b = buf(0.16); place(b, swish(0.14, 0.06, 0.22) * 0.9, 0); save("card_flick", b, 0.32)
# flip: a soft card tick (two tiny clicks)
b = buf(0.1); place(b, swish(0.03, 0.3, 0.5), 0); place(b, swish(0.025, 0.4, 0.6) * 0.6, 0.035); save("card_flip", b, 0.28)
# rare: one small bright bell
b = buf(0.7); place(b, bell(1568, 0.6, 0.3) * 0.6, 0); place(b, bell(2349, 0.4, 0.18) * 0.3, 0.05); save("card_rare", b, 0.45)
