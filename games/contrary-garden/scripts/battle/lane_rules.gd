## Lane clash fight rules, a line-for-line port of the grey-box
## (project files jamjars/contrary-garden/lane-clash/lane-clash-greybox.html,
## version 1797269724-3f53: laneBuff, stats, fighters, hasReq, laneFight, predict).
## Pure and static: no nodes, no randomness. The fight is deterministic.
##
## Data model (same as the grey-box):
##   side = {"g": Array[5 lanes] of Array[3 rows] (row 0 = front) of plant or null,
##           "circle": bool (Circle Pit played), "rot": bool (Rot Bloom played)}
##   plant = {"u": int uid, "n": String name, "a": int base atk, "h": int base hp,
##            "st": int stage 0..5, "aa": int added atk, "ah": int added hp,
##            "th": int thorns, "fx": String ("", "grow","heal","twice","first","rose",...),
##            "fl": String flower kind ("" = fighter; "amp","riot","hush","ballad","req"),
##            "scar": bool, "poi": bool}
class_name LaneRules
extends RefCounted

const M := [1.0, 1.6, 2.3, 3.2, 4.4, 5.2]
const STAGE_NAMES := ["Seedling", "Grown", "Final", "Titan", "Colossus", "God"]
const MAX_EXCHANGES := 14

## Base stats of the sown plants (grey-box C table). Flowers have no a/h.
const PLANTS := {
	"fern": {"n": "Fern", "a": 2, "h": 4, "fx": "grow"},
	"pitcher": {"n": "Pitcher", "a": 1, "h": 7, "fx": "heal"},
	"sunflower": {"n": "Sunflower", "a": 1, "h": 5, "fx": "sun"},
	"moss": {"n": "Moss", "a": 2, "h": 8},
	"cactus": {"n": "Cactus", "a": 1, "h": 5, "th": 2},
	"thistle": {"n": "Thistle", "a": 2, "h": 4, "th": 1},
	"dandelion": {"n": "Dandelion", "a": 2, "h": 2, "fx": "twice"},
	"rose": {"n": "Rose", "a": 2, "h": 3, "fx": "rose"},
	"flytrap": {"n": "Flytrap", "a": 3, "h": 2, "fx": "first"},
	"daisy": {"n": "Daisy", "a": 1, "h": 4},
	"nightshade": {"n": "Nightshade", "a": 3, "h": 3, "fx": "nsh"},
	"snowdrop": {"n": "Snowdrop", "a": 1, "h": 3, "fx": "snow"},
	"amp_lily": {"n": "Amp Lily", "fl": "amp"},
	"requiem_orchid": {"n": "Requiem Orchid", "fl": "req"},
	"hush_tulip": {"n": "Hush Tulip", "fl": "hush"},
	"riot_poppy": {"n": "Riot Poppy", "fl": "riot"},
	"ballad_iris": {"n": "Ballad Iris", "fl": "ballad"},
}

## New plant dict from PLANTS, with every key the rules read filled in.
static func make_plant(species: String, uid: int) -> Dictionary:
	var d: Dictionary = PLANTS[species]
	return {"u": uid, "n": d.n, "a": int(d.get("a", 0)), "h": int(d.get("h", 0)),
		"st": 0, "aa": 0, "ah": 0, "th": int(d.get("th", 0)), "fx": String(d.get("fx", "")),
		"fl": String(d.get("fl", "")), "scar": false, "poi": false, "sp": species}

static func _fl(p) -> String:
	return String(p.get("fl", "")) if p != null else ""

## Flower buffs for a side's lane: [atk, hp] (grey-box laneBuff).
static func lane_buff(side: Dictionary, l: int) -> Array:
	var a := 0
	var h := 0
	for p in side.g[l]:
		if p == null:
			continue
		match _fl(p):
			"amp": a += 1
			"riot":
				a += 2
				h -= 1
			"hush": h += 2
			"ballad":
				a += 1
				h += 1
	return [a, h]

## JS Math.round: halves round up (all values here are positive).
static func _jround(x: float) -> int:
	return int(floor(x + 0.5))

## Showdown stats of a fighter at lane l, row r, or {} for an empty square or a flower.
static func stats(side: Dictionary, l: int, r: int) -> Dictionary:
	var p = side.g[l][r]
	if p == null or _fl(p) != "":
		return {}
	var b := lane_buff(side, l)
	var st: int = int(p.st)
	var a: int = _jround(float(p.a) * M[st]) + int(p.get("aa", 0)) + int(b[0])
	var h: int = _jround(float(p.h) * M[st]) + int(p.get("ah", 0)) + int(b[1])
	if String(p.get("fx", "")) == "rose":
		for k in 3:
			var q = side.g[l][k]
			if k != r and q != null and _fl(q) == "":
				a += 1
	return {"a": maxi(0, a), "h": maxi(1, h)}

## Fighters in a lane, front row first (flowers skipped).
static func fighters(side: Dictionary, l: int) -> Array:
	var out := []
	for r in 3:
		var p = side.g[l][r]
		if p != null and _fl(p) == "":
			var t := stats(side, l, r)
			out.append({"u": p.u, "n": p.n, "a": t.a, "h": t.h, "th": int(p.get("th", 0)),
				"fx": String(p.get("fx", "")), "scar": bool(p.get("scar", false)),
				"poi": bool(p.get("poi", false)), "st": int(p.st), "r": r})
	return out

static func has_req(side: Dictionary, l: int) -> bool:
	for p in side.g[l]:
		if _fl(p) == "req":
			return true
	return false

static func _nh(x: Dictionary) -> int:
	return 2 if x.fx == "twice" else 1

static func _dmg(x: Dictionary) -> int:
	return int(x.a) * _nh(x)

static func _strike(x: Dictionary, y: Dictionary) -> void:
	y.h -= _dmg(x)
	x.h -= int(y.th) * _nh(x)

## Deterministic lane fight (grey-box laneFight).
## Returns {"res": 0 me wins / 1 rival wins / 2 tie, "frames": Array, "A": Array, "B": Array}.
## frames (only when anim): {"A": [{u,h}], "B": [{u,h}], "m": String} after each exchange; the first has m "".
static func lane_fight(l: int, me: Dictionary, ri: Dictionary, anim: bool = false) -> Dictionary:
	var A := fighters(me, l)
	var B := fighters(ri, l)
	var fr := []
	for pair in [[A, me, ri], [B, ri, me]]:
		var X: Array = pair[0]
		var own: Dictionary = pair[1]
		var foe: Dictionary = pair[2]
		for f in X:
			if own.get("circle", false):
				if f.scar:
					f.a *= 2
				else:
					f.a += 1
			if foe.get("rot", false) and f.poi:
				f.h = int(ceil(f.h / 2.0))
				f.a = int(floor(f.a / 2.0))
	var req := [has_req(me, l), has_req(ri, l)]
	if anim:
		fr.append(_snap(A, B, ""))
	var ex := 0
	while A.size() > 0 and B.size() > 0 and ex < MAX_EXCHANGES:
		ex += 1
		var a: Dictionary = A[0]
		var b: Dictionary = B[0]
		var m := ""
		if a.fx == "first" and b.fx != "first":
			_strike(a, b)
			if b.h > 0:
				_strike(b, a)
			m = a.n + " strikes first"
		elif b.fx == "first" and a.fx != "first":
			_strike(b, a)
			if a.h > 0:
				_strike(a, b)
			m = b.n + " strikes first"
		else:
			var da := _dmg(a)
			var db := _dmg(b)
			b.h -= da
			a.h -= int(b.th) * _nh(a)
			a.h -= db
			b.h -= int(a.th) * _nh(b)
			m = a.n + " and " + b.n + " clash"
		for k in 2:
			var X: Array = A if k == 0 else B
			var f: Dictionary = X[0]
			if f.h <= 0:
				if req[k]:
					req[k] = false
					f.h = 1
					m += ", Requiem keeps " + f.n + " up"
				else:
					X.pop_front()
					m += ", " + f.n + " falls"
			else:
				if f.fx == "grow":
					f.a += 1
				if f.fx == "heal":
					f.h += 1
		if anim:
			fr.append(_snap(A, B, m))
	var res := 2
	if A.size() > 0 and B.size() == 0:
		res = 0
	elif B.size() > 0 and A.size() == 0:
		res = 1
	if res == 2 and A.size() > 0 and B.size() > 0:
		var ta := 0
		var tb := 0
		for x in A: ta += int(x.h)
		for x in B: tb += int(x.h)
		res = 0 if ta > tb else (1 if tb > ta else 2)
	return {"res": res, "frames": fr, "A": A, "B": B}

static func _snap(A: Array, B: Array, m: String) -> Dictionary:
	var sa := []
	var sb := []
	for x in A: sa.append({"u": x.u, "h": x.h})
	for x in B: sb.append({"u": x.u, "h": x.h})
	return {"A": sa, "B": sb, "m": m}

## Lane forecast for the setup bar (grey-box predict): per lane {res, m: [atk, hp], r: [atk, hp]}.
static func predict(me: Dictionary, ri: Dictionary) -> Array:
	var out := []
	for l in 5:
		var f := lane_fight(l, me, ri, false)
		out.append({"res": f.res, "m": _sum(me, l), "r": _sum(ri, l)})
	return out

static func _sum(side: Dictionary, l: int) -> Array:
	var t := [0, 0]
	for x in fighters(side, l):
		t[0] += int(x.a)
		t[1] += int(x.h)
	return t

## Whole showdown: lanes won each side, ties, and the per-lane results.
## Overgod: a God (st 5) on the Altar square (lane alt, row 2) that is still standing
## when its lane ends wins the match outright (grey-box showdown).
static func showdown(me: Dictionary, ri: Dictionary, alt: int) -> Dictionary:
	var lanes := []
	var won := [0, 0]
	var og := [false, false]
	for l in 5:
		var f := lane_fight(l, me, ri, false)
		lanes.append(f)
		if f.res < 2:
			won[f.res] += 1
		if l == alt:
			for k in 2:
				var side: Dictionary = me if k == 0 else ri
				var ap = side.g[alt][2]
				if ap != null and _fl(ap) == "" and int(ap.st) == 5:
					for x in (f.A if k == 0 else f.B):
						if x.u == ap.u:
							og[k] = true
	var winner := 2
	if og[0] and not og[1]:
		winner = 0
	elif og[1] and not og[0]:
		winner = 1
	elif won[0] != won[1]:
		winner = 0 if won[0] > won[1] else 1
	else:
		var ta := 0
		var tb := 0
		for f in lanes:
			for x in f.A: ta += int(x.h)
			for x in f.B: tb += int(x.h)
		winner = 0 if ta > tb else (1 if tb > ta else 2)
	return {"winner": winner, "won": won, "overgod": og, "lanes": lanes}
