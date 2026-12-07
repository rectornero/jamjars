extends "res://scripts/warm/hub_room.gd"
## Matilda's duty desk in her cabin, the last shift nearly done. Seven years a sentry for the Empire and
## she still runs her evenings like a watch: the places you could go are index slips pinned on her board
## in a strict grid that loosens, slip by slip, the closer the two of you are. When the night is yours
## the desk lamp goes out and the lantern by the door is lit instead.
## From Our Place: orders done (her roster), kit in order (picks oiled, boots by the door),
## "Hold Still" (the padlock game), kit inspection (the help).

const DESK_Y := 540.0
const BOARD := Rect2(40, 140, 344, 336)
const DOOR := Rect2(1120, 112, 146, 428)

var _clicks := 0
var _click_t := 9.0


func look() -> Dictionary:
	return {
		"title": "The duty desk, last shift nearly done",
		"style": "index", "font": "bold", "size": 15, "small": 10, "caps": true,
		"own": [["orders"], ["kit"]],
		"heart": Vector2(1214, 628),
		"pal": {"wall": "#1f2a3a", "wall2": "#18212e", "shadow": "#0c1118", "desk": "#3e4a45", "desk_top": "#55625b", "paper": "#f1ede4",
			"ink": "#22252a", "accent": "#c97b4a", "pin": "#b33a3a", "light": "#f2c88a", "cork": "#8a6b4a", "brass": "#b89a5a",
			"steel": "#8d969c", "note": "#b33a3a", "card": "#141a22", "card_ink": "#f1ede4"},
		"lines": {
			"hello": ["At ease. ...That was for me, not you.", "Shift log's open. You're the only entry worth reading.", "Sit. I've counted the exits. There's one, and you're standing in it."],
			"open": "I'm off shift. Properly. ...Stay?",
			"closed": "I'm still on shift. Ask me again when I'm not.",
			"caught": ["Eyes front, soldier. ...Fine. Eyes wherever you like.", "You're staring. I'm logging it.", "Seven years on sentry and I still can't stand being watched by you. In a good way. Stop it."],
			"still": "Quiet. No alarms, no orders. I could get used to this.",
		},
	}


func person() -> Dictionary:
	return {"feet": Vector2(760, 1040), "h": 880.0}


## How far the board's grid has come loose: nothing on a cold evening, a little more with every warm one.
func _loose() -> float:
	return need_v("closeness")


func _slip_rect(i: int) -> Rect2:
	return Rect2(BOARD.position.x + 28, BOARD.position.y + 24 + i * 61, 254, 46)


func _slip_tilt(i: int) -> float:
	var sgn := -1.0 if i % 2 == 0 else 1.0
	return sgn * (0.01 + 0.05 * _loose()) * (1.0 + 0.3 * (i % 3))


func layout(place_count: int) -> Dictionary:
	var go: Array = []
	for i in place_count:
		go.append({"rect": _slip_rect(i % 5), "tilt": _slip_tilt(i)})
	return {"go": go,
		"help": {"rect": Rect2(880, 612, 236, 50), "tilt": 0.0},
		"rest": {"rect": Rect2(940, 312, 168, 44), "tilt": 0.0},
		"mini": {"rect": Rect2(286, 612, 196, 50), "tilt": 0.0},
		"night": {"rect": Rect2(1084, 456, 182, 54), "tilt": 0.0}}


func need_spots() -> Dictionary:
	return {"rest": Rect2(1000, 372, 84, 166), "closeness": Rect2(570, 488, 130, 50), "intimacy": Rect2(180, 486, 90, 54),
		"own0": Rect2(420, 468, 130, 72), "own1": Rect2(846, 500, 140, 40)}


func toy_rect() -> Rect2:
	return Rect2(700, 520, 64, 22)


func touch(_at: Vector2) -> String:
	_click_t = 0.0
	_clicks += 1
	return ["Click. Old habit. Keeps my hand off the lock.", "Click-click. That one meant 'stay'. It's a code. I just made it up.", "You click it too, now. We're going to drive Laura mad."][(_clicks - 1) % 3]


func _process(delta: float) -> void:
	super._process(delta)
	_click_t += delta


func paint_back(ci: CanvasItem) -> void:
	var rest := need_v("rest")
	vgrad(ci, Rect2(0, 0, 1280, DESK_Y), pal("wall"), pal("shadow"))
	# riveted bulkhead seams: it is a cabin on the Contrary
	for k in 6:
		var x := 210.0 + k * 210.0
		line(ci, Vector2(x, 0), Vector2(x, DESK_Y), Color(0, 0, 0, 0.25), 2.0)
		for r in 8:
			ci.draw_circle(Vector2(x + 7, 40 + r * 64), 2.0, Color(pal("steel"), 0.18))
	line(ci, Vector2(0, 96), Vector2(1280, 96), Color(0, 0, 0, 0.2), 2.0)
	# the porthole behind her: stars, and the clock she keeps by it
	var ph := Vector2(560, 196)
	ci.draw_circle(ph, 52, pal("steel").darkened(0.45))
	ci.draw_circle(ph, 44, Color("#0a0e16"))
	for s in 9:
		var sp := ph + Vector2(cos(s * 2.3) * (10 + (s * 7) % 30), sin(s * 1.7) * (8 + (s * 5) % 28))
		ci.draw_circle(sp, 1.2 + (s % 3) * 0.4, Color(1, 1, 1, 0.35 + 0.3 * flicker(s * 1.9, 1.5, 0.5)))
	for a in 8:
		ci.draw_circle(ph + Vector2.from_angle(a * TAU / 8.0) * 48, 2.0, pal("steel").darkened(0.1))
	# the cork board: where you could go, pinned in rows that loosen
	ci.draw_rect(BOARD.grow(8), pal("desk").darkened(0.35))
	ci.draw_rect(BOARD, pal("cork"))
	for k in 60:
		var d := BOARD.position + Vector2(fmod(k * 53.0, BOARD.size.x), fmod(k * 37.0, BOARD.size.y))
		ci.draw_circle(d, 1.5, Color(0, 0, 0, 0.12))
	var places: Array = ctx.get("places", [])
	for i in places.size():
		var r := _slip_rect(i % 5)
		var pin := r.position + Vector2(-12, 20)
		ci.draw_circle(pin + Vector2(1, 2), 5, Color(0, 0, 0, 0.3))
		ci.draw_circle(pin, 5, pal("pin"))
		ci.draw_circle(pin + Vector2(-1.5, -1.5), 1.6, pal("pin").lightened(0.5))
	# a photo pinned in the corner, slightly crooked: the one unofficial thing on it
	ci.draw_set_transform(Vector2(BOARD.end.x - 32, BOARD.position.y + 62), 0.12 + 0.1 * _loose(), Vector2.ONE)
	ci.draw_rect(Rect2(-24, -30, 48, 40), pal("paper"))
	ci.draw_rect(Rect2(-20, -26, 40, 28), Color("#3b4c5e"))
	ci.draw_circle(Vector2(-6, -12), 5, Color("#c7b08a", 0.8))
	ci.draw_circle(Vector2(7, -11), 5, Color("#c7b08a", 0.8))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# the door, and the lantern on its hook beside it: the night
	ci.draw_rect(DOOR.grow(6), pal("steel").darkened(0.5))
	vgrad(ci, DOOR, pal("desk").darkened(0.25), pal("desk").darkened(0.45))
	ci.draw_rect(Rect2(DOOR.position + Vector2(18, 24), Vector2(DOOR.size.x - 36, 150)), Color(0, 0, 0, 0.15), false, 2.0)
	ci.draw_circle(DOOR.position + Vector2(22, 250), 6, pal("brass"))
	# boots by the door, side by side, laced: part of her kit
	var kit := own_v(1)
	for b in 2:
		var bp := Vector2(DOOR.position.x - 70 + b * 28, DESK_Y - 4)
		var slump := 0.0 if kit > 0.5 else 10.0 * (1.0 - kit * 2.0) * (1.0 if b == 1 else 0.0)
		quad(ci, bp + Vector2(-8, -46 + slump), bp + Vector2(8, -46 + slump), bp + Vector2(10, 0), bp + Vector2(-10, 0), Color("#1a1612"))
		quad(ci, bp + Vector2(-10, -8), bp + Vector2(22, -8), bp + Vector2(22, 0), bp + Vector2(-10, 0), Color("#1a1612"))
	var ln := Vector2(1098, 206)
	line(ci, ln + Vector2(0, -34), ln + Vector2(22, -34), pal("steel"), 3.0)
	line(ci, ln + Vector2(0, -34), ln + Vector2(0, -20), pal("steel"), 2.0)
	if glow > 0.02:
		light(ci, ln + Vector2(0, 10), 260.0 * glow, pal("light"), 0.42 * glow * flicker(4.0))
	ci.draw_rect(Rect2(ln + Vector2(-13, -20), Vector2(26, 6)), pal("brass").darkened(0.2))
	ci.draw_rect(Rect2(ln + Vector2(-11, -14), Vector2(22, 32)), Color(pal("light"), 0.15 + 0.75 * glow))
	ci.draw_rect(Rect2(ln + Vector2(-11, -14), Vector2(22, 32)), pal("brass").darkened(0.2), false, 2.0)
	ci.draw_rect(Rect2(ln + Vector2(-13, 18), Vector2(26, 5)), pal("brass").darkened(0.2))
	if glow > 0.02:
		flame(ci, ln + Vector2(0, 14), 16.0 * glow, pal("light").lightened(0.3), glow, 4.0)
	# the lamp's arm reaches up from the desk: her rest is how steadily it burns
	var lb := Vector2(1050, DESK_Y - 6)
	var lh := Vector2(1006, 392)
	line(ci, lb, lb + Vector2(-6, -96), pal("steel").darkened(0.2), 5.0)
	line(ci, lb + Vector2(-6, -96), lh + Vector2(20, -6), pal("steel").darkened(0.2), 5.0)
	var on := 1.0 - glow
	var steady := 0.35 + 0.65 * rest
	quad(ci, lh + Vector2(-6, -18), lh + Vector2(34, -10), lh + Vector2(22, 16), lh + Vector2(-26, 8), pal("steel").darkened(0.05))
	if on > 0.02:
		ci.draw_colored_polygon(PackedVector2Array([lh + Vector2(-24, 10), lh + Vector2(20, 16), lh + Vector2(-40, DESK_Y - lh.y + 6), lh + Vector2(-220, DESK_Y - lh.y + 6)]),
			Color(pal("light"), 0.08 * on * steady * flicker(2.0, 9.0, 0.3 * (1.0 - rest))))
		light(ci, lh + Vector2(-20, 20), 180.0, pal("light"), 0.3 * on * steady * flicker(2.0, 9.0, 0.3 * (1.0 - rest)))
	vignette(ci, 0.8)


func paint_front(ci: CanvasItem) -> void:
	var y := DESK_Y
	var rest := need_v("rest")
	# the desk
	vgrad(ci, Rect2(0, y, 1280, 14), pal("desk_top"), pal("desk"))
	vgrad(ci, Rect2(0, y + 14, 1280, 720 - y - 14), pal("desk"), pal("shadow"))
	line(ci, Vector2(0, y + 14), Vector2(1280, y + 14), Color(0, 0, 0, 0.35), 2.0)
	for k in 4:
		ci.draw_rect(Rect2(60 + k * 320, y + 40, 220, 120), Color(0, 0, 0, 0.12), false, 2.0)
		ci.draw_rect(Rect2(150 + k * 320, y + 92, 40, 6), Color(pal("steel"), 0.4))
	# the lamp's base and the pool it throws on the blotter
	if glow < 0.98:
		pool(ci, Vector2(890, y + 4), 230, 22, pal("light"), 0.3 * (1.0 - glow) * (0.35 + 0.65 * rest))
	ell(ci, Vector2(1050, y - 2), 28, 7, pal("steel").darkened(0.35), 20)
	# the tin of kept notes: one folded note for every night that was yours
	var tin := Vector2(224, y)
	ci.draw_rect(Rect2(tin + Vector2(-36, -40), Vector2(72, 40)), pal("steel").darkened(0.3))
	ci.draw_rect(Rect2(tin + Vector2(-36, -40), Vector2(72, 6)), pal("steel").darkened(0.1))
	var kept := steps(need_v("intimacy"), 6)
	for k in kept:
		ci.draw_set_transform(tin + Vector2(-24 + k * 9, -42 - (k % 2) * 4), -0.2 + k * 0.08, Vector2.ONE)
		ci.draw_rect(Rect2(-6, -12, 12, 16), pal("paper").darkened(0.04 * (k % 3)))
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# the padlock she practises on: Hold Still
	var pl := Vector2(386, y)
	ci.draw_arc(pl + Vector2(0, -34), 12, PI, TAU, 14, pal("steel").lightened(0.1) if hot == "mini" else pal("steel"), 4.0, true)
	if hot == "mini":
		ci.draw_arc(pl + Vector2(6, -40), 12, PI, TAU, 14, Color(pal("steel"), 0.4), 2.0, true)
	ci.draw_rect(Rect2(pl + Vector2(-17, -34), Vector2(34, 30)), pal("brass"))
	ci.draw_circle(pl + Vector2(0, -22), 4, Color("#2a2418"))
	ci.draw_rect(Rect2(pl + Vector2(-1.5, -22), Vector2(3, 9)), Color("#2a2418"))
	# the roster: a DONE stamp for every order seen to
	var ro := Rect2(430, y - 70, 112, 68)
	ci.draw_set_transform(ro.get_center(), -0.04, Vector2.ONE)
	var rr := Rect2(-ro.size * 0.5, ro.size)
	ci.draw_rect(rr.grow(3), pal("desk").darkened(0.45))
	ci.draw_rect(rr, pal("paper"))
	ci.draw_rect(Rect2(rr.position + Vector2(40, -6), Vector2(32, 9)), pal("steel"))
	var done := steps(own_v(0), 5)
	for r in 5:
		var ly := rr.position.y + 12 + r * 11
		line(ci, Vector2(rr.position.x + 8, ly), Vector2(rr.position.x + 62, ly), Color(pal("ink"), 0.45), 1.0)
		ci.draw_rect(Rect2(rr.position.x + 72, ly - 6, 8, 8), Color(pal("ink"), 0.6), false, 1.0)
		if r < done:
			line(ci, Vector2(rr.position.x + 72, ly - 2), Vector2(rr.position.x + 76, ly + 2), pal("pin"), 2.0)
			line(ci, Vector2(rr.position.x + 76, ly + 2), Vector2(rr.position.x + 84, ly - 8), pal("pin"), 2.0)
	if done >= 5:
		ci.draw_set_transform(ro.get_center() + Vector2(14, 6), -0.3, Vector2.ONE)
		ci.draw_rect(Rect2(-26, -10, 52, 20), Color(pal("pin"), 0.7), false, 2.0)
		if fonts.has("body"):
			text(ci, fonts.body, Vector2(-21, 6), "DONE", 13, Color(pal("pin"), 0.8))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# two mugs, hers and yours: nearer the closer you are. Tea in both when she's rested.
	var close := need_v("closeness")
	var gap := lerpf(96.0, 34.0, close)
	for sx: float in [-1.0, 1.0]:
		var mp := Vector2(636 + sx * gap * 0.5, y)
		ci.draw_rect(Rect2(mp + Vector2(-14, -34), Vector2(28, 34)), pal("paper") if sx < 0 else pal("accent"))
		ci.draw_arc(mp + Vector2(14 * sx, -18), 8, -PI * 0.5 if sx > 0 else PI * 0.5, PI * 0.5 if sx > 0 else PI * 1.5, 10, pal("paper") if sx < 0 else pal("accent"), 3.0, true)
		ell(ci, mp + Vector2(0, -34), 13, 3, pal("accent").darkened(0.45), 14)
	steam(ci, Vector2(636, y - 40), 40, pal("paper"), 0.25 + 0.35 * close, 1.0)
	# her pen: the toy
	var pen := Vector2(732, y - 10)
	ci.draw_set_transform(pen, -0.2, Vector2.ONE)
	ci.draw_rect(Rect2(-28, -4, 56, 8), pal("ink"))
	ci.draw_rect(Rect2(20, -3, 10, 6), pal("brass"))
	var plunge := 4.0 if _click_t < 0.12 else 0.0
	ci.draw_rect(Rect2(-36 + plunge, -2, 8, 4), pal("steel"))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# the kit roll: picks laid out, one oiled bright for every part of her kit in order
	var kr := Rect2(846, y - 30, 140, 28)
	ci.draw_rect(kr, Color("#5a4632"))
	ci.draw_rect(kr, Color("#2a1e14"), false, 1.5)
	var shine := steps(own_v(1), 6)
	for k in 6:
		var px := kr.position.x + 14 + k * 20
		line(ci, Vector2(px, kr.position.y + 4), Vector2(px + 2, kr.position.y - 10), pal("steel").lightened(0.3) if k < shine else pal("steel").darkened(0.35), 2.5)
	vignette(ci, 0.3)


func paint_person(ci: CanvasItem, feet: Vector2, h: float, breath: float, lean: float) -> void:
	silhouette(ci, feet, h, {"tone": Color("#141b24"), "accent": pal("pin"), "side": -1.0,
		"pose": "table", "hair_style": "ponytail", "wear": "jacket", "sw": 0.108, "ww": 0.07, "hw": 0.09}, breath, lean)


func person_lights(is_painted: bool) -> Array:
	var who := person()
	var f: Vector2 = who.feet
	var h := float(who.h)
	if is_painted:
		return [{"at": f + Vector2(0.4, -0.86) * h, "r": 0.4 * h, "c": pal("light"), "a": 0.14 * glow}]
	return [
		{"at": f + Vector2(0.32, -0.62) * h, "r": 0.42 * h, "c": pal("light"), "a": (0.18 + 0.22 * need_v("rest")) * (1.0 - glow)},
		{"at": f + Vector2(0.4, -0.86) * h, "r": 0.46 * h, "c": pal("light"), "a": 0.4 * glow},
		{"at": f + Vector2(-0.24, -0.98) * h, "r": 0.3 * h, "c": Color("#9fb4d6"), "a": 0.12},
	]
