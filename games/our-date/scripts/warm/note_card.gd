extends Control
## A folded paper note with a wax heart seal. Break the seal, it unfolds, and the
## body is handwritten letter by letter. "Keep it" closes it.
##   show_note(title, body, accent, reduced, on_close)
## Emits sound("seal"), sound("rustle"), sound("pop") for a warm_sfx to play.

signal sound(name: String)

const NIGHT := Color("#22152f")
const PLUM := Color("#3a2450")
const PAPER := Color("#f5e9d4")
const INK := Color("#2b1d2e")
const ROSE := Color("#e46b8a")
const GOLD := Color("#e8b45a")
const LAMP := Color("#ffd9a0")
const AMBER := Color("#f2a65a")

const W := 600.0
const PAD_X := 52.0
const TITLE_BASE := 62.0
const BODY_BASE := 118.0
const LINE_H := 40.0
const TITLE_SIZE := 26
const BODY_SIZE := 30
const CHARS_PER_SEC := 38.0
const FOLDED_Y := 0.4

var _caveat: Font
var _nunito: Font
var _title := ""
var _body := ""
var _accent := ROSE
var _reduced := false
var _on_close: Callable
var _state := "idle"  # idle, sealed, cracking, unfolding, writing, done
var _lines: PackedStringArray = []
var _total := 0
var _shown := 0.0
var _t := 0.0
var _crack := 0.0
var _dim := 0.0
var _paper: Control
var _seal: Control
var _keep: Button
var _h := 300.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_caveat = load("res://assets/fonts/Caveat.ttf")
	_nunito = load("res://assets/fonts/Nunito.ttf")
	resized.connect(_layout)

func show_note(title: String, body: String, accent: Color, reduced: bool, on_close: Callable) -> void:
	if _caveat == null:
		_caveat = load("res://assets/fonts/Caveat.ttf")
		_nunito = load("res://assets/fonts/Nunito.ttf")
	if not is_inside_tree():
		await ready
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_title = title
	_body = body
	_accent = accent
	_reduced = reduced
	_on_close = on_close
	_wrap()
	_h = clampf(BODY_BASE + float(maxi(_lines.size(), 2) - 1) * LINE_H + 92.0, 260.0, 680.0)
	_build()
	_state = "sealed"
	_shown = 0.0
	_crack = 0.0
	if _reduced:
		_dim = 1.0
		_paper.rotation = 0.0
	else:
		_dim = 0.0
		var tw := create_tween().set_parallel(true)
		tw.tween_property(self, "_dim", 1.0, 0.35)
		var target := _paper.position
		_paper.position = target + Vector2(0, 90)
		_paper.modulate.a = 0.0
		_seal.modulate.a = 0.0
		tw.tween_property(_paper, "position", target, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(_paper, "modulate:a", 1.0, 0.3)
		tw.tween_property(_seal, "modulate:a", 1.0, 0.3).set_delay(0.3)
	sound.emit("rustle")

## Jump straight to the open note (for tests and skips). fraction of body written.
func open_now(fraction: float = 1.0) -> void:
	_crack = 1.0
	_paper.scale = Vector2.ONE
	_seal.visible = false
	_shown = clampf(fraction, 0.0, 1.0) * _total
	if _shown >= _total:
		_finish()
	else:
		_state = "writing"
	_paper.queue_redraw()

func _viewport_size() -> Vector2:
	if size.x > 2.0 and size.y > 2.0:
		return size
	return get_viewport_rect().size if is_inside_tree() else Vector2(1280, 720)

func _wrap() -> void:
	_lines = PackedStringArray()
	var maxw := W - PAD_X * 2.0
	for para in _body.split("\n"):
		var cur := ""
		for word in para.split(" ", false):
			var trial := word if cur == "" else cur + " " + word
			if cur != "" and _caveat.get_string_size(trial, HORIZONTAL_ALIGNMENT_LEFT, -1, BODY_SIZE).x > maxw:
				_lines.append(cur)
				cur = word
			else:
				cur = trial
		_lines.append(cur)
	_total = 0
	for l in _lines:
		_total += l.length()

func _build() -> void:
	for c in get_children():
		c.queue_free()
	_paper = Control.new()
	_paper.name = "Paper"
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paper.size = Vector2(W, _h)
	_paper.pivot_offset = _paper.size * 0.5
	_paper.rotation = 0.0 if _reduced else deg_to_rad(-1.5)
	_paper.scale = Vector2(1.0, FOLDED_Y)
	_paper.draw.connect(_draw_paper)
	add_child(_paper)
	_keep = Button.new()
	_keep.text = "Keep it"
	_keep.focus_mode = Control.FOCUS_ALL
	_keep.add_theme_font_override("font", _caveat)
	_keep.add_theme_font_size_override("font_size", 28)
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = PAPER.darkened(0.06) if st == "normal" else (LAMP if st != "pressed" else GOLD)
		if st == "focus":
			sb.draw_center = false
		sb.border_color = Color(INK, 0.35) if st != "focus" else _accent
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(6)
		sb.content_margin_left = 22
		sb.content_margin_right = 22
		sb.content_margin_top = 2
		sb.content_margin_bottom = 4
		sb.shadow_color = Color(NIGHT, 0.25)
		sb.shadow_size = 3 if st != "focus" else 0
		sb.shadow_offset = Vector2(0, 2)
		_keep.add_theme_stylebox_override(st, sb)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		_keep.add_theme_color_override(k, INK)
	_keep.visible = false
	_keep.pressed.connect(_on_keep)
	_paper.add_child(_keep)
	_seal = Control.new()
	_seal.name = "Seal"
	_seal.size = Vector2(110, 110)
	_seal.pivot_offset = _seal.size * 0.5
	_seal.mouse_filter = Control.MOUSE_FILTER_STOP
	_seal.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_seal.tooltip_text = "Break the seal"
	_seal.draw.connect(_draw_seal)
	_seal.gui_input.connect(_seal_input)
	add_child(_seal)
	_layout()

func _layout() -> void:
	if _paper == null:
		return
	var vs := _viewport_size()
	_paper.position = (vs - _paper.size) * 0.5
	_seal.position = vs * 0.5 - _seal.size * 0.5
	_keep.reset_size()
	_keep.position = Vector2(W - PAD_X - _keep.size.x + 10.0, _h - 64.0)

func _seal_input(e: InputEvent) -> void:
	if _state != "sealed":
		return
	if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventScreenTouch and e.pressed):
		_break_seal()
		_seal.accept_event()

func _gui_input(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventScreenTouch and e.pressed):
		if _state == "writing":
			_shown = _total
			accept_event()

func _input(e: InputEvent) -> void:
	if not visible or _state == "idle":
		return
	if e.is_action_pressed("ui_accept") or e.is_action_pressed("ui_select"):
		if _state == "sealed":
			_break_seal()
			get_viewport().set_input_as_handled()
		elif _state == "writing":
			_shown = _total
			get_viewport().set_input_as_handled()

func _break_seal() -> void:
	_state = "cracking"
	sound.emit("seal")
	_seal.mouse_default_cursor_shape = Control.CURSOR_ARROW
	if _reduced:
		_crack = 1.0
		_seal.visible = false
		_paper.scale = Vector2.ONE
		_paper.queue_redraw()
		sound.emit("rustle")
		_shown = _total
		_finish()
		return
	var tw := create_tween()
	tw.tween_property(self, "_crack", 0.35, 0.18).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func(): sound.emit("rustle"); _state = "unfolding")
	tw.set_parallel(true)
	tw.tween_property(self, "_crack", 1.0, 0.6).set_ease(Tween.EASE_IN)
	tw.tween_property(_paper, "scale:y", 1.0, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.set_parallel(false)
	tw.tween_callback(func():
		_seal.visible = false
		if _state == "unfolding":
			_state = "writing")

func _finish() -> void:
	_state = "done"
	_shown = _total
	_keep.visible = true
	_layout()
	_keep.grab_focus()
	if not _reduced:
		_keep.modulate.a = 0.0
		create_tween().tween_property(_keep, "modulate:a", 1.0, 0.35)
	_paper.queue_redraw()

func _on_keep() -> void:
	if _state == "closing":
		return
	_state = "closing"
	sound.emit("pop")
	if _on_close.is_valid():
		_on_close.call()
	if _reduced:
		queue_free()
		return
	var tw := create_tween().set_parallel(true)
	tw.tween_property(self, "modulate:a", 0.0, 0.25)
	tw.tween_property(_paper, "position:y", _paper.position.y - 30.0, 0.25)
	tw.chain().tween_callback(queue_free)

func _process(delta: float) -> void:
	_t += delta
	if _state == "writing":
		_shown = minf(_shown + delta * CHARS_PER_SEC, float(_total))
		if _shown >= _total:
			_finish()
	queue_redraw()
	if _paper:
		_paper.queue_redraw()
	if _seal and _seal.visible:
		_seal.queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, _viewport_size()), Color(NIGHT, 0.8 * _dim))
	if _state == "sealed" and _paper:
		var a := 0.55 + (0.0 if _reduced else 0.25 * sin(_t * 2.4))
		var vs := _viewport_size()
		var hint := "break the seal"
		var y := vs.y * 0.5 + _h * FOLDED_Y * 0.5 + 54.0
		draw_string(_caveat, Vector2(0, y), hint, HORIZONTAL_ALIGNMENT_CENTER, vs.x, 28, Color(LAMP, a * _dim))

# ---------------------------------------------------------------- paper

func _draw_paper() -> void:
	var p := _paper
	var h := _h
	var ear := 28.0
	var shape := PackedVector2Array([Vector2(0, 0), Vector2(W - ear, 0), Vector2(W, ear), Vector2(W, h), Vector2(0, h)])
	# Soft shadow: a few offset layers.
	for i in 5:
		var o := Vector2(4 + i * 2.0, 8 + i * 3.0)
		var sh := PackedVector2Array()
		for v in shape:
			sh.append(v + o)
		p.draw_colored_polygon(sh, Color(NIGHT, 0.16 - i * 0.025))
	p.draw_colored_polygon(shape, PAPER)
	# Warm edge tint, slightly darker toward the edges.
	for i in 6:
		var inset := float(i) * 3.0
		p.draw_rect(Rect2(inset, inset, W - inset * 2.0, h - inset * 2.0), Color(AMBER, 0.05 - i * 0.008), false, 3.0)
	# Ruled lines and margin.
	var y := BODY_BASE + 8.0
	while y < h - 70.0:
		p.draw_line(Vector2(22, y), Vector2(W - 22, y), Color(PLUM, 0.12), 1.0)
		y += LINE_H
	p.draw_line(Vector2(PAD_X - 14, 18), Vector2(PAD_X - 14, h - 18), Color(ROSE, 0.28), 1.5)
	# Fold crease across the middle.
	var cy := h * 0.5
	p.draw_rect(Rect2(0, cy - 12, W, 12), Color(INK, 0.025))
	p.draw_line(Vector2(0, cy), Vector2(W, cy), Color(INK, 0.13), 1.5)
	p.draw_line(Vector2(0, cy + 1.5), Vector2(W, cy + 1.5), Color(1, 1, 1, 0.45), 1.0)
	# Dog-eared corner.
	p.draw_colored_polygon(PackedVector2Array([Vector2(W - ear, 0), Vector2(W - ear, ear), Vector2(W, ear)]), PAPER.darkened(0.1))
	p.draw_line(Vector2(W - ear, 0), Vector2(W, ear), Color(INK, 0.15), 1.0)
	if _state in ["sealed", "cracking"] or _crack < 0.5:
		return
	var reveal := clampf((_crack - 0.5) * 3.0, 0.0, 1.0)
	# Title.
	p.draw_string(_caveat, Vector2(PAD_X, TITLE_BASE), _title, HORIZONTAL_ALIGNMENT_LEFT, W - PAD_X * 2.0, TITLE_SIZE, Color(ROSE, reveal))
	var tw := _caveat.get_string_size(_title, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE).x
	p.draw_line(Vector2(PAD_X, TITLE_BASE + 6), Vector2(PAD_X + minf(tw, W - PAD_X * 2.0), TITLE_BASE + 6), Color(ROSE, 0.35 * reveal), 1.5)
	# Body, written so far.
	var left := int(_shown)
	var nib := Vector2(PAD_X, BODY_BASE)
	for i in _lines.size():
		var line: String = _lines[i]
		var base := BODY_BASE + i * LINE_H
		var n := mini(left, line.length())
		if n > 0:
			var part := line.substr(0, n)
			p.draw_string(_caveat, Vector2(PAD_X, base), part, HORIZONTAL_ALIGNMENT_LEFT, -1, BODY_SIZE, Color(INK, reveal))
			nib = Vector2(PAD_X + _caveat.get_string_size(part, HORIZONTAL_ALIGNMENT_LEFT, -1, BODY_SIZE).x, base)
		left -= line.length()
		if left < 0:
			break
	if _state == "writing" and not _reduced:
		_draw_nib(p, nib + Vector2(6, -3 + sin(_t * 18.0) * 1.5))

func _draw_nib(p: Control, at: Vector2) -> void:
	p.draw_set_transform(at, 0.55, Vector2.ONE)
	var body := PackedVector2Array([Vector2(0, 0), Vector2(-5, -11), Vector2(-4.5, -22), Vector2(4.5, -22), Vector2(5, -11)])
	p.draw_colored_polygon(body, Color("#4a3a4e"))
	p.draw_polyline(PackedVector2Array([body[0], body[1], body[2], body[3], body[4], body[0]]), Color(GOLD, 0.8), 1.0, true)
	p.draw_line(Vector2(0, -1), Vector2(0, -11), Color(GOLD, 0.9), 1.0)
	p.draw_circle(Vector2(0, -12.5), 1.6, GOLD)
	p.draw_rect(Rect2(-5.5, -40, 11, 18), Color(PLUM))
	p.draw_rect(Rect2(-5.5, -24, 11, 3), Color(GOLD))
	p.draw_circle(Vector2(0, 0), 1.6, INK)
	p.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# ---------------------------------------------------------------- seal

func _half(points_fn: Callable, a0: float, a1: float, steps: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in steps + 1:
		out.append(points_fn.call(lerpf(a0, a1, float(i) / steps)))
	return out

func _blob(a: float) -> Vector2:
	var r := 38.0 + 2.6 * sin(a * 5.0 + 0.7) + 1.6 * sin(a * 9.0 + 2.1) + 1.0 * sin(a * 13.0)
	return Vector2(cos(a), sin(a)) * r

func _heart(t: float) -> Vector2:
	var x := 16.0 * pow(sin(t), 3)
	var y := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
	return Vector2(x, y + 1.5) * 1.15

func _draw_seal() -> void:
	var c := _seal.size * 0.5
	var pulse := 1.0
	if _state == "sealed" and not _reduced:
		pulse = 1.0 + 0.03 * sin(_t * 3.0)
	var wax := _accent.darkened(0.12)
	var deep := _accent.darkened(0.42)
	var light := _accent.lightened(0.25)
	# Right half: angles -90..90 deg; left half: 90..270 deg. Heart: t 0..PI right, PI..2PI left.
	for side: float in [1.0, -1.0]:
		var k := _crack
		var off := Vector2(side * 46.0 * k, 34.0 * k * k)
		var rot := side * 0.6 * k
		var alpha := 1.0 - clampf((k - 0.45) / 0.55, 0.0, 1.0)
		if alpha <= 0.0:
			continue
		_seal.draw_set_transform(c + off, rot, Vector2(pulse, pulse))
		var blob := _half(_blob, -PI / 2 if side > 0 else PI / 2, PI / 2 if side > 0 else PI * 1.5, 24)
		# jagged crack edge along the centre line
		var crack := PackedVector2Array([Vector2(2, 20), Vector2(-2.5, 5), Vector2(2, -9), Vector2(-1.5, -22)])
		if side < 0:
			crack.reverse()
		var poly := PackedVector2Array()
		poly.append_array(blob)
		poly.append_array(crack)
		var shadow := PackedVector2Array()
		for v in poly:
			shadow.append(v + Vector2(2, 4))
		_seal.draw_colored_polygon(shadow, Color(NIGHT, 0.35 * alpha))
		_seal.draw_colored_polygon(poly, Color(wax, alpha))
		# Rim highlight and inner ring.
		_seal.draw_arc(Vector2.ZERO, 29.0, -PI / 2 if side > 0 else PI / 2, PI / 2 if side > 0 else PI * 1.5, 20, Color(deep, 0.55 * alpha), 2.0, true)
		_seal.draw_arc(Vector2(-1, -1), 35.0, PI * 1.1 if side < 0 else -PI * 0.5, PI * 1.45 if side < 0 else -PI * 0.38, 12, Color(light, 0.6 * alpha), 2.0, true)
		# Embossed heart half.
		var hh := PackedVector2Array([_heart(0.0) if side > 0 else _heart(PI)])
		hh.append_array(_half(_heart, 0.3 if side > 0 else PI + 0.12, PI - 0.12 if side > 0 else TAU - 0.3, 22))
		hh.append(_heart(PI) if side > 0 else _heart(0.0))
		var hs := PackedVector2Array()
		for v in hh:
			hs.append(v + Vector2(1, 1.5))
		_seal.draw_colored_polygon(hs, Color(light, 0.45 * alpha))
		_seal.draw_colored_polygon(hh, Color(deep, alpha))
	_seal.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
