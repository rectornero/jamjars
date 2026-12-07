extends SceneTree
## Screens to PNG: xvfb-run godot --path . -s tests/shot.gd -- out=/tmp
var main
var out := "/tmp"
func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	_run()

func _snap(name: String) -> void:
	await process_frame
	await process_frame
	root.get_viewport().get_texture().get_image().save_png(out.path_join("aa_" + name + ".png"))
	print("shot ", name)

func _run() -> void:
	await process_frame
	await _snap("title")
	main._shore_screen()
	await _snap("shore")
	main._start_run()
	await process_frame
	var g = main.game
	g.favours = 900
	g.place("nero", Vector2(860, 400)); g.place("laura", Vector2(560, 430)); g.place("charlotte", Vector2(820, 260))
	g.place("lucene", Vector2(880, 220)); g.place("aria", Vector2(560, 600)); g.place("zephir", Vector2(330, 460))
	g.upgrade("charlotte")
	main._refresh_hud()
	main._call_wave()
	main.speed = 2.0
	g.wave_i = 2; main._call_wave()
	for i in range(700): await process_frame
	g.upgrade("laura"); main.selected = "laura"; main._refresh_hud()
	main._bubble("laura", "Upgraded. Logged, of course."); main._bubble("nero", "Sit down. What did you actually want?")
	await _snap("play")
	g.aboard = 36; main._map_done()
	await _snap("mapdone")
	main.hud.overlay.visible = false
	g.start_map(3); main._enter_map(); g.favours = 900
	g.place("nero", Vector2(780, 520)); g.place("laura", Vector2(520, 360)); g.place("charlotte", Vector2(780, 660 - 140))
	g.place("aria", Vector2(1040, 520)); g.place("zephir", Vector2(420, 400)); g.place("lucene", Vector2(700, 470))
	g.wave_i = 1; main._call_wave()
	for i in range(400): await process_frame
	await _snap("leech")
	g.start_map(2); main._enter_map(); g.favours = 900
	g.place("nero", Vector2(860, 370)); g.place("laura", Vector2(580, 360)); g.place("charlotte", Vector2(860, 560))
	g.place("lucene", Vector2(760, 360)); g.place("aria", Vector2(300, 300)); g.place("mara", Vector2(600, 160))
	main._call_wave()
	for i in range(260): await process_frame
	await _snap("pumphouse")
	main._stall()
	await _snap("stall")
	g.over = true; g.won = true; g.leech_calmed = true; g.aboard = 150; g.met = 160; g.aboard_by = {"slime": 40, "moth": 38, "armadillo": 22, "eel": 20, "goat": 12, "jelly": 17, "leech": 1}
	main._finish()
	await _snap("ending")
	main._results()
	await _snap("result")
	quit()
