extends Control
## "Lights Out on the Contrary": Our Date's own off-screen device for an intimate night.
## The camera leaves the cabin: the ship from outside, one porthole glowing rose with a DO NOT DISTURB sign on it,
## the ship rocking and bouncing at anchor (with a couple of comic "boing" squashes), a per-character gag on the hull
## (Aria's banner flips to CLOSED, Matilda's padlock clicks shut, Wilhelm's tea cups rattle, Martin's bell rings once),
## the stars joining into a heart, the Pigeon politely looking away, a clock spinning 23:52 → 06:15 into dawn,
## then the Ship's Log stamp. Nothing of the night itself is shown.
## Click or Space hurries it (to the stamp, then out); reduced motion drops bounce, rock, spin and particles.

signal finished

var reduced := false
var who := ""
var who_id := ""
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

const DUR := 11.0
const HURRY_TO := 8.4
const REDUCED_FROM := 5.6
const SHIP_W := 720.0
const SHIP_BOTTOM := 628.0
const PORT := Vector2(0.556, 0.584)     # porthole position on the ship texture (fraction)
const BANNER := Vector2(0.683, 0.648)   # the hull banner Aria's gag sits on
const PIGEON := Vector2(0.742, 0.528)   # a spot on the aft rail
const BOINGS := [3.0, 4.4, 5.8]
const GAG_AT := 3.4
const G := 1.35                          # the porthole and its props are drawn a little larger than the hull
const PIGEON_AT := 5.0
const CLOCK_FROM := 6.6
const CLOCK_TO := 8.3
const STAMP_AT := 8.6
const T_START := 23 * 60 + 52
const T_END := 24 * 60 + 6 * 60 + 15
const CLOCK := Vector2(1184, 96)

const C_ROSE := Color(0.89, 0.42, 0.54)
const C_INK := Color(0.17, 0.11, 0.18)
const C_CREAM := Color(0.96, 0.91, 0.83)
const C_BRASS := Color(0.86, 0.66, 0.36)

const LOG_LINES := {
	"aria": "Hall: CLOSED FOR A PRIVATE EVENT. Banners: confused.",
	"matilda": "Cabin door: locked from the inside. Exits counted: none.",
	"wilhelm": "Chamomile: two cups, gone cold. Nobody minded.",
	"martin": "Bell rung: once. Odds: not calculated.",
	"clem": "Galley board: CLOSED. NOTHING TO REPORT. Marks: one.",
	"delia": "Dawn round: at five. Warden: back by six. Notes struck: one.",
	"charlotte": "Spell room lamp: small. Checked: never. Bucket: not needed.",
	"mara": "Gerald: towel on. Minutes still: not counted.",
}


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
		_heart.append(Vector2(640 + x * 9.0, 178 + y * 8.0))
	if reduced:
		t = REDUCED_FROM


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
		if t < HURRY_TO:
			t = HURRY_TO
			_sparks.clear()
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


# ---------------------------------------------------------------- timing helpers

func _ease(a: float, b: float) -> float:
	return smoothstep(a, b, t)


func _env() -> float:
	## How hard the ship is rocking: up from 2.0 s, settling by 7.4 s.
	if reduced:
		return 0.0
	return _ease(2.0, 2.6) * (1.0 - _ease(6.6, 7.4))


func _squash() -> float:
	if reduced:
		return 0.0
	var s := 0.0
	for b in BOINGS:
		var d: float = t - float(b)
		if d > 0.0 and d < 0.9:
			s += sin(d * 26.0) * exp(-d * 6.0) * 0.11
	return s


func _ship_h() -> float:
	return SHIP_W * _ship.get_height() / _ship.get_width()


func _ship_xf() -> Transform2D:
	## The ship's transform, pivoting on its bottom centre (so squashes read as a bounce on its legs).
	var base := Vector2(640, SHIP_BOTTOM)
	if reduced:
		return Transform2D(0.0, Vector2.ONE, 0.0, base)
	var e := _env()
	var bob := sin(t * 1.6) * 6.0
	var hop := -absf(sin(t * PI * 1.3)) * 14.0 * e
	var rot := sin(t * 1.2) * 0.012 + sin(t * 3.1) * 0.035 * e
	var s := _squash()
	return Transform2D(rot, Vector2(1.0 + s * 0.7, 1.0 - s), 0.0, base + Vector2(0, bob + hop))


func _local(frac: Vector2) -> Vector2:
	return Vector2((frac.x - 0.5) * SHIP_W, (frac.y - 1.0) * _ship_h())


func _port_pos() -> Vector2:
	return _ship_xf() * _local(PORT)


func _fh() -> Font:
	return font_hand if font_hand else ThemeDB.fallback_font


func _fb() -> Font:
	return font_body if font_body else ThemeDB.fallback_font


func _ft() -> Font:
	return font_title if font_title else ThemeDB.fallback_font


func _draw_heart(c: Vector2, s: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		pts.append(c + Vector2(16.0 * pow(sin(a), 3), -(13.0 * cos(a) - 5.0 * cos(2 * a) - 2.0 * cos(3 * a) - cos(4 * a))) * s / 16.0)
	draw_colored_polygon(pts, col)


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	var fade_in := clampf(t / 0.8, 0.0, 1.0)
	var dawn := _ease(CLOCK_FROM, CLOCK_TO + 0.4)
	draw_rect(Rect2(0, 0, 1280, 720), Color("#0c0816").lerp(Color("#241330"), dawn))
	# sky glow, going peach at dawn
	for i in 6:
		draw_circle(Vector2(640, 760), 700 - i * 90, Color(0.35, 0.18, 0.45, 0.05).lerp(Color(1.0, 0.58, 0.45, 0.07), dawn))
	for s in _stars:
		var tw := 0.6 + 0.4 * sin(t * 2.0 + float(s[2]))
		draw_circle(s[0], s[1], Color(1, 0.95, 0.9, 0.7 * tw * fade_in * (1.0 - 0.55 * dawn)))
	_draw_constellation()
	_draw_boing_lines()
	# the ship and everything hanging off it share one transform, so the gags bounce with the hull
	var xf := _ship_xf()
	var h := _ship_h()
	draw_set_transform_matrix(xf)
	draw_texture_rect(_ship, Rect2(Vector2(-SHIP_W / 2.0, -h), Vector2(SHIP_W, h)), false, Color(0.75, 0.72, 0.9, fade_in).lerp(Color(0.9, 0.78, 0.82, fade_in), dawn * 0.6))
	var pp := _local(PORT)
	if who_id == "aria":
		_gag_banner(xf)
	# porthole, sign and the small gags share a transform scaled up around the porthole
	var cx := xf * Transform2D(0.0, Vector2(G, G), 0.0, pp * (1.0 - G))
	draw_set_transform_matrix(cx)
	_draw_porthole(pp)
	_draw_gag(cx, pp)
	_draw_sign(cx, pp)
	draw_set_transform_matrix(xf)
	_draw_pigeon(xf)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# star-hearts drifting out of the porthole
	for s in _sparks:
		var al: float = 1.0 - s.life / 2.6
		_draw_heart(s.p, s.s, Color(1.0, 0.6, 0.75, al))
	_draw_clock()
	# words
	var l1 := clampf((t - 0.6) / 0.8, 0.0, 1.0)
	draw_string(_ft(), Vector2(0, 58), "Lights out on the Contrary.", HORIZONTAL_ALIGNMENT_CENTER, 1280, 34, Color(1, 0.92, 0.85, l1))
	var l2 := clampf((t - PIGEON_AT) / 0.8, 0.0, 1.0) * (1.0 - clampf((t - STAMP_AT) / 0.4, 0.0, 0.6))
	draw_string(_fh(), Vector2(0, 690), "Somewhere aft, the Interstellar Pigeon turns, very politely, to face the wall.", HORIZONTAL_ALIGNMENT_CENTER, 1280, 26, Color(1, 0.9, 0.95, l2))
	_draw_stamp()


func _draw_constellation() -> void:
	var k := clampf((t - 2.0) / 2.6, 0.0, 1.0) * _heart.size()
	for i in _heart.size():
		var a: Vector2 = _heart[i]
		var lit := i < k
		draw_circle(a, 3.0 if lit else 1.6, Color(1, 0.85, 0.9, 0.95 if lit else 0.5))
		if i < floor(k):
			var b: Vector2 = _heart[(i + 1) % _heart.size()]
			var seg := clampf(k - i, 0.0, 1.0)
			draw_line(a, a.lerp(b, seg), Color(1, 0.7, 0.82, 0.75), 2.0, true)


func _draw_boing_lines() -> void:
	## Little cartoon motion marks either side of the hull on each boing.
	if reduced:
		return
	for b in BOINGS:
		var d: float = t - float(b)
		if d <= 0.0 or d >= 0.5:
			continue
		var al := 1.0 - d / 0.5
		for side in [-1.0, 1.0]:
			var sd: float = side
			var c := Vector2(640 + sd * (SHIP_W / 2.0 - 40.0), SHIP_BOTTOM - 120)
			for j in 3:
				var r := 26.0 + j * 14.0 + d * 40.0
				var a0 := -0.5 if sd > 0 else PI - 0.5
				draw_arc(c, r, a0, a0 + 1.0, 10, Color(1, 0.85, 0.92, al * 0.8), 2.5, true)


func _draw_porthole(pp: Vector2) -> void:
	var glow := clampf((t - 1.0) / 1.0, 0.0, 1.0) * (0.85 + 0.15 * sin(t * 3.0))
	for i in 6:
		draw_circle(pp, 34.0 - i * 4.0, Color(1.0, 0.55, 0.7, 0.10 * glow))
	draw_circle(pp, 14.0, C_BRASS)
	draw_circle(pp, 11.0, Color(0.18, 0.12, 0.26).lerp(Color(1.0, 0.62, 0.74), glow))
	draw_circle(pp, 6.0, Color(1.0, 0.85, 0.9, glow))
	draw_arc(pp, 8.0, -2.4, -1.4, 6, Color(1, 1, 1, 0.6), 2.0, true)
	for i in 4:
		var a := TAU * i / 4.0 + PI / 4.0
		draw_circle(pp + Vector2(cos(a), sin(a)) * 12.5, 1.2, Color(0.5, 0.36, 0.2))


func _draw_sign(xf: Transform2D, pp: Vector2) -> void:
	## DO NOT DISTURB, hung on a nail by the porthole, swinging with the hull.
	var k := clampf((t - 1.4) / 0.5, 0.0, 1.0)
	if k <= 0.0:
		return
	var pivot := pp + Vector2(-20, 6)
	var sw := 0.0
	if not reduced:
		sw = sin(t * 3.4) * 0.28 * _env() + sin(t * 2.0) * 0.04 + _squash() * 2.0
		pivot.y -= (1.0 - k) * 18.0
	draw_set_transform_matrix(xf * Transform2D(sw, pivot))
	var a := k
	draw_circle(Vector2.ZERO, 2.0, Color(0.5, 0.36, 0.2, a))
	draw_line(Vector2.ZERO, Vector2(-22, 16), Color(0.9, 0.85, 0.8, a), 1.2, true)
	draw_line(Vector2.ZERO, Vector2(22, 16), Color(0.9, 0.85, 0.8, a), 1.2, true)
	var r := Rect2(-34, 16, 68, 36)
	draw_rect(r, Color(C_CREAM, a))
	draw_rect(r, Color(C_ROSE, a), false, 2.0)
	var f := _fb()
	draw_string(f, Vector2(-34, 31), "DO NOT", HORIZONTAL_ALIGNMENT_CENTER, 68, 12, Color(C_INK, a))
	draw_string(f, Vector2(-34, 46), "DISTURB", HORIZONTAL_ALIGNMENT_CENTER, 68, 12, Color(C_ROSE.darkened(0.2), a))
	draw_set_transform_matrix(xf)


func _draw_gag(xf: Transform2D, pp: Vector2) -> void:
	match who_id:
		"matilda":
			_gag_padlock(xf, pp)
		"wilhelm":
			_gag_cups(xf, pp)
		"martin":
			_gag_bell(xf, pp)


func _caption(xf: Transform2D, at: Vector2, text: String, start: float, size := 22) -> void:
	## A little hand-written sound word ("click.", "ding") that rises and fades; static in reduced motion.
	var d := t - start
	var al := 0.0
	var rise := 0.0
	if reduced:
		al = 0.9
	elif d > 0.0 and d < 1.6:
		al = minf(d / 0.12, 1.0) * (1.0 - _ease(start + 1.0, start + 1.6))
		rise = d * 12.0
	if al <= 0.0:
		return
	draw_set_transform_matrix(Transform2D(0.0, xf * at + Vector2(0, -rise)))
	draw_string_outline(_fh(), Vector2(-40, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 80, size, 5, Color(0.1, 0.05, 0.12, al * 0.8))
	draw_string(_fh(), Vector2(-40, 0), text, HORIZONTAL_ALIGNMENT_CENTER, 80, size, Color(1.0, 0.85, 0.9, al))
	draw_set_transform_matrix(xf)


func _gag_banner(xf: Transform2D) -> void:
	## Aria: the Hall banner on the hull flips over to read CLOSED.
	var b := _local(BANNER) + Vector2(0, -4)
	var f := 1.0 if reduced else clampf((t - GAG_AT) / 0.55, 0.0, 1.0)
	var sx := absf(cos(f * PI))
	var back := f > 0.5
	var sway := 0.0 if reduced else sin(t * 2.6) * 0.05 * _env()
	var w := 60.0
	var hgt := 76.0
	draw_line(b + Vector2(-w / 2.0 - 6.0, -hgt / 2.0), b + Vector2(w / 2.0 + 6.0, -hgt / 2.0), C_BRASS, 3.0, true)
	draw_set_transform_matrix(xf * Transform2D(sway, Vector2(maxf(sx, 0.03), 1.0), 0.0, b))
	var pts := PackedVector2Array([Vector2(-w / 2.0, -hgt / 2.0), Vector2(w / 2.0, -hgt / 2.0), Vector2(w / 2.0, hgt / 2.0),
		Vector2(0, hgt / 2.0 - 12.0), Vector2(-w / 2.0, hgt / 2.0)])
	if back:
		draw_colored_polygon(pts, C_CREAM)
		draw_polyline(pts + PackedVector2Array([pts[0]]), C_ROSE, 2.0, true)
		draw_string(_ft(), Vector2(-w / 2.0, -6), "CLOSED", HORIZONTAL_ALIGNMENT_CENTER, w, 13, C_ROSE.darkened(0.15))
		_draw_heart(Vector2(0, 14), 7.0, C_ROSE)
	else:
		draw_colored_polygon(pts, Color(0.42, 0.33, 0.68))
		draw_polyline(pts + PackedVector2Array([pts[0]]), C_BRASS, 2.0, true)
		var star := PackedVector2Array()
		for i in 8:
			var a := TAU * i / 8.0 - PI / 2.0
			star.append(Vector2(cos(a), sin(a)) * (14.0 if i % 2 == 0 else 4.0) + Vector2(0, -4))
		draw_colored_polygon(star, C_BRASS)
	draw_set_transform_matrix(xf)
	_caption(xf, b + Vector2(0, -hgt / 2.0 - 14.0), "flip!", GAG_AT + 0.25, 26)


func _gag_padlock(xf: Transform2D, pp: Vector2) -> void:
	## Matilda: a padlock by the porthole clicks shut.
	var c := pp + Vector2(32, 6)
	var d := t - GAG_AT
	var shut := reduced or d > 0.0
	var lift := 0.0 if shut else 8.0
	if not reduced and d > 0.0 and d < 0.35:
		c += Vector2(sin(d * 90.0) * 2.0 * (1.0 - d / 0.35), 0)
	# shackle
	var sc := c + Vector2(0, -8 - lift)
	draw_arc(sc, 7.0, PI, TAU, 12, Color(0.75, 0.76, 0.8), 3.5, true)
	draw_line(sc + Vector2(-7, 0), sc + Vector2(-7, 6 + (0.0 if shut else 2.0)), Color(0.75, 0.76, 0.8), 3.5)
	draw_line(sc + Vector2(7, 0), sc + Vector2(7, 6 + lift), Color(0.75, 0.76, 0.8), 3.5)
	# body
	var body := Rect2(c + Vector2(-11, -4), Vector2(22, 18))
	draw_rect(body, Color(0.82, 0.62, 0.3))
	draw_rect(body, Color(0.45, 0.3, 0.15), false, 1.5)
	draw_circle(c + Vector2(0, 3), 2.6, Color(0.2, 0.12, 0.1))
	draw_line(c + Vector2(0, 4), c + Vector2(0, 9), Color(0.2, 0.12, 0.1), 2.0)
	_caption(xf, c + Vector2(22, -20), "click.", GAG_AT, 28)


func _gag_cups(xf: Transform2D, pp: Vector2) -> void:
	## Wilhelm: two little tea cups on the sill, rattling with every bounce.
	var k := 1.0 if reduced else clampf((t - 1.8) / 0.4, 0.0, 1.0)
	if k <= 0.0:
		return
	var sill_y := pp.y + 20.0
	draw_line(Vector2(pp.x - 4, sill_y), Vector2(pp.x + 46, sill_y), C_BRASS, 3.0, true)
	var rattle := _env() * 0.6 + absf(_squash()) * 6.0
	for i in 2:
		var cx := pp.x + 10.0 + i * 22.0
		var jit := 0.0
		var hop := 0.0
		if not reduced:
			jit = sin(t * 38.0 + i * 2.1) * 0.22 * rattle
			hop = -absf(sin(t * 21.0 + i)) * 3.0 * rattle
		draw_set_transform_matrix(xf * Transform2D(jit, Vector2(cx, sill_y - 1.5 + hop - (1.0 - k) * 10.0)))
		var col := Color(C_CREAM, k)
		draw_line(Vector2(-9, 0), Vector2(9, 0), col, 2.0)
		draw_colored_polygon(PackedVector2Array([Vector2(-7, -12), Vector2(7, -12), Vector2(5, -1), Vector2(-5, -1)]), col)
		draw_arc(Vector2(7.5, -7), 3.5, -PI / 2.0, PI / 2.0, 8, col, 1.8, true)
		draw_line(Vector2(-6, -10), Vector2(6, -10), Color(C_ROSE, k), 1.5)
		if rattle < 0.15:
			for j in 2:
				var sx := -2.0 + j * 4.0
				var w := sin(t * 3.0 + j + i) * 2.0
				draw_line(Vector2(sx, -15), Vector2(sx + w, -22), Color(1, 1, 1, 0.35 * k), 1.2, true)
	draw_set_transform_matrix(xf)
	for b in BOINGS:
		_caption(xf, pp + Vector2(36, -14), "clink", float(b), 24)
	if reduced:
		_caption(xf, pp + Vector2(36, -14), "clink", 0.0, 24)


func _gag_bell(xf: Transform2D, pp: Vector2) -> void:
	## Martin: a little bell above the porthole rings, once.
	var pivot := pp + Vector2(0, -36)
	draw_line(pivot + Vector2(-16, -6), pivot + Vector2(-16, 4), C_BRASS, 3.0)
	draw_line(pivot + Vector2(-16, -6), pivot + Vector2(0, -6), C_BRASS, 3.0)
	draw_line(pivot + Vector2(0, -6), pivot, C_BRASS, 2.0)
	var d := t - GAG_AT
	var sw := 0.0
	if not reduced and d > 0.0:
		sw = sin(d * 14.0) * 0.6 * exp(-d * 2.4)
	draw_set_transform_matrix(xf * Transform2D(sw, pivot))
	var bell := PackedVector2Array([Vector2(-4, 0), Vector2(4, 0), Vector2(7, 8), Vector2(11, 16), Vector2(-11, 16), Vector2(-7, 8)])
	draw_colored_polygon(bell, Color(0.93, 0.72, 0.32))
	draw_circle(Vector2(0, 1), 5.0, Color(0.93, 0.72, 0.32))
	draw_line(Vector2(-11, 16), Vector2(11, 16), Color(0.6, 0.42, 0.18), 2.0)
	draw_circle(Vector2(sw * -6.0, 18), 2.5, Color(0.6, 0.42, 0.18))
	draw_line(Vector2(-3, 4), Vector2(-6, 13), Color(1, 0.95, 0.8, 0.6), 1.5)
	draw_set_transform_matrix(xf)
	# sound lines
	if not reduced and d > 0.0 and d < 1.0:
		var al := 1.0 - d
		for j in 2:
			var r := 16.0 + j * 7.0 + d * 10.0
			draw_arc(pivot + Vector2(0, 8), r, -0.6, 0.6, 8, Color(1, 0.9, 0.7, al), 2.0, true)
			draw_arc(pivot + Vector2(0, 8), r, PI - 0.6, PI + 0.6, 8, Color(1, 0.9, 0.7, al), 2.0, true)
	_caption(xf, pivot + Vector2(30, -8), "ding!", GAG_AT + 0.05, 30)


func _draw_pigeon(xf: Transform2D) -> void:
	## The Interstellar Pigeon on the aft rail. At its line it turns to face the wall.
	var p := _local(PIGEON)
	var face := 1.0
	if reduced:
		face = -1.0 if t >= PIGEON_AT else 1.0
	else:
		face = lerpf(1.0, -1.0, _ease(PIGEON_AT, PIGEON_AT + 0.35))
	var hopy := 0.0 if reduced else -absf(_squash()) * 30.0
	draw_set_transform_matrix(xf * Transform2D(0.0, Vector2(face if absf(face) > 0.08 else 0.08, 1.0), 0.0, p + Vector2(0, hopy)))
	var body := PackedVector2Array()
	for i in 16:
		var a := TAU * i / 16.0
		body.append(Vector2(cos(a) * 10.0, sin(a) * 7.0 - 8.0))
	draw_colored_polygon(body, Color(0.72, 0.72, 0.84))
	draw_colored_polygon(PackedVector2Array([Vector2(6, -10), Vector2(16, -14), Vector2(14, -6)]), Color(0.6, 0.6, 0.74))
	draw_circle(Vector2(-8, -16), 5.5, Color(0.78, 0.78, 0.9))
	draw_circle(Vector2(-9, -17), 1.3, Color(0.1, 0.08, 0.12))
	draw_colored_polygon(PackedVector2Array([Vector2(-13, -17), Vector2(-17, -15), Vector2(-13, -14)]), Color(0.95, 0.7, 0.4))
	draw_line(Vector2(-2, -1), Vector2(-3, 2), Color(0.95, 0.6, 0.5), 1.5)
	draw_line(Vector2(3, -1), Vector2(4, 2), Color(0.95, 0.6, 0.5), 1.5)
	draw_set_transform_matrix(xf)


func _clock_minutes() -> float:
	var k := 0.0
	if reduced:
		k = 1.0 if t >= (CLOCK_FROM + CLOCK_TO) / 2.0 else 0.0
	else:
		k = _ease(CLOCK_FROM, CLOCK_TO)
	return lerpf(T_START, T_END, k)


func _draw_clock() -> void:
	var a := clampf((t - 1.0) / 0.6, 0.0, 1.0)
	if a <= 0.0:
		return
	var m := _clock_minutes()
	var spin := 0.0 if reduced else _ease(CLOCK_FROM, CLOCK_FROM + 0.3) * (1.0 - _ease(CLOCK_TO - 0.3, CLOCK_TO))
	var r := 44.0
	for i in 4:
		draw_circle(CLOCK, r + 6.0 + i * 6.0, Color(1.0, 0.7, 0.8, 0.05 * a * (0.4 + spin)))
	draw_circle(CLOCK, r + 4.0, Color(C_ROSE, a))
	draw_circle(CLOCK, r, Color(C_CREAM, a))
	for i in 12:
		var ang := TAU * i / 12.0
		var dir := Vector2(sin(ang), -cos(ang))
		draw_line(CLOCK + dir * (r - 7.0), CLOCK + dir * (r - (12.0 if i % 3 == 0 else 3.0)), Color(C_INK, a), 2.0 if i % 3 == 0 else 1.0)
	var mins := fmod(m, 60.0)
	var hours := fmod(m / 60.0, 12.0)
	var ma := TAU * mins / 60.0
	var ha := TAU * hours / 12.0
	# a little motion blur behind the minute hand while it spins
	if spin > 0.0:
		draw_arc(CLOCK, r * 0.55, ma - PI / 2.0 - 1.4, ma - PI / 2.0, 12, Color(C_ROSE, 0.35 * spin * a), r * 0.6, false)
	draw_line(CLOCK, CLOCK + Vector2(sin(ha), -cos(ha)) * r * 0.5, Color(C_INK, a), 4.0, true)
	draw_line(CLOCK, CLOCK + Vector2(sin(ma), -cos(ma)) * r * 0.8, Color(C_ROSE.darkened(0.2), a), 2.5, true)
	draw_circle(CLOCK, 3.5, Color(C_INK, a))
	var mi := int(m) % (24 * 60)
	var txt := "%02d:%02d" % [int(mi / 60.0), mi % 60]
	draw_string(_ft(), CLOCK + Vector2(-60, r + 34), txt, HORIZONTAL_ALIGNMENT_CENTER, 120, 22, Color(1, 0.92, 0.85, a))


func _draw_stamp() -> void:
	var l3 := clampf((t - STAMP_AT) / 0.5, 0.0, 1.0)
	if l3 <= 0.0:
		return
	var sc := 1.0 if reduced else lerpf(1.6, 1.0, l3)
	draw_set_transform(Vector2(640, 360), deg_to_rad(-4.0), Vector2(sc, sc))
	var box := Rect2(-330, -92, 660, 184)
	draw_rect(box, Color(C_CREAM, 0.96 * l3))
	draw_rect(box, Color(C_ROSE, l3), false, 4.0)
	draw_rect(box.grow(-8), Color(C_ROSE, 0.5 * l3), false, 1.5)
	var ink := Color(C_INK, l3)
	draw_string(_ft(), Vector2(-330, -50), "SHIP'S LOG · NIGHT WATCH", HORIZONTAL_ALIGNMENT_CENTER, 660, 22, Color(C_ROSE, l3))
	draw_string(_fb(), Vector2(-330, -12), "Cabin lights out 23:52. Back on at 06:15.", HORIZONTAL_ALIGNMENT_CENTER, 660, 22, ink)
	var extra: String = LOG_LINES.get(who_id, "Weather: warm. Visibility: not required.")
	draw_string(_fb(), Vector2(-330, 22), extra, HORIZONTAL_ALIGNMENT_CENTER, 660, 20, ink)
	draw_string(_fh(), Vector2(-330, 62), "Nothing to report. (Everything to report.)", HORIZONTAL_ALIGNMENT_CENTER, 660, 28, Color(C_ROSE.darkened(0.25), l3))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
