extends SceneTree
## Tactile choice cards: a mouse hold completes and picks, a drag picks, a sealed card never picks.
## Saves /tmp/warm_choices.png with cards mid-interaction.
var TC = load("res://scripts/warm/tactile_choices.gd")
var box
var picked: Array = []
var warm_max := 0.0
var t := 0.0
var step := 0
var fails := 0
var opts := [
	["Tell him the sea sounds like breathing tonight.", 1, []],
	["Take his hand.", 2, []],
	["Sit closer on the bench.", 1, []],
	["Ask him to stay the night on deck.", 3, [], {"gate": "when he's rested", "met": false}],
	["Read him the letter you kept.", 2, [], {"gate": "after the storm", "met": true}],
]


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":   # drags and the picture need a real display: run it under xvfb without --headless
		print("warm_choices_test: SKIP (needs a display: xvfb-run godot --path . -s tests/warm_choices_test.gd)")
		quit()
		return
	var bg := ColorRect.new()
	bg.color = Color("#3a2450")
	bg.size = Vector2(1280, 720)
	root.add_child(bg)
	var title := Label.new()
	title.text = "What do you do?"
	title.add_theme_font_override("font", load("res://assets/fonts/Cinzel.ttf"))
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Color("#f5e9d4"))
	title.position = Vector2(84, 96)
	root.add_child(title)
	box = TC.new()
	box.position = Vector2(80, 150)
	box.size = Vector2(620, 0)
	root.add_child(box)
	box.setup({"body": load("res://assets/fonts/Nunito.ttf"), "hand": load("res://assets/fonts/Caveat.ttf"), "title": load("res://assets/fonts/Cinzel.ttf")}, false, func(x: int) -> int: return x)
	box.warmth.connect(func(l: float) -> void: warm_max = maxf(warm_max, l))
	_show()
	for s in ["Take his hand", "Hold her close", "Lean on his shoulder", "Rest your head on him", "Sit closer", "Scoot up onto the rail", "Come here", "Laugh", "Visit the galley", "Ask about the handle"]:
		print("kind_for(%s) = %s" % [s, TC.kind_for(s)])
	_check(TC.kind_for("Take his hand") == "hold", "kind hold")
	_check(TC.kind_for("Sit closer") == "drag", "kind drag")
	_check(TC.kind_for("Visit the galley") == "tap", "kind tap")


func _show() -> void:
	box.show_options(opts, func(o) -> void: picked.append(o), func(s: String) -> String: return s)


func _check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok:
		fails += 1


func _mouse(card: Control, pressed: bool, dx := 0.0) -> void:
	var c := card.get_global_rect().get_center() + Vector2(dx, 0)
	var mm := InputEventMouseMotion.new()
	mm.position = c
	mm.global_position = c
	mm.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	root.push_input(mm)
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pressed
	ev.position = c
	ev.global_position = c
	root.push_input(ev)


func _move(card: Control, dx: float) -> void:
	var c := card.get_global_rect().get_center() + Vector2(dx, 0)
	var mm := InputEventMouseMotion.new()
	mm.position = c
	mm.global_position = c
	mm.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(mm)


func _process(d: float) -> bool:
	t += d
	if box == null:   # headless: _initialize already printed SKIP
		return true
	var cards: Array = box.get_children()
	match step:
		0:
			if t > 0.2:
				_mouse(cards[1], true)  # press and hold "Take his hand"
				step = 1; t = 0
		1:
			if t > 0.4 and t < 0.5:
				_check(picked.is_empty(), "no pick mid-hold (p=%.2f)" % cards[1].p)
			if t > 2.0:
				_mouse(cards[1], false)
				_check(picked.size() == 1 and picked[0][0] == "Take his hand.", "hold completes and picks")
				_check(warm_max > 0.9, "warmth rose to %.2f" % warm_max)
				_show(); picked.clear(); step = 2; t = 0
		2:
			if t > 0.2:
				_mouse(cards[3], true); _mouse(cards[3], false)  # sealed
				_mouse(cards[2], true)  # start a drag
				step = 3; t = 0
		3:
			_move(cards[2], minf(t, 0.5) * 260.0)
			if t > 1.2:
				_mouse(cards[2], false, 130)
				_check(picked.size() == 1 and picked[0][0] == "Sit closer on the bench.", "drag completes and picks (sealed card ignored)")
				_show(); picked.clear(); step = 4; t = 0
		4:
			if t > 0.2:
				_mouse(cards[1], true)  # short hold, then release: eases back, no pick
				step = 5; t = 0
		5:
			if t > 0.35 and cards[1].holding:
				_mouse(cards[1], false)
			if t > 1.6:
				_check(picked.is_empty() and cards[1].p == 0.0, "early release eases back")
				# keyboard: hold key 2
				var k := InputEventKey.new(); k.keycode = KEY_2; k.pressed = true
				root.push_input(k)
				step = 6; t = 0
		6:
			if t > 1.8:
				_check(picked.size() == 1 and picked[0][0] == "Take his hand.", "holding number key fills a hold card")
				_show(); picked.clear(); step = 7; t = 0
		7:
			if t > 0.3:
				# freeze a showcase state for the screenshot
				cards[0].hovered = true
				cards[1].holding = true
				step = 8; t = 0
		8:
			if t > 0.62:
				cards[1].set_process(false); cards[1].queue_redraw()
				cards[2].p = 0.45; cards[2].set_process(false); cards[2].queue_redraw()
				step = 9; t = 0
		9:
			if t > 0.15:
				var img := root.get_texture().get_image()   # null without a display (--headless): skip the picture, don't hang
				if img:
					img.save_png("/tmp/warm_choices.png")
					print("saved /tmp/warm_choices.png")
				print("warm_choices_test: %s" % ("PASS" if fails == 0 else "FAIL (%d)" % fails))
				return true
	return false
