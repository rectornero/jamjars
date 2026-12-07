extends Button
## A button drawn in ink: a wobbly outlined box, a watercolour wash on hover, the caption in Laura's hand.

const I := preload("res://scripts/ink.gd")

var caption := ""
var kind := ""          # "", "primary", "chip", "quiet"
var font: Font
var font_size := 22
var wash := I.BUTTER
var seed_value := 0


func setup(t: String, f: Font, fs: int, k := "") -> void:
	caption = t
	font = f
	font_size = fs
	kind = k
	seed_value = hash(t) % 997
	text = ""
	flat = true
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for st in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		add_theme_stylebox_override(st, StyleBoxEmpty.new())
	match kind:
		"primary": wash = I.BUTTER
		"chip": wash = I.SAGE
		"quiet": wash = I.PAPER_DEEP
		_: wash = I.SKY
	_resize()
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)


func set_caption(t: String) -> void:
	caption = t
	_resize()
	queue_redraw()


func _resize() -> void:
	if font == null:
		return
	var w := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	custom_minimum_size = Vector2(maxf(w + 36, custom_minimum_size.x if kind == "fixed" else 0.0), font_size + 20)


func _draw() -> void:
	var rc := Rect2(Vector2(3, 3), size - Vector2(6, 6))
	var hot := is_hovered() or has_focus()
	var ink := I.ink() if not disabled else I.INK_SOFT
	if kind == "primary" or hot or button_pressed:
		I.wash_rect(self, rc, wash, seed_value, 1.6 if (hot or button_pressed) else 1.0)
	I.rect(self, rc, ink, 2.2 if kind == "primary" else 1.7, seed_value, 5.0 if hot else 3.0)
	if font:
		var ts := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		var at := Vector2((size.x - ts.x) / 2, (size.y + font.get_ascent(font_size) - font.get_descent(font_size)) / 2)
		draw_string(font, at, caption, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ink)
	if disabled:
		var c := I.INK_SOFT
		c.a = 0.5
		I.line(self, Vector2(10, size.y / 2), Vector2(size.x - 10, size.y / 2 - 2), c, 1.4, seed_value + 5)
