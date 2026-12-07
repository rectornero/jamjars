extends RefCounted
## The far sky of the Marrow Country, drawn behind the whole field: a seasonal gradient, a pale sun or
## the goat-skull moon, slow clouds, dusk stars, a low-contrast silhouette line and seasonal motes.
## Cosmetic only and stateless: every position is a function of m.t_total and an index.
## Most of the canvas is covered by the plot and panels, so the interest sits in the gaps that show:
## the corner window between the two Neighbour strips (the sun), the band between the right-hand
## panels (the horizon), the corridor beside the plot and the strip under the top bar.

const W := 1280.0
const H := 720.0
const HORIZON := 404.0
const ORB := Vector2(563, 90)   # sun / moon: the corner window between the Neighbour strips
const MOON := Vector2(563, 99)
const N := 72                   # ambient particles

const C_INK := Color("#1d1024")
const C_SPECTRE := Color("#e6dcff")
const C_EMBER := Color("#ff9a3c")

# stops per season: sky top, upper, lower, horizon, far ground, near ground
const SKY := [
	[Color("#dccff0"), Color("#e9dcf2"), Color("#f3e0e8"), Color("#f7e3d7"), Color("#dcefd9"), Color("#bfe3c8")],
	[Color("#d0d6f6"), Color("#e2dcf5"), Color("#f7e4de"), Color("#fdeacb"), Color("#e6eec6"), Color("#cfe3b0")],
	[Color("#d6c2e4"), Color("#e9d2e2"), Color("#f5d9c8"), Color("#f9cfa8"), Color("#f0d7ba"), Color("#e2bd9b")],
	[Color("#c5cbeb"), Color("#d6d8f0"), Color("#e3e1f3"), Color("#ece8f5"), Color("#e9e8f5"), Color("#d6d7ec")],
]
const SKY_DUSK := [Color("#8a78c2"), Color("#b99bd2"), Color("#efb7b4"), Color("#ffc793"), Color("#bba8d4"), Color("#9c88c0")]
const DUSK_MIX := [0.72, 0.62, 0.6, 0.55, 0.8, 0.8]
const SKY_OVER := [Color("#c2cde7"), Color("#d9e0ef"), Color("#ecf0f6"), Color("#f8f9fc"), Color("#f1f4fa"), Color("#dbe3f0")]
const RIDGE_TINT := [Color("#c9a6dc"), Color("#bda8de"), Color("#c99cc6"), Color("#b3b0dc")]
const RIDGE_OVER := Color("#b4bfdb")
const RIDGE_DUSK := Color("#7f66b0")
const SUN := [Color("#fff3d6"), Color("#fff6cf"), Color("#ffe6c4"), Color("#ffffff")]
const SUN_RING := [Color("#ffcf9a"), Color("#ffc97a"), Color("#ffb877"), Color("#c3c8ee")]
const BONE := Color("#f6f1ff")
const SOCKET := Color("#7e68b0")
const PETALS := [Color("#f6b9d0"), Color("#e2b4ec"), Color("#fbd0c0")]
const LEAVES := [Color("#f0a45e"), Color("#dd7a66"), Color("#e9c46a"), Color("#b59ad6")]
const LAMP_COLS := [Color("#ff9a3c"), Color("#c9a6ff"), Color("#ff8fa3")]

# [x at t = 0, y, scale, px per second]; the first six ride the strip under the top bar
const CLOUDS := [
	[80.0, 92.0, 1.0, 7.0], [430.0, 106.0, 0.8, 9.0], [760.0, 72.0, 0.9, 6.0], [1010.0, 98.0, 1.15, 8.0],
	[1220.0, 76.0, 0.7, 10.0], [250.0, 74.0, 0.75, 6.5],
	[150.0, 210.0, 1.3, 5.0], [640.0, 262.0, 1.1, 4.0], [1090.0, 190.0, 1.4, 5.5], [900.0, 322.0, 0.9, 3.5],
]
# where particles live: the gaps that actually show, then one lane over the whole field
const LANES := [
	Rect2(-20, 44, 1320, 92), Rect2(514, 44, 100, 600), Rect2(528, 362, 760, 52),
	Rect2(-6, 44, 44, 600), Rect2(1242, 44, 44, 600), Rect2(-20, 44, 1320, 600),
]
const LANE_OF := [0, 1, 0, 2, 0, 1, 3, 0, 4, 2, 1, 5]

static var _built := false
static var _far := PackedVector2Array()
static var _near := PackedVector2Array()
static var _thin := PackedVector2Array()    # twigs, cross-bars, roof lines (pairs)
static var _thick := PackedVector2Array()   # trunks, posts (pairs)
static var _slab := PackedVector2Array()    # leaning headstones (pairs)
static var _rects: Array[Rect2] = []        # amp cabinets, the stage deck
static var _cones := PackedVector2Array()   # speaker cones
static var _lamps := PackedVector2Array()   # stage lamps
static var _stars := PackedVector2Array()
static var _horn_l := PackedVector2Array()
static var _horn_r := PackedVector2Array()
static var _q := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
static var _qc := PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE])
static var _nouv := PackedVector2Array()
static var _tri := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
static var _c: Array[Color] = [Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE]
static var _pu := PackedFloat32Array()
static var _pv := PackedFloat32Array()
static var _ps := PackedFloat32Array()
static var _ps2 := PackedFloat32Array()
static var _pph := PackedFloat32Array()
static var _psz := PackedFloat32Array()

static func _h(i: int, k: int) -> float:
	return fposmod(sin(float(i) * 12.9898 + float(k) * 78.233) * 43758.5453, 1.0)

static func _near_y(x: float) -> float:
	return HORIZON - (10.5 + 3.0 * sin(x * 0.011 + 1.3) + 2.2 * sin(x * 0.037 + 0.4))

static func _seg(arr: PackedVector2Array, a: Vector2, b: Vector2) -> void:
	arr.append(a)
	arr.append(b)

static func _tree(x: float, hgt: float, lean: float) -> void:
	var b := Vector2(x, _near_y(x) + 2.0)
	var top := b + Vector2(lean, -hgt)
	_seg(_thick, b, b.lerp(top, 0.62))
	_seg(_thin, b.lerp(top, 0.55), top)
	var k1 := b.lerp(top, 0.42)
	var k2 := b.lerp(top, 0.62)
	_seg(_thin, k1, k1 + Vector2(-hgt * 0.34, -hgt * 0.26))
	_seg(_thin, k1 + Vector2(-hgt * 0.34, -hgt * 0.26), k1 + Vector2(-hgt * 0.4, -hgt * 0.5))
	_seg(_thin, k2, k2 + Vector2(hgt * 0.36, -hgt * 0.2))
	_seg(_thin, k2 + Vector2(hgt * 0.36, -hgt * 0.2), k2 + Vector2(hgt * 0.34, -hgt * 0.42))
	_seg(_thin, b.lerp(top, 0.8), b.lerp(top, 0.8) + Vector2(-hgt * 0.2, -hgt * 0.16))

static func _cross(x: float, hgt: float, lean: float) -> void:
	var b := Vector2(x, _near_y(x) + 2.0)
	var top := b + Vector2(lean, -hgt)
	_seg(_thick, b, top)
	var mid := b.lerp(top, 0.66)
	var arm := (top - b).normalized().orthogonal() * hgt * 0.3
	_seg(_thick, mid - arm, mid + arm)

static func _stone(x: float, hgt: float, lean: float) -> void:
	var b := Vector2(x, _near_y(x) + 2.0)
	_seg(_slab, b, b + Vector2(lean, -hgt))

static func _amp(x: float, cabs: int) -> void:
	var y := _near_y(x + 6.0) + 2.0
	for c in cabs:
		_rects.append(Rect2(x, y - 8.0 * (c + 1), 12, 8.4))
		_cones.append(Vector2(x + 6.0, y - 8.0 * c - 4.0))
	_rects.append(Rect2(x + 1.0, y - 8.0 * cabs - 3.0, 10, 3.4))

static func _build() -> void:
	_built = true
	# far ridge: jagged teeth
	_far.append(Vector2(-20, HORIZON + 8))
	var x := -20.0
	var i := 0
	while x < W + 20.0:
		var hgt := 13.0 + _h(i, 1) * 5.0 + (9.0 * _h(i, 2) if i % 2 == 1 else 0.0)
		_far.append(Vector2(x, HORIZON - hgt))
		x += 15.0 + _h(i, 3) * 24.0
		i += 1
	_far.append(Vector2(W + 20, HORIZON - 14))
	_far.append(Vector2(W + 20, HORIZON + 8))
	# near ridge: rolling barrows
	_near.append(Vector2(-20, HORIZON + 8))
	x = -20.0
	while x <= W + 20.0:
		_near.append(Vector2(x, _near_y(x)))
		x += 20.0
	_near.append(Vector2(W + 20, HORIZON + 8))
	# what stands on it (only where the band between the panels shows it)
	_cross(594, 13, 3)
	_tree(640, 17, 2)
	_cross(668, 10, -2)
	_stone(681, 8, 1.5)
	_cross(695, 12, 3)
	_stone(712, 7, -2)
	_amp(770, 2)
	_amp(783, 2)
	_amp(796, 1)
	_tree(846, 14, -3)
	_stone(872, 8, 2)
	# the gig stage: deck, posts, a pitched roof and three lamps
	var sx := 905.0
	var sy := _near_y(sx + 22.0) + 2.0
	_rects.append(Rect2(sx - 3, sy - 4, 50, 4.4))
	_seg(_thick, Vector2(sx, sy), Vector2(sx, sy - 16))
	_seg(_thick, Vector2(sx + 44, sy), Vector2(sx + 44, sy - 16))
	_seg(_thick, Vector2(sx - 3, sy - 15), Vector2(sx + 47, sy - 15))
	_seg(_thin, Vector2(sx - 3, sy - 15), Vector2(sx + 22, sy - 21))
	_seg(_thin, Vector2(sx + 22, sy - 21), Vector2(sx + 47, sy - 15))
	for k in 3:
		_lamps.append(Vector2(sx + 10 + k * 12, sy - 12))
	_amp(sx - 18, 1)
	_amp(sx + 52, 1)
	_cross(1002, 11, -3)
	_stone(1016, 7, 1)
	_tree(1050, 12, 3)
	_cross(1082, 9, 2)
	_stone(1094, 8, -2)
	_cross(1108, 12, -1)
	_stone(1123, 6, 2)
	_cross(1138, 9, 4)
	_tree(1176, 18, -2)
	_stone(1204, 8, -1.5)
	_cross(1222, 11, 2)
	_tree(20, 15, 2)
	_cross(1262, 11, -2)
	# dusk stars, set in the gaps that show
	for p in [Vector2(532, 76), Vector2(593, 73), Vector2(542, 121), Vector2(599, 116), Vector2(527, 100)]:
		_stars.append(p)
	for k in 10:
		_stars.append(Vector2(626 + k * 66 + _h(k, 5) * 30, 59 + _h(k, 6) * 11))
	for k in 7:
		_stars.append(Vector2(44 + k * 70 + _h(k, 7) * 30, 59 + _h(k, 8) * 7))
	for k in 6:
		_stars.append(Vector2(586 + _h(k, 9) * 17, 140 + k * 38 + _h(k, 10) * 20))
	for k in 4:
		_stars.append(Vector2(15 + _h(k, 11) * 12, 80 + k * 70 + _h(k, 12) * 30))
		_stars.append(Vector2(1257 + _h(k, 13) * 10, 84 + k * 68 + _h(k, 14) * 30))
	for k in 5:
		_stars.append(Vector2(640 + k * 128 + _h(k, 15) * 40, 383 + _h(k, 16) * 4))
	# the goat-skull moon's horns
	for p in [Vector2(-7, -9), Vector2(-12, -16), Vector2(-18, -20), Vector2(-24, -19), Vector2(-27, -14), Vector2(-26, -8)]:
		_horn_l.append(MOON + p)
		_horn_r.append(MOON + Vector2(-p.x, p.y))
	for k in N:
		_pu.append(_h(k, 21))
		_pv.append(_h(k, 22))
		_ps.append(_h(k, 23))
		_ps2.append(_h(k, 24))
		_pph.append(_h(k, 25) * TAU)
		_psz.append(_h(k, 26))

static func _grad(cv: CanvasItem, y0: float, y1: float, c0: Color, c1: Color) -> void:
	_q[0] = Vector2(-20, y0)
	_q[1] = Vector2(W + 20, y0)
	_q[2] = Vector2(W + 20, y1)
	_q[3] = Vector2(-20, y1)
	_qc[0] = c0
	_qc[1] = c0
	_qc[2] = c1
	_qc[3] = c1
	cv.draw_primitive(_q, _qc, _nouv)

static func _kite(cv: CanvasItem, p: Vector2, ay: Vector2, ax: Vector2, col: Color) -> void:
	_q[0] = p - ay
	_q[1] = p + ax
	_q[2] = p + ay * 0.8
	_q[3] = p - ax
	_qc[0] = col
	_qc[1] = col
	_qc[2] = col
	_qc[3] = col
	cv.draw_primitive(_q, _qc, _nouv)

## Where particle (u, v) of a lane is at time t: x, y and an edge fade so the wrap never pops.
static func _flow(r: Rect2, u: float, v: float, vx: float, vy: float, wob: float, ph: float, t: float) -> Vector3:
	var kx := minf(1.0, r.size.x / 420.0)
	var ky := minf(1.0, r.size.y / 320.0)
	var fx := fposmod(u + (vx * kx * t + sin(t * 0.7 + ph) * wob) / r.size.x, 1.0)
	var fy := fposmod(v + vy * ky * t / r.size.y, 1.0)
	var a := clampf(minf(minf(fx, 1.0 - fx), minf(fy, 1.0 - fy)) * 10.0, 0.0, 1.0)
	return Vector3(r.position.x + fx * r.size.x, r.position.y + fy * r.size.y, a)

## Opaque and close to the sky's own tone, so overlapping puffs never show.
static func _clouds(cv: CanvasItem, sky: Color, t: float, dusk: bool, over: bool) -> void:
	var ccol := sky.lerp(Color("#ffd9c9") if dusk else Color.WHITE, 0.6 if dusk else 0.72)
	var nc := 6 if over else CLOUDS.size()
	for k in nc:
		var cl: Array = CLOUDS[k]
		var s: float = cl[2]
		var cx: float = fposmod(float(cl[0]) + float(cl[3]) * t * (0.4 if over else 1.0) + 140.0, W + 280.0) - 140.0
		var cy: float = cl[1]
		cv.draw_circle(Vector2(cx - 24 * s, cy), 9 * s, ccol)
		cv.draw_circle(Vector2(cx - 4 * s, cy - 5 * s), 14 * s, ccol)
		cv.draw_circle(Vector2(cx + 17 * s, cy - 1 * s), 10 * s, ccol)
		cv.draw_rect(Rect2(cx - 24 * s, cy, 41 * s, 9 * s), ccol)

static func draw(cv: CanvasItem, m) -> void:
	if not _built:
		_build()
	var still: bool = m.reduce_motion
	var t: float = 0.0 if still else float(m.t_total)
	var si := 0
	var gest := 0
	var over := false
	if m.g != null:
		@warning_ignore("integer_division")
		si = clampi((int(m.g.day) - 1) * 4 / 40, 0, 3)
		gest = clampi(int(m.g.gestures_today), 0, 3)
		over = bool(m.g.over)
	var dusk := gest >= 3 and not over
	var night := dusk or over

	# ---- sky and far ground
	var c := _c
	for k in 6:
		var base: Color = SKY_OVER[k] if over else SKY[si][k]
		if dusk:
			base = base.lerp(SKY_DUSK[k], DUSK_MIX[k])
		c[k] = base
	_grad(cv, -20, 180, c[0], c[1])
	_grad(cv, 180, 320, c[1], c[2])
	_grad(cv, 320, HORIZON, c[2], c[3])
	_grad(cv, HORIZON, H + 20, c[4], c[5])
	if str(m.screen) == "title":
		return   # the title paints its own scene over this

	# ---- stars at dusk, ice glints after the Long Frost
	if night:
		var scol := Color("#aab4e4") if over else Color(1.0, 0.98, 0.93)
		for k in _stars.size():
			var tw := 0.8 if still else 0.35 + 0.65 * (0.5 + 0.5 * sin(t * (1.1 + 1.7 * _ps[k]) + _pph[k]))
			var sp := _stars[k]
			cv.draw_circle(sp, 1.0 + 0.9 * _psz[k], Color(scol, tw))
			if k % 4 == 0:
				var l := 3.0 + 2.5 * tw
				cv.draw_line(sp - Vector2(l, 0), sp + Vector2(l, 0), Color(scol, tw * 0.7), 1.0)
				cv.draw_line(sp - Vector2(0, l), sp + Vector2(0, l), Color(scol, tw * 0.7), 1.0)

	# ---- the sun, or the goat-skull moon (after the Long Frost it hangs in front of the thin cloud)
	if over:
		_clouds(cv, c[1], t, false, true)
	if night:
		var halo := Color("#aab6e2") if over else C_SPECTRE
		cv.draw_circle(MOON, 30, Color(halo, 0.2 if over else 0.13))
		cv.draw_circle(MOON, 22, Color(halo, 0.3 if over else 0.2))
		if over:
			cv.draw_arc(MOON, 34, 0, TAU, 40, Color(1, 1, 1, 0.75), 1.5)
		cv.draw_polyline(_horn_l, BONE, 3.4)
		cv.draw_polyline(_horn_r, BONE, 3.4)
		_q[0] = MOON + Vector2(-8, 6)
		_q[1] = MOON + Vector2(8, 6)
		_q[2] = MOON + Vector2(3.5, 20)
		_q[3] = MOON + Vector2(-3.5, 20)
		_qc[0] = BONE
		_qc[1] = BONE
		_qc[2] = BONE
		_qc[3] = BONE
		cv.draw_primitive(_q, _qc, _nouv)
		cv.draw_circle(MOON, 13, BONE)
		var sock := Color("#8f9cc8") if over else SOCKET
		cv.draw_circle(MOON + Vector2(-5.2, 0.5), 3.2, sock)
		cv.draw_circle(MOON + Vector2(5.2, 0.5), 3.2, sock)
		cv.draw_line(MOON + Vector2(-1.5, 13), MOON + Vector2(-1.5, 17), sock, 1.2)
		cv.draw_line(MOON + Vector2(1.5, 13), MOON + Vector2(1.5, 17), sock, 1.2)
	else:
		var sp2 := ORB + Vector2(0, gest * 5.0)
		var sun: Color = SUN[si]
		var ring: Color = SUN_RING[si]
		cv.draw_circle(sp2, 30, Color(sun, 0.22))
		cv.draw_circle(sp2, 23, Color(sun, 0.34))
		if si == 3:
			cv.draw_arc(sp2, 28, 0, TAU, 36, Color(1, 1, 1, 0.8), 1.5)
			cv.draw_circle(sp2, 11, sun)
			cv.draw_arc(sp2, 11, 0, TAU, 28, ring, 1.5)
		else:
			for k in 8:
				var ang := float(k) / 8.0 * TAU + t * 0.07
				var dir := Vector2.from_angle(ang)
				cv.draw_line(sp2 + dir * 19.0, sp2 + dir * (25.0 if k % 2 == 0 else 22.5), Color(ring, 0.9), 2.0)
			cv.draw_circle(sp2, 14, sun)
			cv.draw_arc(sp2, 14, 0, TAU, 32, ring, 2.0)

	if not over:
		_clouds(cv, c[1], t, dusk, false)

	# ---- the Marrow Country along the horizon
	var tint: Color = RIDGE_OVER if over else RIDGE_TINT[si]
	if dusk:
		tint = tint.lerp(RIDGE_DUSK, 0.6)
	var far_col := c[3].lerp(tint, 0.4)
	var near_col := tint.lerp(C_INK, 0.1)
	if si == 3 or over:
		near_col = tint.lerp(Color.WHITE, 0.12)
	cv.draw_colored_polygon(_far, far_col)
	if dusk:
		# the stage lights come on at dusk
		for k in _lamps.size():
			var lp := _lamps[k]
			var sway := 0.0 if still else sin(t * 0.6 + k * 2.1) * 5.0
			var bc: Color = LAMP_COLS[k]
			_tri[0] = lp
			_tri[1] = lp + Vector2(-5 + sway, -26)
			_tri[2] = lp + Vector2(5 + sway, -26)
			cv.draw_colored_polygon(_tri, Color(bc, 0.22))
	cv.draw_colored_polygon(_near, near_col)
	cv.draw_multiline(_slab, near_col, 6.0)
	cv.draw_multiline(_thick, near_col, 2.6)
	cv.draw_multiline(_thin, near_col, 1.5)
	for r in _rects:
		cv.draw_rect(r, near_col)
	for p in _cones:
		cv.draw_circle(p, 2.5, far_col)
	for k in _lamps.size():
		var lcol: Color = LAMP_COLS[k] if dusk else far_col
		cv.draw_circle(_lamps[k], 1.8, lcol)

	# ---- seasonal motes
	var n := N / 2 if over else N
	for i in n:
		var r: Rect2 = LANES[LANE_OF[i % 12]]
		var u := _pu[i]
		var v := _pv[i]
		var s1 := _ps[i]
		var s2 := _ps2[i]
		var ph := _pph[i]
		var sz := _psz[i]
		if over:
			# the Long Frost: a few slow flakes hanging in the air
			var f := _flow(r, u, v, -3.0 - 4.0 * s1, 7.0 + 9.0 * s2, 4.0, ph, t)
			cv.draw_circle(Vector2(f.x + 0.8, f.y + 0.8), 1.4 + 1.4 * sz, Color(0.62, 0.68, 0.86, 0.35 * f.z))
			cv.draw_circle(Vector2(f.x, f.y), 1.4 + 1.4 * sz, Color(1, 1, 1, 0.95 * f.z))
		elif si == 0:
			if i % 3 == 0:
				var f := _flow(r, u, v, 14.0 + 16.0 * s1, 14.0 + 16.0 * s2, 10.0, ph, t)
				var ay := Vector2.from_angle(t * (0.7 + s1) + ph) * (4.0 + 2.5 * sz)
				var ax := ay.orthogonal() * (0.25 + 0.4 * absf(cos(t * 1.7 + ph)))
				var pc: Color = PETALS[i % 3]
				_kite(cv, Vector2(f.x, f.y), ay, ax, Color(pc, 0.95 * f.z))
			else:
				var f := _flow(r, u, v, 5.0 + 9.0 * s1, -3.0 - 7.0 * s2, 6.0, ph, t)
				cv.draw_circle(Vector2(f.x, f.y), 1.3 + 1.2 * sz, Color(1.0, 0.86, 0.5, 0.9 * f.z))
		elif si == 1:
			if i % 4 == 0:
				var f := _flow(r, u, v, 4.0 + 6.0 * s1, -2.0 - 4.0 * s2, 6.0, ph, t)
				cv.draw_circle(Vector2(f.x, f.y), 1.2 + 1.0 * sz, Color(1.0, 0.95, 0.8, 0.9 * f.z))
			else:
				var home := r.position + Vector2(u, v) * r.size
				var p := home + Vector2(sin(t * (0.45 + 0.5 * s1) + ph) * 20.0, cos(t * (0.4 + 0.5 * s2) + ph * 1.7) * 11.0)
				var blink := 0.8 if still else 0.2 + 0.8 * pow(0.5 + 0.5 * sin(t * (1.4 + 1.8 * s1) + ph * 3.0), 2.0)
				cv.draw_circle(p, 5.5 + 2.0 * sz, Color(1.0, 0.72, 0.3, (0.34 if dusk else 0.24) * blink))
				cv.draw_circle(p, 1.7, Color(1.0, 0.95, 0.66, blink) if dusk else Color(1.0, 0.66, 0.2, 0.35 + 0.65 * blink))
		elif si == 2:
			var f := _flow(r, u, v, 16.0 + 26.0 * s1, 22.0 + 26.0 * s2, 14.0, ph, t)
			var ay := Vector2.from_angle(t * (1.0 + 1.4 * s1) + ph) * (4.5 + 3.0 * sz)
			var ax := ay.orthogonal() * (0.25 + 0.35 * absf(cos(t * 2.1 + ph)))
			var lc: Color = LEAVES[i % 4]
			_kite(cv, Vector2(f.x, f.y), ay, ax, Color(lc, 0.95 * f.z))
		else:
			var f := _flow(r, u, v, -5.0 - 12.0 * s1, 20.0 + 28.0 * s2, 5.0, ph, t)
			var rad := 1.2 + 1.6 * sz
			if sz > 0.45:
				cv.draw_circle(Vector2(f.x + 0.8, f.y + 0.9), rad, Color(0.6, 0.62, 0.84, 0.35 * f.z))
			cv.draw_circle(Vector2(f.x, f.y), rad, Color(1, 1, 1, (0.75 + 0.25 * sz) * f.z))
