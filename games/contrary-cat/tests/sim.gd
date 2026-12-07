extends SceneTree
## Headless sim: the bot plays N weeks. godot --headless --path . -s tests/sim.gd -- weeks=20 verbose=0
const House := preload("res://scripts/house.gd")
const Bot := preload("res://scripts/bot.gd")

func _init() -> void:
	var weeks := 10
	var verbose := false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("weeks="): weeks = int(a.substr(6))
		if a.begins_with("verbose="): verbose = a.substr(8) == "1"
		if a.begins_with("noise="): Bot.noise = float(a.substr(6))
	Bot.rng.seed = 7
	var t0 := Time.get_ticks_msec()
	var per_want := {}
	var day_done := {}
	var tries := {}
	var smug := 0
	var scoops := 0
	var days := 0
	for wk in weeks:
		var h = House.new()
		while true:
			var guard := 0
			while not h.s.over and guard < 400:
				guard += 1
				var c: Array = Bot.choose(h)
				var ok: bool = h.act(c[0], c[1] if c.size() > 1 else Vector2i.ZERO)
				if not ok:
					h.act("loaf")
			for w in h.s.wants:
				tries[w] = tries.get(w, 0) + 1
				if h.s.done.get(w, false):
					per_want[w] = per_want.get(w, 0) + 1
			var r: Dictionary = h.week.results[-1]
			day_done[r.day] = day_done.get(r.day, 0) + r.done
			smug += r.smug
			scoops += r.scoops
			days += 1
			if verbose:
				print("day %d: %d/%d smug %d scoops %d  %s" % [r.day, r.done, r.of, r.smug, r.scoops, str(r.lines)])
			if not h.next_day():
				break
	print("weeks %d  days %d  smug/day %.1f  scoops/day %.2f  (%d ms)" % [weeks, days, float(smug) / days, float(scoops) / days, Time.get_ticks_msec() - t0])
	for w in tries:
		print("  %-10s %3d%%  (%d tries)" % [w, int(100.0 * per_want.get(w, 0) / tries[w]), tries[w]])
	var line := "per day, avg Wants done of 4:"
	for d in day_done:
		line += "  d%d %.1f" % [d, float(day_done[d]) / weeks]
	print(line)
	quit()
