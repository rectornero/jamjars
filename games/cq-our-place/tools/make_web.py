"""Wraps a Godot web export so it runs as a claude.ai artifact.

The artifact host caps files at 32 MiB and won't serve .pck, so index.wasm (38 MB) and
index.pck are gzipped and each wrapped as the custom section of a tiny valid wasm module
(engine.wasm, data.wasm). A fetch shim in index.html unwraps and inflates them when
Godot asks for index.wasm / index.pck.

usage: python tools/make_web.py <godot web export dir> <out dir>
"""
import gzip, pathlib, re, shutil, sys

src, out = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)


def leb(n: int) -> bytes:
    b = bytearray()
    while True:
        x = n & 0x7F
        n >>= 7
        b.append(x | (0x80 if n else 0))
        if not n:
            return bytes(b)


def wrap(data: bytes, name=b"gz") -> bytes:
    payload = leb(len(name)) + name + gzip.compress(data, 9)
    return b"\0asm\x01\0\0\0" + b"\x00" + leb(len(payload)) + payload


for a, b in [("index.wasm", "engine.wasm"), ("index.pck", "data.wasm")]:
    w = wrap((src / a).read_bytes())
    (out / b).write_bytes(w)
    print(b, len(w))
    assert len(w) < 32 * 1024 * 1024

for f in ["index.js", "index.audio.worklet.js", "index.audio.position.worklet.js", "index.png", "index.icon.png"]:
    if (src / f).exists():
        shutil.copy(src / f, out / f)

html = (src / "index.html").read_text()
SHIM = """<script>
{ // Our Place: unwrap engine.wasm / data.wasm (gzip in a wasm custom section) for Godot.
const realFetch = window.fetch.bind(window);
const MAP = {"index.wasm": ["engine.wasm", "application/wasm"], "index.pck": ["data.wasm", "application/octet-stream"]};
const leb = (u, p) => { let r = 0, s = 0, b; do { b = u[p++]; r += (b & 127) * Math.pow(2, s); s += 7; } while (b & 128); return [r, p]; };
window.fetch = async (url, init) => {
  const u = typeof url === "string" ? url : (url && url.url) || String(url);
  const key = Object.keys(MAP).find(k => u.split("?")[0].endsWith(k));
  if (!key) return realFetch(url, init);
  const [file, type] = MAP[key];
  const res = await realFetch(file);
  if (!res.ok) return res;
  const buf = new Uint8Array(await res.arrayBuffer());
  let p = 9, n;
  [n, p] = leb(buf, p);
  [n, p] = leb(buf, p);
  p += n;
  const stream = new Blob([buf.subarray(p)]).stream().pipeThrough(new DecompressionStream("gzip"));
  const data = await new Response(stream).arrayBuffer();
  return new Response(data, {status: 200, headers: {"Content-Type": type, "Content-Length": String(data.byteLength)}});
};
}
</script>
"""
html = html.replace('<script src="index.js"></script>', SHIM + '\t\t<script src="index.js"></script>', 1)
html = html.replace('"ensureCrossOriginIsolationHeaders":true', '"ensureCrossOriginIsolationHeaders":false', 1)
html = html.replace("<title>Contrary Quest: Our Place</title>",
    "<title>Contrary Quest: Our Place</title>\n\t\t<meta name=\"claude:search\" content=\"A cosy conversation game: sit with the crew of a small airship-style starship in the evenings, hear their stories, answer their questions about you and build friendships. Painted rooms, character portraits and a decoration gacha with printed odds. Click to talk; it runs in the browser.\">", 1)
assert "realFetch" in html and "claude:search" in html
(out / "index.html").write_text(html)
print("web ok", out)
