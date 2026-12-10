extends SceneTree
## Fuse preview: link to a touching partner, or the plant it pulls from the deck. Still /tmp/fuse_place.png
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
		b.rival_id = "vex"
		b.start("pit")
		b.bark = {}
		var R = b.R
		R.put(0, Vector2i(1, 0), R._new_plant("thistle"))
		R.put(0, Vector2i(2, 0), R._new_plant("daisy"))
		R.put(0, Vector2i(4, 2), R._new_plant("thistle"))
		R.side[0].pile.append("sow_rose")
		R.side[0].hand = ["fuse", "mosh", "sow_thistle"]
		R.side[0].water = 4
		b.focus_i = 0
		b._choose_focus()
	if f == 14:
		root.get_viewport().get_texture().get_image().save_png("/tmp/fuse_place.png")
		quit()
	return false
