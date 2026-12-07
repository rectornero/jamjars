extends "res://scripts/minigames/mg_base.gd"
## 1. Thorn Duel (minigames-spec v3). Grimgor's old scarecrow telegraphs high or low on your
## plant's type rhythm; Up/Down blocks, dead on time counters. 8 exchanges. A hit costs a life;
## at zero lives the duel ends. Wild twist: a counter staggers the next attack (free block).

const DuelT := preload("res://scripts/duel.gd")

const HIT_X := 580.0
const FROM_X := 840.0
const TRAVEL := 1.2
const LANE := {"high": 330.0, "low": 450.0}

var ty := "pit"
var marks: Array = []
var stray := 0
var lives := 1
var pops: Array = []           # [text, t, col]
var lunge_me := 0.0
var lunge_them := 0.0
var squash := 0.0
var stagger_next := false

func _ready_game() -> void:
	game_id = "thorn_duel"
	ty = ptype()

func start() -> void:
	state = "play"
	marks.clear()
	for a in DuelT.attacks(ty):
		marks.append("")
	stray = 0
	lives = lives_for()
	pops.clear()
	play_track("back_" + ty)

func _unhandled_key_input(e: InputEvent) -> void:
	if not (e is InputEventKey) or not e.pressed or e.echo:
		return
	get_viewport().set_input_as_handled()
	if state == "play" and e.keycode in [KEY_UP, KEY_W]:
		_press("high")
	elif state == "play" and e.keycode in [KEY_DOWN, KEY_S]:
		_press("low")
	else:
		_base_input(e)

func _gui_input(e: InputEvent) -> void:
	if state == "play" and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_press("high" if e.position.y < (LANE.high + LANE.low) / 2.0 else "low")
	elif state != "play":
		_base_input(e)

func _next_open(from: int) -> int:
	for i in range(from, marks.size()):
		if marks[i] == "":
			return i
	return -1

func _press(side: String) -> void:
	var t := now()
	var at := DuelT.attacks(ty)
	var win := window()
	var best := -1
	var bd := 1e9
	for i in at.size():
		if marks[i] != "":
			continue
		var d: float = absf(t - at[i].t)
		if d <= win and d < bd:
			bd = d
			best = i
	if best < 0:
		# v0.9.3: pressing in time with an attack your wild form already staggered is no whiff
		for i in at.size():
			if marks[i] == "stagger" and absf(t - at[i].t) <= win:
				return
		stray += 1
		pops.append(["WHIFF", t, LILAC])
		fx_miss(Vector2(390, 450), false)
		return
	if side != at[best].side:
		_take_hit(best, t)
	elif bd <= win * 0.4:
		marks[best] = "counter"
		pops.append([DuelT.COUNTER[ty], t, EMBER])
		lunge_me = 1.0
		shake = 6.0
		m._sfx("slam")
		m._hit(0.09)
		fx_hit(Vector2(HIT_X, LANE[side]), D.TYPES[ty].tint, true, Vector2(340, 330))
		fx.shards(Vector2(HIT_X, LANE[side]), BONE, 4)
		if is_wild():
			var n := _next_open(best + 1)
			if n >= 0:
				marks[n] = "stagger"
				pops.append(["STAGGERED", t + 0.25, MINT])
	else:
		marks[best] = "block"
		pops.append(["BLOCK", t, MINT])
		m._sfx("chord")
		fx_hit(Vector2(HIT_X, LANE[side]), D.TYPES[ty].tint, false, Vector2(340, 330))

func _take_hit(i: int, t: float) -> void:
	marks[i] = "hit"
	pops.append(["HIT", t, BLOOD])
	lunge_them = 1.0
	squash = 1.0
	shake = 4.0
	lives -= 1
	fx_miss(Vector2(350, 450))
	m._sfx("growl")
	if lives <= 0:
		for k in marks.size():
			if marks[k] == "":
				marks[k] = "hit"
		_end()

func _end() -> void:
	var gr := DuelT.grade_marks(marks, stray)
	var counters := marks.count("counter")
	finish(gr.grade, counters * 100 + marks.count("block") * 40 + marks.count("stagger") * 40)

func _process(dt: float) -> void:
	super._process(dt)
	lunge_me = maxf(0.0, lunge_me - dt * 3.0)
	lunge_them = maxf(0.0, lunge_them - dt * 3.0)
	squash = maxf(0.0, squash - dt * 3.0)
	if state == "play":
		var t := now()
		var at := DuelT.attacks(ty)
		for i in at.size():
			if state == "play" and marks[i] == "" and t > at[i].t + window():
				_take_hit(i, t)
		if state == "play" and t > DuelT.length(ty):
			_end()

## Grimgor's old scarecrow: a post, a crossbar, a stitched sack head with goat horns and a
## coat full of holes. Original, drawn in code.
func _scarecrow(at: Vector2, lean: float) -> void:
	draw_set_transform(at, lean * 0.2)
	var wood := Color("#6b4a3a")
	draw_rect(Rect2(-7, -260, 14, 260), wood)
	draw_rect(Rect2(-110, -200, 220, 12), wood)
	var coat := Color("#5a4466")
	draw_colored_polygon(PackedVector2Array([Vector2(-96, -198), Vector2(96, -198), Vector2(70, -70), Vector2(40, -86), Vector2(10, -62), Vector2(-24, -84), Vector2(-70, -70)]), coat)
	for h in [Vector2(-40, -150), Vector2(30, -120), Vector2(-10, -100)]:
		draw_circle(h, 7, Color("#2b1d33"))
	draw_rect(Rect2(-96, -198, 192, 8), Color("#ffb38a"))
	var sack := Color("#d8c3a5")
	draw_circle(Vector2(0, -236), 38, sack)
	draw_polyline(PackedVector2Array([Vector2(-36, -226), Vector2(36, -226)]), Color("#8a6f55"), 3.0)
	# goat horns
	draw_polyline(PackedVector2Array([Vector2(-26, -262), Vector2(-50, -290), Vector2(-74, -284), Vector2(-80, -262)]), BONE, 9.0)
	draw_polyline(PackedVector2Array([Vector2(26, -262), Vector2(50, -290), Vector2(74, -284), Vector2(80, -262)]), BONE, 9.0)
	# stitched X eyes and a stitched grin
	for ex in [-14, 14]:
		draw_line(Vector2(ex - 7, -250), Vector2(ex + 7, -238), INK, 3.0)
		draw_line(Vector2(ex + 7, -250), Vector2(ex - 7, -238), INK, 3.0)
	for k in 5:
		draw_line(Vector2(-16 + k * 8, -218), Vector2(-16 + k * 8, -212), INK, 2.0)
	draw_line(Vector2(-18, -215), Vector2(18, -215), INK, 2.0)
	# a thorn club in the right hand
	draw_line(Vector2(104, -196), Vector2(140, -250 - lean * 30.0), Color("#3a2a24"), 9.0)
	for k in 4:
		var p := Vector2(104, -196).lerp(Vector2(140, -250 - lean * 30.0), 0.4 + k * 0.18)
		draw_colored_polygon(PackedVector2Array([p + Vector2(-4, 0), p + Vector2(10, -6), p + Vector2(-2, 6)]), BONE)
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	var off := Vector2(randf_range(-shake, shake), randf_range(-shake, shake)) if shake > 0 and not m.reduce_motion else Vector2.ZERO
	draw_set_transform(off)
	draw_backdrop("THORN DUEL", "Block high (Up / W / click above) or low (Down / S / click below). Dead on time is a counter: your %s." % DuelT.COUNTER[ty].to_lower())
	draw_set_transform(off)
	var me_pos := Vector2(340 + lunge_me * 60.0, 560)
	draw_plant_at(me_pos, plant, 2.3 * (1.0 - squash * 0.12), false, "lunge" if lunge_me > 0.2 else ("hit" if squash > 0.2 else ""), 1.0 if state == "play" else 0.3)
	_scarecrow(Vector2(1000 - lunge_them * 60.0, 560), lunge_them)
	text(Vector2(340, 150), GardenT.form_name(plant), m.rocker, 20, BONE, true)
	text(Vector2(1000, 150), "Grimgor's old scarecrow", m.rocker, 20, BONE, true)
	if state == "play":
		_draw_lanes()
		for i in lives:
			draw_circle(Vector2(60 + i * 28, 130), 10, BLOOD)
			draw_circle(Vector2(60 + i * 28, 130), 10, BONE, false, 2.0)
	draw_set_transform(Vector2.ZERO)
	draw_fx()
	if state == "ready":
		draw_ready()
	elif state == "done":
		draw_done()
		text(Vector2(640, 392), "%d counters · %d blocks%s" % [marks.count("counter"), marks.count("block") + marks.count("stagger"), (" · %d whiffs" % stray) if stray > 0 else ""], m.body, 14, Color(BONE, 0.8), true)

func _draw_lanes() -> void:
	var t := now()
	var win := window()
	for side in ["high", "low"]:
		var y: float = LANE[side]
		draw_rect(Rect2(HIT_X - 30, y - 26, FROM_X - HIT_X + 80, 52), Color(INK, 0.45))
		text(Vector2(HIT_X - 96, y + 6), side.to_upper(), m.metal, 18, BONE)
	draw_rect(Rect2(HIT_X - win * (FROM_X - HIT_X) / TRAVEL, LANE.high - 30, win * 2 * (FROM_X - HIT_X) / TRAVEL, LANE.low - LANE.high + 60), Color(MINT, 0.22))
	draw_line(Vector2(HIT_X, LANE.high - 34), Vector2(HIT_X, LANE.low + 34), BONE, 3.0)
	var at := DuelT.attacks(ty)
	for i in at.size():
		var a: Dictionary = at[i]
		if marks[i] != "":
			continue
		var x: float = HIT_X + (a.t - t) / TRAVEL * (FROM_X - HIT_X)
		if x > FROM_X + 40 or x < HIT_X - 60:
			continue
		var y: float = LANE[DuelT.shown_side(a, t, ty)]
		var col: Color = D.TYPES[ty].tint
		var pts := PackedVector2Array([Vector2(x - 18, y), Vector2(x + 10, y - 18), Vector2(x + 4, y), Vector2(x + 10, y + 18)])
		draw_colored_polygon(pts, col)
		pts.append(pts[0])
		draw_polyline(pts, BONE, 2.0)
	for p in pops:
		var age: float = t - p[1]
		if age < 0.0 or age > 0.8:
			continue
		text(Vector2(340, 250 - age * 50), p[0], m.metal, 36, Color(p[2], 1.0 - age), true)
