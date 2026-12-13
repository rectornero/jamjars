extends Control
## The date text box as a sheet of letter paper (Nero 10 Dec 10:03 picked "A · Letter paper").
## Cream lined paper with a dashed inner edge and a soft shadow, a little tilted; the speaker's
## name sits on a tab in her own colour, in handwriting; narration has no tab and reads in italics.
## The sheet grows upward from a fixed bottom edge so long lines never fall off the screen.
## main.gd keeps using name_lbl / text_lbl exactly like the old PanelContainer box.

const PAPER := Color("#fbf3e4")
const RULE := Color(0.655, 0.722, 0.831, 0.30)
const DASH := Color(0.788, 0.627, 0.863, 0.55)
const INK := Color("#3a2840")
const SHADOW := Color(0.10, 0.06, 0.16, 0.30)
const PAD_X := 34.0
const PAD_TOP := 30.0
const PAD_BOTTOM := 36.0
const TILT_DEG := -0.4
const PenButton := preload("res://scripts/ui/pen_button.gd")
const PAPER_TEX := "res://assets/ui/letter_paper.png"   # painted by the art desk (GPT Images, 10 Dec)


## The painted paper as a nine-patch: the deckled edges keep their size, the plain middle stretches.
static func paper_style(path: String, mx := 60, my := 40) -> StyleBoxTexture:
	if not ResourceLoader.exists(path):
		return null
	var st := StyleBoxTexture.new()
	st.texture = load(path)
	st.texture_margin_left = mx; st.texture_margin_right = mx
	st.texture_margin_top = my; st.texture_margin_bottom = my
	return st

signal option(key: String)
signal ticked(dt: float)

var name_lbl: Label
var text_lbl: RichTextLabel
var hint: Label
var tab: PanelContainer
var tab_box: StyleBoxFlat
var colors := {}             # speaker name -> tab colour
var default_color := Color("#e46b8a")
var busy_fn := Callable()    # true while a line is still typing (the "go on" mark waits for it)
var bottom_y := 700.0
var min_h := 150.0
var line_h := 32.0
var high_contrast := false
var reduced := false
var _last_name := "\u0000"
var _t := 0.0
var _last_ch := -1.0
var options_row: HBoxContainer
var _painted: StyleBoxTexture
var _tape: StyleBoxTexture
var pens := {}
var remembered := ""          # Q4: "Clem remembered", pink pen in the top corner while a line uses your answer
var _f_hand: Font = null


func setup(x: float, width: float, bottom: float, f_body: Font, f_hand: Font, body_size: int, name_size: int, hint_text: String) -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	_f_hand = f_hand
	bottom_y = bottom
	position = Vector2(x, bottom - min_h)
	size = Vector2(width, min_h)
	custom_minimum_size = Vector2(width, min_h)
	text_lbl = RichTextLabel.new()
	text_lbl.bbcode_enabled = true
	text_lbl.fit_content = true
	text_lbl.scroll_active = false
	text_lbl.position = Vector2(PAD_X, PAD_TOP)
	text_lbl.size = Vector2(width - PAD_X * 2.0, 10)
	text_lbl.custom_minimum_size = Vector2(width - PAD_X * 2.0, 0)
	text_lbl.add_theme_font_override("normal_font", f_body)
	text_lbl.add_theme_font_override("italics_font", f_body)
	text_lbl.add_theme_font_size_override("normal_font_size", body_size)
	text_lbl.add_theme_font_size_override("italics_font_size", body_size - 1)
	text_lbl.add_theme_constant_override("line_separation", 4)
	text_lbl.add_theme_color_override("default_color", INK)
	text_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(text_lbl)
	line_h = f_body.get_height(body_size) + 4.0
	text_lbl.resized.connect(_fit)
	hint = Label.new()
	hint.text = hint_text + "  ♥"
	var hp := "res://assets/ui/pen_heart.png"
	if ResourceLoader.exists(hp):   # the painted pink-pen heart instead of the heart glyph
		hint.text = hint_text + "      "
		var hr := TextureRect.new()
		hr.texture = load(hp)
		hr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		hr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hr.size = Vector2(22, 22)
		hr.position = Vector2(276, 3)
		hr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hint.add_child(hr)
	hint.add_theme_font_override("font", f_hand)
	hint.add_theme_font_size_override("font_size", 20)
	hint.add_theme_color_override("font_color", Color(INK, 0.55))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hint)
	tab = PanelContainer.new()
	tab_box = StyleBoxFlat.new()
	tab_box.bg_color = default_color
	tab_box.corner_radius_top_left = 5
	tab_box.corner_radius_top_right = 5
	tab_box.corner_radius_bottom_right = 5
	tab_box.content_margin_left = 22; tab_box.content_margin_right = 22
	tab_box.content_margin_top = 0; tab_box.content_margin_bottom = 2
	tab_box.shadow_color = Color(0, 0, 0, 0.25)
	tab_box.shadow_size = 5
	tab_box.shadow_offset = Vector2(0, 3)
	var tape := "res://assets/ui/name_tab.png"
	if ResourceLoader.exists(tape):   # the art desk's washi tape, tinted to the speaker's colour
		_tape = StyleBoxTexture.new()
		_tape.texture = load(tape)
		_tape.texture_margin_left = 12; _tape.texture_margin_right = 34
		_tape.texture_margin_top = 12; _tape.texture_margin_bottom = 12
		_tape.content_margin_left = 22; _tape.content_margin_right = 30
		_tape.content_margin_top = 2; _tape.content_margin_bottom = 4
		tab.add_theme_stylebox_override("panel", _tape)
	else:
		tab.add_theme_stylebox_override("panel", tab_box)
	tab.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tab.position = Vector2(24, -26)
	add_child(tab)
	name_lbl = Label.new()
	name_lbl.add_theme_font_override("font", f_hand)
	name_lbl.add_theme_font_size_override("font_size", name_size)
	name_lbl.add_theme_color_override("font_color", Color.WHITE)
	name_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.18))
	name_lbl.add_theme_constant_override("shadow_offset_y", 1)
	name_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tab.add_child(name_lbl)
	rotation = deg_to_rad(TILT_DEG)
	_fit()


## The pink-pen options along the bottom of the sheet (Nero 10 Dec 10:30: "a hide option in soft
## interface drawn pink pen, and other options too").
func add_options(keys: Array, f_hand: Font) -> void:
	options_row = HBoxContainer.new()
	options_row.add_theme_constant_override("separation", 18)
	options_row.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(options_row)
	for k in keys:
		var b: Control = PenButton.new()
		b.setup(k, k, f_hand, 24)
		b.pressed.connect(func(): option.emit(k))
		options_row.add_child(b)
		pens[k] = b
	_fit()


## Slide the sheet up into place the first time it shows.
func enter() -> void:
	if reduced:
		return
	var y := position.y
	modulate = Color(1, 1, 1, 0)
	position.y = y + 18.0
	var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "modulate", Color.WHITE, 0.28)
	tw.tween_property(self, "position:y", y, 0.34)


func _fit() -> void:
	if text_lbl == null:
		return
	var th := maxf(text_lbl.get_content_height(), line_h)
	var h := maxf(min_h, PAD_TOP + th + PAD_BOTTOM + 12.0)
	size = Vector2(size.x, h)
	custom_minimum_size = size
	position.y = bottom_y - h
	pivot_offset = size * 0.5
	hint.position = Vector2(size.x - PAD_X - 300.0, h - 34.0)
	hint.size = Vector2(300.0, 26.0)
	if options_row:
		options_row.position = Vector2(PAD_X - 8.0, h - 42.0)
	queue_redraw()


func _process(dt: float) -> void:
	_t += dt
	ticked.emit(dt)
	if name_lbl and name_lbl.text != _last_name:
		_last_name = name_lbl.text
		_name_changed()
	if hint:
		var typing: bool = busy_fn.is_valid() and bool(busy_fn.call())
		var a := 0.0 if typing else 0.40 + 0.25 * (0.5 + 0.5 * sin(_t * 3.2))
		hint.modulate = Color(1, 1, 1, a)
	if text_lbl and text_lbl.get_content_height() != _last_ch:   # typing adds lines: grow upward
		_last_ch = text_lbl.get_content_height()
		_fit()


func _name_changed() -> void:
	var n := name_lbl.text
	tab.visible = n != ""
	if n == "":
		return
	tab_box.bg_color = Color(colors.get(n, default_color))
	if high_contrast:
		tab_box.bg_color = tab_box.bg_color.darkened(0.35)
	if _tape:
		_tape.modulate_color = tab_box.bg_color.lightened(0.08)
	queue_redraw()
	if not reduced:   # the tab hops a little when someone else speaks
		tab.pivot_offset = Vector2(0, tab.size.y)
		tab.scale = Vector2(0.92, 0.92)
		create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(tab, "scale", Vector2.ONE, 0.22)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)
	if _painted == null and not high_contrast:   # kept on the node: a style made fresh in _draw would free its texture before the frame is drawn
		_painted = paper_style(PAPER_TEX)
	var painted: StyleBoxTexture = null if high_contrast else _painted
	var sb := StyleBoxFlat.new()
	sb.bg_color = PAPER if not high_contrast else Color("#fffaf0")
	sb.set_corner_radius_all(6)
	sb.shadow_color = SHADOW
	sb.shadow_size = 26
	sb.shadow_offset = Vector2(0, 14)
	sb.border_color = Color("#eadcc4")
	sb.set_border_width_all(1)
	sb.anti_aliasing = true
	if high_contrast:
		sb.border_color = INK
		sb.set_border_width_all(3)
	if painted:   # shadow only from the flat box (a little inset so it hides under the deckle), then the paper
		sb.bg_color = Color(PAPER, 0.0)
		sb.border_color = Color(0, 0, 0, 0)
		draw_style_box(sb, r.grow(-6))
		draw_style_box(painted, r)
	else:
		draw_style_box(sb, r)
	# ruled lines under each line of text, then two more to the bottom of the sheet
	var y := PAD_TOP + line_h - 3.0
	while y < size.y - 12.0:
		draw_line(Vector2(26, y), Vector2(size.x - 26, y), RULE, 1.0)
		y += line_h
	_draw_remembered()
	# dashed inner edge (only on the code-drawn paper; the painted one has its own deckled edge)
	if painted:
		_draw_fold()
		return
	var i := Rect2(Vector2(7, 7), size - Vector2(14, 14))
	var pts := [i.position, Vector2(i.end.x, i.position.y), i.end, Vector2(i.position.x, i.end.y), i.position]
	for k in 4:
		draw_dashed_line(pts[k], pts[k + 1], DASH, 1.0, 5.0)
	_draw_fold()


## Q4: a pink-pen note in the top right corner when what she says comes from your answers (guest card or a
## question she asked you). Plain words, a small heart, a pen underline; nothing moves.
func set_remembered(who: String) -> void:
	var t := ("%s remembered" % who) if who != "" else ""
	if t != remembered:
		remembered = t
		queue_redraw()


func _draw_remembered() -> void:
	if remembered == "" or _f_hand == null:
		return
	var fs := 22
	var w := _f_hand.get_string_size(remembered, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var pen := Color("#d0587a") if not high_contrast else Color("#8a1f45")
	var at := Vector2(size.x - w - 46.0, 26.0)
	draw_set_transform(at, -0.05, Vector2.ONE)
	draw_string(_f_hand, Vector2(0, 0), "♥", HORIZONTAL_ALIGNMENT_LEFT, -1, fs - 4, pen)
	draw_string(_f_hand, Vector2(18, 0), remembered, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, pen)
	draw_line(Vector2(16, 5), Vector2(20 + w, 3), Color(pen, 0.8), 1.6, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_fold() -> void:   # the little fold under the name tab (the washi tape needs none)
	if tab and tab.visible and _tape == null:
		var tb := tab.position.y + tab.size.y
		draw_colored_polygon(PackedVector2Array([Vector2(24, tb), Vector2(34, tb), Vector2(24, tb + 8)]), tab_box.bg_color.darkened(0.3))
