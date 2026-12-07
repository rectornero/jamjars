extends Control
## Two hearts falling into step. The left heart is the player's (rose, quick and nervous),
## the right one is theirs (slow). Over `start(seconds)` they drift together, their tempos
## and phases converge, and from then on they share one calm beat.
## Code-drawn only, no text. Drawing style follows heartbeat.gd.
##
## Emits `beat("you" | "them" | "both")` on every heartbeat and `in_step` once, on the
## first shared beat.

signal beat(which: String)
signal in_step

const NIGHT := Color("#22152f")
const PLUM := Color("#3a2450")
const PAPER := Color("#f5e9d4")
const ROSE := Color("#e46b8a")
const GOLD := Color("#e8b45a")
const LAMP := Color("#ffd9a0")
const BLUSH := Color("#ff8fa3")

const DEFAULT_SIZE := Vector2(360, 200)
const HEART_PX := 84.0
const APART := 150.0  # px between the two centres at the start
const TOGETHER := 53.0  # px between the centres once close: they overlap by about a third
const BPM_YOU := 96.0
const BPM_THEM := 66.0
const BPM_SHARED := 72.0
const BPM_REDUCED := 60.0

var _their := Color("#ff8fa3")
var _reduced := false
var _running := false
var _locked := false  # the two hearts share one phase
var _in_step := false  # the first shared beat has happened
var _seconds := 7.0
var _t := 0.0
var _k := 0.0  # 0..1 progress of the drift
var _warmth := 0.0  # 0..1, eases in once in step
var _phase: Array[float] = [0.55, 0.05]
var _freq: Array[float] = [BPM_YOU / 60.0, BPM_THEM / 60.0]
var _lub: Array[float] = [-10.0, -10.0]
var _dub: Array[float] = [-10.0, -10.0]
var _amp: Array[float] = [0.14, 0.07]
var _shared_beats := 0
var _rings: Array = []  # {age, max, who}  who: 0 you, 1 them, 2 both, 3 both (soft echo)
var _motes: Array = []  # tiny floating hearts {age, max, x, sway, size, rise, col}
var _boil_seed := 0
var _boil_t := 0.0
var _soft: GradientTexture2D


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = DEFAULT_SIZE
	size = DEFAULT_SIZE


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	_soft = GradientTexture2D.new()
	_soft.gradient = g
	_soft.fill = GradientTexture2D.FILL_RADIAL
	_soft.fill_from = Vector2(0.5, 0.5)
	_soft.fill_to = Vector2(1.0, 0.5)


## Left heart = the player's (rose), right heart = theirs (`their_color`).
func setup(their_color: Color, reduced: bool) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_their = their_color
	_their.a = 1.0
	_reduced = reduced
	if _reduced and not _running:
		_k = 1.0
	queue_redraw()


## Begin (or restart). The hearts take `seconds` to drift together and fall into step.
func start(seconds: float = 7.0) -> void:
	_seconds = maxf(seconds, 0.2)
	_t = 0.0
	_k = 1.0 if _reduced else 0.0
	_warmth = 0.0
	_running = true
	_locked = _reduced
	_in_step = false
	_shared_beats = 0
	_phase[0] = 0.0 if _reduced else 0.55
	_phase[1] = 0.0 if _reduced else 0.05
	_freq[0] = BPM_YOU / 60.0
	_freq[1] = BPM_THEM / 60.0
	_amp[0] = 0.035 if _reduced else 0.14
	_amp[1] = 0.035 if _reduced else 0.07
	for who in 2:
		_lub[who] = -10.0
		_dub[who] = -10.0
	_rings.clear()
	_motes.clear()
	queue_redraw()


func is_in_step() -> bool:
	return _in_step


func _process(delta: float) -> void:
	if _running:
		_t += delta
		if _reduced:
			_step_reduced(delta)
		else:
			_step(delta)
	if _in_step:
		_warmth = minf(_warmth + delta / 0.9, 1.0)
	for i in range(_rings.size() - 1, -1, -1):
		_rings[i].age += delta
		if _rings[i].age >= _rings[i].max:
			_rings.remove_at(i)
	for i in range(_motes.size() - 1, -1, -1):
		_motes[i].age += delta
		if _motes[i].age >= _motes[i].max:
			_motes.remove_at(i)
	if not _reduced:
		_boil_t += delta
		if _boil_t > 0.13:
			_boil_t = 0.0
			_boil_seed = (_boil_seed + 1) % 3
	queue_redraw()


# Reduced motion: no drift, one slow shared pulse, in step after one second.
func _step_reduced(delta: float) -> void:
	_k = 1.0
	_phase[0] += delta * BPM_REDUCED / 60.0
	if _phase[0] >= 1.0:
		_phase[0] = fmod(_phase[0], 1.0)
		_phase[1] = _phase[0]
		_shared_beats += 1
		if not _in_step:
			_in_step = true
			in_step.emit()
		beat.emit("both")


func _step(delta: float) -> void:
	_k = clampf(_t / _seconds, 0.0, 1.0)
	if _locked:
		_phase[0] += delta * BPM_SHARED / 60.0
		if _phase[0] >= 1.0:
			_phase[0] = fmod(_phase[0], 1.0)
			_phase[1] = _phase[0]
			_beat_both()
		_phase[1] = _phase[0]
		return
	var e := smoothstep(0.0, 1.0, _k)
	_freq[0] = lerpf(BPM_YOU, BPM_SHARED, e) / 60.0
	_freq[1] = lerpf(BPM_THEM, BPM_SHARED, e) / 60.0
	_amp[0] = lerpf(0.14, 0.1, e)
	_amp[1] = lerpf(0.07, 0.1, e)
	# each heart leans toward the other's rhythm, more and more as they come close
	var diff := wrapf(_phase[1] - _phase[0], -0.5, 0.5)
	var pull := 5.0 * _k * _k * _k + 8.0 * maxf(_t - _seconds, 0.0)
	_phase[0] += delta * maxf(_freq[0] + pull * diff, _freq[0] * 0.4)
	_phase[1] += delta * maxf(_freq[1] - pull * diff, _freq[1] * 0.4)
	var due := _k >= 1.0
	var force := _t > _seconds + 2.0
	for who in 2:
		if _locked or _phase[who] < 1.0:
			continue
		_phase[who] = fmod(_phase[who], 1.0)
		var other := 1 - who
		# gap < 0: the other is just about to beat; gap > 0: it has just beaten
		var gap := wrapf(_phase[other] - _phase[who], -0.5, 0.5)
		if due and (force or absf(gap) < 0.07):
			_locked = true
			_phase[other] = _phase[who]
			if gap <= 0.0 or force:
				_beat_both()
			else:
				_beat_one(who)
		else:
			_beat_one(who)


func _beat_one(who: int) -> void:
	var period := 1.0 / maxf(_freq[who], 0.1)
	_lub[who] = _t
	_dub[who] = _t + clampf(period * 0.3, 0.13, 0.24)
	_rings.append({"age": 0.0, "max": 1.0, "who": who})
	beat.emit("you" if who == 0 else "them")


func _beat_both() -> void:
	var period := 60.0 / BPM_SHARED
	_amp[0] = 0.1
	_amp[1] = 0.1
	for who in 2:
		_lub[who] = _t
		_dub[who] = _t + clampf(period * 0.3, 0.13, 0.24)
	_rings.append({"age": 0.0, "max": 1.35, "who": 2})
	_rings.append({"age": -0.17, "max": 1.1, "who": 3})
	_shared_beats += 1
	if not _in_step:
		_in_step = true
		_spawn_motes(5)
		in_step.emit()
	elif _shared_beats % 2 == 1:
		_spawn_motes(1)
	beat.emit("both")


func _spawn_motes(n: int) -> void:
	var cols: Array[Color] = [BLUSH, GOLD, LAMP, _their.lightened(0.2), ROSE]
	for i in n:
		var slot := (i + 0.5) / float(n) if n > 1 else randf()
		_motes.append({
			"age": -0.14 * i,
			"max": randf_range(1.9, 2.6),
			"x": lerpf(-46.0, 46.0, slot) + randf_range(-6.0, 6.0),
			"sway": randf_range(0.0, TAU),
			"size": randf_range(5.0, 8.0),
			"rise": randf_range(44.0, 68.0),
			"col": cols[(i + _shared_beats) % cols.size()],
		})


func _pulse(x: float) -> float:
	if x < 0.0:
		return 0.0
	if x < 0.06:
		return x / 0.06
	return exp(-(x - 0.06) * 11.0)


func _beat_pulse(who: int) -> float:
	if _reduced:
		if not _running:
			return 0.0
		var b := 0.5 + 0.5 * cos(TAU * _phase[0])
		return b * b * clampf(_t, 0.0, 1.0)
	return _pulse(_t - _lub[who]) + 0.65 * _pulse(_t - _dub[who])


func _draw() -> void:
	var mid := size * 0.5
	var r := HEART_PX * 0.5
	var close := 1.0 if _reduced else smoothstep(0.0, 1.0, _k)
	var sep := lerpf(APART, TOGETHER, close)
	var pa := _beat_pulse(0)
	var pb := _beat_pulse(1)
	var sa := 1.0 + _amp[0] * pa
	var sb := 1.0 + _amp[1] * pb
	var ca := mid + Vector2(-sep * 0.5, 0.0)
	var cb := mid + Vector2(sep * 0.5, 0.0)
	if _running and not _reduced:
		# a small nervous tremble in your heart that settles as they come close
		ca += Vector2(sin(_t * 31.0), cos(_t * 27.0)) * 1.1 * (1.0 - close)
	var tilt := 0.12 * close  # they lean toward each other
	var col_a := ROSE
	var col_b := _their

	# rings: one per heart in its own colour, one warm gold ring once in step
	for ring in _rings:
		var age: float = ring.age
		if age < 0.0:
			continue
		var k: float = age / ring.max
		var who: int = ring.who
		var col := GOLD
		var centre := mid + Vector2(0, 2)
		var r0 := r * 1.5
		var grow := r * 1.0
		var width := 3.6
		var alpha := 0.75
		if who == 0:
			col = col_a
			centre = ca + Vector2(0, 2)
			r0 = r
			grow = r * 1.1
			width = 3.0
			alpha = 0.55
		elif who == 1:
			col = col_b
			centre = cb + Vector2(0, 2)
			r0 = r
			grow = r * 1.1
			width = 3.0
			alpha = 0.55
		elif who == 3:
			col = LAMP
			r0 = r * 1.3
			grow = r * 0.8
			width = 2.0
			alpha = 0.4
		col.a = (1.0 - k) * alpha
		draw_arc(centre, r0 + grow * k, 0, TAU, 64, col, width * (1.0 - k) + 1.0, true)

	# soft glows behind
	if _soft:
		if _warmth > 0.0:
			var warm := LAMP
			warm.a = _warmth * (0.2 + 0.14 * maxf(pa, pb))
			var wr := r * 3.0
			draw_texture_rect(_soft, Rect2(mid - Vector2(wr, wr), Vector2(wr, wr) * 2.0), false, warm)
		_draw_glow(cb, r, col_b.lightened(0.25), pb)
		_draw_glow(ca, r, col_a.lerp(BLUSH, 0.6), pa)

	var pts_a := _heart_points(ca, r * sa * 0.95, tilt, 0)
	var pts_b := _heart_points(cb, r * sb * 0.95, -tilt, 1)
	_draw_fill(pts_b, cb, r, sb, -tilt, col_b, col_b.lightened(0.35), pb, 1)
	_draw_fill(pts_a, ca, r, sa, tilt, col_a, BLUSH, pa, 0)

	# where they overlap: a shared blend that warms to lamp-gold once they are in step
	if sep < r * 1.9:
		var ov := col_a.lerp(col_b, 0.5).lightened(0.3).lerp(LAMP.lerp(GOLD, 0.3), _warmth)
		ov.a = 0.55 + 0.3 * _warmth
		for poly: PackedVector2Array in Geometry2D.intersect_polygons(pts_a, pts_b):
			if poly.size() >= 3 and not Geometry2D.triangulate_polygon(poly).is_empty():
				draw_colored_polygon(poly, ov)

	_draw_ink(pts_b, cb, r, sb, -tilt, -1.0)
	_draw_ink(pts_a, ca, r, sa, tilt, 1.0)

	# tiny hearts floating up
	for m in _motes:
		var m_age: float = m.age
		if m_age < 0.0:
			continue
		var mk: float = m_age / m.max
		var mx: float = m.x
		var sway: float = m.sway
		var rise: float = m.rise
		var msize: float = m.size
		var wob := sin(sway + m_age * 2.4)
		var pos := mid + Vector2(mx + wob * 5.0, -r * 0.7 - rise * (1.0 - pow(1.0 - mk, 2.0)))
		var mc: Color = m.col
		mc.a = clampf(mk * 6.0, 0.0, 1.0) * (1.0 - mk) * 0.95
		draw_colored_polygon(_heart_points(pos, msize * (0.6 + 0.4 * clampf(mk * 5.0, 0.0, 1.0)), wob * 0.25, 2), mc)


func _draw_glow(c: Vector2, r: float, col: Color, p: float) -> void:
	var glow := col
	glow.a = 0.26 + 0.2 * p
	var gr := r * 1.65
	draw_texture_rect(_soft, Rect2(c - Vector2(gr, gr), Vector2(gr, gr) * 2.0), false, glow)


func _draw_fill(pts: PackedVector2Array, c: Vector2, r: float, s: float, tilt: float, col: Color, light: Color, p: float, seed_off: int) -> void:
	draw_colored_polygon(pts, col.lerp(light, 0.25 * p))
	# inner warm shade near the bottom
	var shade := col.darkened(0.18)
	shade.a = 0.5
	var off := Vector2(r * 0.08 * s, r * 0.18 * s).rotated(tilt)
	draw_colored_polygon(_heart_points(c + off, r * s * 0.55, tilt, seed_off + 1), shade)


# Wobbly ink outline plus the paper highlight on the outer upper lobe (side: 1 left, -1 right).
func _draw_ink(pts: PackedVector2Array, c: Vector2, r: float, s: float, tilt: float, side: float) -> void:
	var outline := pts.duplicate()
	outline.append(pts[0])
	draw_polyline(outline, NIGHT, 2.6, true)
	var hl := PackedVector2Array()
	for i in 7:
		var a := lerpf(PI * 1.05, PI * 1.55, i / 6.0)
		var v := Vector2(-r * 0.42, -r * 0.36) * s + Vector2(cos(a), sin(a)) * r * 0.3 * s
		v.x *= side
		hl.append(c + v.rotated(tilt))
	draw_polyline(hl, PAPER, 3.2, true)
	var dot := Vector2(-r * 0.2 * side, -r * 0.62) * s
	draw_circle(c + dot.rotated(tilt), 2.4 * s, PAPER)


func _heart_points(c: Vector2, r: float, tilt: float = 0.0, seed_off: int = 0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var n := 40
	for i in n:
		var t := TAU * i / float(n)
		var x := 16.0 * pow(sin(t), 3)
		var y := 13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t)
		var v := Vector2(x, -y - 2.0) / 17.0
		var w := sin(i * 2.7 + (_boil_seed + seed_off) * 1.9) * 0.022 + sin(i * 5.3 + (_boil_seed + seed_off) * 3.1) * 0.012
		pts.append(c + (v * r * (1.0 + w)).rotated(tilt))
	return pts
