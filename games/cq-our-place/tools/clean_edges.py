"""Clears stray bits of neighbouring poses that the widened crops pulled in at the left/right
edges of assets/crew/*.png: pixels near a side edge that aren't connected to the figure.
usage: python tools/clean_edges.py [--dry]"""
import glob, sys
from collections import deque
import numpy as np
from PIL import Image

EDGE = 70
dry = "--dry" in sys.argv
for f in sorted(glob.glob("assets/crew/*.png")):
    im = Image.open(f).convert("RGBA")
    arr = np.array(im)
    m = arr[:, :, 3] > 10
    h, w = m.shape
    # seed: the most opaque column band in the middle
    seen = np.zeros_like(m)
    q = deque()
    cx = w // 2
    for y in range(h):
        for x in range(cx - 20, cx + 20):
            if m[y, x] and not seen[y, x]:
                seen[y, x] = True; q.append((y, x))
    while q:
        y, x = q.popleft()
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                ny, nx = y + dy, x + dx
                if 0 <= ny < h and 0 <= nx < w and m[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True; q.append((ny, nx))
    stray = m & ~seen
    near = np.zeros_like(m); near[:, :EDGE] = True; near[:, w - EDGE:] = True
    kill = stray & near
    n = int(kill.sum())
    print(f.split("/")[-1], "stray near edge:", n, "stray elsewhere:", int((stray & ~near).sum()))
    if n and not dry:
        arr[kill, 3] = 0
        Image.fromarray(arr).save(f)
