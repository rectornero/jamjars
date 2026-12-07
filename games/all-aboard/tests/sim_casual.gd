extends SceneTree
## A casual player: places crew at a random legal spot near the route, coaxes whoever is cheapest,
## and never moves anyone. godot --headless --path . -s tests/sim_casual.gd -- runs=30 diff=standard [map=N]
const R := preload("res://scripts/rules.gd")
const D := preload("res://scripts/data.gd")

func _init() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv = a.split("=")
		if kv.size() == 2: args[kv[0]] = kv[1]
	var runs := int(args.get("runs", "30"))
	var diff: String = args.get("diff", "standard")
	var wins := 0; var leech := 0; var aboard := 0.0
	var lost_on := [0, 0, 0, 0]
	for r in range(runs):
		var rng := RandomNumberGenerator.new(); rng.seed = 1000 + r
		var g = R.new(diff, r + 1, int(args.get("map", "-1")))
		var guard := 0
		while not g.over and guard < 200000:
			guard += 1
			if g.map_done: g.start_map(g.map_i + 1)
			_bot(g, rng)
			if g.can_start_wave(): g.start_wave()
			g.tick(1.0 / 30.0)
			g.events.clear()
		if g.won: wins += 1
		else: lost_on[g.map_i] += 1
		if g.leech_calmed: leech += 1
		aboard += g.ratio()
	print("casual runs %d diff %s map %s: cleared %d%%, leech %d%%, avg aboard %.0f%%, lost on map %s" % [runs, diff, args.get("map", "all"), 100 * wins / runs, 100 * leech / runs, 100.0 * aboard / runs, str(lost_on)])
	quit()

func _bot(g, rng: RandomNumberGenerator) -> void:
	for id in D.CREW_ORDER:
		var c = g.crew[id]
		if c.placed: continue
		if g.favours < g.hire_cost(id): return
		for k in range(200):
			var d: float = rng.randf_range(0.1, 0.9) * g.total_len
			var p: Vector2 = g.pos_at(d) + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(45, 90)
			if g.place(id, p): break
		return
	var cheapest := ""; var cc := 99999
	for id in D.CREW_ORDER:
		var cost: int = g.upgrade_cost(id)
		if cost > 0 and cost < cc: cc = cost; cheapest = id
	if cheapest != "" and g.favours >= cc + 10:
		g.upgrade(cheapest, "reach" if rng.randf() < 0.5 else "pace")
