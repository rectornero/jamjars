extends "res://scripts/warm/life_panel.gd"
## Mara's life panel: the training deck after lights-out. Her two own needs draw here, so life_panel.gd needs no
## new KNOWN keys: "still" is Gerald the sandbag (he swings less as her still minutes fill, and the minutes go up on
## the wall), "letters" is a peg line of envelopes to Nadir (a silver sun on each; his two-line reply comes back).


func _backdrop() -> void:
	if id != "mara":
		super()
		return
	var r := SCENE
	var top_r := Rect2(Vector2(r.position.x, BASE), Vector2(r.size.x, r.end.y - BASE))
	# night wall: steel panels, a beam with rivets along the top
	_rect(r, Color("#1d2633"), 10)
	for x in range(int(r.position.x + 48), int(r.end.x - 4), 96):
		draw_line(Vector2(x, r.position.y + 4), Vector2(x, BASE - 2), Color(0, 0, 0, 0.3), 2.0)
		draw_line(Vector2(x + 2, r.position.y + 4), Vector2(x + 2, BASE - 2), Color(1, 1, 1, 0.04), 1.0)
	draw_rect(Rect2(r.position.x + 4, r.position.y + 8, r.size.x - 8, 9), Color("#3b4352"))
	for x in range(int(r.position.x + 14), int(r.end.x - 8), 24):
		draw_circle(Vector2(x, r.position.y + 12.5), 1.4, Color("#8f97a3", 0.7))
	# mats on the floor, with the glowing night strips
	_rect(top_r, Color("#2e4a3c"), 0)
	_rect(Rect2(top_r.position.x, top_r.end.y - 10, top_r.size.x, 10), Color("#2e4a3c"), 10)
	for x in range(int(r.position.x + 60), int(r.end.x - 4), 60):
		draw_line(Vector2(x, BASE + 2), Vector2(x - 6, r.end.y - 2), Color(0, 0, 0, 0.25), 1.5)
	var glow := 0.7 if reduced else 0.6 + 0.15 * sin(t * 1.3)
	draw_line(Vector2(r.position.x + 6, BASE + 1), Vector2(r.end.x - 6, BASE + 1), Color("#7fe0c0", glow), 2.0)
	draw_line(Vector2(r.position.x + 16, BASE + 32), Vector2(r.end.x - 16, BASE + 32), Color("#7fe0c0", glow * 0.45), 1.5)


func _object(k: String, i: int, cx: float, v: float) -> void:
	match k:
		"still": _o_still(cx, v)
		"letters": _o_letters(cx, v)
		_: super(k, i, cx, v)


# ---- mara: Gerald the sandbag. The fuller her still minutes, the less he swings; the count goes up on the wall.
func _o_still(cx: float, v: float) -> void:
	var piv := Vector2(cx - 14, SCENE.position.y + 17)
	var amp := (1.0 - v) * 0.34
	var a := amp * 0.6 if reduced else amp * sin(t * 2.3)
	var dir := Vector2(sin(a), cos(a))
	var top := piv + dir * 34.0
	for j in 6:
		var p := piv.lerp(top, (j + 0.5) / 6.0)
		draw_circle(p, 2.2, Color("#8f97a3"))
	_xf(top, -a, Vector2.ONE)
	draw_rect(Rect2(-12, -2, 24, 5), Color("#6e5434"))
	draw_rect(Rect2(-17, 3, 34, 82), Color("#b89466"))
	draw_rect(Rect2(-17, 3, 6, 82), Color(0, 0, 0, 0.14))
	for y in [22.0, 60.0]:
		draw_line(Vector2(-15, y), Vector2(15, y), Color("#6e5434", 0.8), 1.2)
	# the stitched face: eyes shut once she's really still
	if v >= 0.55:
		draw_arc(Vector2(-6, 38), 3, 0.2, PI - 0.2, 6, Color("#6e5434"), 1.5)
		draw_arc(Vector2(6, 38), 3, 0.2, PI - 0.2, 6, Color("#6e5434"), 1.5)
	else:
		draw_circle(Vector2(-6, 37), 1.6, Color("#6e5434"))
		draw_circle(Vector2(6, 37), 1.6, Color("#6e5434"))
	draw_arc(Vector2(0, 42), 5, 0.4, PI - 0.4, 8, Color("#6e5434"), 1.5)
	_reset()
	# the minutes, chalked on the wall: twenty-one is the goal
	var mins := int(round(v * 21.0))
	var tx := Vector2(cx + 16, SCENE.position.y + 56)
	_str(f_hand, tx, str(mins), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("#7fe0c0", 0.95))
	_str(f_hand, tx + Vector2(0, 18), "min", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#7fe0c0", 0.7))
	if mins >= 21:
		_heart(tx + Vector2(30, -10), 5.0, Color(BLUSH, 0.9))
	# two cushions on the mat under him: one for her, one for you, closer as she settles
	var gap := lerpf(26.0, 11.0, v)
	_fill_ell(Vector2(cx - 14 - gap, BASE + 12), 11, 4.5, Color("#6f9a5c"))
	_fill_ell(Vector2(cx - 14 + gap, BASE + 12), 11, 4.5, Color(col, 0.95) if col != ROSE else Color("#d7c7a8"))


# ---- mara: letters to Nadir on a peg line. More go out as she writes; his reply (two straight lines) comes back.
func _o_letters(cx: float, v: float) -> void:
	var y0 := SCENE.position.y + 34
	var a := Vector2(cx - 50, y0)
	var b := Vector2(cx + 50, y0)
	_wavy(a, b, Color("#d7c7a8", 0.8), 1.2, 1.5, 0.7)
	draw_circle(a, 2.5, Color("#8f97a3"))
	draw_circle(b, 2.5, Color("#8f97a3"))
	var n := int(round(v * 5.0))
	for j in n:
		var x := cx - 40 + j * 20.0
		var tilt := 0.0 if reduced else sin(t * 1.4 + j * 1.7) * 0.06
		_xf(Vector2(x, y0 + 2), tilt, Vector2.ONE)
		draw_rect(Rect2(-1, -4, 2, 7), Color("#c9953f"))                  # peg
		draw_rect(Rect2(-9, 2, 18, 13), PAPER)
		draw_rect(Rect2(-9, 2, 18, 13), Color(INK, 0.35), false, 1.0)
		draw_line(Vector2(-9, 2), Vector2(0, 9), Color(INK, 0.35), 1.0)
		draw_line(Vector2(9, 2), Vector2(0, 9), Color(INK, 0.35), 1.0)
		draw_circle(Vector2(0, 10), 2.4, Color("#c8ccd6"))                 # the silver sun seal
		for r in 6:
			var ang := TAU * r / 6.0
			draw_line(Vector2(0, 10) + Vector2(cos(ang), sin(ang)) * 2.8, Vector2(0, 10) + Vector2(cos(ang), sin(ang)) * 4.2, Color("#c8ccd6"), 0.8)
		_reset()
	# a crate desk on the mat: ink, a pen, and once she's written enough, his reply opened on top
	var d := Rect2(cx - 30, BASE - 26, 60, 26)
	_rect(d, Color("#6b4430"), 2)
	draw_line(Vector2(d.position.x + 2, d.position.y + 13), Vector2(d.end.x - 2, d.position.y + 13), Color(0, 0, 0, 0.25), 1.0)
	_fill_ell(Vector2(d.end.x - 10, d.position.y - 3), 5, 2, Color("#2b1d2e"))
	draw_rect(Rect2(d.end.x - 14, d.position.y - 9, 8, 6), Color("#2b1d2e"))
	draw_line(Vector2(d.end.x - 8, d.position.y - 10), Vector2(d.end.x + 2, d.position.y - 24), Color("#c9953f"), 1.5)
	if v >= 0.6:
		var rp := Rect2(d.position.x + 4, d.position.y - 15, 30, 14)
		draw_rect(rp, PAPER)
		draw_rect(rp, Color(INK, 0.3), false, 1.0)
		draw_line(rp.position + Vector2(4, 5), rp.position + Vector2(26, 5), Color(INK, 0.7), 1.0)
		draw_line(rp.position + Vector2(4, 9), rp.position + Vector2(22, 9), Color(INK, 0.7), 1.0)
		draw_line(rp.position + Vector2(4, 11), rp.position + Vector2(14, 11), Color(ROSE, 0.8), 1.0)   # one underline
