extends "res://scripts/warm/life_panel.gd"
## Delia's corner: the Half-Batch's back room before dawn. Her two needs have their own drawings here, so the shared
## life_panel.gd needs no new match arms: "batch" = a proving bowl and a tray of lamp buns that fills toward a whole batch,
## "table" = Rosa's floured table, the recipe card pinned above it, a festival plait growing and floury handprints of company.

const D_DOUGH := Color("#ecd3a2")
const D_CRUST := Color("#c98a42")
const D_FLOUR := Color("#f7f1e4")
const D_TIN := [Color("#7d8a5a"), Color("#a4553f"), Color("#c9a24f"), Color("#5f6f86")]


func _backdrop() -> void:
	if id != "delia":
		super._backdrop()
		return
	var r := SCENE
	var top_r := Rect2(Vector2(r.position.x, BASE), Vector2(r.size.x, r.end.y - BASE))
	# plaster wall, warm in the oven light; a faint brick course low down
	_rect(r, Color("#5b4032"), 10)
	for y in range(int(BASE - 44), int(BASE - 4), 12):
		var off := 0 if (y / 12) % 2 == 0 else 14
		for x in range(int(r.position.x + 6 + off), int(r.end.x - 20), 28):
			_rect(Rect2(x, y, 25, 9), Color("#6e4a37", 0.55), 2)
	# the shelf of recipe tins, in Rosa's order
	var sy := r.position.y + 30
	draw_rect(Rect2(r.position.x + 6, sy, r.size.x - 12, 5), Color("#7a5236"))
	for j in 12:
		var tx := r.position.x + 20 + j * 38.0
		var th := 15.0 + float(j % 3) * 3.0
		var tc: Color = D_TIN[j % D_TIN.size()]
		_rect(Rect2(tx - 9, sy - th, 18, th), Color(tc, 0.9), 2)
		draw_rect(Rect2(tx - 10, sy - th - 2, 20, 3), tc.darkened(0.25))
		draw_rect(Rect2(tx - 5, sy - th * 0.65, 10, 6), Color(PAPER, 0.75))
	# Rosa's long table, floured edge to edge
	_rect(top_r, Color("#8a6444"), 0)
	_rect(Rect2(top_r.position.x, top_r.end.y - 10, top_r.size.x, 10), Color("#8a6444"), 10)
	draw_line(Vector2(r.position.x, BASE), Vector2(r.end.x, BASE), Color("#b08860"), 3.0)
	for j in 9:
		var fx := r.position.x + 30 + j * 52.0
		_fill_ell(Vector2(fx, BASE + 16 + float(j % 3) * 7.0), 22, 5, Color(D_FLOUR, 0.22), 0.08 * float(j % 2))


func _object(k: String, i: int, cx: float, v: float) -> void:
	if id == "delia" and k == "batch":
		_o_batch(cx, v)
	elif id == "delia" and k == "table":
		_o_rosa_table(cx, v)
	else:
		super._object(k, i, cx, v)


# ---- delia: the batch. A proving bowl that rises, and a tray that fills toward a whole batch of lamp buns.
func _o_batch(cx: float, v: float) -> void:
	# the bowl, under a cloth, rising
	var bc := Vector2(cx, SCENE.position.y + 104)
	var dome := 6.0 + 22.0 * v
	draw_colored_polygon(_ell(bc + Vector2(0, -2), 30, dome, 0.0, 24).slice(12, 24), D_DOUGH)
	var cloth := PackedVector2Array()
	for j in 13:
		var a := PI + PI * j / 12.0
		cloth.append(bc + Vector2(cos(a) * 33.0, sin(a) * (dome + 3.0) - 1.0))
	draw_colored_polygon(cloth, Color("#e8dcc4"))
	for s in [-12.0, 0.0, 12.0]:
		draw_line(bc + Vector2(s, -dome * 0.8), bc + Vector2(s, -1), Color("#b85a4a", 0.55), 2.0)
	draw_colored_polygon(PackedVector2Array([bc + Vector2(-34, -2), bc + Vector2(34, -2), bc + Vector2(24, 22), bc + Vector2(-24, 22)]), Color("#a46a3c"))
	draw_line(bc + Vector2(-34, -2), bc + Vector2(34, -2), Color("#c58b55"), 3.0)
	# the tray, and the buns on it: two rows of five, each with a sugar flame
	var ty := BASE - 4
	_rect(Rect2(cx - 52, ty - 2, 104, 8), STEEL.darkened(0.35), 2)
	var n := int(round(v * 10.0))
	for j in n:
		var row := j / 5
		var colx := j % 5
		var p := Vector2(cx - 40 + colx * 20.0, ty - 7 - (1 - row) * 9.0)
		_fill_ell(p, 9, 6, D_CRUST)
		_fill_ell(p + Vector2(-2, -2), 5, 2.5, Color(D_DOUGH, 0.55))
		draw_colored_polygon(PackedVector2Array([p + Vector2(0, -12), p + Vector2(2.5, -6), p + Vector2(0, -4.5), p + Vector2(-2.5, -6)]), AMBER)
	if n >= 10:
		_str(f_hand, Vector2(cx + 28, SCENE.position.y + 76), "40!", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(PAPER, 0.9))


# ---- delia: Rosa's table. The recipe card on the wall, a festival plait growing, and floury handprints as people gather.
func _o_rosa_table(cx: float, v: float) -> void:
	# the lamp bun card, pinned up: a big loopy hand and a small careful one
	var card := Rect2(cx - 38, SCENE.position.y + 46, 76, 46)
	_rect(card, PAPER, 2, 1, Color("#8a6a44"))
	draw_circle(card.position + Vector2(38, 3), 2.5, BRASS)
	_wavy(card.position + Vector2(6, 12), card.position + Vector2(68, 12), Color(INK, 0.65), 1.6, 2.2, 1.0)
	_wavy(card.position + Vector2(6, 21), card.position + Vector2(52, 21), Color(INK, 0.65), 1.6, 2.2, 4.0)
	_wavy(card.position + Vector2(8, 29), card.position + Vector2(36, 29), Color("#5f6f86", 0.8), 1.0, 0.8, 2.0)
	draw_line(card.position + Vector2(6, 29), card.position + Vector2(38, 29), Color(WAX, 0.8), 1.2)
	_str(f_hand, card.position + Vector2(42, 41), "MORE", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(WAX, 0.9))
	# the plait on the table: crossings appear as the table fills, lopsided and loved
	var segs := int(round(v * 7.0))
	var start := Vector2(cx - 48, BASE - 8)
	for j in segs:
		var p := start + Vector2(j * 16.0, 0)
		var lean := 0.55 if j % 2 == 0 else -0.55
		_fill_ell(p, 11, 7, D_DOUGH.darkened(0.08), lean)
		_fill_ell(p + Vector2(-1, -2), 7, 3, Color(D_FLOUR, 0.45), lean)
		draw_polyline(_ell(p, 11, 7, lean, 16) + PackedVector2Array([_ell(p, 11, 7, lean, 16)[0]]), Color(D_CRUST, 0.6), 1.0, true)
	if segs >= 7:
		# a small star pressed in the middle, the way she does it
		_star(start + Vector2(48, -1), 5.0, D_CRUST.darkened(0.15))
	# floury handprints: company at the table
	var hands := int(floor(v * 3.0 + 0.001))
	var spots := [Vector2(cx - 50, BASE + 22), Vector2(cx + 34, BASE + 30), Vector2(cx - 8, BASE + 34)]
	for j in mini(hands, spots.size()):
		_handprint(spots[j], 0.25 * (j - 1))


func _handprint(c: Vector2, ang: float) -> void:
	var w := Color(D_FLOUR, 0.75)
	_fill_ell(c, 6, 5, w, ang)
	for f in 4:
		var a := ang - 0.55 + f * 0.37
		_fill_ell(c + Vector2(0, -9).rotated(a), 1.8, 3.2, w, a)
	_fill_ell(c + Vector2(-7, -1).rotated(ang), 1.8, 3.0, w, ang - 0.9)


func _star(c: Vector2, rad: float, color: Color) -> void:
	var p := PackedVector2Array()
	for j in 10:
		var a := -PI * 0.5 + PI * j / 5.0
		var rr := rad if j % 2 == 0 else rad * 0.45
		p.append(c + Vector2(cos(a), sin(a)) * rr)
	draw_colored_polygon(p, color)
