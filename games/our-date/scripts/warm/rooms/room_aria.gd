extends "res://scripts/warm/hub_room.gd"
## Aria's hall after closing: brass, velvet, an empty floor. She has met everyone today and kept a little
## for herself. The places you could go are posters on the far wall; the empty floor is the dance game.
## When the night is yours the sign on the door turns to CLOSED and one lamp lights over the counter.
## From Our Place: time off (an evening the Hall doesn't get), treaty notes (four hours of Constellation
## paperwork a night), "In Step" (the dance game), "Two pens, one pile" (the help).

const COUNTER_Y := 530.0
const COUNTER_X := 380.0
const POSTERS := [Vector2(112, 186), Vector2(290, 168), Vector2(884, 160), Vector2(1052, 290), Vector2(132, 370)]
const POSTER_W := [176.0, 176.0, 196.0, 200.0, 196.0]
const DOOR := Rect2(1134, 230, 130, 300)
const POSTER_INK := ["#d9757e", "#c49a52", "#8fb3c9", "#b9a2d6", "#9fc49a"]

var _dings := 0
var _ding_t := 9.0


func look() -> Dictionary:
	return {
		"title": "The hall after closing",
		"style": "brass", "font": "title", "size": 17, "small": 10,
		"own": [["timeoff"], ["notes"]],
		"heart": Vector2(1214, 640),
		"pal": {"velvet": "#2e1a2b", "shadow": "#160d16", "brass": "#c49a52", "cream": "#f3e9d8", "accent": "#d9757e", "floor": "#5a3b2e",
			"ink": "#f3e9d8", "light": "#f0c27a", "wall": "#3a2236", "note": "#e8c58a", "paper": "#f3e9d8", "card": "#1c1019", "card_ink": "#f3e9d8"},
		"lines": {
			"hello": ["Welcome to the Hall! ...Sorry. Reflex. Hi. Just hi.", "Last guest's gone. Well. Second-to-last.", "I saved you the good stool. The one that doesn't wobble."],
			"open": "I flipped the sign. CLOSED. It's just us. ...Stay?",
			"closed": "Doors are still open, people might come in. Later?",
			"caught": ["You're looking at me like I'm the menu.", "Eyes on the hostess? ...Allowed. Tonight.", "Stop that. I'll forget which tap is barley."],
			"still": "Listen. It's so quiet you can hear the lamps hum.",
		},
	}


func person() -> Dictionary:
	return {"feet": Vector2(650, 1050), "h": 900.0}


func layout(place_count: int) -> Dictionary:
	var go: Array = []
	for i in place_count:
		var p: Vector2 = POSTERS[i % POSTERS.size()]
		var w: float = POSTER_W[i % POSTER_W.size()]
		go.append({"rect": Rect2(p.x - w * 0.5, p.y + 50, w, 44), "tilt": 0.0})
	return {"go": go,
		"help": {"rect": Rect2(812, 612, 262, 50), "tilt": 0.0},
		"rest": {"rect": Rect2(1036, 74, 184, 44), "tilt": 0.0},
		"mini": {"rect": Rect2(84, 620, 200, 50), "tilt": 0.0},
		"night": {"rect": Rect2(1104, 404, 162, 54), "tilt": 0.0}}


func need_spots() -> Dictionary:
	return {"rest": Rect2(584, 62, 112, 70), "closeness": Rect2(560, 488, 180, 44), "intimacy": Rect2(972, 474, 64, 56),
		"own0": Rect2(434, 96, 76, 76), "own1": Rect2(822, 464, 100, 66)}


func toy_rect() -> Rect2:
	return Rect2(1060, 492, 48, 38)


func touch(_at: Vector2) -> String:
	_ding_t = 0.0
	_dings += 1
	return ["Ding! ...Sorry. Habit. Nobody's coming. Just you.", "Ding. That one was for you. Service.", "Ring it once more and I'm charging you a barley."][(_dings - 1) % 3]


func _process(delta: float) -> void:
	super._process(delta)
	_ding_t += delta


func paint_back(ci: CanvasItem) -> void:
	var rest := need_v("rest")
	var hall := 1.0 - 0.6 * glow          # the hall lights drop when the night is yours
	vgrad(ci, Rect2(0, 0, 1280, COUNTER_Y), pal("wall"), pal("shadow"))
	# velvet drapes in long folds, and a brass picture rail
	for k in 18:
		var x := k * 72.0
		hgrad(ci, Rect2(x, 0, 36, 470), Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.16))
		hgrad(ci, Rect2(x + 36, 0, 36, 470), Color(0, 0, 0, 0.16), Color(0, 0, 0, 0.0))
	line(ci, Vector2(0, 118), Vector2(1280, 118), Color(pal("brass"), 0.45), 2.0)
	# the empty floor below and in front of the far wall
	vgrad(ci, Rect2(0, 470, 1280, COUNTER_Y - 470), pal("floor").darkened(0.35), pal("floor").darkened(0.1))
	# the posters: everywhere you could go together. Small, far away; the one you point at comes nearer.
	var places: Array = ctx.get("places", [])
	for i in places.size():
		var p: Vector2 = POSTERS[i % POSTERS.size()]
		var near := hot == "go" and hot_key == String(places[i].get("id", ""))
		var sc := 1.12 if near else 1.0
		var r := Rect2(p - Vector2(44, 52) * sc, Vector2(88, 96) * sc)
		ci.draw_rect(r.grow(3), Color(pal("brass"), 0.7))
		var ink := Color(POSTER_INK[i % POSTER_INK.size()])
		vgrad(ci, r, pal("cream").darkened(0.05), pal("cream").darkened(0.18))
		ci.draw_circle(r.get_center() + Vector2(0, -10) * sc, 22 * sc, Color(ink, 0.8))
		ci.draw_rect(Rect2(r.position + Vector2(10, r.size.y - 26), Vector2(r.size.x - 20, 5)), Color(ink, 0.7))
		ci.draw_rect(Rect2(r.position + Vector2(18, r.size.y - 16), Vector2(r.size.x - 36, 3)), Color(ink, 0.5))
		if bool(places[i].get("fav", false)):
			ci.draw_circle(r.position + Vector2(r.size.x - 8, 8), 5, pal("accent"))
		if hall < 0.99:
			ci.draw_rect(r.grow(3), Color(0, 0, 0, 0.45 * (1.0 - hall)))
	# the clock above the bar: a rose wedge for the evening she has kept for herself
	var ck := Vector2(472, 134)
	var off := own_v(0)
	ci.draw_circle(ck, 36, pal("brass").darkened(0.2))
	ci.draw_circle(ck, 31, pal("cream"))
	var wedge := PackedVector2Array([ck])
	wedge.append_array(arc_pts(ck, 29, 29, -PI * 0.5, -PI * 0.5 + TAU * maxf(off, 0.04) * 0.5, 16))
	ci.draw_colored_polygon(wedge, Color(pal("accent"), 0.75))
	for k in 12:
		var a := k * TAU / 12.0
		line(ci, ck + Vector2.from_angle(a) * 25, ck + Vector2.from_angle(a) * 29, Color(pal("shadow"), 0.6), 1.5)
	line(ci, ck, ck + Vector2.from_angle(-PI * 0.5 + 0.3) * 20, pal("shadow"), 2.5)
	line(ci, ck, ck + Vector2.from_angle(-PI * 0.5 + TAU * maxf(off, 0.04) * 0.5) * 26, pal("shadow"), 1.5)
	# the chandelier: her rest, how steady its candles burn. The master switch by the rest card.
	var ch := Vector2(640, 72)
	line(ci, Vector2(ch.x, 0), ch + Vector2(0, -14), Color(pal("brass"), 0.6), 2.0)
	ci.draw_polyline(arc_pts(ch, 52, 18, 0, PI, 18), pal("brass"), 3.0, true)
	for k in 5:
		var cp := ch + Vector2(-48 + k * 24, 12 + (6 if k in [1, 3] else 0) + (4 if k == 2 else 0))
		var steady := 0.3 + 0.7 * rest
		light(ci, cp + Vector2(0, -10), 60.0 * hall, pal("light"), 0.4 * hall * steady * flicker(k * 2.2, 8.0, 0.35 * (1.0 - rest)))
		ci.draw_rect(Rect2(cp + Vector2(-3, -10), Vector2(6, 10)), pal("cream"))
		flame(ci, cp + Vector2(0, -10), 9.0 * hall * (0.6 + 0.4 * steady), pal("light").lightened(0.25), hall, k * 2.2)
	light(ci, ch + Vector2(0, 40), 420.0, pal("light"), 0.1 * hall * (0.4 + 0.6 * rest))
	var sw := Rect2(1228, 122, 22, 34)
	ci.draw_rect(sw, pal("brass").darkened(0.1))
	ci.draw_rect(Rect2(sw.position + Vector2(8, 6 if glow < 0.5 else 18), Vector2(6, 10)), pal("cream"))
	# the door, and its sign: OPEN, or CLOSED when the night is yours
	ci.draw_rect(DOOR.grow(6), pal("brass").darkened(0.35))
	vgrad(ci, DOOR, pal("velvet").lightened(0.06), pal("velvet").darkened(0.3))
	ci.draw_rect(Rect2(DOOR.position + Vector2(22, 24), Vector2(DOOR.size.x - 44, 90)), Color(pal("light"), 0.08 + 0.06 * hall))
	ci.draw_circle(DOOR.position + Vector2(DOOR.size.x - 20, 170), 6, pal("brass"))
	var sg := Vector2(DOOR.get_center().x, DOOR.position.y + 74)
	line(ci, sg + Vector2(-22, -30), sg + Vector2(0, -44), Color(pal("brass"), 0.7), 1.5)
	line(ci, sg + Vector2(22, -30), sg + Vector2(0, -44), Color(pal("brass"), 0.7), 1.5)
	var flip := clampf(glow * 2.0 - 0.5, 0.0, 1.0)
	var sx := absf(cos(flip * PI))
	var shut := flip > 0.5
	ci.draw_set_transform(sg, 0.0, Vector2(maxf(sx, 0.05), 1.0))
	ci.draw_rect(Rect2(-40, -30, 80, 30), pal("accent") if shut else pal("cream"))
	ci.draw_rect(Rect2(-40, -30, 80, 30), pal("brass"), false, 1.5)
	if fonts.has("title") and sx > 0.4:
		text(ci, fonts.title, Vector2(-40, -9), "CLOSED" if shut else "OPEN", 13, pal("cream") if shut else pal("velvet"), HORIZONTAL_ALIGNMENT_CENTER, 80)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# the one lamp over the counter that is lit for the night
	var lp := Vector2(906, 300)
	line(ci, Vector2(lp.x, 0), lp + Vector2(0, -18), Color(pal("brass"), 0.5), 1.5)
	quad(ci, lp + Vector2(-8, -18), lp + Vector2(8, -18), lp + Vector2(26, 6), lp + Vector2(-26, 6), pal("brass").darkened(0.15))
	ell(ci, lp + Vector2(0, 7), 10, 4, pal("light").lerp(pal("shadow"), 1.0 - glow), 12)
	if glow > 0.02:
		light(ci, lp + Vector2(0, 30), 300.0 * glow, pal("light"), 0.4 * glow)
		ci.draw_colored_polygon(PackedVector2Array([lp + Vector2(-24, 8), lp + Vector2(24, 8), lp + Vector2(150, COUNTER_Y - lp.y), lp + Vector2(-150, COUNTER_Y - lp.y)]), Color(pal("light"), 0.07 * glow))
	vignette(ci, 0.8)


func paint_front(ci: CanvasItem) -> void:
	var y := COUNTER_Y
	var x0 := COUNTER_X
	# the dance floor, lower left: In Step. Two chalk feet waiting for the next song.
	ci.draw_rect(Rect2(0, y - 10, x0, 730 - y), pal("floor"))
	for k in 9:
		line(ci, Vector2(k * 46.0, y - 10), Vector2(k * 46.0 - 30, 720), Color(0, 0, 0, 0.18), 1.5)
	pool(ci, Vector2(184, 600), 150, 46, pal("light"), 0.14 + (0.12 if hot == "mini" else 0.0))
	for f in 2:
		var fp := Vector2(150 + f * 60, 586 - f * 10)
		ell(ci, fp, 9, 16, Color(pal("cream"), 0.32), 14)
		ell(ci, fp + Vector2(18, 4), 9, 16, Color(pal("cream"), 0.24), 14)
	# the counter: brass-edged wood
	vgrad(ci, Rect2(x0, y, 1280 - x0, 16), pal("brass").darkened(0.05), pal("brass").darkened(0.35))
	vgrad(ci, Rect2(x0, y + 16, 1280 - x0, 720 - y - 16), pal("floor").darkened(0.15), pal("shadow"))
	hgrad(ci, Rect2(x0 - 22, y + 8, 22, 720 - y - 8), pal("shadow").darkened(0.2), pal("floor").darkened(0.45))
	ell(ci, Vector2(x0, y + 8), 10, 8, pal("brass"), 16)
	for k in 6:
		line(ci, Vector2(x0 + 30 + k * 150, y + 16), Vector2(x0 + 30 + k * 150, 720), Color(0, 0, 0, 0.2), 2.0)
	line(ci, Vector2(x0, y + 96), Vector2(1280, y + 96), Color(pal("brass"), 0.4), 2.0)
	if glow > 0.02:
		pool(ci, Vector2(906, y + 4), 200, 18, pal("light"), 0.35 * glow)
	# two barley cups, hers and yours, nearer the closer you are
	var close := need_v("closeness")
	var gap := lerpf(150.0, 50.0, close)
	for s: float in [-1.0, 1.0]:
		var cp := Vector2(650 + s * gap * 0.5, y)
		quad(ci, cp + Vector2(-13, -38), cp + Vector2(13, -38), cp + Vector2(9, 0), cp + Vector2(-9, 0), Color(pal("cream"), 0.85))
		quad(ci, cp + Vector2(-11, -26), cp + Vector2(11, -26), cp + Vector2(9, -2), cp + Vector2(-9, -2), Color("#c9a04a", 0.85))
	steam(ci, Vector2(650, y - 44), 30, pal("cream"), 0.15 + 0.3 * close, 2.0)
	# the treaty notes: a pile that shrinks as she catches up, two pens on top
	var notes := own_v(1)
	var sheets := 2 + steps(1.0 - notes, 8)
	for k in sheets:
		ci.draw_rect(Rect2(Vector2(830 - (k % 2) * 3, y - 4 - k * 5), Vector2(84, 5)), pal("cream").darkened(0.04 * (k % 3)))
	var top := y - 4 - sheets * 5
	line(ci, Vector2(840, top - 2), Vector2(900, top - 10), pal("accent"), 3.0)
	line(ci, Vector2(846, top + 2), Vector2(906, top - 4), Color("#2a2a3a"), 3.0)
	# kept ticket stubs on the spike: one for every night that was yours
	var sp := Vector2(1004, y)
	ell(ci, sp, 18, 5, pal("brass").darkened(0.2), 16)
	line(ci, sp, sp + Vector2(0, -50), pal("brass"), 2.0)
	var stubs := steps(need_v("intimacy"), 7)
	for k in stubs:
		ci.draw_set_transform(sp + Vector2(0, -6 - k * 6), -0.25 + 0.5 * float(k % 3) / 2.0, Vector2.ONE)
		ci.draw_rect(Rect2(-16, -4, 32, 7), pal("accent") if k % 2 == 0 else pal("cream"))
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# the service bell: the toy
	var bl := Vector2(1084, y)
	var hop := 0.0 if (_ding_t > 0.15 or reduced) else -4.0
	ell(ci, bl + Vector2(0, -2), 22, 5, pal("brass").darkened(0.35), 16)
	var dome := PackedVector2Array([bl + Vector2(-18, -4)])
	dome.append_array(arc_pts(bl + Vector2(0, -4 + hop), 18, 22, PI, TAU, 16))
	dome.append(bl + Vector2(18, -4))
	ci.draw_colored_polygon(dome, pal("brass"))
	ci.draw_circle(bl + Vector2(0, -28 + hop), 4, pal("brass").lightened(0.2))
	if _ding_t < 0.6 and not reduced:
		for k in 3:
			var a := -PI * 0.5 + (k - 1) * 0.5
			line(ci, bl + Vector2(0, -26) + Vector2.from_angle(a) * (28 + _ding_t * 40), bl + Vector2(0, -26) + Vector2.from_angle(a) * (36 + _ding_t * 40), Color(pal("cream"), 0.7 * (1.0 - _ding_t / 0.6)), 2.0)
	vignette(ci, 0.3)


func paint_person(ci: CanvasItem, feet: Vector2, h: float, breath: float, lean: float) -> void:
	silhouette(ci, feet, h, {"tone": Color("#1a0f19"), "accent": pal("accent"), "side": 1.0,
		"pose": "bar", "hair_style": "pinned", "wear": "apron", "sw": 0.1, "ww": 0.068, "hw": 0.092}, breath, lean)


func person_lights(is_painted: bool) -> Array:
	var who := person()
	var f: Vector2 = who.feet
	var h := float(who.h)
	if is_painted:
		return [{"at": f + Vector2(0.28, -0.84) * h, "r": 0.4 * h, "c": pal("light"), "a": 0.14 * glow}]
	return [
		{"at": f + Vector2(-0.02, -1.08) * h, "r": 0.5 * h, "c": pal("light"), "a": (0.14 + 0.2 * need_v("rest")) * (1.0 - 0.6 * glow)},
		{"at": f + Vector2(0.28, -0.84) * h, "r": 0.44 * h, "c": pal("light"), "a": 0.42 * glow},
	]
