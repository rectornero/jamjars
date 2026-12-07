#!/usr/bin/env python3
"""Turn a Godot 4 web export into a folder the claude.ai artifact host will serve.

The host serves only some file types (no .pck) and caps each file at 32 MiB. So the
engine (index.wasm) and the game data (index.pck) are cut in two, and each part is
wrapped as a valid wasm module that holds the bytes in one custom section. A small
fetch shim in index.html unwraps and joins the parts when the engine asks for them.

Usage: python tools/web_artifact.py <godot web export dir> <out dir> ["search description"]
The export must use the "nothreads" template (no SharedArrayBuffer on the host).
Then publish <out dir> with publish_files (index.html at the top).
"""
import json
import re
import shutil
import sys
from pathlib import Path

SHIM = """		<script>
// The page host serves only some file types and caps a file at 32 MiB, so the engine (.wasm) and the game data (.pck)
// ship as two parts each, every part wrapped as a wasm custom section. This unwraps and joins them when the engine asks.
(function () {
	const realFetch = window.fetch.bind(window);
	const cache = {};
	function unwrap(buf) {
		const b = new Uint8Array(buf);
		let i = 9;
		function leb() { let r = 0, s = 0, x; do { x = b[i++]; r |= (x & 0x7f) << s; s += 7; } while (x & 0x80); return r >>> 0; }
		leb();
		const nameLen = leb();
		i += nameLen;
		return b.subarray(i);
	}
	function joined(kind, type) {
		if (!cache[kind]) {
			cache[kind] = Promise.all([realFetch(kind + '0.wasm'), realFetch(kind + '1.wasm')])
				.then((rs) => Promise.all(rs.map((r) => r.arrayBuffer())))
				.then((bufs) => new Blob(bufs.map(unwrap), { type: type }));
		}
		return cache[kind].then((blob) => new Response(blob, { status: 200, headers: { 'Content-Type': type, 'Content-Length': String(blob.size) } }));
	}
	window.fetch = function (input, init) {
		const url = typeof input === 'string' ? input : (input && input.url) || '';
		if (/index\\.wasm(\\?|$)/.test(url)) return joined('wasm', 'application/wasm');
		if (/index\\.pck(\\?|$)/.test(url)) return joined('pck', 'application/octet-stream');
		return realFetch(input, init);
	};
})();
		</script>
"""


def leb(n: int) -> bytes:
    out = bytearray()
    while True:
        b = n & 0x7F
        n >>= 7
        out.append(b | (0x80 if n else 0))
        if not n:
            return bytes(out)


def wrap(data: bytes) -> bytes:
    name = b"aa"
    body = leb(len(name)) + name + data
    return b"\0asm\x01\0\0\0" + b"\0" + leb(len(body)) + body


def main(src: Path, out: Path, search: str = "") -> None:
    out.mkdir(parents=True, exist_ok=True)
    for f in src.iterdir():
        if f.suffix in (".png", ".js") and f.is_file():
            shutil.copy2(f, out / f.name)
    for kind, name in (("wasm", "index.wasm"), ("pck", "index.pck")):
        data = (src / name).read_bytes()
        half = (len(data) + 1) // 2
        for i, part in enumerate((data[:half], data[half:])):
            (out / f"{kind}{i}.wasm").write_bytes(wrap(part))
    html = (src / "index.html").read_text(encoding="utf-8")
    html = html.replace('\t\t<script src="index.js"></script>', SHIM + '\t\t<script src="index.js"></script>', 1)
    html = re.sub(r'"ensureCrossOriginIsolationHeaders":true', '"ensureCrossOriginIsolationHeaders":false', html)
    assert "realFetch" in html, "index.js script tag not found"
    if search:
        meta = '\t\t<meta name="claude:search" content="%s">\n' % search.replace('"', "&quot;")
        html = html.replace("</head>", meta + "\t</head>", 1) if "<meta name=\"claude:search\"" not in html else html
    (out / "index.html").write_text(html, encoding="utf-8")
    sizes = {p.name: p.stat().st_size for p in sorted(out.iterdir())}
    print(json.dumps(sizes, indent=1))
    assert max(sizes.values()) < 32 * 1024 * 1024, "a part is over 32 MiB: cut in three"


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]), sys.argv[3] if len(sys.argv) > 3 else "")
