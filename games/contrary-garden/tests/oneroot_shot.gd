extends SceneTree
## Balance thread 16:44: the One Root glow on the tallest Overgrowth plant.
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
		b.rival_id = "mildew"
		b.start("doom")
		var R = b.R
		var c = R._new_plant("fern")
		c.stage = 3
		R.put(0, Vector2i(2, 0), c)
		var d = R._new_plant("pitcher")
		d.stage = 1
		R.put(0, Vector2i(1, 1), d)
		print("one root ", R.one_root(0, Vector2i(2, 0)), " stats ", R.stats(0, Vector2i(2, 0)))
	if f == 14:
		root.get_texture().get_image().save_png("/tmp/oneroot.png")
		quit()
	return false
