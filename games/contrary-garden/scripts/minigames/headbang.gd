extends "res://scripts/minigames/mg_base.gd"
## 3. Headbang (minigames-spec v3): one button on every beat while the tempo climbs for 20
## seconds. A missed beat costs a life ("the neck gives up"). Start tempo by type: Doom 60,
## Epic 160, Pit 180, Grim 200 with off-beats. Wild twist: every 8th beat is free.

const START_BPM := {"doom": 60.0, "epic": 160.0, "pit": 180.0, "grim": 200.0}
const LENGTH := 20.0
const CLIMB := 0.25           # the tempo ends 25% faster than it starts (v0.8: 35% was brutal for Grim)
const COUNT := 4

var ty := "pit"
var beats: Array = []         # [{t, free, off}]
var marks: Array = []         # "", "perfect", "hit", "miss", "free"
var stray := 0
var lives := 1
var click: AudioStreamPlayer
var next_click := 0
var bang := 0.0
var pops: Array = []

func _ready_game() -> void:
	game_id = "headbang"
	ty = ptype()
	click = AudioStreamPlayer.new()
	click.volume_db = -4.0
	var path := "res://assets/audio/hit_%s.wav" % ty
	if ResourceLoader.exists(path):
		click.stream = load(path)
	add_child(click)

static func bpm_at(ty_: String, t: float) -> float:
	return float(START_BPM[ty_]) * (1.0 + CLIMB * clampf(t / LENGTH, 0.0, 1.0))

## Beat times in seconds from the start of the count-in. Pure, for tests.
static func make_beats(ty_: String, wild: bool) -> Array:
	var out: Array = []
	var b0: float = 60.0 / float(START_BPM[ty_])
	var t: float = COUNT * b0
	var i := 0
	while t < COUNT * b0 + LENGTH:
		var bl: float = 60.0 / bpm_at(ty_, t - COUNT * b0)
		var off := ty_ == "grim" and i % 8 in [3, 7]
		out.append({"t": t + (bl * 0.5 if off else 0.0), "free": wild and i % 8 == 7, "off": off})
		t += bl
		i += 1
	return out

static func grade_marks(marks_: Array, stray_: int) -> Dictionary:
	var pts := 0
	var n := 0
	for k in marks_:
		if k == "free":
			continue
		n += 1
		pts += {"perfect": 2, "hit": 1}.get(k, 0)
	var score := float(maxi(0, pts - stray_)) / float(maxi(1, 2 * n))
	var gr := -1
	if score >= 0.85:
		gr = 2
	elif score >= 0.6:
		gr = 1
	elif score >= 0.3:
		gr = 0
	return {"grade": gr, "score": score}

func start() -> void:
	state = "play"
	beats = make_beats(ty, is_wild())
	marks.clear()
	for b in beats:
		marks.append("free" if b.free else "")
	stray = 0
	lives = lives_for()
	next_click = 0
	pops.clear()
	play_track("")            # no backing track: the clock runs on ticks, the beat is the click

func _unhandled_key_input(e: InputEvent) -> void:
	if not (e is InputEventKey) or not e.pressed or e.echo:
		return
	get_viewport().set_input_as_handled()
	if state == "play" and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_DOWN]:
		_press()
	else:
		_base_input(e)

func _gui_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton) or not e.pressed or e.button_index != MOUSE_BUTTON_LEFT:
		return
	if state == "play":
		_press()
	else:
		_base_input(e)

func _press() -> void:
	var t := now()
	bang = 1.0
	var best := -1
	var bd := 1e9
	for i in beats.size():
		if marks[i] != "":
			continue
		var d: float = absf(t - beats[i].t)
		if d <= window() and d < bd:
			bd = d
			best = i
	if best < 0:
		# pressing on a free beat is never a mistake
		for i in beats.size():
			if beats[i].free and absf(t - beats[i].t) <= window():
				return
		stray += 1
		pops.append(["OFF", t, LILAC])
		fx_miss(Vector2(390, 440), false)
		return
	if bd <= window() * 0.4:
		marks[best] = "perfect"
		pops.append(["BANG", t, EMBER])
		shake = 3.0
	else:
		marks[best] = "hit"
		pops.append(["HIT", t, MINT])
	fx_hit(Vector2(860, 330), D.TYPES[ty].tint, bd <= window() * 0.4, Vector2(380, 330))

func _process(dt: float) -> void:
	super._process(dt)
	bang = maxf(0.0, bang - dt * 6.0)
	if state != "play":
		return
	var t := now()
	var b0: float = 60.0 / float(START_BPM[ty])
	while next_click < COUNT and t >= next_click * b0:
		click.play()
		next_click += 1
	for i in beats.size():
		if i + COUNT == next_click and t >= beats[i].t:
			click.play()
			next_click += 1
		if state == "play" and marks[i] == "" and t > beats[i].t + window():
			marks[i] = "miss"
			lives -= 1
			pops.append(["NECK!", t, BLOOD])
			fx_miss(Vector2(390, 440))
			m._sfx("growl")
			if lives <= 0:
				for k in marks.size():
					if marks[k] == "":
						marks[k] = "miss"
				_end()
	if state == "play" and t > beats[-1].t + window() + 0.2:
		_end()

func _end() -> void:
	var gr := grade_marks(marks, stray)
	finish(gr.grade, marks.count("perfect") * 100 + marks.count("hit") * 50)

func _draw() -> void:
	var off := Vector2(randf_range(-shake, shake), randf_range(-shake, shake)) if shake > 0 and not m.reduce_motion else Vector2.ZERO
	draw_backdrop("HEADBANG", "Space or click on every beat. The tempo climbs. Miss a beat and the neck gives up.%s" % (" Blight slips in off-beats." if ty == "grim" else ""))
	draw_set_transform(off)
	var t := now() if state == "play" else 0.0
	var center := Vector2(380, 560)
	var tilt := (0.35 * bang) if not m.reduce_motion else 0.0
	# the plant bangs its head: lean forward on each press
	var keep_cv = m.cv
	m.cv = self
	m.rage = 0.5 + bang * 0.5
	m.sprite_anim = "lunge" if bang > 0.4 else ""
	draw_set_transform(center + off, tilt, Vector2.ONE)
	m._draw_plant(Vector2.ZERO, plant, 2.4, 0.0)
	draw_set_transform(off)
	m.sprite_anim = ""
	m.rage = 0.0
	m.cv = keep_cv
	text(Vector2(380, 150), GardenT.form_name(plant), m.rocker, 20, BONE, true)
	if state == "play":
		_draw_rings(t)
		text(Vector2(1160, 140), "%d bpm" % roundi(bpm_at(ty, maxf(0.0, t - COUNT * 60.0 / START_BPM[ty]))), m.metal, 30, EMBER, true)
		# the neck: one vertebra per life
		for i in lives:
			draw_rect(Rect2(52, 150 + i * 26, 34, 18), BONE)
			draw_rect(Rect2(52, 150 + i * 26, 34, 18), INK, false, 2.0)
		text(Vector2(46, 140), "NECK", m.rocker, 16, BONE)
	draw_set_transform(Vector2.ZERO)
	draw_fx()
	if state == "ready":
		draw_ready()
	elif state == "done":
		draw_done()
		text(Vector2(640, 392), "%d bangs · %d hits · %d missed" % [marks.count("perfect"), marks.count("hit"), marks.count("miss")], m.body, 14, Color(BONE, 0.8), true)

func _draw_rings(t: float) -> void:
	var target := Vector2(860, 330)
	var tint: Color = D.TYPES[ty].tint.lightened(0.2)
	draw_arc(target, 46, 0, TAU, 48, BONE, 4.0)
	draw_arc(target, 46 + window() * 260.0, 0, TAU, 48, Color(MINT, 0.35), 2.0)
	for i in beats.size():
		var dtb: float = beats[i].t - t
		if dtb < -0.1 or dtb > 0.7 or marks[i] in ["perfect", "hit", "miss"]:
			continue
		var r := 46.0 + maxf(0.0, dtb) * 260.0
		var col := EMBER if beats[i].free else (Color("#9ec9ff") if beats[i].off else tint)
		draw_arc(target, r, 0, TAU, 48, Color(col, clampf(1.2 - dtb, 0.2, 1.0)), 5.0)
		if beats[i].free and dtb < 0.3:
			text(target + Vector2(0, -70), "FREE", m.metal, 26, EMBER, true)
	for p in pops:
		var age: float = t - p[1]
		if age < 0.0 or age > 0.6:
			continue
		text(target + Vector2(0, 12 - age * 40), p[0], m.metal, 30, Color(p[2], 1.0 - age / 0.6), true)
