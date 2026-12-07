extends RefCounted
## A simple cat bot: walks to the nearest open Want, swats what needs swatting, meows at the door.
const D := preload("res://scripts/data.gd")

static func choose(h) -> Array:
	var s: Dictionary = h.s
	# Door want: meow beside the door, then walk off.
	if s.wants.has("door") and not s.done.get("door", false):
		if s.mode == "answer" and s.door_call:
			return _walk(h, [Vector2i(14, 10)])
	var best := []
	var best_len := 999
	for w in s.wants:
		if s.done.get(w, false):
			continue
		var st: String = h.want_state(w)
		var d: Dictionary = D.WANTS[w]
		var goals: Array = []
		if d.kind == "sit" and (st == "open" or st == "closed"):
			if d.tiles.has(s.cat) and st == "open":
				return ["loaf"]
			goals = d.tiles
		elif d.kind == "swat" and st == "open":
			var t: Vector2i = D.CUP_TILE if d.target == "cup" else D.PLANT_TILE
			if h.man(s.cat, t) <= 1:
				return ["swat"]
			goals = [t + Vector2i.DOWN, t + Vector2i.LEFT]
		elif d.kind == "door" and s.turn >= s.meow_ignore_until and s.mode == "routine":
			if h.man(s.cat, D.DOOR_TILE) <= 1:
				return ["meow"]
			goals = [Vector2i(20, 9)]
		if st == "closed":
			for t in d.tiles:
				if h.man(s.cat, t) <= 1:
					return ["swat"]
		if goals.is_empty():
			continue
		var p := _path(h, s.cat, goals)
		if not p.is_empty() and p.size() < best_len:
			best_len = p.size()
			best = ["move", p[0] - s.cat]
	if best.is_empty():
		return ["loaf"]
	return best

static func _walk(h, goals: Array) -> Array:
	var p := _path(h, h.s.cat, goals)
	return ["loaf"] if p.is_empty() else ["move", p[0] - h.s.cat]

static func _path(h, from: Vector2i, goals: Array) -> Array:
	var gs := {}
	for g in goals:
		gs[g] = true
	var prev := {from: from}
	var q: Array = [from]
	while not q.is_empty():
		var p: Vector2i = q.pop_front()
		if gs.has(p) and p != from:
			var out: Array = []
			var c := p
			while c != from:
				out.push_front(c)
				c = prev[c]
			return out
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n: Vector2i = p + d
			if prev.has(n):
				continue
			var ok: bool = (h.cat_can(n) and not h.forbidden(n)) or gs.has(n) and h.cat_can(n)
			if not ok:
				continue
			prev[n] = p
			q.append(n)
	return []
