extends SceneTree
## Standing Ovation's guest daisies carry a GUEST tag on the board.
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
		b.start("epic")
		var R = b.R
		R.put(0, Vector2i(1, 1), R._new_plant("rose"))
		for q in [Vector2i(0, 0), Vector2i(2, 0), Vector2i(3, 1), Vector2i(4, 2)]:
			var gd = R._new_plant("daisy")
			gd["guest"] = true
			R.put(0, q, gd)
		b.bark = {}
	if f == 6:
		b.info = ""
	if f == 16:
		root.get_viewport().get_texture().get_image().save_png("/tmp/guest.png")
		quit()
	return false
