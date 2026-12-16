extends SceneTree
## Overlays reachable from the portrait classic year (help, settings, inspect).
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _save(p: String) -> void:
	root.get_texture().get_image().save_png(p)
func _process(_d: float) -> bool:
	f += 1
	if f == 4:
		main.save["week_done"] = true
		main._start(false)
	if f == 8:
		main._show_help()
	if f == 12:
		_save("/tmp/cg_ov_help.png")
		main.help_root.visible = false
		main._show_settings()
	if f == 16:
		_save("/tmp/cg_ov_settings.png")
		main.settings_root.visible = false
		var c = main.g._new_plant("thistle"); c.form = "B"; c.water = 3
		main.g.cells[7] = c
		main._show_inspect(Vector2i(1, 1))
	if f == 20:
		_save("/tmp/cg_ov_inspect.png")
		quit()
	return false
