extends SceneTree
## Nero 23:41 "plants overlap in views": a crowded board, drawn back to front -> /tmp/overlap.png
var main
var b
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("grim")
		var R = b.R
		var sps := ["moss", "nightshade", "thistle", "rose", "cactus"]
		for s in 2:
			for y in 3:
				for x in 5:
					if (x + y + s) % 2 == 0 or y == 1:
						var c = R._new_plant(sps[(x + y * 2) % sps.size()])
						c.stage = (x + y) % 3
						R.put(s, Vector2i(x, y), c)
		b.info = ""
	if f == 20:
		root.get_texture().get_image().save_png("/tmp/overlap.png")
		quit()
	return false
