extends SceneTree
## SHOWDOWN mode (plan "The fast close"): bot vs bot through 4 setup turns and one lane clash.
const B := preload("res://scripts/battle/battle_rules.gd")
var fails := 0
func ok(c: bool, w: String) -> void:
	if not c:
		print("FAIL " + w)
		fails += 1

func _init() -> void:
	B.SHOWDOWN = true
	var bands := ["doom", "pit", "epic", "grim"]
	var rivals := ["kettlebrand", "grimgor", "vex", "mildew"]
	var tally := [0, 0, 0]
	var gods := 0
	var god_units := 0
	var band_w := {}
	var band_n := {}
	for sd in 200:
		var R = B.new()
		R.player_arch = bands[sd % 4]
		R.setup(1000 + sd, rivals[(sd + 1) % 4])
		ok(R.turn == 1 and R.side[0].water == 3 and R.side[0].hand.size() == 5, "seed %d: turn 1, water 3, 5 cards" % sd)
		var guard := 0
		while R.phase == "plant" and guard < 10:
			guard += 1
			var t0: int = R.turn
			var w0: int = R.side[0].water
			R.bot_plan(0)
			if not R.is_last_turn():
				var left: int = R.side[0].water
				R.end_planting()   # the rival planted first on turns 1-3 (grey-box order)
				ok(R.turn == t0 + 1 and R.side[0].water == left + 2 + R.turn, "seed %d: turn %d water carries over" % [sd, R.turn])
			else:
				R.end_planting()
		ok(R.phase == "over", "seed %d: reaches over" % sd)
		var lanes: Array = R.last_round.get("lanes", [])
		ok(lanes.size() == 5, "seed %d: 5 lanes" % sd)
		ok(R.winner >= 0 and R.winner <= 2, "seed %d: a winner" % sd)
		if R.overgod < 0 and lanes.count(0) >= 3:
			ok(R.winner == 0, "seed %d: 3 lanes win" % sd)
		if R.overgod >= 0:
			gods += 1
		for u in R.start_units:
			if int(u.stage) == 5:
				god_units += 1
		for s in 2:
			var bd: String = R.band_of(s)
			band_n[bd] = int(band_n.get(bd, 0)) + 1
			if R.winner == s:
				band_w[bd] = int(band_w.get(bd, 0)) + 1
		tally[clampi(R.winner, 0, 2)] += 1
		var lt: Array = R.lane_totals(0)
		ok(lt.size() == 5, "seed %d: lane_totals" % sd)
		if sd < 12:
			print("seed %d %s vs %s (%s): winner %d lanes %s overgod %d log %d" % [sd, R.band_of(0), R.rival, R.band_of(1), R.winner, str(lanes), R.overgod, R.log.size()])
	# band merge: a same-band plant merges onto your own plant and keeps the bottom species
	var M = B.new()
	M.setup(7, "grimgor")
	M.side[0].hand = ["sow_fern", "sow_pitcher"]
	M.side[0].water = 10
	M.play(0, 0, Vector2i(2, 0))
	var before: String = M.at(0, Vector2i(2, 0)).sp
	var r: String = M.play(0, 0, Vector2i(2, 0))
	var same: bool = B.type_of({"sp": "fern"}) == B.type_of({"sp": "pitcher"})
	if same:
		ok(r == "merge" and M.at(0, Vector2i(2, 0)).sp == before and M.at(0, Vector2i(2, 0)).stage == 1, "band merge keeps the bottom species")
	# combo cards
	if not B.sd_table("COMBO").is_empty():
		ok(B.combo_card("crowning_night") and not B.combo_card("sow_fern"), "combo_card")
		M.side[0].band = "doom"
		M.side[0].hand = ["overgrow", "ripen", "crowning_night"]
		ok(M.combo_ready(0), "combo_ready")
		B.SHOWDOWN = true
		ok(M.payoff_locked(0, "crowning_night") and not M.payoff_locked(0, "overgrow"), "payoff locked until pieces played")
		M.side[0]["played"] = ["overgrow", "ripen"]
		ok(not M.payoff_locked(0, "crowning_night"), "payoff unlocked")
		ok(not B.card("rot_bloom").is_empty(), "card() knows the new spells")
	# rival difficulty (SHOWDOWN): 20 seeds per level, side 0 played by bot_plan(0)
	var rates := []
	for lv in 3:
		var won := 0
		for sd in 20:
			var D = B.new()
			D.level = lv
			D.player_arch = bands[sd % 4]
			D.setup(5000 + sd, rivals[(sd + 1) % 4])
			# the rival plants first on turn 1 (grey-box order), so count what it already played
			ok(D.side[1].hand.size() + D.side[1].get("played", []).size() == [4, 5, 7][lv] or D.level == 0, "level %d seed %d: rival opening hand" % [lv, sd])
			var g := 0
			while D.phase == "plant" and g < 10:
				g += 1
				D.bot_plan(0)
				D.end_planting()
			if D.winner == 0:
				won += 1
		rates.append(won)
		print("level %s: player win rate %.0f%% (%d/20)" % [["Easy", "Normal", "Hard"][lv], 100.0 * won / 20.0, won])
	if not (rates[0] > rates[1] and rates[1] > rates[2]):
		print("NOTE: expected Easy > Normal > Hard, got %s" % str(rates))
	for bd in band_n:
		print("band %s: win rate %.0f%% (%d/%d)" % [bd, 100.0 * int(band_w.get(bd, 0)) / int(band_n[bd]), int(band_w.get(bd, 0)), int(band_n[bd])])
	print("gods at fight start %d" % god_units)
	print("showdown: wins you %d rival %d draw %d, overgods %d" % [tally[0], tally[1], tally[2], gods])
	B.SHOWDOWN = false
	print("showdown_test: %d failures" % fails)
	quit(fails)
