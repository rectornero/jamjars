"""Cut Contrary Garden's painted small models out of their GPT Images sheets (cyan background).

Run: python3 tools/cut_models.py <raw folder>
Each raw-<species>.png is one row of figures on flat cyan. We key the cyan out (with a soft
edge and spill removal), split the row into figures by empty columns, trim each one, and save
it bottom-centre on a fixed canvas so every form of a species shares the same scale and foot.
"""
import json, os, sys
import numpy as np
from PIL import Image
from scipy import ndimage

RAW = sys.argv[1] if len(sys.argv) > 1 else "/tmp/cg/v4"
OUT = os.path.join(os.path.dirname(__file__), "..", "games", "contrary-garden", "assets", "models")
os.makedirs(OUT, exist_ok=True)
H = 192          # canvas height (drawn at about half size: 96 px in an 82 px cell)
W = 192
FOOT_Y = 186     # feet line inside the canvas


def key_cyan(img):
    a = np.asarray(img.convert("RGB")).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    # cyan-ness: green and blue high, red low
    c = np.minimum(g, b) - r
    alpha = np.clip(1 - (c - 60) / 90, 0, 1)  # c >= 150 -> 0, c <= 60 -> 1
    # spill: pull cyan-tinted edge pixels toward neutral
    spill = np.clip(np.minimum(g, b) - np.maximum(r, (g + b) / 2 * 0.0), 0, None)
    lim = np.maximum(r, np.minimum(g, b) * 0.0)
    g2 = np.where(alpha < 1, np.minimum(g, np.maximum(r, b * 0.9)), g)
    b2 = np.where(alpha < 1, np.minimum(b, np.maximum(r, g2) * 1.05 + 10), b)
    rgb = np.stack([r, g2, b2], -1)
    # keep only big blobs (removes specks)
    m = alpha > 0.5
    lab, n = ndimage.label(m)
    sizes = ndimage.sum(m, lab, range(1, n + 1))
    keep = np.isin(lab, [i + 1 for i, s in enumerate(sizes) if s > 400])
    alpha = alpha * ndimage.binary_dilation(keep, iterations=2)
    out = np.dstack([rgb, alpha * 255]).astype(np.uint8)
    return out


def split(rgba, n_expected):
    al = rgba[..., 3] > 40
    cols = al.sum(0)
    on = cols > 2
    runs, s = [], None
    for x, v in enumerate(on):
        if v and s is None: s = x
        if not v and s is not None:
            runs.append((s, x)); s = None
    if s is not None: runs.append((s, len(on)))
    # merge runs separated by tiny gaps until we have n_expected
    runs = [r for r in runs if r[1] - r[0] > 8]
    while len(runs) > n_expected:
        gaps = [runs[i + 1][0] - runs[i][1] for i in range(len(runs) - 1)]
        i = int(np.argmin(gaps))
        runs[i] = (runs[i][0], runs[i + 1][1]); del runs[i + 1]
    while len(runs) < n_expected:
        i = max(range(len(runs)), key=lambda k: runs[k][1] - runs[k][0])
        x0, x1 = runs[i]
        w = x1 - x0
        k = max(1, round(w / (sum(r[1] - r[0] for r in runs) / n_expected)))  # how many figures this run holds
        a, b = x0 + int(w * (0.5 / k + 0.15 / k)), x0 + int(w * (1.5 / k - 0.15 / k)) if k > 1 else x0 + int(w * .8)
        a, b = x0 + int(w * 0.2 / k) + int(w / k * 0.5), x0 + int(w / k * 1.5) - int(w * 0.2 / k)
        cut = a + int(np.argmin(cols[a:b]))
        runs[i:i + 1] = [(x0, cut), (cut, x1)]
    return runs


def figures(rgba, runs):
    out = []
    for x0, x1 in runs:
        sub = rgba[:, x0:x1]
        rows = np.where((sub[..., 3] > 40).any(1))[0]
        out.append(sub[rows[0]:rows[-1] + 1])
    return out


def place(fig, scale):
    im = Image.fromarray(fig, "RGBA")
    im = im.resize((max(1, round(im.width * scale)), max(1, round(im.height * scale))), Image.LANCZOS)
    c = Image.new("RGBA", (W, H))
    c.alpha_composite(im, ((W - im.width) // 2, FOOT_Y - im.height))
    return c


def run(name, forms, rows=1):
    raw = Image.open(os.path.join(RAW, f"raw-{name}.png"))
    raw = raw.crop((4, 4, raw.width - 4, raw.height - 4))  # drop the capture border
    rgba = key_cyan(raw)
    figs = []
    if rows == 1:
        figs = figures(rgba, split(rgba, len(forms)))
    else:
        al = (rgba[..., 3] > 40).any(1)
        mid = len(al) // 2
        # find the emptiest row near the middle to split top and bottom
        lo, hi = int(len(al) * .35), int(len(al) * .65)
        rowsum = (rgba[lo:hi, :, 3] > 40).sum(1)
        cut = lo + int(np.argmin(rowsum))
        for part in (rgba[:cut], rgba[cut:]):
            figs += figures(part, split(part, len(forms) // rows))
    tallest = max(f.shape[0] for f in figs)
    widest = max(f.shape[1] for f in figs)
    scale = min((FOOT_Y - 4) / tallest, (W - 6) / widest)
    meta = {}
    for f, form in zip(figs, forms):
        fn = f"{name}_{form}.png"
        place(f, scale).save(os.path.join(OUT, fn), optimize=True)
        meta[form] = fn
    return meta


if __name__ == "__main__":
    which = sys.argv[2:] or None
    allm = {}
    p = os.path.join(OUT, "models.json")
    if os.path.exists(p):
        allm = json.load(open(p)).get("models", {})
    for sp in ["daisy", "fern", "thistle", "rose", "moss", "nightshade"]:
        if os.path.exists(os.path.join(RAW, f"raw-{sp}.png")) and (not which or sp in which):
            allm[sp] = run(sp, ["S", "A", "B", "AF", "BF", "W"])
    if os.path.exists(os.path.join(RAW, "raw-flowers.png")) and (not which or "flowers" in which):
        m = run("flowers", ["amp_lily_S", "riot_poppy_S", "hush_tulip_S", "ballad_iris_S", "requiem_orchid_S",
                            "amp_lily_BL", "riot_poppy_BL", "hush_tulip_BL", "ballad_iris_BL", "requiem_orchid_BL"], rows=2)
        allm["flowers"] = m
    json.dump({"canvas": [W, H], "foot": [W // 2, FOOT_Y], "draw_scale": 0.5, "filter": "linear (mipmaps on)",
               "note": "Painted small models cut from GPT Images sheets. Same scale within a species; feet on the foot line.",
               "models": allm}, open(p, "w"), indent=1)
    print(json.dumps(allm)[:300])
