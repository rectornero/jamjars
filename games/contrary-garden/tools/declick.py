"""Sound pass (15 Dec): a few older sounds start mid-wave (slam.wav at 42% of full scale), which clicks.
Give any wav that starts above 1% a 2 ms fade-in; nothing else changes. Run: python3 tools/declick.py files..."""
import sys, wave, numpy as np
for f in sys.argv[1:]:
    w = wave.open(f); p = w.getparams(); x = np.frombuffer(w.readframes(p.nframes), dtype=np.int16).copy(); w.close()
    if p.nchannels != 1 or abs(int(x[0])) < 328: continue
    n = int(p.framerate * 0.002); x[:n] = (x[:n] * np.linspace(0, 1, n)).astype(np.int16)
    with wave.open(f, "wb") as o: o.setparams(p); o.writeframes(x.tobytes())
    print("declicked", f)
