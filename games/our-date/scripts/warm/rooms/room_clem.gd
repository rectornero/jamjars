extends "res://scripts/warm/hub_room.gd"
## Clem, barkeeper of Sonnet's back rooms (and, until the gala, the Constellation's spy), on holiday with the crew
## after the tour (Our Place canon, scripts/extra/clem.gd, v1.7). Her three places come from scenes.gd (the bar after
## closing, the bar terrace, the back room two steps down); this file gives them her lines, palette, toy line and stand-in.
## Her own needs: the board (a room that heckles back) and the last job (putting it down).
## The drawing below is her earlier room (a counter and a chalk board). It is no longer shown, because every person
## now opens in their three places; it stays only as a fallback for a save that lacks scenes.

const BOARD := Rect2(64, 90, 548, 388)
const BAR_Y := 520.0

var _ring := 9.0
var _rings := 0


func look() -> Dictionary:
	return {
		"title": "Clem's bar, after closing",
		"style": "chalk", "font": "hand", "size": 25, "small": 11,
		"own": [["board", "jokes", "marks"], ["job", "pin", "report"]],
		"heart": Vector2(1176, 610),
		"pal": {"wall_top": "#2a1f1b", "wall": "#1b1411", "wainscot": "#2f221c", "trim": "#4a3528", "slate": "#1d2726", "frame": "#5b3e2c",
			"wood": "#7b563a", "wood_dark": "#3c281d", "ink": "#ece6da", "dim": "#9aa39c", "accent": "#e8a54b", "light": "#e8a54b",
			"her": "#7a4a8a", "brass": "#b08a4a", "shadow": "#0d0908", "card": "#141010", "card_ink": "#efe6d6", "night": "#101a2c"},
		"lines": {
			"hello": ["Sit. Same thing, said early. I'll pour it before you ask.", "Your stool's free. It's been free all night. I've been guarding it.",
				"Barkeep's tax: one joke, any quality. Bad ones go on the board."],
			"open": "I put the chairs up early. Don't read anything into that. Read everything into that.",
			"closed": "Not tonight. Sit anyway. The stool's yours, and I'm not listening for the stairs.",
			"caught": ["That counts as staring. One mark.", "What? Is there chalk on my nose?", "You're reading me. I used to do that for a living. ...Carry on."],
			"still": "You've gone quiet. In my old line of work, quiet meant something. Now it just means you're comfy.",
		},
	}


func person() -> Dictionary:
	return {"feet": Vector2(772, 1048), "h": 880.0, "face": Rect2(712, 176, 120, 136)}


func layout(place_count: int) -> Dictionary:
	var go: Array = []
	var step := minf(44.0, 222.0 / maxf(1.0, float(place_count)))
	for i in place_count:
		go.append(Rect2(82, 134 + i * step, 240, step - 2.0))
	return {"go": go, "help": Rect2(346, 134, 256, 46), "mini": Rect2(346, 184, 256, 46),
		"rest": Rect2(1010, 262, 228, 50), "night": Rect2(82, 374, 300, 92)}


func need_spots() -> Dictionary:
	return {"rest": Rect2(1092, 120, 100, 124), "closeness": Rect2(378, 478, 190, 70), "intimacy": Rect2(1078, 440, 100, 104),
		"own0": Rect2(344, 284, 262, 62), "own1": Rect2(400, 372, 206, 96)}


func toy_rect() -> Rect2:
	return Rect2(912, 462, 64, 84)


func touch(_at: Vector2) -> String:
	_ring = 0.0
	_rings += 1
	return ["Last orders was an hour ago. ...Fine. One more.", "Ring it again and you're washing up.",
		"In the back rooms that bell meant something else. Here it just means last orders. I like it better."][(_rings - 1) % 3]


func _process(delta: float) -> void:
	super._process(delta)
	_ring += delta


func _tally(ci: CanvasItem, at: Vector2, count: int, colr: Color, hh := 18.0) -> void:
	for i in count:
		var g := i / 5
		var k := i % 5
		var x := at.x + g * 46.0
		if k < 4:
			line(ci, Vector2(x + k * 8.0, at.y + (1.0 if k % 2 == 0 else 0.0)), Vector2(x + k * 8.0 + 1.5, at.y + hh), colr, 2.0)
		else:
			line(ci, Vector2(x - 5.0, at.y + hh - 3.0), Vector2(x + 30.0, at.y + 3.0), colr, 2.0)


func _mug(ci: CanvasItem, base: Vector2, body: Color, band: Color, hot: float, seed_f: float) -> void:
	ci.draw_arc(base + Vector2(19, -18), 9.0, -1.4, 1.4, 10, body.darkened(0.15), 4.0, true)
	quad(ci, base + Vector2(-15, -34), base + Vector2(15, -34), base + Vector2(13, 0), base + Vector2(-13, 0), body)
	ell(ci, base + Vector2(0, -34), 15, 4, body.lightened(0.18), 16)
	ci.draw_rect(Rect2(base + Vector2(-14, -20), Vector2(28, 5)), band)
	steam(ci, base + Vector2(0, -38), 34, Color("#f4ead8"), hot, seed_f)


func paint_back(ci: CanvasItem) -> void:
	vgrad(ci, Rect2(0, 0, 1280, 720), pal("wall_top"), pal("wall"))
	ci.draw_rect(Rect2(0, 396, 1280, 130), pal("wainscot"))
	for i in 17:
		line(ci, Vector2(i * 80 + 22, 398), Vector2(i * 80 + 22, 524), Color(0, 0, 0, 0.28), 2.0)
	line(ci, Vector2(0, 396), Vector2(1280, 396), pal("trim"), 4.0)
	var rest := need_v("rest")
	# a porthole: she is aboard for shore leave, and it is the same porthole all week
	var pc := Vector2(972, 150)
	ci.draw_circle(pc, 50, pal("brass").darkened(0.35))
	ci.draw_circle(pc, 42, pal("night"))
	for i in 9:
		var a := i * 2.4 + 0.7
		var rr := 8.0 + fmod(i * 13.0, 30.0)
		var tw := 0.5 + 0.5 * sin(t * 1.3 + i)
		ci.draw_circle(pc + Vector2(cos(a), sin(a)) * rr, 1.2, Color(1, 1, 1, 0.35 + 0.4 * tw))
	ci.draw_arc(pc, 46, 0, TAU, 40, pal("brass"), 5.0, true)
	for i in 6:
		ci.draw_circle(pc + Vector2(cos(i * TAU / 6.0), sin(i * TAU / 6.0)) * 46, 2.5, pal("brass").lightened(0.25))
	# a shelf of mugs
	ci.draw_rect(Rect2(884, 420, 340, 8), pal("wood_dark").lightened(0.1))
	for i in 7:
		var mx := 906.0 + i * 46.0
		quad(ci, Vector2(mx - 11, 392), Vector2(mx + 11, 392), Vector2(mx + 10, 420), Vector2(mx - 10, 420), pal("wood_dark").lightened(0.04 + 0.03 * (i % 3)))
		ci.draw_arc(Vector2(mx + 13, 405), 7.0, -1.4, 1.4, 8, pal("wood_dark").lightened(0.08), 3.0, true)
	# the board
	var fr := BOARD.grow(12.0)
	ci.draw_rect(Rect2(fr.position + Vector2(5, 8), fr.size), Color(0, 0, 0, 0.45))
	ci.draw_rect(fr, pal("frame"))
	ci.draw_rect(fr, pal("frame").lightened(0.2), false, 2.0)
	ci.draw_rect(BOARD, pal("slate"))
	for i in 5:   # old chalk, wiped
		var yy := BOARD.position.y + 60.0 + i * 70.0
		ci.draw_line(Vector2(BOARD.position.x + 20 + i * 30, yy), Vector2(BOARD.end.x - 60 - i * 22, yy + 14), Color(1, 1, 1, 0.022), 26.0, true)
	var chalk := pal("ink")
	var dim := Color(pal("dim"), 0.85)
	var fb: Font = fonts.body
	var fh: Font = fonts.hand
	text(ci, fb, Vector2(88, 122), "O U T", 12, dim)
	text(ci, fb, Vector2(352, 122), "I N", 12, dim)
	line(ci, Vector2(333, 106), Vector2(334, 358), Color(chalk, 0.22), 2.0)
	line(ci, Vector2(80, 364), Vector2(598, 362), Color(chalk, 0.22), 2.0)
	# your name on the board, one mark a heart
	var who := String(ctx.get("player", "you")).to_upper().substr(0, 12)
	text(ci, fh, Vector2(350, 262), who, 24, chalk)
	_tally(ci, Vector2(350 + fh.get_string_size(who, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 14.0, 244), clampi(int(ctx.get("hearts", 0)), 0, 20), Color(pal("accent"), 0.95))
	# her own two: the board itself, and somewhere new
	var n0 := own_need(0)
	text(ci, fb, Vector2(350, 300), String(n0.get("label", "The board")).to_upper(), 11, dim)
	_tally(ci, Vector2(352, 310), steps(own_v(0), 5) * 5, Color(chalk, 0.9))
	if steps(own_v(0), 5) == 0:
		text(ci, fh, Vector2(352, 330), "nobody's heckled since Tuesday", 18, Color(chalk, 0.4))
	var n1 := own_need(1)
	text(ci, fb, Vector2(408, 392), String(n1.get("label", "New places")).to_upper(), 11, dim)
	var seen := steps(own_v(1), 5)
	for i in 5:
		var p := Vector2(420 + i * 40.0, 428 + (8.0 if i % 2 == 1 else -6.0))
		if i < 4:
			var q := Vector2(420 + (i + 1) * 40.0, 428 + (8.0 if (i + 1) % 2 == 1 else -6.0))
			for d in 4:
				ci.draw_line(p.lerp(q, d / 4.0 + 0.06), p.lerp(q, d / 4.0 + 0.16), Color(chalk, 0.35), 1.5, true)
		if i < seen:
			ci.draw_circle(p, 6.0, Color(chalk, 0.9))
		else:
			ci.draw_arc(p, 6.0, 0, TAU, 16, Color(chalk, 0.4), 1.5, true)
	# chalk tray
	ci.draw_rect(Rect2(fr.position.x + 30, fr.end.y - 2, fr.size.x - 60, 8), pal("frame").darkened(0.2))
	ci.draw_rect(Rect2(150, fr.end.y - 7, 22, 6), chalk)
	ci.draw_rect(Rect2(196, fr.end.y - 9, 44, 8), Color(pal("her"), 0.8))
	# lamp 3: her light. It burns steady when she is rested.
	var lp := Vector2(1142, 176)
	line(ci, Vector2(1142, 56), lp + Vector2(0, -30), pal("brass").darkened(0.3), 2.0)
	var f := flicker(1.0, 9.0, 0.42 * (1.0 - rest))
	light(ci, lp + Vector2(0, 14), 150.0 + 230.0 * rest, pal("light"), (0.16 + 0.34 * rest) * f)
	quad(ci, lp + Vector2(-12, -30), lp + Vector2(12, -30), lp + Vector2(26, -8), lp + Vector2(-26, -8), pal("brass"))
	quad(ci, lp + Vector2(-18, -8), lp + Vector2(18, -8), lp + Vector2(14, 34), lp + Vector2(-14, 34), Color(pal("light"), 0.16 + 0.25 * rest))
	ci.draw_rect(Rect2(lp + Vector2(-16, 34), Vector2(32, 6)), pal("brass").darkened(0.2))
	flame(ci, lp + Vector2(0, 32), 10.0 + 18.0 * rest, pal("light").lightened(0.2), 0.95 * f, 3.0)
	# the little slate that hangs from it: closing up
	var rr := Rect2(1004, 256, 240, 62)
	line(ci, lp + Vector2(-4, 40), rr.position + Vector2(40, 0), Color(pal("dim"), 0.5), 1.5)
	line(ci, lp + Vector2(4, 40), rr.position + Vector2(200, 0), Color(pal("dim"), 0.5), 1.5)
	ci.draw_rect(rr.grow(4), pal("frame"))
	ci.draw_rect(rr, pal("slate"))
	vignette(ci, 0.9)


func paint_front(ci: CanvasItem) -> void:
	var rest := need_v("rest")
	# the counter
	vgrad(ci, Rect2(0, BAR_Y, 1280, 44), pal("wood").lightened(0.06), pal("wood").darkened(0.12))
	line(ci, Vector2(0, BAR_Y + 1), Vector2(1280, BAR_Y + 1), pal("wood").lightened(0.3), 2.0)
	vgrad(ci, Rect2(0, BAR_Y + 44, 1280, 160), pal("wood_dark"), pal("wood_dark").darkened(0.45))
	for i in 9:
		line(ci, Vector2(i * 160 + 40, BAR_Y + 46), Vector2(i * 160 + 40, 720), Color(0, 0, 0, 0.3), 2.0)
	line(ci, Vector2(0, 700), Vector2(1280, 700), Color(pal("brass"), 0.5), 4.0)
	pool(ci, Vector2(1120, BAR_Y + 22), 300, 34, pal("light"), 0.10 + 0.22 * rest)
	# two mugs: hers has the red band. The nearer they stand, the closer you are.
	var close := need_v("closeness")
	var gap := lerpf(150.0, 34.0, close)
	_mug(ci, Vector2(472 - gap * 0.5, BAR_Y + 26), Color("#8d8478"), Color("#6c655c"), clampf((close - 0.55) * 2.0, 0.0, 0.8), 0.0)
	_mug(ci, Vector2(472 + gap * 0.5, BAR_Y + 26), Color("#8d8478"), pal("her"), clampf((close - 0.55) * 2.0, 0.0, 0.8), 2.0)
	# a towel with a red stripe
	quad(ci, Vector2(606, BAR_Y + 10), Vector2(676, BAR_Y + 8), Vector2(684, BAR_Y + 30), Vector2(612, BAR_Y + 34), Color("#d9cdb8"))
	line(ci, Vector2(612, BAR_Y + 26), Vector2(683, BAR_Y + 23), pal("her"), 3.0)
	# the last-orders bell (a toy: ring it)
	var sw := 0.0 if reduced else sin(_ring * 16.0) * 0.5 * exp(-_ring * 2.2)
	line(ci, Vector2(944, BAR_Y + 26), Vector2(944, BAR_Y - 44), pal("brass").darkened(0.3), 3.0)
	line(ci, Vector2(944, BAR_Y - 44), Vector2(960, BAR_Y - 44), pal("brass").darkened(0.3), 3.0)
	ci.draw_set_transform(Vector2(960, BAR_Y - 44), sw, Vector2.ONE)
	quad(ci, Vector2(-7, 2), Vector2(7, 2), Vector2(13, 24), Vector2(-13, 24), pal("brass"))
	ci.draw_circle(Vector2(0, 28), 3.5, pal("brass").darkened(0.3))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	ell(ci, Vector2(944, BAR_Y + 27), 14, 4, pal("brass").darkened(0.35), 14)
	# the little board from beside her bed: one mark for what is only yours
	var lb := Rect2(1092, 452, 72, 84)
	var kept := steps(need_v("intimacy"), 5)
	quad(ci, lb.position + Vector2(6, 0), lb.position + Vector2(lb.size.x + 6, 4), lb.end + Vector2(-2, 0), lb.position + Vector2(-4, lb.size.y), pal("frame"))
	quad(ci, lb.position + Vector2(11, 6), lb.position + Vector2(lb.size.x, 9), lb.end + Vector2(-7, -6), lb.position + Vector2(2, lb.size.y - 7), pal("slate").lightened(0.03 + 0.1 * glow))
	_tally(ci, lb.position + Vector2(16, 30), kept, Color(pal("ink"), 0.95), 20.0)
	# the gate light: a candle she lights beside it when the night is yours
	var cp := Vector2(1210, BAR_Y + 24)
	ci.draw_rect(Rect2(cp + Vector2(-9, -26), Vector2(18, 26)), Color("#d8cdb6").darkened(0.25 * (1.0 - glow)))
	ell(ci, cp + Vector2(0, 0), 15, 4, pal("brass").darkened(0.2), 14)
	if glow > 0.02:
		light(ci, cp + Vector2(0, -34), 150.0 * glow, pal("light"), 0.5 * glow * flicker(5.0))
		flame(ci, cp + Vector2(0, -26), 18.0 * glow, pal("light").lightened(0.25), glow, 5.0)
		ci.draw_rect(Rect2(82, 374, 300, 92), Color(pal("light"), 0.05 * glow))
	else:
		line(ci, cp + Vector2(0, -26), cp + Vector2(0, -31), Color("#2a2420"), 2.0)


func paint_person(ci: CanvasItem, feet: Vector2, h: float, breath: float, lean: float) -> void:
	silhouette(ci, feet, h, {"tone": Color("#2b1f1b"), "accent": pal("her"), "side": 1.0,
		"pose": "bar", "hair_style": "ponytail", "wear": "apron", "cloth": true}, breath, lean)


func person_lights(is_painted: bool) -> Array:
	var who := person()
	var f: Vector2 = who.feet
	var h := float(who.h)
	if is_painted:      # the painting keeps its own light; the candle only warms it
		return [{"at": f + Vector2(0.26, -0.6) * h, "r": 0.42 * h, "c": pal("light"), "a": 0.16 * glow * flicker(5.0)}]
	return [
		{"at": f + Vector2(0.2, -0.95) * h, "r": 0.5 * h, "c": pal("light"), "a": 0.42 * flicker(1.0, 5.0, 0.06)},
		{"at": f + Vector2(-0.26, -0.72) * h, "r": 0.34 * h, "c": pal("slate").lightened(0.5), "a": 0.14},
		{"at": f + Vector2(0.26, -0.6) * h, "r": 0.4 * h, "c": pal("light"), "a": 0.4 * glow * flicker(5.0)},
	]
