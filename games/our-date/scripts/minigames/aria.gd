extends Control
## ARIA - "In Step": a slow dance in the Summoning Hall.
## A ring shrinks toward a target circle on a gentle beat; press Space/click when it meets the circle.

signal finished(score: int)

var reduced := false
var who_name := "Aria"
var font_title: Font
var font_body: Font
var font_hand: Font

const C_NIGHT := Color("#22152f")
const C_PLUM := Color("#3a2450")
const C_PAPER := Color("#f5e9d4")
const C_INK := Color("#2b1d2e")
const C_ROSE := Color("#e46b8a")
const C_GOLD := Color("#e8b45a")
const C_SOFT := Color("#cdb8de")

const BEATS := 16
const BEAT_GAP := 1.8          # seconds between beats
const LEAD := 1.7              # seconds a ring is visible before its beat
const FIRST_AT := 2.0          # first beat time after Start
const R_START := 230.0
const R_TARGET := 64.0
const WIN_PERFECT := 0.13
const WIN_GOOD := 0.28
const WIN_LATE := 0.38         # past this, an untouched ring counts as a miss
const TARGET_POS := Vector2(470, 390)

const LINES := [
	"Welcome! - oh. Sorry. Reflex. Hi.",
	"You're steadier than this floor. That's a compliment.",
	"I keep wanting to count us in. I'm trying not to.",
	"Nobody's watching. I checked. Twice.",
	"This is nicer than greeting people. Don't tell anyone.",
	"You can step on my toes. I'll still say thank you.",
	"Oh - keep doing that. The... the dancing. Yes.",
	"I had a whole schedule for tonight. I forgot it. Good.",
]
const MISS_LINES := [
	"Ha! My fault. I led with the wrong foot.",
	"Oops - ha! We'll call that a flourish.",
	"Ha! Okay, okay. Again. I'm not letting go.",
]

var state := "title"           # title, play, results
var t := 0.0                   # time since Start
var beat_results: Array[int] = []   # per beat: -1 pending, 0 miss, 1 good, 2 perfect
var next_beat := 0             # earliest unjudged beat
var points := 0
var judged := 0
var streak := 0
var mood := "neutral"
var mood_timer := 0.0
var popups: Array = []         # [pos, text, color, age]
var hearts: Array = []         # [pos, vel, age, size]
var pulse := 0.0
var line_timer := 0.0
var line_idx := 0
var done_emitted := false
var sway := 0.0

var bg: TextureRect
var figure: TextureRect
var stage: Control
var bubble: PanelContainer
var bubble_label: Label
var title_panel: PanelContainer
var results_panel: PanelContainer
var enough_btn: Button
var hint_label: Label
var mood_tex := {}


func _f(f: Font) -> Font:
	return f if f != null else ThemeDB.fallback_font


func _box(col: Color, radius: int, border: Color = Color(0, 0, 0, 0), bw: int = 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(radius)
	if bw > 0:
		sb.border_color = border
		sb.set_border_width_all(bw)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	return sb


func _label(text: String, font: Font, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", _f(font))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _button(text: String, primary: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", _f(font_body))
	b.add_theme_font_size_override("font_size", 22 if primary else 18)
	var base: Color = C_ROSE if primary else C_PLUM
	var txt: Color = C_PAPER
	b.add_theme_stylebox_override("normal", _box(base, 14, C_GOLD, 2))
	b.add_theme_stylebox_override("hover", _box(base.lightened(0.12), 14, C_GOLD, 2))
	b.add_theme_stylebox_override("pressed", _box(base.darkened(0.15), 14, C_GOLD, 2))
	b.add_theme_color_override("font_color", txt)
	b.add_theme_color_override("font_hover_color", txt)
	b.add_theme_color_override("font_pressed_color", txt)
	return b


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	for m in ["neutral", "bright", "dozing", "flustered"]:
		var p := "res://assets/figures/aria_%s.png" % m
		if ResourceLoader.exists(p):
			mood_tex[m] = load(p)
	beat_results.resize(BEATS)
	beat_results.fill(-1)

	bg = TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists("res://assets/bg/hall.jpg"):
		bg.texture = load("res://assets/bg/hall.jpg")
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(C_NIGHT, 0.55)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	figure = TextureRect.new()
	figure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	figure.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	figure.mouse_filter = Control.MOUSE_FILTER_IGNORE
	figure.size = Vector2(257, 560)
	figure.position = Vector2(900, 160)
	add_child(figure)
	_set_mood("neutral", 0.0)

	stage = Control.new()
	stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.draw.connect(_draw_stage)
	add_child(stage)

	var head := _label("In Step", font_title, 34, C_GOLD)
	head.position = Vector2(40, 24)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_child(head)
	var sub := _label("a slow dance with %s in the Summoning Hall" % who_name, font_hand, 20, C_SOFT)
	sub.position = Vector2(42, 70)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_child(sub)

	hint_label = _label("Space or click when the ring meets the circle", font_body, 17, Color(C_SOFT, 0.85))
	hint_label.position = Vector2(TARGET_POS.x - 260, 650)
	hint_label.size = Vector2(520, 30)
	hint_label.visible = false
	add_child(hint_label)

	# Speech bubble near Aria's head
	bubble = PanelContainer.new()
	bubble.add_theme_stylebox_override("panel", _box(C_PAPER, 16, C_ROSE, 2))
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.position = Vector2(760, 80)
	bubble.custom_minimum_size = Vector2(380, 0)
	bubble_label = _label("", font_hand, 22, C_INK)
	bubble_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble_label.custom_minimum_size = Vector2(336, 0)
	bubble.add_child(bubble_label)
	bubble.visible = false
	add_child(bubble)

	enough_btn = _button("That's enough", false)
	enough_btn.position = Vector2(1080, 24)
	enough_btn.size = Vector2(170, 44)
	enough_btn.pressed.connect(_end_early)
	add_child(enough_btn)

	_build_title()


func _build_title() -> void:
	title_panel = PanelContainer.new()
	var sb := _box(Color(C_PLUM, 0.95), 22, C_GOLD, 2)
	sb.content_margin_left = 40
	sb.content_margin_right = 40
	sb.content_margin_top = 30
	sb.content_margin_bottom = 30
	title_panel.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	title_panel.add_child(v)
	v.add_child(_label("In Step", font_title, 52, C_GOLD))
	v.add_child(_label("A slow dance with %s" % who_name, font_hand, 26, C_SOFT))
	v.add_child(_label("Press Space or click when the ring meets the circle", font_body, 20, C_PAPER))
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	var start := _button("Start", true)
	start.custom_minimum_size = Vector2(180, 52)
	start.pressed.connect(_start)
	hb.add_child(start)
	v.add_child(hb)
	add_child(title_panel)
	title_panel.reset_size()
	title_panel.position = Vector2(TARGET_POS.x - title_panel.size.x / 2.0, 360 - title_panel.size.y / 2.0)


func _start() -> void:
	if state != "title":
		return
	state = "play"
	title_panel.queue_free()
	t = 0.0
	hint_label.visible = true
	_say("Welcome! - oh. Sorry. Reflex. Shall we?", 3.0)
	line_idx = 1


func _say(text: String, dur: float = 3.2) -> void:
	bubble_label.text = text
	bubble.visible = true
	bubble.reset_size()
	line_timer = dur


func _set_mood(m: String, hold: float) -> void:
	mood = m
	mood_timer = hold
	if mood_tex.has(m):
		figure.texture = mood_tex[m]
	elif mood_tex.has("neutral"):
		figure.texture = mood_tex["neutral"]


func _beat_time(i: int) -> float:
	return FIRST_AT + LEAD + i * BEAT_GAP


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_tap()
		accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			if state == "title":
				_start()
			else:
				_tap()
			get_viewport().set_input_as_handled()


func _tap() -> void:
	if state != "play":
		return
	if next_beat >= BEATS:
		return
	var dt := t - _beat_time(next_beat)
	if dt < -WIN_GOOD - 0.25:
		return  # far too early: ignore, no penalty
	var ad := absf(dt)
	if ad <= WIN_PERFECT:
		_judge(next_beat, 2)
	elif ad <= WIN_GOOD:
		_judge(next_beat, 1)
	else:
		_judge(next_beat, 0, true)


func _judge(i: int, grade: int, near: bool = false) -> void:
	beat_results[i] = grade
	next_beat = i + 1
	judged += 1
	points += grade
	var pos := TARGET_POS + Vector2(0, -R_TARGET - 34)
	match grade:
		2:
			streak += 1
			popups.append([pos, "Perfect!", C_GOLD, 0.0])
			pulse = 1.0
			for k in 7:
				var a := randf_range(-PI * 0.9, -PI * 0.1)
				hearts.append([TARGET_POS + Vector2(cos(a), sin(a)) * R_TARGET, Vector2(cos(a), sin(a)) * randf_range(60, 140) + Vector2(0, -40), 0.0, randf_range(9, 15)])
			if streak >= 3:
				_set_mood("bright", 1.6)
			else:
				_set_mood("neutral", 0.0)
			if streak == 4 or streak == 8:
				_say("Look at us! In step. I'm not counting. Much.", 2.6)
		1:
			streak = 0
			popups.append([pos, "Good", C_SOFT, 0.0])
			_set_mood("flustered", 1.2)
		_:
			streak = 0
			popups.append([pos, "Miss", C_ROSE, 0.0])
			_set_mood("bright" if not near else "flustered", 1.4)
			_say(MISS_LINES[randi() % MISS_LINES.size()], 2.4)
	if grade > 0 and line_timer <= 0.0 and (i % 3 == 2) and line_idx < LINES.size():
		_say(LINES[line_idx], 3.2)
		line_idx += 1
	if next_beat >= BEATS:
		get_tree().create_timer(1.0).timeout.connect(_show_results)


func _process(delta: float) -> void:
	sway += delta
	if state == "play":
		t += delta
		while next_beat < BEATS and t > _beat_time(next_beat) + WIN_LATE:
			_judge(next_beat, 0)
	if mood_timer > 0.0:
		mood_timer -= delta
		if mood_timer <= 0.0 and state != "results":
			_set_mood("bright" if streak >= 3 else "neutral", 0.0)
	if line_timer > 0.0:
		line_timer -= delta
		if line_timer <= 0.0 and state != "results":
			bubble.visible = false
	pulse = maxf(0.0, pulse - delta * 2.5)
	for p in popups:
		p[3] += delta
	popups = popups.filter(func(p): return p[3] < 0.9)
	for h in hearts:
		h[2] += delta
		h[0] += h[1] * delta
		h[1] *= 0.96
		h[1].y -= 30.0 * delta
	hearts = hearts.filter(func(h): return h[2] < 1.2)
	# gentle sway of the figure (none with reduced motion)
	var off := 0.0 if reduced else sin(sway * PI / BEAT_GAP) * 4.0
	figure.position = Vector2(900 + off, 160)
	stage.queue_redraw()


func _draw_heart(c: Vector2, s: float, col: Color) -> void:
	stage.draw_circle(c + Vector2(-s * 0.5, -s * 0.2), s * 0.55, col)
	stage.draw_circle(c + Vector2(s * 0.5, -s * 0.2), s * 0.55, col)
	stage.draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 1.02, 0.0), c + Vector2(s * 1.02, 0.0), c + Vector2(0, s * 1.15)]), col)
	stage.draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 1.0, -s * 0.15), c + Vector2(s * 1.0, -s * 0.15), c + Vector2(s * 1.02, 0.0), c + Vector2(-s * 1.02, 0.0)]), col)


func _draw_stage() -> void:
	if state == "title":
		return
	var fb := _f(font_body)
	# soft floor glow
	stage.draw_circle(TARGET_POS, R_TARGET + 120, Color(C_PLUM, 0.35))
	stage.draw_circle(TARGET_POS, R_TARGET + 60, Color(C_PLUM, 0.35))
	# target circle
	var tr := R_TARGET * (1.0 + (0.0 if reduced else pulse * 0.08))
	stage.draw_circle(TARGET_POS, tr, Color(C_NIGHT, 0.55))
	stage.draw_arc(TARGET_POS, tr, 0, TAU, 96, C_GOLD, 5.0, true)
	stage.draw_arc(TARGET_POS, tr - 12, 0, TAU, 96, Color(C_GOLD, 0.25), 2.0, true)
	_draw_heart(TARGET_POS + Vector2(0, 4), 16, Color(C_ROSE, 0.85))
	# rings
	if state == "play":
		for i in range(next_beat, BEATS):
			var bt := _beat_time(i)
			var until := bt - t
			if until > LEAD:
				break
			var k := clampf(1.0 - until / LEAD, 0.0, 1.3)
			var r := lerpf(R_START, R_TARGET, k)
			var a := clampf(k * 1.6, 0.0, 1.0)
			var close := absf(until) <= WIN_GOOD
			var col: Color = C_ROSE if close else C_SOFT
			stage.draw_arc(TARGET_POS, maxf(r, 4.0), 0, TAU, 96, Color(col, a), 6.0, true)
	# progress dots: beats so far (quiet, not a clock)
	var y := 600.0
	var x0 := TARGET_POS.x - (BEATS - 1) * 22.0 / 2.0
	for i in BEATS:
		var c := Color(C_SOFT, 0.3)
		match beat_results[i]:
			2: c = C_GOLD
			1: c = C_SOFT
			0: c = Color(C_ROSE, 0.7)
		stage.draw_circle(Vector2(x0 + i * 22.0, y), 6.0, c)
	# popups
	for p in popups:
		var age: float = p[3]
		var pp: Vector2 = p[0] + Vector2(0, -age * 40.0)
		var col2: Color = p[2]
		col2.a = clampf(1.0 - age / 0.9, 0.0, 1.0)
		var txt: String = p[1]
		var w := fb.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
		stage.draw_string(fb, pp + Vector2(-w / 2.0, 0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, col2)
	# hearts
	for h in hearts:
		var ha: float = h[2]
		var hc := Color(C_ROSE, clampf(1.0 - ha / 1.2, 0.0, 1.0))
		_draw_heart(h[0], h[3], hc)


func _score() -> int:
	if judged == 0:
		return 0
	var ratio := float(points) / float(2 * judged)
	var s := 0
	if ratio >= 0.75:
		s = 3
	elif ratio >= 0.5:
		s = 2
	elif ratio >= 0.2:
		s = 1
	# a very short dance can't be "wonderful" yet
	if judged < 4:
		s = mini(s, 1)
	elif judged < 8:
		s = mini(s, 2)
	return s


func _end_early() -> void:
	if state == "results":
		return
	_show_results()


func _show_results() -> void:
	if state == "results":
		return
	state = "results"
	if is_instance_valid(title_panel):
		title_panel.queue_free()
	enough_btn.visible = false
	hint_label.visible = false
	bubble.visible = false
	var s := _score()
	var perfects := beat_results.count(2)
	var goods := beat_results.count(1)
	var words := ["Just company", "Sweet", "Lovely", "Wonderful"]
	var closers := [
		"Thank you for the company. Really. Even the standing-still part.",
		"That was sweet. I only said \"Welcome!\" twice in my head.",
		"I forgot to be the hostess for a while there. I liked that.",
		"Welcome - no. Stay. Just... one more song?",
	]
	_set_mood("bright" if s >= 2 else "neutral", 0.0)

	results_panel = PanelContainer.new()
	var sb := _box(Color(C_PAPER, 0.97), 22, C_GOLD, 3)
	sb.content_margin_left = 40
	sb.content_margin_right = 40
	sb.content_margin_top = 28
	sb.content_margin_bottom = 28
	results_panel.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	results_panel.add_child(v)
	v.add_child(_label(words[s], font_title, 46, C_ROSE))
	v.add_child(_label("Perfect %d   -   Good %d   -   of %d steps" % [perfects, goods, judged], font_body, 20, C_INK))
	var closer := _label("%s: \"%s\"" % [who_name, closers[s]], font_hand, 24, C_PLUM)
	closer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	closer.custom_minimum_size = Vector2(520, 0)
	v.add_child(closer)
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	var done := _button("Done", true)
	done.custom_minimum_size = Vector2(160, 50)
	done.pressed.connect(_finish.bind(s))
	hb.add_child(done)
	v.add_child(hb)
	add_child(results_panel)
	results_panel.reset_size()
	results_panel.position = Vector2(TARGET_POS.x - results_panel.size.x / 2.0, 370 - results_panel.size.y / 2.0)


func _finish(s: int) -> void:
	if done_emitted:
		return
	done_emitted = true
	finished.emit(s)
	queue_free()
