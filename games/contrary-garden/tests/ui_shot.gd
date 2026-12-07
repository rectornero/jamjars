extends SceneTree
## UI overhaul screens to PNG: xvfb-run godot --path . -s tests/ui_shot.gd  (writes /tmp/ui_*.png)
var main
var step := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	step += 1
	if step == 10:
		_save("/tmp/ui_title.png")
		main._start(true)
		main.tut.begin()
	if step == 20:
		main.hover = main.tut._first_plant()
		main.gesture = "baptise"
		main._refresh()
	if step == 30:
		_save("/tmp/ui_week1.png")
		main.tut.finish()
		var g = main.g
		for i in g.cells.size():
			g.cells[i] = {"type": "empty"}
		var put = func(p: Vector2i, sp: String, form: String, extra: Dictionary = {}):
			var c = g._new_plant(sp)
			c.form = form
			c.water = 3
			c.merge(extra, true)
			g.cells[g._idx(p)] = c
		put.call(Vector2i(0, 0), "fern", "A", {"still": 3})
		put.call(Vector2i(1, 1), "rose", "B", {"still": 5, "fury": 2, "scars": 1, "wins": 4})
		put.call(Vector2i(2, 1), "thistle", "A", {"still": 2})
		put.call(Vector2i(4, 1), "amp_lily", "BL")
		put.call(Vector2i(0, 2), "daisy", "B", {"still": 7})
		put.call(Vector2i(3, 2), "moss", "A", {"still": 4})
		put.call(Vector2i(2, 2), "fern", "S")
		put.call(Vector2i(1, 3), "nightshade", "B", {"still": 6})
		put.call(Vector2i(4, 3), "hush_tulip", "BL")
		put.call(Vector2i(3, 4), "rose", "A", {"still": 2})
		put.call(Vector2i(5, 4), "daisy", "S")
		put.call(Vector2i(0, 5), "thistle", "S")
		put.call(Vector2i(3, 5), "fern", "A")
		put.call(Vector2i(5, 5), "moss", "A", {"water": 0})
		g.cells[g._idx(Vector2i(3, 0))] = {"type": "stone"}
		g.cells[g._idx(Vector2i(2, 4))] = {"type": "stone"}
		g.cells[g._idx(Vector2i(5, 2))] = {"type": "grave", "name": "Rose Bud", "epitaph": "It wanted water. You wanted to watch.", "species": "rose"}
		main.hover = Vector2i(1, 1)
		main.gesture = "baptise"
		main._refresh()
	if step == 40:
		_save("/tmp/ui_play.png")
		main.gesture = "sow"
		main.hover = Vector2i(5, 0)
		main._refresh()
	if step == 48:
		_save("/tmp/ui_sow.png")
		main.hover = Vector2i(-1, -1)
		main.g.gestures_today = 3
		main.gesture = "listen"
		main._refresh()
	if step == 58:
		_save("/tmp/ui_dusk.png")
		main._show_inspect(Vector2i(1, 1))
	if step == 68:
		_save("/tmp/ui_inspect.png")
		main.inspect_root.visible = false
		main._show_settings()
	if step == 76:
		_save("/tmp/ui_settings.png")
		main.settings_root.visible = false
		main._show_help()
	if step == 84:
		_save("/tmp/ui_help.png")
		main.help_root.visible = false
		main._show_herbarium()
	if step == 94:
		_save("/tmp/ui_herb.png")
		quit()
		return true
	return false
func _save(p: String) -> void:
	root.get_texture().get_image().save_png(p)
