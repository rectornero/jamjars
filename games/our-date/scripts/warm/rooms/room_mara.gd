extends "res://scripts/warm/hub_room.gd"
## The training deck, after lights-out. Mara names things and sticks the name on them, so the evening is
## strips of wrap tape: on her medals for the places you could go, on Gerald, on the mat, on the door.
## From Starchasers: the sandbag called Gerald, "between punches", the list, letters to Nadir,
## "Loud for everyone. Still for you."

const PIVOT := Vector2(560, 58)
const MEDAL_X := [96.0, 262.0, 428.0, 1000.0, 1166.0, 640.0]
const MEDAL_DROP := [96.0, 150.0, 104.0, 100.0, 150.0, 60.0]

var _push := 9.0
var _pushes := 0
var _angle := 0.0


func look() -> Dictionary:
	return {
		"title": "The training deck, after lights-out",
		"style": "tape", "font": "bold", "size": 15, "small": 10, "caps": true,
		"own": [["still", "quiet", "calm"], ["letters", "nadir", "home"]],
		"heart": Vector2(1176, 610),
		"pal": {"note": "#3f6a33", "wall_top": "#24322c", "wall": "#161d1a", "floor": "#151b18", "floor2": "#2a3830", "strip": "#cfe8c9", "canvas": "#b39a6e",
			"canvas_dark": "#7e6a48", "paper": "#e8e2d2", "ink": "#1c2420", "accent": "#6f9a5c", "light": "#e8b45a", "gold": "#d8b25a",
			"dim": "#8a948c", "shadow": "#0a0d0c", "steel": "#5c6862", "card": "#101513", "card_ink": "#eef0e6"},
		"lines": {
			"hello": ["There you are! Sit! Mind the hammer, it's napping.", "Spar with me. One round. I'll go easy. Probably.", "I'm between punches. A long between. Sit with me?"],
			"open": "The quiet parts are yours. I'm asking, not just doing. Stay?",
			"closed": "Not tonight! Sit with me anyway. Still counts.",
			"caught": ["Ha! Caught you! ...Do it again.", "Is it the plaster? I've got a plaster.", "You're staring. I'm counting it as a compliment."],
			"still": "...Huh. It's less crowded when you sit still too.",
		},
	}


func person() -> Dictionary:
	return {"feet": Vector2(772, 676), "h": 590.0, "face": Rect2(728, 90, 88, 96)}


func _swing() -> Vector2:
	return Vector2(sin(_angle), cos(_angle) - 1.0) * 262.0


func layout(place_count: int) -> Dictionary:
	var go: Array = []
	for i in place_count:
		var k := i % MEDAL_X.size()
		go.append({"rect": Rect2(clampf(MEDAL_X[k] - 86.0, 8.0, 1100.0), PIVOT.y + 6.0 + MEDAL_DROP[k] + 28.0, 172, 38), "tilt": 0.03 if i % 2 == 0 else -0.03})
	return {"go": go,
		"help": {"rect": Rect2(934, 404, 216, 40), "tilt": 0.03},
		"rest": {"rect": Rect2(402, 600, 204, 40), "tilt": -0.03},
		"mini": {"rect": Rect2(474, 300, 172, 40), "tilt": -0.02, "drift": _swing},
		"night": {"rect": Rect2(30, 440, 214, 48), "tilt": -0.04}}


func need_spots() -> Dictionary:
	return {"rest": Rect2(300, 300, 76, 96), "closeness": Rect2(916, 286, 208, 104), "intimacy": Rect2(134, 306, 136, 118),
		"own0": Rect2(500, 350, 120, 150), "own1": Rect2(930, 462, 204, 60)}


func toy_rect() -> Rect2:
	return Rect2(500, 250, 120, 250)


func touch(_at: Vector2) -> String:
	_push = 0.0
	_pushes += 1
	return ["That's Gerald. He doesn't hit back. Usually.", "Easy! He's sensitive.", "Good one. Elbow in next time."][(_pushes - 1) % 3]


func _process(delta: float) -> void:
	super._process(delta)
	_push += delta
	# Gerald swings wide when she is restless, and hangs still when she has had her still minutes.
	# He also settles while you keep the pointer still: "If I sit still, you sit still too."
	var restless := (1.0 - own_v(0)) * 0.17 * (1.0 - 0.85 * calm)
	var amp := restless + 0.22 * exp(-_push * 0.9)
	_angle = 0.0 if reduced else amp * sin(t * 1.9)


func paint_back(ci: CanvasItem) -> void:
	vgrad(ci, Rect2(0, 0, 1280, 504), pal("wall_top"), pal("wall"))
	for i in 7:
		line(ci, Vector2(i * 213 + 2, 0), Vector2(i * 213 + 2, 504), Color(0, 0, 0, 0.22), 2.0)
	var rest := need_v("rest")
	# her cabin door: the night is a warm light under it
	var door := Rect2(22, 262, 100, 242)
	ci.draw_rect(door.grow(6), pal("steel").darkened(0.45))
	ci.draw_rect(door, pal("wall_top").lightened(0.04))
	ci.draw_circle(door.position + Vector2(50, 56), 17, pal("shadow").lerp(pal("light"), 0.75 * glow))
	ci.draw_arc(door.position + Vector2(50, 56), 17, 0, TAU, 20, pal("steel"), 3.0, true)
	ci.draw_rect(Rect2(door.position.x + 80, door.position.y + 130, 8, 20), pal("steel"))
	ci.draw_rect(Rect2(door.position.x, door.end.y - 4, door.size.x, 4), pal("shadow").lerp(pal("light").lightened(0.2), glow))
	light(ci, door.position + Vector2(50, 56), 110.0 * glow, pal("light"), 0.4 * glow)
	pool(ci, Vector2(72, 512), 190.0 * glow, 34.0, pal("light"), 0.5 * glow)
	# the medal rail
	ci.draw_rect(Rect2(0, PIVOT.y, 1280, 6), pal("steel"))
	var places: Array = ctx.get("places", [])
	for i in places.size():
		var k := i % MEDAL_X.size()
		var top := Vector2(MEDAL_X[k], PIVOT.y + 6.0)
		var drop: float = MEDAL_DROP[k]
		var fav := bool(places[i].get("fav", false))
		var lit := hot == "go" and hot_key == String(places[i].get("id", ""))
		quad(ci, top + Vector2(-9, 0), top + Vector2(9, 0), top + Vector2(9, drop - 8), top + Vector2(-9, drop - 8), pal("accent").darkened(0.15))
		ci.draw_rect(Rect2(top + Vector2(-3, 0), Vector2(6, drop - 8)), Color(pal("paper"), 0.75))
		var mc := top + Vector2(0, drop + 4)
		ci.draw_circle(mc, 17, (pal("gold") if fav else pal("steel").lightened(0.15)).lightened(0.2 if lit else 0.0))
		ci.draw_circle(mc, 12, (pal("gold").darkened(0.18) if fav else pal("steel").darkened(0.1)))
		if fav:
			for s in 5:
				var a := -PI * 0.5 + s * TAU / 5.0
				line(ci, mc, mc + Vector2(cos(a), sin(a)) * 9.0, pal("gold").lightened(0.35), 2.0)
	# the list: you climb it
	var lp := Rect2(140, 312, 124, 106)
	ci.draw_set_transform(lp.position, -0.03, Vector2.ONE)
	ci.draw_rect(Rect2(Vector2(3, 4), lp.size), Color(0, 0, 0, 0.35))
	ci.draw_rect(Rect2(Vector2.ZERO, lp.size), Color("#ddd6c4"))
	ci.draw_rect(Rect2(40, -6, 44, 12), Color(pal("paper"), 0.9))
	text(ci, fonts.body, Vector2(10, 18), "THE LIST", 11, Color(pal("ink"), 0.7))
	var rows := ["Gerald", "Charlotte", "Nadir", "the toaster"]
	var you := String(ctx.get("player", "you"))
	var at := 4 - steps(need_v("intimacy"), 4)
	rows.insert(at, you)
	for i in rows.size():
		var mine := i == at
		text(ci, fonts.hand, Vector2(10, 36 + i * 16), "%d. %s" % [i + 1, rows[i]], 16, pal("accent").darkened(0.35) if mine else Color(pal("ink"), 0.75))
		if mine:
			line(ci, Vector2(8, 39 + i * 16), Vector2(110, 38 + i * 16), Color(pal("accent"), 0.8), 1.5)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# the caged deck lamp: her light. It burns steady when she is rested.
	var lc := Vector2(338, 344)
	var f := flicker(1.0, 10.0, 0.5 * (1.0 - rest))
	light(ci, lc, 110.0 + 210.0 * rest, pal("strip"), (0.10 + 0.24 * rest) * f)
	ci.draw_rect(Rect2(lc + Vector2(-14, -34), Vector2(28, 10)), pal("steel"))
	ell(ci, lc, 15, 22, Color(pal("strip"), 0.25 + 0.6 * rest * f), 20)
	for i in 4:
		ci.draw_arc(lc, 22, -PI * 0.5 + i * PI * 0.5 - 0.02, -PI * 0.5 + i * PI * 0.5 + 0.02, 2, pal("steel"), 30.0)
	ci.draw_arc(lc, 20, 0, TAU, 22, pal("steel"), 2.0, true)
	line(ci, lc + Vector2(-20, 0), lc + Vector2(20, 0), pal("steel"), 2.0)
	# two pairs of gloves on their pegs: nearer when you are closer
	var close := need_v("closeness")
	var gap := lerpf(150.0, 50.0, close)
	for sx in [-1.0, 1.0]:
		var peg := Vector2(1020 + sx * gap * 0.5, 300)
		ci.draw_rect(Rect2(peg + Vector2(-3, -6), Vector2(6, 12)), pal("steel"))
		var big := 1.0 if sx > 0 else 0.82
		var colr: Color = pal("canvas_dark") if sx > 0 else Color("#8c6a5a")
		for g in [-1.0, 1.0]:
			var c := peg + Vector2(g * 13.0 * big, 44.0 * big)
			line(ci, peg, c + Vector2(0, -22 * big), Color(pal("dim"), 0.7), 1.5)
			ell(ci, c, 13 * big, 20 * big, colr, 18)
			ci.draw_rect(Rect2(c + Vector2(-11 * big, 12 * big), Vector2(22 * big, 12 * big)), colr.darkened(0.2))
			ci.draw_circle(c + Vector2(-g * 10 * big, -2 * big), 6 * big, colr)
	# the floor and its strips
	vgrad(ci, Rect2(0, 504, 1280, 216), pal("floor2"), pal("floor"))
	var sa := (0.25 + 0.6 * rest) * f
	ci.draw_rect(Rect2(0, 502, 1280, 4), Color(pal("strip"), sa))
	pool(ci, Vector2(640, 506), 700, 26, pal("strip"), 0.12 * sa)
	for sx in [-1.0, 1.0]:
		quad(ci, Vector2(640 + sx * 500, 508), Vector2(640 + sx * 508, 508), Vector2(640 + sx * 668, 720), Vector2(640 + sx * 650, 720), Color(pal("strip"), sa * 0.8))
	# the mat: where "between punches" happens
	var mat := PackedVector2Array([Vector2(352, 584), Vector2(668, 584), Vector2(700, 660), Vector2(312, 660)])
	ci.draw_colored_polygon(mat, pal("accent").darkened(0.5).lerp(pal("strip"), 0.1 * rest if hot != "rest" else 0.22))
	mat.append(mat[0])
	ci.draw_polyline(mat, Color(pal("strip"), 0.3), 2.0, true)
	line(ci, Vector2(340, 606), Vector2(680, 606), Color(pal("strip"), 0.12), 1.5)
	# the bench: letters to Nadir, sealed when written
	ci.draw_rect(Rect2(908, 524, 330, 14), pal("steel").darkened(0.1))
	ci.draw_rect(Rect2(908, 538, 330, 5), pal("steel").darkened(0.45))
	for lx in [924.0, 1212.0]:
		ci.draw_rect(Rect2(lx, 543, 10, 58), pal("steel").darkened(0.35))
	pool(ci, Vector2(1072, 606), 190, 12, Color(0, 0, 0), 0.4)
	var sent := steps(own_v(1), 5)
	for i in 5:
		var e := Vector2(944 + (i % 2) * 5, 516 - i * 7)
		if i < sent:
			ci.draw_rect(Rect2(e, Vector2(72, 8)), Color("#ddd6c4").darkened(0.05 * i))
			ci.draw_circle(e + Vector2(36, 4), 3.0, Color("#a0463a"))
	if sent < 5:
		quad(ci, Vector2(1034, 504), Vector2(1104, 500), Vector2(1110, 522), Vector2(1040, 524), Color("#ddd6c4"))
		line(ci, Vector2(1048, 510), Vector2(1090, 508), Color(pal("ink"), 0.4), 1.5)
		line(ci, Vector2(1096, 502), Vector2(1126, 490), pal("ink"), 3.0)
	# a roll of wraps and the hammer, napping
	ci.draw_circle(Vector2(1176, 510), 14, pal("paper").darkened(0.1))
	ci.draw_circle(Vector2(1176, 510), 5, pal("paper").darkened(0.35))
	limb(ci, Vector2(1236, 308), Vector2(1222, 612), 9, 9, pal("canvas_dark"))
	ci.draw_set_transform(Vector2(1236, 300), -0.09, Vector2.ONE)
	rrect(ci, Rect2(-34, -24, 62, 44), 6, pal("steel"))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Gerald
	ci.draw_set_transform(PIVOT, _angle, Vector2.ONE)
	line(ci, Vector2.ZERO, Vector2(0, 196), pal("steel"), 3.0)
	for i in 3:
		line(ci, Vector2(0, 176), Vector2((i - 1) * 40, 206), pal("steel"), 2.0)
	rrect(ci, Rect2(-56, 200, 112, 250), 26, pal("canvas"))
	rrect(ci, Rect2(-56, 380, 112, 70), 26, pal("canvas_dark"))
	ci.draw_rect(Rect2(-56, 220, 112, 8), pal("canvas_dark"))
	ci.draw_rect(Rect2(8, 372, 30, 24), pal("canvas").lightened(0.12))
	ci.draw_rect(Rect2(8, 372, 30, 24), pal("canvas_dark"), false, 1.5)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	vignette(ci, 0.9)


func paint_front(ci: CanvasItem) -> void:
	pool(ci, Vector2(772, 682), 120, 16, Color(0, 0, 0), 0.5)


func paint_person(ci: CanvasItem, feet: Vector2, h: float, breath: float, lean: float) -> void:
	silhouette(ci, feet, h, {"tone": Color("#1b2420"), "accent": pal("paper").darkened(0.12), "side": -1.0,
		"pose": "hips", "hair_style": "bun", "wear": "jacket", "wraps": true, "sw": 0.102, "ww": 0.066, "hw": 0.095}, breath, lean)


func person_lights(is_painted: bool) -> Array:
	var who := person()
	var f: Vector2 = who.feet
	var h := float(who.h)
	var rest := need_v("rest")
	if is_painted:
		return [{"at": f + Vector2(-0.3, -0.62) * h, "r": 0.46 * h, "c": pal("light"), "a": 0.16 * glow}]
	return [
		{"at": f + Vector2(-0.24, -0.86) * h, "r": 0.5 * h, "c": pal("strip"), "a": (0.2 + 0.26 * rest) * flicker(2.0, 3.0, 0.05)},
		{"at": f + Vector2(0.2, -0.3) * h, "r": 0.34 * h, "c": pal("strip"), "a": 0.12},
		{"at": f + Vector2(-0.3, -0.56) * h, "r": 0.44 * h, "c": pal("light"), "a": 0.42 * glow},
	]
