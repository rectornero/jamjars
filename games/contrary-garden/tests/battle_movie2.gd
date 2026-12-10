extends SceneTree
## A full board fight: every attack prop, for clips. Stills to /tmp/b2_<frame>.png.
var main
var b
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot() -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/b2_%d.png" % f)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.rival_id = "mildew"
		b.start("pit")
		var R = b.R
		for e in [[0, Vector2i(1, 0), "thistle", 1], [0, Vector2i(2, 0), "rose", 1], [0, Vector2i(3, 0), "fern", 1], [0, Vector2i(2, 1), "daisy", 1],
				[0, Vector2i(1, 1), "dandelion", 1], [0, Vector2i(3, 1), "pitcher", 1],
				[1, Vector2i(1, 0), "moss", 1], [1, Vector2i(2, 0), "nightshade", 1], [1, Vector2i(3, 0), "thistle", 1], [1, Vector2i(2, 1), "rose", 1], [1, Vector2i(1, 1), "fern", 2]]:
			var c = R._new_plant(e[2])
			c.stage = e[3]
			R.put(e[0], e[1], c)
		R.at(0, Vector2i(2, 0)).charge0 = 100
		R.tiles = {Vector2i(0, 0): "pond", Vector2i(4, 1): "altar", Vector2i(2, 2): "spotlight"}
		R.side[0].graves[Vector2i(4, 0)] = true
		R.weather = "rain"
		R.side[0].hand.clear()
		R.side[1].hand.clear()
	if f == 18:
		_shot()
	if f == 20:
		b._tap(b.FIGHT_R.get_center())
	if f > 40 and f % 9 == 0 and f < 330:
		_shot()
	if f == 360:
		quit()
	return false
