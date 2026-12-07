extends SceneTree
const Sortie := preload("res://scripts/sortie.gd")
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	for k in [KEY_SPACE, KEY_X, KEY_K, KEY_SHIFT]:
		var s = Sortie.new()
		s.setup({"ship": "contrary", "pilot": "nero", "gear": [], "stage": 0, "font": ThemeDB.fallback_font, "bot": false, "seed": 3})
		root.add_child(s); s.set_process(false)
		s.kills = 8; s._process(1.0/60.0)
		var e := InputEventKey.new(); e.keycode = k; e.physical_keycode = k; e.pressed = true
		s._unhandled_input(e)
		print("special key %s during pick: picking=%s took=%s" % [OS.get_keycode_string(k), s.picking, s.pw])
		s.free()
	quit()
