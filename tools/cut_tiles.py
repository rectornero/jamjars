"""Cut Contrary Garden's painted tileset (GPT Images, 4x3 grid with black lines) into game tiles.

Run: python3 tools/cut_tiles.py <raw-tiles.png>
Out: games/contrary-garden/assets/tiles_painted/<name>.png at 164x164 (2x the 82 px cell),
ground tiles made seamless by blending in a half-offset copy at the edges. Hedge and fence
also come out as 164x48 strips for the plot frame and the neighbours' borders.
"""
import json, os, sys
import numpy as np
from PIL import Image

RAW = sys.argv[1] if len(sys.argv) > 1 else "/tmp/cg/v4/raw-tiles.png"
OUT = os.path.join(os.path.dirname(__file__), "..", "games", "contrary-garden", "assets", "tiles_painted")
os.makedirs(OUT, exist_ok=True)
S = 164
NAMES = [["soil", "soil_deep", "soil_wet", "soil_cracked"],
         ["path", "frost", "scorched", "soil_moss"],
         ["stone", "grave", "hedge", "fence"]]
SEAMLESS = {"soil", "soil_deep", "soil_wet", "soil_cracked", "path", "frost", "scorched", "soil_moss"}


def lines(profile, n):
    """Find the n-1 dark separator lines in a brightness profile."""
    L = len(profile)
    cuts = []
    for k in range(1, n):
        c = int(L * k / n)
        w = int(L * 0.06)
        seg = profile[c - w:c + w]
        cuts.append(c - w + int(np.argmin(seg)))
    return [0] + cuts + [L]


def seamless(a):
    h, w = a.shape[:2]
    r = np.roll(np.roll(a, h // 2, 0), w // 2, 1)
    y = np.abs(np.linspace(-1, 1, h))[:, None]
    x = np.abs(np.linspace(-1, 1, w))[None, :]
    d = np.maximum(x, y)
    wgt = np.clip((1 - d) / 0.35, 0, 1)[..., None]  # 1 in the middle, 0 near the edges
    return (a * wgt + r * (1 - wgt)).astype(np.uint8)


def main():
    im = Image.open(RAW).convert("RGB")
    a = np.asarray(im).astype(np.float32)
    lum = a.mean(2)
    xs = lines(lum.mean(0), 4)
    ys = lines(lum.mean(1), 3)
    meta = {"tile": [S, S], "cell": 82, "draw_scale": 0.5, "filter": "linear (mipmaps on)", "tiles": {}, "strips": {}}
    for r in range(3):
        for c in range(4):
            name = NAMES[r][c]
            pad = 6
            sub = im.crop((xs[c] + pad, ys[r] + pad, xs[c + 1] - pad, ys[r + 1] - pad))
            side = min(sub.size)
            sub = sub.crop(((sub.width - side) // 2, (sub.height - side) // 2, (sub.width + side) // 2, (sub.height + side) // 2))
            t = sub.resize((S, S), Image.LANCZOS)
            arr = np.asarray(t)
            if name in SEAMLESS:
                arr = seamless(arr)
            Image.fromarray(arr).save(os.path.join(OUT, f"{name}.png"), optimize=True)
            meta["tiles"][name] = f"{name}.png"
            if name in ("hedge", "fence"):
                band = sub.crop((0, int(side * 0.28), side, int(side * 0.72))) if name == "hedge" else sub.crop((0, int(side * 0.25), side, int(side * 0.62)))
                st = band.resize((S, int(S * band.height / band.width)), Image.LANCZOS)
                st = Image.fromarray(seamless_x(np.asarray(st)))
                st.save(os.path.join(OUT, f"{name}_strip.png"), optimize=True)
                meta["strips"][name] = f"{name}_strip.png"
    # stone and grave as objects on transparent, to stand on any soil (needs: pip install rembg)
    try:
        from rembg import remove, new_session
        ses = new_session("isnet-general-use")
        for n in ("stone", "grave"):
            src = Image.open(os.path.join(OUT, f"{n}.png")).convert("RGB").resize((S * 2, S * 2), Image.LANCZOS)
            remove(src, session=ses).resize((S, S), Image.LANCZOS).save(os.path.join(OUT, f"{n}_object.png"), optimize=True)
            meta["objects"] = meta.get("objects", {}); meta["objects"][n] = f"{n}_object.png"
    except ImportError:
        print("rembg not installed: stone/grave objects not rebuilt")
    json.dump(meta, open(os.path.join(OUT, "tiles.json"), "w"), indent=1)
    print("tiles:", len(meta["tiles"]), "strips:", len(meta["strips"]))


def seamless_x(a):
    w = a.shape[1]
    r = np.roll(a, w // 2, 1)
    x = np.abs(np.linspace(-1, 1, w))[None, :, None]
    wgt = np.clip((1 - x) / 0.3, 0, 1)
    return (a * wgt + r * (1 - wgt)).astype(np.uint8)


if __name__ == "__main__":
    main()
