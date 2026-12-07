extends SceneTree
## Month-in-minutes simulator: plays many whole years with the bot and prints the
## numbers that matter for balance. Run:
##   godot --headless --path . -s tests/sim.gd -- years=500 greedy=0 greenhouse=1
const GardenT := preload("res://scripts/garden.gd")
const BotT := preload("res://scripts/bot.gd")
const D := preload("res://scripts/data.gd")
const ShowT := preload("res://scripts/showdown.gd")

func _init() -> void:
	var args := {"years": "300", "greedy": "0", "greenhouse": "1", "seed": "7000", "oath": "0", "hard": "0", "diag": "0"}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		if kv.size() == 2:
			args[kv[0]] = kv[1]
	var years := int(args.years)
	var bot = BotT.new()
	bot.greedy = args.greedy == "1"
	var unl: Array = D.SPECIES_ORDER if args.greenhouse == "1" else D.STARTER_SPECIES
	var t0 := Time.get_ticks_msec()
	var st := {"wins": 0, "alive": 0, "grand": 0, "wild": 0, "graves": 0, "touches": 0, "abstained": 0,
		"evolutions": 0, "crosses": 0, "blooms": 0, "deaths_thirst": 0, "deaths_struggle": 0, "deaths_frost": 0}
	var by_sp := {}
	var forms := {}
	for run in years:
		var g = GardenT.new()
		g.setup(int(args.seed) + run, unl, args.oath == "1")
		g.cross_diagonals = args.diag == "1"
		var year_crosses := 0
		var year_bands := {}
		while not g.over:
			bot.play_day(g)
			for e in g.events:
				st.evolutions += 1
				forms[e.name] = forms.get(e.name, 0) + 1
				if e.form == "BL":
					st.blooms += 1
			st.crosses += g.crosses.size()
			year_crosses += g.crosses.size()
			for c in g.cells:
				if c.type == "plant" and str(c.get("band", "")) != "":
					var b := str(c.band)
					st["band_days_" + b] = st.get("band_days_" + b, 0) + 1
					year_bands[b] = true
			for d in g.deaths:
				var ep: String = d.epitaph
				var cause := "struggle"
				for k in ["thirst", "frost"]:
					if ep in D.EPITAPHS[k] or ep in g.L.EPITAPHS_EXTRA.get(k, []):
						cause = k
				st["deaths_" + cause] += 1
		# the Shout-Off: the bot uses Assist (Solid grade) and the best matching
		var sh = ShowT.new()
		sh.setup(g, int(args.hard))
		sh.best_matching()
		for i in sh.slots():
			sh.resolve(i, 0)
			if sh.decided():
				break
		var rk: String = "shout_" + sh.rival_id
		st[rk] = st.get(rk, 0) + 1
		if sh.won():
			st[rk + "_won"] = st.get(rk + "_won", 0) + 1
		st["verdict " + sh.verdict()] = st.get("verdict " + sh.verdict(), 0) + 1
		if year_crosses > 0:
			st["cross_years"] = st.get("cross_years", 0) + 1
		for b in year_bands:
			st["band_years_" + b] = st.get("band_years_" + b, 0) + 1
		var r: Dictionary = g.result()
		for k in ["alive", "grand", "wild", "graves", "touches"]:
			st[k] += r[k]
		st.abstained += g.abstained
		if g.won:
			st.wins += 1
		var fate := "dead"
		for c in g.cells:
			if c.type == "plant" and c.species == g.commission.species:
				var f: String = c.form
				if f == g.commission.key:
					fate = "won"
					break
				fate = "reached " + f
		st["fate " + fate] = st.get("fate " + fate, 0) + 1
		var cs: String = g.commission.species
		if not by_sp.has(cs):
			by_sp[cs] = [0, 0]
		by_sp[cs][0] += 1
		if g.won:
			by_sp[cs][1] += 1
	var ms := Time.get_ticks_msec() - t0
	print("SIM %d years (%d days) in %.1f s, bot %s, %s" % [years, years * D.YEAR_DAYS, ms / 1000.0, "greedy" if bot.greedy else "careful", ("greenhouse" if args.greenhouse == "1" else "starter seeds") + (", Oath of Hurt" if args.oath == "1" else "")])
	print("win rate %.0f%%" % (100.0 * st.wins / years))
	for k in ["alive", "grand", "wild", "graves", "touches", "abstained", "evolutions", "crosses", "blooms", "deaths_thirst", "deaths_struggle", "deaths_frost"]:
		print("  %-16s %.2f per year" % [k, float(st[k]) / years])
	print("  crosses %s: %d in %d years = one every %.1f years; %d years had a cross" % ["with diagonals" if args.diag == "1" else "4 cells", st.crosses, years, float(years) / maxf(1.0, st.crosses), st.get("cross_years", 0)])
	for b in ["pit", "doom", "grim", "epic"]:
		print("  band %-5s %.2f banded plant-days per year, seen in %d of %d years" % [b, float(st.get("band_days_" + b, 0)) / years, st.get("band_years_" + b, 0), years])
	for rid in ["grimgor", "vex"]:
		print("  Shout-Off vs %-8s won %d/%d (Assist, best matching)" % [rid, st.get("shout_" + rid + "_won", 0), st.get("shout_" + rid, 0)])
	for k in st:
		if k.begins_with("fate") or k.begins_with("verdict"):
			print("  %-16s %d" % [k, st[k]])
	print("  commission wins by species:")
	for sp in by_sp:
		print("    %-11s %d/%d" % [sp, by_sp[sp][1], by_sp[sp][0]])
	var names := forms.keys()
	names.sort_custom(func(a, b): return forms[a] > forms[b])
	print("  forms reached (top 25 of %d):" % names.size())
	for i in mini(25, names.size()):
		print("    %5d  %s" % [forms[names[i]], names[i]])
	quit()
