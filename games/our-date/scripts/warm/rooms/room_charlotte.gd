extends "res://scripts/warm/hub_room.gd"
## The spell room, lights low. Her pages end up scorched and scattered, so the evening lies on the floor
## around her: pages on the chalk circle for the places you could go, the rest pinned where they belong.
## From Starchasers: the spell room that smells of struck matches, the giant match, the jar labelled
## "Charlotte, misc.", the control spell ("Small. On purpose."), and the flame that goes out if you stare.

const RING := Vector2(640, 606)
const RX := 480.0
const RY := 86.0

var painted := false
var _out := 9.0


func look() -> Dictionary:
	return {
		"title": "The spell room, lights low",
		"style": "page", "font": "hand", "size": 23, "small": 10,
		"own": [["mana", "charge"], ["flame", "control", "small"]],
		"heart": Vector2(1176, 432),
		"pal": {"note": "#b4501c", "wall_top": "#2d2735", "wall": "#19151e", "floor": "#1b171f", "floor2": "#332c39", "paper": "#e9dfc8", "burn": "#3b2418", "ink": "#2a2018",
			"accent": "#ff8a3a", "her": "#e0a03a", "light": "#ffb056", "chalk": "#b9a98a", "dim": "#8d8478", "shadow": "#0c0a0d", "glass": "#8fb3ad",
			"wood": "#6b5340", "card": "#121016", "card_ink": "#efe6d6"},
		"lines": {
			"hello": ["What. I'm not waiting for anyone. Sit if you want.", "Mm. I'm awake. I'm charging.", "Nobody comes down here. ...You came down here."],
			"open": "This one's small. On purpose. ...It's for you. Don't lose it.",
			"closed": "Not tonight. Don't make that face. ...Sit. You can stay and sit.",
			"caught": ["D-don't look at me like that.", "What. There's soot on my face, isn't there.", "I can feel you looking. ...Fine. Look."],
			"still": "It's holding. Look. Small. Because you're being quiet. Don't get smug.",
		},
	}


func person() -> Dictionary:
	return {"feet": Vector2(640, 612), "h": 540.0, "face": Rect2(598, 78, 84, 92)}


func layout(place_count: int) -> Dictionary:
	var go: Array = []
	for i in place_count:
		var deg := lerpf(24.0, 156.0, float(i) / maxf(1.0, float(place_count - 1)))
		var c := RING + Vector2(cos(deg_to_rad(deg)) * RX, sin(deg_to_rad(deg)) * RY)
		go.append({"rect": Rect2(clampf(c.x - 100.0, 10.0, 1070.0), minf(c.y - 24.0, 668.0), 200, 48), "tilt": deg_to_rad((90.0 - deg) * 0.09)})
	return {"go": go,
		"help": {"rect": Rect2(100, 372, 240, 52), "tilt": -0.05},
		"rest": {"rect": Rect2(906, 164, 226, 52), "tilt": 0.035},
		"mini": {"rect": Rect2(996, 318, 226, 52), "tilt": -0.04},
		"night": {"rect": Rect2(76, 196, 262, 60), "tilt": 0.025}}


func need_spots() -> Dictionary:
	return {"rest": Rect2(1140, 84, 90, 110), "closeness": Rect2(126, 436, 124, 44), "intimacy": Rect2(132, 108, 196, 64),
		"own0": Rect2(272, 420, 56, 60), "own1": Rect2(986, 498, 220, 66)}


func toy_rect() -> Rect2:
	return Rect2(600, 216, 80, 70)


func touch(_at: Vector2) -> String:
	_out = 0.0
	return "Don't look at it so hard. It goes out. ...It's shy. I'm not. It is."


func _process(delta: float) -> void:
	super._process(delta)
	_out += delta


func _jar(ci: CanvasItem, base: Vector2, w: float, hh: float, lit: float, seed_f: float) -> void:
	ci.draw_rect(Rect2(base + Vector2(-w * 0.5, -hh), Vector2(w, hh)), Color(pal("glass"), 0.16))
	ci.draw_rect(Rect2(base + Vector2(-w * 0.5, -hh), Vector2(w, hh)), Color(pal("glass"), 0.5), false, 1.5)
	ci.draw_rect(Rect2(base + Vector2(-w * 0.5 - 1, -hh - 4), Vector2(w + 2, 4)), Color(pal("wood"), 0.9))
	if lit > 0.02:
		light(ci, base + Vector2(0, -hh * 0.5), 26.0 * lit, pal("light"), 0.5 * lit * flicker(seed_f, 8.0, 0.15))
		flame(ci, base + Vector2(0, -3), hh * 0.55 * lit, pal("light").lightened(0.2), lit, seed_f)


func paint_back(ci: CanvasItem) -> void:
	vgrad(ci, Rect2(0, 0, 1280, 480), pal("wall_top"), pal("wall"))
	for r in 8:       # stone courses, barely there
		var y := 58.0 + r * 60.0
		line(ci, Vector2(0, y), Vector2(1280, y), Color(0, 0, 0, 0.2), 1.5)
		for k in 9:
			var x := k * 160.0 + (80.0 if r % 2 == 0 else 0.0)
			line(ci, Vector2(x, y), Vector2(x, y + 60.0), Color(0, 0, 0, 0.14), 1.5)
	var rest := need_v("rest")
	var who := person()
	var hand: Vector2 = who.feet + Vector2(0, -0.69 * float(who.h))
	var held := clampf((_out - 1.6) * 1.5, 0.0, 1.0)
	if not painted:   # what her small flame does to the wall behind her; the lamp finds her outline
		light(ci, hand, 300.0 + 50.0 * calm, pal("light"), 0.24 * held * flicker(3.0, 9.0, 0.2 * (1.0 - calm)))
		pool(ci, who.feet + Vector2(0.06, -0.93) * float(who.h), 150, 120, pal("light"), 0.1 + 0.08 * rest)
	# scorch marks, soot rising: the big one she decided to keep
	for m in [[Vector2(432, 300), 1.0], [Vector2(866, 386), 0.5]]:
		var at: Vector2 = m[0]
		var k2: float = m[1]
		pool(ci, at, 62 * k2, 46 * k2, Color("#07050a"), 0.5)
		pool(ci, at + Vector2(4, -40) * k2, 44 * k2, 62 * k2, Color("#07050a"), 0.36)
		pool(ci, at + Vector2(10, -92) * k2, 28 * k2, 56 * k2, Color("#07050a"), 0.22)
		for d in 5:
			ci.draw_circle(at + Vector2(-70 + d * 34, 26 + (d % 2) * 14) * k2, (2.5 + d % 3) * k2, Color("#07050a", 0.35))
	# the shelf: the jar of mistakes, and the small flames she has kept
	ci.draw_rect(Rect2(66, 172, 276, 7), pal("wood"))
	ci.draw_rect(Rect2(84, 126, 36, 46), Color(pal("glass"), 0.2))
	ci.draw_rect(Rect2(84, 126, 36, 46), Color(pal("glass"), 0.5), false, 1.5)
	ci.draw_rect(Rect2(88, 144, 28, 14), Color(pal("paper"), 0.8))
	text(ci, fonts.hand, Vector2(90, 155), "misc.", 11, pal("ink"))
	for i in 4:
		ci.draw_circle(Vector2(92 + i * 7, 166 - (i % 2) * 3), 3.0, Color(pal("burn"), 0.9))
	var kept := steps(need_v("intimacy"), 5)
	for i in 5:
		_jar(ci, Vector2(152 + i * 34, 172), 20, 30, 1.0 if i < kept else 0.0, i * 1.9)
	# the hand lantern at the end of the shelf: the night is this one, lit
	var ln := Vector2(322, 172)
	ci.draw_arc(ln + Vector2(0, -44), 9, PI, TAU, 10, Color(pal("her"), 0.9), 2.0, true)
	_jar(ci, ln, 24, 40, glow, 7.0)
	light(ci, ln + Vector2(0, -20), 150.0 * glow, pal("light"), 0.45 * glow * flicker(7.0))
	# the lab lamp: her light. It burns steady when she is rested.
	var lp := Vector2(1184, 132)
	var f := flicker(1.0, 8.0, 0.45 * (1.0 - rest))
	light(ci, lp, 130.0 + 220.0 * rest, pal("light"), (0.14 + 0.32 * rest) * f)
	line(ci, Vector2(1240, 96), lp + Vector2(0, -26), Color(pal("her"), 0.7), 3.0)
	quad(ci, lp + Vector2(-16, -26), lp + Vector2(16, -26), lp + Vector2(22, -10), lp + Vector2(-22, -10), Color(pal("her"), 0.85))
	quad(ci, lp + Vector2(-16, -10), lp + Vector2(16, -10), lp + Vector2(12, 28), lp + Vector2(-12, 28), Color(pal("light"), 0.14 + 0.28 * rest))
	flame(ci, lp + Vector2(0, 26), 9.0 + 16.0 * rest, pal("light").lightened(0.25), 0.95 * f, 2.0)
	# the giant match, propped like a broom she is angry at
	limb(ci, Vector2(1216, 566), Vector2(1250, 230), 13, 12, Color("#b89468"))
	ci.draw_set_transform(Vector2(1252, 212), 0.1, Vector2.ONE)
	ell(ci, Vector2.ZERO, 14, 24, Color("#7a2a22"), 18)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# the floor and her chalk circle
	vgrad(ci, Rect2(0, 478, 1280, 242), pal("floor2"), pal("floor"))
	line(ci, Vector2(0, 478), Vector2(1280, 478), Color(0, 0, 0, 0.5), 3.0)
	pool(ci, RING + Vector2(0, -8), 330, 62, pal("light"), (0.1 + 0.08 * calm) * (held if not painted else 0.6))
	var chalk := Color(pal("chalk"), 0.72)
	ci.draw_polyline(arc_pts(RING, RX, RY, 0, TAU, 72), chalk, 2.5, true)
	ci.draw_polyline(arc_pts(RING, RX - 44, RY - 9, 0, TAU, 72), Color(pal("chalk"), 0.45), 1.5, true)
	for i in 36:
		var a := i * TAU / 36.0
		line(ci, RING + Vector2(cos(a) * RX, sin(a) * RY), RING + Vector2(cos(a) * (RX - (44 if i % 3 == 0 else 18)), sin(a) * (RY - (9 if i % 3 == 0 else 4))), Color(pal("chalk"), 0.42), 1.5)
	# loose pages that never made it
	for i in 5:
		var p := Vector2(250 + i * 190, 520 + (i % 3) * 16) + Vector2(0.0 if reduced else sin(t * 0.5 + i) * 4.0, 0)
		ci.draw_set_transform(p, 0.3 * (i - 2), Vector2.ONE)
		quad(ci, Vector2(-16, -5), Vector2(16, -7), Vector2(18, 6), Vector2(-14, 8), Color(pal("paper"), 0.16))
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# a crate: two cups of barley, nearer when you are closer; and what mana she has left
	ci.draw_rect(Rect2(112, 480, 226, 82), pal("wood").darkened(0.25))
	ci.draw_rect(Rect2(112, 480, 226, 10), pal("wood"))
	for i in 3:
		line(ci, Vector2(112 + 56 + i * 57, 490), Vector2(112 + 56 + i * 57, 562), Color(0, 0, 0, 0.3), 2.0)
	var close := need_v("closeness")
	var gap := lerpf(86.0, 30.0, close)
	for sx in [-1.0, 1.0]:
		var cb := Vector2(188 + sx * gap * 0.5, 480)
		quad(ci, cb + Vector2(-11, -24), cb + Vector2(11, -24), cb + Vector2(9, 0), cb + Vector2(-9, 0), Color("#8b8fa0") if sx < 0 else Color(pal("her"), 0.9))
		ell(ci, cb + Vector2(0, -24), 11, 3.5, Color("#c9a368"), 14)
		steam(ci, cb + Vector2(0, -27), 26, Color("#f4ead8"), clampf((close - 0.5) * 1.6, 0.0, 0.7), sx)
	var mana := own_v(0)
	var vb := Vector2(300, 480)
	ci.draw_rect(Rect2(vb + Vector2(-13, -52), Vector2(26, 52)), Color(pal("glass"), 0.14))
	ci.draw_rect(Rect2(vb + Vector2(-13, -52 * mana), Vector2(26, 52 * mana)), Color(pal("her"), 0.55 + 0.25 * flicker(4.0, 3.0, 0.3)))
	light(ci, vb + Vector2(0, -26 * mana), 40.0 * mana, pal("her"), 0.4 * mana)
	ci.draw_rect(Rect2(vb + Vector2(-13, -52), Vector2(26, 52)), Color(pal("glass"), 0.6), false, 1.5)
	ci.draw_rect(Rect2(vb + Vector2(-8, -60), Vector2(16, 8)), pal("wood"))
	# practice candles: how many she can light small tonight
	var can := steps(own_v(1), 5)
	for i in 5:
		var cb2 := Vector2(1008 + i * 44, 556)
		ci.draw_rect(Rect2(cb2 + Vector2(-6, -20 - (i % 2) * 6), Vector2(12, 20 + (i % 2) * 6)), Color("#d8cdb6").darkened(0.2))
		if i < can:
			var top := cb2 + Vector2(0, -20 - (i % 2) * 6)
			light(ci, top + Vector2(0, -8), 30, pal("light"), 0.4 * flicker(i * 2.0, 8.0, 0.2))
			flame(ci, top, 12, pal("light").lightened(0.2), 1.0, i * 2.0)
		else:
			line(ci, cb2 + Vector2(0, -20 - (i % 2) * 6), cb2 + Vector2(1, -25 - (i % 2) * 6), Color("#2a2420"), 1.5)
	vignette(ci, 0.78)


func paint_front(ci: CanvasItem) -> void:
	# the small flame in her hands: steadier the stiller you are, and it goes out if you stare (touch it)
	if painted:
		return
	var who := person()
	var hand: Vector2 = who.feet + Vector2(0, -0.69 * float(who.h))
	var lit := clampf((_out - 1.6) * 1.5, 0.0, 1.0)
	if lit <= 0.0:
		steam(ci, hand, 30, Color("#cfc6d6"), 0.5, 0.0)
		return
	var hh := (12.0 + 12.0 * calm) * lit
	light(ci, hand + Vector2(0, -6), 60.0 + 50.0 * calm, pal("light"), 0.4 * lit * flicker(3.0, 9.0, 0.3 * (1.0 - calm)))
	flame(ci, hand + Vector2((0.0 if reduced else sin(t * 9.0) * 2.5 * (1.0 - calm)), 0), hh, pal("light").lightened(0.2), lit, 1.0)


func paint_person(ci: CanvasItem, feet: Vector2, h: float, breath: float, lean: float) -> void:
	silhouette(ci, feet, h, {"tone": Color("#1d1822"), "accent": pal("her"), "side": 1.0,
		"pose": "cup", "hair_style": "beret", "wear": "coat", "sw": 0.096, "ww": 0.064, "hw": 0.09, "tilt": 0.05}, breath, lean)


func person_lights(is_painted: bool) -> Array:
	var who := person()
	var f: Vector2 = who.feet
	var h := float(who.h)
	if is_painted:
		return [{"at": f + Vector2(-0.3, -0.7) * h, "r": 0.46 * h, "c": pal("light"), "a": 0.16 * glow}]
	var lit := clampf((_out - 1.6) * 1.5, 0.0, 1.0)
	return [
		# the small flame she holds lights her from below: chin, collar, the inside of her arms
		{"at": f + Vector2(0.0, -0.73) * h, "r": (0.24 + 0.05 * calm) * h, "c": pal("light"), "a": 0.62 * lit * flicker(3.0, 9.0, 0.22 * (1.0 - calm))},
		{"at": f + Vector2(0.17, -0.97) * h, "r": 0.2 * h, "c": pal("light"), "a": 0.22 + 0.2 * need_v("rest")},
		{"at": f + Vector2(-0.3, -0.7) * h, "r": 0.44 * h, "c": pal("light"), "a": 0.36 * glow},
	]
