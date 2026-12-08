extends Control
## The Quiet Plot screen (v0.11). Rules in quiet_rules.gd. Portrait on phones, landscape on PC.
## Slow by design: plants sway, grow a stage with a soft ring, sing now and then on their own.
## Every tool is free and every action can be undone by hand. Nothing here can be lost.

const D := preload("res://scripts/data.gd")
const QR := preload("res://scripts/quiet/quiet_rules.gd")
const PL := preload("res://scripts/plant_lines.gd")
const SL := preload("res://scripts/shout_lines.gd")

const INK := Color("#1d1024")
const BONE := Color("#efe3d3")
const EMBER := Color("#ff9a3c")
const MINT := Color("#bfe3c8")
const LILAC := Color("#c9a6dc")
const SPECTRE := Color("#f1d6ff")
const VELVET := Color("#2b1d33")
const TILE_FILE := {"soil": "soil.png", "gravel": "scorched.png", "moss": "soil_moss.png", "fog": "frost.png", "stage": "path.png", "pond": "soil_wet.png"}
const TILE_TINT := {"soil": Color(1, 1, 1), "gravel": Color(1, 0.86, 0.78), "moss": Color(0.9, 1, 0.9), "fog": Color(0.82, 0.86, 0.95), "stage": Color(0.82, 0.72, 1.0), "pond": Color(0.8, 0.85, 1.0)}
const TOOLS := [["look", "Look"], ["sow", "Sow"], ["water", "Water"], ["pond", "Pond"], ["dig", "Lift"]]

var m
var R: QR
var tool := "look"
var seed := "daisy"
var sel := Vector2i(-1, -1)
var dig_armed := Vector2i(-1, -1)
var panel := ""                 # "", requests, extend, away, help
var away_lines: Array = []
var song := {}                  # the song being sung right now
var song_t := 0.0
var next_song := 12.0
var notes: Array = []           # [pos, vel, t, col, double]
var rings: Array = []           # [cell, t, col]
var toast := ""
var toast_t := 0.0
var save_t := 0.0
var btns: Array = []            # [Rect2, action, arg], rebuilt each draw
var PT := false
var CELL := 96.0
var ORG := Vector2.ZERO
var player: AudioStreamPlayer
var cer := {}                   # the flower-band merge ceremony playing now: {key, cells, t, done}
var cer_q: Array = []
var book_page := 0
var book_filter := 2            # 2, 3 or 4 flowers
const CER_SLIDE := 1.4
const CER_FLASH := 2.0

func setup(main) -> void:
	m = main
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	visible = false
	player = AudioStreamPlayer.new()
	player.volume_db = -8.0
	add_child(player)

func open() -> void:
	R = QR.new()
	var d: Dictionary = m.save.get("quiet", {})
	var fresh := d.is_empty()
	if not fresh:
		R.from_dict(d)
	if fresh:
		R.add_request()
		R.add_request()
	var unl: Array = _seeds_plain()
	if not seed in unl and not unl.is_empty():
		seed = unl[0]
	# time away: plants kept growing; nothing was lost
	away_lines.clear()
	var last := float(d.get("last", 0.0))
	var now := Time.get_unix_time_from_system()
	if last > 0.0 and now - last > 60.0:
		R.events.clear()
		R.tick(now - last, false)
		_summarise_away(now - last)
	R.events.clear()
	panel = "away" if not away_lines.is_empty() else ("help" if fresh else "")
	tool = "look"
	sel = Vector2i(-1, -1)
	song = {}
	next_song = 10.0
	visible = true
	_save()
	queue_redraw()

func close() -> void:
	_save()
	visible = false
	player.stop()
	m._show_title()

func _save() -> void:
	if R == null:
		return
	var d := R.to_dict()
	d["last"] = Time.get_unix_time_from_system()
	m.save["quiet"] = d
	m._write_save()

static func _dur(sec: float) -> String:
	if sec >= 86400.0:
		return "%d %s" % [int(sec / 86400.0), "day" if sec < 172800.0 else "days"]
	if sec >= 3600.0:
		return "%d h" % int(sec / 3600.0)
	return "%d min" % int(sec / 60.0)

func _summarise_away(sec: float) -> void:
	# new flower bands formed while away still get their ceremony, one after another
	for e in R.events:
		if e.kind == "flower_band":
			cer_q.append({"key": e.key, "cells": e.cells, "t": 0.0, "done": false})
	var grew := 0
	var fin := 0
	var wild := 0
	var hyb: Array = []
	for e in R.events:
		match e.kind:
			"grow": grew += 1
			"final": fin += 1
			"wild": wild += 1
			"hybrid": hyb.append(D.seed_label(e.seed))
	var h := int(sec / 3600.0)
	var mins := int(fmod(sec, 3600.0) / 60.0)
	away_lines.append("You were away %s." % ("%d h %d min" % [h, mins] if h > 0 else "%d min" % mins))
	if grew + fin + hyb.size() == 0:
		away_lines.append("The garden grew a little and waited. Nothing was lost.")
	if grew > 0:
		away_lines.append("%d %s grew up." % [grew, "plant" if grew == 1 else "plants"])
	if fin > 0:
		away_lines.append("%d reached a final form%s." % [fin, (", %d of them wild" % wild) if wild > 0 else ""])
	if not hyb.is_empty():
		away_lines.append("Flowers bred seeds: %s." % ", ".join(hyb))
	var ready := 0
	for r in R.requests:
		if r.done:
			ready += 1
	if ready > 0:
		away_lines.append("%d %s over the fence %s ready to collect." % [ready, "request" if ready == 1 else "requests", "is" if ready == 1 else "are"])

## v0.11.1 (Nero 15:38 "I only see a few seeds"): every species is open in the Quiet Plot from the
## start. It used to follow the classic year's unlocks (4 starters), which also hid 3 of the 5 flowers
## the flower bands need. The collection here is the Band Book, not the seed list.
func _seeds_plain() -> Array:
	return D.SPECIES_ORDER.duplicate()

func _seeds() -> Array:
	var out: Array = _seeds_plain().duplicate()
	var ks: Array = R.pouch.keys()
	ks.sort()
	out.append_array(ks)
	return out

# ------------------------------------------------------------------ time

func _process(dt: float) -> void:
	if not visible or R == null:
		return
	PT = m.portrait
	if cer.is_empty() and not cer_q.is_empty() and panel == "":
		cer = cer_q.pop_front()
		song = {}
		m._sfx("riff")
	if not cer.is_empty():
		cer.t += dt
		if cer.done:
			if cer.t > 0.8:
				cer = {}
		queue_redraw()
		return
	R.tick(dt, true)
	_take_events()
	# songs, now and then, on their own
	if song.is_empty() and panel == "":
		next_song -= dt
		if next_song <= 0.0:
			_start_song()
	elif not song.is_empty():
		song_t += dt
		if fmod(song_t, 0.45) < dt:
			for q in song.cells:
				var at: Vector2 = _cell_center(q) + Vector2(randf_range(-20, 20), -CELL * 0.5)
				notes.append([at, Vector2(randf_range(-18, 18), randf_range(-60, -40)), 0.0, D.TYPES[song.type].tint.lightened(0.3), randf() < 0.4])
		if song_t >= 5.0:
			_end_song()
	for n in notes:
		n[0] += n[1] * dt
		n[2] += dt
	notes = notes.filter(func(n): return n[2] < 2.6)
	for r in rings:
		r[1] += dt
	rings = rings.filter(func(r): return r[1] < 2.4)
	toast_t = maxf(0.0, toast_t - dt)
	save_t += dt
	if save_t > 20.0:
		save_t = 0.0
		_save()
	queue_redraw()

func _take_events() -> void:
	for e in R.events:
		match e.kind:
			"grow", "final":
				var c := R.plant(e.at)
				if c.is_empty():
					continue
				rings.append([e.at, 0.0, EMBER if e.kind == "final" else MINT])
				if e.first:
					_toast("New form: %s" % QR.form_name(c))
				m._sfx("chord")
			"wild":
				rings.append([e.at, 0.0, Color("#9ec9ff")])
				_toast("The storm got into it. A wild form!")
			"look":
				_toast("The %s left its mark: a %s look." % [QR.WEATHER_NAME[R.weather], "frosted" if e.look == "frost" else "blood-red"])
			"hybrid":
				rings.append([e.at, 0.0, LILAC])
				_toast("A flower bred a seed: %s. It's in your pouch." % D.seed_label(e.seed))
			"weather":
				_toast("The weather turns: %s." % QR.WEATHER_NAME[e.weather])
			"request_done":
				_toast("A request over the fence is met. Collect it when you like.")
			"request":
				pass
			"flower_band":
				cer_q.append({"key": e.key, "cells": e.cells, "t": 0.0, "done": false})
			"achievement":
				_toast("Achievement: %s. A Band Book hint opens." % e.name)
	R.events.clear()

func _start_song() -> void:
	song = R.pick_song()
	next_song = randf_range(22.0, 48.0)
	if song.is_empty():
		return
	song_t = 0.0
	var lines: Array = SL.SHOUTS.get(song.type, ["..."])
	song["line"] = lines[randi() % lines.size()]
	var path := "res://assets/audio/call_%s.wav" % song.type
	if ResourceLoader.exists(path) and not m.save.get("mute", false):
		player.stream = load(path)
		player.play()

func _end_song() -> void:
	var pay: int = song.pay
	R.heard(song)
	if m.gacha != null and pay > 0:
		m.gacha.add_resource("mulch", pay)
	_toast("+%d Mulch: %s%s" % [pay, "the %s band played" % D.TYPES[song.type].name if song.kind == "band" else "a solo", " on the Epic stage" if song.get("stage", false) else ""])
	song = {}
	_take_events()

func _toast(s: String) -> void:
	toast = s
	toast_t = clampf(2.0 + s.length() / 28.0, 3.0, 7.0)

# ------------------------------------------------------------------ layout

func _plot_area() -> Rect2:
	return Rect2(24, 132, 672, 700) if PT else Rect2(24, 84, 780, 616)

func _lay() -> void:
	var nxt: Vector2i = QR.SIZES[mini(R.tier + 1, QR.SIZES.size() - 1)]
	var a := _plot_area()
	CELL = floorf(minf(minf(a.size.x / nxt.x, a.size.y / nxt.y), 128.0))
	ORG = a.position + (a.size - Vector2(nxt) * CELL) / 2.0

func _cell_rect(q: Vector2i) -> Rect2:
	return Rect2(ORG + Vector2(q) * CELL, Vector2(CELL, CELL))

func _cell_center(q: Vector2i) -> Vector2:
	return ORG + (Vector2(q) + Vector2(0.5, 0.5)) * CELL

func _cell_at(pos: Vector2) -> Vector2i:
	var q := Vector2i(floor((pos - ORG) / CELL))
	return q if R.inside(q) else Vector2i(-1, -1)

func _info_rect() -> Rect2:
	return Rect2(24, 846, 672, H() - 190 - 846) if PT else Rect2(824, 84, 432, 330)

func _tool_rect(i: int) -> Rect2:
	if PT:
		var w := (672.0 - 4 * 8) / 5.0
		return Rect2(24 + i * (w + 8), H() - 176, w, 76)
	var lw := (432.0 - 4 * 6) / 5.0
	return Rect2(824 + i * (lw + 6), 428, lw, 64)

func _row2_rect(i: int) -> Rect2:
	if PT:
		var w := (672.0 - 4 * 8) / 5.0
		return Rect2(24 + i * (w + 8), H() - 90, w, 70)
	var lw := (432.0 - 4 * 6) / 5.0
	return Rect2(824 + i * (lw + 6), 504, lw, 56)

func H() -> float:
	return size.y

# ------------------------------------------------------------------ input

func _gui_input(e: InputEvent) -> void:
	if R == null:
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and not cer.is_empty():
		if not cer.done and cer.t > CER_FLASH + 1.2:
			cer.done = true
			cer.t = 0.0
		accept_event()
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		for i in range(btns.size() - 1, -1, -1):
			var b: Array = btns[i]
			if b[0].has_point(e.position):
				_act(b[1], b[2])
				accept_event()
				return
		if panel != "":
			panel = ""
			return
		var q := _cell_at(e.position)
		if q.x >= 0:
			_tap(q)
		accept_event()

func _unhandled_key_input(e: InputEvent) -> void:
	if not visible or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	get_viewport().set_input_as_handled()
	match e.keycode:
		KEY_ESCAPE:
			if panel != "":
				panel = ""
			else:
				close()
		KEY_1: tool = "look"
		KEY_2: tool = "sow"
		KEY_3: tool = "water"
		KEY_4: tool = "pond"
		KEY_5: tool = "dig"
		KEY_R: panel = "requests"
		KEY_B: panel = "book"
		KEY_A: panel = "achievements"
		KEY_F9: panel = "dev"

func _act(a: String, arg) -> void:
	match a:
		"tool":
			tool = arg
			dig_armed = Vector2i(-1, -1)
			m._sfx("chord")
		"seed":
			seed = arg
			tool = "sow"
		"panel":
			panel = arg if panel != arg else ""
		"close_panel":
			panel = ""
		"dev_skip":
			R.events.clear()
			R.tick(float(arg), false)
			away_lines.clear()
			_summarise_away(float(arg))
			away_lines[0] = "Dev skip: %s passed." % _dur(float(arg))
			R.events.clear()
			panel = "away"
			_save()
		"dev_weather":
			var i := (QR.WEATHERS.find(R.weather) + 1) % QR.WEATHERS.size()
			R.weather = QR.WEATHERS[i]
			R.weather_left = 400.0
			_toast("Dev: weather is %s." % QR.WEATHER_NAME[R.weather])
		"dev_mulch":
			if m.gacha != null:
				m.gacha.add_resource("mulch", 50)
		"dev_song":
			next_song = 0.0
			panel = ""
		"dev_request":
			R.add_request()
			R.events.clear()
		"dev_reset":
			m.save.erase("quiet")
			open()
		"book_page":
			book_page = maxi(0, book_page + int(arg))
		"book_size":
			book_filter = int(arg)
			book_page = 0
		"collect":
			var pay := R.collect(arg)
			if pay > 0 and m.gacha != null:
				m.gacha.add_resource("mulch", pay)
				m._sfx("riff")
				_toast("+%d Mulch from over the fence. Mulch now %d." % [pay, m._mulch()])
			_save()
		"toss":
			R.toss(arg)
			_save()
		"extend":
			var c := R.extend(m._mulch())
			if c >= 0:
				m.gacha.add_resource("mulch", -c)
				m._sfx("slam")
				_toast("The fence moves out. The plot is %dx%d now, and one more pond is allowed." % [R.size().x, R.size().y])
				panel = ""
				_save()
		"back":
			close()
		"merch":
			_save()
			m._show_merch()

func _tap(q: Vector2i) -> void:
	sel = q
	match tool:
		"sow":
			if R.sow(q, seed):
				rings.append([q, 0.0, MINT])
				m._sfx("chord")
				if "+" in seed and R.pouch.get(seed, 0) <= 0:
					seed = _seeds_plain()[0] if not _seeds_plain().is_empty() else "daisy"
				_save()
			elif not R.plant(q).is_empty():
				_toast("Something already grows there. Lift it first if you want the spot.")
			elif R.at(q).t == "pond":
				_toast("That's a pond. Seeds don't swim.")
		"water":
			if R.water(q):
				rings.append([q, 0.0, Color("#9ec9ff")])
				_toast("Watered: full speed for the next 20 minutes, wherever it stands.")
		"pond":
			match R.toggle_pond(q):
				"dug": _toast("A pond. Everything within one step grows at full speed."); _save()
				"filled": _toast("Pond filled back in."); _save()
				"limit": _toast("The plot holds %d %s at this size. Extend it for one more." % [R.pond_limit(), "pond" if R.pond_limit() == 1 else "ponds"])
				"occupied": _toast("Lift the plant first, then dig the pond there.")
				"last": _toast("Keep at least one pond. Everybody needs a drink.")
		"dig":
			if R.plant(q).is_empty():
				return
			if dig_armed != q:
				dig_armed = q
				_toast("Tap it again to lift it out. A hybrid goes back in your pouch.")
			else:
				R.dig(q)
				dig_armed = Vector2i(-1, -1)
				m._sfx("crack")
				_save()

# ------------------------------------------------------------------ drawing

func _t(pos: Vector2, s: String, font: Font, fs: int, col: Color, center := false) -> void:
	var x := pos.x - (font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 2.0 if center else 0.0)
	draw_string(font, Vector2(x, pos.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _wrap(pos: Vector2, s: String, fs: int, col: Color, w: float, lines := -1, font: Font = null) -> void:
	draw_multiline_string(font if font != null else m.body, pos, s, HORIZONTAL_ALIGNMENT_LEFT, w, fs, lines, col)

func _button(r: Rect2, label: String, action: String, arg = null, on := false, enabled := true, fs := 18) -> void:
	draw_rect(r, Color(EMBER, 0.85) if on else Color(INK, 0.9 if enabled else 0.5))
	draw_rect(r, BONE if on else Color(LILAC, 0.8 if enabled else 0.3), false, 2.0)
	var f: Font = m.rocker
	var s := fs
	while s > 11 and f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x > r.size.x - 12:
		s -= 1
	_t(r.get_center() + Vector2(0, s * 0.36), label, f, s, INK if on else (BONE if enabled else Color(BONE, 0.4)), true)
	if enabled:
		btns.append([r, action, arg])

func _draw() -> void:
	if R == null:
		return
	btns.clear()
	_lay()
	var W := size.x
	# dusk-to-lavender sky, slow
	for i in 24:
		var k := float(i) / 24
		draw_rect(Rect2(0, H() * k, W, H() / 24.0 + 1), Color("#3a2347").lerp(Color("#140b1a"), k))
	_draw_header(W)
	_draw_plot()
	_draw_weather()
	_draw_song()
	for r in rings:
		var u: float = r[1] / 2.4
		draw_arc(_cell_center(r[0]), CELL * (0.3 + u * 0.6), 0, TAU, 40, Color(r[2], 1.0 - u), 3.0)
	_draw_info()
	_draw_tools()
	if panel != "":
		_draw_panel()
	if not cer.is_empty():
		_draw_ceremony()
	if toast_t > 0.0:
		var a := clampf(toast_t, 0.0, 1.0)
		var tr := Rect2(24, (H() - 300) if PT else 640, 672 if PT else 760, 54)
		if not PT:
			tr.position.x = 24
		draw_rect(tr, Color(INK, 0.92 * a))
		draw_rect(tr, Color(MINT, a), false, 2.0)
		_wrap(tr.position + Vector2(14, 22), toast, 15, Color(BONE, a), tr.size.x - 28, 2)

func _draw_header(W: float) -> void:
	draw_rect(Rect2(0, 0, W, 72 if not PT else 118), Color(INK, 0.7))
	_button(Rect2(W - 88, 60 if PT else 8, 72, 30) if PT else Rect2(W - 300, 18, 72, 34), "Dev", "panel", "dev", panel == "dev", true, 14)
	_t(Vector2(24, 50), "THE QUIET PLOT", m.metal, 40, SPECTRE)
	var mx := W - 24.0
	var ms := "Mulch %d" % m._mulch()
	_t(Vector2(mx - m.rocker.get_string_size(ms, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x, 46), ms, m.rocker, 22, MINT)
	var wy := 98.0 if PT else 66.0
	var wx := 24.0 if PT else 420.0
	var wn: String = QR.WEATHER_NAME[R.weather]
	_t(Vector2(wx, wy if PT else 32), "%s · %s" % [wn, QR.WEATHER_HELP[R.weather]], m.body, 14, Color(BONE, 0.8))
	if not PT:
		_t(Vector2(wx, 58), "Nothing here can die. Take your time.", m.body, 13, Color(MINT, 0.7))

func _draw_plot() -> void:
	var tl := R.tiles()
	var nxt: Vector2i = QR.SIZES[mini(R.tier + 1, QR.SIZES.size() - 1)]
	# the next extension, faint, so you can see where the fence will go
	for y in nxt.y:
		for x in nxt.x:
			var q := Vector2i(x, y)
			if not R.inside(q):
				var r := _cell_rect(q)
				draw_rect(r.grow(-2), Color(1, 1, 1, 0.04))
				draw_rect(r.grow(-2), Color(LILAC, 0.18), false, 1.0)
	var sw := sin(m.t_total * 0.6)
	for q in R.squares():
		var r := _cell_rect(q)
		var t: String = tl.get(q, "soil")
		var tex = m._tile_file(TILE_FILE[t])
		if tex != null:
			draw_texture_rect(tex, r, false, TILE_TINT[t])
		else:
			draw_rect(r, Color("#7b4e3b"))
		if t == "pond":
			var c := r.get_center()
			draw_colored_polygon(_oval(c, CELL * 0.4, CELL * 0.3), Color("#4f6fa8"))
			draw_colored_polygon(_oval(c + Vector2(0, -2), CELL * 0.36, CELL * 0.25), Color("#7fa6dd"))
			var ph := fmod(m.t_total * 0.25, 1.0)
			draw_arc(c, CELL * 0.1 + CELL * 0.25 * ph, 0, TAU, 32, Color(1, 1, 1, 0.5 * (1.0 - ph)), 1.5)
		elif t == "fog":
			for i in 3:
				var fx := r.position.x + fmod(m.t_total * 6.0 + i * 37.0, CELL)
				draw_circle(Vector2(fx, r.position.y + CELL * (0.3 + 0.25 * i)), CELL * 0.18, Color(0.9, 0.92, 1.0, 0.18))
		elif t == "stage":
			draw_rect(Rect2(r.position + Vector2(0, CELL - 6), Vector2(CELL, 6)), Color("#7b3fe4", 0.7))
		draw_rect(r, Color(0, 0, 0, 0.18), false, 1.0)
	if sel.x >= 0 and R.inside(sel):
		draw_rect(_cell_rect(sel).grow(-2), EMBER, false, 3.0)
	if dig_armed.x >= 0:
		draw_rect(_cell_rect(dig_armed).grow(-4), Color("#c2243b"), false, 3.0)
	# band links on the borders between members
	for b in R.bands():
		var col: Color = D.TYPES[b.type].tint
		for a in b.cells:
			for d in [Vector2i(1, 0), Vector2i(0, 1)]:
				if (a + d) in b.cells:
					var p0 := _cell_center(a) + Vector2(d) * CELL * 0.5
					draw_circle(p0 + Vector2(0, CELL * 0.3), 5, col)
	# flower bands: one stage under the whole group, the flowers stand closer together on it
	var pull := {}
	for fb in R.flower_bands():
		var cen := Vector2.ZERO
		for q in fb.cells:
			cen += _cell_center(q)
		cen /= fb.cells.size()
		var k := 0.22
		if not cer.is_empty() and cer.key == fb.key:
			if cer.done:
				k = 0.22
			else:
				k = 0.22 * clampf(cer.t / CER_SLIDE, 0.0, 1.0)
		elif R.found_bands.has(fb.key) == false:
			k = 0.0
		var box := _cell_rect(fb.cells[0])
		for q in fb.cells:
			box = box.merge(_cell_rect(q))
		var a := clampf(k / 0.22, 0.0, 1.0)
		var plat := box.grow(-CELL * 0.12)
		draw_rect(Rect2(plat.position + Vector2(0, plat.size.y * 0.55), Vector2(plat.size.x, plat.size.y * 0.45)), Color(INK, 0.55 * a))
		draw_rect(Rect2(plat.position + Vector2(0, plat.size.y - 10), Vector2(plat.size.x, 8)), Color(LILAC, 0.8 * a))
		for i in 3:
			var bx := plat.position.x + plat.size.x * (0.2 + 0.3 * i)
			draw_colored_polygon(PackedVector2Array([Vector2(bx, plat.position.y - 6), Vector2(bx - 26, plat.end.y), Vector2(bx + 26, plat.end.y)]), Color(1, 0.95, 0.8, 0.07 * a))
		for q in fb.cells:
			pull[q] = (cen - _cell_center(q)) * k
		var nm := QR.band_name(fb.key)
		var fs := 13
		var nw: float = m.rocker.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 16
		var br := Rect2(Vector2(cen.x - nw / 2, plat.position.y - 2), Vector2(nw, 20))
		draw_rect(br, Color(INK, 0.85 * a))
		draw_rect(br, Color(EMBER, a), false, 1.5)
		_t(br.position + Vector2(8, 15), nm, m.rocker, fs, Color(SPECTRE, a))
	# plants, back row first, slow sway; singers bob
	for q in R.squares():
		var c := R.plant(q)
		if c.is_empty():
			continue
		var base: Vector2 = _cell_center(q) + Vector2(0, CELL * 0.42) + pull.get(q, Vector2.ZERO)
		var singing: bool = not song.is_empty() and q in song.cells
		if singing:
			base.y -= absf(sin(song_t * 7.0)) * 5.0
		if c.look == "blood":
			draw_circle(base + Vector2(0, -CELL * 0.35), CELL * 0.38, Color("#c2243b", 0.22))
		var keep = m.cv
		m.cv = self
		m.rage = 0.6 if singing else 0.0
		m.sprite_anim = ""
		var sc := CELL / 82.0 * (0.95 + 0.12 * QR.stage(c))
		m._draw_plant(base, c, sc, 0.0 if m.reduce_motion else sw * 0.05 + sin(m.t_total * 0.9 + q.x * 1.7 + q.y) * 0.04)
		m.cv = keep
		m.rage = 0.0
		if c.look == "frost":
			for i in 5:
				var a: Vector2 = base + Vector2(-CELL * 0.3 + i * CELL * 0.15, -CELL * 0.7 + (i % 2) * 10)
				draw_line(a + Vector2(-4, 0), a + Vector2(4, 0), Color(0.85, 0.95, 1.0, 0.9), 2.0)
				draw_line(a + Vector2(0, -4), a + Vector2(0, 4), Color(0.85, 0.95, 1.0, 0.9), 2.0)
		# a thin growth line under it: how far to the next stage
		var nxt_g := QR.ADULT_G if QR.stage(c) == 0 else QR.FINAL_G
		if R.to_next(c) > 0.0:
			var r := _cell_rect(q)
			var u := clampf(c.g / nxt_g, 0.0, 1.0)
			draw_rect(Rect2(r.position + Vector2(8, CELL - 9), Vector2(CELL - 16, 4)), Color(INK, 0.6))
			draw_rect(Rect2(r.position + Vector2(8, CELL - 9), Vector2((CELL - 16) * u, 4)), MINT)

func _draw_weather() -> void:
	var a := Rect2(ORG, Vector2(R.size()) * CELL)
	match R.weather:
		"rain":
			for i in 40:
				var x := a.position.x + fmod(i * 53.0 + m.t_total * 40.0, a.size.x)
				var y := a.position.y + fmod(i * 97.0 + m.t_total * 260.0, a.size.y)
				draw_line(Vector2(x, y), Vector2(x - 4, y + 14), Color(0.75, 0.85, 1.0, 0.45), 1.5)
		"frost":
			for i in 30:
				var x := a.position.x + fmod(i * 71.0 + sin(m.t_total + i) * 12.0, a.size.x)
				var y := a.position.y + fmod(i * 43.0 + m.t_total * 30.0, a.size.y)
				draw_circle(Vector2(x, y), 2.0, Color(1, 1, 1, 0.7))
		"thunder":
			if fmod(m.t_total, 9.0) < 0.12:
				draw_rect(a, Color(1, 1, 0.9, 0.25))
		"blood_moon":
			draw_rect(a, Color(0.6, 0.05, 0.12, 0.12))
			draw_circle(Vector2(size.x - 70, 150 if PT else 110), 26, Color("#c2243b", 0.8))

func _draw_song() -> void:
	for n in notes:
		var u: float = n[2] / 2.6
		_note(n[0], 7.0, Color(n[3], 1.0 - u), n[4])
	if song.is_empty():
		return
	var q: Vector2i = song.cells[0]
	var c := _cell_center(q) + Vector2(0, -CELL * 0.75)
	var s: String = song.line
	var fs := 18
	var w: float = m.metal.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 28
	var r := Rect2(c - Vector2(w / 2, 34), Vector2(w, 34))
	r.position.x = clampf(r.position.x, 8, size.x - w - 8)
	var a := clampf(song_t * 3.0, 0, 1) * clampf((5.0 - song_t) * 2.0, 0, 1)
	draw_rect(r, Color(INK, 0.9 * a))
	draw_rect(r, Color(D.TYPES[song.type].tint, a), false, 2.0)
	_t(r.position + Vector2(14, 24), s, m.metal, fs, Color(SPECTRE, a))

func _note(at: Vector2, sz: float, col: Color, double := false) -> void:
	draw_set_transform(at, -0.35, Vector2(1.0, 0.75))
	draw_circle(Vector2.ZERO, sz, col)
	draw_set_transform(Vector2.ZERO)
	draw_line(at + Vector2(sz * 0.85, 0), at + Vector2(sz * 0.85, -sz * 3.2), col, maxf(1.5, sz * 0.32))
	if double:
		draw_circle(at + Vector2(sz * 2.4, -sz * 0.5), sz * 0.9, col)
		draw_line(at + Vector2(sz * 3.2, -sz * 0.5), at + Vector2(sz * 3.2, -sz * 3.6), col, maxf(1.5, sz * 0.32))
		draw_line(at + Vector2(sz * 0.85, -sz * 3.2), at + Vector2(sz * 3.2, -sz * 3.6), col, maxf(2.0, sz * 0.6))
	else:
		draw_line(at + Vector2(sz * 0.85, -sz * 3.2), at + Vector2(sz * 2.0, -sz * 2.2), col, maxf(1.5, sz * 0.4))

func _draw_info() -> void:
	var r := _info_rect()
	draw_rect(r, Color(INK, 0.86))
	draw_rect(r, Color(LILAC, 0.6), false, 2.0)
	var x := r.position.x + 16
	var y := r.position.y + 30
	var w := r.size.x - 32
	if tool == "sow":
		_t(Vector2(x, y), "Pick a seed, then tap soil. Seeds are free.", m.rocker, 17, SPECTRE)
		var ss := _seeds()
		var cw := 156.0 if PT else 136.0
		var per := int((w + 8) / (cw + 8))
		for i in ss.size():
			var cr := Rect2(x + (i % per) * (cw + 8), y + 14 + (i / per) * 48, cw, 42)
			if cr.end.y > r.end.y - 4:
				break
			var k: String = ss[i]
			var lbl := D.seed_label(k).capitalize() + ((" ×%d" % R.pouch[k]) if R.pouch.has(k) else "")
			_button(cr, lbl, "seed", k, k == seed, true, 15)
		return
	var c := R.plant(sel) if sel.x >= 0 else {}
	if not c.is_empty():
		var ty := R.ptype(c)
		_t(Vector2(x, y), QR.form_name(c), m.rocker, 20, SPECTRE)
		_t(Vector2(x, y + 24), "%s · %s%s" % [D.TYPES[ty].name, D.SPECIES[c.species].genre, " · flower" if QR.is_flower(c) else ""], m.body, 14, D.TYPES[ty].tint.lightened(0.3))
		var rt: Dictionary = R.rate(sel)
		var nx := R.to_next(c)
		var line := "Fully grown. It just lives here now."
		if nx > 0.0:
			var mins := ceili(nx / maxf(0.01, rt.rate))
			line = "%s in about %s." % ["Grows up" if QR.stage(c) == 0 else "Final form", ("%d min" % mins) if mins < 90 else ("%.1f h" % (mins / 60.0))]
		_t(Vector2(x, y + 50), line, m.body, 15, BONE)
		_wrap(Vector2(x, y + 74), "Speed ×%.2f: %s." % [rt.rate, ", ".join(rt.why)], 13, Color(MINT, 0.9), w, 2)
		var extra := ""
		if QR.is_flower(c):
			var pair := R.cross_pair(sel)
			if c.form != "BL":
				extra = "Once it blooms, put two different grown plants beside it to breed a hybrid seed."
			elif pair.is_empty():
				extra = "In bloom. Two different grown plants touching it would breed a hybrid seed."
			else:
				extra = "Breeding %s: %d%%." % [D.cross_name(D.cross_key(pair[0], pair[1])), int(c.pollen / QR.POLLEN_G * 100.0)]
		elif c.look != "":
			extra = "Marked by the %s." % ("frost" if c.look == "frost" else "blood moon")
		var talk: Dictionary = PL.PLANT_TALK.get(c.species, {})
		var pool: Array = talk.get("seedling" if QR.stage(c) == 0 else "adult", [])
		if extra == "" and not pool.is_empty():
			extra = "\"%s\"" % pool[(sel.x * 7 + sel.y * 3) % pool.size()]
		if extra != "":
			_wrap(Vector2(x, y + 122), extra, 14, Color(BONE, 0.85), w, 4)
		return
	if sel.x >= 0 and R.inside(sel):
		var tl: String = R.tiles().get(sel, "soil")
		_t(Vector2(x, y), QR.TILE_NAME[tl], m.rocker, 20, SPECTRE)
		_wrap(Vector2(x, y + 26), QR.TILE_HELP[tl], 15, BONE, w, 4)
		return
	_t(Vector2(x, y), "A garden with no hurry", m.rocker, 20, SPECTRE)
	_wrap(Vector2(x, y + 26), "Plants grow by the minute, even while you're away, and nothing here can die. Touching plants of one type form a band, change the ground under them and sing now and then. Tap anything to look at it.", 15, BONE, w, 5)

func _draw_tools() -> void:
	for i in TOOLS.size():
		_button(_tool_rect(i), TOOLS[i][1], "tool", TOOLS[i][0], tool == TOOLS[i][0], true, 19)
	var ready := 0
	for r in R.requests:
		if r.done:
			ready += 1
	var cost := R.next_cost()
	_button(_row2_rect(0), "Requests %d%s" % [R.requests.size(), " ✓" if ready > 0 else ""], "panel", "requests", panel == "requests", true, 17)
	_button(_row2_rect(1), "Band Book", "panel", "book", panel == "book", true, 17)
	_button(_row2_rect(2), "Extend" if cost >= 0 else "Full size", "panel", "extend", panel == "extend", cost >= 0, 17)
	_button(_row2_rect(3), "Merch", "merch", null, false, true, 17)
	_button(_row2_rect(4), "Back", "back", null, false, true, 17)
	if not PT:
		_draw_requests_side(Rect2(824, 576, 432, 124))

func _draw_requests_side(r: Rect2) -> void:
	draw_rect(r, Color(INK, 0.8))
	draw_rect(r, Color(LILAC, 0.4), false, 1.5)
	_t(r.position + Vector2(12, 24), "Over the fence (R)", m.rocker, 16, SPECTRE)
	var y := r.position.y + 48
	for q in R.requests:
		var s: String = ("✓ " if q.done else "· ") + QR.request_text(q)
		_wrap(Vector2(r.position.x + 12, y), s, 12, MINT if q.done else Color(BONE, 0.8), r.size.x - 24, 1)
		y += 24

func _draw_panel() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.55))
	var pr := Rect2(24, 140, 672, 900) if PT else Rect2(200, 40, 880, 640)
	draw_rect(pr, Color(VELVET, 0.98))
	draw_rect(pr, LILAC, false, 3.0)
	var x := pr.position.x + 24
	var y := pr.position.y + 56
	var w := pr.size.x - 48
	match panel:
		"book":
			_draw_book(pr)
		"dev":
			_t(Vector2(x, y), "DEV TOOLS", m.metal, 34, SPECTRE)
			_wrap(Vector2(x, y + 30), "For testing (Nero 13:24). Skipping time works like being away: plants grow, flowers breed, requests pile up; the weather holds still.", 14, Color(BONE, 0.8), w)
			var skips := [[600, "+10 min"], [3600, "+1 hour"], [6 * 3600, "+6 hours"], [86400, "+1 day"], [7 * 86400, "+1 week"]]
			for i in skips.size():
				_button(Rect2(x + (i % 3) * ((w - 16) / 3 + 8), y + 90 + (i / 3) * 70, (w - 16) / 3, 58), skips[i][1], "dev_skip", skips[i][0], false, true, 20)
			var more := [["dev_weather", "Next weather"], ["dev_song", "Sing now"], ["dev_mulch", "+50 Mulch"], ["dev_request", "New request"], ["dev_reset", "Reset plot"]]
			for i in more.size():
				_button(Rect2(x + (i % 3) * ((w - 16) / 3 + 8), y + 250 + (i / 3) * 70, (w - 16) / 3, 58), more[i][1], more[i][0], null, false, true, 18)
			_button(Rect2(pr.end.x - 200, pr.end.y - 76, 176, 56), "Close", "close_panel")
		"achievements":
			_draw_achievements(pr)
		"help":
			_t(Vector2(x, y), "THE QUIET PLOT", m.metal, 40, SPECTRE)
			var lines := [
				"Plants grow by the minute, even while you're away. Nothing wilts, nothing dies, nothing is lost.",
				"Sow seeds for free. A plant within one step of a pond grows at full speed; a dry one at half.",
				"Two or more grown plants of one type touching form a BAND. The ground under a band changes: mosh gravel (Pit) speeds its neighbours, doom moss (Doom) holds water, grim fog (Grim) draws the weather, an Epic stage doubles song pay.",
				"Bands and grown plants sing on their own now and then. A song you hear pays a little Mulch for the Merch Stand.",
				"A blooming flower between two different grown plants slowly breeds a hybrid seed.",
				"Weather turns while you watch: frost and the blood moon can leave a look, a storm can turn a final form wild.",
				"Requests come over the fence. They never expire and you can set any aside. Extend the plot with Mulch.",
			]
			var yy := y + 30
			for s in lines:
				_wrap(Vector2(x, yy), s, 16, BONE, w)
				yy += 22 * ceilf(m.body.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x / w) + 16
			_button(Rect2(pr.get_center().x - 110, pr.end.y - 76, 220, 56), "Start gardening", "close_panel", null, true)
		"away":
			_t(Vector2(x, y), "WHILE YOU WERE AWAY", m.metal, 34, SPECTRE)
			var yy := y + 44
			for s in away_lines:
				_wrap(Vector2(x, yy), s, 18, BONE, w)
				yy += 34
			_button(Rect2(pr.get_center().x - 110, pr.end.y - 76, 220, 56), "Back to the plot", "close_panel", null, true)
		"extend":
			_t(Vector2(x, y), "EXTEND THE PLOT", m.metal, 34, SPECTRE)
			var cost := R.next_cost()
			if cost < 0:
				_wrap(Vector2(x, y + 40), "The plot is as big as the fence goes. For now.", 18, BONE, w)
			else:
				var nxt: Vector2i = QR.SIZES[R.tier + 1]
				_wrap(Vector2(x, y + 40), "Move the fence out to %dx%d (now %dx%d). One more pond is allowed at the new size. The faint squares on the plot show where it goes." % [nxt.x, nxt.y, R.size().x, R.size().y], 18, BONE, w)
				_wrap(Vector2(x, y + 140), "Cost: %d Mulch. You have %d. Songs and requests pay Mulch; nothing here costs anything else." % [cost, m._mulch()], 16, MINT, w)
				_button(Rect2(x, y + 220, 300, 60), "Extend for %d Mulch" % cost, "extend", null, true, m._mulch() >= cost)
			_button(Rect2(pr.end.x - 200, pr.end.y - 76, 176, 56), "Close", "close_panel")
		"requests":
			_t(Vector2(x, y), "OVER THE FENCE", m.metal, 34, SPECTRE)
			_wrap(Vector2(x, y + 30), "Small asks from the neighbours. They wait as long as you like, and you can set any aside. A new one turns up every few minutes while fewer than three wait.", 14, Color(BONE, 0.8), w)
			var yy := y + 90
			if R.requests.is_empty():
				_wrap(Vector2(x, yy + 20), "Nobody wants anything right now. Enjoy it.", 17, BONE, w)
			for q in R.requests:
				var cr := Rect2(x, yy, w, 170 if PT else 128)
				draw_rect(cr, Color(INK, 0.9))
				draw_rect(cr, MINT if q.done else Color(LILAC, 0.5), false, 2.0)
				_t(cr.position + Vector2(14, 26), q.who, m.rocker, 16, EMBER)
				_t(cr.position + Vector2(cr.size.x - 14 - m.rocker.get_string_size("+%d Mulch" % q.reward, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x, 26), "+%d Mulch" % q.reward, m.rocker, 16, MINT)
				_wrap(cr.position + Vector2(14, 50), "\"%s\"" % QR.request_text(q), 15, BONE, cr.size.x - 28, 3)
				var by := cr.end.y - 50
				if q.done:
					_button(Rect2(cr.position.x + 14, by, 180, 40), "Collect", "collect", q.id, true)
				else:
					_t(Vector2(cr.position.x + 14, by + 26), "Waiting, no rush.", m.body, 14, Color(BONE, 0.6))
				_button(Rect2(cr.end.x - 174, by, 160, 40), "Set aside", "toss", q.id, false, true, 15)
				yy += cr.size.y + 14
			_button(Rect2(pr.end.x - 200, pr.end.y - 76, 176, 56), "Close", "close_panel")

func _oval(c: Vector2, rx: float, ry: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 24:
		var a := float(i) / 24 * TAU
		out.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return out

# ------------------------------------------------------------------ flower band merge (Nero 13:21)

## Slide together (on the plot), a flash, then the band's full-screen art until tapped, then the
## joined small version stays on the plot. The art is drawn in code from the painted models for now.
func _draw_ceremony() -> void:
	var key: String = cer.key
	var t: float = cer.t
	if cer.done:
		var a := 1.0 - clampf(t / 0.8, 0.0, 1.0)
		_draw_cg(key, a, 99.0)
		return
	if t < CER_SLIDE:
		# notes rise from the flowers as they shuffle together (the plot draws the slide)
		for q in cer.cells:
			_note(_cell_center(q) + Vector2(sin(t * 9.0 + q.x) * 10.0, -CELL * 0.6 - t * 30.0), 7.0, Color(SPECTRE, 0.9), true)
		return
	if t < CER_FLASH:
		var u := (t - CER_SLIDE) / (CER_FLASH - CER_SLIDE)
		var cen := Vector2.ZERO
		for q in cer.cells:
			cen += _cell_center(q)
		cen /= cer.cells.size()
		for i in 12:
			var ang := i * TAU / 12 + t * 2.0
			draw_line(cen, cen + Vector2.from_angle(ang) * size.length() * u, Color(1, 0.9, 0.7, 0.5 * (1.0 - u * 0.5)), 6.0)
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 0.95, 0.9, u * 0.9))
		return
	_draw_cg(key, clampf((t - CER_FLASH) * 3.0, 0.0, 1.0), t - CER_FLASH)

func _draw_cg(key: String, a: float, t: float) -> void:
	var W := size.x
	var Hh := size.y
	var sp := QR.key_species(key)
	var tint: Color = D.TYPES[D.SPECIES[sp[0]].type].tint
	for i in 24:
		var k := float(i) / 24
		draw_rect(Rect2(0, Hh * k, W, Hh / 24.0 + 1), Color(Color("#120916").lerp(tint.darkened(0.55), 1.0 - absf(k - 0.45) * 1.6), a))
	# spotlights sweeping slowly
	for i in 4:
		var x := W * (0.15 + 0.23 * i) + sin(t * 0.7 + i) * 40.0
		draw_colored_polygon(PackedVector2Array([Vector2(x - 10, 0), Vector2(x + 10, 0), Vector2(x + 160, Hh * 0.8), Vector2(x - 160, Hh * 0.8)]), Color(1, 0.95, 0.85, 0.06 * a))
	var floor_y := Hh * (0.66 if PT else 0.74)
	draw_rect(Rect2(0, floor_y, W, Hh - floor_y), Color(Color("#1d1024"), a))
	draw_rect(Rect2(0, floor_y, W, 6), Color(tint, a))
	# the band, big, in its own shape
	var cells: Array = cer.cells if not cer.is_empty() else []
	var mn := Vector2(INF, INF)
	var mx := -Vector2(INF, INF)
	for q in cells:
		mn = Vector2(minf(mn.x, q.x), minf(mn.y, q.y))
		mx = Vector2(maxf(mx.x, q.x), maxf(mx.y, q.y))
	var n := cells.size()
	var sc := (3.6 if n <= 2 else (2.9 if n == 3 else 2.4)) * (1.0 if PT else 0.9)
	var spread := Vector2(W * (0.62 if PT else 0.4), Hh * 0.12)
	var cen := Vector2(W / 2, floor_y + 10)
	var order := cells.duplicate()
	order.sort_custom(func(p, q): return p.y < q.y)
	var keep = m.cv
	m.cv = self
	for q in order:
		var rel := Vector2(0.5, 0.5)
		if mx.x > mn.x:
			rel.x = (q.x - mn.x) / (mx.x - mn.x)
		if mx.y > mn.y:
			rel.y = (q.y - mn.y) / (mx.y - mn.y)
		var at := cen + Vector2((rel.x - 0.5) * spread.x, (rel.y - 0.5) * spread.y - 10)
		at.y -= absf(sin(t * 3.0 + q.x)) * 8.0
		m.rage = 0.8
		m._draw_plant(at, R.plant(q) if not R.plant(q).is_empty() else QR.new_plant(sp[0]), sc, sin(t * 1.4 + q.y) * 0.05)
	m.rage = 0.0
	m.cv = keep
	if a < 1.0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0))
	# the title card
	var nm := QR.band_name(key)
	var fs := 46 if PT else 52
	while fs > 22 and m.metal.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > W - 48:
		fs -= 2
	var ty := Hh * (0.16 if PT else 0.14)
	_t(Vector2(W / 2 + 3, ty + 3), nm, m.metal, fs, Color(Color("#c2243b"), a), true)
	_t(Vector2(W / 2, ty), nm, m.metal, fs, Color(SPECTRE, a), true)
	_t(Vector2(W / 2, ty + 40), "NEW FLOWER BAND  ·  " + QR.band_genre(key), m.rocker, 18, Color(EMBER, a), true)
	_t(Vector2(W / 2, ty + 68), QR.band_members(key), m.body, 16, Color(BONE, 0.9 * a), true)
	var help := QR.band_help(key)
	_t(Vector2(W / 2, floor_y + 70), help, m.body, 16, Color(MINT, a), true)
	_t(Vector2(W / 2, floor_y + 100), "Written into your Band Book (%d of %d)." % [R.found_bands.size(), QR.all_patterns().size()], m.body, 15, Color(BONE, 0.8 * a), true)
	if t > 1.2 and not cer.get("done", true):
		var bl := 0.6 + 0.4 * sin(t * 4.0)
		_t(Vector2(W / 2, Hh - 60), "Tap to let them play", m.metal, 26, Color(EMBER, bl * a), true)

# ------------------------------------------------------------------ the Band Book and achievements

func _draw_book(pr: Rect2) -> void:
	var x := pr.position.x + 24
	var y := pr.position.y + 52
	var w := pr.size.x - 48
	var all := QR.all_patterns()
	var pulls: int = int(m.gacha.pulls_total) if m.gacha != null else 0
	var hint := R.hinted(pulls)
	_t(Vector2(x, y), "THE BAND BOOK", m.metal, 34, SPECTRE)
	_t(Vector2(x, y + 28), "%d of %d found · %d hints open (one per Merch Stand pull, one per achievement)" % [R.found_bands.size(), all.size(), hint.size()], m.body, 13, Color(BONE, 0.8))
	for i in 3:
		var nn := i + 2
		_button(Rect2(x + i * 128, y + 42, 120, 36), "%d flowers" % nn, "book_size", nn, book_filter == nn, true, 15)
	_button(Rect2(pr.end.x - 24 - 150, y + 42, 150, 36), "Achievements", "panel", "achievements", false, true, 15)
	var list: Array = all.filter(func(k): return QR.key_species(k).size() == book_filter)
	var rows := 10 if PT else 7
	var pages := ceili(list.size() / float(rows))
	book_page = clampi(book_page, 0, maxi(0, pages - 1))
	var yy := y + 92
	for i in range(book_page * rows, mini(list.size(), (book_page + 1) * rows)):
		var k: String = list[i]
		var rr := Rect2(x, yy, w, 52)
		var found := R.found_bands.has(k)
		var hinted := hint.has(k)
		draw_rect(rr, Color(INK, 0.9))
		draw_rect(rr, EMBER if found else (Color(MINT, 0.7) if hinted else Color(LILAC, 0.25)), false, 1.5)
		_shape_icon(rr.position + Vector2(10, 10), QR.key_shape(k), found or hinted)
		if found:
			_t(rr.position + Vector2(62, 22), QR.band_name(k), m.rocker, 16, SPECTRE)
			_t(rr.position + Vector2(62, 42), QR.band_members(k), m.body, 12, Color(MINT, 0.9))
		elif hinted:
			_t(rr.position + Vector2(62, 22), "Hint: " + QR.band_members(k), m.body, 14, MINT)
			_t(rr.position + Vector2(62, 42), "Not formed yet. Blooming flowers, touching, in that shape.", m.body, 12, Color(BONE, 0.6))
		else:
			_t(rr.position + Vector2(62, 22), "??? · %s" % QR.SHAPE_NAME[QR.key_shape(k)], m.body, 14, Color(BONE, 0.5))
			_t(rr.position + Vector2(62, 42), "Pull at the Merch Stand or earn an achievement for a hint.", m.body, 12, Color(BONE, 0.35))
		yy += 58
	_t(Vector2(x, pr.end.y - 40), "Page %d of %d" % [book_page + 1, pages], m.body, 14, Color(BONE, 0.7))
	_button(Rect2(x + 120, pr.end.y - 66, 100, 44), "Prev", "book_page", -1, false, book_page > 0, 15)
	_button(Rect2(x + 228, pr.end.y - 66, 100, 44), "Next", "book_page", 1, false, book_page < pages - 1, 15)
	_button(Rect2(pr.end.x - 200, pr.end.y - 66, 176, 44), "Close", "close_panel")

func _shape_icon(at: Vector2, shape: String, lit: bool) -> void:
	var pts := {"duo": [Vector2(0, 1), Vector2(1, 1)], "line3": [Vector2(0, 1), Vector2(1, 1), Vector2(2, 1)],
		"corner": [Vector2(0, 0), Vector2(0, 1), Vector2(1, 1)], "line4": [Vector2(0, 1), Vector2(1, 1), Vector2(2, 1), Vector2(3, 1)],
		"square": [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)], "bent": [Vector2(0, 0), Vector2(0, 1), Vector2(1, 1), Vector2(2, 1)]}
	for p in pts.get(shape, []):
		draw_rect(Rect2(at + p * 11, Vector2(10, 10)), Color(LILAC, 0.9) if lit else Color(LILAC, 0.3))

func _draw_achievements(pr: Rect2) -> void:
	var x := pr.position.x + 24
	var y := pr.position.y + 52
	var w := pr.size.x - 48
	_t(Vector2(x, y), "ACHIEVEMENTS", m.metal, 34, SPECTRE)
	_t(Vector2(x, y + 28), "%d of %d · each one opens a Band Book hint. No dates, no streaks." % [R.achieved.size(), QR.ACHIEVEMENTS.size()], m.body, 13, Color(BONE, 0.8))
	var yy := y + 52
	var two := not PT
	for i in QR.ACHIEVEMENTS.size():
		var ac: Array = QR.ACHIEVEMENTS[i]
		var got := R.achieved.has(ac[0])
		var cw := (w - 12) / 2.0 if two else w
		var rr := Rect2(x + (i % 2) * (cw + 12) if two else x, yy + (i / 2 if two else i) * (52 if not two else 56), cw, 46 if not two else 50)
		draw_rect(rr, Color(INK, 0.9))
		draw_rect(rr, EMBER if got else Color(LILAC, 0.3), false, 1.5)
		_t(rr.position + Vector2(12, 20), ("★ " if got else "☆ ") + ac[1], m.rocker, 15, SPECTRE if got else Color(BONE, 0.6))
		_t(rr.position + Vector2(12, 39), ac[2], m.body, 12, Color(MINT, 0.85) if got else Color(BONE, 0.45))
	_button(Rect2(x, pr.end.y - 66, 180, 44), "Band Book", "panel", "book", false, true, 15)
	_button(Rect2(pr.end.x - 200, pr.end.y - 66, 176, 44), "Close", "close_panel")
