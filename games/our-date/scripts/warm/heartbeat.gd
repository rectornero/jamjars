extends Control
## Hand-drawn beating heart (lub-dub). Emits `beat` on every heartbeat (once per lub-dub).

signal beat

const ROSE := Color("#e46b8a")
const BLUSH := Color("#ff8fa3")
const PAPER := Color("#f5e9d4")
const INK := Color("#2b1d2e")
const LAMP := Color("#ffd9a0")
const HEART_PX := 56.0

var _reduced := false
var _level := 0.3
var _t := 0.0
var _next_beat := 0.4
var _lub := -10.0
var _dub := -10.0
var _amp := 0.08
var _thumps := 0
var _rings: Array = []  # {age, max, strength}
var _boil_seed := 0
var _boil_t := 0.0
var _soft: GradientTexture2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if custom_minimum_size == Vector2.ZERO:
		custom_minimum_size = Vector2(96, 96)
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	_soft = GradientTexture2D.new()
	_soft.gradient = g
	_soft.fill = GradientTexture2D.FILL_RADIAL
	_soft.fill_from = Vector2(0.5, 0.5)
	_soft.fill_to = Vector2(1.0, 0.5)


func setup(reduced: bool) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reduced = reduced
	queue_redraw()


func set_level(level: float) -> void:
	_level = clampf(level, 0.0, 1.0)


func thump(n: int) -> void:
	_thumps = maxi(n, 1)
	_next_beat = _t  # start right away
	for i in 3:
		_rings.append({"age": -0.12 * i, "max": 1.1, "strength": 1.0})


func _period() -> float:
	return 60.0 / lerpf(62.0, 118.0, _level)


func _process(delta: float) -> void:
	_t += delta
	if _t >= _next_beat:
		var big := _thumps > 0
		var period := 0.5 if big else _period()
		_lub = _t
		_dub = _t + clampf(period * 0.3, 0.13, 0.24)
		_amp = (0.22 if big else lerpf(0.05, 0.13, _level))
		if not _reduced and (big or _level > 0.6):
			_rings.append({"age": 0.0, "max": 0.9, "strength": (1.0 if big else (_level - 0.6) / 0.4)})
		if big:
			_thumps -= 1
		_next_beat = _t + period
		beat.emit()
	for i in range(_rings.size() - 1, -1, -1):
		_rings[i].age += delta
		if _rings[i].age >= _rings[i].max:
			_rings.remove_at(i)
	if not _reduced:
		_boil_t += delta
		if _boil_t > 0.13:
			_boil_t = 0.0
			_boil_seed = (_boil_seed + 1) % 3
	queue_redraw()


func _pulse(x: float) -> float:
	if x < 0.0:
		return 0.0
	if x < 0.06:
		return x / 0.06
	return exp(-(x - 0.06) * 11.0)


func _draw() -> void:
	var c := size * 0.5
	var p := _pulse(_t - _lub) + 0.65 * _pulse(_t - _dub)
	var s := 1.0 if _reduced else 1.0 + _amp * p
	var r := HEART_PX * 0.5
	# rings
	for ring in _rings:
		var age: float = ring.age
		if age < 0.0:
			continue
		var k: float = age / ring.max
		var col := ROSE
		col.a = (1.0 - k) * 0.55 * ring.strength
		draw_arc(c + Vector2(0, 2), r * (1.0 + k * 1.1), 0, TAU, 48, col, 3.0 * (1.0 - k) + 1.0, true)
	# soft glow behind
	var glow := BLUSH
	glow.a = 0.18 + 0.25 * _level + (0.0 if _reduced else 0.2 * p)
	if _soft:
		var gr := r * (1.5 + 0.3 * _level)
		draw_texture_rect(_soft, Rect2(c - Vector2(gr, gr), Vector2(gr, gr) * 2.0), false, glow)
	var pts := _heart_points(c, r * s * 0.95)
	var fill := ROSE.lerp(BLUSH, 0.25 * p if not _reduced else 0.1 + 0.15 * sin(_t * TAU / _period()))
	draw_colored_polygon(pts, fill)
	# inner warm shade near the bottom
	var shade := ROSE.darkened(0.18)
	shade.a = 0.5
	draw_colored_polygon(_heart_points(c + Vector2(r * 0.08 * s, r * 0.18 * s), r * s * 0.55, 1), shade)
	# wobbly ink outline
	var outline := pts.duplicate()
	outline.append(pts[0])
	draw_polyline(outline, INK, 2.4, true)
	# paper highlight on the upper left lobe
	var hl := PackedVector2Array()
	for i in 7:
		var a := lerpf(PI * 1.05, PI * 1.55, i / 6.0)
		hl.append(c + Vector2(-r * 0.42, -r * 0.36) * s + Vector2(cos(a), sin(a)) * r * 0.3 * s)
	draw_polyline(hl, PAPER, 3.0, true)
	draw_circle(c + Vector2(-r * 0.2, -r * 0.62) * s, 2.0 * s, PAPER)


func _heart_points(c: Vector2, r: float, seed_off: int = 0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var n := 40
	for i in n:
		var t := TAU * i / float(n)
		var x := 16.0 * pow(sin(t), 3)
		var y := 13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t)
		var v := Vector2(x, -y - 2.0) / 17.0
		var w := sin(i * 2.7 + (_boil_seed + seed_off) * 1.9) * 0.022 + sin(i * 5.3 + _boil_seed * 3.1) * 0.012
		pts.append(c + v * r * (1.0 + w))
	return pts
