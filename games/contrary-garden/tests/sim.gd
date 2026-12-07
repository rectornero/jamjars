extends SceneTree
## Month-in-minutes simulator: plays many whole years with the bot and prints the
## numbers that matter for balance. Run:
##   godot --headless --path . -s tests/sim.gd -- years=500 greedy=0 greenhouse=1
const GardenT := preload("res://scripts/garden.gd")
const BotT := preload("res://scripts/bot.gd")
const D := preload("res://scripts/data.gd")
const ShowT := preload("res://scripts/showdown.gd")

func _init() -> void:
	var args := {"years": "300", "greedy": "0", "greenhouse": "1", "seed": "7000", "oath": "0", "hard": "0", "diag": "0", "buds": "0", "cap": "1", "truce": "0", "reach": "2", "yearly": "1", "diamond": "1"}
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
		g.cross_buds = args.buds == "1"
		g.cross_cap = int(args.cap)
		g.pit_truce = args.truce == "1"
		g.cross_reach = int(args.reach)
		g.cross_yearly = args.yearly == "1"
		g.cross_diamond = args.diamond == "1"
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
			for x in g.crosses:
				if x.get("bud", false):
					st["bud_crosses"] = st.get("bud_crosses", 0) + 1
			# flower-days at day end: blooms, and blooms or buds with two adult species to breed from
			for y in D.SIZE:
				for xx in D.SIZE:
					var fp := Vector2i(xx, y)
					var fc: Dictionary = g.at(fp)
					if fc.type != "plant" or not g.is_flower(fc):
						continue
					var sps := {}
					for q in g._cross_cells(fp):
						if g.stage(g.at(q)) >= 1:
							sps[g.at(q).species] = true
					var k2 := "bloom" if fc.form == "BL" else "bud"
					st[k2 + "_days"] = st.get(k2 + "_days", 0) + 1
					if sps.size() >= 2:
						st[k2 + "_days_2sp"] = st.get(k2 + "_days_2sp", 0) + 1
			# Pit pairs: two touching plants that both carry the Pit type
			for y in D.SIZE:
				for xx in D.SIZE:
					var pp := Vector2i(xx, y)
					var pc: Dictionary = g.at(pp)
					if pc.type != "plant" or g.is_flower(pc) or not "pit" in g.types_of(pc):
						continue
					for o in [Vector2i(1, 0), Vector2i(0, 1)]:
						var qq: Vector2i = pp + o
						if g.inside(qq) and g.at(qq).type == "plant" and not g.is_flower(g.at(qq)) and "pit" in g.types_of(g.at(qq)):
							st["pit_pair_days"] = st.get("pit_pair_days", 0) + 1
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
	print("  crosses %s: %d in %d years = one every %.1f years; %d years had a cross" % ["reach %s%s%s" % [args.reach, " diamond" if args.diamond == "1" else "", ", once a year" if args.yearly == "1" else ", once a season"] + (" + diagonals" if args.diag == "1" else ""), st.crosses, years, float(years) / maxf(1.0, st.crosses), st.get("cross_years", 0)])
	print("CROSSDATA reach=%s yearly=%s diamond=%s rule=diag%s,buds%s,cap%s,truce%s crosses=%d bud_crosses=%d cross_years=%d years=%d bloom_days=%d bloom_days_2sp=%d bud_days=%d bud_days_2sp=%d pit_pair_days=%d pit_band_years=%d wins=%d graves=%d deaths_struggle=%d blooms=%d" % [args.reach, args.yearly, args.diamond, args.diag, args.buds, args.cap, args.truce, st.crosses, st.get("bud_crosses", 0), st.get("cross_years", 0), years, st.get("bloom_days", 0), st.get("bloom_days_2sp", 0), st.get("bud_days", 0), st.get("bud_days_2sp", 0), st.get("pit_pair_days", 0), st.get("band_years_pit", 0), st.wins, st.graves, st.deaths_struggle, st.blooms])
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
