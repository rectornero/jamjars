"""Wrap a Godot web export so a host that serves only small, known file types can run it:
index.wasm and index.pck are split and each part wrapped as a valid wasm module with one custom
section; a fetch shim in index.html unwraps them. Usage: python3 pack_web.py <export_dir> <out_dir>"""
import os, re, sys, shutil
src, out = sys.argv[1], sys.argv[2]
os.makedirs(out, exist_ok=True)
def leb(n):
    b = bytearray()
    while True:
        x = n & 0x7f; n >>= 7
        b.append(x | (0x80 if n else 0))
        if not n: return bytes(b)
def wrap(payload, name=b"d"):
    body = leb(len(name)) + name + payload
    return b"\0asm\x01\0\0\0" + b"\x00" + leb(len(body)) + body
parts = {}
for fn, n in (("index.wasm", 2), ("index.pck", 1)):
    data = open(os.path.join(src, fn), "rb").read()
    size = -(-len(data) // n)
    names = []
    for i in range(n):
        pn = ("w%d.wasm" if fn.endswith("wasm") else "p%d.wasm") % i
        open(os.path.join(out, pn), "wb").write(wrap(data[i * size:(i + 1) * size]))
        names.append(pn)
    parts[fn] = (names, len(data))
for fn in os.listdir(src):
    if fn not in ("index.wasm", "index.pck", "index.html"):
        shutil.copy(os.path.join(src, fn), os.path.join(out, fn))
html = open(os.path.join(src, "index.html")).read()
shim = """<script>
(function(){
  const PARTS = %s;
  function leb(u8, o){ let r=0, s=0, b; do { b=u8[o++]; r|=(b&127)<<s; s+=7; } while(b&128); return [r, o]; }
  function unwrap(buf){ const u=new Uint8Array(buf); let o=9; let r=leb(u,o); o=r[1]; r=leb(u,o); o=r[1]+r[0]; return u.subarray(o); }
  const real = window.fetch.bind(window);
  window.fetch = async function(input, init){
    const url = typeof input === 'string' ? input : input.url;
    for (const k in PARTS){
      if (url.split('?')[0].endsWith(k)){
        const [names, total] = PARTS[k];
        const out = new Uint8Array(total); let at = 0;
        for (const n of names){ const r = await real(n); const p = unwrap(await r.arrayBuffer()); out.set(p, at); at += p.length; }
        return new Response(out, {status:200, headers:{'Content-Type': k.endsWith('.wasm') ? 'application/wasm' : 'application/octet-stream', 'Content-Length': String(total)}});
      }
    }
    return real(input, init);
  };
})();
</script>
""" % str({k: [v[0], v[1]] for k, v in parts.items()}).replace("'", '"')
html = html.replace('<script src="index.js"></script>', shim + '<script src="index.js"></script>')
html = html.replace('"ensureCrossOriginIsolationHeaders":true', '"ensureCrossOriginIsolationHeaders":false')
html = re.sub(r"<title>.*?</title>", "<title>Contrary Puzzled</title>\n<meta name=\"claude:search\" content=\"A small turn-based pixel-art puzzle game. Guide a huge horned champion through rooms where he refuses to stand next to tiny things like crumbs, ants, ladybugs and moths; push crates, catch bugs in jam jars and switch lamps to get past. Sokoban-like grid puzzles with undo, hints and a cosmetic wardrobe.\">", html, flags=re.S)
open(os.path.join(out, "index.html"), "w").write(html)
print(parts)
