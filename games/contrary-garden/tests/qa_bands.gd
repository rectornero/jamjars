extends SceneTree
## QA: bot vs bot, every band against every rival, both bots on Normal; win % per pair.
const B := preload("res://scripts/battle/battle_rules.gd")
func _init() -> void:
	B.SHOWDOWN = true
	var bands := ["doom", "pit", "epic", "grim"]
	var rivals := ["kettlebrand", "grimgor", "vex", "mildew"]
	var N := 120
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
					R.bot_plan(0)
					R.bot_plan(1)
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
