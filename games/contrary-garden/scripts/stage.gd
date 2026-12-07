extends Control
## The Shout-Off screen (showdown-spec.md v2): line-up, call and response, verdict.
## Rules live in showdown.gd; this file only draws, listens and keeps time.
## Timing runs off the audio clock, minus the output latency and the player's calibration.

const D := preload("res://scripts/data.gd")
const GardenT := preload("res://scripts/garden.gd")
const ShowT := preload("res://scripts/showdown.gd")
const L := preload("res://scripts/lines.gd")
const StageFx := preload("res://scripts/fx/stage_fx.gd")

const INK := Color("#1d1024")
const BLOOD := Color("#c2243b")
const EMBER := Color("#ff9a3c")
const LILAC := Color("#c9a6dc")
const MINT := Color("#bfe3c8")
const BONE := Color("#efe3d3")
const HIT_X := 300.0
const LANE_Y := 600.0
const SPEED := 340.0          # lane pixels per second
const JUDGES := ["vorga", "hush", "seldom"]

signal finished

var m                         # main.gd, for fonts, plant drawing, save and sounds
var sh                        # showdown rules
var state := "lineup"         # lineup, intro, call, response, result, verdict, calibrate
var sel := -1                 # selected slot in the line-up
var sel_bench := -1
var hover_slot := -1
var hover_bench := -1
var verse := 0
var st := 0.0                 # seconds in the current state
var player: AudioStreamPlayer
var hitp: AudioStreamPlayer
var t0_us := 0
var presses: Array = []       # [down, up] in song seconds
var down_at := -1.0
var auto_next := 0            # Assist: next note to sing on its own
var last: Dictionary = {}     # the last verse result
var graded: Dictionary = {}
var fx: Array = []
var shake := 0.0
var flash := 0.0
var bang := 0.0               # crowd headbang
var words: Array = []         # [text, born] popping above the singer
var calib: Array = []
var btn_row: HBoxContainer
var assist_btn: Button
var go_btn: Button
var auto := false             # Ghost Year: play every verse on Assist, no clicks
# looks only (v0.9): particles, sound waves, spotlights and the pit crowd live in fx/stage_fx.gd
var juice = StageFx.new()
var call_k := -1              # the last note of the call that already sent its sound wave
var verdict_lit := false      # the verdict show has started
var pit_skip := PackedFloat32Array()   # x centres the pit crowd leaves clear (the bowing singers)
var shake_off := Vector2.ZERO  # this frame's shake offset, so the fx can hand the transform back

func setup(main, showdown, ghost_mode := false) -> void:
	m = main
	sh = showdown
	auto = ghost_mode
	sh.assist = m.save.get("assist", false) or auto
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	player = AudioStreamPlayer.new()
	player.volume_db = -4.0
	add_child(player)
	hitp = AudioStreamPlayer.new()
	hitp.volume_db = -6.0
	hitp.max_polyphony = 4
	add_child(hitp)
	btn_row = HBoxContainer.new()
	btn_row.position = Vector2(470, 26)
	btn_row.add_theme_constant_override("separation", 10)
	add_child(btn_row)
	var bg = m._button(btn_row, "Best guess", 18)
	bg.tooltip_text = "Pair your plants the way that wins most verses at a Solid grade."
	bg.pressed.connect(func(): sh.best_matching(); sel = -1; queue_redraw())
	assist_btn = m._button(btn_row, "", 18)
	assist_btn.tooltip_text = "Your plants sing on their own at a Solid grade. Only the garden decides. Nothing else changes."
	assist_btn.pressed.connect(_toggle_assist)
	var cb = m._button(btn_row, "Calibrate timing", 18)
	cb.tooltip_text = "Tap Space on each beat you hear. Fixes audio lag, mostly on the web."
	cb.pressed.connect(_start_calibrate)
	go_btn = m._button(btn_row, "Begin the Shout-Off", 22)
	go_btn.pressed.connect(_begin)
	_label_assist()
	if sh.slots() == 0:
		state = "verdict"
		btn_row.visible = false
	elif auto:
		sh.best_matching()
		_begin()

func _label_assist() -> void:
	assist_btn.text = "Let them sing: %s" % ("ON" if sh.assist else "off")

func _toggle_assist() -> void:
	sh.assist = not sh.assist
	m.save["assist"] = sh.assist
	m._write_save()
	_label_assist()

# ------------------------------------------------------------------ clock

func _play(stream_name: String) -> void:
	var path := "res://assets/audio/%s.wav" % stream_name
	if ResourceLoader.exists(path):
		player.stream = load(path)
		player.play()
	t0_us = Time.get_ticks_usec()

## Song time in seconds: the audio clock when it runs, the system clock otherwise.
func now() -> float:
	var lat: float = m.save.get("latency", 0.0)
	if player.playing and player.get_playback_position() > 0.0:
		return player.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency() - lat
	return (Time.get_ticks_usec() - t0_us) / 1000000.0 - lat

func _hit_sound(ty: String) -> void:
	var path := "res://assets/audio/hit_%s.wav" % ty
	if ResourceLoader.exists(path):
		hitp.stream = load(path)
		hitp.play()

var merch_t = null             # merch.gd, loaded once for pennant colours
var own_sfx := {}              # players this stage owns; never put into m.audio (freed with the stage)

func _sfx(n: String) -> void:
	if m.audio.has(n) and is_instance_valid(m.audio[n]):
		m._sfx(n)
		return
	if not own_sfx.has(n):
		var path := "res://assets/audio/%s.wav" % n
		if not ResourceLoader.exists(path):
			return
		var p := AudioStreamPlayer.new()
		p.stream = load(path)
		p.volume_db = -6.0
		add_child(p)
		own_sfx[n] = p
	own_sfx[n].play()

# ------------------------------------------------------------------ flow

func _begin() -> void:
	btn_row.visible = false
	verse = 0
	sh.verses.clear()
	_enter("intro")

func _enter(s: String) -> void:
	state = s
	st = 0.0
	match s:
		"intro":
			words.clear()
		"call":
			_play("call_" + ShowT.song_type(sh.theirs[verse]))
			bang = 1.0
			call_k = -1
		"response":
			presses.clear()
			down_at = -1.0
			auto_next = 0
			_play("back_" + ShowT.song_type(sh.mine[verse]))
		"result":
			player.stop()
			var gr := 0
			if not sh.assist:
				if down_at >= 0.0:
					presses.append([down_at, now()])
					down_at = -1.0
				graded = ShowT.grade(ShowT.song_type(sh.mine[verse]), presses, ShowT.window(sh.mine[verse]))
				gr = graded.grade
			else:
				graded = {"grade": 0, "hits": 0, "notes": 0}
			last = sh.resolve(verse, gr)
			if not last.get("forfeit", false):
				juice.calm = m.reduce_motion
				juice.grade_burst(gr, Vector2(250, 300), Vector2(1030, 300))
			if last.win:
				_sfx("crowd")
				_kick(12 if last.super_heavy else 6)
				_burst(Vector2(330, 420), 30, EMBER)
				if last.super_heavy:
					_flash(0.5)
			else:
				_sfx("crack")
				_burst(Vector2(330, 420), 14, Color(LILAC, 0.8), true)
		"verdict":
			player.stop()
			var v: String = sh.verdict()
			_kick(16 if v == "MASTER CARETAKER" else 4)
			_sfx("frost" if v == "GREENHORN" else "riff")
			if v == "MASTER CARETAKER":
				_flash(0.6)
				_burst(Vector2(640, 330), 60, EMBER)

func _next_after_result() -> void:
	verse += 1
	if sh.decided() or verse >= sh.slots():
		_enter("verdict")
	else:
		_enter("intro")

var done := false              # finished already emitted (the host counts the win once)

func _finish() -> void:
	if done:
		return
	done = true
	player.stop()
	emit_signal("finished")

# ------------------------------------------------------------------ input

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion and state == "lineup":
		hover_slot = _slot_at(e.position)
		hover_bench = _bench_at(e.position)
		queue_redraw()
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if state in ["response", "calibrate"]:
			_press(e.pressed)
			accept_event()
			return
		if not e.pressed:
			return
		match state:
			"lineup":
				_lineup_click(e.position)
			"intro":
				_enter("call")
			"call":
				pass
			"result":
				if st > 0.6:
					_next_after_result()
			"verdict":
				if st > 0.8:
					_finish()

func _unhandled_key_input(e: InputEvent) -> void:
	if not (e is InputEventKey) or e.echo:
		return
	if e.keycode == KEY_SPACE or e.keycode == KEY_ENTER:
		if state in ["response", "calibrate"]:
			_press(e.pressed)
		elif e.pressed:
			match state:
				"lineup": _begin()
				"intro": _enter("call")
				"result":
					if st > 0.6:
						_next_after_result()
				"verdict":
					if st > 0.8:
						_finish()
		get_viewport().set_input_as_handled()

func _press(down: bool) -> void:
	var t := now()
	if state == "calibrate":
		if down:
			calib.append(t)
		return
	if sh.assist:
		return
	if down and down_at < 0.0:
		down_at = t
		_hit_sound(ShowT.song_type(sh.mine[verse]))
		_word_pop()
		juice.press_pop(_press_quality(t), Vector2(392, 388), Vector2(HIT_X, LANE_Y), _tint(sh.mine[verse]))
		bang = 1.0
	elif not down and down_at >= 0.0:
		presses.append([down_at, t])
		down_at = -1.0

func _word_pop() -> void:
	var c: Dictionary = sh.mine[verse]
	var line := ShowT.shout(ShowT.song_type(c), sh.g.seed_code + verse * 3)
	var w: PackedStringArray = line.replace("...", " ").split(" ", false)
	var k := presses.size() + auto_next
	words.append([w[k % w.size()], 0.0, 0])
	_burst(Vector2(330, 400), 8, D.SPECIES[c.species].petal)
	juice.shout_wave(Vector2(392, 388), 0.0, _tint(c), sh.volume(c))

## Looks only: a type's colour, lifted where it would sink into the dusk.
func _tint(c: Dictionary) -> Color:
	if c.is_empty():
		return LILAC
	var tc: Color = D.TYPES[ShowT.song_type(c)].tint
	return tc.lerp(Color("#f7e3d7"), 0.3) if tc.get_luminance() < 0.45 else tc

## Looks only: how a press at song time t would land, 2 dead on, 1 in the window, 0 stray.
## It follows the matching in ShowT.grade (nearest open note) and never feeds the score.
func _press_quality(t: float) -> int:
	var c: Dictionary = sh.mine[verse]
	var win: float = ShowT.window(c)
	var notes: Array = ShowT.note_times(ShowT.song_type(c))
	var used := {}
	var q := 0
	for pr in presses + [[t, t]]:
		var best := -1
		var bd := 1e9
		for i in notes.size():
			if used.has(i):
				continue
			var d: float = absf(pr[0] - notes[i][0])
			if d <= win and d < bd:
				bd = d
				best = i
		q = 0
		if best >= 0:
			used[best] = true
			q = 2 if bd <= win * 0.4 else 1
	return q

func _lineup_click(pos: Vector2) -> void:
	var s := _slot_at(pos)
	var b := _bench_at(pos)
	if s >= 0:
		if sel_bench >= 0:
			sh.field(sel_bench, s)
			sel_bench = -1
			sel = -1
		elif sel >= 0 and sel != s:
			sh.swap(sel, s)
			sel = -1
		else:
			sel = s if sel != s else -1
	elif b >= 0:
		if sel >= 0:
			sh.field(b, sel)
			sel = -1
		else:
			sel_bench = b if sel_bench != b else -1
	else:
		sel = -1
		sel_bench = -1
	m._sfx("growl")
	queue_redraw()

func _slot_x(i: int) -> float:
	var k: int = sh.slots()
	return 640.0 + (i - (k - 1) / 2.0) * 330.0

func _slot_at(p: Vector2) -> int:
	for i in sh.slots():
		if Rect2(Vector2(_slot_x(i) - 140, 420), Vector2(280, 170)).has_point(p):
			return i
	return -1

func _bench_at(p: Vector2) -> int:
	for i in sh.bench.size():
		if Rect2(Vector2(210 + i * 96 - 40, 612), Vector2(80, 96)).has_point(p):
			return i
	return -1

# ------------------------------------------------------------------ calibration

func _start_calibrate() -> void:
	calib.clear()
	m.save["latency"] = 0.0
	state = "calibrate"
	st = 0.0
	btn_row.visible = false
	_play("back_doom")   # 2 count-in clicks, then 4 slow beats

func _end_calibrate() -> void:
	player.stop()
	var b := ShowT.beat_len("doom")
	var errs: Array = []
	for t in calib:
		var k := roundi(t / b)
		if k >= 0 and k <= 5:
			errs.append(t - k * b)
	errs.sort()
	var lat := 0.0
	if errs.size() >= 3:
		lat = clampf(errs[errs.size() / 2], -0.25, 0.4)
	m.save["latency"] = lat
	m._write_save()
	m._toast("Timing set: %+d ms. %s" % [roundi(lat * 1000), "Tap along again any time." if errs.size() >= 3 else "Too few taps heard; kept 0 ms."])
	state = "lineup"
	btn_row.visible = true

# ------------------------------------------------------------------ frame

func _process(dt: float) -> void:
	st += dt
	shake = maxf(0.0, shake - dt * 30.0)
	flash = maxf(0.0, flash - dt * 2.0)
	bang = maxf(0.0, bang - dt * 3.0)
	for w in words:
		w[1] += dt
	words = words.filter(func(w): return w[1] < 0.9)
	var keep: Array = []
	for p in fx:
		p.life -= dt
		p.pos += p.vel * dt
		p.vel.y += 300.0 * dt
		if p.life > 0:
			keep.append(p)
	fx = keep
	_juice_frame(dt)
	match state:
		"intro":
			if st > (1.0 if auto else 2.2):
				_enter("call")
		"call":
			var ty := ShowT.song_type(sh.theirs[verse])
			_beat_bang(ty)
			if now() > ShowT.phrase_len(ty) + 0.35:
				_enter("response")
		"response":
			var ty := ShowT.song_type(sh.mine[verse])
			_beat_bang(ty)
			if sh.assist:
				var notes := ShowT.note_times(ty)
				if auto_next < notes.size() and now() >= notes[auto_next][0]:
					_hit_sound(ty)
					_word_pop()
					juice.press_pop(1, Vector2(392, 388), Vector2(HIT_X, LANE_Y), _tint(sh.mine[verse]))
					auto_next += 1
					bang = 1.0
			if now() > ShowT.phrase_len(ty) + 0.35:
				_enter("result")
		"result":
			if auto and st > 2.2:
				_next_after_result()
		"verdict":
			if auto and st > 2.5:
				_finish()
		"calibrate":
			if st > 6.8:
				_end_calibrate()
	queue_redraw()

## Looks only: steps the particles, aims the spotlights, sends the rival's sound waves on each
## note of the call and starts the verdict show once.
func _juice_frame(dt: float) -> void:
	juice.calm = m.reduce_motion
	juice.foc_to = 1.0 if state in ["call", "response"] else 0.0
	if state == "call":
		juice.foc_x = 950.0
		var c: Dictionary = sh.theirs[verse]
		var notes: Array = ShowT.note_times(ShowT.song_type(c))
		var k := -1
		for i in notes.size():
			if now() >= notes[i][0]:
				k = i
		if k > call_k:
			call_k = k
			juice.shout_wave(Vector2(888, 388), PI, _tint(c), sh.volume(c))
	elif state == "response":
		juice.foc_x = 330.0
	elif state == "verdict" and not verdict_lit:
		verdict_lit = true
		pit_skip.clear()
		for i in sh.slots():
			if not sh.mine[i].is_empty():
				pit_skip.append(250.0 + i * 390.0)
		var v: String = sh.verdict()
		juice.verdict_start(2 if v == "MASTER CARETAKER" else (1 if v == "CARETAKER" else 0))
	juice.update(dt)

func _beat_bang(ty: String) -> void:
	var b := ShowT.beat_len(ty)
	var ph := fposmod(now(), b) / b
	if ph < 0.08:
		bang = maxf(bang, 0.6)

func _kick(a: float) -> void:
	if not m.reduce_motion:
		shake = maxf(shake, a)

func _flash(a: float) -> void:
	if not m.reduce_motion:
		flash = a

func _burst(at: Vector2, n: int, col: Color, smoke := false) -> void:
	for i in n:
		var ang: float = randf() * TAU
		var sp := randf_range(60, 280) * (0.4 if smoke else 1.0)
		fx.append({"pos": at, "vel": Vector2.from_angle(ang) * sp + (Vector2(0, -80) if smoke else Vector2.ZERO), "life": randf_range(0.4, 1.0), "col": col, "size": randf_range(2, 6) * (2.5 if smoke else 1.0)})

# ------------------------------------------------------------------ drawing

func _draw() -> void:
	var off := Vector2(randf_range(-shake, shake), randf_range(-shake, shake)) if shake > 0 else Vector2.ZERO
	draw_set_transform(off)
	shake_off = off
	_draw_stage()
	match state:
		"lineup", "calibrate":
			_draw_lineup()
		"verdict":
			_draw_verdict()
		_:
			_draw_verse()
	if state in ["intro", "call", "response", "result", "verdict"]:
		# the front row along the bottom edge; everything it could reach is below the lane and the text
		juice.draw_pit(self, m.t_total, bang, Vector2.ZERO, pit_skip)
	for p in fx:
		draw_circle(p.pos, p.size, Color(p.col, clampf(p.life * 1.5, 0, 1)))
	draw_set_transform(Vector2.ZERO)
	if flash > 0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 0.85, 0.7, flash * 0.6))
	if state == "calibrate":
		_draw_calibrate()

func _text(pos: Vector2, s: String, font: Font, fs: int, col: Color, center := false, w := -1.0) -> void:
	var x: float = pos.x
	if center:
		x -= font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 2.0
	draw_string(font, Vector2(x, pos.y), s, HORIZONTAL_ALIGNMENT_LEFT, w, fs, col)

func _draw_stage() -> void:
	# dusk stage: lavender to black, spotlights, the fence as a riser, a crowd of Skulled Ones
	var bands := 20
	for i in bands:
		var t := float(i) / bands
		draw_rect(Rect2(0, size.y * t, size.x, size.y / bands + 1), Color("#3a2347").lerp(Color("#0f0814"), t))
	for k in 3:
		var x: float = 240.0 + k * 400.0 + sin(m.t_total * 0.7 + k) * 60.0
		draw_colored_polygon(PackedVector2Array([Vector2(x - 20, 0), Vector2(x + 20, 0), Vector2(x + 170, 560), Vector2(x - 170, 560)]), Color(LILAC, 0.07))
	juice.draw_spots(self, m.t_total, Vector2.ZERO)
	# painted ground under the singers (v0.8)
	var soil = m._tile("soil") if m.spr.get("tiles", {}).has("tiles") else null
	if soil != null:
		for i in 16:
			draw_texture_rect(soil, Rect2(i * 82, 520, 82, 82), false, Color(0.62, 0.52, 0.66))
			draw_texture_rect(m._tile("soil_deep"), Rect2(i * 82, 602, 82, 82), false, Color(0.45, 0.38, 0.5))
			draw_texture_rect(m._tile("soil_deep"), Rect2(i * 82, 684, 82, 82), false, Color(0.35, 0.3, 0.4))
		draw_rect(Rect2(0, 516, size.x, 6), Color("#160b1d"))
	if not state in ["lineup", "calibrate"]:
		juice.draw_pools(self, m.t_total, shake_off)
	# crowd: horned skull silhouettes, headbanging on beats
	for i in 26:
		var x: float = 20.0 + i * 49.0
		var y: float = 176.0 + (i % 3) * 8.0 + bang * (6.0 if (i % 2 == 0) else 3.0)
		var col := Color("#160b1d")
		draw_circle(Vector2(x, y), 15, col)
		draw_rect(Rect2(x - 18, y + 8, 36, 30), col)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 10, y - 8), Vector2(x - 24, y - 26), Vector2(x - 6, y - 14)]), col)
		draw_colored_polygon(PackedVector2Array([Vector2(x + 10, y - 8), Vector2(x + 24, y - 26), Vector2(x + 6, y - 14)]), col)
		draw_circle(Vector2(x - 5, y), 2.2, Color(EMBER, 0.6))
		draw_circle(Vector2(x + 5, y), 2.2, Color(EMBER, 0.6))
	# the fence, lowered into a riser
	draw_rect(Rect2(0, 214, size.x, 10), Color("#2b1d33"))
	for i in 40:
		var x: float = i * 33.0
		draw_colored_polygon(PackedVector2Array([Vector2(x, 216), Vector2(x + 6, 200), Vector2(x + 12, 216)]), Color("#2b1d33"))
	# pennants from the Merch Stand hang on your half of the fence
	var pens: Array = m.pennants() if not state in ["lineup", "calibrate"] else []
	for i in mini(pens.size(), 11):
		var px := 24.0 + i * 56.0
		if merch_t == null:
			merch_t = load("res://scripts/merch.gd")
		var pc: Color = merch_t.pennant_color(pens[i].rarity)
		var sw := sin(m.t_total * 1.7 + i) * 3.0
		draw_colored_polygon(PackedVector2Array([Vector2(px, 222), Vector2(px + 34, 222), Vector2(px + 17 + sw, 254)]), pc)
		draw_polyline(PackedVector2Array([Vector2(px, 222), Vector2(px + 17 + sw, 254), Vector2(px + 34, 222)]), INK, 2.0)
		draw_circle(Vector2(px + 17 + sw * 0.5, 232), 3, INK)
	# header
	_text(Vector2(28, 62), "THE SHOUT-OFF", m.metal, 52, Color("#f1d6ff"))
	var rv: Dictionary = ShowT.RIVALS[sh.rival_id]
	_text(Vector2(34, 96), "vs %s · judged by the Gods of Death" % rv.name, m.rocker, 20, EMBER)
	if state != "lineup" and state != "calibrate" and sh.slots() > 0:
		var tally := "Verses %d - %d" % [sh.wins(), sh.losses()]
		_text(Vector2(1250 - m.metal.get_string_size(tally, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x, 62), tally, m.metal, 40, BONE)

func _plant(at: Vector2, c: Dictionary, sc: float, flip := false, rage := 0.0) -> void:
	if c.is_empty():
		return
	var keep_cv = m.cv
	m.cv = self
	var keep_rage: float = m.rage
	m.rage = rage
	m.sprite_anim = "lunge" if rage >= 1.0 else ""
	m.skin_off = flip  # the Neighbour's side never wears your skins
	draw_set_transform(at, 0.0, Vector2(-1.0 if flip else 1.0, 1.0))
	m._draw_plant(Vector2.ZERO, c, sc, sin(m.t_total * 2.1 + at.x) * 0.09)
	draw_set_transform(Vector2.ZERO)
	m.skin_off = false
	m.rage = keep_rage
	m.sprite_anim = ""
	m.cv = keep_cv

func _sigil(at: Vector2, c: Dictionary) -> void:
	var ty := ShowT.song_type(c)
	var tc: Color = D.TYPES[ty].tint
	draw_circle(at, 13, tc)
	draw_arc(at, 13, 0, TAU, 20, INK, 2.0)
	_text(at + Vector2(0, 7), D.TYPES[ty].sigil, m.metal, 18, INK, true)

func _card(x: float, y: float, c: Dictionary, rival: bool, hl: bool) -> void:
	var r := Rect2(Vector2(x - 140, y), Vector2(280, 170))
	draw_rect(r, Color(1, 1, 1, 0.06 if not hl else 0.16))
	draw_rect(r, Color(BLOOD if hl else LILAC, 0.9 if hl else 0.35), false, 2.0)
	if c.is_empty():
		_text(Vector2(x, y + 100), "empty: forfeits", m.body, 14, Color(BONE, 0.6), true)
		return
	_plant(Vector2(x - 66, y + 160), c, 1.1, rival, 0.4 if hl else 0.0)
	var ty := ShowT.song_type(c)
	_sigil(Vector2(x - 118, y + 20), c)
	_text(Vector2(x - 10, y + 26), GardenT.form_name(c), m.rocker, 13, BONE, false, 145)
	_text(Vector2(x - 10, y + 46), "%s · %s" % [D.TYPES[ty].name, ShowT.SONGS[ty].style], m.body, 12, Color(BONE, 0.75))
	_text(Vector2(x - 10, y + 84), "VOLUME %d" % sh.volume(c), m.metal, 26, EMBER)
	var parts := "power %d · rarity %d" % [sh.g.power(c) - c.get("fury", 0), ShowT.rarity(c)]
	if c.get("voice", 0) != 0:
		parts += " · %s %+d" % [ShowT.RIVALS[sh.rival_id].bonus, c.voice]
	_text(Vector2(x - 10, y + 104), parts, m.body, 11, Color(BONE, 0.7), false, 150)
	if not rival:
		_text(Vector2(x - 10, y + 126), "%d still nights: %s window" % [c.get("calm", 0), ShowT.window_name(c)], m.body, 11, MINT, false, 150)
		_text(Vector2(x - 10, y + 144), "scars %d" % c.scars, m.body, 11, Color(BONE, 0.7))

func _draw_lineup() -> void:
	if sh.slots() == 0:
		return
	_text(Vector2(640, 140), ShowT.stage_line(sh.rival_id, sh.g.seed_code), m.body, 15, Color(BONE, 0.95), true)
	for i in sh.slots():
		var x: float = _slot_x(i)
		_card(x, 214, sh.theirs[i], true, false)
		_card(x, 420, sh.mine[i], false, sel == i or hover_slot == i)
		# the pairing's preview: everything but your timing
		var pv: Dictionary = sh.preview(sh.mine[i], sh.theirs[i])
		var good: bool = pv.me > pv.them or (pv.me == pv.them and not sh.mine[i].is_empty() and sh.mine[i].scars > sh.theirs[i].scars)
		var close: bool = absi(pv.me - pv.them) <= 1
		var col := MINT if good else (EMBER if close else BLOOD)
		var s := "VERSE %d   %d vs %d" % [i + 1, pv.me, pv.them]
		_text(Vector2(x, 410), s, m.metal, 20, col, true)
		if pv.edge != 0:
			_text(Vector2(x + 100, 410), "%+d type" % pv.edge, m.body, 12, col)
	if sh.bench.size() > 0:
		_text(Vector2(30, 640), "Bench", m.metal, 20, Color(BONE, 0.7))
		for i in sh.bench.size():
			var bx: float = 210.0 + i * 96.0
			if i == sel_bench or i == hover_bench:
				draw_rect(Rect2(Vector2(bx - 40, 612), Vector2(80, 96)), Color(BLOOD, 0.3))
			_plant(Vector2(bx, 700), sh.bench[i], 0.55)
			_text(Vector2(bx, 624), str(sh.volume(sh.bench[i])), m.metal, 16, EMBER, true)
	var tip := "Click two of your plants to swap them, or a bench plant then a slot. Timing adds -1 to +2 to your side."
	_text(Vector2(640, 714), tip, m.body, 12, Color(BONE, 0.6), true)

func _draw_verse() -> void:
	var a: Dictionary = sh.mine[verse]
	var b: Dictionary = sh.theirs[verse]
	var singing_me := state == "response"
	var singing_them := state == "call"
	var lunge_me := 20.0 * bang if singing_me else 0.0
	var lunge_them := 20.0 * bang if singing_them else 0.0
	_plant(Vector2(330 + lunge_me, 520), a, 2.1, false, 1.0 if singing_me else 0.3)
	_plant(Vector2(950 - lunge_them, 520), b, 2.1, true, 1.0 if singing_them else 0.3)
	juice.draw(self, 0)   # sound waves and particles: under the name plates, the lane, the words and the result card
	# Gods' Favourite (Wardrobe legend skin): the crowd chants its name while it sings. Looks only.
	if singing_me and m.skin_for(a) == "skin_halo":
		var w0 := GardenT.form_name(a).get_slice(" ", 0).to_upper()
		var chant := "%s! %s! %s!" % [w0, w0, w0]
		var wob := 0.0 if m.reduce_motion else sin(m.t_total * 8.0) * 3.0
		_text(Vector2(640, 138 + wob), chant, m.metal, 30, Color("#efe3d3", 0.9), true)
	for side in [[330.0, a], [950.0, b]]:
		var nm := GardenT.form_name(side[1])
		var nw: float = m.rocker.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		draw_rect(Rect2(side[0] - nw / 2 - 40, 266, nw + 56, 30), Color(INK, 0.78))
		_sigil(Vector2(side[0] - nw / 2 - 20, 281), side[1])
		_text(Vector2(side[0] + 8, 289), nm, m.rocker, 20, BONE, true)
	# the lane
	var ty_me := ShowT.song_type(a)
	var ty_them := ShowT.song_type(b)
	if state in ["call", "response", "intro"]:
		var ty: String = ty_them if state != "response" else ty_me
		var t: float = now() if state != "intro" else -1.5
		var win: float = ShowT.window(a) if state == "response" else 0.1
		var tc: Color = D.TYPES[ty].tint
		draw_rect(Rect2(40, LANE_Y - 26, 1200, 52), Color(0, 0, 0, 0.45))
		draw_rect(Rect2(HIT_X - win * SPEED, LANE_Y - 26, win * 2 * SPEED, 52), Color(MINT, 0.18))
		draw_line(Vector2(HIT_X, LANE_Y - 30), Vector2(HIT_X, LANE_Y + 30), BONE, 3.0)
		var notes := ShowT.note_times(ty)
		for i in notes.size():
			var n: Array = notes[i]
			var x0: float = HIT_X + (n[0] - t) * SPEED
			var x1: float = HIT_X + (n[1] - t) * SPEED
			if x1 < 20 or x0 > 1260:
				continue
			if n[1] > n[0]:
				draw_rect(Rect2(x0, LANE_Y - 9, x1 - x0, 18), Color(tc, 0.75))
			draw_circle(Vector2(x0, LANE_Y), 15, tc)
			draw_arc(Vector2(x0, LANE_Y), 15, 0, TAU, 18, INK, 2.0)
		# count-in beats
		for k in ShowT.SONGS[ty].count:
			var x: float = HIT_X + (k * ShowT.beat_len(ty) - t) * SPEED
			if x > 20 and x < 1260:
				draw_line(Vector2(x, LANE_Y - 16), Vector2(x, LANE_Y + 16), Color(BONE, 0.4), 2.0)
		var who := "%s's plant calls" % ShowT.RIVALS[sh.rival_id].name.split(" ")[0] if state != "response" else ("Your plant answers%s" % (" on its own (Let them sing)" if sh.assist else ": Space or click on each note, hold the long ones"))
		_text(Vector2(40, LANE_Y - 36), who, m.body, 14, BONE)
		_text(Vector2(1240 - 260, LANE_Y - 36), "%s · %s" % [D.TYPES[ty].name, ShowT.SONGS[ty].style], m.body, 14, tc)
		if state == "response" and not sh.assist:
			for pr in presses:
				var px: float = HIT_X + (pr[0] - t) * SPEED
				if px > 20:
					draw_line(Vector2(px, LANE_Y + 20), Vector2(px, LANE_Y + 34), EMBER, 3.0)
		juice.draw(self, 1)   # press rings, sized to stay inside the lane strip
	# shouted words over the singer
	var sx := 540.0 if state == "response" else 740.0   # words fly toward the rival, clear of faces and names
	if state == "call":
		var line := ShowT.shout(ty_them, sh.g.seed_code + verse * 5 + 1)
		var w: PackedStringArray = line.replace("...", " ").split(" ", false)
		var notes2 := ShowT.note_times(ty_them)
		var k := -1
		for i in notes2.size():
			if now() >= notes2[i][0]:
				k = i
		if k >= 0:
			var age: float = now() - notes2[k][0]
			_text(Vector2(sx, 420 - age * 40), w[k % w.size()], m.metal, int(46 + (1.0 - minf(age, 1.0)) * 14), Color(EMBER, clampf(1.2 - age, 0, 1)), true)
	for wd in words:
		_text(Vector2(sx, 420 - wd[1] * 40), wd[0], m.metal, int(46 + (1.0 - minf(wd[1], 1.0)) * 14), Color(EMBER, clampf(1.2 - wd[1], 0, 1)), true)
	if state == "intro":
		_text(Vector2(640, 360), "VERSE %d" % (verse + 1), m.metal, 64, BONE, true)
		_text(Vector2(640, 400), "Watch the call. Then answer it in your own type's song.", m.body, 16, Color(BONE, 0.8), true)
		if verse > 0:
			var tl := ShowT.stage_line(sh.rival_id + "_taunt", sh.g.seed_code + verse)
			_text(Vector2(640, 436), "%s: %s" % [ShowT.RIVALS[sh.rival_id].name.split(" ")[0], tl], m.rocker, 17, EMBER, true)
	if state == "result":
		_draw_result(a, b)

func _draw_result(a: Dictionary, b: Dictionary) -> void:
	draw_rect(Rect2(250, 300, 780, 330), Color(0.06, 0.03, 0.08, 0.88))
	draw_rect(Rect2(250, 300, 780, 330), Color(LILAC, 0.6), false, 2.0)
	var gname: String = ShowT.GRADES[last.grade]
	var head := "YOUR VERSE" if last.win else "HOARSE"
	_text(Vector2(640, 360), head, m.metal, 56, MINT if last.win else BLOOD, true)
	if last.super_heavy:
		_text(Vector2(640, 400), "SUPER HEAVY", m.metal, 34, EMBER, true)
	var me_parts := "power %d + rarity %d%s + timing %+d (%s%s)" % [sh.g.power(a) - a.get("fury", 0), ShowT.rarity(a), (" %+d type" % last.edge) if last.edge != 0 else "", last.grade, gname, ", Let them sing" if sh.assist else ""]
	_text(Vector2(640, 440), "You  %d   vs   %d  them" % [last.me, last.them], m.metal, 30, BONE, true)
	_text(Vector2(640, 464), me_parts, m.body, 13, Color(BONE, 0.8), true)
	if not sh.assist and graded.has("notes") and graded.notes > 0:
		_text(Vector2(640, 484), "%d of %d notes hit, %d perfect%s" % [graded.hits, graded.notes, graded.perfect, (", %d stray" % graded.stray) if graded.stray > 0 else ""], m.body, 13, Color(BONE, 0.7), true)
	var key := "super_heavy" if last.super_heavy else ("hoarse" if not last.win else "verse_won")
	if last.get("forfeit", false):
		key = "forfeit"
	if key != "":
		_text(Vector2(640, 512), ShowT.stage_line(key, sh.g.seed_code + verse), m.body, 13, Color(BONE, 0.85), true)
	var jid: String = JUDGES[verse % 3]
	var jn: String = L.SPEAKERS[jid].name
	_text(Vector2(640, 556), "%s: \"%s\"" % [jn, ShowT.judge_line(jid, last.margin, sh.g.seed_code / 3 + verse)], m.rocker, 17, LILAC, true)
	_text(Vector2(640, 610), "Click or Space to go on", m.body, 12, Color(BONE, 0.5), true)

func _draw_verdict() -> void:
	var v: String = sh.verdict()
	var col := EMBER if v == "MASTER CARETAKER" else (BONE if v == "CARETAKER" else MINT)
	juice.draw(self, 0)   # the verdict show sits under every line of text
	draw_set_transform(shake_off)
	if sh.slots() == 0:
		_text(Vector2(640, 300), "You brought nothing. Respect.", m.rocker, 30, BONE, true)
	else:
		_text(Vector2(640, 290), "Shout-Off %s %d - %d" % ["won" if sh.won() else "lost", sh.wins(), sh.losses()], m.rocker, 30, BONE, true)
	# v0.8: your singers take a bow on the stage floor, and a win rains pastel petals
	for i in sh.slots():
		var c: Dictionary = sh.mine[i]
		if not c.is_empty():
			var won_v: bool = i < sh.verses.size() and sh.verses[i].get("win", false)
			_plant(Vector2(250 + i * 390, 690), c, 1.25, false, 1.0 if won_v else 0.0)
	if sh.won():
		var cols := [MINT, LILAC, Color("#ffb38a"), Color("#f1d6ff")]
		for i in 46:
			var t: float = 0.0 if m.reduce_motion else m.t_total
			var x := fmod(i * 97.3 + t * (14.0 + (i % 3) * 9.0), 1280.0)
			var y := fmod(i * 53.1 + t * (55.0 + (i % 5) * 14.0), 720.0)
			var rot := t * (1.0 + i % 4) + i
			var q := Vector2.from_angle(rot) * 6.0
			var q2 := q.orthogonal() * 0.5
			draw_colored_polygon(PackedVector2Array([Vector2(x, y) + q, Vector2(x, y) + q2, Vector2(x, y) - q, Vector2(x, y) - q2]), Color(cols[i % 4], 0.85))
	var fs := 84 if v != "MASTER CARETAKER" else int(84 + sin(m.t_total * 6.0) * 4)
	if v == "MASTER CARETAKER":
		for i in 18:
			var ang: float = float(i) / 18 * TAU + m.t_total
			var p: Vector2 = Vector2(640, 380) + Vector2.from_angle(ang) * Vector2(420, 90)
			draw_colored_polygon(PackedVector2Array([p + Vector2(-7, 0), p + Vector2(0, -30), p + Vector2(7, 0)]), Color(EMBER, 0.8))
	_text(Vector2(640, 410), v, m.metal, fs, col, true)
	var key: String = {"MASTER CARETAKER": "verdict_master", "CARETAKER": "verdict_caretaker", "GREENHORN": "verdict_greenhorn"}[v]
	_text(Vector2(640, 470), ShowT.stage_line(key, sh.g.seed_code), m.body, 15, Color(BONE, 0.9), true)
	_text(Vector2(640, 500), "Commission %s · Shout-Off %s" % ["met" if sh.g.won else "failed", "won" if sh.won() else "lost"], m.body, 14, Color(BONE, 0.7), true)
	_text(Vector2(640, 560), "Click or Space for the year's end", m.body, 12, Color(BONE, 0.5), true)

func _draw_calibrate() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.03, 0.08, 0.85))
	_text(Vector2(640, 300), "Tap Space on every beat you hear", m.metal, 40, BONE, true)
	_text(Vector2(640, 340), "Two clicks, then four slow drums. Taps heard: %d" % calib.size(), m.body, 16, Color(BONE, 0.8), true)
	var b := ShowT.beat_len("doom")
	var k := int(now() / b)
	for i in 6:
		draw_circle(Vector2(490 + i * 60, 400), 16, EMBER if i == k else Color(BONE, 0.3))
