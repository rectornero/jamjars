extends SceneTree
## Monkey test: random actions on every screen, looking for script errors.
## godot --headless --path . -s tests/fuzz.gd
var main

func _init() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	_run()

func _run() -> void:
	await process_frame
	var rng := RandomNumberGenerator.new()
	rng.seed = int(OS.get_environment("FUZZ_SEED")) if OS.get_environment("FUZZ_SEED") != "" else 7
	for step in 400:
		var k := rng.randi() % 12
		match k:
			0: main._start_day(rng.randi() % 14)
			1: main._start_free()
			2: if main.screen == "desk" or main.screen == "morning":
				if main.screen == "morning": main._show("desk")
				var d = main.day
				main._assign(d.reqs[rng.randi() % d.reqs.size()], d.advs[rng.randi() % d.advs.size()])
			3: if main.screen == "desk": main._chat(main.day.advs[rng.randi() % main.day.advs.size()])
			4: if main.screen == "desk": main._hint()
			5: if main.screen == "desk" and main.assign.size() == main.day.reqs.size(): main._send_off()
			6: main._show(["title", "ledger", "book", "settings", "credits", "lost"][rng.randi() % 6])
			7: if main.screen == "desk": main._click_adv(main.day.advs[rng.randi() % main.day.advs.size()])
			8: if main.screen == "desk": main._click_req(main.day.reqs[rng.randi() % main.day.reqs.size()])
			9: main.settings.set_value("text_scale", [1.0, 1.25, 1.5][rng.randi() % 3]); main._apply_settings()
			10: main._show("farewell")
			11: if main.screen == "desk":
				for rid in main.day.reqs:
					main._assign(rid, main.day.solution[rid])
				main._send_off()
		await process_frame
	main.settings.set_value("text_scale", 1.0)
	print("FUZZ DONE")
	quit()
