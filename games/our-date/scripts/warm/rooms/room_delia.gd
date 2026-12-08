extends "res://scripts/warm/hub_room.gd"
## Delia, warden-conductor of Sonnet's resonance hall, on holiday with the crew after the tour (Our Place canon,
## scripts/extra/delia.gd, v1.7). Her three places come from scenes.gd (the dock garden at dawn, the fountain court,
## her room by the sea wall); this file gives them her lines, palette, toy line and stand-in.
## Her own needs: the forks (something to keep in tune) and the Gardens (somewhere green that listens back).
## The drawing below is her earlier room (a table with tags). It is no longer shown, because every person now
## opens in their three places; it stays only as a fallback for a save that lacks scenes.

const TABLE_Y := 520.0
const EDGE_Y := 604.0
const LOAF_X := [690.0, 815.0, 940.0, 1065.0, 1190.0, 590.0]

var _sway := 9.0
var _touches := 0


func look() -> Dictionary:
	return {
		"title": "Delia's dock garden, at dawn",
		"style": "tag", "font": "title", "size": 16, "small": 10,
		"own": [["forks", "fork", "tune"], ["gardens", "garden", "chime"]],
		"heart": Vector2(34, 618),
		"pal": {"note": "#8a3b22", "wall_top": "#2a3a52", "wall": "#1a2433", "wood": "#7c6753", "wood_dark": "#43362b", "flour": "#e6ecdf", "brick": "#55654c",
			"brick_dark": "#2f3a2b", "light": "#f2b45a", "paper": "#caa878", "ink": "#3a2a20", "dim": "#8e8a7a", "shadow": "#10131b",
			"accent": "#b08a3a", "wheat": "#c9a24a", "sky": "#4a6a8f", "crust": "#a8733f", "dough": "#e3c9a0", "card": "#12141b", "card_ink": "#efe6d6"},
		"lines": {
			"hello": ["Good morning. I said it to the sea first. You're second. Second is very high.", "Sit. Mind the pots. That one's in A.",
				"You came out before the round. ...There's no round. I keep forgetting. Sit anyway."],
			"open": "I checked my door twice tonight. Both times I left it open.",
			"closed": "Not tonight. I'm still listening to the hull. Sit with me until it stops?",
			"caught": ["You're watching my hands. Everyone watches my hands. ...You can.", "Is something flat? You've got the face people make when something's flat.",
				"I was counting chimes. I've lost count. Your fault."],
			"still": "Strike, listen, let it ring. ...You're doing it. You're listening.",
		},
	}


func person() -> Dictionary:
	return {"feet": Vector2(500, 993), "h": 860.0, "face": Rect2(444, 150, 112, 128)}


func layout(place_count: int) -> Dictionary:
	var go: Array = []
	for i in place_count:
		var cx: float = LOAF_X[i % LOAF_X.size()]
		var y := 618.0 if i % 2 == 0 else 666.0
		var x := clampf(cx - 95.0, 12.0, 1268.0 - 190.0)
		go.append({"rect": Rect2(x, y, 190, 44), "string": Vector2(cx, EDGE_Y - 2.0), "tilt": 0.02 if i % 2 == 0 else -0.02})
	return {"go": go,
		"help": {"rect": Rect2(178, 340, 190, 50), "string": Vector2(206, 326), "tilt": -0.03},
		"rest": {"rect": Rect2(966, 452, 236, 50), "string": Vector2(1000, 430), "tilt": 0.02},
		"mini": {"rect": Rect2(372, 624, 208, 52), "string": Vector2(486, EDGE_Y - 2.0), "tilt": -0.02},
		"night": {"rect": Rect2(44, 440, 214, 58), "string": Vector2(74, 418), "tilt": 0.03}}


func need_spots() -> Dictionary:
	return {"rest": Rect2(1010, 258, 150, 130), "closeness": Rect2(240, 528, 140, 66), "intimacy": Rect2(50, 524, 170, 72),
		"own0": Rect2(752, 150, 160, 190), "own1": Rect2(412, 534, 180, 62)}


func toy_rect() -> Rect2:
	return Rect2(646, 150, 88, 200)


func touch(_at: Vector2) -> String:
	_sway = 0.0
	_touches += 1
	return ["That one's a little sharp. On purpose. You'll know which.", "Don't fix it. I know. I want to. Don't let me.",
		"Every chime on this dock is tuned to the ship. The ship's a quarter-tone flat. So is the dock. So am I, a bit."][(_touches - 1) % 3]


func _process(delta: float) -> void:
	super._process(delta)
	_sway += delta


func _loaf(ci: CanvasItem, c: Vector2, rx: float, ry: float, colr: Color, star := false) -> void:
	ell(ci, c + Vector2(0, ry * 0.5), rx * 1.05, ry * 0.45, Color(0, 0, 0, 0.3), 18)
	ell(ci, c, rx, ry, colr, 22)
	ell(ci, c + Vector2(-rx * 0.1, -ry * 0.3), rx * 0.78, ry * 0.5, colr.lightened(0.16), 20)
	if star:
		for k in 5:
			var a := -PI * 0.5 + k * TAU / 5.0
			line(ci, c + Vector2(0, -ry * 0.25), c + Vector2(cos(a) * rx * 0.34, -ry * 0.25 + sin(a) * ry * 0.5), colr.darkened(0.35), 1.6)
	else:
		for k in 3:
			var x := c.x + (k - 1) * rx * 0.42
			line(ci, Vector2(x - 4, c.y - ry * 0.55), Vector2(x + 5, c.y - ry * 0.05), colr.darkened(0.3), 2.0)


func paint_back(ci: CanvasItem) -> void:
	vgrad(ci, Rect2(0, 0, 1280, 720), pal("wall_top"), pal("wall"))
	var rest := need_v("rest")
	# the stairs to her room under the eaves: the night is a lamp lit up there
	var door := Rect2(36, 190, 150, 330)
	ci.draw_rect(door.grow(8), pal("wood_dark").darkened(0.2))
	ci.draw_rect(door, pal("shadow"))
	for i in 5:
		var y := door.end.y - 40.0 - i * 44.0
		quad(ci, Vector2(door.position.x + i * 14.0, y), Vector2(door.end.x, y - 8.0), Vector2(door.end.x, y + 36.0), Vector2(door.position.x + i * 14.0, y + 44.0), pal("wood_dark").darkened(0.45 - 0.05 * i).lerp(pal("light"), 0.22 * glow * (i + 1) / 5.0))
	var lamp := Vector2(150, 236)
	ci.draw_rect(Rect2(lamp + Vector2(-9, 0), Vector2(18, 22)), Color("#3a342c").lerp(pal("light").lightened(0.3), glow))
	quad(ci, lamp + Vector2(-12, 0), lamp + Vector2(12, 0), lamp + Vector2(7, -9), lamp + Vector2(-7, -9), Color("#5a4a34"))
	light(ci, lamp + Vector2(0, 14), 210.0 * glow, pal("light"), 0.6 * glow * flicker(2.0))
	# a window: still dark out, one lamp on down the hill
	var win := Rect2(214, 100, 140, 150)
	ci.draw_rect(win.grow(7), pal("wood_dark"))
	vgrad(ci, win, pal("sky").darkened(0.35), pal("sky"))
	light(ci, Vector2(302, 214), 26, pal("light"), 0.55 * flicker(4.0, 3.0, 0.2))
	ci.draw_circle(Vector2(302, 214), 2.2, pal("light").lightened(0.4))
	line(ci, Vector2(win.position.x + 70, win.position.y), Vector2(win.position.x + 70, win.end.y), pal("wood_dark"), 5.0)
	line(ci, Vector2(win.position.x, win.position.y + 75), Vector2(win.end.x, win.position.y + 75), pal("wood_dark"), 5.0)
	# the recipe tins, in Rosa's order
	ci.draw_rect(Rect2(196, 322, 168, 7), pal("wood_dark").lightened(0.12))
	var tins := ["#7a5a4a", "#5f6d6a", "#8a7a52", "#6a4d5a", "#57687a", "#8a6248"]
	for i in tins.size():
		var tx := 202.0 + i * 26.0
		ci.draw_rect(Rect2(tx, 292 - (i % 2) * 4.0, 22, 30 + (i % 2) * 4.0), Color(tins[i]))
		ci.draw_rect(Rect2(tx - 1, 289 - (i % 2) * 4.0, 24, 5), Color(tins[i]).lightened(0.2))
		ci.draw_rect(Rect2(tx + 4, 304, 14, 8), Color(pal("flour"), 0.55))
	# Rosa's apron on its hook (touch it: it sways)
	var hook := Vector2(690, 152)
	var sw := 0.0 if reduced else sin(_sway * 5.0) * 0.12 * exp(-_sway * 1.2)
	ci.draw_circle(hook, 4.0, Color("#5a4a34"))
	ci.draw_set_transform(hook, sw, Vector2.ONE)
	ci.draw_arc(Vector2(0, 16), 16, PI, TAU, 12, Color(pal("flour"), 0.6), 3.0, true)
	quad(ci, Vector2(-18, 18), Vector2(18, 18), Vector2(24, 70), Vector2(-24, 70), Color(pal("flour"), 0.78))
	quad(ci, Vector2(-34, 70), Vector2(34, 70), Vector2(40, 190), Vector2(-40, 190), Color(pal("flour"), 0.78))
	ci.draw_rect(Rect2(-16, 104, 32, 30), Color(pal("flour").darkened(0.12), 0.8), false, 2.0)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# the batch: full shelves when she has finished what she started
	var have := steps(own_v(0), 8)
	for sh in 2:
		var sy := 214.0 + sh * 92.0
		ci.draw_rect(Rect2(756, sy, 152, 7), pal("wood_dark").lightened(0.12))
		for k in 4:
			var c := Vector2(778.0 + k * 36.0, sy - 11.0)
			if sh * 4 + k < have:
				_loaf(ci, c, 16, 11, pal("crust"))
			else:
				ci.draw_arc(c + Vector2(0, 6), 12, 0, TAU, 14, Color(pal("flour"), 0.12), 1.5, true)
	# the oven: her light. It glows steady when she is rested.
	var oc := Vector2(1085, 318)
	var f := flicker(1.0, 6.0, 0.4 * (1.0 - rest))
	light(ci, oc + Vector2(0, 20), 170.0 + 220.0 * rest, pal("light"), (0.12 + 0.3 * rest) * f)
	ci.draw_colored_polygon(arc_pts(oc, 172, 176, PI, TAU, 26), pal("brick"))
	ci.draw_rect(Rect2(oc.x - 172, oc.y - 1, 344, 124), pal("brick"))
	for i in 5:
		ci.draw_arc(oc, 172.0 - i * 20.0, PI, TAU, 26, Color(pal("brick_dark"), 0.5), 2.0, true)
	for i in 9:
		var a := PI + (i + 0.5) * PI / 9.0
		line(ci, oc + Vector2(cos(a), sin(a)) * 92.0, oc + Vector2(cos(a), sin(a)) * 172.0, Color(pal("brick_dark"), 0.5), 2.0)
	ci.draw_colored_polygon(arc_pts(oc + Vector2(0, 26), 84, 70, PI, TAU, 22), pal("brick_dark").darkened(0.5))
	ci.draw_rect(Rect2(oc.x - 84, oc.y + 25, 168, 46), pal("brick_dark").darkened(0.5))
	light(ci, oc + Vector2(0, 52), 46.0 + 60.0 * rest, pal("light"), (0.35 + 0.55 * rest) * f)
	for i in 5:
		flame(ci, oc + Vector2(-48 + i * 24, 70), (8.0 + 26.0 * rest) * (0.7 + 0.3 * sin(i * 2.3)), pal("light").lightened(0.15), 0.85 * f, i * 1.7)
	ci.draw_rect(Rect2(oc.x - 96, oc.y + 70, 192, 10), pal("brick_dark"))
	quad(ci, oc + Vector2(-124, -30), oc + Vector2(-98, -24), oc + Vector2(-98, 72), oc + Vector2(-124, 78), Color("#2a2420"))
	vignette(ci, 0.85)


func paint_front(ci: CanvasItem) -> void:
	var rest := need_v("rest")
	# Rosa's table
	vgrad(ci, Rect2(0, TABLE_Y, 1280, EDGE_Y - TABLE_Y), pal("wood").darkened(0.08), pal("wood").lightened(0.05))
	line(ci, Vector2(0, TABLE_Y + 1), Vector2(1280, TABLE_Y + 1), pal("wood").lightened(0.25), 2.0)
	for i in 7:   # flour
		pool(ci, Vector2(120.0 + i * 180.0, TABLE_Y + 34.0 + (i % 3) * 12.0), 120, 22, pal("flour"), 0.10 + 0.05 * (i % 2))
	pool(ci, Vector2(500, 566), 150, 30, pal("flour"), 0.34)
	vgrad(ci, Rect2(0, EDGE_Y, 1280, 720 - EDGE_Y), pal("wood_dark"), pal("wood_dark").darkened(0.5))
	line(ci, Vector2(0, EDGE_Y), Vector2(1280, EDGE_Y), pal("wood").lightened(0.12), 3.0)
	pool(ci, Vector2(1085, TABLE_Y + 30), 300, 46, pal("light"), 0.08 + 0.2 * rest)
	# morning rolls with a star pressed in: one more for each night kept
	var kept := steps(need_v("intimacy"), 5)
	quad(ci, Vector2(60, 534), Vector2(206, 534), Vector2(214, 592), Vector2(52, 592), Color("#2c2f36"))
	for i in 5:
		var c := Vector2(84.0 + (i % 3) * 48.0 + (24.0 if i >= 3 else 0.0), 552.0 + (24.0 if i >= 3 else 0.0))
		if i < kept:
			_loaf(ci, c, 17, 11, pal("crust").lightened(0.12), true)
		else:
			ci.draw_arc(c, 12, 0, TAU, 14, Color(pal("flour"), 0.16), 1.5, true)
	# the end-crust plate: two rolls, nearer when you are closer
	var close := need_v("closeness")
	var gap := lerpf(74.0, 24.0, close)
	ell(ci, Vector2(310, 572), 64, 15, Color("#d9d2c2"), 26)
	ell(ci, Vector2(310, 570), 52, 11, Color("#e9e3d4"), 26)
	_loaf(ci, Vector2(310 - gap * 0.5, 562), 15, 10, pal("crust"))
	_loaf(ci, Vector2(310 + gap * 0.5, 562), 15, 10, pal("crust").lightened(0.08))
	# the plait: over, under, breathe. It gets further the more she can face the table.
	var done := float(steps(own_v(1), 5)) / 5.0
	var x0 := 428.0
	var x1 := 578.0
	var hot_it := hot == "mini"
	for k in 3:
		var pts := PackedVector2Array()
		for i in 31:
			var fx := float(i) / 30.0
			var x := lerpf(x0, x1, fx)
			var woven := clampf((done - fx) * 12.0 + 0.5, 0.0, 1.0)
			var y := 566.0 + lerpf((k - 1) * 13.0 * (0.4 + fx), sin(x * 0.105 + k * TAU / 3.0) * 8.0, woven)
			pts.append(Vector2(x, y))
		ci.draw_polyline(pts, pal("dough").darkened(0.18), 11.0, true)
		ci.draw_polyline(pts, pal("dough").lightened(0.1 if hot_it else 0.0), 8.0, true)
	# five loaves on the table, a place each
	var places: Array = ctx.get("places", [])
	for i in places.size():
		var c := Vector2(LOAF_X[i % LOAF_X.size()], 560.0)
		var lit := hot == "go" and hot_key == String(places[i].get("id", ""))
		_loaf(ci, c + Vector2(0, -3.0 if lit else 0.0), 46, 22, pal("crust").lightened(0.14 if lit else 0.0), bool(places[i].get("fav", false)))


func paint_person(ci: CanvasItem, feet: Vector2, h: float, breath: float, lean: float) -> void:
	silhouette(ci, feet, h, {"tone": Color("#1e1f29"), "accent": pal("wheat"), "side": 1.0,
		"pose": "table", "hair_style": "pinned", "wear": "coat", "sw": 0.102, "ww": 0.07, "hw": 0.1}, breath, lean)


func person_lights(is_painted: bool) -> Array:
	var who := person()
	var f: Vector2 = who.feet
	var h := float(who.h)
	if is_painted:
		return [{"at": f + Vector2(-0.3, -0.72) * h, "r": 0.44 * h, "c": pal("light"), "a": 0.16 * glow}]
	return [
		# the oven on her left hand side, the window behind her other shoulder, the lamp on the stairs
		{"at": f + Vector2(0.24, -0.74) * h, "r": 0.46 * h, "c": pal("light"), "a": (0.3 + 0.3 * need_v("rest")) * flicker(1.0, 6.0, 0.08)},
		{"at": f + Vector2(-0.22, -0.95) * h, "r": 0.3 * h, "c": Color("#7f97c9"), "a": 0.2},
		{"at": f + Vector2(-0.28, -0.7) * h, "r": 0.4 * h, "c": pal("light"), "a": 0.36 * glow},
	]
