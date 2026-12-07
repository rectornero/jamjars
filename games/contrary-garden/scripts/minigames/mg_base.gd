extends Control
## Shared base for the build thread's minigames (Thorn Duel, Rehearsal, Headbang).
## Interface agreed with the minigames thread: setup(main, plant), signal finished(result)
## with {game, grade, grade_name, mulch, score}. Never touches g or the plot.

signal finished(result)

const D := preload("res://scripts/data.gd")
const GardenT := preload("res://scripts/garden.gd")
const ShowT := preload("res://scripts/showdown.gd")
const FxT := preload("res://scripts/fx/mini_fx.gd")

const INK := Color("#1d1024")
const BONE := Color("#efe3d3")
const BLOOD := Color("#c2243b")
const EMBER := Color("#ff9a3c")
const MINT := Color("#bfe3c8")
const LILAC := Color("#c9a6dc")
const GRADE_NAMES := {-1: "CRACKED", 0: "SOLID", 1: "LOUD", 2: "PERFECT"}
const PAY := {-1: 1, 0: 2, 1: 4, 2: 6}   # minigames-spec v3: Mulch by grade, no caps

var m
var plant := {}
var game_id := ""
var state := "ready"          # ready, play, done
var t0_us := 0
var shake := 0.0
var player: AudioStreamPlayer
var result := {}
var fx := FxT.new()           # shared juice (scripts/fx/mini_fx.gd): cosmetic only
var streak := 0               # good hits in a row, for the glints at milestones
var done_t := 0.0             # seconds on the end card, for the grade's pop
var sent := false             # finished already emitted (guards double Mulch on repeated input)

func setup(main, p: Dictionary) -> void:
	m = main
	plant = p
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	player = AudioStreamPlayer.new()
	player.volume_db = -6.0
	add_child(player)
	fx.on = true
	_ready_game()

func _ready_game() -> void:
	pass

func ptype() -> String:
	return D.SPECIES[plant.species].type

## Knobs from the plant (spec v3): stage sets lives, scars widen the window, wild adds a twist.
func lives_for() -> int:
	return 3 if plant.form == "W" else GardenT.stage(plant) + 1

func window() -> float:
	return 0.10 + 0.015 * mini(plant.get("scars", 0), 2)

func is_wild() -> bool:
	return plant.form == "W"

func play_track(n: String) -> void:
	var path := "res://assets/audio/%s.wav" % n
	if ResourceLoader.exists(path):
		player.stream = load(path)
		player.play()
	t0_us = Time.get_ticks_usec()

## Seconds since the track started, minus output latency and the player's calibration.
func now() -> float:
	var lat: float = float(m.save.get("latency", 0.0)) + AudioServer.get_output_latency()
	if player.playing and player.get_playback_position() > 0.0:
		return player.get_playback_position() + AudioServer.get_time_since_last_mix() - lat
	return (Time.get_ticks_usec() - t0_us) / 1000000.0 - lat

func finish(grade: int, score: int) -> void:
	var fresh := state != "done"   # the end card's confetti falls once, however often this is called
	player.stop()
	state = "done"
	result = {"game": game_id, "grade": grade, "grade_name": GRADE_NAMES[grade], "mulch": PAY[grade], "score": score}
	m._sfx("riff" if grade >= 1 else "chord")
	if fresh:
		done_t = 0.0
		streak = 0
		fx.calm = m.reduce_motion
		fx.end_card(grade)        # confetti by grade; CRACKED gets one sad leaf

func text(pos: Vector2, s: String, font: Font, fs: int, col: Color, center := false) -> void:
	var x := pos.x - (font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 2.0 if center else 0.0)
	draw_string(font, Vector2(x, pos.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func draw_plant_at(at: Vector2, c: Dictionary, sc: float, flip := false, anim := "", rage := 0.0) -> void:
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

func draw_backdrop(title: String, help: String) -> void:
	for i in 20:
		var t := float(i) / 20
		draw_rect(Rect2(0, 720 * t, 1280, 37), Color("#3a2347").lerp(Color("#0f0814"), t))
	draw_rect(Rect2(0, 560, 1280, 160), Color("#2b1d33"))
	var soil = m._tile("soil") if m.spr.get("tiles", {}).has("tiles") else null
	if soil != null:
		for i in 16:
			draw_texture_rect(soil, Rect2(i * 82, 560, 82, 82), false, Color(0.6, 0.5, 0.64))
			draw_texture_rect(m._tile("soil_deep"), Rect2(i * 82, 642, 82, 82), false, Color(0.42, 0.36, 0.48))
	for i in 40:
		draw_colored_polygon(PackedVector2Array([Vector2(i * 33, 560), Vector2(i * 33 + 6, 544), Vector2(i * 33 + 12, 560)]), Color("#160b1d"))
	text(Vector2(28, 62), title, m.metal, 52, Color("#f1d6ff"))
	text(Vector2(34, 94), help, m.body, 14, Color(BONE, 0.85))
	text(Vector2(1250 - 220, 62), "lives %d · window %d ms" % [lives_for(), roundi(window() * 1000)], m.body, 14, Color(BONE, 0.8))

func draw_ready() -> void:
	draw_rect(Rect2(390, 250, 500, 200), Color(INK, 0.9))
	draw_rect(Rect2(390, 250, 500, 200), LILAC, false, 2.0)
	text(Vector2(640, 320), GardenT.form_name(plant), m.rocker, 24, BONE, true)
	text(Vector2(640, 360), "%s · %s%s" % [D.TYPES[ptype()].name, "wild twist on" if is_wild() else "", ""], m.body, 15, Color(BONE, 0.8), true)
	text(Vector2(640, 410), "Space or click to start · Esc to leave", m.body, 15, MINT, true)

func draw_done() -> void:
	draw_rect(Rect2(390, 230, 500, 280), Color(INK, 0.92))
	draw_rect(Rect2(390, 230, 500, 280), LILAC, false, 2.0)
	text(Vector2(640, 268), GardenT.form_name(plant).to_upper(), m.rocker, 18, Color(BONE, 0.85), true)
	var sc := 1.0 if m.reduce_motion else 1.0 + 0.55 * pow(maxf(0.0, 1.0 - done_t / 0.32), 2.0)   # the grade stamps down
	draw_set_transform(Vector2(640, 314), 0.0, Vector2(sc, sc))
	text(Vector2(0, 22), result.grade_name, m.metal, 64, EMBER if result.grade >= 1 else BONE, true)
	draw_set_transform(Vector2.ZERO)
	text(Vector2(640, 364), "score %d" % result.score, m.body, 15, Color(BONE, 0.8), true)
	text(Vector2(640, 436), "+%d Mulch for the Merch Stand" % result.mulch, m.rocker, 24, MINT, true)
	text(Vector2(640, 484), "Space or click to go on", m.body, 14, Color(BONE, 0.6), true)

func _base_input(e: InputEvent) -> bool:
	## Handles start, leave and the end card. Returns true when it used the event.
	if sent:
		return true
	if e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		player.stop()
		sent = true
		if state == "done":
			emit_signal("finished", result)  # v0.9: Esc on the end card keeps the Mulch you earned
		else:
			emit_signal("finished", {"game": game_id, "grade": -1, "grade_name": "LEFT", "mulch": 0, "score": 0})
		return true
	var go: bool = (e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE, KEY_ENTER]) or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)
	if go and state == "ready":
		start()
		return true
	if go and state == "done":
		sent = true
		emit_signal("finished", result)
		return true
	return false

func start() -> void:
	state = "play"

func _process(dt: float) -> void:
	shake = maxf(0.0, shake - dt * 30.0)
	fx.calm = m != null and m.reduce_motion
	fx.update(dt)
	if state == "done":
		done_t += dt
	queue_redraw()

# ------------------------------------------------------------------ juice (cosmetic only)

## A good hit at the timing mark: sparks and a ring in the type colour, a tiny screen kick,
## and glints over the plant (star) when the streak reaches a milestone.
func fx_hit(at: Vector2, col: Color, perfect := false, star := Vector2.ZERO) -> void:
	fx.hit(at, col.lightened(0.3), perfect)
	shake = maxf(shake, 3.0 if perfect else 1.5)
	streak += 1
	if streak in [3, 5, 8] or (streak >= 10 and streak % 5 == 0):
		fx.glints(at + Vector2(0, -56) if star == Vector2.ZERO else star, EMBER.lightened(0.45), mini(3 + int(streak * 0.25), 7), 56.0)

## A miss: a grey puff by the plant. A lost life (hurt) adds the red flash at the screen edge.
func fx_miss(at: Vector2, hurt := true) -> void:
	streak = 0
	fx.miss(at, hurt)

## Each game's _draw calls this over its scene and under its ready or end card.
func draw_fx() -> void:
	fx.draw(self, size)
