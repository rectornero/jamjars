extends SceneTree
## Bot plays whole runs headless. godot --headless --path . -s tests/sim.gd -- runs=40 diff=standard
const R := preload("res://scripts/rules.gd")
const D := preload("res://scripts/data.gd")

func _init() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv = a.split("=")
		if kv.size() == 2: args[kv[0]] = kv[1]
	var runs := int(args.get("runs", "40"))
	var diff: String = args.get("diff", "standard")
	var wins := 0; var aboard_sum := 0.0; var notes := 0; var leech := 0; var ratios := []
	var maps_reached := [0, 0, 0, 0]
	var t0 := Time.get_ticks_msec()
	for r in range(runs):
		var g = R.new(diff, r + 1, int(args.get("map", "-1")))
		var guard := 0
		while not g.over and guard < 200000:
			guard += 1
			if g.map_done:
				g.start_map(g.map_i + 1)
			_bot(g, r)
			if g.can_start_wave():
				g.start_wave()
			g.tick(1.0 / 30.0)
			g.events.clear()
		maps_reached[g.map_i] += 1
		if g.won: wins += 1
		if g.leech_calmed: leech += 1
		ratios.append(g.ratio())
		aboard_sum += g.ratio()
		notes += g.notes_earned().n
	print("runs %d diff %s: cleared %d%%, leech moved in %d%%, avg aboard %.0f%%, notes/run %.1f, ended on map %s, %d ms" % [runs, diff, 100 * wins / runs, 100 * leech / runs, 100.0 * aboard_sum / runs, float(notes) / runs, str(maps_reached), Time.get_ticks_msec() - t0])
	quit()

func _bot(g, seed_i: int) -> void:
	# Place the next crew member at the spot covering the most route, then upgrade when rich.
	for id in D.CREW_ORDER:
		var c = g.crew[id]
		if c.placed: continue
		if g.favours < g.hire_cost(id): return
		var best := Vector2.ZERO; var best_s := -1.0
		var samples := []
		var dd := 0.0
		while dd < g.total_len:
			samples.append(g.pos_at(dd)); dd += 12.0
		var rr: float = D.CREW[id].range[c.lvl] if D.CREW[id].has("range") else 120.0
		for x in range(40, 1250, 30):
			for y in range(100, 620, 30):
				var p := Vector2(x, y)
				if not g.valid_spot(p): continue
				var s := 0.0
				for k in range(samples.size()):
					if samples[k].distance_to(p) <= rr: s += 1.0 + float(k) / samples.size() * 0.5
				if id == "lucene" or id == "charlotte":
					for o in g.crew.values():
						if o.placed and o.pos.distance_to(p) < 150: s += 6
				if s > best_s:
					best_s = s; best = p
		if best_s > 0: g.place(id, best)
		return
	for id in D.CREW_ORDER:
		var cost: int = g.upgrade_cost(id)
		if cost > 0 and g.favours >= cost + 20:
			g.upgrade(id)
			return
