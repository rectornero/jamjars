extends "res://scripts/warm/hub_room.gd"
## Martin's chapel alcove, one candle short. A priest who grew up behind a card table: the places you could
## go are candles in the niches around him, each with a square of altar linen; the cards he only bets on
## sure things with lie on the rail. When the night is yours, every candle dims but the one by his hand.
## From Our Place: quiet (an hour nobody kneels, confesses or asks for odds), the flock, the bell,
## "Sure Things" (higher or lower, loser makes breakfast).

const RAIL_Y := 548.0
const NICHES := [Vector2(150, 352), Vector2(262, 196), Vector2(420, 104), Vector2(1050, 196), Vector2(1150, 352)]

var _flip := 9.0
var _flips := 0


func look() -> Dictionary:
	return {
		"title": "The chapel alcove, one candle short",
		"style": "cloth", "font": "hand", "size": 23, "small": 10,
		"own": [["quiet"], ["flock"]],
		"heart": Vector2(1180, 612),
		"pal": {"stone": "#3a3a40", "stone2": "#2c2c33", "shadow": "#1d1c22", "paper": "#e8e1d0", "ink": "#3a3530", "wax": "#f2e6c4",
			"accent": "#d9a441", "light": "#f0b85a", "ribbon": "#7a1f2b", "moon": "#c9d3e6", "felt": "#2f4a3c", "note": "#8a5a10",
			"card": "#17161b", "card_ink": "#efe8da"},
		"lines": {
			"hello": ["Come in. Nobody's confessing tonight. Except possibly me.", "Sit. The candles don't mind company.", "Odds you'd come by tonight? I had them at one in one."],
			"open": "Only one candle left lit. I'd call that a sure thing. Stay?",
			"closed": "Stay a while. Just stay. That's enough for tonight.",
			"caught": ["Staring at a priest. Bold.", "You'd make a terrible card player. I can read every thought.", "...Fine. Look. I'll pretend to pray."],
			"still": "There. That's the hour I never get. Thank you.",
		},
	}


func person() -> Dictionary:
	return {"feet": Vector2(660, 1050), "h": 900.0}


func layout(place_count: int) -> Dictionary:
	var go: Array = []
	for i in place_count:
		var n: Vector2 = NICHES[i % NICHES.size()]
		go.append({"rect": Rect2(n.x - 92, n.y + 50, 184, 46), "tilt": 0.0})
	return {"go": go,
		"help": {"rect": Rect2(890, 614, 236, 50), "tilt": 0.0},
		"rest": {"rect": Rect2(806, 214, 176, 46), "tilt": 0.0},
		"mini": {"rect": Rect2(176, 614, 214, 50), "tilt": 0.0},
		"night": {"rect": Rect2(462, 614, 228, 54), "tilt": 0.0}}


func need_spots() -> Dictionary:
	return {"rest": Rect2(868, 58, 56, 150), "closeness": Rect2(300, 520, 110, 40), "intimacy": Rect2(1150, 500, 100, 48),
		"own0": Rect2(40, 470, 80, 76), "own1": Rect2(960, 466, 170, 82)}


func toy_rect() -> Rect2:
	return Rect2(748, 520, 44, 34)


func touch(_at: Vector2) -> String:
	_flip = 0.0
	_flips += 1
	return ["Heads. ...It's always heads. Two-headed coin. Don't tell the flock.", "Heads again. Sure thing.", "You keep flipping it like it might change. I admire that."][(_flips - 1) % 3]


func _process(delta: float) -> void:
	super._process(delta)
	_flip += delta


## How bright the niche candles are: all of them on an ordinary evening, all but one when the night is yours.
func _niche_light() -> float:
	return 1.0 - 0.75 * glow


func paint_back(ci: CanvasItem) -> void:
	var rest := need_v("rest")
	vgrad(ci, Rect2(0, 0, 1280, RAIL_Y), pal("stone"), pal("shadow"))
	for r in 9:       # ashlar courses
		var y := 30.0 + r * 58.0
		line(ci, Vector2(0, y), Vector2(1280, y), Color(0, 0, 0, 0.22), 1.5)
		for k in 10:
			var x := k * 140.0 + (70.0 if r % 2 == 0 else 0.0)
			line(ci, Vector2(x, y), Vector2(x, y + 58.0), Color(0, 0, 0, 0.16), 1.5)
	# the arch over him
	ci.draw_polyline(arc_pts(Vector2(660, 560), 330, 470, PI, TAU, 40), Color(pal("stone").lightened(0.12), 0.8), 6.0, true)
	ci.draw_polyline(arc_pts(Vector2(660, 560), 312, 450, PI, TAU, 40), Color(0, 0, 0, 0.3), 3.0, true)
	# the window slit with the moon: his rest. A full, clear moon when he has slept.
	var ws := Rect2(878, 66, 36, 136)
	ci.draw_rect(ws.grow(6), pal("stone").lightened(0.08))
	ci.draw_rect(ws, Color("#10131c"))
	ci.draw_circle(ws.position + Vector2(18, 40), 12, pal("moon").darkened(0.5 * (1.0 - rest)))
	if rest < 0.6:
		ci.draw_circle(ws.position + Vector2(18 + 12.0 * rest + 4.0, 36), 11, Color("#10131c"))
	light(ci, ws.get_center(), 140.0 + 120.0 * rest, pal("moon"), 0.06 + 0.12 * rest)
	ci.draw_colored_polygon(PackedVector2Array([ws.position + Vector2(0, 136), ws.end, ws.end + Vector2(70, 260), ws.position + Vector2(-40, 396)]), Color(pal("moon"), 0.03 + 0.05 * rest))
	# the niches: one for every place you could go, a candle in each
	var places: Array = ctx.get("places", [])
	var nl := _niche_light()
	for i in places.size():
		var n: Vector2 = NICHES[i % NICHES.size()]
		var lit_it := hot == "go" and hot_key == String(places[i].get("id", ""))
		var top := PackedVector2Array([n + Vector2(-30, 40), n + Vector2(-30, -10)])
		top.append_array(arc_pts(n + Vector2(0, -10), 30, 34, PI, TAU, 12))
		top.append(n + Vector2(30, 40))
		ci.draw_colored_polygon(top, pal("shadow").darkened(0.2))
		ci.draw_polyline(top, Color(pal("stone").lightened(0.15), 0.7), 2.0, true)
		var cb := n + Vector2(0, 38)
		var fav := bool(places[i].get("fav", false))
		ci.draw_rect(Rect2(cb + Vector2(-6, -26 - (8 if fav else 0)), Vector2(12, 26 + (8 if fav else 0))), pal("wax"))
		var a := (1.0 if lit_it else nl)
		light(ci, cb + Vector2(0, -36), 70.0 * a, pal("light"), 0.5 * a * flicker(i * 1.7, 5.0, 0.15))
		flame(ci, cb + Vector2(0, -26 - (8 if fav else 0)), 13.0 * a, pal("light").lightened(0.2), maxf(a, 0.15), i * 1.7)
	# the hourglass of his quiet: how much of the hour is still his
	var hg := Vector2(80, 508)
	var q := own_v(0)
	quad(ci, hg + Vector2(-20, -34), hg + Vector2(20, -34), hg + Vector2(3, 0), hg + Vector2(-3, 0), Color(pal("wax"), 0.16))
	quad(ci, hg + Vector2(-3, 0), hg + Vector2(3, 0), hg + Vector2(20, 34), hg + Vector2(-20, 34), Color(pal("wax"), 0.16))
	var top_h := 30.0 * q
	quad(ci, hg + Vector2(-20.0 * top_h / 34.0, -top_h), hg + Vector2(20.0 * top_h / 34.0, -top_h), hg + Vector2(3, -1), hg + Vector2(-3, -1), pal("accent").darkened(0.15))
	var low := 30.0 * (1.0 - q)
	quad(ci, hg + Vector2(-20, 34 - low), hg + Vector2(20, 34 - low), hg + Vector2(20, 34), hg + Vector2(-20, 34), pal("accent").darkened(0.15))
	ci.draw_rect(Rect2(hg + Vector2(-24, -40), Vector2(48, 6)), pal("stone").lightened(0.2))
	ci.draw_rect(Rect2(hg + Vector2(-24, 34), Vector2(48, 6)), pal("stone").lightened(0.2))
	vignette(ci, 0.85)


func paint_front(ci: CanvasItem) -> void:
	var y := RAIL_Y
	# the altar rail in front of him
	vgrad(ci, Rect2(0, y, 1280, 20), pal("stone").lightened(0.22), pal("stone").lightened(0.05))
	vgrad(ci, Rect2(0, y + 20, 1280, 720 - y - 20), pal("stone2"), pal("shadow").darkened(0.3))
	for k in 12:
		line(ci, Vector2(k * 116 + 40, y + 20), Vector2(k * 116 + 40, 720), Color(0, 0, 0, 0.2), 2.0)
	# the felt where the cards are dealt: Sure Things (higher or lower)
	var felt := Rect2(190, y - 6, 190, 10)
	ci.draw_rect(felt, pal("felt"))
	for k in 5:
		var cp := Vector2(214 + k * 30, y - 8)
		ci.draw_set_transform(cp, -0.1 + k * 0.05, Vector2.ONE)
		ci.draw_rect(Rect2(-11, -30, 22, 30), pal("paper") if k == 4 or hot == "mini" else Color("#7a2a34"))
		ci.draw_rect(Rect2(-11, -30, 22, 30), Color(0, 0, 0, 0.4), false, 1.0)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# two cards face down, his and yours, nearer the closer you are
	var close := need_v("closeness")
	var gap := lerpf(70.0, 24.0, close)
	for sx in [-1.0, 1.0]:
		var cp2 := Vector2(354 + sx * gap * 0.5, y)
		ci.draw_rect(Rect2(cp2 + Vector2(-12, -34), Vector2(24, 34)), Color("#7a2a34") if sx < 0 else Color("#2a3e7a"))
		ci.draw_rect(Rect2(cp2 + Vector2(-9, -31), Vector2(18, 28)), Color(pal("wax"), 0.35), false, 1.0)
	# the coin he flips
	var cn := Vector2(770, y - 10)
	var spin := 1.0 if reduced else absf(cos(clampf(_flip, 0.0, 1.2) * 14.0))
	if _flip < 1.2 and not reduced:
		cn += Vector2(0, -sin(_flip / 1.2 * PI) * 60.0)
	ell(ci, cn, 12.0 * maxf(spin, 0.15), 12, pal("accent"), 16)
	ell(ci, cn, 8.0 * maxf(spin, 0.15), 8, pal("accent").lightened(0.25), 12)
	# the flock: a votive lit for every one of his people looked after, and the bell
	var fl := steps(own_v(1), 5)
	for k in 5:
		var vp := Vector2(980 + k * 28, y)
		ci.draw_rect(Rect2(vp + Vector2(-9, -18), Vector2(18, 18)), Color("#a0303c", 0.75))
		if k < fl:
			light(ci, vp + Vector2(0, -24), 26, pal("light"), 0.4 * flicker(k * 3.1, 6.0, 0.2))
			flame(ci, vp + Vector2(0, -16), 9, pal("light").lightened(0.2), 1.0, k * 3.1)
	var bl := Vector2(1112, y - 34)
	line(ci, bl + Vector2(0, -60), bl + Vector2(0, -14), Color(pal("wax"), 0.5), 2.0)
	quad(ci, bl + Vector2(-9, -16), bl + Vector2(9, -16), bl + Vector2(15, 12), bl + Vector2(-15, 12), pal("accent").darkened(0.1))
	ci.draw_circle(bl + Vector2(0, 14), 4, pal("accent").darkened(0.4))
	# kept chips, his sure things: one for every night that was yours
	var chips := steps(need_v("intimacy"), 6)
	for k in chips:
		ell(ci, Vector2(1200, y - 4 - k * 5), 15, 5, pal("accent") if k % 2 == 0 else pal("paper"), 16)
	# the sermon by lamplight: the book and its little lamp
	var bk := Vector2(1006, y - 4)
	quad(ci, bk + Vector2(-56, -4), bk + Vector2(0, -12), bk + Vector2(0, 0), bk + Vector2(-56, 6), pal("paper"))
	quad(ci, bk + Vector2(0, -12), bk + Vector2(56, -4), bk + Vector2(56, 6), bk + Vector2(0, 0), pal("paper").darkened(0.06))
	# the one candle by his hand: the night
	var nc := Vector2(576, y)
	ci.draw_rect(Rect2(nc + Vector2(-8, -54), Vector2(16, 54)), pal("wax").darkened(0.1 * (1.0 - glow)))
	ci.draw_rect(Rect2(nc + Vector2(-8, -20), Vector2(16, 6)), pal("ribbon"))
	if glow > 0.02:
		light(ci, nc + Vector2(0, -64), 200.0 * glow, pal("light"), 0.45 * glow * flicker(9.0))
		flame(ci, nc + Vector2(0, -54), 20.0 * glow, pal("light").lightened(0.25), glow, 9.0)
	else:
		line(ci, nc + Vector2(0, -54), nc + Vector2(1, -60), Color("#2a2420"), 2.0)
	vignette(ci, 0.3)


func paint_person(ci: CanvasItem, feet: Vector2, h: float, breath: float, lean: float) -> void:
	silhouette(ci, feet, h, {"tone": Color("#1c1a22"), "accent": pal("accent"), "side": 1.0,
		"pose": "cup", "hair_style": "beret", "wear": "coat", "sw": 0.104, "ww": 0.074, "hw": 0.094}, breath, lean)


func person_lights(is_painted: bool) -> Array:
	var who := person()
	var f: Vector2 = who.feet
	var h := float(who.h)
	if is_painted:
		return [{"at": f + Vector2(-0.1, -0.6) * h, "r": 0.4 * h, "c": pal("light"), "a": 0.14 * glow}]
	return [
		{"at": f + Vector2(0.28, -0.98) * h, "r": 0.42 * h, "c": pal("moon"), "a": 0.1 + 0.2 * need_v("rest")},
		{"at": f + Vector2(-0.1, -0.6) * h, "r": 0.4 * h, "c": pal("light"), "a": 0.4 * glow},
	]
