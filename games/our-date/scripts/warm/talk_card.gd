extends Control
## A short talk over their place: a thing near them opens a memory (keepsakes.gd), the diary is handed over,
## or they catch you reading it (diary_text.gd). Steps use the game's own form: ["n", text], ["s", mood, text], ["y", text].
## Click, Space or Enter goes on; Esc closes. It changes nothing in the game: whoever opens it decides what follows.
## Owner: the warm UI thread.

signal finished
signal mood(m: String)

var steps: Array = []
var who := ""
var player := "You"
var title := ""
var fonts: Dictionary = {}
var fscale := 1.0
var reduced := false
var accent := Color("#e46b8a")

var _i := -1
var _name: Label
var _text: Label
var _hint: Label
var _a := 0.0
var _done := false


func setup(p_steps: Array, p_who: String, p_player: String, p_title: String, p_fonts: Dictionary, p_scale := 1.0, p_reduced := false) -> void:
	steps = p_steps
	who = p_who
	player = p_player
	title = p_title
	fonts = p_fonts
	fscale = p_scale
	reduced = p_reduced


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	z_index = 45
	_name = _lab(fonts.get("title"), 24, accent)
	_name.position = Vector2(150, 496)
	_text = _lab(fonts.get("body"), 21, Color("#2b1d2e"))
	_text.position = Vector2(150, 532)
	_text.size = Vector2(980, 140)
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint = _lab(fonts.get("hand"), 20, Color("#7a5a6a"))
	_hint.position = Vector2(150, 660)
	_hint.text = "click or Space to go on"
	_a = 1.0 if reduced else 0.0
	next()


func _lab(f: Font, sz: int, col: Color) -> Label:
	var l := Label.new()
	if f != null:
		l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", int(round(sz * fscale)))
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l


func next() -> void:
	_i += 1
	if _i >= steps.size():
		close()
		return
	var st: Array = steps[_i]
	match String(st[0]):
		"n":
			_name.text = ""
			_text.text = _fill(String(st[1]))
			_text.add_theme_color_override("font_color", Color("#5a4a58"))
		"s":
			_name.text = who
			_text.text = _fill(String(st[2]))
			_text.add_theme_color_override("font_color", Color("#2b1d2e"))
			mood.emit(String(st[1]))
		"y":
			_name.text = player
			_text.text = _fill(String(st[1]))
			_text.add_theme_color_override("font_color", Color("#3a2a48"))
	_hint.text = "click or Space to go on" if _i < steps.size() - 1 else "click or Space to close"
	queue_redraw()


func _fill(s: String) -> String:
	return s.replace("{name}", player)


func close() -> void:
	if _done:
		return
	_done = true
	finished.emit()
	queue_free()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		next()


func _unhandled_key_input(e: InputEvent) -> void:
	if not (e is InputEventKey) or not e.pressed or e.echo:
		return
	if e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		get_viewport().set_input_as_handled()
		next()
	elif e.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		close()


func _process(delta: float) -> void:
	if _a < 1.0:
		_a = minf(1.0, _a + delta * 4.0)
		modulate.a = _a


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.08, 0.05, 0.1, 0.35))
	var box := Rect2(120, 470, 1040, 230)
	draw_rect(box.grow(4), Color(accent, 0.9))
	draw_rect(box, Color("#f5e9d4"))
	if title != "":
		var f: Font = fonts.get("hand")
		if f != null:
			var w := f.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, int(26 * fscale)).x + 36.0
			draw_rect(Rect2(140, 438, w, 40), Color("#2b1d2e"))
			draw_string(f, Vector2(158, 466), title, HORIZONTAL_ALIGNMENT_LEFT, -1, int(26 * fscale), Color("#f5e9d4"))
