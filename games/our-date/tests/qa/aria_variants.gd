extends SceneTree
# Plays all three In Step dances (best, worst, early dip release). Run with XDG_DATA_HOME set.
const Aria = preload("res://scripts/minigames/aria.gd")
var fails := 0

func _mk(v: int) -> Control:
	# NB: callers await process_frame after this so _ready has run
	var cfg := ConfigFile.new()
	cfg.set_value("aria", "plays", v)
	cfg.save("user://our_date_games.cfg")
	var g: Control = Aria.new()
	root.add_child(g)
	return g

func ok(c: bool, m: String) -> void:
	print(("PASS " if c else "FAIL ") + m)
	if not c: fails += 1

func _initialize() -> void:
	_run()

func _run() -> void:
	await process_frame
	for v in 3:
		# best: step time forward with _process, tap on each beat, hold dips
		var g := _mk(v)
		await process_frame
		var got := [-1]
		g.finished.connect(func(s): got[0] = s)
		ok(g.variant == v, "variant %d picked (%s, %d beats)" % [v, g.VARIANTS[v]["name"], g.BEATS])
		g._start()
		for i in g.BEATS:
			while g.t + 0.05 < g._beat_time(i):
				g._process(0.05)
			g.t = g._beat_time(i)
			g._tap()
			if g.is_dip[i]:
				for k in 40:
					g._process(0.05)
				g._release()
		g._show_results()
		ok(g._score() == 3, "v%d best scores 3 (got %d)" % [v, g._score()])
		ok(g.beat_results.count(2) == g.BEATS, "v%d all perfect" % v)
		ok(g.best_streak == g.BEATS, "v%d streak %d" % [v, g.best_streak])
		if v == 2:
			ok(g.dips_held == 2, "v2 dips held %d" % g.dips_held)
		ok(g.flourish > 0.0, "v%d flourish on a flawless run" % v)
		g._finish(g._score())
		ok(got[0] == 3, "v%d emits 3" % v)
		# worst: never tap
		g = _mk(v)
		await process_frame
		g._start()
		for k in 1200:
			g._process(0.05)
			if g.state == "results": break
		ok(g._score() == 0, "v%d worst scores 0" % v)
		g._show_results()
		g._finish(0)
	# early release on a dip
	var g2 := _mk(2)
	await process_frame
	g2._start()
	for i in 6:
		g2.t = g2._beat_time(i)
		g2._tap()
	ok(g2.holding == 5, "dip 1 held after tap")
	g2._process(0.2)
	g2._release()
	ok(g2.holding == -1 and g2.dips_held == 0, "early release: no dip, no penalty (score so far %d)" % g2.points)
	var cfg := ConfigFile.new()
	cfg.load("user://our_date_games.cfg")
	ok(int(cfg.get_value("aria", "plays", 0)) == 3, "play counter bumped on start")
	print("aria_variants: %s" % ("PASS" if fails == 0 else "FAIL %d" % fails))
	quit()
