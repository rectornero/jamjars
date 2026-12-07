extends RefCounted
## Shout-Off juice (looks only): one fixed-size particle pool, plus the stage dressing
## (sweeping pastel spotlights and the pit crowd along the bottom edge).
## Packed arrays, so nothing is allocated per frame. No real clock: stage.gd hands in dt and t.
## `calm` mirrors main.reduce_motion: nothing travels, nothing loops, things only fade.

const CAP := 250
enum { SPARK, CONFETTI, PETAL, GLINT, RING, NOTE, CRACKED, PUFF, LEAF, ARC, SHELL }

const LAVENDER := Color("#e9dcf2")
const PEACH := Color("#f7e3d7")
const MINT := Color("#bfe3c8")
const LILAC := Color("#c9a6dc")
const SPECTRE := Color("#e6dcff")
const BLOOD := Color("#c2243b")
const EMBER := Color("#ff9a3c")
const SHADOW := Color("#120a18")
const PASTELS: Array[Color] = [LAVENDER, PEACH, MINT, LILAC, SPECTRE]
const SPOT_COLS: Array[Color] = [PEACH, MINT, LILAC, SPECTRE]
const CEIL_Y := 104.0          # the header lives above this line: particles fade out before reaching it

var calm := false
var n := 0
var kind := PackedByteArray()
var layer := PackedByteArray()
var px := PackedFloat32Array()
var py := PackedFloat32Array()
var vx := PackedFloat32Array()
var vy := PackedFloat32Array()
var age := PackedFloat32Array()   # negative while waiting for its cue
var life := PackedFloat32Array()
var size := PackedFloat32Array()
var rot := PackedFloat32Array()
var spin := PackedFloat32Array()  # rad/s; for RING and ARC the line width
var grav := PackedFloat32Array()
var drag := PackedFloat32Array()
var ph := PackedFloat32Array()    # phase; for RING and ARC the starting radius
var pa := PackedFloat32Array()    # sway px/s; ARC direction; CRACKED droop angle
var pb := PackedFloat32Array()    # flip rad/s; ARC half spread
var col := PackedColorArray()
var rng := RandomNumberGenerator.new()

# unit shapes, built once
var QUAD := PackedVector2Array([Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)])
var PETAL_PTS := PackedVector2Array([Vector2(0, -1), Vector2(0.56, -0.2), Vector2(0.4, 0.6), Vector2(0, 1), Vector2(-0.4, 0.6), Vector2(-0.56, -0.2)])
var LEAF_PTS := PackedVector2Array([Vector2(0, -1.25), Vector2(0.5, -0.45), Vector2(0.46, 0.35), Vector2(0, 1.25), Vector2(-0.46, 0.35), Vector2(-0.5, -0.45)])
var DIA_H := PackedVector2Array([Vector2(-1, 0), Vector2(0, -0.17), Vector2(1, 0), Vector2(0, 0.17)])
var DIA_V := PackedVector2Array([Vector2(0, -1), Vector2(0.17, 0), Vector2(0, 1), Vector2(-0.17, 0)])
var NOTE_HEAD := PackedVector2Array()
var NOTE_FLAG := PackedVector2Array([Vector2(0.5, -2.35), Vector2(1.3, -1.6), Vector2(1.22, -0.95), Vector2(1.0, -1.45), Vector2(0.5, -1.75)])
var FLAG_UP := PackedVector2Array([Vector2(0, -1.2), Vector2(0.8, -0.45), Vector2(0.72, 0.2), Vector2(0.5, -0.3), Vector2(0, -0.6)])
var CIRC := PackedVector2Array()
# the pit crowd, origin at the wrist
var ARM := PackedVector2Array([Vector2(-9, 60), Vector2(9, 60), Vector2(7, -4), Vector2(-7, -4)])
var FIST := PackedVector2Array([Vector2(-11, -2), Vector2(-12, -16), Vector2(-8, -23), Vector2(8, -23), Vector2(12, -16), Vector2(11, -2), Vector2(0, 2)])
var FIST_RIM := PackedVector2Array([Vector2(-12, -16), Vector2(-8, -23), Vector2(8, -23), Vector2(12, -16)])
var FINGER_L := PackedVector2Array([Vector2(-12, -14), Vector2(-13, -37), Vector2(-9.5, -41), Vector2(-6, -37), Vector2(-5, -14)])
var FINGER_R := PackedVector2Array([Vector2(5, -14), Vector2(6, -35), Vector2(9.5, -39), Vector2(13, -35), Vector2(12, -14)])
var HORN_L := PackedVector2Array([Vector2(-10, -14), Vector2(-27, -36), Vector2(-5, -21)])
var HORN_R := PackedVector2Array([Vector2(10, -14), Vector2(27, -36), Vector2(5, -21)])
var SHOULDERS := PackedVector2Array([Vector2(-27, 60), Vector2(-24, 12), Vector2(-12, 4), Vector2(12, 4), Vector2(24, 12), Vector2(27, 60)])
var FLAME := PackedVector2Array([Vector2(0, -15), Vector2(4.6, -5), Vector2(0, 0.5), Vector2(-4.6, -5)])
var FLAME_IN := PackedVector2Array([Vector2(0, -9), Vector2(2.4, -3.4), Vector2(0, 0), Vector2(-2.4, -3.4)])
var CONE := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])

# spotlights: where they lean (0 = free sweep, 1 = on the singer)
var foc := 0.0
var foc_to := 0.0
var foc_x := 640.0
# verdict show
var vtier := -1
var vt := 0.0
var vnext := 0.0
var vacc := 0.0
var vshots := 0
var _boom: Array = []             # shells that burst this frame

func _init() -> void:
	rng.seed = 7741
	kind.resize(CAP); layer.resize(CAP); col.resize(CAP)
	px.resize(CAP); py.resize(CAP); vx.resize(CAP); vy.resize(CAP); age.resize(CAP); life.resize(CAP); size.resize(CAP)
	rot.resize(CAP); spin.resize(CAP); grav.resize(CAP); drag.resize(CAP); ph.resize(CAP); pa.resize(CAP); pb.resize(CAP)
	for i in 10:
		var p := Vector2.from_angle(i * TAU / 10.0) * Vector2(0.62, 0.44)
		NOTE_HEAD.append(p.rotated(-0.38))
	for i in 20:
		CIRC.append(Vector2.from_angle(i * TAU / 20.0))

static func _out(t: float) -> float:
	var u := 1.0 - clampf(t, 0.0, 1.0)
	return 1.0 - u * u * u

func _pastel() -> Color:
	return PASTELS[rng.randi() % PASTELS.size()]

func _add(k: int, pos: Vector2, vel: Vector2, life_s: float, sz: float, c: Color, delay := 0.0, g := 0.0, dr := 0.0, sp := 0.0, a := 0.0, b := 0.0, lay := 0) -> int:
	if n >= CAP:
		return -1
	var i := n
	n += 1
	if calm:                       # no travel: land where it would have drifted to, then only fade
		pos += vel * 0.3
		vel = Vector2.ZERO
		delay = minf(delay, 0.25)
	kind[i] = k
	layer[i] = lay
	px[i] = pos.x
	py[i] = pos.y
	vx[i] = vel.x
	vy[i] = vel.y
	age[i] = -delay
	life[i] = life_s
	size[i] = sz
	rot[i] = rng.randf() * TAU
	spin[i] = sp
	grav[i] = g
	drag[i] = dr
	ph[i] = rng.randf() * TAU
	pa[i] = a
	pb[i] = b
	col[i] = c
	return i

# ------------------------------------------------------------------ frame

func update(dt: float) -> void:
	foc = lerpf(foc, foc_to, 1.0 - exp(-dt * 3.2))
	var j := 0
	for i in n:
		var ag := age[i] + dt
		if ag >= life[i]:
			if kind[i] == SHELL:
				_boom.append(Vector3(px[i], py[i], ph[i]))
			continue
		age[i] = ag
		if ag >= 0.0 and not calm:
			var k := kind[i]
			if k != RING and k != ARC:
				var d := maxf(0.0, 1.0 - drag[i] * dt)
				vx[i] *= d
				vy[i] = vy[i] * d + grav[i] * dt
				px[i] += vx[i] * dt
				py[i] += vy[i] * dt
				if k == CONFETTI or k == PETAL or k == LEAF or k == NOTE:
					px[i] += sin(ag * 2.3 + ph[i]) * pa[i] * dt
				if k != CRACKED and k != LEAF:
					rot[i] += spin[i] * dt
		if j != i:
			kind[j] = kind[i]; layer[j] = layer[i]; px[j] = px[i]; py[j] = py[i]; vx[j] = vx[i]; vy[j] = vy[i]
			age[j] = age[i]; life[j] = life[i]; size[j] = size[i]; rot[j] = rot[i]; spin[j] = spin[i]; grav[j] = grav[i]
			drag[j] = drag[i]; ph[j] = ph[i]; pa[j] = pa[i]; pb[j] = pb[i]; col[j] = col[i]
		j += 1
	n = j
	if not _boom.is_empty():
		for b in _boom:
			_firework(Vector2(b.x, b.y), int(b.z))
		_boom.clear()
	if vtier >= 0 and not calm:
		_verdict_tick(dt)

func draw(cv: CanvasItem, lay: int) -> void:
	for i in n:
		if layer[i] != lay or age[i] < 0.0:
			continue
		var t := age[i] / life[i]
		var p := Vector2(px[i], py[i])
		var al := minf(t * 9.0, 1.0) * (1.0 - smoothstep(0.55, 1.0, t)) * clampf((p.y - CEIL_Y) / 40.0, 0.0, 1.0)
		if al <= 0.01:
			continue
		var c := col[i]
		c.a *= al
		var s := size[i]
		var ta := 0.0 if calm else age[i]
		match kind[i]:
			SPARK, SHELL:
				var tail := Vector2(vx[i], vy[i]) * -0.05
				cv.draw_set_transform(p)
				if tail.length_squared() > 1.0:
					cv.draw_line(tail.limit_length(30.0), Vector2.ZERO, Color(c, c.a * 0.55), maxf(1.0, s * 0.6))
				cv.draw_circle(Vector2.ZERO, s * 0.5, c.lerp(Color(1, 1, 1, c.a), 0.35))
			CONFETTI:
				var fl := cos(ta * pb[i] + ph[i])
				cv.draw_set_transform(p, rot[i], Vector2(s, s * 0.62 * fl))
				cv.draw_colored_polygon(QUAD, c if fl >= 0.0 else c.darkened(0.28))
			PETAL:
				cv.draw_set_transform(p, rot[i], Vector2(s * (0.75 + 0.25 * cos(ta * pb[i] + ph[i])), s))
				cv.draw_colored_polygon(PETAL_PTS, c)
				cv.draw_line(Vector2(0, -0.55), Vector2(0, 0.6), Color(1, 1, 1, c.a * 0.4), 0.12)
			LEAF:
				cv.draw_set_transform(p, rot[i] + sin(ta * 1.5 + ph[i]) * 0.55, Vector2(s, s))
				cv.draw_colored_polygon(LEAF_PTS, c)
				cv.draw_line(Vector2(0, -1.0), Vector2(0, 1.6), Color(c.darkened(0.45), c.a), 0.13)
			GLINT:
				var k := _out(t * 4.0) * (1.0 - smoothstep(0.3, 1.0, t))
				cv.draw_set_transform(p, sin(ph[i]) * 0.25 + ta * spin[i], Vector2(s * k, s * k))
				cv.draw_colored_polygon(DIA_H, c)
				cv.draw_colored_polygon(DIA_V, c)
				cv.draw_circle(Vector2.ZERO, 0.24, Color(1, 1, 1, c.a))
			RING:
				var r := lerpf(ph[i], s, 0.7 if calm else _out(t))
				var w := lerpf(spin[i], 0.8, t)
				cv.draw_set_transform(p)
				cv.draw_arc(Vector2.ZERO, r, 0.0, TAU, 30, Color(c, c.a * 0.3), w * 2.6)
				cv.draw_arc(Vector2.ZERO, r, 0.0, TAU, 30, c, w, true)
			ARC:
				var r := lerpf(ph[i], s, 0.62 if calm else _out(t))
				var w := lerpf(spin[i], spin[i] * 0.35, t)
				cv.draw_set_transform(p)
				cv.draw_arc(Vector2.ZERO, r, pa[i] - pb[i], pa[i] + pb[i], 20, Color(c, c.a * 0.28), w * 2.5)
				cv.draw_arc(Vector2.ZERO, r, pa[i] - pb[i], pa[i] + pb[i], 20, c, w, true)
				cv.draw_arc(Vector2.ZERO, r - w * 0.9, pa[i] - pb[i] * 0.7, pa[i] + pb[i] * 0.7, 14, Color(SPECTRE, c.a * 0.6), maxf(1.0, w * 0.3), true)
			NOTE:
				cv.draw_set_transform(p, sin(ta * 3.0 + ph[i]) * 0.22, Vector2(s, s))
				cv.draw_colored_polygon(NOTE_HEAD, c)
				cv.draw_line(Vector2(0.5, -0.1), Vector2(0.5, -2.35), c, 0.2)
				cv.draw_colored_polygon(NOTE_FLAG, c)
			CRACKED:
				var droop := pa[i] * (1.0 if calm else _out(t * 1.6))
				var xf := Transform2D(droop * 0.3, Vector2(s, s), 0.0, p)
				cv.draw_set_transform_matrix(xf)
				cv.draw_colored_polygon(NOTE_HEAD, c)
				cv.draw_line(Vector2(0.5, -0.1), Vector2(0.5, -1.0), c, 0.2)
				cv.draw_line(Vector2(0.2, -1.0), Vector2(0.5, -1.18), Color(BLOOD, c.a), 0.1)
				cv.draw_line(Vector2(0.5, -1.18), Vector2(0.84, -1.05), Color(BLOOD, c.a), 0.1)
				cv.draw_set_transform_matrix(xf * Transform2D(droop, Vector2(0.5, -1.22)))
				cv.draw_line(Vector2.ZERO, Vector2(0, -1.2), c, 0.2)
				cv.draw_colored_polygon(FLAG_UP, c)
			PUFF:
				var r := s * (0.5 + 0.9 * (0.6 if calm else _out(t)))
				cv.draw_set_transform(p)
				cv.draw_circle(Vector2.ZERO, r, Color(c, c.a * 0.2))
				cv.draw_circle(Vector2.ZERO, r * 0.62, Color(c, c.a * 0.26))
	cv.draw_set_transform(Vector2.ZERO)

# ------------------------------------------------------------------ emitters

## Sound-wave arcs leaving a singer toward `dir`, in its type colour. Louder Volume: more, wider, thicker.
func shout_wave(at: Vector2, dir: float, c: Color, vol: int) -> void:
	var k := clampf(0.5 + vol / 11.0, 0.7, 2.0)
	var arcs := 2 if calm else (4 if vol >= 12 else 3)
	for j in arcs:
		var i := _add(ARC, at, Vector2.ZERO, 0.5 + 0.09 * j + 0.1 * k, (64.0 + 38.0 * j) * k, Color(c, 0.9 - 0.14 * j), 0.07 * j, 0.0, 0.0, 2.2 + 2.4 * k - 0.4 * j, dir, 0.46 + 0.07 * j)
		if i >= 0:
			ph[i] = (16.0 + 10.0 * j) * k
	if calm:
		return
	var fwd := Vector2.from_angle(dir)
	for j in 1 + int(k):
		_add(NOTE, at + fwd * 20.0 + Vector2(0, rng.randf_range(-26, 14)), fwd * rng.randf_range(90, 170) * k + Vector2(0, rng.randf_range(-70, -20)), rng.randf_range(0.8, 1.2), rng.randf_range(6.0, 8.5), c.lerp(SPECTRE, 0.45), 0.05 * j, -40.0, 1.6, 0.0, 22.0)

## One press on the lane: 2 dead on (glints, ember confetti), 1 in the window (sparks), 0 stray (a small puff).
func press_pop(q: int, at: Vector2, lane_at: Vector2, c: Color) -> void:
	if q >= 2:
		for j in 5:
			_add(GLINT, at + Vector2(rng.randf_range(-58, 70), rng.randf_range(-70, 30)), Vector2.ZERO, rng.randf_range(0.4, 0.7), rng.randf_range(9, 17), PEACH if j % 2 == 0 else SPECTRE, 0.04 * j, 0.0, 0.0, rng.randf_range(-0.8, 0.8))
		for j in 6:
			_add(CONFETTI, at, Vector2.from_angle(rng.randf_range(-2.6, -0.5)) * rng.randf_range(160, 330), rng.randf_range(0.8, 1.2), rng.randf_range(6, 9), EMBER.lerp(PEACH, rng.randf() * 0.5), 0.0, 420.0, 2.0, rng.randf_range(-5, 5), 30.0, rng.randf_range(9, 15))
		_ring(lane_at, 13.0, 21.0, MINT, 0.34, 3.0, 1)
	elif q == 1:
		for j in 5:
			_add(SPARK, at, Vector2.from_angle(rng.randf_range(-2.4, -0.7)) * rng.randf_range(140, 280), rng.randf_range(0.35, 0.6), rng.randf_range(2.5, 4.0), c.lerp(PEACH, 0.5), 0.0, 380.0, 1.5)
		_ring(lane_at, 13.0, 19.0, c.lerp(SPECTRE, 0.4), 0.28, 2.2, 1)
	else:
		_add(PUFF, lane_at, Vector2(rng.randf_range(-8, 8), -6), 0.42, 11.0, LILAC, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1)

func _ring(at: Vector2, r0: float, r1: float, c: Color, life_s: float, w: float, lay := 0, delay := 0.0) -> void:
	var i := _add(RING, at, Vector2.ZERO, life_s, r1, c, delay, 0.0, 0.0, w, 0.0, 0.0, lay)
	if i >= 0:
		ph[i] = r0

## The verse's timing grade, fired from the top corners of the result card (the card is drawn over
## this layer, so nothing ever lands on its text). 2 PERFECT, 1 LOUD, 0 SOLID, -1 CRACKED.
func grade_burst(gr: int, left: Vector2, right: Vector2) -> void:
	if gr >= 2:
		for side in 2:
			var o: Vector2 = left if side == 0 else right
			var lean := -1.0 if side == 0 else 1.0
			for j in 16:
				_add(CONFETTI, o, Vector2(lean * rng.randf_range(20, 260), -rng.randf_range(260, 560)), rng.randf_range(1.5, 2.3), rng.randf_range(7, 11), EMBER.lerp(PEACH, rng.randf() * 0.55), rng.randf() * 0.18, 520.0, 1.5, rng.randf_range(-6, 6), 40.0, rng.randf_range(8, 15))
			_ring(o, 8.0, 54.0, PEACH, 0.5, 3.0)
		for j in 11:
			var gx := lerpf(left.x - 150.0, right.x + 150.0, (j + rng.randf_range(0.1, 0.9)) / 11.0)
			_add(GLINT, Vector2(gx, left.y - rng.randf_range(14, 150)), Vector2.ZERO, rng.randf_range(0.55, 0.95), rng.randf_range(11, 22), SPECTRE if j % 3 != 0 else PEACH, 0.05 + 0.07 * j, 0.0, 0.0, rng.randf_range(-0.7, 0.7))
	elif gr == 1:
		for side in 2:
			var o: Vector2 = left if side == 0 else right
			var lean := -1.0 if side == 0 else 1.0
			for j in 9:
				_add(SPARK, o, Vector2(lean * rng.randf_range(10, 190), -rng.randf_range(200, 430)), rng.randf_range(0.6, 1.0), rng.randf_range(2.5, 4.5), EMBER.lerp(PEACH, rng.randf() * 0.6), rng.randf() * 0.12, 560.0, 1.2)
			for j in 2:
				_add(NOTE, o + Vector2(lean * rng.randf_range(20, 110), -10), Vector2(lean * rng.randf_range(10, 50), -rng.randf_range(60, 110)), rng.randf_range(1.2, 1.7), rng.randf_range(7, 9), _pastel(), 0.15 + 0.2 * j, -20.0, 1.0, 0.0, 26.0)
	elif gr == 0:
		for j in 4:
			_add(NOTE, left + Vector2(-rng.randf_range(30, 170), rng.randf_range(-10, 90)), Vector2(rng.randf_range(-20, 10), -rng.randf_range(50, 90)), rng.randf_range(1.3, 1.9), rng.randf_range(7, 9), MINT if j % 2 == 0 else LAVENDER, 0.16 * j, -14.0, 0.8, 0.0, 24.0)
		_add(GLINT, left + Vector2(-90, -40), Vector2.ZERO, 0.7, 14.0, SPECTRE, 0.2)
	else:
		var at := left + Vector2(-112, 96)
		for j in 3:
			_add(PUFF, at + Vector2(rng.randf_range(-20, 20), rng.randf_range(-8, 14)), Vector2(rng.randf_range(-14, 14), -rng.randf_range(10, 26)), rng.randf_range(0.7, 1.0), rng.randf_range(11, 17), LILAC.lerp(SHADOW, 0.25), 0.07 * j)
		var i := _add(CRACKED, at + Vector2(-6, 8), Vector2(-5, 8), 2.6, 15.0, LILAC.lerp(LAVENDER, 0.4), 0.12, 20.0, 0.4, 0.0, 2.15)
		if i >= 0:
			rot[i] = 0.0

## The verdict show. 2 MASTER CARETAKER: corner cannons, petals, fireworks. 1 CARETAKER: a modest pop.
## 0 GREENHORN: a few sad leaves.
func verdict_start(tier: int) -> void:
	vtier = tier
	vt = 0.0
	vacc = 0.0
	vnext = 0.3
	if tier == 2:
		for side in 2:
			var o := Vector2(30.0 if side == 0 else 1250.0, 716.0)
			var lean := 1.0 if side == 0 else -1.0
			for j in (10 if calm else 32):
				var c: Color = EMBER.lerp(PEACH, rng.randf() * 0.4) if j % 4 == 0 else _pastel()
				_add(CONFETTI, o, Vector2(lean * rng.randf_range(180, 760), -rng.randf_range(620, 1250)), rng.randf_range(2.6, 4.2), rng.randf_range(8, 13), c, rng.randf() * 0.22, 330.0, 1.55, rng.randf_range(-5, 5), 46.0, rng.randf_range(6, 13))
		if calm:
			for j in 9:
				_add(GLINT, Vector2(120.0 + j * 130.0 + rng.randf_range(-30, 30), rng.randf_range(150, 250)), Vector2.ZERO, 2.2, rng.randf_range(12, 22), PEACH if j % 2 == 0 else SPECTRE, 0.02 * j)
	elif tier == 1:
		for side in 2:
			var o := Vector2(60.0 if side == 0 else 1220.0, 716.0)
			var lean := 1.0 if side == 0 else -1.0
			for j in (5 if calm else 12):
				_add(CONFETTI, o, Vector2(lean * rng.randf_range(60, 330), -rng.randf_range(480, 900)), rng.randf_range(2.2, 3.2), rng.randf_range(7, 10), _pastel(), rng.randf() * 0.2, 330.0, 1.6, rng.randf_range(-4, 4), 40.0, rng.randf_range(6, 11))
		for j in 6:
			var gx := 150.0 + j * 28.0 if j < 3 else 1074.0 + (j - 3) * 28.0
			_add(GLINT, Vector2(gx, rng.randf_range(300, 420)), Vector2.ZERO, 0.9, rng.randf_range(10, 17), SPECTRE, 0.15 + 0.12 * j)
	else:
		for j in (4 if calm else 6):
			_leaf(110.0 + j * 205.0 + rng.randf_range(-40, 40), rng.randf_range(0.0, 110.0), 0.45 * j)

func _leaf(x: float, drop: float, delay: float) -> void:
	var c := MINT.lerp(SHADOW, rng.randf_range(0.3, 0.5)) if rng.randf() < 0.65 else PEACH.lerp(SHADOW, 0.42)
	var i := _add(LEAF, Vector2(x, CEIL_Y + 8.0 + drop), Vector2(rng.randf_range(-6, 6), rng.randf_range(34, 50)), 4.5 if calm else rng.randf_range(8.5, 11.0), rng.randf_range(8, 12), Color(c, 0.9), delay, 0.0, 0.0, 0.0, rng.randf_range(34, 52))
	if i >= 0:
		rot[i] = rng.randf_range(-0.4, 0.4)

func _shell(x: float, apex_y: float) -> void:
	var h := 724.0 - apex_y
	var t := sqrt(2.0 * h / 1500.0)
	var i := _add(SHELL, Vector2(x, 724.0), Vector2(rng.randf_range(-18, 18), -1500.0 * t), t, 4.5, PEACH, 0.0, 1500.0)
	if i >= 0:
		ph[i] = float(rng.randi() % 3)

func _firework(at: Vector2, style: int) -> void:
	var base: Color = [PEACH, MINT, LILAC][style % 3]
	_ring(at, 6.0, 78.0, Color(base, 0.7), 0.6, 3.0)
	for j in 20:
		var ang := j * TAU / 20.0 + rng.randf_range(-0.12, 0.12)
		var c: Color = EMBER.lerp(PEACH, 0.3) if j % 5 == 0 else base.lerp(SPECTRE, rng.randf() * 0.5)
		_add(SPARK, at, Vector2.from_angle(ang) * rng.randf_range(190, 340), rng.randf_range(0.8, 1.25), rng.randf_range(3.0, 5.0), c, 0.0, 170.0, 2.3)
	for j in 3:
		_add(GLINT, at + Vector2(rng.randf_range(-60, 60), rng.randf_range(-50, 50)), Vector2.ZERO, rng.randf_range(0.5, 0.8), rng.randf_range(10, 18), SPECTRE, 0.25 + 0.12 * j)

func _verdict_tick(dt: float) -> void:
	vt += dt
	if vtier == 2:
		if vt >= vnext:
			var k := vshots % 3
			vshots += 1
			_shell([230.0, 1050.0, 640.0][k] + rng.randf_range(-70, 70), rng.randf_range(175, 250) if k < 2 else rng.randf_range(150, 185))
			vnext += 0.55 if vt < 1.5 else rng.randf_range(1.5, 2.0)
		vacc += dt * 2.6
		while vacc >= 1.0:
			vacc -= 1.0
			_add(PETAL, Vector2(rng.randf_range(20, 1260), CEIL_Y + rng.randf_range(0, 30)), Vector2(rng.randf_range(-14, 14), rng.randf_range(46, 78)), rng.randf_range(6.5, 9.0), rng.randf_range(7, 11), Color(_pastel(), 0.9), 0.0, 4.0, 0.2, rng.randf_range(-1.6, 1.6), rng.randf_range(30, 60), rng.randf_range(2.0, 4.0))
	elif vtier == 1:
		if vt >= vnext and vt > 1.2:
			vnext = vt + rng.randf_range(0.8, 1.3)
			var gx := rng.randf_range(40, 210) if rng.randf() < 0.5 else rng.randf_range(1070, 1240)
			_add(GLINT, Vector2(gx, rng.randf_range(270, 500)), Vector2.ZERO, 0.8, rng.randf_range(9, 15), _pastel(), 0.0, 0.0, 0.0, rng.randf_range(-0.5, 0.5))
	else:
		if vt >= vnext and vt > 2.0:
			vnext = vt + rng.randf_range(1.5, 2.1)
			_leaf(rng.randf_range(60, 1220), 0.0, 0.0)

# ------------------------------------------------------------------ stage dressing

func _foot(k: int, t: float) -> float:
	var s := sin(t * (0.42 + 0.11 * k) + k * 1.9)
	var x := 190.0 + k * 300.0 + s * (1.5 - 0.5 * s * s) * 150.0   # eased: it lingers at each end of the sweep
	var w := 0.0 if calm else foc * (1.0 if k == 1 or k == 2 else 0.3)
	return lerpf(x, foc_x + (k - 1.5) * 26.0, w)

## Four pastel beams from the rig; the middle two lean onto whoever is singing.
func draw_spots(cv: CanvasItem, t: float, base: Vector2) -> void:
	var tt := 0.0 if calm else t
	for k in 4:
		var c: Color = SPOT_COLS[k]
		var ox := 160.0 + k * 320.0
		var fx := _foot(k, tt)
		var lit := 0.05 + 0.035 * foc * (1.0 if k == 1 or k == 2 else 0.0)
		for pass_i in 2:
			var hw := 118.0 if pass_i == 0 else 58.0
			CONE[0] = base + Vector2(ox - 9, -20)
			CONE[1] = base + Vector2(ox + 9, -20)
			CONE[2] = base + Vector2(fx + hw, 524)
			CONE[3] = base + Vector2(fx - hw, 524)
			cv.draw_colored_polygon(CONE, Color(c, lit))

## Their pools of light on the stage floor.
func draw_pools(cv: CanvasItem, t: float, base: Vector2) -> void:
	var tt := 0.0 if calm else t
	for k in 4:
		var c: Color = SPOT_COLS[k]
		var lit := 0.07 + 0.05 * foc * (1.0 if k == 1 or k == 2 else 0.0)
		cv.draw_set_transform(base + Vector2(_foot(k, tt), 536), 0.0, Vector2(124, 13))
		cv.draw_colored_polygon(CIRC, Color(c, lit))
		cv.draw_set_transform(base + Vector2(_foot(k, tt), 536), 0.0, Vector2(70, 7))
		cv.draw_colored_polygon(CIRC, Color(c, lit))
	cv.draw_set_transform(base)

## The front row along the bottom edge: horned heads, fists, horns and a few lighters.
## `bang` is the stage's beat pulse (1 on the beat, easing to 0). `skip` holds x centres to leave clear.
func draw_pit(cv: CanvasItem, t: float, bang: float, base: Vector2, skip: PackedFloat32Array) -> void:
	var e := 0.0 if calm else bang * bang * (3.0 - 2.0 * bang)
	var tt := 0.0 if calm else t
	var rim := Color(LILAC, 0.5)
	for i in 23:
		var h := (i * 37 + 11) % 10                      # who stands here
		var x := 22.0 + i * 56.0 + ((i * 53) % 17) - 8.0
		var clear := true
		for sx in skip:
			if absf(x - sx) < 104.0:
				clear = false
		if not clear:
			continue
		var sc := 0.86 + ((i * 29) % 5) * 0.06
		if h < 3:      # a horned head, nodding
			var y := 716.0 + ((i * 7) % 3) * 4.0 + e * (7.0 if i % 2 == 0 else 4.0)
			cv.draw_set_transform(base + Vector2(x, y), 0.0, Vector2(sc, sc))
			cv.draw_colored_polygon(SHOULDERS, SHADOW)
			cv.draw_circle(Vector2(0, -8), 17.0, SHADOW)
			cv.draw_colored_polygon(HORN_L, SHADOW)
			cv.draw_colored_polygon(HORN_R, SHADOW)
			cv.draw_arc(Vector2(0, -8), 17.0, PI * 1.15, PI * 1.85, 10, rim, 1.5)
		elif h < 8:    # a fist or the horns, pumping on the beat
			var up := e * (17.0 if i % 2 == 0 else 10.0)
			var y := 704.0 + ((i * 5) % 4) * 3.0 - up
			cv.draw_set_transform(base + Vector2(x, y), ((i % 5) - 2) * 0.07, Vector2(sc, sc))
			cv.draw_colored_polygon(ARM, SHADOW)
			cv.draw_colored_polygon(FIST, SHADOW)
			if h >= 5:
				cv.draw_colored_polygon(FINGER_L, SHADOW)
				cv.draw_colored_polygon(FINGER_R, SHADOW)
			cv.draw_polyline(FIST_RIM, rim, 1.5)
		else:          # a lighter, swaying slowly, never on the beat
			var sway := sin(tt * 1.2 + i * 1.7) * 0.13
			var fl := 1.0 + sin(tt * 9.0 + i * 2.3) * 0.12
			var at := base + Vector2(x, 706.0)
			cv.draw_set_transform(at, sway, Vector2(sc, sc))
			cv.draw_colored_polygon(ARM, SHADOW)
			cv.draw_colored_polygon(FIST, SHADOW)
			cv.draw_rect(Rect2(-3.5, -34, 7, 13), SHADOW)
			cv.draw_circle(Vector2(0, -42), 22.0, Color(EMBER, 0.07))
			cv.draw_circle(Vector2(0, -42), 12.0, Color(PEACH, 0.1))
			cv.draw_set_transform_matrix(Transform2D(sway, Vector2(sc, sc), 0.0, at) * Transform2D(0.0, Vector2(1.0, fl), 0.0, Vector2(0, -34)))
			cv.draw_colored_polygon(FLAME, EMBER)
			cv.draw_colored_polygon(FLAME_IN, PEACH)
	cv.draw_set_transform(base)
