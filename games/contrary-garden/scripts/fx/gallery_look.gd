extends RefCounted
const LetT := preload("res://scripts/ui/lettering.gd")  # fonts + metal lettering (type thread)
## The Year's Gallery: a metal gig crossed with a village flower show.
## Pastel spotlights with dust in the beams, bunting, stage boards, a riser and a rosette for the
## best plant, engraved plaques, and the best plant's painted sheet in a thorn-and-rivet frame.
## Cosmetic only and stateless: everything is derived from `m.t_total`, `t0` and the plant list.

const D := preload("res://scripts/data.gd")
const GardenT := preload("res://scripts/garden.gd")

const INK := Color("#1d1024")
const LAV := Color("#e9dcf2")
const PEACH := Color("#f7e3d7")
const MINT := Color("#bfe3c8")
const LILAC := Color("#c9a6dc")
const SPECTRE := Color("#e6dcff")
const BLOOD := Color("#c2243b")
const EMBER := Color("#ff9a3c")
const NIGHT := Color("#2c1a3a")
const DUSK := Color("#140b1a")
const PITCH := Color("#0d0712")
const PALE := Color("#f1d6ff")
const MUTED := Color("#cbb8d6")

const FLOOR_BACK := 566.0
const FLOOR_FRONT := 640.0
const FEET := 608.0
const RISER_TOP := 590.0
const SHEET := Rect2(451, 104, 378, 252)
const FRAME := Rect2(441, 94, 398, 272)
const SPACING := 240.0
const OFFS := [0.0, -1.0, 1.0, -2.0, 2.0]
const BEAM_COLS := [LAV, MINT, LILAC, SPECTRE]
const BUNT_COLS := [LAV, PEACH, MINT, LILAC, SPECTRE]

static var _built := false
static var _qp := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
static var _qc := PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE])
static var _tp := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
static var _tc := PackedColorArray([Color.WHITE])
static var _nouv := PackedVector2Array()
static var _petal := PackedVector2Array()
static var _tail := PackedVector2Array()
static var _star := PackedVector2Array()
static var _seams := PackedVector2Array()
static var _thorn := PackedVector2Array()
static var _rivet := PackedVector2Array()
static var _rope_l := PackedVector2Array()
static var _rope_r := PackedVector2Array()
static var _drape := PackedVector2Array()
# per-frame scratch for the beams (no allocation)
static var _b_top := PackedVector2Array()
static var _b_bot := PackedVector2Array()
static var _b_hw := PackedFloat32Array()
static var _b_lit := PackedFloat32Array()
static var _b_col := PackedColorArray()
# per-opening cache
static var _k_t0 := -1.0e9
static var _k_n := -1
static var _tally := ""
static var _names: Array = []
static var _name_fs: Array = []
static var _name_w: Array = []
static var _xs: Array = []
static var _petal_col := Color.WHITE

static func _build() -> void:
	_built = true
	_petal = PackedVector2Array([Vector2(0, -6), Vector2(3.2, -2.6), Vector2(3.6, 1.6), Vector2(0, 6), Vector2(-3.6, 1.6), Vector2(-3.2, -2.6)])
	_tail = PackedVector2Array([Vector2(-5, 0), Vector2(5, 0), Vector2(6, 30), Vector2(0, 24), Vector2(-6, 30)])
	for j in 10:
		var a := -PI / 2.0 + TAU * j / 10.0
		_star.append(Vector2(cos(a), sin(a)) * (6.5 if j % 2 == 0 else 2.8))
	for k in range(-10, 11):
		var xf := 640.0 + k * 84.0
		_seams.append(Vector2(640.0 + (xf - 640.0) * 0.8, FLOOR_BACK))
		_seams.append(Vector2(xf, FLOOR_FRONT))
	# thorns run clockwise round the frame, like a bramble
	var r := FRAME
	var nx := 9
	for k in nx:
		var h := 13.0 if k % 2 == 0 else 8.0
		var x := r.position.x + 28.0 + (r.size.x - 56.0) * k / (nx - 1)
		_thorn.append(Vector2(x - 6, r.position.y + 1)); _thorn.append(Vector2(x + 6, r.position.y + 1)); _thorn.append(Vector2(x + 6, r.position.y - h))
		var xb := r.end.x - 28.0 - (r.size.x - 56.0) * k / (nx - 1)
		_thorn.append(Vector2(xb + 6, r.end.y - 1)); _thorn.append(Vector2(xb - 6, r.end.y - 1)); _thorn.append(Vector2(xb - 6, r.end.y + h))
	var ny := 6
	for k in ny:
		var h2 := 13.0 if k % 2 == 0 else 8.0
		var y := r.position.y + 28.0 + (r.size.y - 56.0) * k / (ny - 1)
		_thorn.append(Vector2(r.end.x - 1, y - 6)); _thorn.append(Vector2(r.end.x - 1, y + 6)); _thorn.append(Vector2(r.end.x + h2, y + 6))
		var yb := r.end.y - 28.0 - (r.size.y - 56.0) * k / (ny - 1)
		_thorn.append(Vector2(r.position.x + 1, yb + 6)); _thorn.append(Vector2(r.position.x + 1, yb - 6)); _thorn.append(Vector2(r.position.x - h2, yb - 6))
	# rivets: four corners first (they carry the glints), then along the sides
	var c := r.grow(-5.0)
	_rivet.append(c.position); _rivet.append(Vector2(c.end.x, c.position.y)); _rivet.append(c.end); _rivet.append(Vector2(c.position.x, c.end.y))
	for f in [0.25, 0.5, 0.75]:
		_rivet.append(Vector2(c.position.x + c.size.x * f, c.position.y))
		_rivet.append(Vector2(c.position.x + c.size.x * f, c.end.y))
	_rivet.append(Vector2(c.position.x, c.position.y + c.size.y * 0.5))
	_rivet.append(Vector2(c.end.x, c.position.y + c.size.y * 0.5))
	# bunting ropes, sagging from the top corners of the screen to the frame
	var segs := 10
	for k in segs + 1:
		var s := float(k) / segs
		var sag := 44.0 * 4.0 * s * (1.0 - s)
		var p := Vector2(-14.0, 96.0).lerp(Vector2(r.position.x + 2.0, r.position.y + 8.0), s) + Vector2(0, sag)
		_rope_l.append(p)
		_rope_r.append(Vector2(1280.0 - p.x, p.y))
	# back-wall drape folds: (x, width)
	for k in 9:
		_drape.append(Vector2(k * 152.0 - 30.0 + _h(k * 5.3) * 40.0, 70.0 + _h(k * 2.9) * 60.0))
	_b_top.resize(7); _b_bot.resize(7); _b_hw.resize(7); _b_lit.resize(7); _b_col.resize(7)

static func _h(i: float) -> float:
	return fposmod(sin(i * 127.1 + 311.7) * 43758.5453, 1.0)

static func _seg(e: float, a: float, b: float) -> float:
	return clampf((e - a) / (b - a), 0.0, 1.0)

static func _out3(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return 1.0 - pow(1.0 - x, 3.0)

static func _back(x: float) -> float:
	x = clampf(x, 0.0, 1.0)
	return 1.0 + 2.70158 * pow(x - 1.0, 3.0) + 1.70158 * pow(x - 1.0, 2.0)

## A lamp warming up: a ramp with two quick dips.
static func _lamp(x: float) -> float:
	if x <= 0.0:
		return 0.0
	if x >= 0.5:
		return 1.0
	var blink := 0.35 if (x > 0.10 and x < 0.16) or (x > 0.25 and x < 0.29) else 1.0
	return clampf(x / 0.3, 0.0, 1.0) * blink

static func _q(gc: CanvasItem, a: Vector2, b: Vector2, c: Vector2, d: Vector2, ca: Color, cb: Color, cc: Color, cd: Color) -> void:
	_qp[0] = a; _qp[1] = b; _qp[2] = c; _qp[3] = d
	_qc[0] = ca; _qc[1] = cb; _qc[2] = cc; _qc[3] = cd
	gc.draw_primitive(_qp, _qc, _nouv)

static func _tri(gc: CanvasItem, a: Vector2, b: Vector2, c: Vector2, col: Color) -> void:
	_tp[0] = a; _tp[1] = b; _tp[2] = c
	_tc[0] = col
	gc.draw_primitive(_tp, _tc, _nouv)

static func _ell(gc: CanvasItem, c: Vector2, rx: float, ry: float, col: Color) -> void:
	gc.draw_set_transform(c, 0.0, Vector2(1.0, ry / rx))
	gc.draw_circle(Vector2.ZERO, rx, col)
	gc.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## A four-point glint.
static func _glint(gc: CanvasItem, p: Vector2, s: float, col: Color) -> void:
	if s < 0.6 or col.a < 0.02:
		return
	var w := s * 0.16
	_q(gc, p + Vector2(-s, 0), p + Vector2(0, -w), p + Vector2(s, 0), p + Vector2(0, w), col, col, col, col)
	_q(gc, p + Vector2(0, -s), p + Vector2(w, 0), p + Vector2(0, s), p + Vector2(-w, 0), col, col, col, col)
	gc.draw_circle(p, s * 0.2, Color(1, 1, 1, col.a))

static func _ctext(gc: CanvasItem, font: Font, cx: float, y: float, s: String, fs: int, col: Color) -> void:
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	gc.draw_string(font, Vector2(cx - w / 2.0, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

static func _plural(k: int, one: String, many: String) -> String:
	return "%d %s" % [k, one if k == 1 else many]

## Everything that only changes when the gallery opens: the tally, the plaque names, the slots.
static func _prep(m, plants: Array, n: int, t0: float) -> void:
	_k_t0 = t0
	_k_n = n
	var finals := 0
	var wild := 0
	var bloom := 0
	var scars := 0
	_names.clear(); _name_fs.clear(); _name_w.clear(); _xs.clear()
	var mean := 0.0
	for i in n:
		mean += OFFS[i] / n
	var rocker: Font = m.rocker
	for i in n:
		var c: Dictionary = plants[i]
		if c.form in ["AF", "BF"]:
			finals += 1
		elif c.form == "W":
			wild += 1
		elif c.form == "BL":
			bloom += 1
		scars += int(c.get("scars", 0))
		var nm: String = GardenT.form_name(c)
		var fs := 16 if i == 0 else 15
		var w := rocker.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var room := SPACING - 10.0 - 34.0 - mini(int(c.get("scars", 0)), 3) * 7.0
		while w > room and fs > 10:
			fs -= 1
			w = rocker.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		_names.append(nm); _name_fs.append(fs); _name_w.append(w)
		_xs.append(640.0 + (OFFS[i] - mean) * SPACING)
	# how many are alive in the whole garden (the stage only holds the grandest five)
	var alive := n
	var gg = m.get("g")
	if gg != null:
		var k := 0
		for c in gg.cells:
			if c.type == "plant":
				k += 1
		alive = maxi(n, k)
	var body: Font = m.body
	var sep := "  ·  " if body.has_char(0xB7) else "  -  "
	var parts: Array = []
	parts.append(_plural(n, "survivor", "survivors") if alive == n else "%d of %d survivors" % [n, alive])
	if finals > 0:
		parts.append(_plural(finals, "final form", "final forms"))
	if wild > 0:
		parts.append("%d wild" % wild)
	if bloom > 0:
		parts.append("%d in bloom" % bloom)
	parts.append("no scars" if scars == 0 else _plural(scars, "scar", "scars"))
	_tally = sep.join(PackedStringArray(parts))
	var pc: Color = D.SPECIES[plants[0].species].petal
	if pc.get_luminance() < 0.3:
		pc = pc.lerp(SPECTRE, 0.5)   # dark petals would vanish against the night
	_petal_col = pc

static func draw(gc: CanvasItem, m, plants: Array, t0: float) -> void:
	var n: int = mini(plants.size(), 5)
	if n <= 0:
		return
	if not _built:
		_build()
	if _k_t0 != t0 or _k_n != n:
		_prep(m, plants, n, t0)
	var still: bool = m.reduce_motion
	var t: float = 0.0 if still else float(m.t_total)
	var e: float = 99.0 if still else maxf(0.0, float(m.t_total) - t0)
	var bx: float = _xs[0]
	var t_best := 0.45 + (n - 1) * 0.17

	# 1. the night, and the drape folds on the back wall
	_q(gc, Vector2(0, 0), Vector2(1280, 0), Vector2(1280, 330), Vector2(0, 330), NIGHT, NIGHT, DUSK, DUSK)
	_q(gc, Vector2(0, 330), Vector2(1280, 330), Vector2(1280, FLOOR_BACK), Vector2(0, FLOOR_BACK), DUSK, DUSK, PITCH, PITCH)
	var fold := Color(LILAC, 0.055)
	var fold0 := Color(LILAC, 0.0)
	for k in _drape.size():
		var dx := _drape[k].x
		var dw := _drape[k].y
		_q(gc, Vector2(dx, 0), Vector2(dx + dw, 0), Vector2(dx + dw, FLOOR_BACK), Vector2(dx, FLOOR_BACK), fold0, fold, fold0, fold0)

	# 2. stage boards
	var board_back := Color("#22142d")
	var board_front := Color("#402a56")
	_q(gc, Vector2(0, FLOOR_BACK), Vector2(1280, FLOOR_BACK), Vector2(1280, FLOOR_FRONT), Vector2(0, FLOOR_FRONT), board_back, board_back, board_front, board_front)
	gc.draw_multiline(_seams, Color(INK, 0.7), 1.5)
	gc.draw_line(Vector2(0, FLOOR_BACK + 0.5), Vector2(1280, FLOOR_BACK + 0.5), Color(LILAC, 0.22), 1.0)
	var sh0 := Color(PALE, 0.0)
	var sh1 := Color(PALE, 0.085)
	_q(gc, Vector2(0, 616), Vector2(1280, 616), Vector2(1280, FLOOR_FRONT), Vector2(0, FLOOR_FRONT), sh0, sh0, sh1, sh1)
	# a slow sheen sliding across the boards
	var gx := 420.0 if still else fposmod(t * 70.0, 1900.0) - 300.0
	var gl := Color(PALE, 0.06)
	_q(gc, Vector2(gx + 60, FLOOR_BACK), Vector2(gx + 130, FLOOR_BACK), Vector2(gx + 70, FLOOR_FRONT), Vector2(gx - 30, FLOOR_FRONT), sh0, gl, gl, sh0)
	_q(gc, Vector2(gx + 130, FLOOR_BACK), Vector2(gx + 170, FLOOR_BACK), Vector2(gx + 120, FLOOR_FRONT), Vector2(gx + 70, FLOOR_FRONT), gl, sh0, sh0, gl)

	# 3. spotlights: one per plant, plus two crossing on the best
	var nb := 0
	for i in n:
		var px: float = _xs[i]
		var sw := 0.0 if still else sin(t * 0.45 + i * 1.9) * 6.0
		var feet := RISER_TOP if i == 0 else FEET
		_b_top[nb] = Vector2(640.0 + (px - 640.0) * 0.5, -30.0)
		_b_bot[nb] = Vector2(px + sw, feet + 4.0)
		_b_hw[nb] = 106.0 if i == 0 else 82.0
		_b_col[nb] = PEACH if i == 0 else BEAM_COLS[(i - 1) % 4]
		_b_lit[nb] = _lamp(e - (0.05 + 0.08 * (n - 1 - i))) * (1.0 if still else 0.93 + 0.07 * sin(t * 0.9 + i * 2.3))
		nb += 1
	for s in 2:
		var sd := -1.0 if s == 0 else 1.0
		var sw2 := 0.0 if still else sin(t * 0.38 + s * 2.6) * 9.0 * sd
		_b_top[nb] = Vector2(bx + sd * 430.0, -30.0)
		_b_bot[nb] = Vector2(bx + sw2, RISER_TOP + 4.0)
		_b_hw[nb] = 58.0
		_b_col[nb] = LAV if s == 0 else SPECTRE
		_b_lit[nb] = _lamp(e - (t_best - 0.15 + s * 0.09)) * 0.7
		nb += 1
	for b in nb:
		var lit := _b_lit[b]
		if lit <= 0.01:
			continue
		var tp := _b_top[b]
		var bt := _b_bot[b]
		var hw := _b_hw[b]
		var col := _b_col[b]
		var c0 := Color(col, 0.0)
		# soft halo, then a brighter core: both fade towards the floor
		_q(gc, tp + Vector2(-20, 0), tp + Vector2(20, 0), bt + Vector2(hw, 0), bt + Vector2(-hw, 0), Color(col, 0.11 * lit), Color(col, 0.11 * lit), Color(col, 0.035 * lit), Color(col, 0.035 * lit))
		_q(gc, tp + Vector2(-9, 0), tp + Vector2(9, 0), bt + Vector2(hw * 0.6, 0), bt + Vector2(-hw * 0.6, 0), Color(col, 0.17 * lit), Color(col, 0.17 * lit), c0, c0)
		# the pool of light on the boards
		_ell(gc, bt, hw, 15.0, Color(col, 0.09 * lit))
		_ell(gc, bt, hw * 0.6, 9.0, Color(col, 0.10 * lit))

	# 4. bunting
	_bunting(gc, _rope_l, t, still, 0.0)
	_bunting(gc, _rope_r, t, still, 2.1)

	# 5. the best plant's painted sheet, in its thorn-and-rivet frame
	var best: Dictionary = plants[0]
	_sheet(gc, m, best, e, t, still)

	# 6. petals falling behind the plants
	var pa := _seg(e, 0.5, 1.6)
	_petals(gc, 0, 16, t, pa)

	# 7. riser, contact shadows, the plants (the best last, on top)
	_ell(gc, Vector2(bx, RISER_TOP + 44.0), 116.0, 8.0, Color(PITCH, 0.6))
	var r_top := NIGHT.lerp(LILAC, 0.42)
	var r_face := NIGHT.lerp(LILAC, 0.2)
	_q(gc, Vector2(bx - 80, RISER_TOP - 5), Vector2(bx + 80, RISER_TOP - 5), Vector2(bx + 94, RISER_TOP + 8), Vector2(bx - 94, RISER_TOP + 8), r_top.darkened(0.25), r_top.darkened(0.25), r_top, r_top)
	_q(gc, Vector2(bx - 94, RISER_TOP + 8), Vector2(bx + 94, RISER_TOP + 8), Vector2(bx + 94, RISER_TOP + 42), Vector2(bx - 94, RISER_TOP + 42), r_face, r_face, INK, INK)
	gc.draw_line(Vector2(bx - 94, RISER_TOP + 8.5), Vector2(bx + 94, RISER_TOP + 8.5), Color(PEACH, 0.75), 1.5)
	gc.draw_rect(Rect2(bx - 94, RISER_TOP + 8, 188, 34), Color(INK, 0.9), false, 1.5)
	var bis := _seg(e, t_best + 0.3, t_best + 0.65)
	if bis > 0.0:
		_ctext(gc, m.rocker, bx + 8.0, RISER_TOP + 31.0, "BEST IN SHOW", 15, Color(EMBER, bis))
	var keep = m.cv
	m.cv = gc
	for k in n:
		var i := n - 1 - k   # arrival order: the least grand first, the best last
		var c: Dictionary = plants[i]
		var px: float = _xs[i]
		var feet := RISER_TOP if i == 0 else FEET
		var st := 0.45 + k * 0.17
		var p := _seg(e, st, st + 0.42)
		if p <= 0.02:
			continue
		var sc := (1.9 if i == 0 else 1.6) * maxf(0.06, _back(p))
		var drop := (1.0 - _out3(p)) * -30.0
		var sh := _out3(p)
		_ell(gc, Vector2(px, feet + 2.0), (64.0 if i == 0 else 56.0) * sh, 9.0, Color(PITCH, 0.3 * sh))
		_ell(gc, Vector2(px, feet + 1.0), (40.0 if i == 0 else 34.0) * sh, 5.0, Color(PITCH, 0.55 * sh))
		var sway := 0.0 if still else sin(t * 1.6 + i * 1.3) * 0.04
		m._draw_plant(Vector2(px, feet + drop), c, sc, sway)
		gc.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# a puff of stage dust as it lands
		var x := (e - (st + 0.24)) / 0.55
		if x > 0.0 and x < 1.0:
			var o := _out3(x)
			for j in 7:
				var a := PI * (0.06 + 0.88 * j / 6.0)
				var d := 30.0 + 44.0 * _h(j * 3.3 + i)
				gc.draw_circle(Vector2(px + cos(a) * d * o, feet - sin(a) * 12.0 * o - 2.0), (2.0 + 3.0 * _h(j * 1.7 + i)) * (1.0 - x * 0.6), Color(PEACH if j % 2 == 0 else LILAC, 0.5 * (1.0 - x)))
	m.cv = keep

	# 8. the lip of the stage, the apron and the plaques
	var lip := NIGHT.lerp(LILAC, 0.34)
	gc.draw_rect(Rect2(0, FLOOR_FRONT, 1280, 7), lip)
	gc.draw_line(Vector2(0, FLOOR_FRONT + 0.5), Vector2(1280, FLOOR_FRONT + 0.5), Color(LILAC, 0.8), 1.0)
	_q(gc, Vector2(0, FLOOR_FRONT + 7), Vector2(1280, FLOOR_FRONT + 7), Vector2(1280, 720), Vector2(0, 720), INK, INK, PITCH, PITCH)
	for k in 16:
		gc.draw_rect(Rect2(38.0 + k * 80.0, FLOOR_FRONT + 2.0, 4.0, 3.0), Color(PEACH, 0.7))
	var rocker: Font = m.rocker
	for i in n:
		var st2 := 0.45 + (n - 1 - i) * 0.17
		var al := _seg(e, st2 + 0.2, st2 + 0.55)
		if al <= 0.0:
			continue
		var c2: Dictionary = plants[i]
		var px2: float = _xs[i]
		var nm: String = _names[i]
		var fs: int = _name_fs[i]
		var w: float = _name_w[i]
		var sc_n := mini(int(c2.get("scars", 0)), 3)
		var pw := maxf(w + 34.0 + sc_n * 7.0, 128.0)
		var py := 656.0 + (1.0 - _out3(al)) * 8.0
		var edge: Color = EMBER if i == 0 else LILAC
		var pr := Rect2(px2 - pw / 2.0, py, pw, 28.0)
		gc.draw_rect(Rect2(pr.position + Vector2(0, 3), pr.size), Color(PITCH, 0.7 * al))
		_q(gc, pr.position, Vector2(pr.end.x, pr.position.y), pr.end, Vector2(pr.position.x, pr.end.y), Color(NIGHT, al), Color(NIGHT, al), Color(DUSK, al), Color(DUSK, al))
		gc.draw_rect(pr, Color(edge, al), false, 1.5)
		gc.draw_rect(pr.grow(-3.5), Color(edge, 0.28 * al), false, 1.0)
		gc.draw_circle(Vector2(pr.position.x + 9, py + 14), 1.8, Color(edge, al))
		gc.draw_circle(Vector2(pr.end.x - 9, py + 14), 1.8, Color(edge, al))
		var tx := px2 - (w + sc_n * 7.0) / 2.0
		var ty := py + 14.0 + fs * 0.36
		gc.draw_string(rocker, Vector2(tx, ty - 1.0), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(PITCH, al))
		gc.draw_string(rocker, Vector2(tx, ty), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(EMBER if i == 0 else PALE, al))
		for s in sc_n:   # one blood notch per scar
			var nx := tx + w + 5.0 + s * 7.0
			gc.draw_line(Vector2(nx, py + 19), Vector2(nx + 4, py + 9), Color(BLOOD, al), 2.0)

	# 9. the rosette, pinned to the riser
	var rp := _seg(e, t_best + 0.36, t_best + 0.7)
	if rp > 0.0:
		var rpos := Vector2(bx - 84.0, RISER_TOP + 20.0)
		_rosette(gc, rpos, _back(rp) * 1.2, t, still)
		var bx2 := (e - (t_best + 0.42)) / 0.75
		if bx2 > 0.0 and bx2 < 1.0:
			for j in 6:
				var a2 := TAU * j / 6.0 + 0.4
				_glint(gc, rpos + Vector2(cos(a2), sin(a2)) * (20.0 + 38.0 * _out3(bx2)), 9.0 * (1.0 - bx2), Color(PEACH if j % 2 == 0 else EMBER, 1.0 - bx2))

	# 10. dust in the beams, petals in front
	for b in nb:
		var lit2 := _b_lit[b]
		if lit2 <= 0.01:
			continue
		for j in 6:
			var sd2 := b * 17.0 + j * 3.7
			var dir := -1.0 if _h(sd2 + 1.0) < 0.7 else 1.0
			var u := fposmod(_h(sd2 + 2.0) + dir * t * (0.03 + 0.045 * _h(sd2)), 1.0)
			var v := sin(t * (0.25 + 0.3 * _h(sd2 + 3.0)) + sd2) * 0.78
			var mp := _b_top[b].lerp(_b_bot[b], u) + Vector2(v * lerpf(16.0, _b_hw[b], u), 0)
			if mp.y < 96.0 or FRAME.grow(16.0).has_point(mp):
				continue
			var ma := pow(sin(PI * u), 0.7) * lit2 * (0.42 + (0.0 if still else 0.22 * sin(t * 1.7 + sd2 * 2.0)))
			gc.draw_circle(mp, 1.3 + 2.2 * _h(sd2 + 4.0), Color(_b_col[b].lerp(Color.WHITE, 0.4), ma))
	_petals(gc, 1, 10, t, pa)

	# 11. the dark of the wings and the valance; the house lights coming up
	var d0 := Color(PITCH, 0.0)
	var d1 := Color(PITCH, 0.8)
	_q(gc, Vector2(0, 0), Vector2(1280, 0), Vector2(1280, 104), Vector2(0, 104), d1, d1, d0, d0)
	_q(gc, Vector2(0, 0), Vector2(150, 0), Vector2(150, 720), Vector2(0, 720), Color(PITCH, 0.6), d0, d0, Color(PITCH, 0.6))
	_q(gc, Vector2(1130, 0), Vector2(1280, 0), Vector2(1280, 720), Vector2(1130, 720), d0, Color(PITCH, 0.6), Color(PITCH, 0.6), d0)
	var dark := 0.6 * (1.0 - _out3(_seg(e, 0.0, 0.7)))
	if dark > 0.005:
		gc.draw_rect(Rect2(0, 0, 1280, 720), Color(PITCH, dark))

	# 12. title, tally, hint
	var metal: Font = m.metal
	var body: Font = m.body
	var ttl := "THE YEAR'S GALLERY"
	var tw := metal.get_string_size(ttl, HORIZONTAL_ALIGNMENT_LEFT, -1, 44).x
	var tyy := lerpf(-34.0, 56.0, _back(_seg(e, 0.10, 0.62)))
	gc.draw_string(metal, Vector2(640.0 - tw / 2.0, tyy + 3.0), ttl, HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color(PITCH, 0.9))
	gc.draw_string(metal, Vector2(640.0 - tw / 2.0, tyy), ttl, HORIZONTAL_ALIGNMENT_LEFT, -1, 44, PALE)
	var tg := 0.75 if still else 0.6 + 0.4 * sin(t * 1.3)
	_glint(gc, Vector2(640.0 - tw / 2.0 - 26.0, tyy - 16.0), 9.0, Color(EMBER, tg))
	_glint(gc, Vector2(640.0 + tw / 2.0 + 26.0, tyy - 16.0), 9.0, Color(EMBER, 1.35 - tg))
	var ta := _seg(e, 0.55, 0.95)
	if ta > 0.0:
		var lw := body.get_string_size(_tally, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
		var tr := Rect2(640.0 - lw / 2.0 - 18.0, 68.0, lw + 36.0, 24.0)
		gc.draw_rect(tr, Color(PITCH, 0.78 * ta))
		gc.draw_line(tr.position, Vector2(tr.end.x, tr.position.y), Color(LILAC, 0.4 * ta), 1.0)
		gc.draw_line(Vector2(tr.position.x, tr.end.y), tr.end, Color(LILAC, 0.4 * ta), 1.0)
		gc.draw_string(body, Vector2(640.0 - lw / 2.0, 85.0), _tally, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(MUTED, ta))
	var ha := _seg(e, 1.7, 2.2) * (1.0 if still else 0.82 + 0.18 * sin(t * 2.2))
	if ha > 0.0:
		var hint := "Click or Space for the judges' verdict"
		var hw2 := body.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		gc.draw_rect(Rect2(640.0 - hw2 / 2.0 - 14.0, 693.0, hw2 + 28.0, 21.0), Color(PITCH, 0.7))
		gc.draw_string(body, Vector2(640.0 - hw2 / 2.0, 708.0), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(MUTED, ha))

static func _bunting(gc: CanvasItem, rope: PackedVector2Array, t: float, still: bool, ph: float) -> void:
	for k in rope.size() - 1:
		var a := rope[k]
		var b := rope[k + 1]
		var fl := 0.0 if still else sin(t * 1.5 + k * 0.9 + ph) * 3.0
		var tip := (a + b) * 0.5 + Vector2(fl, 32.0)
		var col: Color = BUNT_COLS[k % 5]
		_tri(gc, a, b, tip, col.lerp(NIGHT, 0.42))
	gc.draw_polyline(rope, Color(MUTED, 0.55), 1.5)

static func _sheet(gc: CanvasItem, m, best: Dictionary, e: float, t: float, still: bool) -> void:
	var p := _out3(_seg(e, 0.25, 0.9))
	if p <= 0.0:
		return
	var off := Vector2(0, (1.0 - p) * -34.0)
	gc.draw_set_transform(off, 0.0, Vector2.ONE)
	gc.draw_rect(Rect2(FRAME.position + Vector2(-2, 8), FRAME.size + Vector2(4, 0)), Color(PITCH, 0.55 * p))
	var th := Color(LILAC, p)
	var th2 := Color(LILAC.darkened(0.22), p)
	for k in range(0, _thorn.size(), 3):
		_tri(gc, _thorn[k], _thorn[k + 1], _thorn[k + 2], th if (k / 3) % 2 == 0 else th2)
	gc.draw_rect(FRAME, Color(INK, p))
	gc.draw_rect(FRAME, th, false, 2.0)
	var sheet = m._paint("res://assets/concept/sheet_%s.webp" % best.species)
	if sheet != null:
		gc.draw_texture_rect(sheet, SHEET, false, Color(1, 1, 1, p))
	else:
		gc.draw_rect(SHEET, Color(NIGHT, p))
		_ctext(gc, m.rocker, 640.0, SHEET.get_center().y + 10.0, str(D.SPECIES[best.species].common).to_upper(), 30, Color(PALE, p))
	gc.draw_rect(SHEET.grow(1.0), Color(EMBER, p), false, 1.5)
	for k in _rivet.size():
		var rv := _rivet[k]
		var rr := 4.5 if k < 4 else 3.2
		gc.draw_circle(rv, rr, Color(PEACH.darkened(0.3), p))
		gc.draw_circle(rv + Vector2(-0.8, -0.8), rr * 0.55, Color(PEACH, p))
	# the corner rivets catch the light in turn
	for k in 4:
		var g := 0.55 if still else pow(maxf(0.0, sin(t * 0.9 - k * PI * 0.5)), 6.0)
		if still and k % 2 == 1:
			continue
		_glint(gc, _rivet[k], 6.0 + 12.0 * g, Color(PEACH, p * minf(1.0, g * 1.4)))
	gc.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

## Slow petals in the best plant's colour. Stateless: each one's place comes from time and its index.
static func _petals(gc: CanvasItem, layer: int, count: int, t: float, fade: float) -> void:
	if fade <= 0.0:
		return
	var near := layer == 1
	for i in count:
		var sd := i * 9.13 + layer * 41.0
		var u := fposmod(t / lerpf(11.0, 19.0, _h(sd)) * (1.25 if near else 1.0) + _h(sd + 1.0), 1.0)
		var y_end := 760.0 if near else 598.0 + _h(sd + 3.0) * 34.0
		var pos := Vector2(_h(sd + 2.0) * 1340.0 - 30.0 + sin(t * 0.7 + sd) * 22.0 + u * 60.0 * (_h(sd + 5.0) - 0.5), lerpf(-24.0, y_end, u))
		if FRAME.grow(18.0).has_point(pos):
			continue
		var al := minf(1.0, u / 0.08) * fade * (0.85 if near else 0.55)
		if not near:
			al *= 1.0 - _seg(u, 0.9, 1.0)
		var flip := cos(t * (1.3 + _h(sd + 6.0)) + sd)
		var sx := maxf(0.3, absf(flip)) * (1.0 if flip >= 0.0 else -1.0)
		var size := lerpf(1.3, 2.1, _h(sd + 4.0)) if near else lerpf(0.75, 1.25, _h(sd + 4.0))
		var spin := (0.5 + _h(sd + 4.5)) * (1.0 if _h(sd + 7.5) > 0.5 else -1.0)
		var col := _petal_col.lerp(Color.WHITE, 0.1 + 0.35 * _h(sd + 7.0))
		if not near:
			col = col.lerp(NIGHT, 0.22)
		gc.draw_set_transform(pos, sd + t * spin, Vector2(sx * size, size))
		gc.draw_colored_polygon(_petal, Color(col, al))
	gc.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func _rosette(gc: CanvasItem, p: Vector2, k: float, t: float, still: bool) -> void:
	if k <= 0.02:
		return
	var sw := 0.0 if still else sin(t * 1.4) * 0.07
	gc.draw_set_transform(p + Vector2(-5, 8 * k), 0.24 + sw, Vector2(k, k))
	gc.draw_colored_polygon(_tail, BLOOD.darkened(0.28))
	gc.draw_set_transform(p + Vector2(5, 8 * k), -0.2 + sw * 0.7, Vector2(k, k))
	gc.draw_colored_polygon(_tail, BLOOD)
	gc.draw_set_transform(p, (1.0 - k) * -0.9, Vector2(k, k))
	for j in 12:
		var a := TAU * j / 12.0
		gc.draw_circle(Vector2(cos(a), sin(a)) * 15.0, 6.5, BLOOD if j % 2 == 0 else BLOOD.lightened(0.14))
	gc.draw_circle(Vector2.ZERO, 15.5, BLOOD.darkened(0.15))
	gc.draw_circle(Vector2.ZERO, 12.0, EMBER)
	gc.draw_circle(Vector2.ZERO, 9.5, PEACH)
	gc.draw_colored_polygon(_star, INK)
	gc.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
