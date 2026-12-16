extends SceneTree
## Giant footprint mockups (Nero 22:52): a Colossus with plants around it.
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
		b.start("doom")
		var R = b.R
		R.tiles = {}
		for q in R.plants(0): R.put(0, q, {})
		for q in R.plants(1): R.put(1, q, {})
		var mode := OS.get_environment("MOCK")
		if mode == "":
			var g = R._new_plant("fern"); g.stage = 4
			R.put(0, Vector2i(1, 1), g)
			R.put(0, Vector2i(2, 1), R._new_plant("thistle"))
			R.put(0, Vector2i(1, 2), R._new_plant("daisy"))
			R.put(0, Vector2i(2, 2), R._new_plant("amp_lily"))
		elif mode == "foot":
			var g = R._new_plant("fern"); g.stage = 4
			R.put(0, Vector2i(1, 1), g)
			R.put(0, Vector2i(2, 1), R._new_plant("thistle"))
			R.put(0, Vector2i(1, 2), R._new_plant("daisy"))
			R.put(0, Vector2i(0, 1), R._new_plant("amp_lily"))
			var t3 = R._new_plant("thistle"); t3.stage = 3
			R.put(0, Vector2i(4, 1), t3)
			var gg = R._new_plant("moss"); gg.stage = 5
			R.put(1, Vector2i(2, 1), gg)
			R.put(1, Vector2i(3, 1), R._new_plant("nightshade"))
			R._giant_room(0)
			R._giant_room(1)
		elif mode == "shove":
			R.put(0, Vector2i(3, 0), R._new_plant("thistle"))
			R.put(0, Vector2i(0, 2), R._new_plant("daisy"))
			R.put(0, Vector2i(3, 2), R._new_plant("amp_lily"))
		R.put(0, Vector2i(3, 1), R._new_plant("rose"))
		if OS.get_environment("MOCK") != "foot":
			R.put(1, Vector2i(2, 0), R._new_plant("moss"))
			R.put(1, Vector2i(1, 1), R._new_plant("nightshade"))
		b.info = ""
	if f == 12 and OS.get_environment("MOCK") == "foot":
		root.get_texture().get_image().save_png("/tmp/giant_foot_fly.png")
	if f == 40:
		root.get_texture().get_image().save_png("/tmp/giant_%s.png" % (OS.get_environment("MOCK") if OS.get_environment("MOCK") != "" else "now"))
		var cells := []
		for y in 3:
			for x in 5:
				var r: Rect2 = b._cell(0, Vector2i(x, y))
				cells.append("%d,%d:%d,%d,%d,%d" % [x, y, r.position.x, r.position.y, r.size.x, r.size.y])
		print("CELLS ", " ".join(cells))
		print("K ", b.k, " BOFF ", b.boff)
		quit()
	return false
