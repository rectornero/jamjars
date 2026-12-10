extends Control
## WILHELM - "Two Cups". Pour chamomile together in the galley, then catch the flowers.

signal finished(score: int)

var reduced := false
var who_name := "Wilhelm"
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
const C_TEA := Color("#d9b56a")

enum St { TITLE, POUR, POURED, FLOWERS, BETWEEN, RESULTS }

const CUP_NAMES := ["Yours", "His", "One for the Pigeon"]

func _cup_name(i: int) -> String:
	if i == 2:
		return String(_brew.get("third", CUP_NAMES[2]))
	return CUP_NAMES[i]
const CUP_CX := 470.0
const RIM_Y := 390.0
const BOT_Y := 580.0
const TOP_W := 230.0
const BOT_W := 170.0

const L_START := "My hands are... on yours. Is that alright? Good. Gently. Gently is my whole personality now."
const L_NERVOUS := "I make chamomile when I'm nervous. You may notice there is a lot of chamomile."
const L_PERFECT := "HA! Look at that! -- sorry. Too loud. The galley is small and I am not."
const L_GOOD := "Twenty years with a sword, and this is the thing I'm proud of."
const L_GENEROUS := "That's... a generous cup. I respect it. I'll mop."
const L_SHY := "A shy cup. That's alright. We can be shy together."
const L_CATCH := "You caught it! I would have crushed it. I crush things. Not you, though."
const L_PIGEON := "And one for the Pigeon. He judges. But he drinks."
const L_DOZE := "Mm. Warm galley. Warm cup. Warm... I'm awake. I'm awake."

# Three brews rotate with each game played (local count in user://our_date_games.cfg, no network).
const GAMES_CFG := "user://our_date_games.cfg"
const BREWS := [
	{
		"name": "Chamomile", "sub": "Chamomile in the galley",
		"tea": "#d9b56a", "lo": 0.62, "hi": 0.8, "item": "flower", "items": 3, "need": 2,
		"third": "One for the Pigeon",
		"intro": "My hands are... on yours. Is that alright? Good. Gently. Gently is my whole personality now.",
		"third_line": "And one for the Pigeon. He judges. But he drinks.",
		"catch": "You caught it! I would have crushed it. I crush things. Not you, though.",
		"how_items": "Then click the drifting flowers (or Space when one is over the cup).",
		"hint_items": "Click the flowers, or Space when one is over the cup.",
	},
	{
		"name": "Campfire Coffee", "sub": "Campfire coffee, the way the company made it",
		"tea": "#6b4128", "lo": 0.4, "hi": 0.54, "item": "sugar", "items": 3, "need": 2,
		"third": "One for the night watch",
		"intro": "Coffee. Short and strong, like a sentry shift. Half a cup. Any more and you'll be up till Tuesday.",
		"third_line": "One for whoever's on watch. Somebody always is. Tonight it isn't me. That's new.",
		"catch": "Sugar. Twenty years I took it black to look hard. Don't tell the company.",
		"how_items": "Short cups this time. Then catch the falling sugar lumps.",
		"hint_items": "Catch the sugar lumps, or Space when one is over the cup.",
	},
	{
		"name": "Spiced Night Tea", "sub": "Spiced night tea, for the long way round",
		"tea": "#b8643f", "lo": 0.62, "hi": 0.8, "item": "spice", "items": 4, "need": 3,
		"third": "One for Laura, who will log it",
		"intro": "Night tea. Cinnamon, star anise, a little honey. My mother's. Well. My mother's, plus the honey. That's mine.",
		"third_line": "One for Laura. She'll write down that we made it. She'll write down that we were smiling.",
		"catch": "Star anise! Careful, it's the good one. I bargained a whole afternoon for that.",
		"how_items": "Then catch the spices: four of them this time, keep three.",
		"hint_items": "Catch the spices, or Space when one is over the cup.",
	},
]
const L_STREAK2 := "Two in a row. Don't look at me like that. I'm not blushing, it's the steam."
const L_STREAK3 := "Three! Three perfect cups! I'm telling the whole ship. ...No. I'm telling you. That's better."
const L_RETURN := ["You came back for more tea. Or for me. I'll take either. I'll take both.", "Again? Good. I already put the kettle on. I put it on an hour ago. Just in case.", "The galley's warmer with two. I measured. Roughly."]
const L_SHY_MORE := ["Small cups are honest cups.", "Room for more later. I like a reason for later."]
const L_SPILL_MORE := ["I'll mop. I've mopped worse. Never anything this sweet.", "Spilled? It's a galley floor. It's seen war. Mine, mostly."]

var _brew_i := 0
var _brew: Dictionary = BREWS[0]
var _plays := 0
var _streak := 0
var _best_streak := 0
var _flourish := 0.0
var _flourish_text := ""

var _state: int = St.TITLE
var _cup := 0
var _level := 0.0          # true level 0..1.15 (1.0 = rim)
var _shown := 0.0          # eased display level
var _target := 0.72
var _hold_mouse := false
var _hold_key := false
var _hold_time := 0.0
var _poured_any := false
var _tilt := 0.0
var _t := 0.0
var _idle := 0.0
var _phase_t := 0.0
var _pour_pts := 0
var _caught := 0
var _flowers: Array = []   # Array of Dictionary
var _spawned := 0
var _cup_pts: Array[int] = []
var _cup_words: Array[String] = []
var _mood := "neutral"
var _mood_hold := 0.0
var _mood_hold_name := "neutral"
var _bounce := 0.0
var _emitted := false
var _said_nervous := false
var _said_doze := false

var _tex := {}
var _canvas: Control
var _figure: TextureRect
var _bubble: PanelContainer
var _bubble_lbl: Label
var _cup_lbl: Label
var _hint_lbl: Label
var _hint_panel: PanelContainer
var _title_panel: PanelContainer
var _results_panel: PanelContainer
var _results_box: VBoxContainer
var _enough_btn: Button
var _start_btn: Button
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_load_brew()
	mouse_filter = Control.MOUSE_FILTER_STOP
	if font_title == null:
		font_title = ThemeDB.fallback_font
	if font_body == null:
		font_body = ThemeDB.fallback_font
	if font_hand == null:
		font_hand = font_body

	var bg := TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists("res://assets/bg/galley.jpg"):
		bg.texture = load("res://assets/bg/galley.jpg") as Texture2D
	add_child(bg)
	var dim := ColorRect.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(C_NIGHT, 0.55)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	for m in ["neutral", "bright", "dozing", "flustered"]:
		var p := "res://assets/figures/wilhelm_%s.png" % m
		if ResourceLoader.exists(p):
			_tex[m] = load(p)
	_figure = TextureRect.new()
	_figure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_figure.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_figure.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_figure.size = Vector2(300, 560)
	_figure.position = Vector2(940, 160)
	add_child(_figure)
	_set_mood("neutral")

	_canvas = Control.new()
	_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_STOP
	_canvas.draw.connect(_draw_game)
	_canvas.gui_input.connect(_on_canvas_input)
	add_child(_canvas)

	# Cup label (top-left)
	var cp := _panel(C_PLUM, 0.92, 14)
	cp.position = Vector2(24, 20)
	cp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cp)
	_cup_lbl = _label("Two Cups", font_title, 22, C_GOLD)
	cp.add_child(_cup_lbl)

	# Speech bubble
	_bubble = _panel(C_PAPER, 0.97, 18)
	_bubble.position = Vector2(700, 40)
	_bubble.custom_minimum_size = Vector2(540, 0)
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bubble)
	var bv := VBoxContainer.new()
	_bubble.add_child(bv)
	bv.add_child(_label(who_name, font_title, 18, C_ROSE))
	_bubble_lbl = _label("", font_hand, 22, C_INK)
	_bubble_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bubble_lbl.custom_minimum_size = Vector2(500, 0)
	bv.add_child(_bubble_lbl)
	_bubble.visible = false

	# Hint (bottom of play area)
	_hint_panel = _panel(C_NIGHT, 0.85, 14)
	_hint_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hint_panel)
	_hint_lbl = _label("", font_body, 19, C_PAPER)
	_hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint_panel.add_child(_hint_lbl)
	_hint_panel.visible = false

	# That's enough
	_enough_btn = _button("That's enough", 18)
	_enough_btn.focus_mode = Control.FOCUS_NONE
	_enough_btn.position = Vector2(24, 652)
	_enough_btn.pressed.connect(_on_enough)
	add_child(_enough_btn)

	_build_title()


# ---------------------------------------------------------------- UI helpers

func _style(col: Color, alpha: float, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(col, alpha)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	sb.border_color = Color(C_GOLD, 0.6)
	sb.set_border_width_all(2)
	return sb


func _panel(col: Color, alpha: float, radius: int) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _style(col, alpha, radius))
	return p


func _label(text: String, f: Font, sz: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	return l


func _button(text: String, sz: int) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", font_title)
	b.add_theme_font_size_override("font_size", sz)
	b.add_theme_color_override("font_color", C_INK)
	b.add_theme_color_override("font_hover_color", C_INK)
	b.add_theme_color_override("font_pressed_color", C_INK)
	b.add_theme_color_override("font_focus_color", C_INK)
	var n := _style(C_PAPER, 1.0, 14)
	var h := _style(C_GOLD, 1.0, 14)
	var pr := _style(C_ROSE, 1.0, 14)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", pr)
	b.add_theme_stylebox_override("focus", h)
	return b


func _build_title() -> void:
	_title_panel = _panel(C_PLUM, 0.96, 22)
	_title_panel.custom_minimum_size = Vector2(560, 0)
	add_child(_title_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	_title_panel.add_child(v)
	var t := _label("Two Cups", font_title, 44, C_GOLD)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var s := _label("%s, with %s" % [String(_brew["sub"]), who_name], font_hand, 22, C_SOFT)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(s)
	var how := _label("Hold the mouse or Space to pour. Let go at the gold line.\n" + String(_brew["how_items"]), font_body, 18, C_PAPER)
	how.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	how.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	how.custom_minimum_size = Vector2(520, 0)
	v.add_child(how)
	var brew_l := _label("Tonight's brew: %s" % String(_brew["name"]), font_title, 20, C_ROSE)
	brew_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(brew_l)
	_start_btn = _button("Start", 24)
	_start_btn.custom_minimum_size = Vector2(180, 52)
	_start_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_start_btn.pressed.connect(_on_start)
	v.add_child(_start_btn)
	_title_panel.reset_size()
	_title_panel.position = Vector2(470, 360) - _title_panel.get_combined_minimum_size() * 0.5
	_start_btn.call_deferred("grab_focus")


func _say(text: String) -> void:
	_bubble.visible = true
	_bubble_lbl.text = text
	_bubble.reset_size()


func _hint(text: String) -> void:
	_hint_panel.visible = text != ""
	_hint_lbl.text = text
	_hint_panel.reset_size()
	var sz := _hint_panel.get_combined_minimum_size()
	_hint_panel.position = Vector2(CUP_CX - sz.x * 0.5, 652)


func _set_mood(m: String) -> void:
	if not _tex.has(m):
		m = "neutral"
	if _tex.has(m):
		_figure.texture = _tex[m] as Texture2D
	if m == "bright" and m != _mood:
		_bounce = 1.0
	_mood = m


func _flash_mood(m: String, secs: float) -> void:
	_mood_hold_name = m
	_mood_hold = secs


# ---------------------------------------------------------------- flow

func _on_start() -> void:
	if _state != St.TITLE:
		return
	_title_panel.queue_free()
	_title_panel = null
	_plays += 1
	_save_plays()
	_begin_cup(0)
	if _plays > 3 and _rng.randf() < 0.5:
		_say(L_RETURN[_rng.randi() % L_RETURN.size()])
	else:
		_say(String(_brew["intro"]))
	_flash_mood("flustered", 2.0)


func _begin_cup(i: int) -> void:
	_cup = i
	_level = 0.0
	_shown = 0.0
	_hold_time = 0.0
	_poured_any = false
	_pour_pts = 0
	_caught = 0
	_flowers.clear()
	_spawned = 0
	_target = _rng.randf_range(float(_brew["lo"]), float(_brew["hi"]))
	_state = St.POUR
	_phase_t = 0.0
	_cup_lbl.text = "%s - cup %d of 3 - %s" % [String(_brew["name"]), i + 1, _cup_name(i)]
	_hint("Hold mouse / Space to pour. Let go at the gold line.")
	if i == 1:
		_say(L_NERVOUS)
	elif i == 2:
		_say(String(_brew["third_line"]))


func _begin_hold() -> void:
	_idle = 0.0
	if _state == St.POUR:
		if not (_hold_mouse or _hold_key):
			_hold_time = 0.0


func _end_hold() -> void:
	_idle = 0.0
	if _state == St.POUR and _poured_any and not (_hold_mouse or _hold_key):
		if _level >= 0.12:
			_finish_pour()


func _finish_pour() -> void:
	_state = St.POURED
	_phase_t = 0.0
	var d := _level - _target
	var word := ""
	if _level > 1.0:
		_pour_pts = 0
		word = "Generous"
		_say(L_GENEROUS if _rng.randf() < 0.5 else L_SPILL_MORE[_rng.randi() % L_SPILL_MORE.size()])
		_flash_mood("flustered", 2.0)
	elif absf(d) <= 0.045:
		_pour_pts = 2
		word = "Just right"
		_say(L_PERFECT)
		_flash_mood("bright", 2.5)
	elif absf(d) <= 0.11:
		_pour_pts = 1
		word = "Lovely"
		_say(L_GOOD)
		_flash_mood("bright", 2.0)
	elif d < 0.0:
		_pour_pts = 0
		word = "Shy"
		_say(L_SHY if _rng.randf() < 0.5 else L_SHY_MORE[_rng.randi() % L_SHY_MORE.size()])
	else:
		_pour_pts = 0
		word = "Brimming"
		_say(L_GENEROUS)
		_flash_mood("flustered", 1.5)
	_cup_words.append(word)
	_hint("")
	if _pour_pts == 2:
		_streak += 1
		_best_streak = maxi(_best_streak, _streak)
		if _streak >= 2:
			_flourish = 1.0
			_flourish_text = "Perfect pour x%d" % _streak
			_say(L_STREAK3 if _streak >= 3 else L_STREAK2)
			_flash_mood("flustered" if _streak == 2 else "bright", 2.5)
	else:
		_streak = 0


func _begin_flowers() -> void:
	_state = St.FLOWERS
	_phase_t = 0.0
	_spawned = 0
	_hint(String(_brew["hint_items"]))


func _spawn_flower() -> void:
	var f := {
		"x0": _rng.randf_range(260.0, 680.0),
		"y": 90.0,
		"ph": _rng.randf_range(0.0, TAU),
		"amp": _rng.randf_range(60.0, 120.0),
		"spd": _rng.randf_range(62.0, 78.0),
		"state": 0,   # 0 falling, 1 caught (sliding into cup), 2 in cup, 3 missed
		"t": 0.0,
		"pos": Vector2.ZERO,
	}
	f["pos"] = Vector2(float(f["x0"]), 90.0)
	_flowers.append(f)
	_spawned += 1


func _catch(f: Dictionary) -> void:
	f["state"] = 1
	f["t"] = 0.0
	f["from"] = f["pos"]
	_caught += 1
	_idle = 0.0
	if _caught == 1 and _cup == 0:
		_say(String(_brew["catch"]))
	_flash_mood("bright", 1.2)


func _try_catch_point(p: Vector2) -> bool:
	if _state != St.FLOWERS:
		return false
	for f in _flowers:
		var fd: Dictionary = f
		if int(fd["state"]) == 0:
			var fp: Vector2 = fd["pos"]
			if fp.distance_to(p) < 42.0:
				_catch(fd)
				return true
	return false


func _try_catch_space() -> bool:
	if _state != St.FLOWERS:
		return false
	for f in _flowers:
		var fd: Dictionary = f
		if int(fd["state"]) == 0:
			var fp: Vector2 = fd["pos"]
			if absf(fp.x - CUP_CX) < TOP_W * 0.5 + 20.0 and fp.y > RIM_Y - 190.0 and fp.y < RIM_Y + 30.0:
				_catch(fd)
				return true
	return false


func _flower_over_cup(fp: Vector2) -> bool:
	return absf(fp.x - CUP_CX) < TOP_W * 0.5 + 20.0 and fp.y > RIM_Y - 190.0 and fp.y < RIM_Y + 30.0


func _finish_cup() -> void:
	var pts := _pour_pts + (1 if _caught >= int(_brew["need"]) else 0)
	_cup_pts.append(pts)
	_state = St.BETWEEN
	_phase_t = 0.0
	_hint("")
	if _caught == 0:
		_say("No flowers? Plain tea is honest tea. Like me. Mostly.")
	elif _caught >= int(_brew["items"]) and _cup != 0:
		_say("Every one. Your hands are better at this than mine. Mine are... large.")
		_flash_mood("flustered", 1.5)


func _total() -> int:
	var t := 0
	for p in _cup_pts:
		t += p
	return t


func _score() -> int:
	var t := _total()
	if t >= 7:
		return 3
	if t >= 4:
		return 2
	if t >= 2:
		return 1
	return 0


func _on_enough() -> void:
	if _state == St.RESULTS:
		return
	_show_results()


func _show_results() -> void:
	_state = St.RESULTS
	_hold_mouse = false
	_hold_key = false
	if _title_panel != null:
		_title_panel.queue_free()
		_title_panel = null
	_enough_btn.visible = false
	_hint("")
	_cup_lbl.text = "Two Cups"
	var sc := _score()
	var closing := ""
	match sc:
		3: closing = "Three cups, four hands, not one broken mug. Same time next storm?"
		2: closing = "That was nice. Quiet. I don't get a lot of quiet. Thank you."
		1: closing = "Tea's tea. Company's the good part. You were the good part."
		_: closing = "We didn't make much tea. I didn't mind. I just liked the sitting."
	_say(closing)
	_flash_mood("bright" if sc >= 2 else "neutral", 999.0)

	_results_panel = _panel(C_PLUM, 0.97, 22)
	_results_panel.custom_minimum_size = Vector2(520, 0)
	add_child(_results_panel)
	_results_box = VBoxContainer.new()
	_results_box.add_theme_constant_override("separation", 10)
	_results_panel.add_child(_results_box)
	var t := _label("Three Cups of %s" % String(_brew["name"]), font_title, 30, C_GOLD)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_results_box.add_child(t)
	for i in 3:
		var row := HBoxContainer.new()
		var n := _label(_cup_name(i), font_body, 20, C_SOFT)
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(n)
		var r := "not poured"
		var col := Color(C_SOFT, 0.6)
		if i < _cup_pts.size():
			var w: String = _cup_words[i] if i < _cup_words.size() else ""
			r = "%s  (%d/3)" % [w, _cup_pts[i]]
			col = C_GOLD if _cup_pts[i] >= 2 else C_PAPER
		row.add_child(_label(r, font_hand, 22, col))
		_results_box.add_child(row)
	if _best_streak >= 2:
		var stl := _label("Perfect pours in a row: %d" % _best_streak, font_hand, 20, C_GOLD)
		stl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_results_box.add_child(stl)
	var verdict := ["Just company", "Nice", "Lovely", "Wonderful"]
	var vl := _label(verdict[sc], font_title, 26, C_ROSE)
	vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_results_box.add_child(vl)
	var done := _button("Done", 22)
	done.custom_minimum_size = Vector2(160, 48)
	done.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	done.pressed.connect(_on_done)
	_results_box.add_child(done)
	_results_panel.reset_size()
	_results_panel.position = Vector2(470, 380) - _results_panel.get_combined_minimum_size() * 0.5
	done.call_deferred("grab_focus")
	_canvas.queue_redraw()


func _on_done() -> void:
	if _emitted:
		return
	_emitted = true
	finished.emit(_score())
	queue_free()


# ---------------------------------------------------------------- input

func _on_canvas_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			_idle = 0.0
			if _state == St.FLOWERS:
				_try_catch_point(mb.position)
			elif _state == St.POUR:
				_begin_hold()
				_hold_mouse = true
			_canvas.accept_event()


func _input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed and _hold_mouse:
			_hold_mouse = false
			_end_hold()
		return
	if ev is InputEventKey:
		var k := ev as InputEventKey
		if k.keycode != KEY_SPACE or k.echo:
			return
		if _state == St.POUR or _state == St.FLOWERS or _state == St.POURED or _state == St.BETWEEN:
			if k.pressed:
				if _state == St.POUR:
					_begin_hold()
					_hold_key = true
				elif _state == St.FLOWERS:
					_try_catch_space()
			else:
				if _hold_key:
					_hold_key = false
					_end_hold()
			get_viewport().set_input_as_handled()


# ---------------------------------------------------------------- update

func _process(delta: float) -> void:
	_t += delta
	_phase_t += delta
	_idle += delta
	var holding := _hold_mouse or _hold_key

	match _state:
		St.POUR:
			if holding:
				_hold_time += delta
				_poured_any = true
				# eases in: starts as a trickle, settles into a steady pour
				var rate := lerpf(0.10, 0.30, clampf(_hold_time / 1.2, 0.0, 1.0))
				_level = minf(_level + rate * delta, 1.15)
		St.POURED:
			if _phase_t > 1.6:
				_begin_flowers()
		St.FLOWERS:
			var n_items := int(_brew["items"])
			if _spawned < n_items and _phase_t > float(_spawned) * (1.1 if n_items <= 3 else 0.95):
				_spawn_flower()
			var all_done := _spawned >= n_items
			for f in _flowers:
				var fd: Dictionary = f
				var st := int(fd["state"])
				fd["t"] = float(fd["t"]) + delta
				if st == 0:
					fd["y"] = float(fd["y"]) + float(fd["spd"]) * delta
					var sway := 0.0
					if not reduced:
						sway = sin(_t * 0.9 + float(fd["ph"])) * float(fd["amp"])
					var x := clampf(float(fd["x0"]) + sway, 200.0, 760.0)
					fd["pos"] = Vector2(x, float(fd["y"]))
					if float(fd["y"]) > 700.0:
						fd["state"] = 3
					all_done = false
				elif st == 1:
					var k := clampf(float(fd["t"]) / 0.5, 0.0, 1.0)
					var from: Vector2 = fd["from"]
					var to := Vector2(CUP_CX + (float(fd["x0"]) - 470.0) * 0.15, _surface_y(_shown) - 4.0)
					fd["pos"] = from.lerp(to, k * k * (3.0 - 2.0 * k))
					if k >= 1.0:
						fd["state"] = 2
					all_done = false
			if all_done:
				_finish_cup()
		St.BETWEEN:
			if _phase_t > 1.8:
				if _cup < 2:
					_begin_cup(_cup + 1)
				else:
					_show_results()

	# eased display level (a little overshoot wobble unless reduced)
	if reduced:
		_shown = _level
	else:
		_shown = lerpf(_shown, _level, clampf(delta * 9.0, 0.0, 1.0))
	_tilt = lerpf(_tilt, 0.5 if (holding and _state == St.POUR) else 0.0, clampf(delta * 10.0, 0.0, 1.0))

	# mood
	if _mood_hold > 0.0:
		_mood_hold -= delta
		_set_mood(_mood_hold_name)
	elif _state == St.RESULTS:
		pass
	elif holding:
		_set_mood("flustered")
	elif _idle > 5.0 and _state != St.TITLE:
		_set_mood("dozing")
		if not _said_doze:
			_said_doze = true
			_say(L_DOZE)
	else:
		_set_mood("neutral")

	_bounce = maxf(0.0, _bounce - delta * 2.5)
	_flourish = maxf(0.0, _flourish - delta * 0.45)
	var off := 0.0
	if not reduced:
		off = -absf(sin(_bounce * PI * 3.0)) * 14.0 * _bounce
		if _mood == "dozing":
			off += sin(_t * 1.5) * 3.0
	_figure.position = Vector2(940, 160 + off)
	_canvas.queue_redraw()


# ---------------------------------------------------------------- drawing

func _surface_y(lv: float) -> float:
	return BOT_Y - (BOT_Y - RIM_Y) * clampf(lv, 0.0, 1.0)


func _half_w_at(y: float) -> float:
	var k := (BOT_Y - y) / (BOT_Y - RIM_Y)
	return lerpf(BOT_W, TOP_W, k) * 0.5


func _draw_game() -> void:
	var c := _canvas
	var f: Font = font_body
	if _state == St.TITLE or _state == St.RESULTS:
		return

	# table + saucer
	c.draw_rect(Rect2(180, BOT_Y + 14, 600, 10), Color(C_INK, 0.6))
	c.draw_set_transform(Vector2(CUP_CX, BOT_Y + 8), 0.0, Vector2(1.0, 0.22))
	c.draw_circle(Vector2.ZERO, 160.0, Color(C_SOFT, 0.9))
	c.draw_circle(Vector2.ZERO, 120.0, Color(C_PAPER, 0.95))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# cup body (back)
	var tl := Vector2(CUP_CX - TOP_W * 0.5, RIM_Y)
	var tr := Vector2(CUP_CX + TOP_W * 0.5, RIM_Y)
	var br := Vector2(CUP_CX + BOT_W * 0.5, BOT_Y)
	var bl := Vector2(CUP_CX - BOT_W * 0.5, BOT_Y)
	# handle
	c.draw_arc(Vector2(CUP_CX + TOP_W * 0.5 - 4, RIM_Y + 80), 42.0, -PI * 0.5, PI * 0.5, 24, C_PAPER, 16.0)
	c.draw_arc(Vector2(CUP_CX + TOP_W * 0.5 - 4, RIM_Y + 80), 42.0, -PI * 0.5, PI * 0.5, 24, C_SOFT, 4.0)
	c.draw_colored_polygon(PackedVector2Array([tl, tr, br, bl]), C_PAPER)

	# tea
	if _shown > 0.003:
		var sy := minf(_surface_y(_shown), BOT_Y - 12.0)
		var hw := _half_w_at(sy)
		var pts := PackedVector2Array()
		var n := 14
		for i in n + 1:
			var x := CUP_CX - hw + 2.0 * hw * float(i) / float(n)
			var wob := 0.0
			if not reduced and (_hold_mouse or _hold_key or absf(_shown - _level) > 0.002):
				wob = sin(_t * 9.0 + float(i) * 0.9) * 2.5
			elif not reduced:
				wob = sin(_t * 2.0 + float(i) * 0.7) * 0.8
			pts.append(Vector2(x, sy + wob))
		var bhw := BOT_W * 0.5 - 6.0
		pts.append(Vector2(CUP_CX + bhw, BOT_Y - 6))
		pts.append(Vector2(CUP_CX - bhw, BOT_Y - 6))
		c.draw_colored_polygon(pts, _tea_col())
		c.draw_line(Vector2(CUP_CX - hw + 4, sy), Vector2(CUP_CX + hw - 4, sy), Color(C_PAPER, 0.5), 2.0)
	# overflow drips
	if _level > 1.0:
		var o := (_level - 1.0) / 0.15
		for side in [-1.0, 1.0]:
			var sx := CUP_CX + float(side) * (TOP_W * 0.5 + 2.0)
			var drip := 40.0 + o * 130.0
			c.draw_line(Vector2(sx, RIM_Y), Vector2(sx + float(side) * 6.0, RIM_Y + drip), _tea_col(), 7.0)
			c.draw_circle(Vector2(sx + float(side) * 6.0, RIM_Y + drip), 6.0, _tea_col())
		c.draw_set_transform(Vector2(CUP_CX, BOT_Y + 10), 0.0, Vector2(1.0, 0.22))
		c.draw_circle(Vector2.ZERO, 100.0 + o * 70.0, Color(_tea_col(), 0.8))
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# cup outline + rim
	c.draw_polyline(PackedVector2Array([tl, bl, br, tr]), C_INK, 3.0)
	c.draw_line(tl + Vector2(-6, 0), tr + Vector2(6, 0), C_PAPER, 8.0)
	c.draw_line(tl + Vector2(-6, 0), tr + Vector2(6, 0), C_INK, 2.0)
	c.draw_string(f, Vector2(CUP_CX - 100, BOT_Y - 20), _cup_name(_cup), HORIZONTAL_ALIGNMENT_CENTER, 200, 16, Color(C_PLUM, 0.75))

	# target line
	if _state == St.POUR or _state == St.POURED:
		var ty := _surface_y(_target)
		var thw := _half_w_at(ty) + 26.0
		var x0 := CUP_CX - thw
		while x0 < CUP_CX + thw:
			c.draw_line(Vector2(x0, ty), Vector2(minf(x0 + 12.0, CUP_CX + thw), ty), C_GOLD, 4.0)
			x0 += 20.0
		c.draw_string(f, Vector2(CUP_CX - thw - 130, ty + 6), "just right", HORIZONTAL_ALIGNMENT_RIGHT, 120, 18, C_GOLD)

	# flowers in cup
	for fl in _flowers:
		var fd: Dictionary = fl
		var st := int(fd["state"])
		if st == 2:
			_draw_flower(c, Vector2(float(fd["x0"]) * 0.15 + CUP_CX - 70.5, _surface_y(_shown) - 4.0 + (0.0 if reduced else sin(_t * 2.0 + float(fd["ph"])) * 2.0)), 0.8)

	# kettle (only while pouring)
	if _state == St.POUR or _state == St.POURED:
		_draw_kettle(c)

	# falling flowers
	for fl in _flowers:
		var fd: Dictionary = fl
		var st := int(fd["state"])
		if st == 0 or st == 1:
			var fp: Vector2 = fd["pos"]
			if st == 0 and _flower_over_cup(fp):
				c.draw_circle(fp, 30.0, Color(C_GOLD, 0.25))
			_draw_flower(c, fp, 1.0)

	# perfect-pour flourish: a gold steam heart over the cup and a stamp
	if _flourish > 0.0:
		var a := clampf(_flourish * 1.6, 0.0, 1.0)
		var rise := 0.0 if reduced else (1.0 - _flourish) * 60.0
		var hc := Vector2(CUP_CX, RIM_Y - 70.0 - rise)
		if not reduced:
			for i in 8:
				var ang := TAU * float(i) / 8.0 + _t * 1.5
				c.draw_circle(Vector2(CUP_CX, RIM_Y) + Vector2(cos(ang), sin(ang) * 0.3) * (TOP_W * 0.5 + 30.0 * (1.0 - _flourish)), 4.0, Color(C_GOLD, a))
		c.draw_circle(hc + Vector2(-11, -6), 13.0, Color(C_ROSE, a * 0.9))
		c.draw_circle(hc + Vector2(11, -6), 13.0, Color(C_ROSE, a * 0.9))
		c.draw_colored_polygon(PackedVector2Array([hc + Vector2(-23, -2), hc + Vector2(23, -2), hc + Vector2(0, 24)]), Color(C_ROSE, a * 0.9))
		c.draw_string(font_title, Vector2(CUP_CX - 160, RIM_Y - 110.0 - rise), _flourish_text, HORIZONTAL_ALIGNMENT_CENTER, 320, 26, Color(C_GOLD, a))


func _draw_flower(c: Control, p: Vector2, s: float) -> void:
	var kind := String(_brew["item"])
	if kind == "sugar":
		var hs := 10.0 * s
		var rot := 0.0 if reduced else _t * 0.8
		c.draw_set_transform(p, rot, Vector2.ONE)
		c.draw_rect(Rect2(-hs, -hs, hs * 2.0, hs * 2.0), Color(1, 1, 1, 0.97))
		c.draw_rect(Rect2(-hs, -hs, hs * 2.0, hs * 2.0), Color(C_SOFT, 0.9), false, 2.0)
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		return
	if kind == "spice":
		var spin := 0.0 if reduced else _t * 0.6
		for i in 8:
			var a2 := TAU * float(i) / 8.0 + spin
			c.draw_line(p, p + Vector2(cos(a2), sin(a2)) * 15.0 * s, Color("#7a4a2a"), 6.0 * s)
			c.draw_circle(p + Vector2(cos(a2), sin(a2)) * 13.0 * s, 3.5 * s, Color("#c98a4a"))
		c.draw_circle(p, 5.0 * s, Color("#5a3420"))
		return
	for i in 6:
		var a := TAU * float(i) / 6.0 + (0.0 if reduced else _t * 0.4)
		c.draw_circle(p + Vector2(cos(a), sin(a)) * 10.0 * s, 8.0 * s, Color(1, 1, 1, 0.95))
	c.draw_circle(p, 7.0 * s, C_GOLD)


func _draw_kettle(c: Control) -> void:
	var k := Vector2(CUP_CX - 150.0, RIM_Y - 140.0)
	var shake := 0.0
	if not reduced and (_hold_mouse or _hold_key):
		shake = sin(_t * 30.0) * 0.015
	var ang := _tilt + shake
	var tip_local := Vector2(78, -22)
	var tip := k + tip_local.rotated(ang)
	# stream
	if (_hold_mouse or _hold_key) and _state == St.POUR:
		var sy := _surface_y(_shown)
		var end := Vector2(CUP_CX - 50.0, sy)
		var mid := Vector2(tip.x + 18.0, (tip.y + sy) * 0.5)
		var pts := PackedVector2Array()
		for i in 11:
			var u := float(i) / 10.0
			var q := tip.lerp(mid, u).lerp(mid.lerp(end, u), u)
			if not reduced:
				q.x += sin(_t * 20.0 + u * 6.0) * 1.5
			pts.append(q)
		c.draw_polyline(pts, _tea_col(), lerpf(3.0, 7.0, clampf(_hold_time / 1.2, 0.0, 1.0)))
	c.draw_set_transform(k, ang, Vector2.ONE)
	# spout
	c.draw_colored_polygon(PackedVector2Array([Vector2(30, -10), Vector2(80, -30), Vector2(82, -18), Vector2(36, 18)]), C_SOFT)
	# body
	c.draw_circle(Vector2.ZERO, 58.0, C_PLUM)
	c.draw_circle(Vector2.ZERO, 52.0, C_SOFT)
	c.draw_rect(Rect2(-22, -66, 44, 12), C_PLUM)
	c.draw_circle(Vector2(0, -70), 8.0, C_GOLD)
	# handle
	c.draw_arc(Vector2(-58, -4), 34.0, PI * 0.5, PI * 1.5, 20, C_PLUM, 12.0)
	# your hand (small) under his (huge)
	c.draw_circle(Vector2(-88, -6), 18.0, Color("#e9c6a5"))
	c.draw_set_transform(k + Vector2(-92, -2).rotated(ang), ang - 0.2, Vector2(1.0, 0.7))
	c.draw_circle(Vector2.ZERO, 38.0, Color("#a8704c"))
	c.draw_circle(Vector2(18, -14), 12.0, Color("#a8704c"))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if _hold_mouse or _hold_key:
		c.draw_string(font_hand, k + Vector2(-150, -80), "(his hands on yours)", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, C_ROSE)


# ---------------------------------------------------------------- brews (local play count)

func _tea_col() -> Color:
	return Color(String(_brew.get("tea", "#d9b56a")))


func _load_brew() -> void:
	var cf := ConfigFile.new()
	if cf.load(GAMES_CFG) == OK:
		_plays = int(cf.get_value("wilhelm", "plays", 0))
	_plays = maxi(_plays, 0)
	_brew_i = _plays % BREWS.size()
	_brew = BREWS[_brew_i]


func _save_plays() -> void:
	var cf := ConfigFile.new()
	cf.load(GAMES_CFG)  # keep other games' sections
	cf.set_value("wilhelm", "plays", _plays)
	cf.save(GAMES_CFG)
