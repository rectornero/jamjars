extends SceneTree
## Records a short preview: xvfb-run godot --path . --write-movie /tmp/qgt/qg.avi --fixed-fps 30 -s tests/trailer.gd
var main

func _init() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	_run()

func _wait(t: float) -> void:
	await create_timer(t).timeout

func _run() -> void:
	await process_frame
	await _wait(3.0)
	main._start_day(3)
	await _wait(3.0)
	main._watch()
	while main.screen != "evening":
		await _wait(0.2)
	await _wait(6.0)
	main._show("book")
	await _wait(3.0)
	main._show("lost")
	await _wait(3.0)
	main._show("title")
	await _wait(2.0)
	quit()
