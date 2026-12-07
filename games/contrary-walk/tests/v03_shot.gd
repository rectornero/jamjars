extends SceneTree
## v0.3 screens: evening diary, a truth reaction, the hedge with three choices, the noticeboard ending.
## xvfb-run godot --path . -s tests/v03_shot.gd -- out=/tmp/cw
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
		3:
			main._new_run(); main._close_to_walk()
			for d in 2:
				for id in ["pell", "okafor", "rafi", "fairweather", "bea", "constance", "board", "no9"]:
					main.state.meet(id)
				main.state.end_day()
			for id in ["pell", "okafor", "rafi", "board", "constance"]:
				main.state.meet(id)
			main.state.tie("sister_moved", "sister_asking")
			main._evening()
		12: _shot("v03_evening")
		14:
			main._morning(); main._close_to_walk()
			main.street.ned_x = main.street.x_of("okafor")
			main.street.update(0.016, 0.0)
			main._interact("okafor")
		24: _shot("v03_reaction")
		26:
			for t in main.S.TRUTHS:
				if not main.state.knows(t.id): main.state.truths.append(t.id)
			main.dk_target = 1.0
			main._close_to_walk()
			main.street.ned_x = 2560.0
		120: _shot("v03_watching")
		122: main._hedge_choice()
		130: _shot("v03_hedge")
		132: main._end("pin")
		140: _shot("v03_pin")
		142: return true
	return false
