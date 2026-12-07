extends SceneTree
## Screens to PNG: xvfb-run godot --path . -s tests/shot.gd -- out=/tmp/cp
## Plays a few moves of a room so the screenshot shows fear, a jar and Hornwall shivering.

var out := "/tmp/cp"
var main


func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
	DirAccess.make_dir_recursive_absolute(out)
	main = load("res://main.tscn").instantiate()
	main.fade_enabled = false
	root.add_child(main)
	_run()


func _wait(n := 6) -> void:
	for i in n:
		await process_frame


func _shot(name: String) -> void:
	await _wait(8)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join(name + ".png"))
	print("shot ", name)


func _run() -> void:
	await _wait()
	main.show_title()
	await _shot("title")
	main.save.seen_opening = true
	main.show_road()
	await _shot("road")
	main.start_room(3, true)
	await _shot("intro")
	main.start_room(3, false)
	for d in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(0, 1), Vector2i(1, 0)]:
		main.act(d)
		await _wait(12)
	await _shot("play")
	main.start_room(3, false)
	var juiced := false
	for ch in "RDDRU.RRDRRRRRDD":
		var full := 0
		for k in main.board.jars: full += int(main.board.jars[k] != "")
		main.act(preload("res://scripts/solver.gd").ACTS[ch])
		var full2 := 0
		for k in main.board.jars: full2 += int(main.board.jars[k] != "")
		if full2 > full and not juiced:
			juiced = true
			await _wait(4)
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(out.path_join("juice-jar.png"))
		await _wait(10)
	await _wait(5)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out.path_join("juice-win.png"))
	for i in [6, 8, 10, 11, 17, 18, 19, 20, 26, 27, 28]:
		if i < main.LV.ROOMS.size():
			main.start_room(i, false)
			await _shot("room%02d" % (i + 1))
	main.show_ending()
	await _shot("ending")
	main.show_settings()
	await _shot("settings")
	main.show_dreams("TITHE")
	await _shot("dreams")
	main._start_dream("TITHE")
	for k in 200:
		await process_frame
		if main.screen == "play": break
	await _shot("dream-room")
	main.start_room(19, false)
	main.show_notes()
	await _shot("notes")
	main._notes.queue_free()
	main.show_wardrobe()
	await _shot("wardrobe")
	main.gacha.add_resource("nerve", 50)
	main.show_gacha()
	await _shot("gacha")
	quit()
