extends SceneTree
## QA perf: per-function cost inside one sortie step at a given load (headless).
## godot --headless --path . -s tests/qa/perf_profile.gd -- bullets=5000 foes=100 parts=2000 pshots=0
const Sortie := preload("res://scripts/sortie.gd")
const Bench := preload("res://tests/qa/perf_bench.gd")

func _initialize() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		if kv.size() == 2: args[kv[0]] = kv[1]
	var nb := int(args.get("bullets", "5000")); var nf := int(args.get("foes", "100")); var np := int(args.get("parts", "2000"))
	var x = Sortie.new()
	x.setup({"ship": args.get("ship", "contrary"), "pilot": "nero", "gear": [], "stage": 5, "gentle": false, "font": ThemeDB.fallback_font, "bot": true, "seed": 7})
	root.add_child(x)
	if x.stage.is_empty(): x._ready()
	x.set_process(false)
	var names := ["_move_player(bot)", "_fire", "_spawn", "_update_foes", "_update_bullets", "_update_pickups", "_update_parts", "_update_zones", "_update_naps", "_timers"]
	var tot := {}
	for n in names: tot[n] = 0.0
	var steps := 120
	var b = Bench.new()
	for i in steps:
		b._load(x, nb, nf, np)
		var ps := int(args.get("pshots", "0"))
		if ps > 0:
			for f in x.foes: f.hp = 1e9
			var have: int = x.bullets.filter(func(q): return not q.enemy).size()
			for j in ps - have:
				x._shot(Vector2(x.rng.randf_range(0, 900), x.rng.randf_range(80, 700)), Vector2(300, 0), 0.001, int(args.get("pierce", "99")))
		x.invuln = 99.0; x.hull = 4
		var dt := 1.0 / 60.0
		x.t += dt
		var calls := [func(): x._move_player(dt), func(): x._fire(dt), func(): x._spawn(dt), func(): x._update_foes(dt), func(): x._update_bullets(dt), func(): x._update_pickups(dt), func(): x._update_parts(dt), func(): x._update_zones(dt), func(): x._update_naps(dt), func(): x._timers(dt)]
		for k in calls.size():
			var t0 := Time.get_ticks_usec()
			calls[k].call()
			tot[names[k]] += (Time.get_ticks_usec() - t0) / 1000.0
	var line := "load bullets=%d foes=%d parts=%d (player shots live %d):" % [nb, nf, np, x.bullets.filter(func(q): return not q.enemy).size()]
	for n in names: line += "  %s %.2f" % [n, tot[n] / steps]
	print(line)
	quit()
