extends RefCounted
## The rules of All Aboard, with no drawing, so the sim bot can play thousands of runs headless.

const D := preload("res://scripts/data.gd")
const NICE := [0.0, 5.0, 10.0, 20.0, 25.0, 50.0, 75.0, 100.0, 150.0, 200.0, 250.0, 300.0, 400.0, 500.0, 750.0, 1000.0, 1250.0, 1500.0, 2000.0, 2500.0]

var map_i := 0
var wave_i := -1
var path := PackedVector2Array()
var seg_len := PackedFloat32Array()
var total_len := 0.0
var crew := {}
var fauna: Array = []
var queue: Array = []
var wave_time := 0.0
var wave_active := false
var favours := D.START_FAVOURS
var aboard := 0
var aboard_by := {}           # kind -> how many moved in (the guest list)
var map_slow := 0.0           # Lamp Oil find: shining creatures walk slower for one map
var only_map := -1            # Shore leave: play one map, then the run ends
var met := 0
var mess := 0
var shine_mult := 1.0
var leech_calmed := false
var leech_met := false
var over := false
var won := false
var map_done := false
var events: Array = []
var _uid := 0
var rng := RandomNumberGenerator.new()


func _init(difficulty := "standard", seed_value := 1, single_map := -1) -> void:
	shine_mult = D.DIFFICULTY[difficulty].shine
	rng.seed = seed_value
	for id in D.CREW_ORDER:
		crew[id] = {"id": id, "hired": false, "placed": false, "pos": Vector2.ZERO, "lvl": 0, "cd": 0.5,
			"idle": 0.0, "inactive": 0.0, "beam": -1, "drained": false, "buffed": false, "acts": 0, "habit": ""}
	only_map = single_map
	if single_map > 0:
		favours += int(D.SHORE_FAVOURS[single_map])   # stands in for the favours earned on the maps before it
	start_map(max(0, single_map))


func start_map(i: int) -> void:
	map_i = i
	wave_i = -1
	map_slow = 0.0
	map_done = false
	wave_active = false
	fauna.clear()
	queue.clear()
	path = PackedVector2Array(D.MAPS[i].path)
	seg_len = PackedFloat32Array()
	total_len = 0.0
	for k in range(path.size() - 1):
		var l := path[k].distance_to(path[k + 1])
		seg_len.append(l)
		total_len += l
	for id in crew:
		crew[id].placed = false   # the crew come along to the next map and wait on the bench
		crew[id].beam = -1


func waves() -> Array:
	return D.MAPS[map_i].waves


func global_wave() -> int:
	var g := 0
	for k in range(map_i):
		g += D.MAPS[k].waves.size()
	return g + wave_i


func take_find(id: String) -> void:
	# a find on the road between maps (call after start_map)
	match id:
		"jam": favours += 60
		"pearl": mess = max(0, mess - 5)
		"oil": map_slow = 0.12
	events.append({"type": "find", "id": id})


func shown_wave() -> int:
	# the wave number the player sees: within the map on Shore leave, across the run otherwise (1-based, 0 before the first)
	return (wave_i if only_map >= 0 else global_wave()) + 1


func shown_total() -> int:
	return waves().size() if only_map >= 0 else total_waves()


func total_waves() -> int:
	var g := 0
	for m in D.MAPS:
		g += m.waves.size()
	return g


func can_start_wave() -> bool:
	return not over and not wave_active and not map_done and wave_i + 1 < waves().size()


func start_wave() -> void:
	if not can_start_wave():
		return
	wave_i += 1
	wave_active = true
	wave_time = 0.0
	queue.clear()
	for g in waves()[wave_i]:
		for n in range(int(g[1])):
			queue.append({"t": float(g[3]) + n * float(g[2]), "kind": g[0]})
	queue.sort_custom(func(a, b): return a.t < b.t)
	events.append({"type": "wave", "n": global_wave() + 1})


func pos_at(d: float) -> Vector2:
	if d <= 0.0:
		return path[0]
	var acc := 0.0
	for k in range(seg_len.size()):
		if d <= acc + seg_len[k]:
			return path[k].lerp(path[k + 1], (d - acc) / seg_len[k])
		acc += seg_len[k]
	return path[path.size() - 1]


func dir_at(d: float) -> Vector2:
	var acc := 0.0
	for k in range(seg_len.size()):
		if d <= acc + seg_len[k]:
			return (path[k + 1] - path[k]).normalized()
		acc += seg_len[k]
	return Vector2.LEFT


func dist_to_path(p: Vector2) -> float:
	var best := INF
	for k in range(path.size() - 1):
		var q := Geometry2D.get_closest_point_to_segment(p, path[k], path[k + 1])
		best = min(best, p.distance_to(q))
	return best


func valid_spot(p: Vector2, ignore := "") -> bool:
	if p.y < D.PLAY_TOP + 20 or p.y > D.PLAY_BOTTOM or p.x < 24 or p.x > 1256:
		return false
	if dist_to_path(p) < D.PATH_CLEAR:
		return false
	for id in crew:
		var c = crew[id]
		if id != ignore and c.placed and c.pos.distance_to(p) < D.CREW_CLEAR:
			return false
	return true


func hire_cost(id: String) -> int:
	return 0 if crew[id].hired else int(D.CREW[id].cost)


func upgrade_cost(id: String) -> int:
	var c = crew[id]
	if c.lvl >= 2:
		return -1
	return int(D.CREW[id].up[c.lvl])


func place(id: String, p: Vector2) -> bool:
	var c = crew[id]
	if c.placed or not valid_spot(p, id):
		return false
	var cost := hire_cost(id)
	if favours < cost:
		return false
	favours -= cost
	c.hired = true
	c.placed = true
	c.pos = p
	c.cd = 0.6
	c.inactive = 0.0
	events.append({"type": "place", "id": id})
	return true


func move(id: String, p: Vector2) -> bool:
	var c = crew[id]
	if not c.placed or not valid_spot(p, id):
		return false
	var walk: float = c.pos.distance_to(p)
	c.pos = p
	c.inactive = clamp(walk / 220.0, 0.6, 3.0)   # they stroll; nobody here runs
	c.beam = -1
	events.append({"type": "move", "id": id})
	return true


func upgrade(id: String, habit := "pace") -> bool:
	var cost := upgrade_cost(id)
	if cost < 0 or favours < cost or not crew[id].hired:
		return false
	favours -= cost
	crew[id].lvl += 1
	if crew[id].lvl == 2:
		crew[id].habit = habit   # the last coax picks a habit: "reach" (+20% range) or "pace" (+25% speed)
	events.append({"type": "upgrade", "id": id, "lvl": crew[id].lvl})
	return true


func crew_range(id: String) -> float:
	var c = crew[id]
	return D.CREW[id].range[c.lvl] * (D.HABIT_REACH if c.habit == "reach" else 1.0)


func _spawn(kind: String) -> void:
	var f: Dictionary = D.FAUNA[kind]
	var mult := shine_mult * (1.0 + D.WAVE_GROWTH * global_wave())
	if f.get("boss", false):
		mult = sqrt(shine_mult)   # the Leech scales gently with the shift (v0.4: at full x1.2 it was unbeatable)
	_uid += 1
	var sh: float = round(f.shine * mult)
	fauna.append({"uid": _uid, "kind": kind, "d": 0.0, "shine": sh, "max": sh, "speed": f.speed * rng.randf_range(0.94, 1.06),
		"calm": false, "stop": 0.0, "rewinds": 0, "regen_wait": 0.0, "slow": 0.0, "sit_t": rng.randf_range(1.5, 3.0),
		"boss": f.get("boss", false), "pos": path[0], "hit_flash": 0.0})
	met += 1
	if kind == "leech":
		leech_met = true
		events.append({"type": "leech"})


func leech() -> Dictionary:
	for f in fauna:
		if f.boss and not f.calm:
			return f
	return {}


func _targets(c: Dictionary, rng_px: float) -> Array:
	var out := []
	for f in fauna:
		if not f.calm and f.pos.distance_to(c.pos) <= rng_px:
			out.append(f)
	return out


func _leader(list: Array) -> Dictionary:
	var best := {}
	for f in list:
		if best.is_empty() or f.d > best.d:
			best = f
	return best


func calm_hit(f: Dictionary, amount: float, src: String) -> void:
	if f.calm or amount <= 0.0:
		return
	if f.kind == "armadillo" and src != "laura":
		amount *= 0.5
	if f.kind == "drip" and src == "charlotte":
		amount *= 0.5
	f.shine = max(0.0, f.shine - amount)
	f.regen_wait = 1.5
	f.hit_flash = 0.15
	if f.shine <= 0.01:
		_calm(f, src)


func _calm(f: Dictionary, src: String) -> void:
	f.calm = true
	f.shine = 0.0
	f.stop = 0.0
	favours += int(D.FAUNA[f.kind].favours)
	events.append({"type": "calm", "uid": f.uid, "kind": f.kind, "src": src, "pos": f.pos})
	if f.boss:
		leech_calmed = true
		events.append({"type": "leech_calm", "pos": f.pos})


func laura_round(shine: float, cap: float) -> float:
	var target := 0.0
	for n in NICE:
		if n < shine - 0.01:
			target = n
	return min(shine - target, cap)


func tick(dt: float) -> void:
	if over:
		return
	if wave_active:
		wave_time += dt
		while not queue.is_empty() and queue[0].t <= wave_time:
			_spawn(queue.pop_front().kind)
	for f in fauna:
		f.slow = 0.0
		f.hit_flash = max(0.0, f.hit_flash - dt)
	_crew_tick(dt)
	_fauna_tick(dt)
	if over:
		return
	if wave_active and queue.is_empty() and fauna.is_empty():
		wave_active = false
		var bonus: int = D.WAVE_BONUS[0] + D.WAVE_BONUS[1] * global_wave()
		favours += bonus
		events.append({"type": "wave_done", "bonus": bonus})
		if wave_i + 1 >= waves().size():
			map_done = true
			if map_i + 1 >= D.MAPS.size() or only_map >= 0:
				over = true
				won = true
			events.append({"type": "map_done"})


func _crew_tick(dt: float) -> void:
	var lv := leech()
	var lucene = crew.lucene
	for id in crew:
		var c = crew[id]
		c.drained = false
		c.buffed = false
		c.beam = -1
		if not c.placed:
			continue
		if c.inactive > 0.0:
			c.inactive -= dt
			continue
		var stats: Dictionary = D.CREW[id]
		var L: int = c.lvl
		var rate := 1.0
		if id != "lucene" and lucene.placed and lucene.inactive <= 0.0 and lucene.pos.distance_to(c.pos) <= D.CREW.lucene.buff_range:
			rate *= 1.0 + D.CREW.lucene.buff[lucene.lvl]
			c.buffed = true
		if c.habit == "pace":
			rate *= D.HABIT_PACE
		if not lv.is_empty() and id != "charlotte" and lv.pos.distance_to(c.pos) <= 200.0:
			rate *= 0.5
			c.drained = true
		match id:
			"aria":
				for f in _targets(c, crew_range(id)):
					var s: float = stats.slow[L]
					if f.kind == "moth":
						s = min(0.85, s + 0.25)
					if f.boss:
						s *= 0.5
					f.slow = max(f.slow, s)
					calm_hit(f, stats.aura[L] * rate * dt, "aria")
					c.acts += 1
			"charlotte":
				var t := _leader(_targets(c, crew_range(id)))
				if not t.is_empty():
					var m := 1.5 if (lucene.placed and lucene.pos.distance_to(c.pos) <= D.CREW.lucene.buff_range) else 1.0
					if c.habit == "pace":
						m *= D.HABIT_PACE
					c.beam = t.uid
					calm_hit(t, stats.dps[L] * m * dt, "charlotte")
			_:
				var list := _targets(c, crew_range(id))
				if id == "zephir":
					list = list.filter(func(f): return f.rewinds < 2 and f.kind != "goat")
				if list.is_empty():
					if id == "nero":
						c.idle = min(c.idle + dt, 4.0)
					c.cd = max(c.cd - dt * rate, 0.0)
					continue
				c.cd -= dt * rate
				if c.cd > 0.0:
					continue
				c.cd = stats.period[L]
				var t := _leader(list)
				c.acts += 1
				if id == "mara":
					# the stomp: everyone close loses a little shine and stops, startled
					for f in list:
						f.stop = max(f.stop, 0.25 if f.boss else 0.5)
						calm_hit(f, stats.calm[L], "mara")
					events.append({"type": "act", "id": id, "uid": t.uid, "n": list.size()})
					continue
				match id:
					"nero":
						var amt: float = stats.calm[L] * (1.0 + c.idle / 4.0)
						c.idle = 0.0
						t.stop = max(t.stop, stats.stop * (0.4 if t.boss else 1.0))
						calm_hit(t, amt, "nero")
						events.append({"type": "act", "id": id, "uid": t.uid, "amount": amt})
					"laura":
						var cut := laura_round(t.shine, stats.cap[L])
						var before: float = t.shine
						calm_hit(t, cut, "laura")
						events.append({"type": "act", "id": id, "uid": t.uid, "from": before, "to": t.shine})
					"zephir":
						var back: float = stats.rewind[L] * (0.33 if t.boss else 1.0)
						t.d = max(0.0, t.d - back)
						t.rewinds += 1
						t.pos = pos_at(t.d)
						calm_hit(t, stats.calm[L], "zephir")
						events.append({"type": "act", "id": id, "uid": t.uid})
					"lucene":
						calm_hit(t, stats.calm[L], "lucene")
						events.append({"type": "act", "id": id, "uid": t.uid})


func _fauna_tick(dt: float) -> void:
	var gone := []
	for f in fauna:
		var sp: float = f.speed
		if f.calm:
			sp *= 1.7
		else:
			if f.kind == "jelly":
				f.regen_wait -= dt
				if f.regen_wait <= 0.0:
					f.shine = min(f.max, f.shine + 4.0 * dt)
			if f.kind == "slime":
				f.sit_t -= dt
				if f.sit_t <= 0.0:
					f.sit_t = rng.randf_range(2.6, 3.6)
					f.stop = max(f.stop, 0.7)
			if f.stop > 0.0:
				f.stop -= dt
				sp = 0.0
			sp *= (1.0 - f.slow) * (1.0 - map_slow)
		f.d += sp * dt
		f.pos = pos_at(f.d)
		if f.d >= total_len:
			gone.append(f)
	for f in gone:
		fauna.erase(f)
		if f.calm:
			aboard += 1
			aboard_by[f.kind] = int(aboard_by.get(f.kind, 0)) + 1
			events.append({"type": "board", "kind": f.kind})
		else:
			var m: int = D.MESS_MAX if f.boss else min(3, 1 + int(f.shine / 60.0))
			mess = min(D.MESS_MAX, mess + m)
			events.append({"type": "barge", "kind": f.kind, "mess": m})
			if mess >= D.MESS_MAX:
				over = true
				won = false
				events.append({"type": "closed"})


func ratio() -> float:
	return float(aboard) / max(1.0, float(met + _remaining()))


func _remaining() -> int:
	# Creatures not yet met count against the ratio when the doors close early.
	if not over or won:
		return 0
	var n := 0
	var last: int = map_i + 1 if only_map >= 0 else D.MAPS.size()
	for m in range(map_i, last):
		var ws: Array = D.MAPS[m].waves
		for w in range(ws.size()):
			if m == map_i and w <= wave_i:
				continue
			for g in ws[w]:
				n += int(g[1])
	return n + queue.size()


func notes_earned() -> Dictionary:
	# Thank-you notes for the stall: one per eight who moved in, plus 5 if the Leech moved in. Per finished run only.
	var n := int(aboard / 8)
	var why := "+%d Thank-you Notes: %d moved in" % [n, aboard]
	if leech_calmed:
		n += 5
		why += ", +5 from the Leech"
	return {"n": n, "why": why}
