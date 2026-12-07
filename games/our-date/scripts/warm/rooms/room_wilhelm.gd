extends "res://scripts/warm/hub_room.gd"
## Wilhelm's workbench, the lamp still warm. He fixes things to say what he means, so the evening is
## labels burned into offcuts: on the coat hooks by the door for the places you could go, on the tool roll,
## by the kettle, under the lamp. The door at the end of the workshop is the night: a sliver of light.
## From Our Place: useful hands, gentleness (the small brass flower), chamomile for everyone, the squeaky
## hinge list, "I build things to last."

const BENCH_Y := 540.0
const HOOK_X := 868.0

var _creak := 9.0


func look() -> Dictionary:
	return {
		"title": "The workbench, lamp still warm",
		"style": "burned", "font": "bold", "size": 15, "small": 10, "caps": true,
		"own": [["hands"], ["gentle"]],
		"heart": Vector2(34, 620),
		"pal": {"wall": "#2b2118", "wall2": "#3a2c20", "bench": "#6b4f35", "bench_top": "#8a6a48", "shavings": "#c9a77c", "iron": "#4a4d50",
			"paper": "#b48d62", "ink": "#2a1a10", "accent": "#e09a3e", "light": "#f0a64a", "linen": "#efe6d6", "brass": "#c8a052",
			"note": "#7a3410", "shadow": "#120d09", "card": "#17110c", "card_ink": "#efe6d6"},
		"lines": {
			"hello": ["Kettle's on. It's always on. Sit, if you like.", "Mind the shavings. Or don't. They're soft.", "I fixed the stool. For you. It doesn't wobble now."],
			"open": "I swept the bench. Twice. ...I'd like you to stay.",
			"closed": "Not tonight. Bench is a mess anyway. Stay for a cup?",
			"caught": ["You're looking at my hands again.", "...I'm going red. I can feel it. Carry on.", "Big, aren't I. I'm careful. I promise I'm careful."],
			"still": "Quiet's nice. Like wood settling.",
		},
	}


func person() -> Dictionary:
	return {"feet": Vector2(610, 1050), "h": 900.0}


func layout(place_count: int) -> Dictionary:
	var go: Array = []
	for i in place_count:
		go.append({"rect": Rect2(HOOK_X, 120.0 + i * 66.0, 186, 44), "tilt": 0.015 if i % 2 == 0 else -0.015})
	return {"go": go,
		"help": {"rect": Rect2(940, 606, 236, 48), "tilt": -0.01},
		"rest": {"rect": Rect2(40, 170, 214, 46), "tilt": 0.02},
		"mini": {"rect": Rect2(704, 612, 200, 46), "tilt": 0.015},
		"night": {"rect": Rect2(1078, 456, 186, 54), "tilt": -0.01}}


func need_spots() -> Dictionary:
	return {"rest": Rect2(96, 58, 90, 110), "closeness": Rect2(700, 488, 130, 56), "intimacy": Rect2(60, 494, 180, 50),
		"own0": Rect2(40, 238, 290, 214), "own1": Rect2(420, 470, 90, 74)}


func toy_rect() -> Rect2:
	return Rect2(1086, 150, 30, 290)


func touch(_at: Vector2) -> String:
	_creak = 0.0
	return "Hear that hinge? It's on the list. Everything's on the list. You're not. You're not a chore."


func _process(delta: float) -> void:
	super._process(delta)
	_creak += delta


func paint_back(ci: CanvasItem) -> void:
	var rest := need_v("rest")
	# walnut planks
	vgrad(ci, Rect2(0, 0, 1280, BENCH_Y), pal("wall2"), pal("wall"))
	for i in 17:
		line(ci, Vector2(i * 78 + 6, 0), Vector2(i * 78 + 6, BENCH_Y), Color(0, 0, 0, 0.22), 2.0)
	line(ci, Vector2(0, 470), Vector2(1280, 470), Color(0, 0, 0, 0.25), 3.0)
	# the lamp on its hook: his light. Steady and wide when he has slept.
	var lp := Vector2(140, 112)
	var f := flicker(1.0, 6.0, 0.4 * (1.0 - rest))
	light(ci, lp + Vector2(0, 16), 150.0 + 260.0 * rest, pal("light"), (0.16 + 0.3 * rest) * f)
	line(ci, Vector2(140, 40), lp + Vector2(0, -22), pal("iron"), 3.0)
	ci.draw_arc(Vector2(140, 40), 8, PI, TAU, 10, pal("iron"), 3.0, true)
	quad(ci, lp + Vector2(-18, -22), lp + Vector2(18, -22), lp + Vector2(22, -14), lp + Vector2(-22, -14), pal("iron"))
	quad(ci, lp + Vector2(-16, -14), lp + Vector2(16, -14), lp + Vector2(12, 30), lp + Vector2(-12, 30), Color(pal("light"), 0.18 + 0.3 * rest))
	ci.draw_rect(Rect2(lp + Vector2(-14, 30), Vector2(28, 6)), pal("iron"))
	flame(ci, lp + Vector2(0, 26), 10.0 + 16.0 * rest, pal("light").lightened(0.25), 0.95 * f, 2.0)
	# the pegboard: his useful hands. Every tool home is a job done; an outline is one still waiting.
	var pb := Rect2(40, 238, 290, 214)
	ci.draw_rect(pb, pal("bench").darkened(0.35))
	for gx in 13:
		for gy in 9:
			ci.draw_circle(pb.position + Vector2(12 + gx * 22, 12 + gy * 24), 2.0, Color(0, 0, 0, 0.35))
	var home := steps(own_v(0), 7)
	for k in 7:
		var at := pb.position + Vector2(26 + k * 40, 30)
		var on := k < home
		var tc := pal("iron").lightened(0.25) if on else Color(pal("shavings"), 0.25)
		match k % 4:
			0:   # hammer
				_tool(ci, at, [Vector2(0, 0), Vector2(0, 110)], 7.0, tc, on, Rect2(at + Vector2(-14, -6), Vector2(28, 16)))
			1:   # wrench
				_tool(ci, at, [Vector2(0, 0), Vector2(0, 120)], 6.0, tc, on, Rect2(at + Vector2(-11, -8), Vector2(22, 14)))
			2:   # saw
				_tool(ci, at, [Vector2(0, 0), Vector2(0, 30)], 9.0, tc, on, Rect2(at + Vector2(-12, 30), Vector2(24, 116)))
			3:   # chisel
				_tool(ci, at, [Vector2(0, 0), Vector2(0, 90)], 5.0, tc, on, Rect2(at + Vector2(-5, 90), Vector2(10, 30)))
	# the coat hooks by the door: where you go out from
	ci.draw_rect(Rect2(HOOK_X - 14, 96, 214, 12), pal("bench"))
	var places: Array = ctx.get("places", [])
	for i in places.size():
		var hk := Vector2(HOOK_X + 24, 108 + i * 66)
		line(ci, hk, hk + Vector2(0, 10), pal("iron").lightened(0.2), 4.0)
		line(ci, Vector2(HOOK_X + 6, 108), Vector2(HOOK_X + 6, 120.0 + i * 66.0), Color(pal("iron"), 0.0), 1.0)
	line(ci, Vector2(HOOK_X - 4, 108), Vector2(HOOK_X - 4, 108 + places.size() * 66.0), Color(0, 0, 0, 0.3), 3.0)
	# the door at the end of the workshop: the night, a sliver of warm light
	var dr := Rect2(1090, 130, 170, 410)
	ci.draw_rect(dr.grow(8), pal("bench").darkened(0.45))
	ci.draw_rect(dr, pal("wall2").darkened(0.1))
	for i in 4:
		ci.draw_rect(Rect2(dr.position.x + 10, dr.position.y + 14 + i * 100, dr.size.x - 20, 86), Color(0, 0, 0, 0.18), false, 2.0)
	var gap := 3.0 + 9.0 * glow
	ci.draw_rect(Rect2(dr.end.x - gap, dr.position.y, gap, dr.size.y), pal("shadow").lerp(pal("light").lightened(0.2), glow))
	light(ci, Vector2(dr.end.x - 4, dr.get_center().y), 220.0 * glow, pal("light"), 0.4 * glow)
	pool(ci, Vector2(dr.end.x - 30, BENCH_Y + 6), 200.0 * glow, 26.0, pal("light"), 0.4 * glow)
	var wob := 0.0 if reduced else exp(-_creak * 1.6) * sin(_creak * 26.0) * 2.0
	for hy in [190.0, 470.0]:
		ci.draw_rect(Rect2(dr.position.x - 6 + wob, hy - 12, 12, 24), pal("iron").lightened(0.15))
	ci.draw_circle(Vector2(dr.end.x - 30, dr.get_center().y + 30), 7, pal("brass"))
	vignette(ci, 0.8)


## A tool hung on the board, or its painted outline when it is out on a job.
func _tool(ci: CanvasItem, at: Vector2, handle: Array, w: float, colr: Color, on: bool, head: Rect2) -> void:
	if on:
		limb(ci, at + handle[0], at + handle[1], w, w, pal("bench_top").lightened(0.1))
		ci.draw_rect(head, colr)
	else:
		ci.draw_line(at + handle[0], at + handle[1], colr, 1.5, true)
		ci.draw_rect(head, colr, false, 1.5)


func paint_front(ci: CanvasItem) -> void:
	var b := BENCH_Y
	# the bench, running across the lower third, in front of him
	vgrad(ci, Rect2(0, b, 1280, 22), pal("bench_top"), pal("bench"))
	vgrad(ci, Rect2(0, b + 22, 1280, 720 - b - 22), pal("bench").darkened(0.2), pal("bench").darkened(0.55))
	for i in 3:
		line(ci, Vector2(0, b + 60 + i * 44), Vector2(1280, b + 62 + i * 44), Color(0, 0, 0, 0.12), 2.0)
	pool(ci, Vector2(140, b + 10), 300.0 * (0.4 + 0.6 * need_v("rest")), 30.0, pal("light"), 0.18)
	# shavings, the little carved birds he keeps (one for every night that was yours), his big mug and yours
	for i in 9:
		var sp := Vector2(260 + i * 97 % 640, b + 8 + (i % 3) * 3)
		ci.draw_set_transform(sp, 0.2 * (i % 3) - 0.2, Vector2(1.6, 0.4))
		ci.draw_arc(Vector2.ZERO, 5 + i % 3, 0.6, 5.6, 12, Color(pal("shavings"), 0.7), 2.5, true)
		ci.draw_arc(Vector2(2, 0), 2.5, 0.0, 4.0, 8, Color(pal("shavings"), 0.55), 1.5, true)
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var kept := steps(need_v("intimacy"), 6)
	for i in 6:
		var bp := Vector2(76 + i * 28, b - 2)
		if i < kept:
			ell(ci, bp + Vector2(0, -10), 11, 8, pal("shavings").darkened(0.1 * (i % 2)), 12)
			ci.draw_circle(bp + Vector2(8, -19), 5, pal("shavings"))
			quad(ci, bp + Vector2(12, -20), bp + Vector2(19, -18), bp + Vector2(12, -17), bp + Vector2(12, -20), pal("bench").darkened(0.3))
		else:
			ci.draw_circle(bp + Vector2(0, -2), 2, Color(pal("shavings"), 0.25))
	# the small brass flower: petals finished one by one as his hands stay gentle
	var fl := Vector2(464, b - 30)
	line(ci, fl + Vector2(0, 30), fl, pal("brass").darkened(0.3), 3.0)
	var petals := steps(own_v(1), 6)
	for k in 6:
		var a := -PI * 0.5 + k * TAU / 6.0
		var pp := fl + Vector2(cos(a), sin(a)) * 11.0
		if k < petals:
			ell(ci, pp, 7, 7, pal("brass").lightened(0.1 * (k % 2)), 10)
		else:
			ci.draw_arc(pp, 6, 0, TAU, 10, Color(pal("brass"), 0.45), 1.0, true)
	ci.draw_circle(fl, 5, pal("brass").darkened(0.2))
	# two mugs of chamomile: his and yours, nearer when you are close
	var close := need_v("closeness")
	var gap := lerpf(110.0, 34.0, close)
	for sx in [-1.0, 1.0]:
		var big := 1.25 if sx < 0 else 0.9
		var m := Vector2(764 + sx * gap * 0.5, b)
		ci.draw_rect(Rect2(m + Vector2(-13, -30) * big, Vector2(26, 30) * big), pal("linen").darkened(0.12 if sx < 0 else 0.0))
		ci.draw_arc(m + Vector2(15, -16) * big, 7 * big, -PI * 0.5, PI * 0.5, 10, pal("linen").darkened(0.12), 3.0, true)
		steam(ci, m + Vector2(0, -32) * big, 26, pal("linen"), clampf((close - 0.45) * 1.6, 0.0, 0.7), sx)
	# the kettle: the game together (Two Cups)
	var kp := Vector2(880, b)
	ell(ci, kp + Vector2(0, -24), 30, 24, pal("iron").lightened(0.1 + (0.15 if hot == "mini" else 0.0)), 20)
	ci.draw_rect(Rect2(kp + Vector2(-26, -8), Vector2(52, 8)), pal("iron"))
	ci.draw_arc(kp + Vector2(0, -44), 16, PI, TAU, 12, pal("iron").lightened(0.2), 4.0, true)
	line(ci, kp + Vector2(26, -26), kp + Vector2(46, -40), pal("iron"), 6.0)
	steam(ci, kp + Vector2(46, -44), 30, pal("linen"), 0.4, 3.0)
	# the tool roll, unrolled: the squeaky hinge list
	var tr := Rect2(990, b - 14, 220, 16)
	quad(ci, tr.position + Vector2(0, 6), tr.position + Vector2(tr.size.x, 0), tr.end, tr.position + Vector2(-4, tr.size.y), Color("#7d5a3a"))
	for k in 8:
		line(ci, tr.position + Vector2(18 + k * 25, 2), tr.position + Vector2(18 + k * 25, 14), Color(0, 0, 0, 0.3), 1.5)
		if k % 2 == 0:
			line(ci, tr.position + Vector2(18 + k * 25, 2), tr.position + Vector2(10 + k * 25, -26), pal("iron").lightened(0.2), 3.0)
	vignette(ci, 0.35)


func paint_person(ci: CanvasItem, feet: Vector2, h: float, breath: float, lean: float) -> void:
	silhouette(ci, feet, h, {"tone": Color("#22180f"), "accent": pal("accent"), "side": -1.0,
		"pose": "bar", "hair_style": "ponytail", "wear": "coat", "sw": 0.118, "ww": 0.08, "hw": 0.1}, breath, lean)


func person_lights(is_painted: bool) -> Array:
	var who := person()
	var f: Vector2 = who.feet
	var h := float(who.h)
	if is_painted:
		return [{"at": f + Vector2(0.4, -0.62) * h, "r": 0.4 * h, "c": pal("light"), "a": 0.14 * glow}]
	return [
		{"at": f + Vector2(-0.4, -0.95) * h, "r": 0.5 * h, "c": pal("light"), "a": 0.2 + 0.25 * need_v("rest")},
		{"at": f + Vector2(0.4, -0.62) * h, "r": 0.4 * h, "c": pal("light"), "a": 0.4 * glow},
	]
