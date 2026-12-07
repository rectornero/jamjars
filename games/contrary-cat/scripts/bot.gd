extends RefCounted
## The cat bot (sim harness and "Watch a Lazy Day"). Reasonably smart:
## goes for the nearest Want it can finish, steps onto forbidden things only when Ines can't see
## or can't reach it in time, hops down when chased, uses the front-door meow, swats lids open,
## and when Ines camps in a Want's room, meows from far away to pull her out.
const D := preload("res://scripts/data.gd")
const DIRS := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]

static var noise := 0.0   # chance of a random dawdle each turn (sim varies play with it)
static var rng := RandomNumberGenerator.new()
static var last_want := ""
static var focus := ""    # sim only: chase just this Want
const PREP := {"keyboard": ["call"], "laptop": ["work", "call"], "laundry": ["laundry"], "lap": ["read", "tv"],
	"vacuum": ["vacuum"], "chair": ["work", "call"], "sun": [], "stare": []}   # sticks with its current target (no dithering)


static func choose(h) -> Array:
	var s: Dictionary = h.s
	if noise > 0.0 and rng.randf() < noise and s.mode != "chase":
		var d: Vector2i = DIRS[rng.randi() % 4]
		if h.cat_can(s.cat + d) and not h.forbidden(s.cat + d):
			return ["move", d]
		return ["loaf"]
	# Being chased on something forbidden: unless a Want finishes this turn, hop down.
	if s.mode == "chase" and h.forbidden(s.cat):
		if not _finishes_now(h):
			var safe := _step_to(h, s.cat, func(p): return not h.forbidden(p), false)
			if not safe.is_empty():
				return safe
	# Door Want: after the meow, walk off.
	if s.mode == "answer" and s.door_call:
		return _walk(h, func(p): return h.man(p, D.DOOR_TILE) >= 4, false)
	var best := []
	var best_len := 999
	var cand := {}
	for w in s.wants:
		if s.done.get(w, false) or (focus != "" and w != focus):
			continue
		var st: String = h.want_state(w)
		var d: Dictionary = D.WANTS[w]
		if st == "wait":
			# Planning: if the stop that opens this Want is now or next, wait close by (off forbidden tiles).
			var opener: Array = PREP.get(w, [])
			var nxt: int = s.stop + 1
			var soon: bool = opener.is_empty() or opener.has(h.stop_id()) or (nxt < s.stops.size() and opener.has(s.stops[nxt]) and s.turn + 8 >= D.STOP_TIMES[nxt])
			if opener.is_empty() and d.get("cond", "") == "dark" and s.turn + 3 < D.EVENING:
				soon = false
			if w == "sun" and (s.turn >= D.SUN.x or s.turn + 4 < D.SUN.x):
				soon = false
			if soon:
				var spots: Array = []
				for t in _prep_tiles(h, w):
					for dd in DIRS:
						var q: Vector2i = t + dd
						if h.cat_can(q) and not h.forbidden(q) and (opener.is_empty() or not h.rude(w) or h.man(q, D.STOPS[opener[0]].at) >= 2):
							spots.append(q)
				if spots.has(s.cat):
					if best.is_empty():
						best = ["loaf", Vector2i.ZERO, w]
						best_len = 50
					continue
				var pp := _path(h, s.cat, spots, false)
				if pp.is_empty() and h.door_closed() and not spots.is_empty() and h.room_of(spots[0]) == "bedroom" and h.room_of(s.cat) != "bedroom":
					# the bedroom door is shut: wait by it and slip in behind her
					var by := D.BEDROOM_DOOR + Vector2i.UP
					if s.cat == by:
						if best.is_empty():
							best = ["loaf", Vector2i.ZERO, w]
							best_len = 50
						continue
					pp = _path(h, s.cat, [by], false)
				if not pp.is_empty():
					cand[w] = ["move", pp[0] - s.cat, w]
				if not pp.is_empty() and pp.size() + 10 < best_len:
					best_len = pp.size() + 10
					best = ["move", pp[0] - s.cat, w]
			continue
		var act := []
		match d.kind:
			"sit":
				if d.tiles.has(s.cat) and st == "open":
					return ["loaf"]
				if st == "closed":
					for t in d.tiles:
						if h.man(s.cat, t) <= 1 and _safe_to_be_loud(h):
							return ["swat"]
				if _risky(h, d.tiles[0], h.need(w)) and h.rude(w):
					continue
				var p := _path(h, s.cat, d.tiles, true)
				if p.is_empty():
					continue
				cand[w] = ["move", p[0] - s.cat, w]
				var score: int = p.size() - (12 if d.has("cond") else 0) - (6 if w == last_want else 0)
				if score < best_len:
					best_len = score
					best = ["move", p[0] - s.cat, w]
			"swat":
				var t: Vector2i = D.CUP_TILE if d.target == "cup" else D.PLANT_TILE
				if h.man(s.cat, t) <= 1:
					return ["swat"]
				var goals: Array = []
				for dd in DIRS:
					if h.cat_can(t + dd) and not h.forbidden(t + dd):
						goals.append(t + dd)
				var p := _path(h, s.cat, goals, false)
				if not p.is_empty():
					cand[w] = ["move", p[0] - s.cat, w]
				var sc: int = p.size() - (6 if w == last_want else 0)
				if not p.is_empty() and sc < best_len:
					best_len = sc
					best = ["move", p[0] - s.cat, w]
			"door":
				if s.turn < s.meow_ignore_until or s.mode != "routine" or (h.stop_id() == "call" and s.arrived):
					continue
				if s.cat == D.DOOR_TILE + Vector2i.LEFT:
					return ["meow"]
				var p := _path(h, s.cat, [D.DOOR_TILE + Vector2i.LEFT], false)
				if not p.is_empty():
					cand[w] = ["move", p[0] - s.cat, w]
				var sc: int = p.size() - (6 if w == last_want else 0)
				if not p.is_empty() and sc < best_len:
					best_len = sc
					best = ["move", p[0] - s.cat, w]
			"shadow", "lap", "vacuum", "doorway":
				var goals: Array = []
				if d.kind == "shadow":
					var r: String = h.room_of(s.ines)
					if r != "" and s.arrived:
						var rr: Rect2i = D.ROOMS[r]
						for y in range(rr.position.y, rr.end.y):
							for x in range(rr.position.x, rr.end.x):
								if h.shadow(Vector2i(x, y)):
									goals.append(Vector2i(x, y))
				elif d.kind == "doorway":
					for p in h.preview(8):
						if h.ch(p) == "=" or h.ch(p) == "d":
							goals.append(p)
							break
				else:
					for dd in DIRS:
						goals.append(s.ines + dd)
				if goals.has(s.cat):
					return ["loaf"]
				var p := _path(h, s.cat, goals, false)
				if not p.is_empty():
					cand[w] = ["move", p[0] - s.cat, w]
				var sc: int = p.size() - 12 - (6 if w == last_want else 0)
				if not p.is_empty() and sc < best_len:
					best_len = sc
					best = ["move", p[0] - s.cat, w]
			"psst":
				# stay far from her and out of her room
				if h.man(s.cat, s.ines) <= 5 or h.room_of(s.cat) == h.room_of(s.ines):
					return _walk(h, func(p): return h.man(p, s.ines) >= 7 and h.room_of(p) != h.room_of(s.ines), false)
	# Commit: keep going for the Want it was already after, while it's still reachable.
	if cand.has(last_want):
		best = cand[last_want]
	if best.is_empty():
		# The bedroom door is shut and a Want is behind it: go scratch it.
		if h.door_closed() and h.room_of(s.cat) != "bedroom" and s.mode == "routine":
			for w in s.wants:
				if s.done.get(w, false) or h.want_state(w) == "wait" or (focus != "" and w != focus):
					continue
				var tl: Array = D.WANTS[w].get("tiles", [])
				if not tl.is_empty() and h.room_of(tl[0]) == "bedroom" and h.room_of(s.ines) != "bedroom":
					if h.man(s.cat, D.BEDROOM_DOOR) == 1:
						return ["swat"]
					var pd := _path(h, s.cat, [D.BEDROOM_DOOR + Vector2i.UP], false)
					if not pd.is_empty():
						return ["move", pd[0] - s.cat]
		# A rude Want is blocked by Ines camping in its room: pull her out with a meow from far away.
		if s.mode == "routine" and s.turn >= s.meow_ignore_until and not (h.stop_id() in ["call", "bed"]):
			for w in s.wants:
				if s.done.get(w, false) or h.want_state(w) != "open" or D.WANTS[w].kind != "sit" or (focus != "" and w != focus):
					continue
				if h.room_of(D.WANTS[w].tiles[0]) == h.room_of(s.ines):
					if h.man(s.cat, s.ines) >= 8:
						return ["meow"]
		return ["loaf"]
	last_want = best[2]
	if best[0] == "loaf":
		return ["loaf"]
	return [best[0], best[1]]


## Would she see me on tile t and reach me before I finish `need` turns there?
static func _risky(h, t: Vector2i, need: int) -> bool:
	var s: Dictionary = h.s
	if h.stop_id() == "bed" and s.arrived:
		return false
	var r: String = h.room_of(s.ines)
	var seen: bool = h.man(t, s.ines) <= 1 or (r != "" and h.room_of(t) == r and h.lit(r) and not h.shadow(t))
	if not seen:
		# she may walk in: risky if her next steps enter that room
		for p in h.preview(6):
			if h.room_of(p) == h.room_of(t) and h.room_of(t) != "":
				return true
		return false
	var path: Array = h.ines_path(t)
	var dist: int = path.size() if not path.is_empty() else 99
	if h.man(s.ines, t) <= 1:
		dist = 0
	return dist < need


static func _prep_tiles(h, w: String) -> Array:
	var d: Dictionary = D.WANTS[w]
	if d.has("tiles"):
		return d.tiles
	var opener: Array = PREP.get(w, [])
	return [D.STOPS[opener[0]].at] if not opener.is_empty() else []


static func _safe_to_be_loud(h) -> bool:
	return h.man(h.s.cat, h.s.ines) >= 6


static func _finishes_now(h) -> bool:
	for w in h.s.wants:
		var d: Dictionary = D.WANTS[w]
		if not h.s.done.get(w, false) and d.kind == "sit" and d.tiles.has(h.s.cat) and h.want_state(w) == "open":
			if int(h.s.progress.get(w, 0)) + 1 >= h.need(w):
				return true
	return false


static func _walk(h, ok: Callable, allow_forbidden: bool) -> Array:
	var r := _step_to(h, h.s.cat, ok, allow_forbidden)
	return ["loaf"] if r.is_empty() else r


## One step toward the nearest tile where ok(p) is true.
static func _step_to(h, from: Vector2i, ok: Callable, allow_forbidden: bool) -> Array:
	var prev := {from: from}
	var q: Array = [from]
	while not q.is_empty():
		var p: Vector2i = q.pop_front()
		if p != from and ok.call(p):
			var c := p
			while prev[c] != from:
				c = prev[c]
			return ["move", c - from]
		for d in DIRS:
			var n: Vector2i = p + d
			if prev.has(n) or not h.cat_can(n) or (h.forbidden(n) and not allow_forbidden):
				continue
			prev[n] = p
			q.append(n)
	return []


static func _path(h, from: Vector2i, goals: Array, goal_may_be_forbidden: bool) -> Array:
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
		for d in DIRS:
			var n: Vector2i = p + d
			if prev.has(n) or not h.cat_can(n):
				continue
			if h.forbidden(n) and not (gs.has(n) and goal_may_be_forbidden):
				continue
			prev[n] = p
			q.append(n)
	return []
