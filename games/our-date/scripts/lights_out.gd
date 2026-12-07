extends Control
## "Lights Out on the Contrary": Our Date's own off-screen device for an intimate night.
## The camera leaves the cabin: the ship from outside, one porthole glowing rose, the stars joining into a heart
## constellation, little star-hearts drifting out, the Pigeon politely looking away, then the Ship's Log stamp.
## Nothing of the night itself is shown. Click or Space hurries it; reduced motion drops the bob and particles.

signal finished

var reduced := false
var who := ""
var font_title: Font
var font_body: Font
var font_hand: Font

var t := 0.0
var _done := false
var _stars: Array = []
var _heart: Array = []
var _sparks: Array = []
var _ship: Texture2D = preload("res://assets/art/ship.png")
var _rng := RandomNumberGenerator.new()

const DUR := 9.0
const PORT := Vector2(0.62, 0.42)   # porthole position on the ship texture (fraction)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_rng.seed = 2026
	for i in 180:
		_stars.append([Vector2(_rng.randf() * 1280, _rng.randf() * 720), _rng.randf_range(0.6, 2.0), _rng.randf() * TAU])
	# Heart constellation: points on the classic heart curve, placed in the upper sky.
	var n := 16
	for i in n:
		var a := TAU * i / n
		var x := 16.0 * pow(sin(a), 3)
		var y := -(13.0 * cos(a) - 5.0 * cos(2 * a) - 2.0 * cos(3 * a) - cos(4 * a))
		_heart.append(Vector2(640 + x * 9.0, 190 + y * 9.0))
	if reduced:
		t = 5.2


func _process(delta: float) -> void:
	t += delta
	if not reduced and t > 2.0 and t < 7.0 and _rng.randf() < delta * 7.0:
		var p := _port_pos()
		_sparks.append({"p": p, "v": Vector2(_rng.randf_range(-18, 18), _rng.randf_range(-55, -35)), "life": 0.0, "s": _rng.randf_range(5, 9)})
	for s in _sparks:
		s.life += delta
		s.p += s.v * delta
	_sparks = _sparks.filter(func(s): return s.life < 2.6)
	if t >= DUR and not _done:
		_finish()
	queue_redraw()


func _gui_input(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.pressed) or (e is InputEventKey and e.pressed and not e.echo):
		accept_event()
		if t < 5.2:
			t = 5.2
		elif not _done:
			_finish()


func _unhandled_key_input(e: InputEvent) -> void:
	if e.pressed and not e.echo:
		_gui_input(e)


func _finish() -> void:
	if _done:
		return
	_done = true
	finished.emit()
	queue_free()


func _ship_rect() -> Rect2:
	var w := 640.0
	var h := w * _ship.get_height() / _ship.get_width()
	var bob := 0.0 if reduced else sin(t * 1.6) * 6.0
	return Rect2(Vector2(640 - w / 2, 430 - h / 2 + bob), Vector2(w, h))


func _port_pos() -> Vector2:
	var r := _ship_rect()
	return r.position + r.size * PORT


func _draw_heart(c: Vector2, s: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		pts.append(c + Vector2(16.0 * pow(sin(a), 3), -(13.0 * cos(a) - 5.0 * cos(2 * a) - 2.0 * cos(3 * a) - cos(4 * a))) * s / 16.0)
	draw_colored_polygon(pts, col)


func _draw() -> void:
	var fade_in: float = clamp(t / 0.8, 0.0, 1.0)
	draw_rect(Rect2(0, 0, 1280, 720), Color("#0c0816"))
	# sky glow
	for i in 6:
		draw_circle(Vector2(640, 760), 700 - i * 90, Color(0.35, 0.18, 0.45, 0.05))
	for s in _stars:
		var tw := 0.6 + 0.4 * sin(t * 2.0 + s[2])
		draw_circle(s[0], s[1], Color(1, 0.95, 0.9, 0.7 * tw * fade_in))
	# the ship, rocking gently at anchor
	var r := _ship_rect()
	draw_set_transform(r.get_center(), 0.0 if reduced else sin(t * 1.2) * 0.012, Vector2.ONE)
	draw_texture_rect(_ship, Rect2(-r.size / 2, r.size), false, Color(0.75, 0.72, 0.9, fade_in))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# one porthole goes rose
	var pp := _port_pos()
	var glow: float = clamp((t - 1.0) / 1.0, 0.0, 1.0) * (0.85 + 0.15 * sin(t * 3.0))
	for i in 5:
		draw_circle(pp, 26 - i * 4, Color(1.0, 0.55, 0.7, 0.12 * glow))
	draw_circle(pp, 7, Color(1.0, 0.78, 0.85, glow))
	# the constellation joins into a heart
	var k: float = clamp((t - 2.0) / 2.6, 0.0, 1.0) * _heart.size()
	for i in _heart.size():
		var a: Vector2 = _heart[i]
		var lit := i < k
		draw_circle(a, 3.0 if lit else 1.6, Color(1, 0.85, 0.9, 0.95 if lit else 0.5))
		if i < floor(k):
			var b: Vector2 = _heart[(i + 1) % _heart.size()]
			var seg: float = clamp(k - i, 0.0, 1.0)
			draw_line(a, a.lerp(b, seg), Color(1, 0.7, 0.82, 0.75), 2.0, true)
	# star-hearts drifting out of the porthole
	for s in _sparks:
		var al: float = 1.0 - s.life / 2.6
		_draw_heart(s.p, s.s, Color(1.0, 0.6, 0.75, al))
	# words
	if font_hand:
		var l1: float = clamp((t - 0.6) / 0.8, 0.0, 1.0)
		draw_string(font_title, Vector2(0, 70), "Lights out on the Contrary.", HORIZONTAL_ALIGNMENT_CENTER, 1280, 34, Color(1, 0.92, 0.85, l1))
		var l2: float = clamp((t - 4.4) / 0.8, 0.0, 1.0)
		draw_string(font_hand, Vector2(0, 652), "Somewhere aft, the Interstellar Pigeon turns, very politely, to face the wall.", HORIZONTAL_ALIGNMENT_CENTER, 1280, 26, Color(1, 0.9, 0.95, l2))
	# the Ship's Log stamp
	var l3: float = clamp((t - 5.6) / 0.5, 0.0, 1.0)
	if l3 > 0.0:
		var sc: float = 1.0 if reduced else lerpf(1.6, 1.0, l3)
		var c := Vector2(640, 360)
		draw_set_transform(c, deg_to_rad(-4.0), Vector2(sc, sc))
		var box := Rect2(-300, -70, 600, 140)
		draw_rect(box, Color(0.96, 0.91, 0.83, 0.95 * l3))
		draw_rect(box, Color(0.89, 0.42, 0.54, l3), false, 4.0)
		draw_string(font_title, Vector2(-300, -24), "SHIP'S LOG · NIGHT WATCH", HORIZONTAL_ALIGNMENT_CENTER, 600, 22, Color(0.89, 0.42, 0.54, l3))
		draw_string(font_body, Vector2(-300, 12), "Cabin lights out at 23:52.", HORIZONTAL_ALIGNMENT_CENTER, 600, 22, Color(0.17, 0.11, 0.18, l3))
		draw_string(font_body, Vector2(-300, 44), "Nothing to report. (Everything to report.)", HORIZONTAL_ALIGNMENT_CENTER, 600, 20, Color(0.17, 0.11, 0.18, l3))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
