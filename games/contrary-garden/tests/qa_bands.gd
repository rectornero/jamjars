extends SceneTree
## QA: bot vs bot, every band against every rival, both bots on Normal; win % per pair.
## Default: the game's own order (rival plants first on turns 1-3, last on turn 4, via end_planting).
## QA_ORDER=greybox: seats alternate like the grey-box sim (lane_clash_sim.js): in even matches the
## player plans first on turns 1-3 and second on turn 4, in odd matches the rival does. QA_N = matches per pair.
const B := preload("res://scripts/battle/battle_rules.gd")
func _init() -> void:
	B.SHOWDOWN = true
	var bands := ["doom", "pit", "epic", "grim"]
	var rivals := ["kettlebrand", "grimgor", "vex", "mildew"]
	var N := int(OS.get_environment("QA_N")) if OS.get_environment("QA_N") != "" else 120
	var gb_order := OS.get_environment("QA_ORDER") == "greybox"
	print("order: %s, %d per pair" % ["grey-box (alternating seats)" if gb_order else "game order (rival first on turns 1-3)", N])
	var tot := {}
	for bi in 4:
		var line := "%s:" % bands[bi]
		var w_all := 0
		var n_all := 0
		for ri in 4:
			var w := [0, 0, 0]
			var gods := 0
			var rb := ""
			for sd in N:
				var R = B.new()
				R.player_arch = bands[bi]
				R.setup(90000 + sd * 13 + bi * 7 + ri, rivals[ri])
				rb = R.band_of(1)
				var guard := 0
				while R.phase == "plant" and guard < 8:
					guard += 1
					if not gb_order:
						# the game's own order: the rival planted first on turns 1-3, plants last on turn 4
						R.bot_plan(0)
						R.end_planting()
						continue
					var me_first := (sd % 2 == 0) != R.is_last_turn()
					R.bot_plan(0 if me_first else 1)
					R.bot_plan(1 if me_first else 0)
					if not R.is_last_turn():
						R.next_turn()
					else:
						R.fight()
				w[clampi(R.winner, 0, 2)] += 1
				if R.overgod >= 0:
					gods += 1
			line += "  vs %s(%s) %d/%d/%d og%d" % [rivals[ri], rb, w[0] * 100 / N, w[1] * 100 / N, w[2] * 100 / N, gods]
			w_all += w[0]
			n_all += N
		print(line + "  | avg win %d%%" % (w_all * 100 / n_all))
	quit(0)
