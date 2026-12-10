extends Control
## Matilda minigame: "Hold Still". She teaches you to pick locks.
## Feel for each pin's sweet spot (the meter warms), then hold to set it.

signal finished(score: int)

var reduced := false
var who_name := "Matilda"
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
const C_BRASS := Color("#c9a25a")

enum { S_TITLE, S_PLAY, S_OPEN, S_RESULTS }

const LOCKS: Array[int] = [2, 3, 4]
const HOLD_TIME := 0.6
const TRACK_X0 := 60.0
const TRACK_W := 640.0
const BOARD_POS := Vector2(50, 128)
const BOARD_SIZE := Vector2(820, 440)
const BASE_TOL := 0.05

const L_INTRO := "Hold still. ...You're not holding still."
const L_LOCK1 := "Every lock's just a door that hasn't been asked nicely."
const L_LOCK2 := "Seven years in the colours and nobody taught me this gently. Lucky you."
const L_LOCK3 := "Last one. Two exits behind us, one ahead. Eyes on the pin."
const L_SET := "There. Feel that click? That's the good part."
const L_WOBBLE := ["Easy. Breathe out. I've got your elbow.", "Hands shaking? ...Mine too, a bit. Don't tell anyone."]
const L_END_GOOD := "Clean work. I'd trust you with my back. And my door."
const L_END_MID := "Not bad, recruit. We'll drill again. I'll insist."
const L_END_LOW := "Locks can wait. I liked the company."

# Three lessons, rotated by how many times you've played (local file only, no network).
const CFG_PATH := "user://our_date_games.cfg"
const SETS := [
	{
		"name": "The Galley Pantry",
		"intro": "Hold still. ...You're not holding still.",
		"locks": [L_LOCK1, L_LOCK2, L_LOCK3],
		"drift": false,
	},
	{
		"name": "The Captain's Liquor Cabinet",
		"intro": "The Captain's cabinet. For training purposes. Purely. ...Bring two glasses anyway.",
		"locks": [
			"This one's cheap and nervous. The pins wander. Follow them, don't chase them.",
			"Feel it drift? Like a sentry pacing. Wait for him to turn round.",
			"Last door between us and his good stuff. Steady. I'm counting on your hands.",
		],
		"drift": true,
	},
	{
		"name": "Her Old Footlocker",
		"intro": "My old footlocker. I lost the key the day I left the colours. Never minded, till now.",
		"locks": [
			"Imperial issue. Built to keep deserters out of their own things. Rude.",
			"Seven years I carried this. You're the first one I've let near it.",
			"Last lock. Whatever's in there, you're allowed to see it. Hold still.",
		],
		"drift": false,
		"memory": "Inside: a dried sprig of heather, a ration tin of buttons, and a note in her own hand: 'Find a door worth staying behind.' She tucks it in your pocket.",
	},
]
const L_STREAK := [
	"Two in a row. Don't get smug. ...All right, a bit smug.",
	"Three clean. You've done this before. Haven't you.",
	"Steady as a night watch. I could get used to standing this close.",
]
const L_CLEAN_LOCK := "Not one wobble on that one. Show-off."
const L_CLEAN_RUN := "Not a single wobble all night. I counted. I always count."
const L_DRIFT := "It moved. They do that. So do I, when I'm nervous. Follow it."

var state: int = S_TITLE
var lock_i := 0
var pin_i := 0
var sweets: Array[float] = []
var tol := BASE_TOL
var pick := 0.5
var hold_t := 0.0
var mouse_held := false
var key_held := false
var need_release := false
var slipping := false
var wobbles := 0
var locks_opened := 0
var t := 0.0
var shake_t := 0.0
var mood_t := 0.0
var mood := "neutral"
var open_t := 0.0
var wobble_line_i := 0
var _emitted := false
var set_i := 0
var streak := 0
var best_streak := 0
var lock_wobbles := 0
var flourish_t := 0.0
var flourish_text := ""
var drift_said := false

var board: Control
var figure: TextureRect
var tex: Dictionary = {}
var bubble_label: Label
var status_label: Label
var title_layer: Control
var results_layer: Control
var results_body: Label
var results_line: Label
var enough_btn: Button
var rng := RandomNumberGenerator.new()


func _f(f: Font) -> Font:
	if f != null:
		return f
	return ThemeDB.fallback_font


func _box(c: Color, r: int, border: Color = Color(0, 0, 0, 0), bw: int = 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = c
	sb.set_corner_radius_all(r)
	if bw > 0:
		sb.border_color = border
		sb.set_border_width_all(bw)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	return sb


func _label(text: String, font: Font, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", _f(font))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _button(text: String, bg: Color, fg: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", _f(font_body))
	b.add_theme_font_size_override("font_size", 22)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_stylebox_override("normal", _box(bg, 14))
	b.add_theme_stylebox_override("hover", _box(bg.lightened(0.12), 14))
	b.add_theme_stylebox_override("pressed", _box(bg.darkened(0.12), 14))
	return b


func _ready() -> void:
	rng.randomize()
	mouse_filter = Control.MOUSE_FILTER_STOP
	for m in ["neutral", "bright", "flustered", "dozing"]:
		var p := "res://assets/figures/matilda_%s.png" % m
		if ResourceLoader.exists(p):
			tex[m] = load(p)

	var bg_rect := ColorRect.new()
	bg_rect.color = C_NIGHT
	bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg_rect)
	if ResourceLoader.exists("res://assets/bg/dock.jpg"):
		var bg := TextureRect.new()
		bg.texture = load("res://assets/bg/dock.jpg")
		bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bg)
	var dim := ColorRect.new()
	dim.color = Color(C_NIGHT, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	figure = TextureRect.new()
	figure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	figure.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	figure.position = Vector2(905, 135)
	figure.size = Vector2(270, 588)
	figure.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if tex.has("neutral"):
		figure.texture = tex["neutral"]
	add_child(figure)

	var head := _label("Hold Still", font_title, 42, C_GOLD)
	head.position = Vector2(54, 18)
	add_child(head)
	status_label = _label("", font_body, 20, C_SOFT)
	status_label.position = Vector2(58, 82)
	add_child(status_label)

	board = Control.new()
	board.position = BOARD_POS
	board.size = BOARD_SIZE
	board.mouse_filter = Control.MOUSE_FILTER_STOP
	board.draw.connect(_draw_board)
	board.gui_input.connect(_on_board_input)
	add_child(board)

	var bubble := PanelContainer.new()
	bubble.add_theme_stylebox_override("panel", _box(Color(C_PAPER, 0.96), 18, C_ROSE, 2))
	bubble.position = Vector2(50, 584)
	bubble.size = Vector2(840, 112)
	bubble.custom_minimum_size = Vector2(840, 112)
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bubble)
	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 2)
	bv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.add_child(bv)
	bv.add_child(_label(who_name, font_hand, 24, C_ROSE))
	bubble_label = _label("", font_body, 21, C_INK)
	bubble_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble_label.custom_minimum_size = Vector2(800, 0)
	bv.add_child(bubble_label)

	enough_btn = _button("That's enough", C_PLUM.lightened(0.1), C_PAPER)
	enough_btn.position = Vector2(1060, 22)
	enough_btn.size = Vector2(190, 48)
	enough_btn.pressed.connect(_on_enough)
	add_child(enough_btn)

	set_i = _plays() % SETS.size()
	_build_title()
	_build_results()
	_say(String(SETS[set_i]["intro"]))
	_update_status()


func _overlay() -> Control:
	var layer := ColorRect.new()
	layer.color = Color(C_NIGHT, 0.72)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(layer)
	return layer


func _card(layer: Control) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(center)
	var panel := PanelContainer.new()
	var sb := _box(C_PAPER, 22, C_GOLD, 3)
	sb.content_margin_left = 40
	sb.content_margin_right = 40
	sb.content_margin_top = 28
	sb.content_margin_bottom = 28
	panel.add_theme_stylebox_override("panel", sb)
	center.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.custom_minimum_size = Vector2(560, 0)
	panel.add_child(v)
	return v


func _build_title() -> void:
	title_layer = _overlay()
	var v := _card(title_layer)
	var t1 := _label("Hold Still", font_title, 48, C_PLUM)
	t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t1)
	var tl := _label("Tonight's lesson: %s" % String(SETS[set_i]["name"]), font_body, 22, C_PLUM.lightened(0.15))
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(tl)
	var t2 := _label("%s teaches you to pick a lock. She's standing very close." % who_name, font_hand, 24, C_ROSE)
	t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(t2)
	var t3 := _label("Move the pick (mouse or Left/Right) until the meter glows warm, then hold click or Space to set the pin.", font_body, 20, C_INK)
	t3.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t3.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(t3)
	var b := _button("Start", C_ROSE, C_PAPER)
	b.custom_minimum_size = Vector2(200, 52)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(_on_start)
	v.add_child(b)
	var t4 := _label("Enter or Space to start", font_body, 17, Color(C_INK, 0.6))
	t4.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t4)


func _build_results() -> void:
	results_layer = _overlay()
	results_layer.visible = false
	var v := _card(results_layer)
	var t1 := _label("Doors, asked nicely", font_title, 40, C_PLUM)
	t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t1)
	results_body = _label("", font_body, 22, C_INK)
	results_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(results_body)
	results_line = _label("", font_hand, 26, C_ROSE)
	results_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	results_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(results_line)
	var b := _button("Done", C_ROSE, C_PAPER)
	b.custom_minimum_size = Vector2(200, 52)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(_on_done)
	v.add_child(b)


# ---------------------------------------------------------------- flow

func _on_start() -> void:
	if state != S_TITLE:
		return
	title_layer.visible = false
	lock_i = 0
	_bump_plays()
	_start_lock()


func _start_lock() -> void:
	pin_i = 0
	hold_t = 0.0
	tol = BASE_TOL
	need_release = true
	sweets.clear()
	var prev := 0.5
	for i in LOCKS[lock_i]:
		var s := rng.randf_range(0.1, 0.9)
		var guard := 0
		while absf(s - prev) < 0.22 and guard < 20:
			s = rng.randf_range(0.1, 0.9)
			guard += 1
		sweets.append(s)
		prev = s
	state = S_PLAY
	lock_wobbles = 0
	var lines: Array = SETS[set_i]["locks"]
	_say(String(lines[mini(lock_i, 2)]))
	_update_status()


func _set_pin() -> void:
	pin_i += 1
	hold_t = 0.0
	slipping = false
	need_release = true
	tol = BASE_TOL
	_set_mood("bright", 1.0)
	streak += 1
	best_streak = maxi(best_streak, streak)
	if pin_i >= LOCKS[lock_i]:
		locks_opened += 1
		state = S_OPEN
		open_t = 0.0
		if lock_wobbles == 0:
			_flourish("Clean lock!")
			_say(L_CLEAN_LOCK)
	elif lock_i == 0 and pin_i == 1 and set_i == 0:
		_say(L_SET)
	elif streak >= 2 and streak <= L_STREAK.size() + 1:
		_say(String(L_STREAK[streak - 2]))
		if streak >= 3:
			_flourish("Steady x%d" % streak)
	_update_status()


func _wobble() -> void:
	wobbles += 1
	lock_wobbles += 1
	streak = 0
	tol = minf(tol + 0.012, 0.09)  # she steadies your hands: a little more forgiving
	if not reduced:
		shake_t = 0.35
	_set_mood("flustered", 0.9)
	if wobbles == 1 or wobbles % 3 == 0:
		_say(L_WOBBLE[wobble_line_i % L_WOBBLE.size()])
		wobble_line_i += 1


func _next_lock() -> void:
	lock_i += 1
	if lock_i >= LOCKS.size():
		_show_results()
	else:
		_start_lock()


func _score() -> int:
	if locks_opened >= 3:
		return 3 if wobbles <= 4 else 2
	if locks_opened == 2:
		return 2 if wobbles <= 3 else 1
	if locks_opened == 1:
		return 1
	return 0


func _show_results() -> void:
	if state == S_RESULTS:
		return
	state = S_RESULTS
	title_layer.visible = false
	enough_btn.visible = false
	mouse_held = false
	var s := _score()
	results_body.text = "%s\nLocks opened: %d of %d\nWobbles: %d   ·   Best steady streak: %d" % [String(SETS[set_i]["name"]), locks_opened, LOCKS.size(), wobbles, best_streak]
	var line := L_END_LOW
	if s >= 3:
		line = L_END_GOOD
	elif s == 2:
		line = L_END_MID
	if locks_opened >= LOCKS.size() and wobbles == 0:
		line = L_CLEAN_RUN
	results_line.text = "\"%s\"" % line
	if locks_opened >= LOCKS.size() and SETS[set_i].has("memory"):
		results_body.text += "\n\n" + String(SETS[set_i]["memory"])
		results_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		results_body.custom_minimum_size = Vector2(560, 0)
	_set_mood("bright" if s >= 2 else "neutral", 999.0)
	results_layer.visible = true
	_update_status()


func _on_enough() -> void:
	_show_results()


func _on_done() -> void:
	if _emitted:
		return
	_emitted = true
	finished.emit(_score())
	queue_free()


# ---------------------------------------------------------------- input

func _on_board_input(ev: InputEvent) -> void:
	if state != S_PLAY:
		return
	if ev is InputEventMouseMotion:
		var mm := ev as InputEventMouseMotion
		pick = clampf((mm.position.x - TRACK_X0) / TRACK_W, 0.0, 1.0)
	elif ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			pick = clampf((mb.position.x - TRACK_X0) / TRACK_W, 0.0, 1.0)
			mouse_held = mb.pressed


func _input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var k: int = (ev as InputEventKey).keycode
		if k in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
			if state == S_TITLE and title_layer != null and title_layer.visible:
				_on_start()
				get_viewport().set_input_as_handled()
				return
			if state == S_RESULTS and k != KEY_SPACE:
				_on_done()
				get_viewport().set_input_as_handled()
				return
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed:
			mouse_held = false


# ---------------------------------------------------------------- update

func _closeness() -> float:
	if state != S_PLAY or pin_i >= sweets.size():
		return 0.0
	var d := absf(pick - _sweet(pin_i))
	return clampf(1.0 - d / 0.4, 0.0, 1.0)


func _process(delta: float) -> void:
	t += delta
	shake_t = maxf(shake_t - delta, 0.0)
	flourish_t = maxf(flourish_t - delta, 0.0)
	if mood_t > 0.0:
		mood_t -= delta
		if mood_t <= 0.0:
			_set_mood("neutral", 0.0)
	if state == S_PLAY:
		var dir := 0.0
		if Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A):
			dir -= 1.0
		if Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D):
			dir += 1.0
		pick = clampf(pick + dir * 0.5 * delta, 0.0, 1.0)
		var holding := mouse_held or key_held or Input.is_key_pressed(KEY_SPACE)
		if need_release:
			if not holding:
				need_release = false
			holding = false
		var inside := absf(pick - _sweet(pin_i)) <= tol
		if bool(SETS[set_i]["drift"]) and not drift_said and pin_i == 0 and lock_i == 0 and t > 0.0 and hold_t <= 0.0 and wobbles >= 1:
			drift_said = true
			_say(L_DRIFT)
		if holding and inside:
			slipping = false
			hold_t += delta
			if hold_t >= HOLD_TIME:
				_set_pin()
		elif holding:
			if not slipping:
				slipping = true
				_wobble()
			hold_t = maxf(hold_t - delta * 2.0, 0.0)
		else:
			slipping = false
			hold_t = maxf(hold_t - delta * 1.5, 0.0)
	elif state == S_OPEN:
		open_t += delta
		if open_t >= 1.1:
			_next_lock()
	var off := Vector2.ZERO
	if shake_t > 0.0 and not reduced:
		off = Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * 6.0 * (shake_t / 0.35)
	board.position = BOARD_POS + off
	if figure != null and not reduced and mood == "flustered":
		figure.position.x = 905.0 + sin(t * 40.0) * 2.0
	elif figure != null:
		figure.position.x = 905.0
	board.queue_redraw()


func _set_mood(m: String, dur: float) -> void:
	mood = m
	mood_t = dur
	if figure != null and tex.has(m):
		figure.texture = tex[m]


func _say(s: String) -> void:
	if bubble_label != null:
		bubble_label.text = s


func _update_status() -> void:
	if status_label == null:
		return
	if state == S_TITLE:
		status_label.text = "Three locks. Matilda's lesson."
	elif state == S_RESULTS:
		status_label.text = "Lesson over."
	else:
		var n: int = LOCKS[lock_i]
		status_label.text = "%s   ·   lock %d of %d   ·   pins %d / %d   ·   steady streak %d" % [String(SETS[set_i]["name"]), lock_i + 1, LOCKS.size(), mini(pin_i, n), n, streak]


func _sweet(i: int) -> float:
	var base: float = sweets[i]
	if not bool(SETS[set_i]["drift"]):
		return base
	# The cabinet's cheap pins pace like a sentry; slower while you hold steady on them.
	var amp := 0.06 if hold_t <= 0.0 else 0.03
	return clampf(base + sin(t * 0.7 + float(i) * 1.9) * amp, 0.05, 0.95)


func _flourish(text: String) -> void:
	flourish_text = text
	flourish_t = 1.4


func _plays() -> int:
	var cfg := ConfigFile.new()
	if cfg.load(CFG_PATH) != OK:
		return 0
	var v = cfg.get_value("matilda", "plays", 0)
	if typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT:
		return maxi(int(v), 0)
	return 0


func _bump_plays() -> void:
	var cfg := ConfigFile.new()
	cfg.load(CFG_PATH)  # missing file is fine: other games' sections are kept when it exists
	cfg.set_value("matilda", "plays", _plays() + 1)
	cfg.save(CFG_PATH)


# ---------------------------------------------------------------- drawing

func _heat_color(h: float) -> Color:
	if h < 0.5:
		return C_SOFT.lerp(C_GOLD, h * 2.0)
	return C_GOLD.lerp(C_ROSE, (h - 0.5) * 2.0)


func _draw_board() -> void:
	var b := board
	var fb := _f(font_body)
	b.draw_style_box(_box(Color(C_PLUM, 0.9), 22, Color(C_BRASS, 0.6), 2), Rect2(Vector2.ZERO, BOARD_SIZE))
	var li := mini(lock_i, LOCKS.size() - 1)
	var n: int = LOCKS[li]
	var closeness := _closeness()
	var heat := pow(closeness, 1.6)

	# shackle (lifts when the lock opens)
	var lift := 0.0
	if state == S_OPEN:
		lift = minf(open_t / 0.35, 1.0) * 30.0
	elif state == S_RESULTS and locks_opened >= LOCKS.size():
		lift = 30.0
	b.draw_arc(Vector2(340, 112 - lift), 82, PI, TAU, 40, C_BRASS.darkened(0.25), 24)
	b.draw_arc(Vector2(340, 112 - lift), 82, PI, TAU, 40, C_BRASS.lightened(0.15), 6)

	# body
	var body := Rect2(40, 108, 600, 196)
	b.draw_style_box(_box(C_BRASS, 24, C_BRASS.darkened(0.35), 3), body)
	var inner := Rect2(60, 124, 560, 164)
	b.draw_style_box(_box(C_BRASS.darkened(0.45), 14), inner)
	var shear_y := 206.0
	b.draw_line(Vector2(66, shear_y), Vector2(614, shear_y), Color(C_GOLD, 0.45), 2.0)

	var spacing := 560.0 / float(n)
	for i in n:
		var cx := 60.0 + spacing * (float(i) + 0.5)
		var ch := Rect2(cx - 22, 132, 44, 148)
		b.draw_style_box(_box(C_INK, 10), ch)
		var raise := 0.0
		var is_set := i < pin_i or state == S_OPEN or (state == S_RESULTS and lock_i >= LOCKS.size())
		if is_set:
			raise = 1.0
		elif i == pin_i and state == S_PLAY:
			raise = clampf(hold_t / HOLD_TIME, 0.0, 1.0)
		var dy := 0.0
		if i == pin_i and state == S_PLAY and not reduced:
			dy = sin(t * 38.0) * 3.0 * heat
		var top := lerpf(230.0, shear_y, raise) + dy
		var key_col := C_GOLD if is_set else C_BRASS.lightened(0.25)
		b.draw_style_box(_box(key_col, 7), Rect2(cx - 14, top, 28, 272 - top))
		b.draw_style_box(_box(C_SOFT, 7), Rect2(cx - 14, top - 62, 28, 58))
		if i == pin_i and state == S_PLAY:
			b.draw_style_box(_box(Color(0, 0, 0, 0), 10, _heat_color(heat), 3), ch.grow(4))
		if is_set:
			b.draw_circle(Vector2(cx, 292), 5, C_GOLD)

	if state == S_OPEN:
		var a := minf(open_t / 0.3, 1.0)
		b.draw_string(_f(font_title), Vector2(40, 92), "Click.", HORIZONTAL_ALIGNMENT_CENTER, 600, 34, Color(C_GOLD, a))

	# tension meter
	var mr := Rect2(684, 40, 60, 264)
	b.draw_style_box(_box(C_INK, 14, Color(C_BRASS, 0.7), 2), mr)
	var fill_h := 252.0 * heat
	var hc := _heat_color(heat)
	if fill_h > 2.0:
		b.draw_style_box(_box(hc, 10), Rect2(mr.position.x + 6, mr.end.y - 6 - fill_h, 48, fill_h))
	if heat > 0.55:
		var glow := (heat - 0.55) / 0.45
		if not reduced:
			glow *= 0.8 + 0.2 * sin(t * 10.0)
		b.draw_circle(Vector2(mr.get_center().x, mr.end.y - 6 - fill_h), 22.0 * glow + 6.0, Color(hc, 0.35 * glow))
	b.draw_string(fb, Vector2(664, 326), "tension", HORIZONTAL_ALIGNMENT_CENTER, 100, 18, C_SOFT)

	# keyway track and pick
	var tr := Rect2(TRACK_X0, 342, TRACK_W, 34)
	b.draw_style_box(_box(C_INK, 10, Color(C_BRASS, 0.5), 2), tr)
	for k in 21:
		var tx := TRACK_X0 + TRACK_W * float(k) / 20.0
		b.draw_line(Vector2(tx, 346), Vector2(tx, 352 if k % 5 != 0 else 358), Color(C_SOFT, 0.35), 1.0)
	var tip_x := TRACK_X0 + pick * TRACK_W
	if shake_t > 0.0 and not reduced:
		tip_x += sin(t * 70.0) * 5.0
	var py := 364.0
	b.draw_style_box(_box(C_ROSE, 8), Rect2(10, py - 10, 40, 20))
	b.draw_line(Vector2(48, py), Vector2(tip_x, py), C_PAPER.darkened(0.1), 5.0)
	b.draw_line(Vector2(tip_x, py), Vector2(tip_x + 9, py - 12), C_PAPER.darkened(0.1), 5.0)
	b.draw_circle(Vector2(tip_x + 9, py - 12), 3.5, hc)

	b.draw_string(fb, Vector2(TRACK_X0, 416), "Move: mouse or Left/Right   ·   Set: hold click or Space", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color(C_PAPER, 0.85))

	# steadiness streak: one gold pip per pin set without a wobble
	b.draw_string(fb, Vector2(684, 372), "steady", HORIZONTAL_ALIGNMENT_CENTER, 100, 17, C_SOFT)
	for k in mini(streak, 9):
		var px := 690.0 + float(k % 3) * 22.0
		var pyy := 390.0 + float(k / 3) * 16.0
		b.draw_circle(Vector2(px, pyy), 6.0, C_GOLD)

	if flourish_t > 0.0 and flourish_text != "":
		var a := clampf(flourish_t / 0.5, 0.0, 1.0)
		var rise := 0.0 if reduced else (1.4 - flourish_t) * 18.0
		b.draw_string(_f(font_title), Vector2(40, 330 - rise), flourish_text, HORIZONTAL_ALIGNMENT_CENTER, 600, 30, Color(C_GOLD, a))
		if not reduced:
			for k in 6:
				var ang := float(k) / 6.0 * TAU + t * 2.0
				var rr := 40.0 + (1.4 - flourish_t) * 60.0
				b.draw_circle(Vector2(340, 320 - rise) + Vector2(cos(ang), sin(ang)) * rr, 4.0, Color(C_ROSE, a))
