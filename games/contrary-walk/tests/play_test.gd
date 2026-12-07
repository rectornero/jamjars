extends SceneTree
## Plays a whole walk through the real screens: godot --headless --path . -s tests/play_test.gd
## Walks with key presses, talks with E, ties pieces in the notebook, goes home, reaches an ending.

var main
var step := 0
var fails := 0


func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)


func _key(k: int) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	main._unhandled_input(e)


func _check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", what)


func _process(_d: float) -> bool:
	step += 1
	if step == 3:
		var before: int = main.gacha.balance("pebbles")
		main._new_run()
		_check(main.mode == "card", "morning card")
		main._close_to_walk()
		_check(main.mode == "walk", "walking")
		var ids: Array = ["pell", "rafi", "okafor", "board", "fairweather", "bea", "constance", "ruth", "no9", "bench", "event"]
		var guard := 0
		while not main.state.all_known() and guard < 20:
			guard += 1
			for id in ids:
				if (id == "ruth" and not main.state.knows("never_went")) or (id == "event" and not main.S.EVENTS.has(main.state.day)):
					continue
				main.street.ned_x = main.street.x_of(id)
				main.street.update(0.016, 0.0)
				_check(main.street.near == id, "near " + id + " got " + main.street.near)
				_key(KEY_E)
				_check(main.mode == "talk", "talk opens for " + id)
				var n := 0
				while main.mode == "talk" and n < 20:
					_key(KEY_E)
					_key(KEY_E)
					n += 1
				_check(main.mode == "walk", "talk closes for " + id)
			_key(KEY_N)
			_check(main.mode == "notebook", "notebook opens")
			for t in main.S.TRUTHS:
				for p in t.pairs:
					if main.state.pieces.has(p[0]) and main.state.pieces.has(p[1]) and not main.state.knows(t.id):
						main._pick(p[0])
						main._pick(p[1])
						main._tie()
						_check(main.state.knows(t.id), "tie " + t.id)
						main._notebook()
			main._close_to_walk()
			if main.state.all_known():
				break
			main.street.ned_x = main.street.x_of("home")
			main.street.update(0.016, 0.0)
			_key(KEY_E)
			_check(main.mode == "card", "home card")
			main._evening()
			_check(main.mode == "card", "evening page")
			main._morning()
			main._close_to_walk()
		print("truths ", main.state.truths.size(), " on day ", main.state.day, " wrong ties ", main.state.wrong_ties)
		_check(main.state.all_known(), "all truths")
		main.street.ned_x = main.street.x_of("hedge")
		main.street.update(0.016, 0.0)
		_key(KEY_E)
		_check(main.mode == "card", "hedge choice")
		var pin_seen: bool = main.overlay.find_child("*", true, false) != null
		_check(pin_seen, "hedge buttons")
		main._end("pin")
		main._result()
		var after: int = main.gacha.balance("pebbles")
		print("pebbles ", before, " -> ", after)
		_check(after > before, "pebbles earned")
		_check(not main.save.has("run"), "run cleared")
		print("FAILS ", fails)
		return true
	return false
