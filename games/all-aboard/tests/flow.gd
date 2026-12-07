extends SceneTree
## Plays a whole run through main.gd (screens, map changes, ending): xvfb-run godot --path . -s tests/flow.gd [-- god]
var main
func _init() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	_run()

func _run() -> void:
	await process_frame
	Engine.time_scale = 1.0; Engine.max_fps = 0
	main.difficulty = "calm"
	main._start_run()
	var spots := [[Vector2(860, 400), Vector2(560, 430), Vector2(820, 250), Vector2(330, 460), Vector2(560, 610), Vector2(880, 200)],
		[Vector2(780, 360), Vector2(520, 420), Vector2(1000, 520), Vector2(420, 470), Vector2(760, 470), Vector2(840, 360)],
		[Vector2(860, 370), Vector2(580, 360), Vector2(860, 560), Vector2(600, 160), Vector2(300, 300), Vector2(760, 360)],
		[Vector2(780, 520), Vector2(520, 360), Vector2(780, 500), Vector2(1040, 520), Vector2(420, 400), Vector2(700, 470)]]
	var frames := 0
	while main.screen in ["play"] and frames < 60000:
		frames += 1
		var g = main.game
		if "god" in OS.get_cmdline_user_args():
			g.mess = 0   # smoke-test every map and the ending, whatever the bot's placing
		var k := 0
		for id in ["nero", "laura", "charlotte", "zephir", "aria", "lucene"]:
			if not g.crew[id].placed and g.favours >= g.hire_cost(id):
				var p: Vector2 = spots[g.map_i][k]
				for dy in [0, 40, -40, 80, -80]:
					if g.place(id, p + Vector2(0, dy)): break
			k += 1
		for id in ["charlotte", "lucene", "nero", "laura", "aria", "zephir"]:
			if g.upgrade_cost(id) > 0 and g.favours > g.upgrade_cost(id) + 30: g.upgrade(id)
		if main.hud.has("overlay") and main.hud.overlay.visible:
			print("map done ", g.map_i, " aboard ", g.aboard, " mess ", g.mess)
			g.start_map(g.map_i + 1); g.take_find("jam"); main._enter_map()
		elif g.can_start_wave():
			main._call_wave()
		await process_frame
	print("screen ", main.screen, " frames ", frames, " aboard ", main.game.aboard, "/", main.game.met, " mess ", main.game.mess, " leech ", main.game.leech_calmed)
	if main.screen == "ending":
		main.ending_step = 2; main._results()
	await process_frame
	print("final screen ", main.screen, " ", main.result.get("verdict", ""))
	quit()
