extends SceneTree
## Renders the banner screen to PNG: xvfb-run godot --path kit -s tests/shot.gd
var demo
var step := 0
func _initialize() -> void:
	demo = load("res://demo/demo.tscn").instantiate()
	root.add_child(demo)
func _process(_d: float) -> bool:
	step += 1
	if step == 8:
		_save("/tmp/jj_banner.png")
		demo.gacha.add_resource("mulch", 300)
		demo.settings.values["reduce_motion"] = true
		var panel = demo.get_child(0)
		panel._do_pull("mulch", 10)
	if step == 14:
		_save("/tmp/jj_reveal.png")
		var panel = demo.get_child(0)
		panel._close_overlay()
		panel._select("frost_tour")
	if step == 20:
		_save("/tmp/jj_banner2.png")
		demo.get_child(0)._show_gag()
	if step == 26:
		_save("/tmp/jj_gag.png")
		return true
	return false
func _save(p: String) -> void:
	root.get_texture().get_image().save_png(p)
