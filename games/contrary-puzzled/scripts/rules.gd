extends RefCounted
## Contrary Puzzled rules. Pure logic, no drawing: the screen, the solver and the tests all use this.
##
## Hornwall will not stand next to a small thing, not even diagonally (Chebyshev distance 1).
## Big things are fine. Turn order: Hornwall acts, then every small thing moves in list order,
## then, if a small thing ended up next to him, he panics and backs off the way he came until
## he is clear. If he can't get clear, he freezes and the room must be undone or restarted.

const STATIC := ["crumb", "button", "pebble", "thimble"]
const MOVING := ["ant", "ladybug", "moth"]
const DIRS := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]

var w := 0
var h := 0
var walls := {}     # Vector2i -> true (also the void around a room)
var exit_pos := Vector2i(-1, -1)
var hero := Vector2i.ZERO
var facing := Vector2i(0, 1)
var crates := {}    # Vector2i -> covered small kind, or ""
var jars := {}      # Vector2i -> captured small kind, or ""
var lamps := {}     # Vector2i -> lit (bool)
var smalls: Array = []  # [{kind, pos: Vector2i, dir: Vector2i}]
var state := "play" # play | won | frozen
var moves := 0
var dark := false  # Wellbreaker's Night: scared of the dark (needs a lit lamp within 2), not of small things
const LIGHT := 2
var brave := false  # Brave Face assist: diagonals stop scaring him (fear only straight up, down, left, right)


static func from_rows(rows: Array) -> RefCounted:
	var b = load("res://scripts/rules.gd").new()
	b.h = rows.size()
	for y in rows.size():
		var row: String = rows[y]
		b.w = maxi(b.w, row.length())
		for x in row.length():
			var p := Vector2i(x, y)
			match row[x]:
				"#", " ": b.walls[p] = true
				"H": b.hero = p
				"W":
					b.hero = p
					b.dark = true
				"E": b.exit_pos = p
				"C": b.crates[p] = ""
				"J": b.jars[p] = ""
				"L": b.lamps[p] = true
				"U": b.lamps[p] = false
				"c": b.smalls.append({"kind": "crumb", "pos": p, "dir": Vector2i.ZERO})
				"b": b.smalls.append({"kind": "button", "pos": p, "dir": Vector2i.ZERO})
				"p": b.smalls.append({"kind": "pebble", "pos": p, "dir": Vector2i.ZERO})
				"t": b.smalls.append({"kind": "thimble", "pos": p, "dir": Vector2i.ZERO})
				">": b.smalls.append({"kind": "ant", "pos": p, "dir": Vector2i(1, 0)})
				"<": b.smalls.append({"kind": "ant", "pos": p, "dir": Vector2i(-1, 0)})
				"^": b.smalls.append({"kind": "ant", "pos": p, "dir": Vector2i(0, -1)})
				"v": b.smalls.append({"kind": "ant", "pos": p, "dir": Vector2i(0, 1)})
				"o": b.smalls.append({"kind": "ladybug", "pos": p, "dir": Vector2i.ZERO})
				"m": b.smalls.append({"kind": "moth", "pos": p, "dir": Vector2i.ZERO})
	for i in b.smalls.size():
		b.smalls[i]["id"] = i
	for y in b.h:
		for x in b.w:
			if x >= (rows[y] as String).length():
				b.walls[Vector2i(x, y)] = true
	return b


# ---------- snapshots (undo, solver) ----------

func snapshot() -> Dictionary:
	var s: Array = []
	for m in smalls:
		s.append(m.duplicate())
	return {"hero": hero, "facing": facing, "crates": crates.duplicate(), "jars": jars.duplicate(),
		"lamps": lamps.duplicate(), "smalls": s, "state": state, "moves": moves}


func restore(d: Dictionary) -> void:
	hero = d.hero; facing = d.facing; state = d.state; moves = d.moves
	crates = d.crates.duplicate(); jars = d.jars.duplicate(); lamps = d.lamps.duplicate()
	smalls = []
	for m in d.smalls:
		smalls.append(m.duplicate())


func clone() -> RefCounted:
	var b = load("res://scripts/rules.gd").new()
	b.w = w; b.h = h; b.walls = walls; b.exit_pos = exit_pos; b.brave = brave; b.dark = dark
	b.restore(snapshot())
	return b


func key() -> String:
	var parts := PackedStringArray([str(hero.x), str(hero.y), state])
	for p in crates: parts.append("C%d,%d%s" % [p.x, p.y, crates[p]])
	for p in jars: parts.append("J%d,%d%s" % [p.x, p.y, jars[p]])
	for p in lamps: parts.append("L%d,%d%d" % [p.x, p.y, int(lamps[p])])
	for m in smalls: parts.append("%s%d,%d,%d,%d" % [m.kind[0], m.pos.x, m.pos.y, m.dir.x, m.dir.y])
	return ",".join(parts)


# ---------- queries ----------

func small_at(p: Vector2i) -> int:
	for i in smalls.size():
		if smalls[i].pos == p:
			return i
	return -1


func is_wall(p: Vector2i) -> bool:
	return p.x < 0 or p.y < 0 or p.x >= w or p.y >= h or walls.has(p)


func lit(p: Vector2i) -> bool:
	## Dark mode: a lit lamp within LIGHT squares, not smothered by a moth sitting beside it.
	if p == exit_pos:
		return true
	for l in lamps:
		if lamps[l] and maxi(absi(l.x - p.x), absi(l.y - p.y)) <= LIGHT:
			var smothered := false
			for m in smalls:
				if m.kind == "moth" and maxi(absi(m.pos.x - l.x), absi(m.pos.y - l.y)) <= 1:
					smothered = true
			if not smothered:
				return true
	return false


func feared_by(p: Vector2i) -> Array:
	## Every small thing within one step of p, diagonals included.
	var out: Array = []
	if dark:
		return out
	for m in smalls:
		var d: Vector2i = m.pos - p
		if absi(d.x) <= 1 and absi(d.y) <= 1 and not (brave and absi(d.x) + absi(d.y) == 2):
			out.append(m)
	return out


func feared(p: Vector2i) -> bool:
	if dark:
		return not lit(p)
	return not feared_by(p).is_empty()


func dread(p: Vector2i) -> int:
	## Distance to the nearest small thing (Chebyshev), for the shiver animation. 99 if none.
	if dark:
		return 1 if not lit(p) else 99
	var best := 99
	for m in smalls:
		var d: Vector2i = m.pos - p
		best = mini(best, maxi(absi(d.x), absi(d.y)))
	return best


# ---------- the hero's turn ----------

func step(dir: Vector2i) -> Dictionary:
	## dir == ZERO waits a turn. Returns {ok, events: [{type, ...}]}. ok=false means nothing happened
	## (no turn spent): a wall, a refusal, or the room is over.
	var ev: Array = []
	if state != "play":
		return {"ok": false, "events": ev}
	var before := snapshot()
	if dir != Vector2i.ZERO:
		facing = dir
		var t := hero + dir
		if is_wall(t):
			return {"ok": false, "events": [{"type": "bump", "at": t}]}
		if lamps.has(t):
			lamps[t] = not lamps[t]
			ev.append({"type": "lamp", "at": t, "lit": lamps[t]})
		elif crates.has(t) or jars.has(t):
			var res := _push(t, dir, ev)
			if not res:
				restore(before)
				return {"ok": false, "events": ev}
			hero = t
			ev.append({"type": "move", "to": hero})
		else:
			if small_at(t) >= 0 and dark:
				return {"ok": false, "events": [{"type": "bump", "at": t}]}
			if small_at(t) >= 0:
				return {"ok": false, "events": [{"type": "refuse", "at": t, "why": feared_by(t)}]}
			hero = t
			ev.append({"type": "move", "to": hero})
		if feared(hero):
			var why := feared_by(hero)
			restore(before)
			facing = dir
			return {"ok": false, "events": [{"type": "refuse", "at": t, "why": why}]}
	else:
		ev.append({"type": "wait"})
	moves += 1
	if hero == exit_pos:
		state = "won"
		ev.append({"type": "won"})
		return {"ok": true, "events": ev}
	_smalls_move(ev)
	if feared(hero):
		_panic(-facing, ev)
	return {"ok": true, "events": ev}


func _push(t: Vector2i, dir: Vector2i, ev: Array) -> bool:
	var beyond := t + dir
	if jars.has(t) and jars[t] != "":
		ev.append({"type": "untouchable", "at": t, "kind": jars[t]})
		return false
	if is_wall(beyond) or crates.has(beyond) or jars.has(beyond) or lamps.has(beyond) or beyond == exit_pos:
		ev.append({"type": "bump", "at": beyond})
		return false
	var si := small_at(beyond)
	if crates.has(t):
		var covered: String = crates[t]
		if si >= 0 and smalls[si].kind not in STATIC:
			ev.append({"type": "bump", "at": beyond})
			return false
		crates.erase(t)
		if covered != "":
			smalls.append({"kind": covered, "pos": t, "dir": Vector2i.ZERO, "id": 1000 + t.x * 64 + t.y})
			ev.append({"type": "uncover", "at": t, "kind": covered})
		var under := ""
		if si >= 0:
			under = smalls[si].kind
			smalls.remove_at(si)
			ev.append({"type": "cover", "at": beyond, "kind": under})
		crates[beyond] = under
		ev.append({"type": "push", "what": "crate", "from": t, "to": beyond})
	else:
		jars.erase(t)
		var caught := ""
		if si >= 0:
			caught = smalls[si].kind
			smalls.remove_at(si)
			ev.append({"type": "jarred", "at": beyond, "kind": caught})
		jars[beyond] = caught
		ev.append({"type": "push", "what": "jar", "from": t, "to": beyond})
	return true


func _blocked_for_small(p: Vector2i) -> bool:
	return is_wall(p) or lamps.has(p) or crates.has(p) or (jars.has(p) and jars[p] != "") \
		or p == hero or small_at(p) >= 0


func _smalls_move(ev: Array) -> void:
	var i := 0
	while i < smalls.size():
		var m: Dictionary = smalls[i]
		var from: Vector2i = m.pos
		var to := from
		match m.kind:
			"ant":
				to = _try(from, m.dir)
				if to == from:
					m.dir = -m.dir
					to = _try(from, m.dir)
			"ladybug":
				to = _toward(from, hero)
			"moth":
				var lamp := _nearest_lit(from)
				if lamp.x >= 0:
					if maxi(absi(lamp.x - from.x), absi(lamp.y - from.y)) > 1:
						to = _toward(from, lamp)
				else:
					to = _toward(from, hero)
		if to != from:
			if jars.has(to):
				jars[to] = m.kind
				smalls.remove_at(i)
				ev.append({"type": "crawl", "kind": m.kind, "from": from, "to": to})
				ev.append({"type": "jarred", "at": to, "kind": m.kind})
				continue
			m.pos = to
			ev.append({"type": "crawl", "kind": m.kind, "from": from, "to": to})
		i += 1


func _try(from: Vector2i, d: Vector2i) -> Vector2i:
	if d == Vector2i.ZERO:
		return from
	return from if _blocked_for_small(from + d) else from + d


func _toward(from: Vector2i, target: Vector2i) -> Vector2i:
	var d := target - from
	if d == Vector2i.ZERO:
		return from
	var sx := Vector2i(signi(d.x), 0)
	var sy := Vector2i(0, signi(d.y))
	var first := sx if absi(d.x) >= absi(d.y) else sy
	var second := sy if first == sx else sx
	var to := _try(from, first)
	if to == from:
		to = _try(from, second)
	return to


func _nearest_lit(from: Vector2i) -> Vector2i:
	var best := Vector2i(-1, -1)
	var bd := 1 << 20
	var keys := lamps.keys()
	keys.sort_custom(func(a, b): return a.y < b.y or (a.y == b.y and a.x < b.x))
	for p in keys:
		if lamps[p]:
			var dd: int = absi(p.x - from.x) + absi(p.y - from.y)
			if dd < bd:
				bd = dd
				best = p
	return best


func _panic(flee: Vector2i, ev: Array) -> void:
	var path: Array = [hero]
	var scared_of := feared_by(hero)
	while feared(hero):
		var n := hero + flee
		if flee == Vector2i.ZERO or is_wall(n) or crates.has(n) or jars.has(n) or lamps.has(n) or small_at(n) >= 0:
			state = "frozen"
			ev.append({"type": "frozen", "at": hero, "why": scared_of})
			return
		hero = n
		path.append(hero)
		if hero == exit_pos:
			state = "won"
			ev.append({"type": "panic", "path": path, "why": scared_of})
			ev.append({"type": "won"})
			return
	ev.append({"type": "panic", "path": path, "why": scared_of})
