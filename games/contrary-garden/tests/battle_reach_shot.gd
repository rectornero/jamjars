extends SceneTree
## Rows + reach preview (Nero 14:30, option C). Stills /tmp/reach_*.png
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
		R.put(1, Vector2i(2, 0), R._new_plant("thistle"))
		R.put(1, Vector2i(2, 1), R._new_plant("rose"))
		R.put(1, Vector2i(3, 2), R._new_plant("daisy"))
		R.side[0].hand = ["sow_fern", "sow_nightshade", "sow_daisy"]
		R.side[0].water = 6
		b.focus_i = 0
	if f == 8:
		root.get_texture().get_image().save_png("/tmp/reach_card.png")
		b._choose_focus()
		b.pend = Vector2i(2, 0)
	if f == 16:
		root.get_texture().get_image().save_png("/tmp/reach_fern.png")
		b.sel = 1
		b.pend = Vector2i(1, 2)
	if f == 24:
		root.get_texture().get_image().save_png("/tmp/reach_ns.png")
		quit()
	return false
