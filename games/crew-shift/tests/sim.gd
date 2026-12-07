extends SceneTree
## Bot plays the Week to Sonnet and Free Shift. godot --headless --path . -s tests/sim.gd -- runs=20
const D := preload("res://scripts/data.gd")
const R := preload("res://scripts/rules.gd")

func _init() -> void:
	var runs := 10
	var tries := 60
	for a in OS.get_cmdline_user_args():
		if a.begins_with("tries="):
			tries = int(a.substr(6))
		if a.begins_with("runs="):
			runs = int(a.substr(5))
	var t0 := Time.get_ticks_msec()
	# Campaign: each night alone with no tiredness (is every night solvable?), then the full week.
	var weeks := [D.NIGHTS, D.NIGHTS_HOME]
	var wishes := [D.WISHES, D.WISHES_HOME]
	var wk := 0
	for a in OS.get_cmdline_user_args():
		if a == "home":
			wk = 1
	for i in weeks[wk].size():
		var n: Dictionary = weeks[wk][i].duplicate(true)
		n["tired"] = {}
		var p := R.best_placement(n, 200, i + 1)
		var res := R.resolve(p, n)
		print("night %d fresh: stars %d out %s need %s" % [i + 1, res.stars, res.out, res.need])
	var star_hist := {}
	var chits_tot := 0
	var laughs_tot := 0
	for run in runs:
		var tired := {}
		var carry := {}
		var stars := 0
		var chits := 0
		var night_stars: Array = []
		for i in weeks[wk].size():
			var n: Dictionary = weeks[wk][i].duplicate(true)
			n["wish"] = wishes[wk][i]
			n["n"] = i
			for r in carry:
				n.needs[r] = int(n.needs.get(r, 0)) + carry[r]
			n["tired"] = tired
			var best_res := {}
			var best_s := -INF
			for o in [""] + R.orders_for(i):
				n["order"] = o
				var pp := R.best_placement(n, tries, run * 31 + i)
				var sc := R.score(pp, n)
				if sc > best_s:
					best_s = sc
					best_res = R.resolve(pp, n)
			var res := best_res
			stars += res.stars
			night_stars.append(res.stars)
			chits += R.chits_for(res)
			laughs_tot += res.laughs
			tired = res.tired_next
			carry = {}
			for r in D.WORK_ROOMS:
				if not res.met[r]:
					carry[r] = 1
		star_hist[stars] = star_hist.get(stars, 0) + 1
		chits_tot += chits
		if run < 3:
			print("run %d nights %s total %d chits %d" % [run, night_stars, stars, chits])
	print("week stars histogram: ", star_hist)
	print("avg chits per week: %.1f  avg laughs per night: %.1f" % [float(chits_tot) / runs, float(laughs_tot) / (runs * 7)])
	# Free Shift: 20 random nights with tiredness carried.
	var fs := 0
	var tired2 := {}
	for i in 20:
		var n := R.free_night(1234, i)
		n["tired"] = tired2
		var res := R.resolve(R.best_placement(n, 60, i), n)
		fs += res.stars
		tired2 = res.tired_next
	print("free shift 20 nights avg stars %.2f" % (fs / 20.0))
	print("time %d ms" % (Time.get_ticks_msec() - t0))
	quit()
