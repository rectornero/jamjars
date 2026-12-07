extends SceneTree
## Random clicks and keys through the real input path (except the window close), counting script errors by eye.
## xvfb-run godot --path . -s tests/mash.gd
var main

func _init() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	_run()

func _run() -> void:
	await process_frame
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for step in 2500:
		if main.screen == "title" and rng.randf() < 0.5:
			main._show(["ledger", "book", "lost"][rng.randi() % (2 if OS.get_environment("NOLOST") != "" else 3)])
		var p := Vector2(rng.randf_range(0, 1280), rng.randf_range(0, 720))
		if OS.get_environment("NOLOST") != "" and main.screen == "lost":
			main._show("title")
			continue
		if main.screen == "title" and p.x < 360 and p.y > 590:
			continue  # skip "Close the Desk"
		var down := InputEventMouseButton.new()
		down.button_index = MOUSE_BUTTON_LEFT
		down.position = p
		down.global_position = p
		down.pressed = true
		root.push_input(down)
		var up := down.duplicate()
		up.pressed = false
		root.push_input(up)
		if rng.randf() < 0.05:
			var k := InputEventKey.new()
			k.keycode = KEY_ESCAPE
			k.pressed = true
			root.push_input(k)
		await process_frame
	print("MASH DONE on ", main.screen)
	quit()
