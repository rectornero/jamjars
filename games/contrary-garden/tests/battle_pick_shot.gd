extends SceneTree
## Nero 13:24: pick from a big list, then place. Stills: /tmp/pk_cards, pk_place, pk_board.
var main
var b
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/pk_%s.png" % n)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("grim")
		b.bark = {}
		b.R.side[0].hand = ["sow_moss", "sow_nightshade", "frost", "weeds", "uproot", "reaper", "black_hail"]
		b.R.side[0].water = 4
		b.R.put(1, Vector2i(1, 0), b.R._new_plant("fern"))
	if f == 10:
		_shot("cards")
		b._tap(b._row_rect(1, 7).get_center())
	if f == 14:
		_shot("place")
		b._tap(b._cell(0, Vector2i(2, 0)).get_center())
	if f == 18:
		_shot("after")
		b.pmode = "board"
	if f == 22:
		_shot("board")
		quit()
	return false
