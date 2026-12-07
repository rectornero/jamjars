extends SceneTree
## v0.6 screens: a walk event (the van, day 4) and Ruth Hollis at No. 9.
## xvfb-run godot --path . -s tests/v06_shot.gd -- out=/tmp/cw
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
	match step:
		3:
			main._new_run(); main._close_to_walk()
			main.state.day = 4
			main.state.pieces = ["sister_moved", "sister_asking"]
			main.state.tie("sister_moved", "sister_asking")
			main.dk_target = main.state.darkness()
			main.street.ned_x = 1080.0
		40: root.get_viewport().get_texture().get_image().save_png(out.path_join("v06_van.png"))
		42: main.street.ned_x = 2700.0
		60: main._interact("ruth")
		70: root.get_viewport().get_texture().get_image().save_png(out.path_join("v06_ruth.png"))
		72: return true
	return false
