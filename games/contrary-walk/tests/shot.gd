extends SceneTree
## Screens to PNG: xvfb-run godot --path . -s tests/shot.gd -- out=/tmp/cw
## Plays through on its own: title, a pastel walk, a talk, the notebook, a truth, a dark Row, the gacha, an ending.

var main
var step := 0
var out := "/tmp/cw"


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
	DirAccess.make_dir_recursive_absolute(out)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)


func _shot(name: String) -> void:
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(out.path_join(name + ".png"))
	print("shot ", name)


func _process(_d: float) -> bool:
	step += 1
	match step:
		10: _shot("01_title")
		12: main._new_run()
		20: _shot("02_day1_card")
		22:
			main._close_to_walk()
			main.street.ned_x = 600.0
		40: _shot("03_walk_pastel")
		42: main._interact("pell")
		44: main._talk_next(); main._talk_next()
		50: _shot("04_talk")
		52:
			for i in 6: main._talk_next()
			for id in ["okafor", "rafi", "fairweather", "bea", "constance", "board", "no9", "bench"]:
				main.state.meet(id)
			main.state.end_day()
			for id in ["pell", "okafor", "rafi", "fairweather", "bea", "constance", "board", "no9"]:
				main.state.meet(id)
			main._notebook()
			main._pick("sister_moved")
			main._pick("sister_asking")
		60: _shot("05_notebook")
		62: main._tie()
		75: _shot("06_truth")
		80:
			main.state.tie("forwarding", "donation")
			main.state.end_day()
			for id in ["pell", "okafor", "bea", "board"]:
				main.state.meet(id)
			main.state.tie("abara_letter", "homes_ltd")
			main.dk_target = main.state.darkness()
			main._close_to_walk()
			main.street.ned_x = 1500.0
		200: _shot("07_walk_dusk")
		202:
			main.state.end_day()
			for id in ["pell", "okafor", "bea", "constance"]:
				main.state.meet(id)
			main.state.tie("typewriter", "smudged")
			main.state.tie("pudding", "carpet")
			main.dk_target = main.state.darkness()
			main.street.ned_x = 2900.0
		330: _shot("08_walk_dark")
		332: main._hedge_choice()
		340: _shot("09_hedge")
		342: main._end("tell")
		350: _shot("10_ending")
		352: main._result()
		360: _shot("11_result")
		362: main._gacha()
		380: _shot("12_gacha")
		382: main._title(); main._wardrobe()
		390: _shot("13_wardrobe")
		392: return true
	return false
