extends SceneTree
## 14 Dec (Nero 13:11): inspect panel in the middle (hand card, spell, board plant) + target marking.
var main
var b
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/insp_%s.png" % n)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("grim")
		var R = b.R
		R.side[0].hand = ["sow_moss", "sow_nightshade", "frost", "weeds", "uproot", "reaper"]
		R.sort_hand(0)
		R.side[0].water = 6
		R.put(0, Vector2i(1, 0), R._new_plant("moss"))
		R.put(0, Vector2i(2, 1), R._new_plant("rose"))
		R.put(1, Vector2i(2, 0), R._new_plant("thistle"))
		b.info = ""
	if f == 10:
		b.sel = 1
	if f == 30:
		_shot("plant")
		b.sel = 2
	if f == 50:
		_shot("spell")
		b.sel = -1
		b.insp = [1, Vector2i(2, 0)]
	if f == 70:
		_shot("board")
		b.insp = []
		b._played("frost", 1, Vector2i(2, 0), "frost")
	if f == 76:
		_shot("fly")
	if f == 100:
		_shot("mark")
		quit()
	return false
