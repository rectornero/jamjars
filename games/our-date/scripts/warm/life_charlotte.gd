extends "res://scripts/warm/life_panel.gd"
## Charlotte's life panel: the spell room. Her two own needs are drawn here, so life_panel.gd only needs
## her table values (CHAR_COL, NAMES, PLACES "the spell room", default_needs, default_gate):
##   mana  = her academy jar, empty on the first day; a glow rises in it as she eats and rests her magic
##   flame = a candle on the desk; the flame settles from a wild flare to small and steady as she practises


func _backdrop() -> void:
	if id != "charlotte":
		super._backdrop()
		return
	var r := SCENE
	var top_r := Rect2(Vector2(r.position.x, BASE), Vector2(r.size.x, r.end.y - BASE))
	# dark stone wall, soot-kissed, with a bookshelf of scorched spines and a pinned page
	_rect(r, Color("#3a2c2a"), 10)
	for y in range(int(r.position.y + 14), int(BASE - 4), 22):
		var off := 0.0 if (y / 22) % 2 == 0 else 18.0
		for x in range(int(r.position.x + off), int(r.end.x), 36):
			_rect(Rect2(x + 1, y, 34, 20), Color(0, 0, 0, 0), 2, 1, Color(0, 0, 0, 0.18))
	var sy := r.position.y + 34
	draw_rect(Rect2(r.position.x + 6, sy, r.size.x - 12, 5), Color("#5a3826"))
	for j in 16:
		var bx := r.position.x + 16 + j * 29.0
		var bh := 16.0 + float(j % 4) * 3.0
		var bc: Color = [Color("#6b3a2e"), Color("#3f4a6b"), Color("#7a5a2a"), Color("#4a3a5a")][j % 4]
		draw_rect(Rect2(bx - 5, sy - bh, 10, bh), Color(bc, 0.9))
		if j % 3 == 1:
			draw_rect(Rect2(bx - 5, sy - bh, 10, 5), Color("#1e1414", 0.8))   # a singed top
	# the giant match, leaning in the corner like a broom she's angry at
	var mb := Vector2(r.end.x - 18, BASE - 2)
	var mt := Vector2(r.end.x - 40, r.position.y + 50)
	draw_line(mb, mt, Color("#c9a26a"), 6.0, true)
	_fill_ell(mt + Vector2(-2, -6), 7, 10, Color("#2a1a18"), -0.3)
	# the desk
	_rect(top_r, Color("#5a3826"), 0)
	_rect(Rect2(top_r.position.x, top_r.end.y - 10, top_r.size.x, 10), Color("#5a3826"), 10)
	draw_rect(Rect2(r.position.x, BASE - 3, r.size.x, 7), Color("#7a4e34"))
	# scorched pages on the desk front
	for j in 5:
		var px := r.position.x + 24 + j * 92.0
		var pr := Rect2(px, BASE + 12, 34, 22)
		_rect(pr, Color(PAPER, 0.85), 2)
		draw_circle(pr.position + Vector2(30, 4), 6, Color("#2a1a18", 0.75))


func _object(k: String, i: int, cx: float, v: float) -> void:
	if id == "charlotte" and k == "mana":
		_o_mana(cx, v)
	elif id == "charlotte" and k == "flame":
		_o_small_flame(cx, v)
	else:
		super._object(k, i, cx, v)


# ---- charlotte: the academy jar, labelled CHARLOTTE, MISC. Empty on the first day; a soft glow fills it now.
func _o_mana(cx: float, v: float) -> void:
	var j := Rect2(cx - 28, BASE - 84, 56, 80)
	# lid
	_rect(Rect2(j.position.x + 6, j.position.y - 10, j.size.x - 12, 12), BRASS, 3)
	# glow inside, rising with the need
	var gh := (j.size.y - 10) * clampf(v, 0.0, 1.0)
	if gh > 0.5:
		var gr := Rect2(j.position.x + 4, j.end.y - 4 - gh, j.size.x - 8, gh)
		draw_rect(gr, Color(LAMP, 0.55))
		var pulse := 0.0 if reduced else sin(t * 2.2) * 0.08
		draw_circle(gr.get_center(), minf(gr.size.x, gr.size.y) * 0.6, Color(AMBER, 0.18 + pulse))
		# a few motes drifting up in the glow
		for m in int(round(v * 5.0)):
			var mx := j.position.x + 12 + fposmod(m * 13.0, j.size.x - 24)
			var my := j.end.y - 8 - fposmod((0.0 if reduced else t * 10.0) + m * 17.0, maxf(1.0, gh - 6))
			draw_circle(Vector2(mx, my), 1.6, Color(PAPER, 0.8))
	# glass
	_rect(j, Color(PAPER, 0.10), 8, 2, Color(PAPER, 0.85))
	draw_line(j.position + Vector2(9, 10), j.position + Vector2(9, j.size.y - 12), Color(1, 1, 1, 0.35), 3.0)
	# the label
	var lb := Rect2(j.position.x + 6, j.position.y + 22, j.size.x - 12, 20)
	_rect(lb, Color("#efe0b8"), 2, 1, Color(INK, 0.5))
	_ctext(f_hand, lb.get_center() + Vector2(0, 5), "misc.", 14, INK)
	# a folded slip leaning on the jar
	draw_colored_polygon(PackedVector2Array([Vector2(cx + 30, BASE - 2), Vector2(cx + 44, BASE - 2), Vector2(cx + 40, BASE - 18), Vector2(cx + 28, BASE - 16)]), PAPER)


# ---- charlotte: a candle on the desk. Low need = a wild, too-big Ember; high need = small and steady.
func _o_small_flame(cx: float, v: float) -> void:
	var c := Rect2(cx - 10, BASE - 46, 20, 44)
	_rect(Rect2(cx - 22, BASE - 4, 44, 6), BRASS.darkened(0.2), 2)
	_rect(c, Color("#efe3c8"), 3)
	draw_rect(Rect2(c.position, Vector2(5, c.size.y)), Color(1, 1, 1, 0.25))
	draw_line(Vector2(cx, c.position.y), Vector2(cx, c.position.y - 5), Color("#2a1a18"), 2.0)
	var base := Vector2(cx, c.position.y - 4)
	var calm := clampf(v, 0.0, 1.0)
	if calm < 0.45:
		# Ember: too big, sparks flying, a scorch on the wall behind
		_fill_ell(base + Vector2(0, -40), 30, 26, Color("#1e1414", 0.35))
		var s := lerpf(3.2, 1.8, calm / 0.45)
		_flame(base, s, true)
		if not reduced:
			for m in 4:
				var a := t * 3.0 + m * 1.7
				draw_circle(base + Vector2(sin(a) * 18.0, -30.0 - fposmod(t * 40.0 + m * 11.0, 30.0)), 1.6, Color(AMBER, 0.8))
	else:
		# small, on purpose: steadier the higher the need
		var s := lerpf(1.6, 1.0, (calm - 0.45) / 0.55)
		_flame(base, s, calm < 0.85)
		if calm >= 0.85:
			_ctext(f_hand, Vector2(cx, c.position.y - 44), "small!", 15, Color(INK, 0.7))
