extends SceneTree
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _save(p: String) -> void:
	root.get_texture().get_image().save_png(p)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.greenhouse = true
		main.save["skins"] = {}
		main.save["week_done"] = true
		main._start(true)
		var g = main.g
		for i in g.cells.size():
			g.cells[i] = {"type": "empty"}
		var put := [[Vector2i(1, 1), "thistle", "A", 4, 2, 0], [Vector2i(2, 1), "thistle", "S", 2, 1, 0], [Vector2i(1, 3), "fern", "B", 3, 3, 0],
			[Vector2i(2, 3), "fern", "S", 1, 2, 0], [Vector2i(4, 2), "rose", "A", 0, 1, 1], [Vector2i(4, 4), "moss", "S", 3, 1, 0], [Vector2i(3, 4), "amp_lily", "BL", 0, 2, 0], [Vector2i(5, 4), "daisy", "AF", 0, 2, 0]]
		for k in put:
			var c = g._new_plant(k[1]); c.form = k[2]; c.still = k[3]; c.water = k[4]; c.wilt = k[5]
			g.cells[g._idx(k[0])] = c
		g.cistern = 5
		main._refresh()
	if f == 30:
		var at: Vector2 = main.PLOT + Vector2(1, 1) * main.CELL + Vector2(41, 41)
		main._gesture_fx("baptise", at, Vector2i(1, 1))
		var at2: Vector2 = main.PLOT + Vector2(4, 2) * main.CELL + Vector2(41, 41)
		main._gesture_fx("sever", at2, Vector2i(4, 2))
		var at3: Vector2 = main.PLOT + Vector2(3, 0) * main.CELL + Vector2(41, 41)
		main._gesture_fx("stone", at3, Vector2i(3, 0))
	if f == 44:
		_save("/tmp/cg_juice_1.png")
		main.g.deaths = [{"pos": Vector2i(2, 3), "cause": "thirst"}]
		main.g.anthems = [{"pos": Vector2i(3, 4), "species": "amp_lily"}]
		main.FxJ.night(main, [{"a": Vector2i(1, 1), "b": Vector2i(2, 1), "winner": 0, "diff": 2}], main.CISTERN_RECT.get_center())
	if f == 80:
		_save("/tmp/cg_juice_2.png")
	if f == 100:
		_save("/tmp/cg_juice_3.png")
		quit()
		return true
	return false
