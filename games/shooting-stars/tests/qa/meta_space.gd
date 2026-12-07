extends SceneTree
## QA (meta): does Space (special key) on the result screen relaunch? XDG_DATA_HOME=/tmp/qa/meta_xdg timeout 60 godot --headless --path . -s tests/qa/meta_space.gd
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	var m = load("res://main.tscn").instantiate(); root.add_child(m)
	for i in 3: await process_frame
	m._result({"endless": false, "bosses": 1, "cleared": true, "retreated": false, "sparks": 10, "lost": 0, "kills": 5, "hits": 0, "time": 80.0, "stage": 0, "ship": "contrary", "pilot": "nero"}, [])
	for i in 3: await process_frame
	var s0 = m.sortie
	var e := InputEventKey.new(); e.keycode = KEY_SPACE; e.physical_keycode = KEY_SPACE; e.pressed = true
	root.push_input(e)
	var e2 := InputEventKey.new(); e2.keycode = KEY_SPACE; e2.physical_keycode = KEY_SPACE; e2.pressed = false
	root.push_input(e2)
	for i in 3: await process_frame
	print("SPACE on result relaunched sortie: %s" % (m.sortie != s0 and m.sortie != null))
	quit()
