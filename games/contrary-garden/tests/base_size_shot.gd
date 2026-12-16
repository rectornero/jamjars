extends SceneTree
## Nero 15 Dec 10:41 base plants too small: seedlings + buds of every band on both sides. env BB=0 turns the boost off.
var main
var b
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		var BS = load("res://scripts/battle/battle_screen.gd")
		BS.BASE_BOOST = OS.get_environment("BB") != "0"
		if OS.get_environment("SPS") == "0":
			BS.SP_SCALE = {}
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("doom")
		var R = b.R
		var sps := ["moss", "thistle", "fern", "rose", "nightshade", "daisy", "cactus", "pitcher", "snowdrop", "flytrap"]
		var i := 0
		for s in 2:
			for y in 2:
				for x in 5:
					var c = R._new_plant(sps[i % sps.size()])
					c.stage = y if s == 0 else 1 - y
					R.put(s, Vector2i(x, y + (1 if s == 0 else 0)), c)
					i += 1
		b.bark = {}
	if f == 14:
		root.get_viewport().get_texture().get_image().save_png("/tmp/base_%s%s.png" % ["off" if OS.get_environment("BB") == "0" else "on", "_nosps" if OS.get_environment("SPS") == "0" else ""])
		quit()
	return false
