extends SceneTree
## Title, settings and notebook at 150% text: xvfb-run godot --path . -s tests/big_text_shot.gd -- out=/tmp/cw
var main
var step := 0
var out := "/tmp/cw"
func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png(out.path_join(n + ".png"))
func _process(_d: float) -> bool:
	step += 1
	match step:
		3: main.settings.values["text_scale"] = 1.5; main._title()
		10: _shot("big_title")
		12: main._settings(main._title)
		20: _shot("big_settings")
		22:
			main._new_run(); main._close_to_walk()
			for id in ["pell", "okafor", "rafi", "fairweather", "bea", "constance"]:
				main.state.meet(id)
			main._notebook()
		30: _shot("big_notebook")
		32: main.settings.values["text_scale"] = 1.0; return true
	return false
