extends SceneTree
## QA: real-frame soak of the four games with random mouse/keys at 8x speed, then finish. Look for SCRIPT ERROR in output.
## timeout 120 godot --headless --path . -s tests/qa/minigames_soak.gd -- --shot
var main
var frame := 0
var ids := ["aria", "matilda", "wilhelm", "martin", "clem", "delia", "charlotte", "mara"]
var gi := -1
var g: Control
var f_in := 0
var got := -1
var rng := RandomNumberGenerator.new()

func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	rng.seed = 7
	Engine.time_scale = 8.0

func _next() -> void:
	gi += 1
	if gi >= ids.size():
		return
	main.save.mg = {}
	main._minigame(ids[gi])
	g = null
	for c in main.root.get_children():
		if c.has_signal("finished") and not c.is_queued_for_deletion():
			g = c
	got = -1
	g.finished.connect(func(s): got = s)
	f_in = 0

func _key(k: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = down
	Input.parse_input_event(e)

func _click(p: Vector2, down: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = down
	e.position = p
	e.global_position = p
	Input.parse_input_event(e)

func _process(_d: float) -> bool:
	frame += 1
	if frame < 3:
		return false
	if gi < 0 or got >= 0 or f_in > 900:
		if gi >= 0:
			print("%s: finished=%s score=%d after %d frames" % [ids[gi], got >= 0, got, f_in])
			if got < 0 and is_instance_valid(g):
				for m in ["_on_enough", "_end_early"]:
					if g.has_method(m):
						g.call(m)
				for m in ["_on_done", "_done", "_finish"]:
					if g.has_method(m) and is_instance_valid(g):
						if m == "_finish":
							g.call(m, g._score())
						else:
							g.call(m)
				print("   forced finish -> score %d, evenings %d, hearts %d" % [got, int(main.save.evenings), main.hearts(ids[gi])])
		_next()
		if gi >= ids.size():
			print("soak done")
			return true
		return false
	f_in += 1
	if f_in == 2:
		_key(KEY_SPACE, true)
	if f_in == 3:
		_key(KEY_SPACE, false)
	if f_in > 5 and f_in % 7 == 0:
		var p := Vector2(rng.randf_range(100, 1200), rng.randf_range(100, 650))
		_click(p, true)
	if f_in > 5 and f_in % 7 == 3:
		_click(Vector2(470, 390), false)
	if f_in % 23 == 0:
		_key([KEY_SPACE, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_ENTER, KEY_H, KEY_L][rng.randi() % 8], true)
	if f_in % 23 == 9:
		for k in [KEY_SPACE, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_ENTER, KEY_H, KEY_L]:
			_key(k, false)
	return false
