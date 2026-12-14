extends SceneTree
## Long game (best of 7, water 3->10, 25-card decks, keep hand + draw 3, band leaders): bot vs bot,
## every player band vs every rival on Normal. Env LONG_N = matches per pair (default 40), LONG_LV = level.
const B := preload("res://scripts/battle/battle_rules.gd")
func _init() -> void:
	B.SHOWDOWN = false
	B.LONG_GAME = OS.get_environment("LONG_OFF") == ""
	B.WAR = OS.get_environment("WAR_OFF") == ""
	B.LEADERS_ON = OS.get_environment("LEADERS_OFF") == ""
	B.DUEL20 = OS.get_environment("DUEL_OFF") == ""
	B.STICKY = OS.get_environment("STICKY") != ""
	B.KEEP_DRAW = OS.get_environment("DRAW2") != ""
	B.PATCHES = OS.get_environment("PATCHES") != ""
	B.FIRST_TO_5 = OS.get_environment("FIVE") != ""
	if OS.get_environment("SKULL") != "":
		B.SKULL_HP = int(OS.get_environment("SKULL"))
	if OS.get_environment("NOCLIMB") != "":
		B.SURVIVOR_CLIMB = false
	if OS.get_environment("COMBO_OFF") != "":
		B.PAIR_K = 1.0
		B.LONE_K = 1.0
		B.CHOIR_CAP = 0
		B.BLIGHT_ATK = 0
		B.BLIGHT_HP = 0
		B.TRIO_ATK = 1
		B.TRIO_HP = 3
	if OS.get_environment("CHOIR") != "":
		B.CHOIR_CAP = int(OS.get_environment("CHOIR"))
	if OS.get_environment("PAIR") != "":
		B.PAIR_K = float(OS.get_environment("PAIR"))
	if OS.get_environment("LONE") != "":
		B.LONE_K = float(OS.get_environment("LONE"))
	if OS.get_environment("CHOIR_ATK") != "":
		B.CHOIR_ATK_EVERY = int(OS.get_environment("CHOIR_ATK"))
	var combos := {"line": 0, "pair": 0, "lone_doom": 0, "choir": 0, "blight": 0}
	var N := int(OS.get_environment("LONG_N")) if OS.get_environment("LONG_N") != "" else 40
	var lv := int(OS.get_environment("LONG_LV")) if OS.get_environment("LONG_LV") != "" else 1
	var bands := ["doom", "pit", "epic", "grim"]
	var rivals := ["kettlebrand", "grimgor", "vex", "mildew"]
	var tot_rounds := 0
	var tot_m := 0
	var gods := 0
	var ogs := 0
	var leaders := {}
	var hand_peak := 0
	var plants_r := [0, 0]
	var breach_tot := 0
	var skull_end := 0
	var fights := 0
	for bi in 4:
		var line := "%s:" % bands[bi]
		var wall := 0
		for ri in 4:
			var w := [0, 0, 0]
			for k in N:
				var R = B.new()
				R.level = lv
				R.player_arch = bands[bi]
				R.setup(31000 + k * 17 + bi * 5 + ri, rivals[ri], B.archetype_deck(bands[bi], B.SWAP.keys()))
				var g := 0
				var god := false
				while R.phase != "over" and g < 60:
					g += 1
					R.bot_plan(0)
					if R.phase == "patches":
						R.end_patches()
						continue
					hand_peak = maxi(hand_peak, R.side[0].hand.size())
					var lg0: int = R.log.size()
					for p in R.plants(0):
						var cb: Dictionary = R.combo_bonus(0, p)
						for k2 in combos.keys():
							if (cb[k2] is bool and cb[k2]) or (cb[k2] is int and int(cb[k2]) > 0):
								combos[k2] += 1
					R.end_planting()
					fights += 1
					plants_r[0] += R.plants(0).size()
					for e in R.log:
						if str(e.kind) in ["breach", "overrun"]:
							breach_tot += int(e.amt)
					for p in R.plants(0):
						if int(R.at(0, p).stage) >= 5:
							god = true
				for line2 in R.rec:
					var t := str(line2)
					for kw in ["mosh_fuse", "rot_patch", "COMBO you"]:
						if t.find(kw) >= 0:
							leaders[kw] = int(leaders.get(kw, 0)) + 1
					if t.find(" ld_") >= 0:
						var lid := t.substr(t.find(" ld_") + 1).split(" ")[0]
						leaders[lid] = int(leaders.get(lid, 0)) + 1
				w[clampi(R.winner, 0, 2)] += 1
				skull_end += mini(int(R.skull[0]), int(R.skull[1]))
				tot_rounds += R.round_i
				tot_m += 1
				if god:
					gods += 1
				if R.overgod >= 0:
					ogs += 1
			line += "  vs %s %d/%d/%d" % [rivals[ri], w[0] * 100 / N, w[1] * 100 / N, w[2] * 100 / N]
			wall += w[0]
		print(line + "  | avg %d%%" % (wall * 100 / (N * 4)))
	print("plants on your board after a round %.1f | skull damage per fight %.1f | loser skull at end %.1f" % [float(plants_r[0]) / maxi(fights, 1), float(breach_tot) / maxi(fights, 1), float(skull_end) / maxi(tot_m, 1)])
	print("rounds per match %.2f | player God in %d%% | Overgod %d%% | hand peak %d | leader plays %s" % [float(tot_rounds) / tot_m, gods * 100 / tot_m, ogs * 100 / tot_m, hand_peak, str(leaders)])
	var cs := ""
	for k2 in combos.keys():
		cs += "%s %.2f  " % [k2, float(combos[k2]) / maxi(fights, 1)]
	print("combo plants per fight (yours): " + cs)
	quit()
