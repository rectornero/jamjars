extends SceneTree
## Monkey test: opens every screen and throws random taps, drags and keys at it. Any script error
## shows in the log (count SCRIPT ERROR). Run with and without -- --portrait.
var main
var f := 0
var phase := 0
var rng := RandomNumberGenerator.new()
const SCREENS := ["title", "cards", "classic", "quiet", "shed", "merch", "wardrobe", "armoury", "perfect", "herbarium", "settings", "help", "ghost"]
const PER := 260
const KEYS := [KEY_SPACE, KEY_ENTER, KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN, KEY_H, KEY_I, KEY_R, KEY_B, KEY_A, KEY_D, KEY_W, KEY_ESCAPE]
func _initialize() -> void:
	rng.seed = 4242
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _open(s: String) -> void:
	print("MONKEY screen ", s)
	for r in [main.shed_root, main.ward_root, main.arm_root, main.merch_root, main.perfect_root, main.herb_root, main.settings_root, main.help_root, main.inspect_root]:
		if r != null and is_instance_valid(r):
			r.visible = false
	if main.cards_root != null:
		main.cards_root.visible = false
	if main.quiet_root != null:
		main.quiet_root.visible = false
	main.save.greenhouse = true
	main._show_title()
	match s:
		"cards": main.show_cards()
		"classic": main._start(true)
		"quiet": main.show_quiet()
		"shed": main._start(true); main.show_shed()
		"merch": main._show_merch()
		"wardrobe": main.show_wardrobe()
		"armoury": main._start(true); main._show_armoury()
		"perfect": main._show_perfect()
		"herbarium": main._start(true); main._show_herbarium()
		"settings": main._show_settings()
		"help": main._start(true); main._show_help()
		"ghost": main._start_ghost()
func _process(_d: float) -> bool:
	f += 1
	if f < 3:
		return false
	var i := (f - 3) / PER
	if i >= SCREENS.size():
		print("MONKEY done")
		quit()
		return false
	if (f - 3) % PER == 0:
		_open(SCREENS[i])
		return false
	var sz := Vector2(root.size)
	var r := rng.randf()
	if r < 0.6:
		var p := Vector2(rng.randf() * sz.x, rng.randf() * sz.y)
		for down in [true, false]:
			var ev := InputEventMouseButton.new()
			ev.button_index = MOUSE_BUTTON_LEFT
			ev.pressed = down
			ev.position = p
			ev.global_position = p
			root.push_input(ev)
	elif r < 0.75:
		var mv := InputEventMouseMotion.new()
		mv.position = Vector2(rng.randf() * sz.x, rng.randf() * sz.y)
		mv.global_position = mv.position
		root.push_input(mv)
	elif r < 0.85:
		var a := Vector2(rng.randf() * sz.x, rng.randf() * sz.y)
		var ev2 := InputEventMouseButton.new()
		ev2.button_index = MOUSE_BUTTON_LEFT
		ev2.pressed = true
		ev2.position = a
		root.push_input(ev2)
		var mv2 := InputEventMouseMotion.new()
		mv2.position = a + Vector2(rng.randf_range(-200, 200), 0)
		mv2.relative = mv2.position - a
		root.push_input(mv2)
		var up := InputEventMouseButton.new()
		up.button_index = MOUSE_BUTTON_LEFT
		up.pressed = false
		up.position = mv2.position
		root.push_input(up)
	elif r < 0.93:
		var k := InputEventKey.new()
		k.keycode = KEYS[rng.randi() % KEYS.size()]
		k.pressed = true
		root.push_input(k)
		var k2 := k.duplicate()
		k2.pressed = false
		root.push_input(k2)
	return false
