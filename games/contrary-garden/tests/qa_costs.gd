extends SceneTree
const B := preload("res://scripts/battle/battle_rules.gd")
func fresh():
	var R = B.new()
	R.player_arch = "doom"
	R.setup(3, "grimgor")
	for s in 2:
		for y in R.ROWS:
			for x in R.COLS:
				R.put(s, Vector2i(x, y), {})
	return R
func _init() -> void:
	B.SHOWDOWN = true
	var gb := {"sow_fern": 2, "sow_pitcher": 2, "sow_sunflower": 2, "sow_amp_lily": 1, "sow_requiem_orchid": 1, "sow_moss": 2, "sow_cactus": 2, "sow_hush_tulip": 1, "sow_thistle": 2, "sow_dandelion": 1, "sow_riot_poppy": 1, "sow_rose": 2, "sow_flytrap": 2, "sow_daisy": 1, "sow_ballad_iris": 1, "sow_nightshade": 2, "sow_snowdrop": 1, "overgrow": 2, "ripen": 3, "baptise": 1, "anthem": 1, "uproot": 3, "frost": 1, "deep_graft": 2, "crowning_night": 3, "fuse": 2, "mosh": 1, "weeds": 1, "wall_of_death": 1, "circle_pit": 3, "seed_burst": 3, "harmony": 1, "grand_chorus": 3, "black_hail": 3, "spore_cloud": 1, "rot_bloom": 3}
	var diffs := []
	for id in gb:
		if B.cost(id) != gb[id]:
			diffs.append("%s %d (grey-box %d)" % [id, B.cost(id), gb[id]])
	print("COST DIFFS: " + ", ".join(diffs))
	# spell effects on a Thistle at (1,1)
	for id in ["baptise", "anthem", "mosh", "overgrow", "harmony"]:
		var R = fresh()
		var p := Vector2i(1, 1)
		R.put(0, p, R._new_plant("thistle"))
		var a: Dictionary = R.stats(0, p)
		R.side[0].hand = [id]
		R.side[0].water = 10
		R.side[0]["played"] = ["overgrow", "ripen", "mosh", "fuse", "seed_burst", "sow_ballad_iris", "sow_nightshade", "spore_cloud"]
		var what: String = R.play(0, 0, p)
		var b: Dictionary = R.stats(0, p)
		print("EFFECT %s on Thistle: %d/%d -> %d/%d (%s) stage %s" % [id, int(a.atk), int(a.hp), int(b.atk), int(b.hp), what, str(R.at(0, p).get("stage"))])
	var R2 = fresh()
	var q := Vector2i(2, 1)
	R2.put(1, q, R2._new_plant("thistle"))
	var a2: Dictionary = R2.stats(1, q)
	R2.side[0].hand = ["frost"]
	R2.side[0].water = 10
	var w2: String = R2.play(0, 0, q)
	var b2: Dictionary = R2.stats(1, q)
	print("EFFECT frost on rival Thistle: %d/%d -> %d/%d (%s)" % [int(a2.atk), int(a2.hp), int(b2.atk), int(b2.hp), w2])
	quit(0)
