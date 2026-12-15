extends SceneTree
## 15 Dec (Nero 06:32-06:35 tombstones -> garden leftovers): the board with fallen-plant beds on both sides.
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
		for q in [Vector2i(1, 0), Vector2i(3, 1)]:
			b.R.side[0].graves[q] = true
		for q in [Vector2i(0, 0), Vector2i(4, 2)]:
			if b.R.at(1, q).is_empty():
				b.R.side[1].graves[q] = true
	if f == 14:
		root.get_texture().get_image().save_png("/tmp/grave_%s.png" % OS.get_environment("OPT"))
		quit()
	return false
