extends SceneTree
## Drives the real screen through every code path once, to catch runtime errors.
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func click(p: Vector2i, button := MOUSE_BUTTON_LEFT) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.pressed = true
	e.position = main.PLOT + Vector2(p) * main.CELL + Vector2(10, 10)
	main._gui_input(e)
func _process(_d: float) -> bool:
	f += 1
	if f == 2:
		main.save.greenhouse = true
		main._start(true)
		var g = main.g
		# a flower garden that breeds tonight
		for i in g.cells.size():
			g.cells[i] = {"type": "empty"}
		var c = g._new_plant("amp_lily"); c.form = "BL"; g.cells[g._idx(Vector2i(2, 2))] = c
		c = g._new_plant("daisy"); c.form = "B"; c.water = 4; g.cells[g._idx(Vector2i(1, 2))] = c
		c = g._new_plant("rose"); c.form = "A"; c.water = 4; g.cells[g._idx(Vector2i(3, 2))] = c
		main._pick_gesture("listen")
		click(Vector2i(2, 2))
		click(Vector2i(1, 2))
		click(Vector2i(5, 5))
		click(Vector2i(4, 4), MOUSE_BUTTON_RIGHT)
		main._pick_gesture("stone")
		click(Vector2i(5, 5))
		main._pick_gesture("stone")
		click(Vector2i(5, 4))
		main._pick_gesture("uproot")
		click(Vector2i(5, 4))  # third gesture ends the day
		print("after day: day %d, seeds %s, crosses %d" % [g.day, str(g.seeds.get("daisy+rose", 0)), g.crosses.size()])
		main._undo()
		main._end_day()
		main._pick_seed("daisy+rose") if g.seeds.get("daisy+rose", 0) > 0 else null
		main.hover = Vector2i(0, 0)
		main._refresh()
		main._do_abstain()
		main._show_herbarium()
		for sp in ["daisy", "requiem_orchid", "crosses"]:
			main.herb_sp = sp
			main._fill_herbarium()
		main.herb_root.visible = false
		main._show_perfect()
		for i in 50:
			main._tend()
		main.save.devotion = 100000
		main._fill_perfect()
		main.perfect_root.visible = false
	if f == 30:
		var g = main.g
		while not g.over:
			if not g.abstain():
				g.act("stone", Vector2i(0, 0)) if g.can_do("stone", Vector2i(0, 0)) == "" else g.act("uproot", Vector2i(0, 0))
				g.end_day()
		main._after_night()
	if f == 300:
		print("screen %s, tends %d" % [main.screen, main.save.tends])
		main._show_end()
		print("card: ", main._result_card())
		return true
	return false
