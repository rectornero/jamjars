extends "res://scripts/minigames/mg_base.gd"
## 2. Rehearsal (minigames-spec v3): your plant's own Shout-Off song, solo, for a crowd of
## Skulled Ones. First the riff plays (LISTEN), then you sing it back on the backing track.
## Space or click; hold the long Grim notes. A missed note costs a life. Graded with the
## Shout-Off's own function. Wild twist: the crowd joins the chorus and the last bar doubles.

const HIT_X := 330.0
const SPEED := 260.0          # pixels per second on the highway
const LANE_Y := 300.0

var ty := "pit"
var phase := "call"           # call, response
var notes: Array = []         # [start, end] in response seconds
var taken: Array = []         # per note: "", "on", "done"
var presses: Array = []       # [down, up]
var down_at := -1.0
var lives := 1
var flash := 0.0
var sing := 0.0
var pops: Array = []

func _ready_game() -> void:
	game_id = "rehearsal"
	ty = ShowT.song_type(plant)

func start() -> void:
	state = "play"
	phase = "call"
	notes = ShowT.note_times(ty)
	taken.clear()
	for n in notes:
		taken.append("")
	presses.clear()
	pops.clear()
	down_at = -1.0
	lives = lives_for()
	play_track("call_" + ty)

func _last_bar_t() -> float:
	var s: Dictionary = ShowT.SONGS[ty]
	return (s.count + s.beats - 4) * ShowT.beat_len(ty)

func _unhandled_key_input(e: InputEvent) -> void:
	if not (e is InputEventKey) or e.echo:
		return
	get_viewport().set_input_as_handled()
	if state == "play" and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_UP]:
		if e.pressed:
			_down()
		else:
			_up()
	elif e.pressed:
		_base_input(e)

func _gui_input(e: InputEvent) -> void:
	if state == "play" and e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_down()
		else:
			_up()
	elif state != "play" and e is InputEventMouseButton and e.pressed:
		_base_input(e)

func _down() -> void:
	if phase != "response" or down_at >= 0.0:
		return
	down_at = now()
	sing = 1.0
	var best := -1
	var bd := 1e9
	for i in notes.size():
		if taken[i] != "":
			continue
		var d: float = absf(down_at - notes[i][0])
		if d <= window() and d < bd:
			bd = d
			best = i
	if best < 0:
		pops.append(["OFF KEY", down_at, LILAC])
		fx_miss(Vector2(220, 450), false)
		return
	taken[best] = "on"
	flash = 1.0
	m._sfx("chord")
	if bd <= window() * 0.4:
		pops.append(["PERFECT", down_at, EMBER])
		shake = 3.0
	else:
		pops.append(["HIT", down_at, MINT])
	fx_hit(Vector2(HIT_X, LANE_Y), D.TYPES[ty].tint, bd <= window() * 0.4, Vector2(200, 330))

func _up() -> void:
	if down_at < 0.0:
		return
	presses.append([down_at, now()])
	for i in notes.size():
		if taken[i] == "on":
			taken[i] = "done"
	down_at = -1.0

func _lose_life(t: float) -> void:
	lives -= 1
	pops.append(["MISSED", t, BLOOD])
	fx_miss(Vector2(220, 450))
	m._sfx("growl")
	if lives <= 0:
		pops.append(["VOICE GIVES OUT", t, BLOOD])
		_end()

func _end() -> void:
	if down_at >= 0.0:
		_up()
	var res := ShowT.grade(ty, presses, window())
	var pts := 0
	for i in res.marks.size():
		var k: String = res.marks[i]
		var p := 2 if k == "perfect" else (1 if k == "hit" else 0)
		pts += p
		if is_wild() and p > 0 and presses[i][0] >= _last_bar_t():
			pts += p           # the crowd joins the chorus
	var score := minf(1.0, float(maxi(0, pts - res.stray)) / float(2 * notes.size()))
	var gr := -1
	if score >= 0.85:
		gr = 2
	elif score >= 0.6:
		gr = 1
	elif score >= 0.3:
		gr = 0
	finish(gr, roundi(score * 1000.0))

func _process(dt: float) -> void:
	super._process(dt)
	flash = maxf(0.0, flash - dt * 4.0)
	sing = maxf(0.0, sing - dt * 3.0)
	if down_at >= 0.0:
		sing = 1.0
	if state != "play":
		return
	var t := now()
	if phase == "call":
		if t >= ShowT.phrase_len(ty) + 0.15:
			phase = "response"
			play_track("back_" + ty)
		return
	for i in notes.size():
		if state == "play" and taken[i] == "" and t > notes[i][0] + window():
			taken[i] = "missed"
			_lose_life(t)
	if state == "play" and t > ShowT.phrase_len(ty) + 0.3:
		_end()

func _crowd(beat: float) -> void:
	for i in 22:
		var x := 40.0 + i * 58.0
		var bob := absf(sin((beat + i * 0.13) * PI)) * (10.0 if state == "play" and phase == "response" else 3.0)
		if m.reduce_motion:
			bob = 0.0
		var y := 690.0 - bob
		var col := Color("#160b1d")
		draw_circle(Vector2(x, y), 24, col)
		draw_rect(Rect2(x - 30, y + 14, 60, 40), col)
		draw_polyline(PackedVector2Array([Vector2(x - 12, y - 18), Vector2(x - 26, y - 34), Vector2(x - 34, y - 26)]), Color("#3a2a40"), 5.0)
		draw_polyline(PackedVector2Array([Vector2(x + 12, y - 18), Vector2(x + 26, y - 34), Vector2(x + 34, y - 26)]), Color("#3a2a40"), 5.0)
		if is_wild() and phase == "response" and state == "play" and now() >= _last_bar_t() and i % 3 == 0:
			draw_rect(Rect2(x - 4, y - 70, 8, 34), Color(EMBER, 0.8))   # raised fists for the chorus

func _draw() -> void:
	var off := Vector2(randf_range(-shake, shake), randf_range(-shake, shake)) if shake > 0 and not m.reduce_motion else Vector2.ZERO
	draw_backdrop("REHEARSAL", "Listen to the riff, then sing it back: Space or click on each note, hold the long ones. Song: %s, %s." % [D.TYPES[ty].name, ShowT.SONGS[ty].style])
	draw_set_transform(off)
	var t := now() if state == "play" else 0.0
	var beat := t / ShowT.beat_len(ty)
	# spotlight
	draw_colored_polygon(PackedVector2Array([Vector2(170, 120), Vector2(230, 120), Vector2(330, 600), Vector2(70, 600)]), Color(1, 0.95, 0.85, 0.07 + flash * 0.1))
	draw_plant_at(Vector2(200, 560), plant, 2.2, false, "lunge" if sing > 0.2 else "", 0.6 + sing * 0.4)
	text(Vector2(200, 186), GardenT.form_name(plant), m.rocker, 20, BONE, true)
	if state == "play":
		_draw_highway(t)
		for i in lives:
			draw_circle(Vector2(60 + i * 28, 130), 10, BLOOD)
			draw_circle(Vector2(60 + i * 28, 130), 10, BONE, false, 2.0)
	_crowd(beat)
	draw_set_transform(Vector2.ZERO)
	draw_fx()
	if state == "ready":
		draw_ready()
	elif state == "done":
		draw_done()

func _draw_highway(t: float) -> void:
	draw_rect(Rect2(HIT_X - 40, LANE_Y - 40, 900, 80), Color(INK, 0.55))
	draw_rect(Rect2(HIT_X - window() * SPEED, LANE_Y - 44, window() * 2 * SPEED, 88), Color(MINT, 0.2))
	draw_line(Vector2(HIT_X, LANE_Y - 50), Vector2(HIT_X, LANE_Y + 50), BONE, 3.0)
	var col: Color = D.TYPES[ty].tint.lightened(0.15)
	if phase == "call":
		text(Vector2(760, LANE_Y - 70), "LISTEN", m.metal, 40, Color(BONE, 0.7 + 0.3 * sin(t * 8.0)), true)
	else:
		text(Vector2(760, LANE_Y - 70), "SING IT BACK", m.metal, 40, EMBER, true)
		if is_wild() and t >= _last_bar_t():
			text(Vector2(760, LANE_Y + 96), "THE CROWD JOINS THE CHORUS · DOUBLE POINTS", m.rocker, 20, EMBER, true)
	for i in notes.size():
		if taken[i] in ["done", "missed"] and phase == "response":
			continue
		var n: Array = notes[i]
		var x0: float = HIT_X + (n[0] - t) * SPEED
		var x1: float = HIT_X + (n[1] - t) * SPEED
		if x1 < HIT_X - 80 or x0 > 1260:
			continue
		var a := 0.45 if phase == "call" else 1.0
		if x1 > x0 + 2:
			draw_rect(Rect2(x0, LANE_Y - 12, x1 - x0, 24), Color(col, 0.6 * a))
		var pts := PackedVector2Array([Vector2(x0, LANE_Y - 26), Vector2(x0 + 18, LANE_Y), Vector2(x0, LANE_Y + 26), Vector2(x0 - 18, LANE_Y)])
		draw_colored_polygon(pts, Color(col, a))
		pts.append(pts[0])
		draw_polyline(pts, Color(BONE, a), 2.0)
	for p in pops:
		var age: float = t - p[1]
		if age < 0.0 or age > 0.8:
			continue
		text(Vector2(HIT_X + 20, LANE_Y - 110 - age * 40), p[0], m.metal, 30, Color(p[2], 1.0 - age))
