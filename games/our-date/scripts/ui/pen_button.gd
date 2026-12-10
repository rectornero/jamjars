extends Control
## A small option written on the letter paper in soft pink pen (Nero 10 Dec 10:30): a hand-drawn
## doodle and a handwritten word. Hover wobbles the ink a little; "on" draws a scribbled underline.
## icon: "hide" (a closed eye), "auto" (a looping arrow), "log" (a little scroll), "skip" (two chevrons),
## "close" (a cross).

signal pressed

const PINK := Color("#e0789a")
const PINK_DARK := Color("#c25478")

var icon := "hide"
var word := "hide"
var font: Font
var font_size := 22
var on := false:
	set(v):
		on = v
		queue_redraw()
var _hover := false
var _tex: Texture2D   # the art desk's painted doodle (assets/ui/pen_<icon>.png); the code-drawn one is the fallback
var _t := 0.0


func setup(p_icon: String, p_word: String, p_font: Font, p_size := 22) -> void:
	icon = p_icon
	word = p_word
	var tp := "res://assets/ui/pen_%s.png" % icon
	_tex = load(tp) if ResourceLoader.exists(tp) else null
	font = p_font
	font_size = p_size
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var w := 26.0 + font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x + 6.0
	custom_minimum_size = Vector2(w, 34)   # a comfortable tap target on a phone
	size = custom_minimum_size
	mouse_entered.connect(func(): _hover = true; queue_redraw())
	mouse_exited.connect(func(): _hover = false; queue_redraw())
	tooltip_text = ""


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		accept_event()
		pressed.emit()
	elif e is InputEventScreenTouch and e.pressed:
		accept_event()


func _process(dt: float) -> void:
	if _hover:
		_t += dt
		queue_redraw()


## A pen line: slightly wobbly, drawn twice a hair apart like real ink.
func _pen(a: Vector2, b: Vector2, col: Color, w := 1.8) -> void:
	var wob := sin(_t * 9.0) * 0.6 if _hover else 0.0
	draw_line(a, b + Vector2(0, wob), col, w, true)
	draw_line(a + Vector2(0.4, 0.5), b + Vector2(0.4, 0.5 + wob), Color(col, 0.35), w, true)


func _draw() -> void:
	var col := PINK_DARK if (_hover or on) else PINK
	var c := Vector2(11, 17)
	if _tex:
		var wob := sin(_t * 9.0) * 0.8 if _hover else 0.0
		draw_texture_rect(_tex, Rect2(-3, 3 + wob, 28, 28), false, Color(0.82, 0.72, 0.8) if (_hover or on) else Color.WHITE)
	match "" if _tex else icon:
		"hide":   # a closed eye: a soft downward lid line with three lashes
			var pts := PackedVector2Array()
			for i in 9:
				var x := -8.0 + i * 2.0
				pts.append(c + Vector2(x, -3.0 + 0.07 * (64.0 - x * x)))
			draw_polyline(pts, col, 1.8, true)
			for k in [-5.0, 0.0, 5.0]:
				var base := c + Vector2(k, -3.0 + 0.07 * (64.0 - k * k))
				_pen(base, base + Vector2(k * 0.35, 4.0), col, 1.4)
		"auto":   # a looping arrow
			draw_arc(c, 6.5, deg_to_rad(-60), deg_to_rad(250), 24, col, 1.6, true)
			var tip := c + Vector2(7.0, 0).rotated(deg_to_rad(-60))
			_pen(tip, tip + Vector2(-5, -1), col)
			_pen(tip, tip + Vector2(0, 5), col)
		"log":   # a little scroll with lines
			_pen(c + Vector2(-7, -8), c + Vector2(6, -8), col)
			_pen(c + Vector2(-7, -8), c + Vector2(-7, 7), col)
			_pen(c + Vector2(6, -8), c + Vector2(6, 7), col)
			_pen(c + Vector2(-7, 7), c + Vector2(6, 7), col)
			for k in 3:
				_pen(c + Vector2(-4, -4 + k * 4), c + Vector2(3, -4 + k * 4), Color(col, 0.8), 1.2)
		"skip":   # two chevrons
			for k in [-5.0, 2.0]:
				_pen(c + Vector2(k, -6), c + Vector2(k + 5, 0), col)
				_pen(c + Vector2(k + 5, 0), c + Vector2(k, 6), col)
		"close":
			_pen(c + Vector2(-6, -6), c + Vector2(6, 6), col, 2.0)
			_pen(c + Vector2(6, -6), c + Vector2(-6, 6), col, 2.0)
	if font:
		draw_string(font, Vector2(26, 23), word, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, col)
	if on:   # a scribbled underline while the option is on
		var w := size.x - 26.0
		var pts := PackedVector2Array()
		for i in 12:
			pts.append(Vector2(26 + w * i / 11.0, 29.0 + (1.2 if i % 2 == 0 else -0.6)))
		draw_polyline(pts, col, 1.6, true)
