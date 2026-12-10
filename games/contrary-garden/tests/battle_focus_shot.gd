extends SceneTree
## Nero 13:48: one focused card, swipe for others. Stills /tmp/fc_*.png
var main
var b
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/fc_%s.png" % n)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.rival_id = "vex"
		b.start("pit")
		b.bark = {}
		b.R.side[0].hand = ["sow_thistle", "mosh", "fuse", "reaper", "hl_rose"]
		b.R.side[0].water = 3
	if f == 12:
		_shot("plant")
		b._swipe(1)
	if f == 30:
		_shot("spell")
		b._swipe(1)
		b._swipe(1)
	if f == 48:
		_shot("god")
		b._swipe(1)
	if f == 66:
		_shot("headliner")
		quit()
	return false
