extends SceneTree
const B := preload("res://scripts/battle/battle_rules.gd")
var cnt := {}
var ex := {}
func note(k: String, m: String) -> void:
	cnt[k] = int(cnt.get(k, 0)) + 1
	if not ex.has(k):
		ex[k] = m
func _init() -> void:
	B.SHOWDOWN = true
	var bands := ["doom", "pit", "epic", "grim"]
	var rivals := ["kettlebrand", "grimgor", "vex", "mildew"]
	var rng := RandomNumberGenerator.new()
	var res := [0, 0, 0]
	var fc_ok := 0
	var fc_n := 0
	for sd in 600:
		rng.seed = 77 + sd
		var R = B.new()
		R.player_arch = bands[sd % 4]
		R.setup(5000 + sd, rivals[(sd / 4) % 4])
		var guard := 0
		while R.phase == "plant" and guard < 8:
			guard += 1
			for k in 14:
				var opts := []
				for i in R.side[0].hand.size():
					var id: String = R.side[0].hand[i]
					for y in R.ROWS:
						for x in R.COLS:
							if R.can_play(0, id, Vector2i(x, y)):
								opts.append([i, Vector2i(x, y)])
				if opts.is_empty() or rng.randf() < 0.1:
					break
				var o = opts[rng.randi() % opts.size()]
				var id: String = R.side[0].hand[o[0]]
				var p: Vector2i = o[1]
				var c0: Dictionary = R.at(0, p).duplicate(true)
				var f0: Dictionary = R.at(1, p).duplicate(true)
				var tl: String = R.tile(p)
				var w0: int = R.side[0].water
				var what: String = R.play(0, o[0], p)
				var c1: Dictionary = R.at(0, p)
				var tag := "seed %d %s t%d %s @%d,%d tile=%s pre=%s/st%s -> %s" % [sd, R.band_of(0), R.turn, id, p.x, p.y, tl, str(c0.get("sp", "-")), str(c0.get("stage", "-")), what]
				if what == "":
					note("can_play true but play failed", tag)
				if R.side[0].water < 0:
					note("water negative", tag)
				if id == "weeds" and tl == "altar":
					note("weeds on altar", tag)
				if id == "uproot" and what not in ["bury", "bank"] and int(f0.get("stage", 0)) > 2:
					note("uproot above Final", tag)
				if id == "deep_graft" and what not in ["bury", "bank"] and tl != "altar":
					note("Deep Graft used off the Altar (grey-box: Altar only)", tag)
				if id == "crowning_night" and what not in ["bury", "bank", "god"]:
					note("Crowning Night off-Altar/non-Colossus climbs instead (grey-box: Altar Colossus only)", tag)
				if id == "crowning_night" and what in ["bury", "bank"]:
					note("Crowning Night buried/banked", tag)
				if id in ["overgrow", "deep_graft"] and what not in ["bury", "bank"] and not c0.is_empty() and int(c1.get("stage", 0)) != int(c0.get("stage", 0)) + 1:
					note("%s did not climb exactly one stage (grey-box: one stage)" % id, tag + " post st%s pts%s" % [str(c1.get("stage")), str(c1.get("pts"))])
				if id == "ripen" and what not in ["bury", "bank"] and not c0.is_empty() and int(c1.get("stage", 0)) != mini(int(c0.get("stage", 0)) + 2, 4):
					note("ripen did not climb two stages (grey-box: Final/Titan +2, cap Colossus)", tag + " post st%s pts%s" % [str(c1.get("stage")), str(c1.get("pts"))])
				for q in R.plants(0):
					pass
			var ok_god := true
			for y in R.ROWS:
				for x in R.COLS:
					for s in 2:
						var u: Dictionary = R.at(s, Vector2i(x, y))
						if not u.is_empty() and int(u.stage) > 4 and R.tile(Vector2i(x, y)) != "altar":
							note("God off the Altar", "seed %d side %d %s at %d,%d" % [sd, s, u.sp, x, y])
			if not R.is_last_turn():
				R.bot_plan(1)
				var left: int = R.side[0].water
				var h0: int = R.side[0].hand.size()
				var p0: int = R.side[0].pile.size()
				R.next_turn()
				if R.side[0].water != left + 2 + R.turn:
					note("water carry-over wrong", "seed %d turn %d left %d now %d" % [sd, R.turn, left, R.side[0].water])
				# grey-box: draws stop at 8 cards in hand (B.SD_HAND_MAX)
				if R.side[0].hand.size() != mini(h0 + mini(2, p0), maxi(h0, B.SD_HAND_MAX)):
					note("draw 2 wrong", "seed %d turn %d hand %d -> %d pile %d" % [sd, R.turn, h0, R.side[0].hand.size(), p0])
			else:
				R.bot_plan(1)
				var fc: Dictionary = R.forecast()
				R.fight()
				fc_n += 1
				if int(fc.winner) == int(R.winner):
					fc_ok += 1
		if R.phase != "over":
			note("match did not end", "seed %d" % sd)
			continue
		var lanes: Array = R.last_round.get("lanes", [])
		if lanes.size() != 5:
			note("lanes != 5", "seed %d %s" % [sd, str(lanes)])
		if R.overgod < 0 and lanes.count(0) >= 3 and R.winner != 0:
			note("3 lanes won but not winner", "seed %d %s w%d" % [sd, str(lanes), R.winner])
		if R.overgod < 0 and lanes.count(1) >= 3 and R.winner != 1:
			note("rival 3 lanes but not winner", "seed %d %s w%d" % [sd, str(lanes), R.winner])
		res[clampi(R.winner, 0, 2)] += 1
	print("RESULT random player vs bot: %s ; forecast winner match %d/%d" % [str(res), fc_ok, fc_n])
	for k in cnt:
		print("ISSUE x%d %s | e.g. %s" % [cnt[k], k, ex[k]])
	quit(0)
