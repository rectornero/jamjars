extends SceneTree
const B := preload("res://scripts/battle/battle_rules.gd")
func _init() -> void:
	B.SHOWDOWN = true
	var gb := {"fern": "2/4", "pitcher": "1/7", "sunflower": "1/5", "moss": "2/8", "cactus": "1/5", "thistle": "2/4", "dandelion": "2/2", "rose": "2/3", "flytrap": "3/2", "daisy": "1/5", "nightshade": "3/3", "snowdrop": "1/3"}
	for sp in gb:
		var R = B.new()
		R.player_arch = "doom"
		R.setup(1, "grimgor")
		for s in 2:
			for y in R.ROWS:
				for x in R.COLS:
					R.put(s, Vector2i(x, y), {})
		var p := Vector2i(1, 1)
		if false:
			p = Vector2i(1, 1)
		R.put(0, p, R._new_plant(sp))
		var st: Dictionary = R.stats(0, p)
		var got := "%d/%d" % [int(st.get("atk", -1)), int(st.get("hp", -1))]
		print("%s grey-box %s port %s %s tile=%s" % [sp, gb[sp], got, "" if got == gb[sp] else "<-- DIFF", R.tile(p)])
	quit(0)
