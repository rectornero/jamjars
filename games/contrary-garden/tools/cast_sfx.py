"""Code-made card-use sounds (14 Dec, Nero 12:55-12:56: "nice sound effects at card use", "juicy, as a
high quality card game"): one punchy sound per activation kind, numpy only, built on the helpers in
quiet_sfx.py. Writes assets/audio/cast_<kind>.wav (44.1 kHz mono 16-bit)."""
import os, sys
here = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(here, "quiet_sfx.py")).read().split("\n# tap:")[0]
exec(src)
import numpy as np
def buf(d): return np.zeros(int(SR * d))
def whoosh(d, f0=0.05, f1=0.4):
    n = noise(d); x = t(d)
    k = f0 + (f1 - f0) * np.sin(np.pi * x / d)
    out = np.zeros_like(n); acc = 0.0
    for i, v in enumerate(n):
        acc += k[i] * (v - acc); out[i] = acc
    return out * np.sin(np.pi * x / d)

# column: rising light pillar: sweep up + bright bell + shimmer
b = buf(0.9); place(b, sweep(300, 1400, 0.35) * env(int(SR*.35), .01, .2) * .5, 0)
place(b, bell(1318, 0.8, .4) * .6, 0.28); place(b, bell(1975, 0.6, .25) * .35, 0.32)
place(b, kick(0.3) * .7, 0.28); save("cast_column", b, 0.85)
# column_big: boom + rising power chord + bells
b = buf(1.4); place(b, kick(0.6) * 1.2, 0.0); place(b, chord(82.4, 1.2, 7) * env(int(SR*1.2), .02, .5), 0.02)
place(b, sweep(200, 1600, 0.5) * .3 * env(int(SR*.5), .05, .3), 0); place(b, bell(1046, 1.0, .5) * .5, 0.4)
save("cast_column_big", b, 0.95)
# orbit: swirling whoosh + twinkles
b = buf(0.9); place(b, whoosh(0.7, .02, .3) * .9, 0)
for i, f in enumerate([1568, 2093, 2637, 3136]): place(b, bell(f, 0.3, .12) * .35, 0.25 + i * 0.08)
save("cast_orbit", b, 0.8)
# rain: splash + droplets
b = buf(0.9); place(b, hp(noise(0.25), .3) * env(int(SR*.25), .002, .08), 0)
rng2 = np.random.default_rng(3)
for i in range(9): place(b, sweep(900 + rng2.random() * 900, 1800 + rng2.random() * 1200, 0.05) * env(int(SR*.05), .001, .02) * .5, 0.08 + i * 0.07)
place(b, kick(0.25) * .5, 0); save("cast_rain", b, 0.8)
# frost: crystalline cluster + icy hiss
b = buf(1.0); place(b, hp(noise(0.6), .6) * env(int(SR*.6), .05, .2) * .3, 0)
for i, f in enumerate([2349, 2793, 3520, 4186, 3136]): place(b, bell(f, 0.5, .18) * .4, i * 0.045)
place(b, sweep(1200, 300, 0.25) * env(int(SR*.25), .002, .1) * .3, 0); save("cast_frost", b, 0.8)
# vines: woody creak + low growl + crackle
b = buf(1.0); x = t(0.7)
creak = np.sign(np.sin(2*np.pi*(90 + 40*np.sin(2*np.pi*3*x))*x)) * env(len(x), .05, .35)
place(b, lp(creak, .15) * .6, 0); place(b, lp(dist(noise(0.5), 3), .05) * env(int(SR*.5), .01, .2) * .7, 0.05)
for i in range(7): place(b, hp(noise(0.015), .5) * .5, 0.1 + i * 0.09)
save("cast_vines", b, 0.85)
# slash: metal swoosh + steel ring + heavy thud
b = buf(0.9); place(b, whoosh(0.25, .1, .7) * 1.0, 0); place(b, bell(587, 0.6, .2) * .35, 0.2); place(b, bell(1244, .5, .12) * .25, 0.2)
place(b, kick(0.4) * 1.1, 0.22); place(b, lp(noise(0.2), .1) * env(int(SR*.2), .001, .06) * .8, 0.22)
save("cast_slash", b, 0.95)
# waves: distorted power-chord stab + crowd-ish noise swell
b = buf(1.0); place(b, chord(110, 0.8, 9) * env(int(SR*.8), .005, .35), 0); place(b, kick(0.35), 0)
place(b, lp(noise(0.8), .08) * np.sin(np.pi * t(0.8) / 0.8) * .35, 0.05); save("cast_waves", b, 0.95)
# seed: pop-pop rattle
b = buf(0.8)
for i in range(8): place(b, sweep(500 + i * 60, 180, 0.06) * env(int(SR*.06), .001, .025) * (.8 - i * .06), i * 0.055)
place(b, hp(noise(0.3), .4) * env(int(SR*.3), .002, .1) * .25, 0.02); save("cast_seed", b, 0.8)
# dirt: deep thud + crumble
b = buf(0.8); place(b, kick(0.5) * 1.2, 0); place(b, lp(noise(0.5), .06) * env(int(SR*.5), .005, .18) * .8, 0.02)
for i in range(6): place(b, lp(noise(0.03), .2) * .4, 0.1 + i * 0.06)
save("cast_dirt", b, 0.9)
# ring: soft iron gong
b = buf(1.2); place(b, bell(220, 1.1, .6) * .8, 0); place(b, bell(330, 1.0, .45) * .4, 0); place(b, kick(0.3) * .4, 0)
save("cast_ring", b, 0.75)
print("ok")
