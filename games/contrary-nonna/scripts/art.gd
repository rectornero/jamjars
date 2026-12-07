extends RefCounted
## Everything on the table, drawn in code in the riso look: cards, suits, card backs, tablecloths,
## teacups and Nonna Ines herself (her eyebrow is the suspicion meter).

const K := preload("res://scripts/riso.gd")
const R := preload("res://scripts/rules.gd")


# --- Suits -------------------------------------------------------------------

static func suit(ci: CanvasItem, s: int, c: Vector2, sz: float) -> void:
	match s:
		0: _cup(ci, c, sz)
		1: _coin(ci, c, sz)
		2: _sword(ci, c, sz)
		3: _baton(ci, c, sz)


static func _cup(ci: CanvasItem, c: Vector2, sz: float) -> void:
	var bowl := K.circle_pts(c + Vector2(0, -sz * 0.18), sz * 0.42, sz * 0.36, 20, 0.0, PI)
	bowl.append(c + Vector2(-sz * 0.42, -sz * 0.18))
	var rim := PackedVector2Array([c + Vector2(-sz * 0.46, -sz * 0.26), c + Vector2(sz * 0.46, -sz * 0.26), c + Vector2(sz * 0.42, -sz * 0.16), c + Vector2(-sz * 0.42, -sz * 0.16)])
	var stem := PackedVector2Array([c + Vector2(-sz * 0.06, sz * 0.15), c + Vector2(sz * 0.06, sz * 0.15), c + Vector2(sz * 0.07, sz * 0.38), c + Vector2(-sz * 0.07, sz * 0.38)])
	var base := K.circle_pts(c + Vector2(0, sz * 0.42), sz * 0.26, sz * 0.07, 20)
	K.two_ink(ci, bowl, K.PINK, K.BLUE)
	K.two_ink(ci, rim, K.BLUE, K.PINK)
	K.two_ink(ci, stem, K.BLUE, K.PINK)
	K.two_ink(ci, base, K.BLUE, K.PINK)


static func _coin(ci: CanvasItem, c: Vector2, sz: float) -> void:
	K.two_ink(ci, K.circle_pts(c, sz * 0.45), K.YELLOW, K.PINK)
	K.outline(ci, K.circle_pts(c, sz * 0.45), K.BLUE, 2.5)
	K.outline(ci, K.circle_pts(c, sz * 0.3), K.PINK, 2.0)
	for i in 8:
		var a := TAU * i / 8.0
		ci.draw_circle(c + Vector2(cos(a), sin(a)) * sz * 0.375, sz * 0.035, K.BLUE)
	ci.draw_circle(c, sz * 0.1, K.BLUE)


static func _sword(ci: CanvasItem, c: Vector2, sz: float) -> void:
	var blade := PackedVector2Array([c + Vector2(0, -sz * 0.5), c + Vector2(sz * 0.08, -sz * 0.38), c + Vector2(sz * 0.07, sz * 0.2), c + Vector2(-sz * 0.07, sz * 0.2), c + Vector2(-sz * 0.08, -sz * 0.38)])
	var guard := PackedVector2Array([c + Vector2(-sz * 0.3, sz * 0.18), c + Vector2(sz * 0.3, sz * 0.18), c + Vector2(sz * 0.26, sz * 0.26), c + Vector2(-sz * 0.26, sz * 0.26)])
	var grip := PackedVector2Array([c + Vector2(-sz * 0.05, sz * 0.26), c + Vector2(sz * 0.05, sz * 0.26), c + Vector2(sz * 0.05, sz * 0.44), c + Vector2(-sz * 0.05, sz * 0.44)])
	K.two_ink(ci, blade, K.BLUE, K.PINK)
	ci.draw_line(c + Vector2(0, -sz * 0.4), c + Vector2(0, sz * 0.15), K.PAPER, 1.5)
	K.two_ink(ci, guard, K.PINK, K.BLUE)
	K.two_ink(ci, grip, K.PINK, K.BLUE)
	ci.draw_circle(c + Vector2(0, sz * 0.48), sz * 0.07, K.BLUE)


static func _baton(ci: CanvasItem, c: Vector2, sz: float) -> void:
	var a := Vector2(0.35, -0.94).normalized()
	var n := Vector2(-a.y, a.x)
	var top := c + a * sz * 0.48
	var bot := c - a * sz * 0.45
	var club := PackedVector2Array([bot + n * sz * 0.07, top + n * sz * 0.15, top - n * sz * 0.15, bot - n * sz * 0.07])
	K.two_ink(ci, club, K.PINK, K.BLUE)
	K.two_ink(ci, K.circle_pts(top, sz * 0.15, -1.0, 16), K.PINK, K.BLUE)
	for t in [0.2, 0.5, 0.75]:
		var p := bot.lerp(top, t)
		ci.draw_circle(p + n * sz * (0.08 + t * 0.06), sz * 0.04, K.BLUE)
		ci.draw_circle(p - n * sz * (0.06 + t * 0.05), sz * 0.035, K.BLUE)


# --- Cards -------------------------------------------------------------------

static func card_shape(ci: CanvasItem, r: Rect2, lifted := false) -> PackedVector2Array:
	var pts := K.round_rect_pts(r, r.size.x * 0.08)
	var shadow := PackedVector2Array()
	var off := Vector2(5, 7) if lifted else Vector2(3, 4)
	for p in pts:
		shadow.append(p + off)
	K.halftone_poly(ci, shadow, Color(K.BLUE, 0.55), 0.7, 5)
	ci.draw_colored_polygon(pts, K.PAPER)
	return pts


static func card_face(ci: CanvasItem, font: Font, r: Rect2, c: int, trump_suit := -1, lifted := false, dim := false) -> void:
	var pts := card_shape(ci, r, lifted)
	var s := R.suit_of(c)
	var rank := R.rank_of(c)
	var w := r.size.x
	# inner frame
	var inner := r.grow(-w * 0.07)
	K.outline(ci, K.round_rect_pts(inner, w * 0.05), Color(K.PINK, 0.8), 1.5)
	# court cards get a tinted band
	if rank >= 8:
		K.halftone_rect(ci, Rect2(inner.position + Vector2(0, inner.size.y * 0.25), Vector2(inner.size.x, inner.size.y * 0.5)), Color(K.PINK, 0.5), 0.55, 6)
	var rs: String = R.RANK_SHORT[rank]
	var fs := int(w * 0.24)
	K.headline(ci, font, r.position + Vector2(w * 0.1, w * 0.3), rs, fs, K.BLUE, K.PINK)
	ci.draw_string(font, r.end - Vector2(w * 0.1 + fs * 0.6 * rs.length(), w * 0.1), rs, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, K.BLUE)
	suit(ci, s, r.get_center() + Vector2(0, w * 0.04), w * 0.56)
	var p := R.points(c)
	if p > 0:
		var badge := Vector2(r.end.x - w * 0.2, r.position.y + w * 0.2)
		ci.draw_circle(badge, w * 0.13, K.PINK)
		ci.draw_string(font, badge + Vector2(-w * 0.13, w * 0.055), str(p), HORIZONTAL_ALIGNMENT_CENTER, w * 0.26, int(w * 0.15), K.PAPER)
	if s == trump_suit:
		_star(ci, Vector2(r.position.x + w * 0.2, r.end.y - w * 0.2), w * 0.09, K.YELLOW)
	K.outline(ci, pts, K.BLUE, 2.0)
	if dim:
		ci.draw_colored_polygon(pts, Color(K.PAPER, 0.55))


static func _star(ci: CanvasItem, c: Vector2, rad: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2 + TAU * i / 10.0
		pts.append(c + Vector2(cos(a), sin(a)) * (rad if i % 2 == 0 else rad * 0.45))
	K.two_ink(ci, pts, col, K.PINK, Vector2(1, 1))
	K.outline(ci, pts, K.BLUE, 1.2)


## Card backs (cosmetic). id from the Biscuit Tin, "back_plain" by default.
static func card_back(ci: CanvasItem, font: Font, r: Rect2, id: String, lifted := false) -> void:
	var pts := card_shape(ci, r, lifted)
	var inner := r.grow(-r.size.x * 0.08)
	match id:
		"back_check":
			_gingham(ci, inner, K.PINK, 12.0)
		"back_stripes":
			_stripes(ci, inner, K.BLUE, 9.0)
		"back_dots":
			K.halftone_rect(ci, inner, K.PINK, 0.9, 12)
		"back_lemons":
			_lemons(ci, inner, 1.0)
		"back_waves":
			_waves(ci, inner)
		"back_tram":
			K.halftone_rect(ci, inner, Color(K.YELLOW, 0.9), 1.0, 5)
			for i in 4:
				ci.draw_string(font, inner.position + Vector2(6, 22 + i * inner.size.y / 4.5), "LINE 7  N.%03d" % (117 + i * 31), HORIZONTAL_ALIGNMENT_LEFT, inner.size.x - 8, int(r.size.x * 0.12), K.BLUE)
			ci.draw_line(inner.position + Vector2(inner.size.x * 0.75, 0), inner.position + Vector2(inner.size.x * 0.75, inner.size.y), K.PINK, 2.0)
		"back_doily":
			ci.draw_colored_polygon(K.round_rect_pts(inner, 6), Color(K.BLUE, 0.9))
			var c := inner.get_center()
			for k in range(5, 0, -1):
				var rad := inner.size.x * 0.1 * k
				var ring := PackedVector2Array()
				for i in 49:
					var a := TAU * i / 48.0
					ring.append(c + Vector2(cos(a), sin(a)) * (rad + sin(a * 12.0) * 3.0))
				ci.draw_colored_polygon(ring, K.PAPER if k % 2 == 1 else K.PINK)
		"back_boat":
			K.halftone_rect(ci, inner, K.BLUE, 0.5, 6)
			var sea := Rect2(inner.position + Vector2(0, inner.size.y * 0.62), Vector2(inner.size.x, inner.size.y * 0.38))
			ci.draw_rect(sea, Color(K.BLUE, 0.9))
			ci.draw_circle(inner.position + Vector2(inner.size.x * 0.7, inner.size.y * 0.3), inner.size.x * 0.16, K.YELLOW)
			var hull := PackedVector2Array([sea.position + Vector2(sea.size.x * 0.2, -4), sea.position + Vector2(sea.size.x * 0.8, -4), sea.position + Vector2(sea.size.x * 0.68, 12), sea.position + Vector2(sea.size.x * 0.32, 12)])
			K.two_ink(ci, hull, K.PINK, K.PAPER)
			ci.draw_line(sea.position + Vector2(sea.size.x * 0.5, -4), sea.position + Vector2(sea.size.x * 0.5, -inner.size.y * 0.35), K.INK, 2.0)
			ci.draw_colored_polygon(PackedVector2Array([sea.position + Vector2(sea.size.x * 0.52, -inner.size.y * 0.33), sea.position + Vector2(sea.size.x * 0.8, -8), sea.position + Vector2(sea.size.x * 0.52, -8)]), K.PAPER)
			ci.draw_string(font, Vector2(inner.position.x, inner.end.y - 6), "NONNO", HORIZONTAL_ALIGNMENT_CENTER, inner.size.x, int(r.size.x * 0.14), K.YELLOW)
		_:
			K.halftone_rect(ci, inner, K.BLUE, 0.75, 6)
			var c2 := inner.get_center()
			K.two_ink(ci, K.circle_pts(c2, inner.size.x * 0.28), K.PINK, K.PAPER)
			ci.draw_string(font, c2 + Vector2(-inner.size.x * 0.28, inner.size.x * 0.1), "N", HORIZONTAL_ALIGNMENT_CENTER, inner.size.x * 0.56, int(r.size.x * 0.3), K.PAPER)
	K.outline(ci, K.round_rect_pts(inner, 6), K.PINK, 2.0)
	K.outline(ci, pts, K.BLUE, 2.0)


static func _gingham(ci: CanvasItem, r: Rect2, col: Color, step: float) -> void:
	var x := r.position.x
	var i := 0
	while x < r.end.x:
		if i % 2 == 0:
			ci.draw_rect(Rect2(x, r.position.y, minf(step, r.end.x - x), r.size.y), Color(col, 0.45))
		x += step; i += 1
	var y := r.position.y
	i = 0
	while y < r.end.y:
		if i % 2 == 0:
			ci.draw_rect(Rect2(r.position.x, y, r.size.x, minf(step, r.end.y - y)), Color(col, 0.45))
		y += step; i += 1


static func _stripes(ci: CanvasItem, r: Rect2, col: Color, step: float) -> void:
	var y := r.position.y
	var i := 0
	while y < r.end.y:
		ci.draw_rect(Rect2(r.position.x, y, r.size.x, minf(step * 0.5, r.end.y - y)), Color(col if i % 2 == 0 else K.PINK, 0.85))
		y += step; i += 1


static func _lemons(ci: CanvasItem, r: Rect2, sc: float) -> void:
	var step := 34.0 * sc
	var row := 0
	var y := r.position.y + step * 0.5
	while y < r.end.y:
		var x := r.position.x + step * (0.5 if row % 2 == 0 else 1.0)
		while x < r.end.x:
			K.two_ink(ci, K.circle_pts(Vector2(x, y), 9 * sc, 7 * sc, 16), K.YELLOW, K.PINK, Vector2(1.5, 1))
			ci.draw_colored_polygon(K.circle_pts(Vector2(x + 9 * sc, y - 6 * sc), 5 * sc, 2.5 * sc, 10), Color(K.BLUE, 0.85))
			x += step
		y += step * 0.8; row += 1


static func _waves(ci: CanvasItem, r: Rect2) -> void:
	ci.draw_rect(r, Color(K.PAPER_DARK))
	var y := r.position.y + 6
	var i := 0
	while y < r.end.y:
		var line := PackedVector2Array()
		var x := r.position.x
		while x <= r.end.x:
			line.append(Vector2(x, y + sin(x * 0.25 + i) * 3.0))
			x += 3
		ci.draw_polyline(line, K.BLUE if i % 2 == 0 else K.PINK, 2.0)
		y += 8; i += 1


# --- Table -------------------------------------------------------------------

static func tablecloth(ci: CanvasItem, r: Rect2, id: String) -> void:
	ci.draw_rect(r, K.PAPER)
	match id:
		"cloth_blue":
			_gingham(ci, r, K.BLUE, 38.0)
		"cloth_lemons":
			_lemons(ci, r, 1.8)
		"cloth_linen":
			K.halftone_rect(ci, r, Color(K.BLUE, 0.18), 0.35, 5)
			var y := r.position.y
			while y < r.end.y:
				ci.draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), Color(K.PINK, 0.18), 1.0)
				y += 6
		"cloth_lace":
			K.halftone_rect(ci, r, Color(K.PINK, 0.25), 0.5, 9)
			var x := r.position.x
			while x < r.end.x + 60:
				for row in range(int(r.position.y), int(r.end.y) + 60, 60):
					K.outline(ci, K.circle_pts(Vector2(x, row), 24, -1.0, 18), Color(K.BLUE, 0.35), 2.0)
					ci.draw_circle(Vector2(x, row), 4, Color(K.BLUE, 0.35))
				x += 60
		_:
			_gingham(ci, r, K.PINK, 38.0)
	# vignette: halftone darkening toward the edges
	var e := 60.0
	K.halftone_rect(ci, Rect2(r.position, Vector2(r.size.x, e)), Color(K.BLUE, 0.35), 0.5, 7)
	K.halftone_rect(ci, Rect2(Vector2(r.position.x, r.end.y - e), Vector2(r.size.x, e)), Color(K.BLUE, 0.35), 0.5, 7)


static func teacup(ci: CanvasItem, c: Vector2, id: String, t: float, steam := true) -> void:
	# saucer
	K.two_ink(ci, K.circle_pts(c + Vector2(0, 30), 62, 16, 30), K.PAPER, K.BLUE, Vector2(2, 3))
	K.outline(ci, K.circle_pts(c + Vector2(0, 30), 62, 16, 30), K.BLUE, 2.0)
	var body: PackedVector2Array
	var col := K.PINK
	var rim_col := K.BLUE
	match id:
		"cup_mug":
			body = PackedVector2Array([c + Vector2(-34, -38), c + Vector2(34, -38), c + Vector2(34, 28), c + Vector2(-34, 28)])
			col = K.BLUE; rim_col = K.PINK
		"cup_moka":
			body = PackedVector2Array([c + Vector2(-26, -50), c + Vector2(26, -50), c + Vector2(18, -6), c + Vector2(30, 28), c + Vector2(-30, 28), c + Vector2(-18, -6)])
			col = K.BLUE; rim_col = K.YELLOW
		"cup_gold":
			body = K.circle_pts(c + Vector2(0, -16), 44, 44, 24, 0.0, PI)
			col = K.PINK; rim_col = K.YELLOW
		"cup_espresso":
			body = K.circle_pts(c + Vector2(0, -2), 30, 30, 20, 0.0, PI)
			col = K.BLUE; rim_col = K.PINK
		_:
			body = K.circle_pts(c + Vector2(0, -16), 42, 42, 24, 0.0, PI)
	K.two_ink(ci, body, col, K.PINK if col == K.BLUE else K.BLUE)
	K.outline(ci, body, K.INK, 2.0)
	var top_y := body[0].y if id != "cup_mug" and id != "cup_moka" else body[0].y
	var bw := absf(body[0].x - c.x) if id != "cup_moka" else 26.0
	ci.draw_line(Vector2(c.x - bw, top_y), Vector2(c.x + bw, top_y), rim_col, 4.0)
	# handle
	K.outline(ci, K.circle_pts(c + Vector2(bw + 8, top_y + 18), 12, 14, 14, -PI / 2, PI / 2), K.INK, 4.0)
	if id == "cup_mug":
		ci.draw_string(ThemeDB.fallback_font, c + Vector2(-30, -2), "OKAY-EST", HORIZONTAL_ALIGNMENT_CENTER, 60, 11, K.PAPER)
	if steam:
		for k in 3:
			var line := PackedVector2Array()
			for i in 12:
				var y := top_y - 8 - i * 5.0
				line.append(Vector2(c.x - 16 + k * 16 + sin(t * 2.0 + i * 0.6 + k) * 5.0, y))
			ci.draw_polyline(line, Color(K.BLUE, 0.35), 2.0, true)


# --- Nonna Ines ---------------------------------------------------------------

## brow: 0 calm .. 1 caught. mood: "smile", "flat", "shock", "proud". glasses: on/off.
static func nonna(ci: CanvasItem, c: Vector2, s: float, brow: float, mood: String, glasses: bool, t: float, cardigan := K.PINK) -> void:
	var bob := sin(t * 1.6) * 2.0 * s
	var head := c + Vector2(0, -40 * s + bob)
	# chair back
	K.halftone_poly(ci, K.round_rect_pts(Rect2(c + Vector2(-150, -200) * s, Vector2(300, 330) * s), 40 * s), Color(K.BLUE, 0.5), 0.55, 8)
	# shoulders and cardigan
	var body := PackedVector2Array([c + Vector2(-120, 140) * s, c + Vector2(-105, 60) * s, c + Vector2(-60, 35) * s, c + Vector2(60, 35) * s, c + Vector2(105, 60) * s, c + Vector2(120, 140) * s])
	K.two_ink(ci, body, cardigan, K.BLUE, Vector2(3, 2))
	K.halftone_poly(ci, body, Color(K.BLUE, 0.35), 0.5, 6)
	ci.draw_line(c + Vector2(0, 40) * s, c + Vector2(0, 140) * s, K.INK, 2.0 * s)
	for i in 3:
		ci.draw_circle(c + Vector2(10, 65 + i * 22) * s, 4 * s, K.YELLOW)
	# collar and pearls
	ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-40, 35) * s, c + Vector2(0, 62) * s, c + Vector2(40, 35) * s]), K.PAPER)
	for i in 9:
		var a := PI * 0.15 + PI * 0.7 * i / 8.0
		ci.draw_circle(c + Vector2(cos(a) * 34, 26 + sin(a) * 18) * s, 3.4 * s, K.PAPER)
		ci.draw_arc(c + Vector2(cos(a) * 34, 26 + sin(a) * 18) * s, 3.4 * s, 0, TAU, 8, Color(K.BLUE, 0.6), 1.0)
	# neck
	ci.draw_rect(Rect2(c + Vector2(-18, -2) * s, Vector2(36, 34) * s), K.PAPER)
	# hair behind
	for p in [Vector2(-52, -20), Vector2(52, -20), Vector2(-46, -58), Vector2(46, -58), Vector2(0, -78), Vector2(-26, -74), Vector2(26, -74)]:
		K.two_ink(ci, K.circle_pts(head + p * s, 30 * s, -1.0, 18), K.BLUE, K.PINK, Vector2(2, 2))
	K.two_ink(ci, K.circle_pts(head + Vector2(0, -112) * s, 30 * s, 24 * s, 18), K.BLUE, K.PINK, Vector2(2, 2))  # bun
	ci.draw_line(head + Vector2(-34, -122) * s, head + Vector2(30, -100) * s, K.YELLOW, 3.0 * s)  # hairpin
	# face
	var face := K.circle_pts(head, 58 * s, 66 * s, 36)
	ci.draw_colored_polygon(face, K.PAPER)
	K.halftone_poly(ci, face, Color(K.PINK, 0.25), 0.35, 5)
	K.outline(ci, face, K.BLUE, 2.0 * s)
	# fringe
	K.two_ink(ci, K.circle_pts(head + Vector2(-10, -58) * s, 50 * s, 22 * s, 20, PI, TAU), K.BLUE, K.PINK)
	# cheeks
	K.halftone_poly(ci, K.circle_pts(head + Vector2(-32, 18) * s, 15 * s, 10 * s, 14), K.PINK, 0.9, 4)
	K.halftone_poly(ci, K.circle_pts(head + Vector2(32, 18) * s, 15 * s, 10 * s, 14), K.PINK, 0.9, 4)
	# earrings
	ci.draw_circle(head + Vector2(-58, 14) * s, 6 * s, K.PINK)
	ci.draw_circle(head + Vector2(58, 14) * s, 6 * s, K.PINK)
	# eyes
	var eye_l := head + Vector2(-22, -6) * s
	var eye_r := head + Vector2(22, -6) * s
	var narrow := clampf(brow * 1.2, 0.0, 0.8)
	var blink := fmod(t, 4.7) < 0.13 and t > 0.0
	if mood == "shock":
		ci.draw_circle(eye_l, 6 * s, K.INK); ci.draw_circle(eye_r, 6 * s, K.INK)
	elif blink:
		ci.draw_line(eye_l + Vector2(-5, 0) * s, eye_l + Vector2(5, 0) * s, K.INK, 2.5 * s)
		ci.draw_line(eye_r + Vector2(-5, 0) * s, eye_r + Vector2(5, 0) * s, K.INK, 2.5 * s)
	else:
		ci.draw_circle(eye_l, 4.5 * s, K.INK)
		# the right eye narrows as she gets suspicious
		ci.draw_colored_polygon(K.circle_pts(eye_r, 4.5 * s, 4.5 * s * (1.0 - narrow), 12), K.INK)
	if glasses:
		K.outline(ci, K.circle_pts(eye_l, 17 * s, 15 * s, 20), K.BLUE, 2.5 * s)
		K.outline(ci, K.circle_pts(eye_r, 17 * s, 15 * s, 20), K.BLUE, 2.5 * s)
		ci.draw_line(eye_l + Vector2(17, -2) * s, eye_r + Vector2(-17, -2) * s, K.BLUE, 2.0 * s)
	# eyebrows: the left one is the meter, rising and arching with suspicion
	var lift := brow * 26.0 * s
	var lb := PackedVector2Array([eye_l + Vector2(-16, -20) * s - Vector2(0, lift * 0.6), eye_l + Vector2(0, -26) * s - Vector2(0, lift * 1.2), eye_l + Vector2(16, -22) * s - Vector2(0, lift * 0.8)])
	var rb_tilt := 4.0 * s * brow
	var rb := PackedVector2Array([eye_r + Vector2(-16, -18) * s + Vector2(0, rb_tilt), eye_r + Vector2(0, -21) * s + Vector2(0, rb_tilt * 0.3), eye_r + Vector2(16, -20) * s])
	if mood == "shock":
		rb = PackedVector2Array([eye_r + Vector2(-16, -24) * s - Vector2(0, lift), eye_r + Vector2(0, -30) * s - Vector2(0, lift), eye_r + Vector2(16, -24) * s - Vector2(0, lift * 0.6)])
	ci.draw_polyline(lb, K.INK, 5.0 * s, true)
	ci.draw_polyline(rb, K.INK, 5.0 * s, true)
	# nose
	ci.draw_polyline(PackedVector2Array([head + Vector2(-2, 0) * s, head + Vector2(-7, 20) * s, head + Vector2(2, 22) * s]), K.BLUE, 2.0 * s, true)
	# mouth
	var m := head + Vector2(0, 38) * s
	match mood:
		"shock":
			K.two_ink(ci, K.circle_pts(m, 9 * s, 12 * s, 16), K.INK, K.PINK)
		"flat":
			ci.draw_line(m + Vector2(-16, 0) * s, m + Vector2(14, 3) * s, K.INK, 3.0 * s)
		"proud":
			K.two_ink(ci, K.circle_pts(m + Vector2(0, -4) * s, 20 * s, 12 * s, 16, 0.0, PI), K.PINK, K.INK, Vector2(0, 2))
		_:
			ci.draw_arc(m + Vector2(0, -12) * s, 18 * s, PI * 0.2, PI * 0.8, 12, K.INK, 3.0 * s)
	# wrinkles: laugh lines
	ci.draw_arc(head + Vector2(-34, 30) * s, 10 * s, PI * 0.6, PI * 1.1, 6, Color(K.BLUE, 0.6), 1.5 * s)
	ci.draw_arc(head + Vector2(34, 30) * s, 10 * s, -PI * 0.1, PI * 0.4, 6, Color(K.BLUE, 0.6), 1.5 * s)


## The speech bubble, printed in pink with a blue outline. Returns the inner text rect.
static func bubble(ci: CanvasItem, r: Rect2, tail_to: Vector2) -> Rect2:
	var pts := K.round_rect_pts(r, 18)
	var tail := PackedVector2Array([Vector2(r.position.x + 30, r.end.y - 6), tail_to, Vector2(r.position.x + 70, r.end.y - 6)])
	if tail_to.x < r.position.x:
		tail = PackedVector2Array([Vector2(r.position.x + 4, r.position.y + r.size.y * 0.45), tail_to, Vector2(r.position.x + 4, r.position.y + r.size.y * 0.75)])
	K.two_ink(ci, tail, K.PAPER, K.PINK, Vector2(4, 4))
	K.two_ink(ci, pts, K.PAPER, K.PINK, Vector2(4, 4))
	K.outline(ci, pts, K.BLUE, 2.5)
	ci.draw_colored_polygon(tail, K.PAPER)
	ci.draw_polyline(PackedVector2Array([tail[0], tail[1], tail[2]]), K.BLUE, 2.5, true)
	return r.grow(-16)
