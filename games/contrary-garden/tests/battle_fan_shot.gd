extends SceneTree
## 14 Dec feel pass: fanned hand on the board (idle, chosen card with targets, drag, peek).
var main
var b
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
var big := "--big" in OS.get_cmdline_user_args()
func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/fan%s_%s.png" % ["big" if big else "", n])
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		if OS.get_environment("SPINE") != "":
			load("res://scripts/battle/battle_screen.gd").SPINE_STYLE = OS.get_environment("SPINE")
		if big:
			var BS = load("res://scripts/battle/battle_screen.gd")
			BS.FAN_W = 184.0; BS.FAN_H = 272.0; BS.FAN_Y = 936.0
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("grim")
		var R = b.R
		R.tiles = {Vector2i(0, 0): "pond", Vector2i(3, 2): "altar", Vector2i(2, 1): "spotlight", Vector2i(4, 0): "hedge"}
		R.side[0].hand = ["sow_moss", "sow_nightshade", "frost", "weeds", "uproot", "reaper"]
		R.sort_hand(0)
		R.side[0].water = 6
		var c = R._new_plant("fern")
		c.stage = 1
		R.put(1, Vector2i(1, 0), c)
		R.put(0, Vector2i(1, 0), R._new_plant("moss"))
		R.side[0].graves[Vector2i(2, 0)] = true
	if f == 12:
		_shot("hand")
		b.sel = 2
		b.info = ""
		b.focus_a = 1.0
	if f == 15:
		_shot("chosen")
		b.sel = -1
		b.drag = {"card": 0, "v": b._cell(0, Vector2i(1, 0)).get_center()}
	if f == 16:
		_shot("drag")
		b.drag = {}
		b.peek_card = "frost"
	if f == 20:
		_shot("peek")
		quit()
	return false
