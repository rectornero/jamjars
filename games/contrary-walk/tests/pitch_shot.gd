extends SceneTree
## The delivery screenshot: the same street, pastel on day 1 and dark once all five truths are known.
## xvfb-run godot --path . -s tests/pitch_shot.gd -- out=/tmp/cw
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
	if step == 5:
		main._new_run()
		main._close_to_walk()
		main.street.ned_x = 2350.0
		main.street.cam_x = 1900.0
	if step == 30:
		root.get_viewport().get_texture().get_image().save_png(out.path_join("pitch_light.png"))
		for t in main.S.TRUTHS:
			main.state.truths.append(t.id)
		for p in main.S.PIECES:
			main.state.pieces.append(p)
		main.state.day = 6
		main.dk_target = 1.0
		main.K.dk = 1.0
	if step == 60:
		root.get_viewport().get_texture().get_image().save_png(out.path_join("pitch_dark.png"))
		return true
	return false
