extends SceneTree
## A short look at the warm UI for people who can't run the build yet.
## xvfb-run -a godot --path . --write-movie /tmp/warm.avi --fixed-fps 30 -s tests/warm_trailer.gd -- --shot
## then: ffmpeg -i /tmp/warm.avi -c:v libx264 -pix_fmt yuv420p -c:a aac warm-ui-preview.mp4
var main
var layer: CanvasLayer
var cap: Label
var cursor: Polygon2D
var hand: Font = load("res://assets/fonts/Caveat.ttf")

const PLUM := Color("#3a2450")


func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	layer = CanvasLayer.new()
	layer.layer = 50
	root.add_child(layer)
	cap = Label.new()
	cap.add_theme_font_override("font", hand)
	cap.add_theme_font_size_override("font_size", 34)
	cap.add_theme_color_override("font_color", Color("#ffd9a0"))
	cap.add_theme_color_override("font_outline_color", Color("#22152f"))
	cap.add_theme_constant_override("outline_size", 10)
	cap.position = Vector2(40, 84)
	layer.add_child(cap)
	cursor = Polygon2D.new()
	cursor.polygon = PackedVector2Array([Vector2(0, 0), Vector2(0, 22), Vector2(6, 17), Vector2(11, 27), Vector2(15, 25), Vector2(10, 16), Vector2(18, 16)])
	cursor.color = Color("#f5e9d4")
	var edge := Line2D.new()
	edge.points = cursor.polygon
	edge.closed = true
	edge.width = 2.0
	edge.default_color = Color("#22152f")
	cursor.add_child(edge)
	cursor.position = Vector2(560, 420)
	layer.add_child(cursor)
	_run()


func _wait(s: float) -> void:
	await create_timer(s).timeout


func _say(s: String) -> void:
	cap.text = s


func _move(to: Vector2, secs := 0.6) -> void:
	var from := cursor.position
	var n := maxi(1, int(secs * 30.0))
	for i in n:
		var k := smoothstep(0.0, 1.0, float(i + 1) / float(n))
		var p := from.lerp(to, k)
		cursor.position = p
		Input.warp_mouse(p)  # a real pointer move: the figure reads the true mouse position
		await process_frame


func _cards() -> Array:
	return main._choices.get_children().filter(func(c): return not c.is_queued_for_deletion())


func _lines_until_choice(pause: float) -> void:
	var guard := 0
	while not main._waiting_choice and not main._queue.is_empty() and guard < 12:
		guard += 1
		main._advance()
		if not main._waiting_choice:
			await _wait(pause)


func _clear_stage() -> void:
	for c in main.root.get_children():
		c.queue_free()
	var bg := ColorRect.new()
	bg.color = PLUM
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	main.root.add_child(bg)


func _run() -> void:
	await _wait(0.3)
	main.save = {"name": "Robin", "hearts": {"wilhelm": 9, "matilda": 6}, "step": {"matilda": 2}, "ended": {}, "evenings": 1, "dates": 0, "tones": {}, "ending": {}, "found": {}, "mg": {}, "leaves": 1, "unchained": false, "leave_found": [], "seed": 3}
	# 1. a date
	_say("An evening on the Contrary")
	main._start_date("wilhelm", main.D.CAST["wilhelm"].fav)
	await _wait(1.6)
	await _lines_until_choice(1.5)
	# 2. they notice you looking
	_say("Look at them a little too long…")
	var por = main.warm.portrait
	var face: Vector2 = por.get_global_transform() * (por._xf * por._face_local)
	await _move(face + Vector2(6, 4), 0.9)
	await _wait(4.2)
	# 3. cards
	_say("Answers are paper cards")
	for c in _cards():
		if int(c.o[1]) == 2:
			await _move(c.global_position + Vector2(300, 36), 0.7)
			await _wait(0.5)
			c.emit_signal("pressed")
			break
	await _wait(1.6)
	await _lines_until_choice(1.5)
	# 4. a gesture
	var held = null
	for c in _cards():
		if c.kind == "hold":
			held = c
	if held != null:
		_say("Some answers are gestures: press and hold")
		await _move(held.global_position + Vector2(300, 40), 0.7)
		held.hovered = true
		await _wait(0.4)
		held.holding = true
		var guard := 0
		while main._waiting_choice and guard < 120:
			guard += 1
			await process_frame
		_say("They stay a step closer. Your heart is on the page.")
		await _wait(1.8)
		main._advance()
		await _wait(2.6)
	# 5. a note
	_say("Notes arrive sealed")
	main._box = null
	main._pick_date()
	await _wait(0.3)
	main._show_note("matilda", 1)
	await _move(Vector2(640, 392), 0.9)
	await _wait(0.9)
	for c in main.root.get_children():
		if c.has_method("_break_seal"):
			c._break_seal()
	await _wait(5.2)
	# 6. life panels
	_say("")
	_clear_stage()
	await process_frame
	var t := Label.new()
	t.text = "Each person's life is a place. Tend it, and the night can happen."
	t.add_theme_font_override("font", hand)
	t.add_theme_font_size_override("font_size", 34)
	t.add_theme_color_override("font_color", Color("#ffd9a0"))
	t.position = Vector2(40, 8)
	main.root.add_child(t)
	var panels := []
	var cfg := [
		["wilhelm", Vector2(30, 70),
			[{"key": "hands", "label": "Useful hands", "shared": false}, {"key": "small_things", "label": "Something small to make", "shared": false}, {"key": "rest", "label": "Rest", "shared": true}, {"key": "closeness", "label": "Closeness", "shared": true}],
			{"hands": 70, "small_things": 30, "rest": 35, "closeness": 55},
			{"open": false, "lines": [["He's rested enough to stay up", false], ["You've been close all week", false], ["The workshop is shut for the night", true]]}],
		["aria", Vector2(660, 70),
			[{"key": "timeoff", "label": "Time off", "shared": false}, {"key": "seen", "label": "Being seen, not just useful", "shared": false}, {"key": "rest", "label": "Rest", "shared": true}, {"key": "closeness", "label": "Closeness", "shared": true}],
			{"timeoff": 20, "seen": 60, "rest": 30, "closeness": 70},
			{"open": false, "lines": [["She's taken the evening off", false], ["You feel close to each other", true], ["She's had some real rest", false]]}]]
	for c in cfg:
		var p = load("res://scripts/warm/life_%s.gd" % c[0]).new()
		p.setup(c[0], c[3], c[2], c[4])
		p.position = c[1]
		p.size = Vector2(590, 590)
		main.root.add_child(p)
		panels.append(p)
	await _move(Vector2(330, 660), 0.6)
	await _wait(2.4)
	panels[0].set_values({"hands": 70, "small_things": 85, "rest": 80, "closeness": 82})
	main.warm.sfx.play("chime")
	await _wait(1.0)
	panels[0].gate = {"open": true, "lines": [["He's rested enough to stay up", true], ["You've been close all week", true], ["The workshop is shut for the night", true]]}
	main.warm.sfx.play("seal")
	await _wait(1.6)
	panels[1].set_values({"timeoff": 55, "seen": 75, "rest": 45, "closeness": 78})
	main.warm.sfx.play("chime", 1.1)
	await _wait(3.2)
	# 7. two hearts
	_clear_stage()
	await process_frame
	var t2 := Label.new()
	t2.text = "And then the lights go out, and two hearts fall into step."
	t2.add_theme_font_override("font", hand)
	t2.add_theme_font_size_override("font_size", 34)
	t2.add_theme_color_override("font_color", Color("#ffd9a0"))
	t2.position = Vector2(40, 8)
	main.root.add_child(t2)
	cursor.visible = false
	var th = load("res://scripts/warm/two_hearts.gd").new()
	main.root.add_child(th)
	th.setup(Color(main.D.CAST["wilhelm"].color), false)
	th.scale = Vector2(2, 2)
	th.position = Vector2(640, 380) - th.size
	th.beat.connect(func(which): main.warm.sfx.play("thump", 0.92 if which == "them" else 1.0))
	th.start(4.5)
	await _wait(8.5)
	quit()
