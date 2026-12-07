extends RefCounted
## Neighbour trade by code (Nero 14:49: "allow Neighbor trade: it can be fun to do locally via
## smartphone"). Serverless and free: giving a seed takes it out of your year and prints a short
## code; your friend types the code and gets the seed. No accounts, no network, $0.
## A code is 40 bits in Crockford base32 (8 characters, shown as XXXX-XXXX):
##   host species 4 bits · partner species 4 bits (15 = none) · nonce 20 bits · check 12 bits.
## The check catches typos; it is not security (it is a single-player game, cheating hurts nobody).

const D := preload("res://scripts/data.gd")
const ALPHA := "0123456789ABCDEFGHJKMNPQRSTVWXYZ"
const NONE := 15

static func _check(payload: int) -> int:
	var h := 0x811c9dc5
	for i in 4:
		h = ((h ^ ((payload >> (i * 8)) & 0xff)) * 0x01000193) & 0xffffffff
	h = ((h ^ 0x43) * 0x01000193) & 0xffffffff   # "C" for Contrary
	return (h ^ (h >> 12) ^ (h >> 24)) & 0xfff

static func encode(seed_key: String, nonce: int) -> String:
	var parts := seed_key.split("+")
	var host := D.SPECIES_ORDER.find(parts[0])
	var partner := D.SPECIES_ORDER.find(parts[1]) if parts.size() > 1 else NONE
	assert(host >= 0 and partner >= 0)
	var payload := (host << 24) | (partner << 20) | (nonce & 0xfffff)
	var v := (payload << 12) | _check(payload)
	var s := ""
	for i in 8:
		s = ALPHA[v & 31] + s
		v >>= 5
	return s.substr(0, 4) + "-" + s.substr(4)

## Forgiving: case, dashes, spaces, O for 0, I and L for 1, and an optional "CG" prefix.
static func normalise(code: String) -> String:
	var c := code.strip_edges().to_upper().replace("-", "").replace(" ", "")
	c = c.replace("O", "0").replace("I", "1").replace("L", "1")
	if c.length() == 10 and c.begins_with("CG"):
		c = c.substr(2)
	return c

## {ok, seed, key (normalised), why}
static func decode(code: String) -> Dictionary:
	var c := normalise(code)
	if c.length() != 8:
		return {"ok": false, "why": "A trade code has 8 letters and numbers, like 7KQ2-M9XD."}
	var v := 0
	for ch in c:
		var k := ALPHA.find(ch)
		if k < 0:
			return {"ok": false, "why": "\"%s\" isn't in a trade code. Check the letters again." % ch}
		v = (v << 5) | k
	var payload := v >> 12
	if _check(payload) != (v & 0xfff):
		return {"ok": false, "why": "That code doesn't add up. One letter is probably off."}
	var host := (payload >> 24) & 15
	var partner := (payload >> 20) & 15
	if host >= D.SPECIES_ORDER.size() or (partner != NONE and partner >= D.SPECIES_ORDER.size()):
		return {"ok": false, "why": "That code names a plant this garden doesn't know."}
	var seed: String = D.SPECIES_ORDER[host]
	if partner != NONE:
		var hs: String = D.SPECIES_ORDER[host]
		var ps: String = D.SPECIES_ORDER[partner]
		# v0.9.2: only real hybrids (two different plants, in the garden's own order)
		if not hs in D.PLANTS or not ps in D.PLANTS or hs == ps or D.cross_key(hs, ps) != hs + "+" + ps:
			return {"ok": false, "why": "That code names a hybrid that can't grow. One letter is probably off."}
		seed = hs + "+" + ps
	return {"ok": true, "seed": seed, "key": c, "why": ""}
