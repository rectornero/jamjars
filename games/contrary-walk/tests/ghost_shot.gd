extends SceneTree
## Ghost walk to PNG mid-way: xvfb-run godot --path . -s tests/ghost_shot.gd -- out=/tmp/cw
var main
var step := 0
var out := "/tmp/cw"
func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	step += 1
	if step == 3:
		main._ghost()
	if main.mode == "ghost" and main._ghost_t > 6.5 and not has_meta("shot"):
		set_meta("shot", true)
		root.get_viewport().get_texture().get_image().save_png(out.path_join("ghost.png"))
		print("ghost shot at ", main._ghost_t, " truths ", main.state.truths.size(), " x ", main.street.ned_x)
	if step > 3 and main.mode == "title":
		print("ghost ended at step ", step)
		return true
	return step > 3000
