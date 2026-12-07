extends Control
## Thorn Duel (minigames-spec v2): a standalone action minigame from the Shed or the title.
## Your plant against a Neighbour's plant; block high or low on the rival's rhythm. Pays Mulch by
## grade. Never touches a run. Rules in duel.gd; drawing borrows main.gd's plant painter.

const D := preload("res://scripts/data.gd")
const GardenT := preload("res://scripts/garden.gd")
const DuelT := preload("res://scripts/duel.gd")

const INK := Color("#1d1024")
const BONE := Color("#efe3d3")
const BLOOD := Color("#c2243b")
const EMBER := Color("#ff9a3c")
const MINT := Color("#bfe3c8")
const LILAC := Color("#c9a6dc")
const HIT_X := 520.0
const FROM_X := 800.0
const TRAVEL := 1.2
const LANE := {"high": 330.0, "low": 450.0}
const RIVAL_OF := {"pit": "thistle", "epic": "rose", "grim": "nightshade", "doom": "fern"}
const WIN := 0.12

var m
var state := "pick"           # pick, play, result
var mine := {}
var rival := {}
var rtype := "pit"
var t0_us := 0
var presses: Array = []
var marks: Array = []         # per attack: "", "counter", "block", "hit"
var pops: Array = []          # [text, born_t, col]
var shake := 0.0
var lunge_me := 0.0
var lunge_them := 0.0
var squash := 0.0
var result := {}
var player: AudioStreamPlayer
var picker: VBoxContainer
var res_box: HBoxContainer

func setup(main) -> void:
	m = main
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	player = AudioStreamPlayer.new()
	player.volume_db = -6.0
	add_child(player)
	picker = VBoxContainer.new()
	picker.position = Vector2(60, 130)
	picker.add_theme_constant_override("separation", 8)
	add_child(picker)
	res_box = HBoxContainer.new()
	res_box.position = Vector2(440, 600)
	res_box.add_theme_constant_override("separation", 10)
	add_child(res_box)

func open() -> void:
	visible = true
	_pick_screen()

func _known_forms() -> Array:
	var out: Array = []
	for sp in D.PLANTS:
		var best := ""
		for f in ["S", "A", "B", "AF", "BF", "W"]:
			if f == "S" or m.save.discovered.has(D.SPECIES[sp].forms[f]) or m.save.greenhouse:
				best = f
		if sp in m._unlocked() or best != "S":
			out.append({"species": sp, "form": best})
	return out

func _pick_screen() -> void:
	state = "pick"
	res_box.visible = false
	picker.visible = true
	for ch in picker.get_children():
		ch.queue_free()
	m._label(picker, "Pick your fighter (any plant you've discovered, at its best known form):", m.body, 16, BONE)
	var row := HFlowContainer.new()
	row.custom_minimum_size = Vector2(1160, 0)
	row.add_theme_constant_override("h_separation", 6)
	picker.add_child(row)
	for f in _known_forms():
		var c := {"type": "plant", "species": f.species, "form": f.form, "graft": "", "scars": 1 if f.form.ends_with("F") else 0, "water": 2, "still": 0}
		var b = m._button(row, GardenT.form_name(c), 15)
		b.add_theme_font_override("font", m.rocker)
		b.pressed.connect(func(): mine = c; queue_redraw())
	m._label(picker, "Pick the rival: its type sets the rhythm.", m.body, 16, BONE)
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 6)
	picker.add_child(row2)
	for ty in ["pit", "epic", "grim", "doom"]:
		var sp: String = RIVAL_OF[ty]
		var b = m._button(row2, "%s %s (%s)" % [D.TYPES[ty].name, D.SPECIES[sp].common, ["fast jabs", "gallops", "feints", "slow slams"][["pit", "epic", "grim", "doom"].find(ty)]], 15)
		b.add_theme_font_override("font", m.rocker)
		b.pressed.connect(func(): rtype = ty; _set_rival(); queue_redraw())
	var go_row := HBoxContainer.new()
	go_row.add_theme_constant_override("separation", 10)
	picker.add_child(go_row)
	var go = m._button(go_row, "FIGHT", 26)
	go.pressed.connect(_start)
	var back = m._button(go_row, "Back", 18)
	back.pressed.connect(_close)
	if mine.is_empty():
		var kf := _known_forms()
		var f0: Dictionary = kf[kf.size() - 1] if kf.size() > 0 else {"species": "daisy", "form": "S"}
		mine = {"type": "plant", "species": f0.species, "form": f0.form, "graft": "", "scars": 1, "water": 2, "still": 0}
	_set_rival()
	queue_redraw()

func _set_rival() -> void:
	rival = {"type": "plant", "species": RIVAL_OF[rtype], "form": "BF", "graft": "", "scars": 2, "water": 2, "still": 0}

func _start() -> void:
	picker.visible = false
	state = "play"
	presses.clear()
	pops.clear()
	marks.clear()
	for a in DuelT.attacks(rtype):
		marks.append("")
	var path := "res://assets/audio/back_%s.wav" % rtype
	if ResourceLoader.exists(path):
		player.stream = load(path)
		player.play()
	t0_us = Time.get_ticks_usec()

func now() -> float:
	return (Time.get_ticks_usec() - t0_us) / 1000000.0 - AudioServer.get_output_latency() - float(m.save.get("latency", 0.0))

func _close() -> void:
	player.stop()
	visible = false
	if m.screen == "play":
		m._refresh()

func _unhandled_key_input(e: InputEvent) -> void:
	if not visible or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	if state == "play":
		if e.keycode in [KEY_UP, KEY_W]:
			_press("high")
		elif e.keycode in [KEY_DOWN, KEY_S]:
			_press("low")
		get_viewport().set_input_as_handled()
	elif e.keycode == KEY_ESCAPE:
		_close()
		get_viewport().set_input_as_handled()

func _gui_input(e: InputEvent) -> void:
	if state == "play" and e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_press("high" if e.position.y < (LANE.high + LANE.low) / 2.0 else "low")

func _press(side: String) -> void:
	var t := now()
	presses.append([t, side])
	var at := DuelT.attacks(rtype)
	var best := -1
	var bd := 1e9
	for i in at.size():
		if marks[i] != "":
			continue
		var d: float = absf(t - at[i].t)
		if d <= WIN and d < bd:
			bd = d
			best = i
	if best < 0:
		pops.append(["WHIFF", t, LILAC])
		return
	if side != at[best].side:
		_take_hit(best, t)
	elif bd <= WIN * 0.4:
		marks[best] = "counter"
		pops.append(["COUNTER", t, EMBER])
		lunge_me = 1.0
		shake = 6.0
		m._sfx("slam")
		m._hit(0.09)
	else:
		marks[best] = "block"
		pops.append(["BLOCK", t, MINT])
		m._sfx("chord")

func _take_hit(i: int, t: float) -> void:
	marks[i] = "hit"
	pops.append(["HIT", t, BLOOD])
	lunge_them = 1.0
	squash = 1.0
	shake = 3.0
	m._sfx("growl")

func _process(dt: float) -> void:
	if not visible:
		return
	shake = maxf(0.0, shake - dt * 30.0)
	lunge_me = maxf(0.0, lunge_me - dt * 3.0)
	lunge_them = maxf(0.0, lunge_them - dt * 3.0)
	squash = maxf(0.0, squash - dt * 3.0)
	if state == "play":
		var t := now()
		var at := DuelT.attacks(rtype)
		for i in at.size():
			if marks[i] == "" and t > at[i].t + WIN:
				_take_hit(i, t)
		if t > DuelT.length(rtype):
			_finish()
	queue_redraw()

func _finish() -> void:
	player.stop()
	state = "result"
	result = DuelT.grade(rtype, presses, WIN)
	var pay: int = DuelT.REWARD[result.grade]
	m.gacha.add_resource("mulch", pay)
	result["pay"] = pay
	for ch in res_box.get_children():
		ch.queue_free()
	res_box.visible = true
	var again = m._button(res_box, "Again", 20)
	again.pressed.connect(func(): res_box.visible = false; _start())
	var other = m._button(res_box, "Change fighters", 18)
	other.pressed.connect(_pick_screen)
	var back = m._button(res_box, "Back", 18)
	back.pressed.connect(_close)
	if result.grade >= 1:
		m._sfx("riff")

func _text(pos: Vector2, s: String, font: Font, fs: int, col: Color, center := false) -> void:
	var x := pos.x - (font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 2.0 if center else 0.0)
	draw_string(font, Vector2(x, pos.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _plant(at: Vector2, c: Dictionary, sc: float, flip: bool, anim: String, rage: float) -> void:
	var keep_cv = m.cv
	m.cv = self
	m.rage = rage
	m.sprite_anim = anim
	draw_set_transform(at, 0.0, Vector2(-1.0 if flip else 1.0, 1.0))
	m._draw_plant(Vector2.ZERO, c, sc, sin(m.t_total * 2.1 + at.x) * 0.09)
	draw_set_transform(Vector2.ZERO)
	m.sprite_anim = ""
	m.rage = 0.0
	m.cv = keep_cv

func _draw() -> void:
	var off := Vector2(randf_range(-shake, shake), randf_range(-shake, shake)) if shake > 0 and not m.reduce_motion else Vector2.ZERO
	draw_set_transform(off)
	for i in 20:
		var t := float(i) / 20
		draw_rect(Rect2(0, 720 * t, 1280, 37), Color("#e9dcf2").lerp(Color("#5a4466"), t))
	draw_rect(Rect2(0, 560, 1280, 160), Color("#7b4e3b"))
	draw_rect(Rect2(0, 556, 1280, 8), Color("#5d8c4f"))
	for i in 40:
		draw_colored_polygon(PackedVector2Array([Vector2(i * 33, 556), Vector2(i * 33 + 6, 540), Vector2(i * 33 + 12, 556)]), Color("#2b1d33"))
	_text(Vector2(28, 62), "THORN DUEL", m.metal, 52, INK)
	_text(Vector2(34, 96), "Block high (Up / W / click above) or low (Down / S / click below). Dead on time is a counter. Never touches your garden.", m.body, 14, Color(INK, 0.8))
	var me_pos := Vector2(380 + lunge_me * 60.0, 560)
	var them_pos := Vector2(900 - lunge_them * 60.0, 560)
	if not mine.is_empty():
		var sc := 2.3 * (1.0 - squash * 0.12)
		_plant(me_pos, mine, sc, false, "lunge" if lunge_me > 0.2 else ("hit" if squash > 0.2 else ""), 1.0 if state == "play" else 0.4)
	_plant(them_pos, rival, 2.3, true, "lunge" if lunge_them > 0.2 else "", 1.0 if state == "play" else 0.4)
	_text(Vector2(380, 150), GardenT.form_name(mine) if not mine.is_empty() else "", m.rocker, 20, INK, true)
	_text(Vector2(900, 150), "%s (%s)" % [GardenT.form_name(rival), D.TYPES[rtype].name], m.rocker, 20, INK, true)
	if state == "play":
		_draw_lanes()
	if state == "result":
		draw_rect(Rect2(380, 250, 520, 330), Color(INK, 0.9))
		draw_rect(Rect2(380, 250, 520, 330), LILAC, false, 2.0)
		var gname: String = ["CRACKED", "SOLID", "LOUD", "PERFECT"][result.grade + 1]
		_text(Vector2(640, 320), gname, m.metal, 64, EMBER if result.grade >= 1 else BONE, true)
		_text(Vector2(640, 370), "%d counters · %d blocks%s" % [result.counters, result.blocks, (" · %d whiffs" % result.stray) if result.stray > 0 else ""], m.body, 16, BONE, true)
		_text(Vector2(640, 420), "+%d Mulch for the Merch Stand" % result.pay, m.rocker, 24, MINT, true)
		_text(Vector2(640, 452), "Mulch now: %d" % m._mulch(), m.body, 14, Color(BONE, 0.8), true)
	draw_set_transform(Vector2.ZERO)

func _draw_lanes() -> void:
	var t := now()
	for side in ["high", "low"]:
		var y: float = LANE[side]
		draw_rect(Rect2(HIT_X - 30, y - 26, FROM_X - HIT_X + 80, 52), Color(INK, 0.35))
		_text(Vector2(HIT_X - 90, y + 6), side.to_upper(), m.metal, 18, INK)
	draw_rect(Rect2(HIT_X - WIN * 350.0 / TRAVEL, LANE.high - 30, WIN * 2 * 350.0 / TRAVEL, LANE.low - LANE.high + 60), Color(MINT, 0.25))
	draw_line(Vector2(HIT_X, LANE.high - 34), Vector2(HIT_X, LANE.low + 34), BONE, 3.0)
	var at := DuelT.attacks(rtype)
	for i in at.size():
		var a: Dictionary = at[i]
		if marks[i] != "":
			continue
		var x: float = HIT_X + (a.t - t) / TRAVEL * (FROM_X - HIT_X)
		if x > FROM_X + 40 or x < HIT_X - 60:
			continue
		var side: String = DuelT.shown_side(a, t, rtype)
		var y: float = LANE[side]
		var col: Color = D.TYPES[rtype].tint
		draw_colored_polygon(PackedVector2Array([Vector2(x - 18, y), Vector2(x + 10, y - 18), Vector2(x + 4, y), Vector2(x + 10, y + 18)]), col)
		draw_polyline(PackedVector2Array([Vector2(x - 18, y), Vector2(x + 10, y - 18), Vector2(x + 4, y), Vector2(x + 10, y + 18), Vector2(x - 18, y)]), INK, 2.0)
	for p in pops:
		var age: float = t - p[1]
		if age < 0.0 or age > 0.8:
			continue
		_text(Vector2(380, 260 - age * 50), p[0], m.metal, 40, Color(p[2], 1.0 - age), true)
