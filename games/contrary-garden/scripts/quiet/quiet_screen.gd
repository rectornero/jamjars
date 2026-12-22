extends Control
## The Quiet Plot screen (v0.11). Rules in quiet_rules.gd. Portrait on phones, landscape on PC.
## Slow by design: plants sway, grow a stage with a soft ring, sing now and then on their own.
## Every tool is free and every action can be undone by hand. Nothing here can be lost.

const D := preload("res://scripts/data.gd")
const QR := preload("res://scripts/quiet/quiet_rules.gd")
const FT := preload("res://scripts/featured.gd")
const PL := preload("res://scripts/plant_lines.gd")
const SL := preload("res://scripts/shout_lines.gd")

const INK := Color("#1d1024")
const BONE := Color("#efe3d3")
const EMBER := Color("#ff9a3c")
const MINT := Color("#bfe3c8")
static var LILAC := Color("#c9a6dc")   # the accent: set by the palette (10 Dec: Nero unsure on the purple)
static var SPECTRE := Color("#f1d6ff")
static var VELVET := Color("#2b1d33")
const SURROUND_FILE := "hedge.png"
static var SURROUND_TINT := Color(0.62, 0.55, 0.66)
## Palettes for the forged-iron skin. iron = plate top-left, top-right, bottom-right, bottom-left;
## well = the sunken inner plate; edge = the bright bevel; sky = night gradient top and bottom.
const PALS := {
	"plum": {"accent": "#c9a6dc", "title": "#f1d6ff", "velvet": "#2b1d33", "tint": [0.62, 0.55, 0.66],
		"iron": ["#3a2f42", "#2c2233", "#120b16", "#1a1120"], "well": ["#24182c", "#1e1426", "#0f0913", "#140c19"],
		"edge": "#6a5a72", "rivet": "#6d6073", "btn": ["#4a3c52", "#3e3246", "#1c1322", "#221828"], "sky": ["#2a1438", "#07030a"]},
	"gunmetal": {"accent": "#e2a75e", "title": "#f6e7cf", "velvet": "#26292e", "tint": [0.56, 0.58, 0.62],
		"iron": ["#41454c", "#33363c", "#121417", "#1a1c20"], "well": ["#24272c", "#1f2226", "#0c0d0f", "#121417"],
		"edge": "#767b84", "rivet": "#7d828a", "btn": ["#4b5058", "#3f434a", "#1b1d21", "#212428"], "sky": ["#1c2128", "#050607"]},
	"oxblood": {"accent": "#e4b866", "title": "#f8e2cc", "velvet": "#301619", "tint": [0.68, 0.5, 0.5],
		"iron": ["#4a2a2e", "#3a2024", "#150a0c", "#1e0f12"], "well": ["#2a1518", "#241215", "#0e0607", "#14090b"],
		"edge": "#86585c", "rivet": "#8a6266", "btn": ["#56323a", "#48292f", "#1e0d10", "#261215"], "sky": ["#3a1016", "#070203"]},
	"verdigris": {"accent": "#8fd6ae", "title": "#e8f4e0", "velvet": "#1d2a25", "tint": [0.52, 0.62, 0.56],
		"iron": ["#334039", "#28332d", "#0d1310", "#131b17"], "well": ["#1c2621", "#18211c", "#0a0e0c", "#0f1512"],
		"edge": "#5f7a6c", "rivet": "#6c877a", "btn": ["#3c4b43", "#323f38", "#151d19", "#1a231f"], "sky": ["#13281e", "#040806"]},
}
static var PAL := "plum"
static var P: Dictionary = PALS["plum"]
static func set_palette(id: String) -> void:
	if not PALS.has(id):
		id = "plum"
	PAL = id
	P = PALS[id]
	LILAC = Color(P.accent)
	SPECTRE = Color(P.title)
	VELVET = Color(P.velvet)
	SURROUND_TINT = Color(P.tint[0], P.tint[1], P.tint[2])
static func _pc(k: String, i := -1, a := 1.0) -> Color:
	var v = P[k]
	return Color(v[i] if i >= 0 else v, a)
## Nero 11:20 "the tileset is still bland": classic (code tiles), painted (art desk soil), garden (painted soil + dressing).
static var TILESET := "garden"   # Nero 12:12: C, a bit lighter
const TILE_FILE := {"soil": "soil.png", "gravel": "scorched.png", "moss": "soil_moss.png", "fog": "frost.png", "stage": "path.png", "pond": "soil_wet.png"}
const TILE_TINT := {"soil": Color(1, 1, 1), "gravel": Color(1, 0.86, 0.78), "moss": Color(0.9, 1, 0.9), "fog": Color(0.82, 0.86, 0.95), "stage": Color(0.82, 0.72, 1.0), "pond": Color(0.8, 0.85, 1.0)}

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
var FIT := 96.0
var ORG := Vector2.ZERO
var zoom := 1.0
var pan := Vector2.ZERO
var fit_tier := -1             # Nero 12:39 (B): the camera fits your planted plot; refits when it grows
var fit_zoom := 1.0
var fit_pan := Vector2.ZERO
var whole := false             # the fit button shows the whole fence instead
var pan_v := Vector2.ZERO       # fling: the plot keeps gliding a little after you let go (feel pass)
var snap_q := Vector2i(-1, -1)  # the twin a carried plant is snapping to
var touches := {}
var pinch_d := 0.0
var pinch_mid := Vector2.ZERO
var pinched := false
var pressing := false
var dragging := false
var press_pos := Vector2.ZERO
var ring := Vector2i(-1, -1)    # the square whose round actions are showing
var ring_ext := false           # the ring sits on a faint square of the next extension
var ring_t := 0.0
var pops := {}                  # square -> seconds since it changed (sow, stage-up)
var splash := {}                # square -> seconds since it was watered
var evo_q: Array = []           # [square, seconds left] stage-ups waiting to play after time away
var reveal := {}                # the full-art reveal showing now: {species, form, lvl, new, t, at}
var reveal_q: Array = []
var drag_from := Vector2i(-1, -1)  # the plant being dragged (to merge or move)
## Pull mode (Nero 14 Dec 19:39, PC and phone): plants only move when Pull is on, so panning never
## drags a plant by accident. The trowel at the top of the zoom column toggles it; saved.
var pull_hint_shown := false
func _pull_on() -> bool:
	return bool(m.save.get("quiet_pull", false))
var drag_pos := Vector2.ZERO
var market_q := Vector2i(-1, -1)  # the plant the market panel quotes for
var haggled := {}               # trader -> raised offer (or the same offer when they said no)
var market_line := {}           # trader -> what they said last
var critters: Array = []        # {kind, q, t, x}: garden events waiting to be tapped
var critter_t := 20.0
var letter: Array = []          # the fan mail being read: [who, text]
var song_rect := Rect2()
var hype := 0                   # taps on the song bubble while it plays (up to +3 Mulch)
var perf := {}                  # the performance on stage now
var perf_parts: Array = []      # [pos, vel, t, life, kind, colour]
var perf_player: AudioStreamPlayer
var player: AudioStreamPlayer
var cer := {}                   # the flower-band merge ceremony playing now: {key, cells, t, done}
var cer_q: Array = []
var book_page := 0
var book_filter := 2            # 2, 3 or 4 flowers
var shouts: Array = []          # [square, text, seconds]: what a plant yells when it grows, merges or fuses
var code_edit: LineEdit         # the friend-code box (Friends panel only)
var gift_code := ""             # the last code you made
var gift_seed := ""             # the seed picked to give
var list_page := 0              # page of the Songbook / Fusion Tree / Stories
var tree_sel := ""              # the Fusion Tree entry tapped (its parents and children light up)
var story_id := ""              # the vignette being read
const QS := preload("res://scripts/quiet/quiet_stories.gd")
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
	perf_player = AudioStreamPlayer.new()
	perf_player.volume_db = -4.0
	perf_player.bus = &"Music" if AudioServer.get_bus_index(&"Music") >= 0 else &"Master"   # the plant songs
	add_child(perf_player)
	perf_player.finished.connect(func():
		if not perf.is_empty():
			perf_player.play())
	code_edit = LineEdit.new()
	code_edit.placeholder_text = "XXXX-XXXX"
	code_edit.max_length = 12
	code_edit.add_theme_font_size_override("font_size", 26)
	code_edit.visible = false
	add_child(code_edit)

var tut   # quiet_tutorial.gd: the first five minutes (QA 1.0)
func open() -> void:
	R = QR.new()
	fit_tier = -1
	whole = false
	var d: Dictionary = m.save.get("quiet", {})
	var fresh := d.is_empty()
	if not fresh:
		R.from_dict(d)
	var later: bool = m.save.get("dev_later", false)
	for k in R.feat:
		R.feat[k] = later
	if fresh:
		R.add_request()
		R.add_request()
		R.seeds = QR.STARTER.duplicate()
	_sync_seeds()
	var unl: Array = _seeds_plain()
	if not seed in unl and not unl.is_empty():
		seed = unl[0]
	# time away: plants kept growing; nothing was lost
	away_lines.clear()
	var last := float(d.get("last", 0.0))
	var now := Time.get_unix_time_from_system()
	evo_q.clear()
	pops.clear()
	perf = {}
	ring = Vector2i(-1, -1)
	if last > 0.0 and now - last > 60.0:
		R.events.clear()
		R.hold = true
		var holy0: int = R.holy
		R.tick(now - last, false)
		R.hold = false
		_summarise_away(now - last)
		if R.holy > holy0:   # the rested bonus (Nero 18:51)
			away_lines.append("Holy water: +%d while you were away (%d of %d)." % [R.holy - holy0, R.holy, QR.HOLY_MAX])
	R.events.clear()
	_schedule_waits()
	tut = load("res://scripts/quiet/quiet_tutorial.gd").new(m)
	panel = "away" if not away_lines.is_empty() else ("help" if fresh and not tut.active() else "")
	tool = "look"
	sel = Vector2i(-1, -1)
	song = {}
	next_song = 10.0
	visible = true
	_save()
	queue_redraw()

func close() -> void:
	if solo_settings:
		solo_settings = false
		remove_meta("settings_back")
		panel = ""
	_save()
	visible = false
	player.stop()
	if perf_player != null:
		perf_player.stop()
	perf = {}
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
	var wait := R.waiting().size()
	if grew + fin + hyb.size() + wait == 0:
		away_lines.append("The garden grew a little and waited. Nothing was lost.")
	if wait > 0:
		away_lines.append("%d %s ready to change. %s one by one while you watch." % [wait, "plant is" if wait == 1 else "plants are", "It happens" if wait == 1 else "They change"])
	if grew > 0:
		away_lines.append("%d %s grew up." % [grew, "plant" if grew == 1 else "plants"])
	if fin > 0:
		away_lines.append("%d reached a final form%s." % [fin, (", %d of them wild" % wild) if wild > 0 else ""])
	if not hyb.is_empty():
		away_lines.append("Flowers bred seeds: %s." % ", ".join(hyb))
	# Nero 14:29 "ripening doesn't advance": it does, but slowly (14 days for a Titan), so say how far
	for q in R.squares():
		var gc: Dictionary = R.plant(q)
		if not gc.is_empty() and QR.lvl(gc) in [3, 4]:
			var need: float = float(QR.RIPE_G[QR.lvl(gc)])
			var pc := int(100.0 * clampf(float(gc.get("rg", 0.0)) / need, 0.0, 1.0))
			away_lines.append("%s ripened to %d%%%s." % [QR.ladder_name(gc), pc, " and can merge again" if pc >= 100 else " (dry giants ripen at half speed)"])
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
	var out: Array = D.SPECIES_ORDER.duplicate()
	out.append_array(_banner_species())
	return out

## v0.14.8: banner-only species you own (all of them with the greenhouse open or in dev mode).
func _banner_species() -> Array:
	var out: Array = []
	for sp in D.BANNER_SPECIES:
		if R.unlimited or R.dev_seeds or R.packets.has("unlock_" + sp):
			out.append(sp)
	return out

## Plays the stage-ups that waited while you were away, spread over the first minute or two.
func _schedule_waits() -> void:
	evo_q.clear()
	var w := R.waiting()
	w.shuffle()
	var gap := 1.5
	for q in w:
		evo_q.append([q, gap])
		gap = randf_range(2.0, 5.0) if w.size() < 12 else randf_range(1.0, 2.5)

## Seeds: unlimited in dev mode or with "Open the greenhouse"; else count packets from the gacha.
func _sync_seeds() -> void:
	R.unlimited = bool(m.save.get("greenhouse", false))
	if m.gacha == null:
		return
	var got: Array = []
	for sp in D.SPECIES_ORDER:
		var id: String = "seed_" + sp
		var cnt: int = int(m.gacha.owned.get(id, {}).get("count", 0))
		var seen: int = int(R.packets.get(sp, 0))
		if cnt > seen:
			R.add_seeds(sp, (cnt - seen) * QR.PACKET)
			R.add_holy(cnt - seen)
			R.packets[sp] = cnt
			got.append("%d %s" % [(cnt - seen) * QR.PACKET, D.SPECIES[sp].common])
	# v0.14.4: featured banners: packets and 4★ reruns give seeds (new 4★ species will unlock)
	for it in FT.all_items():
		var fid: String = it.id
		var fc: int = int(m.gacha.owned.get(fid, {}).get("count", 0))
		var fseen: int = int(R.packets.get(fid, 0))
		if fc <= fseen:
			continue
		R.packets[fid] = fc
		for k in fc - fseen:
			if it.has("unlock"):
				R.packets["unlock_" + str(it.unlock)] = 1
			if it.has("seeds"):
				R.add_seeds(it.seeds, int(it.n))
				got.append("%d %s" % [int(it.n), D.SPECIES[it.seeds].common])
	if not got.is_empty():
		_toast("Seed packets opened: " + ", ".join(got) + ".")

func _seeds() -> Array:
	var out: Array = _seeds_plain().duplicate()
	var ks: Array = R.pouch.keys()
	ks.sort()
	out.append_array(ks)
	return out

# ------------------------------------------------------------------ time

func _process(dt: float) -> void:
	if clear_armed > 0.0:
		clear_armed = maxf(0.0, clear_armed - dt)
		if clear_armed == 0.0:
			queue_redraw()
	if not visible or R == null:
		return
	PT = m.portrait
	if tut != null and tut.poll(R):
		_save()
		queue_redraw()
	reveal_hold = maxf(0.0, reveal_hold - dt)
	if reveal.is_empty() and not reveal_q.is_empty() and panel == "" and cer.is_empty() and perf.is_empty() and reveal_hold <= 0.0:
		reveal = reveal_q.pop_front()
		if reveal.new:
			m._sfx("riff")
	if not reveal.is_empty():
		reveal.t += dt
		queue_redraw()
		return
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
	_pay_due()
	for sh in shouts:
		sh[2] += dt
	shouts = shouts.filter(func(sh): return sh[2] < 3.2)
	ring_t += dt
	_juice_tick(dt)
	_sow_tick(dt)
	for k in pops.keys():
		pops[k] += dt
		if pops[k] > 1.8:
			pops.erase(k)
	for k in splash.keys():
		splash[k] += dt
		if splash[k] > 1.2:
			splash.erase(k)
	if not perf.is_empty():
		_perf_tick(dt)
		queue_redraw()
		return
	_critter_tick(dt)
	if not pressing and pan_v.length() > 8.0 and not m.reduce_motion:
		pan += pan_v * dt
		pan_v *= exp(-dt * 5.5)
		queue_redraw()
	elif not pressing:
		pan_v = Vector2.ZERO
	if panel == "" and not evo_q.is_empty():
		var e: Array = evo_q[0]
		e[1] -= dt
		if e[1] <= 0.0:
			evo_q.pop_front()
			var q: Vector2i = e[0]
			if R.catch_up(q):
				evo_q.append([q, randf_range(4.0, 7.0)])
			pops[q] = 0.0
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
	if fmod(save_t, 2.0) < dt:
		_sync_seeds()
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
				_juice("grow", e.at, {"final": e.kind == "final"})
				_shout(e.at, "grow")
				if _want_reveal("%s:%s" % [QR.ident(c), c.form], e.first):
					_queue_reveal(e.at, true)
				elif e.first:
					_toast("New form: %s. Its song is in the Songbook." % QR.form_name(c))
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
			"merge":
				var mc := R.plant(e.at)
				_shout(e.at, "merge")
				if not mc.is_empty() and e.lvl >= 3 and _want_reveal("%s:L%d" % [QR.ident(mc), e.lvl], e.first):
					_queue_reveal(e.at, true)
			"fusion":
				_shout(e.at, "fusion")
				var fc := R.plant(e.at)
				if not fc.is_empty() and _want_reveal("F:" + str(e.id), e.first):
					_queue_reveal(e.at, true, "fusion")
			"story":
				var st := QS.by_id(e.id)
				_toast("A story unlocked: %s. Read it in More > Journal." % st.get("title", "?"))
			"achievement":
				_toast("Achievement: %s." % e.name)
	R.events.clear()

## Mulch earned in the plot (time passing, tending) goes to the Merch Stand's purse.
func _pay_due() -> void:
	if R.mulch_due > 0 and m.gacha != null:
		m.gacha.add_resource("mulch", R.mulch_due)
		R.mulch_due = 0

func _shout(q: Vector2i, kind: String) -> void:
	var c := R.plant(q)
	if c.is_empty():
		return
	shouts = shouts.filter(func(sh): return sh[0] != q)
	if shouts.size() >= 2:
		shouts.pop_front()
	shouts.append([q, QS.shout(kind, R.ptype(c), int(R.stats.get("merges", 0)) + q.x * 3 + q.y + randi() % 3), 0.0])

## Nero 17:32: evolution animations settable to always, once a day (per form) or the first time only.
func _want_reveal(key: String, first: bool) -> bool:
	var mode: String = m.save.get("evo_anim", "first")
	if mode == "always":
		return reveal_q.size() < 6
	if mode == "day":
		var day := Time.get_date_string_from_system()
		var seen: Dictionary = m.save.get("evo_days", {})
		if seen.get(key, "") == day:
			return false
		seen[key] = day
		m.save["evo_days"] = seen
		return reveal_q.size() < 6
	return first and reveal_q.size() < 6

func _queue_reveal(q: Vector2i, new: bool, why := "") -> void:
	var c := R.plant(q)
	if c.is_empty():
		return
	var rv := {"species": c.species, "form": c.form, "lvl": QR.lvl(c), "new": new, "t": 0.0, "at": q, "why": why, "plus": int(c.get("plus", 0))}
	if c.has("fusion"):
		rv["fusion"] = c.fusion
	if c.get("graft", "") != "":
		rv["graft"] = c.graft
	reveal_q.append(rv)

func _start_song() -> void:
	song = R.pick_song()
	hype = 0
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
	_toast("+%d Mulch: %s%s" % [pay, "the %s band played" % D.TYPES[song.type].name if song.kind == "band" else "a solo", " on the Choir stage" if song.get("stage", false) else ""])
	song = {}
	_take_events()

func _toast(s: String) -> void:
	toast = s
	toast_t = clampf(2.0 + s.length() / 28.0, 3.0, 7.0)

# ------------------------------------------------------------------ layout
## v0.11.2 (Nero 15:47 "zoom is crucial", "no small buttons"; 15:51 "controls should appear when you
## touch things, not be a list"): the plot fills the screen and zooms (pinch, wheel, the round +/-)
## and pans (drag). There is no tool row any more: tapping a square opens a ring of big round
## actions beside it, and the card under the plot tells you about what you touched. Global things
## (the fence, the Band Book, More) are round buttons in the header.

func _plot_area() -> Rect2:
	if not PT and _bd_wide() != null:
		# the painted wide garden (art desk brief 14 Dec, card on the left: soil at x 36-98%, y 12-86%), screen-fixed
		var bw := _bd_wide()
		var ts := bw.get_size()
		var kk := maxf(size.x / ts.x, H() / ts.y)
		var o := (Vector2(size.x, H()) - ts * kk) * 0.5
		var soil := Rect2(o + ts * WIDE_SOIL.position * kk, ts * WIDE_SOIL.size * kk)
		var top := maxf(soil.position.y, 80.0)
		var left := maxf(soil.position.x, _card_rect().end.x + 16.0)
		var bot := minf(soil.end.y, H() - 104.0)
		return Rect2(left, top, minf(soil.end.x, size.x - 16.0) - left, bot - top)
	if PT and _backdrop() != null:
		# the painted night garden's raised bed (art desk: soil at x 6-94%, y 14-68%)
		return Rect2(size.x * 0.06, maxf(112.0, H() * 0.14), size.x * 0.88, H() * 0.68 - maxf(112.0, H() * 0.14))
	# PC wide (14 Dec): the plot takes the width left of the card and leaves a strip under it for the
	# whole-plot buttons (Sow all, Merge all...), which used to sit below the window's edge
	# Nero 19:38: the card sits on the LEFT on PC
	return Rect2(8, 112, 704, H() - 112 - 244) if PT else Rect2(440, 80, size.x - 456, H() - 80 - 104)

static var BACKDROP := true
## The painted soil of plot_backdrop_landscape.png, as fractions of the picture (art desk 3, 19:39).
const WIDE_SOIL := Rect2(0.4375, 0.137, 0.456, 0.651)
## PC wide layout (Nero 14 Dec 19:36): the art desk's wide night garden, when it lands.
func _bd_wide() -> Texture2D:
	return _qtex("ui/plot_backdrop_landscape.png") if not PT and BACKDROP else null
func _backdrop() -> Texture2D:
	return _qtex("ui/plot_backdrop_portrait.png") if PT and BACKDROP else null

func _card_rect() -> Rect2:
	return Rect2(8, H() - 236, 704, 228) if PT else Rect2(16, 80, 408, H() - 88)

func _grid() -> Vector2i:
	return QR.SIZES[mini(R.tier + 1, QR.SIZES.size() - 1)]

func _lay() -> void:
	PT = m.portrait   # before the first frame too, or a phone would fit the plot with the PC rules
	var nxt := _grid()
	var a := _plot_area()
	FIT = floorf(minf(minf(a.size.x / nxt.x, a.size.y / nxt.y), 150.0))
	if fit_tier != R.tier and not whole:
		fit_tier = R.tier
		var cur := R.size()
		# leave room under the plot for the planter's front wall (Nero 12:45 A)
		# the whole planter (rim, side walls, front wall) shows above the action bar
		var inner := Rect2(a.position + Vector2(46, 34), a.size - Vector2(92, 34 + 96 + 78))
		if not PT:
			# PC (Nero 19:40 "this zoom is too small"): the bar sits under the plot area, so the plot
			# only keeps room for its rim and front wall and opens as big as the area allows
			inner = Rect2(a.position + Vector2(20, 18), a.size - Vector2(40, 18 + 62))
		zoom = clampf(minf(inner.size.x / (cur.x * FIT), inner.size.y / (cur.y * FIT)), 1.0, _zmax())
		var c0 := FIT * zoom
		pan = inner.get_center() - Vector2(cur) * c0 / 2.0 - a.position - (a.size - Vector2(nxt) * c0) / 2.0
		fit_pan = pan
		fit_zoom = zoom
	zoom = clampf(zoom, 1.0, _zmax())
	CELL = FIT * zoom
	var full := Vector2(nxt) * CELL
	var lim := ((full - a.size) / 2.0).max(Vector2.ZERO)
	if zoom > 1.01:
		lim += Vector2(CELL, CELL) * 0.5
	if not whole:
		lim = lim.max(fit_pan.abs() + Vector2(CELL, CELL) * 0.5)
	pan = pan.clamp(-lim, lim)
	ORG = a.position + (a.size - full) / 2.0 + pan + _shake_off()

## Nero 12:45 (A): the whole plot is ONE raised planter box, like the battle beds: a far rim, side
## walls, a thick front wall with iron straps and moss, and its shadow. Painted kit from the art desk
## (quiet/planter/*) when present, else drawn here from the battle bed's own wood.
func _wall_h() -> float:
	return clampf(CELL * 0.42, 18.0, 58.0)

func _planter_rect() -> Rect2:
	return Rect2(ORG, Vector2(R.size()) * CELL)

func _draw_planter_back() -> void:
	var pr := _planter_rect()
	var wh := _wall_h()
	var sw := wh * 0.32
	# shadow on the courtyard, then the box body behind the soil
	draw_rect(Rect2(pr.position + Vector2(-sw + 10, 14), pr.size + Vector2(sw * 2, wh * 1.5)), Color(0, 0, 0, 0.45))
	draw_rect(Rect2(pr.position - Vector2(sw, wh * 0.28), pr.size + Vector2(sw * 2, wh * 0.28)), Color("#2a1a1e"))

## The art desk's painted planter kit (Nero 12:46: props are painted, never code-drawn).
func _draw_planter_painted(pr: Rect2) -> void:
	var fh := clampf(CELL * 1.0, 56.0, 96.0)
	var sc := fh / 216.0
	var sw := 72.0 * sc * 0.75
	var rh := 58.0 * sc
	# far rim and the two side walls
	_tile_x(_pt("rim_back"), pr.position.x - sw, pr.end.x + sw, pr.position.y - rh * 0.75, rh)
	_tile_y(_pt("side_l"), pr.position.x - sw, pr.position.y, pr.end.y, sw)
	_tile_y(_pt("side_r"), pr.end.x, pr.position.y, pr.end.y, sw)
	# soil sits below the rim: a shade along the inner edges
	draw_rect(Rect2(pr.position, Vector2(pr.size.x, 8)), Color(0, 0, 0, 0.32))
	# back posts
	var tl := _pt("corner_tl")
	var tr := _pt("corner_tr")
	var cw := 100.0 * sc
	var chh := 150.0 * sc
	draw_texture_rect(tl, Rect2(pr.position.x - sw - cw * 0.3, pr.position.y - chh * 0.72, cw, chh), false)
	draw_texture_rect(tr, Rect2(pr.end.x + sw - cw * 0.7, pr.position.y - chh * 0.72, cw, chh), false)
	# the front wall, then its corner posts
	var fy := pr.end.y - fh * 0.16
	_tile_x(_pt("front"), pr.position.x - sw, pr.end.x + sw, fy, fh)
	var bw := 104.0 * sc
	var bh := 296.0 * sc
	draw_texture_rect(_pt("corner_bl"), Rect2(pr.position.x - sw - bw * 0.35, fy + fh - bh, bw, bh), false)
	draw_texture_rect(_pt("corner_br"), Rect2(pr.end.x + sw - bw * 0.65, fy + fh - bh, bw, bh), false)

func _pt(n: String) -> Texture2D:
	return _tex_any("res://assets/quiet/planter/planter_%s.png" % n)

## Tiles t along x from x0 to x1 at height h (keeps the art's aspect), cropping the last tile.
func _tile_x(t: Texture2D, x0: float, x1: float, y: float, h: float) -> void:
	var w := t.get_width() * h / t.get_height()
	var x := x0
	while x < x1 - 0.5:
		var ww := minf(w, x1 - x)
		draw_texture_rect_region(t, Rect2(x, y, ww, h), Rect2(0, 0, t.get_width() * ww / w, t.get_height()))
		x += w

func _tile_y(t: Texture2D, x: float, y0: float, y1: float, w: float) -> void:
	var h := t.get_height() * w / t.get_width()
	var y := y0
	while y < y1 - 0.5:
		var hh := minf(h, y1 - y)
		draw_texture_rect_region(t, Rect2(x, y, w, hh), Rect2(0, 0, t.get_width(), t.get_height() * hh / h))
		y += h

func _draw_planter() -> void:
	var pr := _planter_rect()
	if _pt("front") != null:
		_draw_planter_painted(pr)
		return
	var wh := _wall_h()
	var sw := wh * 0.32
	var wood := Color("#5a3a2e")
	var dark := Color("#2c1c1a")
	# far rim: a thin lit plank with moss
	var rim := Rect2(pr.position.x - sw, pr.position.y - wh * 0.28, pr.size.x + sw * 2, wh * 0.28)
	draw_rect(rim, wood.darkened(0.15))
	draw_rect(Rect2(rim.position, Vector2(rim.size.x, 2)), Color(1, 0.85, 0.7, 0.35))
	# side walls (seen edge-on), darker
	for side in [-1, 1]:
		var x: float = pr.position.x - sw if side < 0 else pr.end.x
		draw_rect(Rect2(x, rim.position.y, sw, pr.size.y + wh * 0.28), wood.darkened(0.35))
		draw_rect(Rect2(x + (sw - 2 if side < 0 else 0), rim.position.y, 2, pr.size.y + wh * 0.28), Color(0, 0, 0, 0.4))
	# the front wall: planks, iron straps, moss on the lip
	var fw := Rect2(pr.position.x - sw, pr.end.y, pr.size.x + sw * 2, wh)
	var bed := _tex_any("res://assets/battle/field/bed_empty.png")
	if bed != null:
		draw_texture_rect_region(bed, fw, Rect2(60, 318, 392, 70), Color(1, 0.95, 0.95))
	else:
		draw_rect(fw, wood)
	draw_rect(Rect2(fw.position.x, fw.end.y - wh * 0.22, fw.size.x, wh * 0.22), Color(0, 0, 0, 0.35))
	var n := maxi(2, int(fw.size.x / 180.0))
	for i in n + 1:
		var sx := fw.position.x + 10.0 + (fw.size.x - 20.0) * float(i) / n
		draw_rect(Rect2(sx - 5, fw.position.y, 10, fw.size.y), Color("#3b3438"))
		draw_rect(Rect2(sx - 5, fw.position.y, 2, fw.size.y), Color("#8d8086"))
		for ry in [0.3, 0.72]:
			draw_circle(Vector2(sx, fw.position.y + fw.size.y * ry), 2.6, Color("#a3949b"))
	# the lip: light catches the top edge, moss hangs over it
	draw_rect(Rect2(fw.position.x, fw.position.y, fw.size.x, 3), Color(1, 0.88, 0.75, 0.45))
	for i in int(fw.size.x / 14.0):
		var mx := fw.position.x + 7.0 + i * 14.0
		var mh := 4.0 + float((i * 37) % 9)
		draw_rect(Rect2(mx - 4, fw.position.y - 1, 8, mh), Color("#3f5a2a").lerp(Color("#5d7a3a"), float(i % 3) / 2.0))
	# the soil sits a little lower than the rim: a shade along the top inside edge
	draw_rect(Rect2(pr.position, Vector2(pr.size.x, 6)), Color(0, 0, 0, 0.3))
	draw_rect(Rect2(pr.position, Vector2(4, pr.size.y)), Color(0, 0, 0, 0.22))
	draw_rect(Rect2(pr.end.x - 4, pr.position.y, 4, pr.size.y), Color(0, 0, 0, 0.22))

var _tany := {}
func _tex_any(path: String) -> Texture2D:
	if not _tany.has(path):
		_tany[path] = load(path) if ResourceLoader.exists(path) else null
	return _tany[path]

func _zmax() -> float:
	return maxf(1.0, 320.0 / maxf(FIT, 1.0))

## Zooms by f, keeping the point p of the plot under the finger.
func _zoom_at(p: Vector2, f: float) -> void:
	_lay()
	var w := (p - ORG) / CELL
	zoom = clampf(zoom * f, 1.0, _zmax())
	var a := _plot_area()
	var c2 := FIT * zoom
	var org0 := a.position + (a.size - Vector2(_grid()) * c2) / 2.0
	pan = p - w * c2 - org0
	_lay()
	queue_redraw()

func _cell_rect(q: Vector2i) -> Rect2:
	return Rect2(ORG + Vector2(q) * CELL, Vector2(CELL, CELL))

func _cell_center(q: Vector2i) -> Vector2:
	return ORG + (Vector2(q) + Vector2(0.5, 0.5)) * CELL

func _cell_at(pos: Vector2) -> Vector2i:
	var q := Vector2i(floor((pos - ORG) / CELL))
	return q if R.inside(q) else Vector2i(-1, -1)

## A faint square of the next extension under pos (or -1,-1).
func _ext_at(pos: Vector2) -> Vector2i:
	var q := Vector2i(floor((pos - ORG) / CELL))
	var g := _grid()
	if q.x >= 0 and q.y >= 0 and q.x < g.x and q.y < g.y and not R.inside(q) and R.next_cost() >= 0:
		return q
	return Vector2i(-1, -1)

func H() -> float:
	return size.y

func _band_at(q: Vector2i) -> Dictionary:
	for b in R.bands():
		if q in b.cells:
			return b
	return {}

## The found flower band q belongs to: after the merge it works as one multi-tile plant.
func _fband_at(q: Vector2i) -> Dictionary:
	for fb in R.flower_bands():
		if R.found_bands.has(fb.key) and q in fb.cells:
			return fb
	return {}

# ------------------------------------------------------------------ input

func _can_zoom() -> bool:
	return panel == "" and cer.is_empty() and perf.is_empty()

func _gui_input(e: InputEvent) -> void:
	if R == null:
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			touches[e.index] = e.position
			if touches.size() == 1:
				pinched = false
		else:
			touches.erase(e.index)
		if touches.size() >= 2:
			pinched = true
			pinch_d = 0.0
		accept_event()
		return
	if e is InputEventScreenDrag:
		touches[e.index] = e.position
		if touches.size() >= 2 and _can_zoom():
			var ks: Array = touches.keys()
			var a: Vector2 = touches[ks[0]]
			var b: Vector2 = touches[ks[1]]
			var d := a.distance_to(b)
			var mid := (a + b) / 2.0
			if pinch_d > 0.0:
				_zoom_at(mid, d / pinch_d)
				pan += mid - pinch_mid
			pinch_d = d
			pinch_mid = mid
		accept_event()
		return
	if e is InputEventMagnifyGesture:
		if _can_zoom():
			_zoom_at(e.position, e.factor)
		accept_event()
		return
	if e is InputEventPanGesture:
		if _can_zoom():
			pan -= e.delta * 12.0
		accept_event()
		return
	if e is InputEventMouseButton:
		if e.pressed and (e.button_index == MOUSE_BUTTON_WHEEL_UP or e.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			if _can_zoom():
				_zoom_at(e.position, 1.15 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 1.15)
			accept_event()
			return
		if e.button_index != MOUSE_BUTTON_LEFT:
			return
		if e.pressed:
			pressing = true
			dragging = false
			press_pos = e.position
			pan_v = Vector2.ZERO
		else:
			if drag_from.x >= 0:
				if not pinched:
					_drop(e.position)
				drag_from = Vector2i(-1, -1)
				drag_pos = Vector2.ZERO
			elif pressing and not dragging and not pinched:
				_click(press_pos)
			pressing = false
			dragging = false
		accept_event()
		return
	if e is InputEventMouseMotion and pressing:
		if not dragging and e.position.distance_to(press_pos) > 18.0 and _can_zoom() and _plot_area().has_point(press_pos):
			var pq := _cell_at(press_pos)
			var on_plant: bool = pq.x >= 0 and not R.plant(R.anchor(pq)).is_empty()
			if on_plant and _pull_on() and not pinched:
				drag_from = R.anchor(pq)
				ring = Vector2i(-1, -1)
				dragging = true
			elif zoom > 1.01:
				dragging = true
			elif on_plant and not pull_hint_shown:
				pull_hint_shown = true
				_toast("To move or merge plants by dragging, turn on Pull (the trowel by the zoom buttons).")
		if dragging and drag_from.x >= 0 and not pinched:
			drag_pos = e.position
			queue_redraw()
		elif dragging and not pinched:
			pan += e.relative
			pan_v = pan_v.lerp(e.relative * 60.0, 0.5)
			queue_redraw()
		accept_event()

func _click(p: Vector2) -> void:
	if not reveal.is_empty():
		if reveal.t > 0.7:
			reveal = {}
		return
	if not cer.is_empty():
		if not cer.done and cer.t > CER_FLASH + 1.2:
			cer.done = true
			cer.t = 0.0
		return
	for i in range(btns.size() - 1, -1, -1):
		var b: Array = btns[i]
		if b[0].has_point(p):
			_act(b[1], b[2])
			return
	if not perf.is_empty():
		return
	if solo_settings:
		return
	if panel != "":
		panel = ""
		return
	if _plot_area().has_point(p):
		if not song.is_empty() and song_rect.has_point(p) and hype < 3:
			hype += 1
			song.pay = int(song.pay) + 1
			m._sfx("chord")
			_toast("Hyped! This song pays %d Mulch.%s" % [song.pay, "" if hype < 3 else " The crowd can't get louder."])
			return
		var ci := _critter_hit(p)
		if ci >= 0:
			_critter_tap(ci)
			return
		var q := _cell_at(p)
		if q.x >= 0:
			_tap(q)
			return
		var x := _ext_at(p)
		if x.x >= 0:
			sel = Vector2i(-1, -1)
			ring = x
			ring_ext = true
			ring_t = 0.0
			return
	ring = Vector2i(-1, -1)
	dig_armed = Vector2i(-1, -1)

func _unhandled_key_input(e: InputEvent) -> void:
	if not visible or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	get_viewport().set_input_as_handled()
	if solo_settings:
		if e.keycode == KEY_ESCAPE:
			_act("close_panel", null)
		return
	match e.keycode:
		KEY_ESCAPE:
			if not perf.is_empty():
				_stop_perform()
			elif panel != "":
				panel = ""
			elif ring.x >= 0:
				ring = Vector2i(-1, -1)
			else:
				close()
		KEY_EQUAL, KEY_KP_ADD: _zoom_at(_plot_area().get_center(), 1.25)
		KEY_MINUS, KEY_KP_SUBTRACT: _zoom_at(_plot_area().get_center(), 0.8)
		KEY_0: _act("fit", null)
		KEY_P:
			if perf.is_empty() and not R.plant(sel).is_empty():
				_perform("fband" if not _fband_at(sel).is_empty() else "solo")
			elif not perf.is_empty():
				_stop_perform()
		KEY_R: panel = "requests"
		KEY_B: panel = "book"
		KEY_A: panel = "achievements"
		KEY_F9: panel = "dev"

func _pond_msg(res: String) -> void:
	match res:
		"dug": _toast("A pond. Everything within one step grows at full speed."); _save()
		"filled": _toast("Pond filled back in."); _save()
		"limit": _toast("The plot holds %d %s at this size. Extend it for one more." % [R.pond_limit(), "pond" if R.pond_limit() == 1 else "ponds"])
		"occupied": _toast("Lift the plant first, then dig the pond there.")
		"last": _toast("Keep at least one pond. Everybody needs a drink.")

func _act(a: String, arg) -> void:
	match a:
		"ring":
			_ring_act(str(arg))
		"seed":
			seed = arg
			panel = ""
			if not R.has_seed(seed):
				_toast("No %s seeds left. Pull or take a packet at the Merch Stand, or collect a request." % D.seed_label(seed))
				return
			if ring.x >= 0 and not ring_ext and R.can_sow(ring):
				_ring_act("sow")
		"zoom":
			_zoom_at(_plot_area().get_center(), float(arg))
		"pull":
			m.save["quiet_pull"] = not _pull_on()
			pull_hint_shown = true
			_toast("Pull on: drag a plant to move it or merge it." if _pull_on() else "Pull off: dragging only pans, plants stay put.")
			_save()
		"fit":
			# toggles between your plot filling the view and the whole fence
			if not whole and absf(zoom - fit_zoom) < 0.02 and zoom > 1.01:
				zoom = 1.0
				pan = Vector2.ZERO
				whole = true
			else:
				whole = false
				fit_tier = -1
		"autosow":
			_auto_sow(false)
		"autosow_all":
			_auto_sow(true)
		"merge_all":
			var mn := R.merge_all()
			if mn > 0:
				_take_events()
				_juice("merge", sel if sel.x >= 0 else Vector2i(0, 0))
				_toast("Merge all: %d %s. Locked plants were left alone; press again for the next step." % [mn, "merge" if mn == 1 else "merges"])
				_save()
			else:
				_toast("Nothing to merge: Merge all pairs plants of the same kind and stage (giants must be ripe and have room).")
		"fuse_all":
			var fn := R.fuse_all()
			if fn > 0:
				_take_events()
				_save()
				_toast("Auto fuse: %d %s. Locked plants were left alone." % [fn, "fusion" if fn == 1 else "fusions"])
			else:
				_toast("Nothing to fuse: two grown plants of different kinds that make something (and room for the 2x2 hybrid).")
		"baptise_all":
			var bn := R.baptise_all()
			if bn < 0:
				_toast("No holy water left. Time away fills it again (8 hours away fills it up), and every 3★ seed packet gives one.")
			else:
				for q in R.squares():
					if not R.plant(q).is_empty() and not QR.locked(R.plant(q)):
						splash[q] = 0.0
				_juice("water", sel if sel.x >= 0 else Vector2i(0, 0))
				_toast("Baptised %d plants: full speed for an hour. %d holy water left." % [bn, R.holy])
				_save()
		"perf_stop":
			_stop_perform()
		"perf_next":
			_perf_next()
		"panel":
			panel = arg if panel != arg else ""
			ring = Vector2i(-1, -1)
			list_page = 0
		"close_panel":
			if solo_settings:
				if panel == "help":
					panel = "settings"
				else:
					close()
				return
			if panel == "settings" and has_meta("settings_back"):
				remove_meta("settings_back")
				if away_lines.is_empty():
					close()   # opened from the title: back to the title
					return
				panel = "away"
			else:
				panel = ""
		"vol":
			m.set_vol(str(arg[0]), int(arg[1]))
			if str(arg[0]) != "Music":
				_qsfx("q_tap", 0.15)
		"text_size":
			m.save["text_size"] = int(arg)
			m.save["big_text"] = int(arg) > 0
			m._write_save()
			m.apply_settings()
		"text_speed":
			m.save["text_speed"] = int(arg)
			m._write_save()
		"difficulty":
			m.save["difficulty"] = int(arg)
			m._write_save()
		"reduce_motion":
			m.save["reduce_motion"] = bool(arg)
			m._write_save()
			m.apply_settings()
		"tips":
			m.save["tips"] = bool(arg)
			m._write_save()
		"haptics_off":
			m.save["haptics_off"] = bool(arg)
			m._write_save()
		"pack_mode":
			m.save["pack_mode"] = str(arg)
			m._write_save()
		"suggest_card":
			m.save["suggest_card"] = bool(arg)
			m._write_save()
		"hand_layout":
			m.save["hand_layout"] = str(arg)
			m._write_save()
		"battle_view":
			m.save["battle_view"] = str(arg)
			m._write_save()
		"wins_needed":
			m.save["wins_needed"] = int(arg)
			m.save["sw_five"] = false   # the Wins row replaces the old "First to 5" switch
			m._write_save()
		"lane_clash_dev":
			m.save["lane_clash_dev"] = str(arg)
			m._write_save()
		"long_game_dev":
			m.save["long_game_dev"] = str(arg)
			m._write_save()
		"dev_mode":
			# Settings "Dev modes" row: lane_clash_dev / long_game_dev flip between "off" and "on"
			m.save[str(arg)] = "off" if str(m.save.get(str(arg), "off")) == "on" else "on"
			m._write_save()
		"sw_toggle":
			# Nero 19:26 "make switches for everything": try each Card Run idea on its own
			var on := not bool(m.save.get(str(arg), false))
			m.save[str(arg)] = on
			m._write_save()
			_toast({"sw_five": "First to 5: a match is best of nine rounds.", "sw_sticky": "Sticky plants: knocked-out plants stay, only the winner grows, God needs 2 merges in a round and 2 wins.",
				"sw_draw2": "Keep and draw 2: you keep your hand and draw 2 each round (Choir draws 3).",
				"sw_patches": "Patches: band traits are off; before round 1 you place your band's three patches on your squares."}.get(str(arg), "") if on else "Switch off.")
		"tut_skip":
			tut.skip()
			_toast("Tutorial skipped. Settings can replay it any time.")
		"tut_ok":
			tut.advance()
		"export_logs":
			_toast(load("res://scripts/battle/match_logs.gd").export_all(str(m.save.get("log_export", "new")) == "all"))
		"log_export":
			if str(arg) == "clear":
				if clear_armed > 0.0:
					clear_armed = 0.0
					var gone: int = load("res://scripts/battle/match_logs.gd").clear_exported()
					_toast("Cleared %d exported matches. New ones keep recording." % gone if gone > 0 else "Nothing to clear: export first, then clear.")
				else:
					clear_armed = 3.0
					_toast("Tap Clear again to delete the matches you already exported.")
			else:
				m.save["log_export"] = str(arg)
				m._write_save()
		"tut_again":
			tut.restart()
			panel = ""
			_toast("Sister Vex is back at the fence.")
		"dev_tap":
			dev_taps += 1
			if dev_taps >= 7 and not m.save.get("dev_unlocked", false):
				m.save["dev_unlocked"] = true
				m._write_save()
				_toast("Dev tools are on: they sit at the bottom of Settings.")
		"dev_skip":
			R.events.clear()
			R.hold = true
			R.tick(float(arg), false)
			R.hold = false
			away_lines.clear()
			_summarise_away(float(arg))
			away_lines[0] = "Dev skip: %s passed." % _dur(float(arg))
			R.events.clear()
			_schedule_waits()
			panel = "away"
			_save()
		"dev_weather":
			var i := (QR.WEATHERS.find(R.weather) + 1) % QR.WEATHERS.size()
			R.weather = QR.WEATHERS[i]
			R.weather_left = 400.0
			_toast("Dev: weather is %s." % QR.WEATHER_NAME[R.weather])
		"dev_classic":
			m.save["dev_classic"] = not m.save.get("dev_classic", false)
			m._write_save()
		"dev_seeds":
			R.dev_seeds = not R.dev_seeds
			_save()
		"dev_later":
			var on: bool = not R.feat.bands
			for k in R.feat:
				R.feat[k] = on
			m.save["dev_later"] = on
			_save()
		"dev_plus":
			if sel.x >= 0 and not R.plant(sel).is_empty() and QR.lvl(R.plant(sel)) < 3:
				R.plant(sel)["plus"] = int(R.plant(sel).get("plus", 0)) + 30
				_toast("Dev: +30 on that plant.")
			else:
				_toast("Dev: select a plant below Titan first.")
		"evo":
			m.save["evo_anim"] = str(arg)
			m._write_save()
		"unchain":
			m.save["unchain_time"] = bool(arg)
			m.sync_featured()
			m._write_save()
			_toast("Time unchained. Every featured banner is open, with no dates." if arg else "Dates are back: one featured banner a week (past ones stay open).")
		"page":
			list_page = maxi(0, list_page + int(arg))
		"tree_sel":
			tree_sel = "" if tree_sel == str(arg) else str(arg)
		"listen":
			_listen(str(arg))
		"read":
			story_id = str(arg)
			panel = "story"
		"gift_seed":
			gift_seed = str(arg)
			gift_code = ""
		"make_gift":
			gift_code = R.make_gift(gift_seed)
			if gift_code == "":
				_toast("Not enough %s seeds to give (a gift is %d seeds, or one hybrid seed)." % [D.seed_label(gift_seed), QR.GIFT_N])
			else:
				DisplayServer.clipboard_set(gift_code)
				_take_events()
				_save()
		"take_gift":
			var res := R.take_gift(code_edit.text if code_edit != null else "")
			if res.ok:
				_toast("A gift from a friend: %d %s seed%s." % [res.n, D.seed_label(res.seed), "" if res.n == 1 else "s"])
				code_edit.text = ""
				_take_events()
				_save()
			else:
				_toast(res.why)
		"dev_ripen":
			for q in R.squares():
				var gc: Dictionary = R.plant(q)
				if not gc.is_empty() and QR.lvl(gc) in [3, 4]:
					gc["rg"] = float(QR.RIPE_G[QR.lvl(gc)])
			_toast("Every Titan and Colossus is ripe.")
			_save()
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
			else:
				_toast("Extending costs %d Mulch; you have %d. Songs and requests pay Mulch." % [R.next_cost(), m._mulch()])
		"haggle":
			haggled[arg] = R.haggle(market_q, arg)
			var tr: Dictionary = QR.TRADERS[arg]
			var liked := false
			for o in R.quotes(market_q):
				if o.id == arg:
					liked = o.likes
			market_line[arg] = tr.haggle_yes if liked else tr.haggle_no
		"sell_to":
			var off := _offer(arg)
			var pay := R.sell(market_q, off)
			if pay > 0:
				if m.gacha != null:
					m.gacha.add_resource("mulch", pay)
				m._sfx("riff")
				_toast("Sold to %s for %d Mulch. The square is free again." % [QR.TRADERS[arg].name, pay])
				rings.append([market_q, 0.0, MINT])
				_take_events()
				_save()
			market_q = Vector2i(-1, -1)
			sel = Vector2i(-1, -1)
			panel = ""
		"market":
			market_q = Vector2i(-1, -1)
			panel = "market"
		"back":
			close()
		"merch":
			_save()
			m._show_merch()
		"wardrobe":
			panel = ""
			_open_wardrobe("")
		"battle":
			_save()
			visible = false
			player.stop()
			if perf_player != null:
				perf_player.stop()
			perf = {}
			m.set_meta("battle_back", "quiet")
			m.show_cards()

func _open_wardrobe(sp: String) -> void:
	_save()
	m.show_wardrobe()
	if sp != "" and m.ward_root != null and D.SPECIES.has(sp):
		m.ward_root.species = sp
		m.ward_root.queue_redraw()

## Merges the plant at b into the one at a (drag or the ring's Merge) and says how it went.
func _do_merge(a: Vector2i, b: Vector2i) -> void:
	if a.x < 0 or b.x < 0:
		return
	var c := R.plant(R.anchor(a))
	var pb := R.plant(R.anchor(b)).duplicate(true)
	var from := last_drop if last_drop != Vector2.ZERO else _plant_base(R.anchor(b))
	last_drop = Vector2.ZERO
	var res := R.merge_into(a, b)
	match res:
		"ok":
			var na := _find_plant_like(c)
			pops[na] = 0.0
			rings.append([na, 0.0, EMBER])
			var nc0 := R.plant(na)
			var jk := "titan" if QR.lvl(nc0) >= 3 else "merge"
			_fly(pb, from, _plant_base(na), 0.48 if jk == "titan" else 0.34, jk, na, {"plus": int(nc0.get("plus", 0)), "from": from})
			var nc := R.plant(na)
			if QR.lvl(nc) == 5 and m.has_method("skin_for"):
				var sk: String = m.skin_for(nc)
				if sk != "" and m.gacha != null and m.gacha.item(sk).get("rarity", "") == "legend":
					R.stats["god_legend"] = true
					R.check_achievements()
			if QR.lvl(nc) < 3:
				_toast("Merged into a +%d %s bud. Grow it and merge again: past +%d a merge makes a Titan." % [int(nc.get("plus", 0)), QR.form_name(nc), QR.TITAN_AT])
			else:
				_toast("Merged: %s!" % QR.ladder_name(nc))
			sel = na
			_take_events()
			_save()
		"room":
			_toast("It needs room to grow: clear a %dx%d patch of plain soil around it (no ponds) first." % [QR.TIER_FOOT[QR.lvl(c) + 1], QR.TIER_FOOT[QR.lvl(c) + 1]])
		"ripen":
			_toast("Giants must ripen before they merge again. Tap one to see how long; time away counts.")
		_:
			_toast("Only two plants of the same kind merge (a giant only with a giant of its size).")

## Fuses the plant at b into the one at a: a new plant from the fusion tree.
func _do_fuse(a: Vector2i, b: Vector2i) -> void:
	if a.x < 0 or b.x < 0:
		return
	var pf := R.plant(R.anchor(b)).duplicate(true)
	var ffrom := last_drop if last_drop != Vector2.ZERO else _plant_base(R.anchor(b))
	last_drop = Vector2.ZERO
	var res := R.fuse_into(a, b)
	match res:
		"ok":
			var q := R.anchor(a)
			pops[q] = 0.0
			rings.append([q, 0.0, LILAC])
			_fly(pf, ffrom, _plant_base(q), 0.58, "fuse", q, {"from": ffrom})
			_toast("Fused: %s!" % QR.form_name(R.plant(q)))
			sel = q
			_take_events()
			_save()
		"young":
			_toast("Only grown plants fuse. Let both grow up first.")
		"giant":
			_toast("Giants are too proud to fuse. They only merge with their own kind.")
		"flower":
			_toast("Flowers don't fuse. They breed hybrid seeds when they bloom between two grown plants.")
		"nomatch":
			_toast("Those two make nothing together. The Fusion Tree (the book up top) has hints.")
		_:
			_toast("Drag a grown plant onto a different grown plant to fuse them.")

## After a merge the plant may have moved to a new corner: find it again by identity.
func _find_plant_like(c: Dictionary) -> Vector2i:
	for q in R.squares():
		if is_same(R.plant(q), c):
			return q
	return sel

## The rect a plant covers (big ones cover 2x2 or 3x3).
func _foot_rect(a: Vector2i) -> Rect2:
	var k := QR.foot(R.plant(a))
	return Rect2(ORG + Vector2(a) * CELL, Vector2(CELL, CELL) * k)

## The actions the ring offers for what was touched: [id, label, icon, enabled].
func _ring_actions() -> Array:
	if ring.x < 0:
		return []
	if ring_ext:
		var cost := R.next_cost()
		return [["extend", "Extend · %d Mulch" % cost, "extend", cost >= 0 and m._mulch() >= cost]]
	var c := R.plant(ring)
	if not c.is_empty():
		var out: Array = [["look", "Look", "look", true]]
		if QR.lvl(c) < 2 or R.to_next(c) > 0.0:
			out.append(["water", "Water", "water", true])
		out.append(["perform", "Sing", "perform", true])
		if R.feat.bands and not _fband_at(ring).is_empty():
			out.append(["perform_fband", "Band show", "band", true])
		elif R.feat.bands and not _band_at(ring).is_empty():
			out.append(["perform_band", "Band show", "band", true])
		var tw := R.twin(ring)
		if tw.x >= 0:
			out.append(["merge", "Merge", "merge", true])
		if R.fuse_partner(ring).x >= 0:
			out.append(["fuse", "Fuse", "band", true])
		if R.to_next(c) > 0.0 and R.compost > 0 and not c.get("wait", false):
			out.append(["feed", "Feed · %d" % R.compost, "feed", true])
		if R.feat.market and QR.stage(c) >= 1:
			out.append(["sell", "Sell · %d" % R.price(ring), "market", true])
		out.append(["skin", "Skin", "wardrobe", true])
		out.append(["lock", "Unlock" if QR.locked(c) else "Lock", "unlock" if QR.locked(c) else "lock", true])
		out.append(["lift", "Sure? Tap" if dig_armed == ring else "Lift", "lift", true])
		return out
	if R.at(ring).t == "pond":
		return [["fill", "Fill in", "fill", true]]
	var lbl := "Sow %s%s" % [D.seed_label(seed).capitalize(), "" if (R.unlimited or R.dev_seeds) and not "+" in seed else " ×%d" % R.seed_count(seed)]
	return [["sow", lbl, "sow", R.can_sow(ring) and R.has_seed(seed)], ["seeds", "Seeds", "seeds", true], ["pond", "Pond", "pond", true]]

func _ring_act(id: String) -> void:
	var q := ring
	if q.x < 0:
		return
	match id:
		"extend":
			_act("extend", null)
			ring = Vector2i(-1, -1)
		"sow":
			if R.sow(q, seed):
				rings.append([q, 0.0, MINT])
				pops[q] = 0.0
				_juice("sow", q)
				if "+" in seed and R.pouch.get(seed, 0) <= 0:
					seed = _seeds_plain()[0] if not _seeds_plain().is_empty() else "daisy"
				_save()
			ring = Vector2i(-1, -1)
		"seeds":
			panel = "seeds"
		"pond", "fill":
			_pond_msg(R.toggle_pond(q))
			ring = Vector2i(-1, -1)
		"skin":
			# Nero 15:04: set plant skins from the plant itself
			ring = Vector2i(-1, -1)
			_open_wardrobe(str(R.plant(R.anchor(q)).get("species", "")))
		"lock":
			var on := R.toggle_lock(q)
			_toast("Locked: Merge all and Baptise all leave it alone." if on else "Unlocked: the all buttons can use it again.")
			_save()
			ring = Vector2i(-1, -1)
		"water":
			if R.water(q):
				rings.append([q, 0.0, Color("#9ec9ff")])
				splash[q] = 0.0
				_juice("water", q)
				_toast("Watered: full speed for the next 20 minutes, wherever it stands.")
			ring = Vector2i(-1, -1)
		"sell":
			market_q = q
			haggled.clear()
			market_line.clear()
			panel = "market"
		"feed":
			if R.feed(q):
				pops[q] = 0.0
				_juice("feed", q)
				_toast("Fed. It gulps the compost down and grows a little. Compost %d." % R.compost)
				_save()
			ring = Vector2i(-1, -1)
		"merge":
			_do_merge(q, R.twin(q))
			ring = Vector2i(-1, -1)
		"fuse":
			_do_fuse(q, R.fuse_partner(q))
			ring = Vector2i(-1, -1)
		"look":
			_queue_reveal(q, false)
			reveal_q.push_front(reveal_q.pop_back())
			ring = Vector2i(-1, -1)
		"perform":
			_perform("solo")
		"perform_band":
			_perform("band")
		"perform_fband":
			_perform("fband")
		"lift":
			if dig_armed != q:
				dig_armed = q
			else:
				var gone := R.plant(q)
				var fr0 := _foot_rect(q)
				R.dig(q)
				dig_armed = Vector2i(-1, -1)
				ring = Vector2i(-1, -1)
				_juice("lift", q, {"c": gone, "at": fr0.get_center() + Vector2(0, fr0.size.y * 0.3)})
				_save()

func _tap(q: Vector2i) -> void:
	q = R.anchor(q)
	if ring == q and not ring_ext:
		ring = Vector2i(-1, -1)
		return
	sel = q
	ring = q
	ring_ext = false
	ring_t = 0.0
	dig_armed = Vector2i(-1, -1)
	if not R.plant(q).is_empty():
		squish[q] = [0.0, 0.10]
	_qsfx("q_tap", 0.15)


# ------------------------------------------------------------------ drawing

## Nero 11:12: "bigger, easier-to-read text: it's a casual game". Every string on the Quiet Plot
## goes through _t or _wrap, so the scale lives here: small text grows most, nothing under 16 px.
static var TEXT_K := 1.18
static var TEXT_MIN := 16
func _fs(fs: int) -> int:
	if fs >= 30:
		return fs
	return maxi(TEXT_MIN, int(round(fs * TEXT_K)))

func _t(pos: Vector2, s: String, font: Font, fs: int, col: Color, center := false) -> void:
	fs = _fs(fs)
	var x := pos.x - (font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 2.0 if center else 0.0)   # fs is already scaled (was scaled twice: centred text sat left)
	var sh := Color(0, 0, 0, 0.55 * col.a)
	if fs >= 24:
		draw_string_outline(font, Vector2(x, pos.y + 2), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, maxi(3, fs / 8), sh)
		draw_string_outline(font, Vector2(x, pos.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 2, Color(0, 0, 0, 0.8 * col.a))
	else:
		draw_string(font, Vector2(x + 1, pos.y + 1.5), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, sh)
	draw_string(font, Vector2(x, pos.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

## Draws wrapped text; returns the height it took (so stacked paragraphs never overlap).
func _wrap(pos: Vector2, s: String, fs: int, col: Color, w: float, lines := -1, font: Font = null) -> float:
	fs = _fs(fs)
	var fo: Font = font if font != null else m.body
	draw_multiline_string(fo, pos + Vector2(1, 1.5), s, HORIZONTAL_ALIGNMENT_LEFT, w, fs, lines, Color(0, 0, 0, 0.5 * col.a))
	draw_multiline_string(fo, pos, s, HORIZONTAL_ALIGNMENT_LEFT, w, fs, lines, col)
	return fo.get_multiline_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, w, fs, lines).y

func _button(r: Rect2, label: String, action: String, arg = null, on := false, enabled := true, fs := 18) -> void:
	_skin_button(r, on, enabled)
	var f: Font = m.rocker
	var s := fs
	while s > 11 and f.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(s)).x > r.size.x - 12:
		s -= 1
	_t(r.get_center() + Vector2(0, s * 0.36), label, f, s, INK if on else (BONE if enabled else Color(BONE, 0.4)), true)
	if enabled:
		btns.append([r, action, arg])

func _draw() -> void:
	if R == null:
		return
	btns.clear()
	if code_edit != null:
		code_edit.visible = panel == "friends" and perf.is_empty() and reveal.is_empty()
	_lay()
	var W := size.x
	if solo_settings:
		_draw_solo_back()
		if panel not in ["settings", "help"]:
			panel = "settings"
		_draw_panel()
		return
	if not perf.is_empty():
		_draw_perform()
		return
	_sky(Rect2(Vector2.ZERO, size))
	_draw_planter_back()
	_draw_plot()
	_draw_planter()
	_draw_critters()
	_draw_fireflies()
	_draw_fx()
	_draw_weather()
	for r in rings:
		var u: float = r[1] / 2.4
		draw_arc(_cell_center(r[0]), CELL * (0.3 + u * 0.6), 0, TAU, 40, Color(r[2], 1.0 - u), 3.0)
	# whatever the zoom pushed past the plot's frame is covered by the sky again
	var a := _plot_area()
	_sky(Rect2(0, 0, W, a.position.y))
	_sky(Rect2(0, a.end.y, W, H() - a.end.y))
	_sky(Rect2(0, a.position.y, a.position.x, a.size.y))
	_sky(Rect2(a.end.x, a.position.y, W - a.end.x, a.size.y))
	_draw_song()
	_draw_shouts()
	_draw_header(W)
	_draw_card()
	if not (ACT_STYLE == "bar" and not _ring_actions().is_empty()):
		_draw_zoom()
	_draw_ring()
	_draw_drag()
	_draw_splats()
	if toast_t > 0.0:
		var ta := clampf(toast_t, 0.0, 1.0)
		var tr := Rect2(16, a.end.y - 66, 688, 58) if PT else Rect2(a.position.x + 8, a.end.y - 66, a.size.x - 90, 58)
		if _backdrop() != null:
			tr.position.y = a.end.y + (_card_rect().position.y - a.end.y - 58) * 0.5
		if ACT_STYLE == "bar" and not _ring_actions().is_empty():
			tr.position.y -= (104.0 if PT else 84.0) + 8.0
			if _backdrop() != null:
				tr.position.y = a.end.y - 66
		_plaque(tr, MINT, ta)
		_wrap(tr.position + Vector2(14, 24), toast, 16, Color(BONE, ta), tr.size.x - 28, 2)
	if panel != "":
		_draw_panel()
	if tut != null and tut.active() and (panel == "" or panel == "more") and cer.is_empty() and reveal.is_empty():
		_draw_tut()
	if not cer.is_empty():
		_draw_ceremony()
	if not reveal.is_empty():
		_draw_reveal()

## Solo Settings' backdrop: the dim night garden (the deck builder's), no plot.
var solo_bg: Texture2D
func _draw_solo_back() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), INK)
	if solo_bg == null and ResourceLoader.exists("res://assets/battle/field/field_back.jpg"):
		solo_bg = load("res://assets/battle/field/field_back.jpg")
	if solo_bg != null:
		var bs := solo_bg.get_size()
		var bk: float = maxf(size.x / bs.x, H() / bs.y)
		draw_texture_rect(solo_bg, Rect2((Vector2(size.x, H()) - bs * bk) / 2.0, bs * bk), false, Color(0.26, 0.22, 0.3))

## The ground around the plot, only inside r (10 Dec polish: no more flat purple). The painted
## thorn hedge, tiled on a screen-aligned grid so every strip lines up, under a night gradient.
const SURROUND_TILE := 132.0
func _sky(r: Rect2) -> void:
	if r.size.x <= 0.0 or r.size.y <= 0.0:
		return
	var bd := _backdrop()
	if bd == null:
		bd = _bd_wide()
	if bd != null:
		# screen-fixed painted backdrop, covering the whole screen
		var ts := bd.get_size()
		var k := maxf(size.x / ts.x, H() / ts.y)
		var part := r.intersection(Rect2(Vector2.ZERO, Vector2(size.x, H())))
		if part.size.x > 0.0 and part.size.y > 0.0:
			var off := (Vector2(size.x, H()) - ts * k) * 0.5
			draw_texture_rect_region(bd, part, Rect2((part.position - off) / k, part.size / k))
		return
	var tex = m._tile_file(SURROUND_FILE)
	if tex == null:
		draw_rect(r, Color("#1d1024"))
	else:
		var ts: Vector2 = tex.get_size()
		var x0 := floorf(r.position.x / SURROUND_TILE) * SURROUND_TILE
		var y0 := floorf(r.position.y / SURROUND_TILE) * SURROUND_TILE
		var y := y0
		while y < r.end.y:
			var x := x0
			while x < r.end.x:
				var cell := Rect2(x, y, SURROUND_TILE, SURROUND_TILE)
				var part := cell.intersection(r)
				if part.size.x > 0.0 and part.size.y > 0.0:
					var src := Rect2((part.position - cell.position) / SURROUND_TILE * ts, part.size / SURROUND_TILE * ts)
					draw_texture_rect_region(tex, part, src, SURROUND_TINT)
				x += SURROUND_TILE
			y += SURROUND_TILE
	# night falls toward the bottom and the edges
	var n := 16
	for i in n:
		var k := float(i) / n
		var band := Rect2(0, H() * k, size.x, H() / n + 1).intersection(r)
		if band.size.y > 0.0:
			draw_rect(band, Color(_pc("sky", 0).lerp(_pc("sky", 1), k), 0.35 + 0.35 * k))

func _draw_header(W: float) -> void:
	var hh := 104.0 if PT else 72.0
	_iron_bar(Rect2(0, 0, W, hh))
	var rad := 38.0 if PT else 28.0
	var cy := hh / 2.0
	_round(Vector2(14 + rad, cy), rad, "back", "", "back")
	var tx := 30 + rad * 2
	_t(Vector2(tx, 46 if PT else 40), "THE QUIET PLOT", m.metal, 34 if PT else 34, SPECTRE)
	var wn: String = QR.WEATHER_NAME[R.weather]
	_t(Vector2(tx, 82 if PT else 62), "Mulch %d · %s · %s" % [m._mulch(), R.path_title("merger") if R.path_rank("merger") >= R.path_rank("collector") else R.path_title("collector"), wn], m.rocker, 16, MINT)
	var ready := 0
	for r in R.requests:
		if r.done:
			ready += 1
	var bx := W - 14 - rad
	_round(Vector2(bx, cy), rad, "more", "", "panel", "more", true, panel == "more")
	_round(Vector2(bx - rad * 2 - 12, cy), rad, "book", "", "panel", "tree", true, panel == "tree")
	_round(Vector2(bx - rad * 4 - 24, cy), rad, "fence", "", "panel", "requests", true, panel == "requests")
	# Nero 14:35: the Card Run sits on top of the plot
	_round(Vector2(bx - rad * 6 - 36, cy), rad, "battle", "", "battle", null, true)
	if ready > 0 or R.requests.size() > 0:
		var bc := Vector2(bx - rad * 4 - 24 + rad * 0.7, cy - rad * 0.7)
		draw_circle(bc, 13, MINT if ready > 0 else LILAC)
		_t(bc + Vector2(0, 6), str(ready if ready > 0 else R.requests.size()), m.rocker, 16, INK, true)
	if not PT:
		_t(Vector2(420, 40), QR.WEATHER_HELP[R.weather], m.body, 14, Color(BONE, 0.8))
		_t(Vector2(420, 62), "Nothing here can die. Take your time.", m.body, 13, Color(MINT, 0.7))


func _qtex_abs(path: String) -> Texture2D:
	if not _qtex_cache.has(path):
		_qtex_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _qtex_cache[path]

## Garden dressing: tufts, pebbles and tiny blooms along each square's edges (fixed per square).
## Art desk ground props (Nero OK 13:25): one small painted prop in a corner of some squares,
## kept sparse so the plot never looks clogged again.
const GROUND_PROPS := ["stones", "mushrooms", "skullflowers", "fern", "pebblering", "vine", "stones", "mushrooms"]

func _dress(q: Vector2i, r: Rect2) -> void:
	var h := (q.x * 7919 + q.y * 104729) % 1000
	if h % 5 < 2:
		var pn: String = GROUND_PROPS[(h / 5) % GROUND_PROPS.size()]
		var gt := _qtex_abs("res://assets/quiet/ground/ground_%s.png" % pn)
		if gt != null:
			var sz := CELL * 0.34
			var right := (h / 40) % 2 == 0
			var foot := r.position + Vector2(r.size.x - sz * 0.55 if right else sz * 0.55, r.size.y - CELL * 0.04)
			draw_texture_rect(gt, Rect2(foot - Vector2(sz / 2, sz), Vector2(sz, sz)), false, Color(0.92, 0.9, 0.94))
	var n := 1 + h % 2
	for i in n:
		var hh := (h * (i + 3) * 31) % 997
		var edge := hh % 4
		var u := float(hh % 89) / 89.0
		var pos: Vector2
		match edge:
			0: pos = r.position + Vector2(u * r.size.x, CELL * 0.08)
			1: pos = r.position + Vector2(u * r.size.x, r.size.y - CELL * 0.06)
			2: pos = r.position + Vector2(CELL * 0.07, u * r.size.y)
			_: pos = r.position + Vector2(r.size.x - CELL * 0.07, u * r.size.y)
		var kind := hh % 5
		if kind <= 1:
			var leaf := _qtex_abs("res://assets/quiet/juice/frag_leaf_%d.png" % (1 + hh % 8))
			if leaf != null:
				for j in 3:
					var a := -PI / 2 + (j - 1) * 0.5
					draw_set_transform(pos + Vector2(j - 1, 0) * CELL * 0.05, a + PI / 2, Vector2.ONE)
					var sz := CELL * 0.16
					draw_texture_rect(leaf, Rect2(-sz / 2, -sz, sz, sz), false, Color("#5f8a48").lerp(Color("#8fb86a"), float(j) / 2.0))
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		elif kind == 2:
			for j in 3:
				var pp := pos + Vector2((j - 1) * CELL * 0.05, (j % 2) * CELL * 0.025)
				draw_circle(pp + Vector2(1, 2), CELL * 0.03, Color(0, 0, 0, 0.35))
				draw_circle(pp, CELL * 0.03, Color("#8c8294").lerp(Color("#b3a9b8"), float(j) / 2.0))
		elif kind == 3:
			draw_circle(pos, CELL * 0.035, Color("#f2c14e"))
			for j in 5:
				draw_circle(pos + Vector2.from_angle(j * TAU / 5.0) * CELL * 0.04, CELL * 0.025, Color("#f6f1e7"))
		else:
			draw_rect(Rect2(pos + Vector2(-CELL * 0.012, -CELL * 0.05), Vector2(CELL * 0.024, CELL * 0.05)), Color("#d8cbb8"))
			draw_colored_polygon(_oval(pos + Vector2(0, -CELL * 0.055), CELL * 0.045, CELL * 0.025), Color("#a8324a"))
			draw_circle(pos + Vector2(-CELL * 0.015, -CELL * 0.06), CELL * 0.008, Color(1, 1, 1, 0.8))

func _draw_plot() -> void:
	var tl := R.tiles()
	var nxt: Vector2i = QR.SIZES[mini(R.tier + 1, QR.SIZES.size() - 1)]
	# the next extension: one dashed line where the fence will go, not a wall of empty boxes
	var ext := Rect2(ORG, Vector2(nxt) * CELL)
	var bed := Rect2(ORG, Vector2(R.size()) * CELL)
	if ext.size != bed.size:
		draw_rect(ext, Color(0, 0, 0, 0.18))
		_dashed_rect(ext.grow(-3), Color(LILAC, 0.35), 2.0, 14.0)
	# the bed: a stone kerb and a soft shadow, so the plot reads as a raised garden bed
	var kerb := maxf(6.0, CELL * 0.09)
	draw_rect(Rect2(bed.position + Vector2(kerb * 0.6, kerb * 1.4), bed.size + Vector2(kerb, kerb)), Color(0, 0, 0, 0.45))
	var stone = m._tile_file("stone.png")
	if stone != null:
		draw_texture_rect(stone, bed.grow(kerb), true, Color(0.72, 0.66, 0.74))
	else:
		draw_rect(bed.grow(kerb), Color("#5a4b5e"))
	draw_rect(bed.grow(kerb), Color(0, 0, 0, 0.5), false, 2.0)
	draw_rect(bed.grow(1), Color(0, 0, 0, 0.55), false, 3.0)
	var sw := sin(m.t_total * 0.6)
	for q in R.squares():
		var r := _cell_rect(q)
		var t: String = tl.get(q, "soil")
		var tex = m._tile_file(TILE_FILE[t])
		var painted: Texture2D = _qtex_abs("res://assets/battle/soil_you.png") if TILESET != "classic" and t in ["soil", "moss", "gravel"] else null
		if painted != null:
			var ps := float(painted.get_width())
			var o := Vector2((q.x * 37 + q.y * 61) % 3, (q.x * 13 + q.y * 29) % 3) * ps / 6.0
			draw_texture_rect_region(painted, r, Rect2(o, Vector2(ps, ps) * 0.5), TILE_TINT[t] * Color(1.4, 1.36, 1.32))
		elif tex != null:
			draw_texture_rect(tex, r, false, TILE_TINT[t])
		else:
			draw_rect(r, Color("#7b4e3b"))
		if TILESET == "garden" and t != "pond":
			_dress(q, r)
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
		# each square a touch lighter or darker, so the bed reads as worked soil, not a grid
		var hv := float((q.x * 73 + q.y * 151) % 7) / 6.0
		draw_rect(r, Color(1, 0.9, 0.8, 0.05 * hv) if hv > 0.5 else Color(0, 0, 0, 0.09 * (1.0 - hv)))
		draw_line(r.position + Vector2(CELL * 0.1, CELL), r.end - Vector2(CELL * 0.1, 0), Color(0, 0, 0, 0.1), 1.0)
	# the kerb throws a soft shadow onto the soil; the far corners fall into the night
	for i in 5:
		var k := float(i)
		draw_rect(bed.grow(-k * 3.0), Color(0, 0, 0, 0.11), false, 3.0)
	if sel.x >= 0 and R.inside(sel):
		_brackets(_foot_rect(R.anchor(sel)).grow(-3), EMBER)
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
				k = 0.0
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
		var nw: float = m.rocker.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(fs)).x + 16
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
		var lv := QR.lvl(c)
		if lv >= 3:
			var fr := _foot_rect(q)
			base = Vector2(fr.get_center().x, fr.end.y - CELL * 0.1)
			_draw_giant_fx(base, lv, fr)
		if q == drag_from and drag_pos != Vector2.ZERO:
			continue
		var singing: bool = not song.is_empty() and q in song.cells
		if singing:
			base.y -= absf(sin(song_t * 7.0)) * 5.0
		if c.look == "blood":
			draw_circle(base + Vector2(0, -CELL * 0.35), CELL * 0.38, Color("#c2243b", 0.22))
		var keep = m.cv
		m.cv = self
		m.rage = 0.6 if singing else 0.0
		m.sprite_anim = ""
		var sc := CELL / 82.0 * (0.95 + 0.12 * QR.stage(c)) * QR.foot(c) * PLANT_K
		if lv >= 3:
			# giants fill their block (Nero 14:29: Titans 4x4, the rest scaled)
			sc = CELL / 82.0 * maxf(1.55, QR.foot(c) * 0.9)
		var pt: float = pops.get(q, -1.0)
		if pt >= 0.0:
			# a stage-up (or a fresh sowing): a column of light, a ring of sparks, the plant pops
			var u := clampf(pt / 1.8, 0.0, 1.0)
			draw_rect(Rect2(base.x - CELL * 0.32, base.y - CELL * 1.7, CELL * 0.64, CELL * 1.7), Color(1, 0.95, 0.8, 0.32 * (1.0 - u)))
			draw_circle(base + Vector2(0, -CELL * 0.45), CELL * (0.25 + u * 0.9), Color(1, 1, 1, 0.35 * (1.0 - u)))
			for j in 10:
				var an := j * TAU / 10.0 + pt
				draw_circle(base + Vector2(0, -CELL * 0.45) + Vector2.from_angle(an) * CELL * (0.2 + u * 0.8), 3.0, Color(SPECTRE, 1.0 - u))
			sc *= 1.0 + sin(clampf(pt / 0.7, 0.0, 1.0) * PI) * 0.3
		if lv >= 3:
			for j in lv - 2:
				_star(base + Vector2((j - (lv - 3) / 2.0) * 16.0, 6), 7.0, Color("#ffd36a"))
		var plus := int(c.get("plus", 0))
		if plus > 0 and lv < 3:
			var pr0 := _cell_rect(q)
			var ptxt := "+%d" % plus
			var pw: float = m.rocker.get_string_size(ptxt, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(14)).x + 10
			var pbr := Rect2(pr0.end.x - pw - 4, pr0.position.y + 4, pw, 20)
			_plaque(pbr, Color("#ffd36a"))
			_t(pbr.position + Vector2(5, 15), ptxt, m.rocker, 14, Color("#ffd36a"))
		if c.has("fusion") or c.get("graft", "") != "":
			var fr0 := _cell_rect(q)
			var dc := fr0.position + Vector2(14, 14)
			draw_colored_polygon(PackedVector2Array([dc + Vector2(0, -8), dc + Vector2(8, 0), dc + Vector2(0, 8), dc + Vector2(-8, 0)]), LILAC if c.has("fusion") else Color(LILAC, 0.6))
		if c.get("wait", false):
			# ready to change: a slow twinkle over it until its turn comes
			var tw := 0.5 + 0.5 * sin(m.t_total * 3.0 + q.x * 2.0 + q.y)
			var sp := base + Vector2(CELL * 0.28, -CELL * 0.85)
			draw_line(sp + Vector2(-7, 0), sp + Vector2(7, 0), Color(SPECTRE, tw), 2.0)
			draw_line(sp + Vector2(0, -7), sp + Vector2(0, 7), Color(SPECTRE, tw), 2.0)
		var spl: float = splash.get(q, -1.0)
		if spl >= 0.0:
			for j in 6:
				var dv := Vector2.from_angle(-PI / 2.0 + (j - 2.5) * 0.4)
				draw_circle(base + Vector2(0, -CELL * 0.1) + dv * CELL * spl * 0.9 + Vector2(0, spl * spl * CELL * 0.6), 4.0, Color(WATER_COLS.get(WATER_STYLE, WATER_COLS["water"])[0], 1.0 - spl / 1.2))
		_draw_merge_fx(base, c, q, false)
		var gtex: Texture2D = _qtex("tiers/%s_t%d.png" % [c.species, lv]) if lv >= 3 else null
		var hid: String = str(c.fusion) if c.has("fusion") else (c.species + "_" + c.graft if c.get("graft", "") != "" else "")
		if lv >= 3 and hid != "":
			# a hybrid/fusion giant wears its own art, never the base species' ladder; until the art
			# desk paints <id>_t3..t5 it stands as its own final model, scaled to its block
			gtex = _qtex("tiers/%s_t%d.png" % [hid, lv])
			if gtex == null:
				gtex = _qtex("fusions/%s_model.png" % hid)
		var fmod := false
		if gtex == null and lv < 3:
			gtex = _fusion_model(c)
			fmod = gtex != null
		var sq: Array = squish.get(q, [])
		if not sq.is_empty():
			var sv: float = sq[1] * sin(sq[0] * 22.0) * exp(-sq[0] * 5.0)
			draw_set_transform_matrix(Transform2D(0.0, Vector2(1.0 + sv, 1.0 - sv), 0.0, base) * Transform2D(0.0, -base))
		if gtex != null:
			# painted fusion models share the 192 canvas of assets/models (plant ~108 px tall)
			var gw := CELL * (1.7 * (0.9 + 0.1 * QR.stage(c)) * QR.foot(c) * PLANT_K if fmod else QR.foot(c) * 1.15)
			var gh := gw * gtex.get_size().y / gtex.get_size().x
			if not fmod and gh > CELL * QR.foot(c) * 1.3:
				# tall painted giants keep their footprint's height (0.14.5: the standalone God model)
				gh = CELL * QR.foot(c) * 1.3
				gw = gh * gtex.get_size().x / gtex.get_size().y
			draw_texture_rect(gtex, Rect2(base.x - gw / 2.0, base.y - gh, gw, gh), false)
		else:
			m._draw_plant(base, c, sc, 0.0 if m.reduce_motion else sw * 0.05 + sin(m.t_total * 0.9 + q.x * 1.7 + q.y) * 0.04)
		if not sq.is_empty():
			draw_set_transform_matrix(Transform2D())
		m.cv = keep
		m.rage = 0.0
		_draw_merge_fx(base, c, q, true)
		if c.look == "frost":
			for i in 5:
				var a: Vector2 = base + Vector2(-CELL * 0.3 + i * CELL * 0.15, -CELL * 0.7 + (i % 2) * 10)
				draw_line(a + Vector2(-4, 0), a + Vector2(4, 0), Color(0.85, 0.95, 1.0, 0.9), 2.0)
				draw_line(a + Vector2(0, -4), a + Vector2(0, 4), Color(0.85, 0.95, 1.0, 0.9), 2.0)
		# a thin growth line under it: how far to the next stage
		_draw_clues(q, c)
	_draw_twin_hints()

## 10 Dec polish: forged-iron panels instead of flat purple boxes. A dark bevelled plate with a
## lilac inner lip, rivets along the edge and spiked bosses on the corners (same family as the
## thorn-iron gacha cards).
static var UI_SKIN := "iron"   # "iron" (forged, riveted), "glass" (dark glass), "lacquer" (black + gold rules)

func _iron_panel(r: Rect2, accent := LILAC) -> void:
	if UI_SKIN == "glass":
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("#1a1022", 0.86)
		sb.set_corner_radius_all(18)
		sb.shadow_color = Color(0, 0, 0, 0.5)
		sb.shadow_size = 14
		sb.border_color = Color(accent, 0.45)
		sb.set_border_width_all(1)
		draw_style_box(sb, r)
		var hl := StyleBoxFlat.new()
		hl.bg_color = Color(1, 1, 1, 0.05)
		hl.set_corner_radius_all(16)
		draw_style_box(hl, Rect2(r.position + Vector2(3, 3), Vector2(r.size.x - 6, r.size.y * 0.35)))
		return
	if UI_SKIN == "lacquer":
		draw_rect(Rect2(r.position + Vector2(6, 10), r.size), Color(0, 0, 0, 0.5))
		draw_rect(r, Color("#0c080e"))
		var g := Color("#d9b56a")
		draw_rect(r.grow(-5), Color(g, 0.9), false, 2.0)
		draw_rect(r.grow(-10), Color(g, 0.45), false, 1.0)
		for c in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
			var d: Vector2 = (r.get_center() - c).normalized()
			var cp: Vector2 = c + d * 14.0
			draw_colored_polygon(PackedVector2Array([cp + Vector2(0, -9), cp + Vector2(9, 0), cp + Vector2(0, 9), cp + Vector2(-9, 0)]), g)
			draw_colored_polygon(PackedVector2Array([cp + Vector2(0, -4), cp + Vector2(4, 0), cp + Vector2(0, 4), cp + Vector2(-4, 0)]), Color("#0c080e"))
		return
	draw_rect(Rect2(r.position + Vector2(6, 10), r.size), Color(0, 0, 0, 0.45))
	draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
		PackedColorArray([_pc("iron", 0), _pc("iron", 1), _pc("iron", 2), _pc("iron", 3)]))
	var b := 10.0
	var inner := r.grow(-b)
	draw_polygon(PackedVector2Array([inner.position, Vector2(inner.end.x, inner.position.y), inner.end, Vector2(inner.position.x, inner.end.y)]),
		PackedColorArray([_pc("well", 0), _pc("well", 1), _pc("well", 2), _pc("well", 3)]))
	draw_rect(r.grow(-1), _pc("edge"), false, 2.0)
	draw_rect(inner, Color(0, 0, 0, 0.6), false, 3.0)
	draw_rect(inner.grow(-2), Color(accent, 0.55), false, 1.5)
	var n := maxi(2, int(r.size.x / 90.0))
	for i in n + 1:
		var x := r.position.x + 22 + (r.size.x - 44) * i / n
		_rivet(Vector2(x, r.position.y + b * 0.5))
		_rivet(Vector2(x, r.end.y - b * 0.5))
	var nv := maxi(1, int(r.size.y / 90.0))
	for i in nv + 1:
		var y := r.position.y + 22 + (r.size.y - 44) * i / nv
		_rivet(Vector2(r.position.x + b * 0.5, y))
		_rivet(Vector2(r.end.x - b * 0.5, y))
	for c in [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]:
		var d: Vector2 = (r.get_center() - c).normalized()
		var cp: Vector2 = c + d * 8.0
		for j in 3:
			var an := atan2(-d.y, -d.x) + (j - 1) * 0.8
			var tip := cp + Vector2.from_angle(an) * 16.0
			var sd := Vector2.from_angle(an).orthogonal() * 4.0
			draw_colored_polygon(PackedVector2Array([cp + sd, tip, cp - sd]), _pc("well", 3))
		draw_circle(cp, 7.0, _pc("iron", 1))
		draw_arc(cp, 7.0, 0, TAU, 16, Color(accent, 0.9), 1.5)

func _skin_button(r: Rect2, on: bool, enabled: bool) -> void:
	var dim := 1.0 if enabled else 0.45
	match UI_SKIN:
		"glass":
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color(EMBER, 0.85) if on else Color("#2a1a34", 0.8 * dim)
			sb.set_corner_radius_all(int(minf(r.size.y * 0.5, 14.0)))
			sb.border_color = Color(BONE if on else LILAC, 0.5 * dim)
			sb.set_border_width_all(1)
			draw_style_box(sb, r)
		"lacquer":
			draw_rect(r, Color("#d9b56a") if on else Color("#140e16", dim))
			draw_rect(r.grow(-3), Color("#d9b56a", 0.85 * dim), false, 1.5)
		_:
			draw_rect(Rect2(r.position + Vector2(2, 4), r.size), Color(0, 0, 0, 0.45 * dim))
			draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
				PackedColorArray([_pc("btn", 0, dim), _pc("btn", 1, dim), _pc("btn", 2, dim), _pc("btn", 3, dim)]) if not on else
				PackedColorArray([Color("#ffb066"), Color("#ff9a3c"), Color("#c2532a"), Color("#d0602e")]))
			draw_line(r.position + Vector2(3, 2), Vector2(r.end.x - 3, r.position.y + 2), Color(1, 1, 1, 0.18 * dim), 1.5)
			draw_rect(r, Color(0, 0, 0, 0.7 * dim), false, 2.0)
			draw_rect(r.grow(-3), Color(LILAC if not on else BONE, 0.35 * dim), false, 1.0)
			if r.size.x > 60:
				_rivet(Vector2(r.position.x + 8, r.get_center().y))
				_rivet(Vector2(r.end.x - 8, r.get_center().y))

func _iron_bar(r: Rect2) -> void:
	if UI_SKIN == "glass":
		draw_rect(r, Color("#140c1a", 0.82))
		draw_line(Vector2(0, r.end.y), Vector2(r.end.x, r.end.y), Color(LILAC, 0.35), 1.0)
		return
	if UI_SKIN == "lacquer":
		draw_rect(r, Color("#0c080e", 0.96))
		draw_line(Vector2(0, r.end.y - 3), Vector2(r.end.x, r.end.y - 3), Color("#d9b56a", 0.9), 2.0)
		draw_line(Vector2(0, r.end.y + 1), Vector2(r.end.x, r.end.y + 1), Color("#d9b56a", 0.4), 1.0)
		return
	draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
		PackedColorArray([_pc("iron", 1, 0.97), _pc("iron", 1, 0.97), _pc("iron", 2, 0.97), _pc("iron", 2, 0.97)]))
	draw_line(Vector2(0, r.end.y - 1), Vector2(r.end.x, r.end.y - 1), _pc("edge"), 2.0)
	draw_line(Vector2(0, r.end.y + 2), Vector2(r.end.x, r.end.y + 2), Color(0, 0, 0, 0.5), 4.0)
	var x := 30.0
	while x < r.end.x:
		draw_colored_polygon(PackedVector2Array([Vector2(x - 4, r.end.y), Vector2(x + 4, r.end.y), Vector2(x, r.end.y + 9)]), _pc("iron", 0))
		x += 44.0

func _rivet(p: Vector2) -> void:
	draw_circle(p + Vector2(1, 1.5), 3.2, Color(0, 0, 0, 0.5))
	draw_circle(p, 3.2, _pc("rivet"))
	draw_circle(p - Vector2(1, 1), 1.4, Color("#d8cbd9", 0.8))

func _dashed_rect(r: Rect2, c: Color, w: float, dash: float) -> void:
	var pts := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), r.position]
	for i in 4:
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var L := a.distance_to(b)
		var d := (b - a) / L
		var t := 0.0
		while t < L:
			draw_line(a + d * t, a + d * minf(L, t + dash), c, w)
			t += dash * 2.0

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
	var w: float = m.metal.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(fs)).x + 28
	var r := Rect2(c - Vector2(w / 2, 34), Vector2(w, 34))
	r.position.x = clampf(r.position.x, 8, size.x - w - 8)
	var pa := _plot_area()
	r.position.y = clampf(r.position.y, pa.position.y + 4, pa.end.y - 40)
	song_rect = r.grow(18)
	var a := clampf(song_t * 3.0, 0, 1) * clampf((5.0 - song_t) * 2.0, 0, 1)
	if hype < 3:
		_t(Vector2(r.get_center().x, r.end.y + 16), "tap to hype! %s" % ("+" .repeat(hype)), m.rocker, 13, Color(EMBER, a), true)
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

## The card under the plot (portrait) or beside it (landscape): what you touched, in words.
func _draw_card() -> void:
	var r := _card_rect()
	var bp := _qtex_abs("res://assets/battle/ui/plot_bottom_panel_9slice.png")
	if bp != null:
		_nine(bp, r.grow(4), [170, 95, 170, 95], 0.42)
	else:
		_iron_panel(r)
	var x := r.position.x + 18
	var y := r.position.y + 34
	var w := r.size.x - 36
	if ring_ext and ring.x >= 0:
		var cost := R.next_cost()
		var nxt: Vector2i = QR.SIZES[R.tier + 1]
		_t(Vector2(x, y), "Beyond the fence", m.rocker, 22, SPECTRE)
		_wrap(Vector2(x, y + 30), "Move the fence out to %dx%d for %d Mulch (you have %d). One more pond is allowed at the new size. Songs and requests pay Mulch." % [nxt.x, nxt.y, cost, m._mulch()], 16, BONE, w, 4)
		return
	var fb := _fband_at(sel) if sel.x >= 0 else {}
	var c := R.plant(sel) if sel.x >= 0 else {}
	if not c.is_empty():
		var ty := R.ptype(c)
		_t(Vector2(x, y), QR.ladder_name(c), m.rocker, 22, Color("#ffd36a") if QR.lvl(c) >= 3 else SPECTRE)
		if R.feat.market and QR.stage(c) >= 1:
			var ws := "Worth about %d Mulch" % R.price(sel)
			_t(Vector2(r.end.x - 18 - m.body.get_string_size(ws, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(14)).x, y + 26), ws, m.body, 14, Color(EMBER, 0.9))
		_t(Vector2(x, y + 26), "%s · %s%s" % [D.TYPES[ty].name, D.SPECIES[c.species].genre, " · flower" if QR.is_flower(c) else ""], m.body, 15, D.TYPES[ty].tint.lightened(0.3))
		var rt: Dictionary = R.rate(sel)
		var nx := R.to_next(c)
		var line := "Fully grown. It just lives here now."
		if c.get("wait", false):
			line = "Something is about to happen to it. Watch."
		elif QR.lvl(c) >= 3:
			var tr := QR.to_ripe(c)
			line = ("Ripe: merge it with an identical %s." % QR.TIER_NAME[QR.lvl(c)]) if tr <= 0.0 or QR.lvl(c) >= 5 else "Ripens for its next merge in about %s of growth." % _dur(tr / maxf(0.01, rt.rate) * 60.0)
			if QR.lvl(c) >= 5:
				line = "The top of the ladder. Nothing grows higher. Everything near it grows faster."
		elif nx > 0.0:
			var mins := ceili(nx / maxf(0.01, rt.rate))
			line = "%s in about %s." % ["Grows up" if QR.stage(c) == 0 else "Final form", ("%d min" % mins) if mins < 90 else ("%.1f h" % (mins / 60.0))]
		_t(Vector2(x, y + 54), line, m.body, 16, BONE)
		_wrap(Vector2(x, y + 80), "Speed ×%.2f: %s." % [rt.rate, ", ".join(rt.why)], 14, Color(MINT, 0.9), w, 2)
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
		if not fb.is_empty():
			extra = "Plays in %s (%s) while they stand together. Band show watches them as they are." % [QR.band_name(fb.key), QR.band_genre(fb.key)]
		elif QR.lvl(c) < 3 and R.twin(sel).x >= 0:
			var tw := R.plant(R.twin(sel))
			var mp := QR.merge_plus(c, tw)
			extra = ("Merge it with the other %s (drag one onto the other): +%d, past +%d, so it becomes a TITAN!" % [QR.form_name(c), mp, QR.TITAN_AT]) if mp >= QR.TITAN_AT else ("Merge it with the other %s (drag one onto the other): a +%d bud." % [QR.form_name(c), mp])
		elif QR.lvl(c) < 5 and R.twin(sel).x >= 0:
			extra = "An identical giant stands on the plot: once both are ripe, merge them for the next size up."
		elif R.fuse_partner(sel).x >= 0:
			extra = "It can fuse with the %s: drag one onto the other." % QR.form_name(R.plant(R.fuse_partner(sel)))
		if int(c.get("plus", 0)) > 0 and QR.lvl(c) < 3:
			extra = "Carries +%d from its merges (a Titan at +%d). " % [int(c.plus), QR.TITAN_AT] + extra
		if extra != "":
			_wrap(Vector2(x, y + 130), extra, 15, Color(BONE, 0.85), w, 3 if PT else 8)
		return
	if sel.x >= 0 and R.inside(sel):
		var tl: String = R.tiles().get(sel, "soil")
		_t(Vector2(x, y), QR.TILE_NAME[tl], m.rocker, 22, SPECTRE)
		_wrap(Vector2(x, y + 30), QR.TILE_HELP[tl], 16, BONE, w, 3)
		if tl != "pond":
			_wrap(Vector2(x, y + 112), "Sow puts a %s here, free. Seeds picks another." % D.seed_label(seed), 15, Color(MINT, 0.9), w, 2)
		return
	_t(Vector2(x, y), "A garden with no hurry", m.rocker, 22, SPECTRE)
	_wrap(Vector2(x, y + 30), "Tap any square: what you can do there pops up beside it. Pinch (or the round + and −) to zoom, drag to look around. Plants grow by the minute, even while you're away, and nothing here can die.", 16, BONE, w, 5)
	if not PT:
		var yy := y + 190
		_t(Vector2(x, yy), "Over the fence", m.rocker, 18, SPECTRE)
		yy += 28
		for q in R.requests:
			_wrap(Vector2(x, yy), ("✓ " if q.done else "· ") + QR.request_text(q), 14, MINT if q.done else Color(BONE, 0.8), w, 2)
			yy += 44

func _draw_zoom() -> void:
	var a := _plot_area()
	var rad := 30.0 if PT else 24.0
	var cx := a.end.x - rad - 10
	var cy := a.end.y - rad - 10
	if not PT:
		cy = a.end.y + 40.0   # the strip under the plot
	_round(Vector2(cx, cy), rad, "minus", "", "zoom", 0.8, zoom > 1.01)
	_round(Vector2(cx, cy - rad * 2 - 10), rad, "plus", "", "zoom", 1.25, zoom < _zmax() - 0.01)
	if zoom > 1.01 or R.size() != _grid():
		_round(Vector2(cx, cy - rad * 4 - 20), rad, "fit", "", "fit", null)
	# Pull mode toggle: lit (ember ring) while plants can be dragged
	_round(Vector2(cx, cy - rad * 6 - 30), rad, "lift", "", "pull", null, true, _pull_on())
	# auto sow (Nero 11:05): bottom-left, opposite the zoom
	var lx := a.position.x + rad + 10
	if not PT:
		# PC (Nero 19:39 "bottom buttons on a bar and centered"): an iron bar centred under the plot
		var nb := 4 + (2 if AUTO_SOW == "both" else (1 if AUTO_SOW in ["one", "all"] else 0))
		var bw := (nb - 1) * 98.0 + 110.0
		var bar := Rect2(a.get_center().x - bw / 2.0, a.end.y + 2.0, bw, H() - a.end.y - 6.0)
		var hb := _qtex_abs("res://assets/battle/ui/battle_header_bar.png")
		if hb != null:
			_nine(hb, bar, [150, 30, 150, 30], 0.4)
		else:
			_plaque(bar, LILAC, 0.95)
		lx = bar.position.x + 55.0
		cy = a.end.y + 40.0
	var any := not _free_soil().is_empty() and R.has_seed(seed)
	if AUTO_SOW in ["one", "both"]:
		_round(Vector2(lx, cy), rad * 1.15, "sow", "Sow", "autosow", null, any)
	if AUTO_SOW in ["all", "both"]:
		_round(Vector2(lx + ((rad * 3.0 if PT else 98.0) if AUTO_SOW == "both" else 0.0), cy), rad * 1.15, "seeds", "Sow all", "autosow_all", null, any)
	# Nero 14:29: Merge all, Baptise all (holy water), and the seed bag right on the bar
	var step := rad * 3.0 if PT else 98.0   # PC: room for the labels
	var bx := lx + step * (2.0 if AUTO_SOW == "both" else 1.0)
	_round(Vector2(bx, cy), rad * 1.15, "merge_all", "Merge all", "merge_all", null, true)
	_round(Vector2(bx + step, cy), rad * 1.15, "auto_fuse", "Auto fuse", "fuse_all", null, true)
	_round(Vector2(bx + step * 2.0, cy), rad * 1.15, "baptise", "Baptise %d" % R.holy, "baptise_all", null, R.holy > 0)
	var sl := D.seed_label(seed).capitalize()
	var cnt := "" if (R.unlimited or R.dev_seeds) and not "+" in seed else " ×%d" % R.seed_count(seed)
	_round(Vector2(bx + step * 3.0, cy), rad * 1.15, "seeds", (sl.left(8) + "." if sl.length() > 9 else sl) + cnt, "panel", "seeds", true)

## The ring of round actions next to what was touched. Big targets, labels under them.
func _draw_ring() -> void:
	var acts := _ring_actions()
	if acts.is_empty():
		return
	if ACT_STYLE == "bar":
		_draw_act_bar(acts)
		return
	if ACT_STYLE == "menu":
		_draw_act_menu(acts)
		return
	var cell := _cell_center(ring) if ring_ext else _foot_rect(ring).get_center()
	var a := _plot_area()
	var rad := 33.0 if PT else 27.0
	if ACT_STYLE == "flat":
		rad = 32.0 if PT else 26.0
	var k := clampf(ring_t / 0.14, 0.0, 1.0)
	var n := acts.size()
	_brackets((_cell_rect(ring) if ring_ext else _foot_rect(ring)).grow(-3), EMBER, 3.5)
	var pos: Array = []
	if n <= 3:
		# a short arc over (or under) the square
		var dist := CELL * 0.5 * (1 if ring_ext else QR.foot(R.plant(ring))) + rad + 22.0
		var up := cell.y - dist - rad > a.position.y
		var spread := deg_to_rad(42.0 if PT else 46.0)
		for i in n:
			var ang := (-PI / 2.0 if up else PI / 2.0) + (i - (n - 1) / 2.0) * spread
			pos.append(cell + Vector2.from_angle(ang) * dist * (0.6 + 0.4 * k))
	else:
		# a full ring round the square, wide enough that buttons and labels never touch,
		# moved inward as a whole when the square is near an edge
		var dist := maxf(CELL * 0.5 * (1 if ring_ext else QR.foot(R.plant(ring))) + rad + 14.0, (rad + 30.0) / sin(PI / n))
		var c := cell
		c.x = clampf(c.x, a.position.x + dist + rad, a.end.x - dist - rad)
		c.y = clampf(c.y, a.position.y + dist + rad, a.end.y - dist - rad - 24)
		if c.distance_to(cell) > 2.0:
			draw_line(c, cell, Color(EMBER, 0.6), 3.0)
		draw_circle(c, dist * 0.35, Color(INK, 0.35))
		for i in n:
			var ang := -PI / 2.0 + i * TAU / n
			pos.append(c + Vector2.from_angle(ang) * dist * (0.6 + 0.4 * k))
	for i in n:
		var p: Vector2 = pos[i]
		p.x = clampf(p.x, rad + 6, size.x - rad - 6)
		p.y = clampf(p.y, a.position.y + rad, a.end.y - rad - 24)
		var ac: Array = acts[i]
		if ACT_STYLE == "flat":
			_flat_round(p, rad * (0.7 + 0.3 * k), ac[2], ac[1], ac[0], ac[3], ac[0] == "lift" and dig_armed == ring)
		else:
			_round(p, rad * (0.7 + 0.3 * k), ac[2], ac[1], "ring", ac[0], ac[3], ac[0] == "lift" and dig_armed == ring)

## A round button: icon inside (a painted one from assets/quiet/ui when it exists), label under it.
func _round(c: Vector2, rad: float, icon: String, label: String, action: String, arg = null, hot := true, on := false) -> void:
	var tex: Texture2D = _qtex("ui/icon_%s.png" % icon)
	var col := INK if on else (BONE if hot else Color(BONE, 0.4))
	if tex != null:
		# the art desk's painted medallions carry their own rim
		draw_circle(c + Vector2(0, rad * 0.1), rad * 1.02, Color(0, 0, 0, 0.45))
		draw_texture_rect(tex, Rect2(c - Vector2(rad, rad) * 1.08, Vector2(rad, rad) * 2.16), false, Color(1, 1, 1, 1.0 if hot else 0.45))
		if on:
			draw_arc(c, rad * 1.06, 0, TAU, 48, Color(EMBER, 0.95), 3.0)
	else:
		_medallion(c, rad, on, hot)
		_icon(icon, c + Vector2(1, 1.5), rad * 0.5, Color(0, 0, 0, 0.5))
		_icon(icon, c, rad * 0.5, col)
	var hit := Rect2(c - Vector2(rad, rad), Vector2(rad, rad) * 2)
	if label != "":
		var fs := 16 if PT else 14
		var lw: float = m.rocker.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(fs)).x + 16
		var lr := Rect2(c.x - lw / 2, c.y + rad + 4, lw, fs + 10)
		_plaque(lr, LILAC, 1.0 if hot else 0.5)
		_t(lr.position + Vector2(8, fs + 2), label, m.rocker, fs, BONE if hot else Color(BONE, 0.45))
		hit = hit.merge(lr)
	if hot:
		btns.append([hit, action, arg])

var _qtex_cache := {}
## A painted Quiet Plot asset from res://assets/quiet/ (null until the art desk delivers it).
## A painted nine-slice (art desk battle-ui set, 14 Dec): corners at sc of their painted size,
## edges and middle stretch. mg = [left, top, right, bottom] in source pixels.
func _nine(t: Texture2D, r: Rect2, mg: Array, sc: float, mod := Color.WHITE) -> void:
	var ts := t.get_size()
	var sx := [0.0, mg[0], ts.x - mg[2], ts.x]
	var sy := [0.0, mg[1], ts.y - mg[3], ts.y]
	var dl := minf(mg[0] * sc, r.size.x * 0.45)
	var dr := minf(mg[2] * sc, r.size.x * 0.45)
	var dt := minf(mg[1] * sc, r.size.y * 0.45)
	var db := minf(mg[3] * sc, r.size.y * 0.45)
	var dx := [r.position.x, r.position.x + dl, r.end.x - dr, r.end.x]
	var dy := [r.position.y, r.position.y + dt, r.end.y - db, r.end.y]
	for j in 3:
		for i in 3:
			var src := Rect2(sx[i], sy[j], sx[i + 1] - sx[i], sy[j + 1] - sy[j])
			var dst := Rect2(dx[i], dy[j], dx[i + 1] - dx[i], dy[j + 1] - dy[j])
			if dst.size.x > 0.5 and dst.size.y > 0.5:
				draw_texture_rect_region(t, dst, src, mod)

func _qtex(rel: String) -> Texture2D:
	if not _qtex_cache.has(rel):
		var p := "res://assets/quiet/" + rel
		_qtex_cache[rel] = load(p) if ResourceLoader.exists(p) else null
	return _qtex_cache[rel]

## Code-drawn icons until the painted ones land.
func _icon(k: String, c: Vector2, s: float, col: Color) -> void:
	var w := maxf(2.5, s * 0.2)
	match k:
		"back":
			draw_polyline(PackedVector2Array([c + Vector2(s * 0.3, -s * 0.75), c + Vector2(-s * 0.45, 0), c + Vector2(s * 0.3, s * 0.75)]), col, w * 1.3)
		"fence":
			for i in 3:
				var fx := c.x - s * 0.7 + i * s * 0.7
				draw_colored_polygon(PackedVector2Array([Vector2(fx - s * 0.18, c.y + s * 0.85), Vector2(fx - s * 0.18, c.y - s * 0.5), Vector2(fx, c.y - s * 0.85), Vector2(fx + s * 0.18, c.y - s * 0.5), Vector2(fx + s * 0.18, c.y + s * 0.85)]), col)
			draw_line(c + Vector2(-s, -s * 0.2), c + Vector2(s, -s * 0.2), col, w)
			draw_line(c + Vector2(-s, s * 0.45), c + Vector2(s, s * 0.45), col, w)
		"book":
			draw_rect(Rect2(c - Vector2(s * 0.8, s * 0.85), Vector2(s * 1.6, s * 1.7)), col, false, w)
			draw_line(c + Vector2(-s * 0.45, -s * 0.85), c + Vector2(-s * 0.45, s * 0.85), col, w)
			draw_line(c + Vector2(-s * 0.1, -s * 0.3), c + Vector2(s * 0.5, -s * 0.3), col, w * 0.7)
		"more":
			for i in 3:
				draw_circle(c + Vector2((i - 1) * s * 0.7, 0), s * 0.2, col)
		"water":
			draw_circle(c + Vector2(0, s * 0.3), s * 0.55, col)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -s * 0.95), c + Vector2(s * 0.5, s * 0.1), c + Vector2(-s * 0.5, s * 0.1)]), col)
		"perform":
			_note(c + Vector2(-s * 0.3, s * 0.55), s * 0.4, col)
		"band":
			_note(c + Vector2(-s * 0.75, s * 0.55), s * 0.34, col, true)
		"lift":
			draw_line(c + Vector2(s * 0.6, -s * 0.9), c + Vector2(-s * 0.1, s * 0.1), col, w)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 0.05, -s * 0.05), c + Vector2(s * 0.15, s * 0.25), c + Vector2(-s * 0.45, s * 0.95), c + Vector2(-s * 0.85, s * 0.55)]), col)
		"fill":
			var pts := PackedVector2Array()
			for i in 13:
				var an := PI + i * PI / 12.0
				pts.append(c + Vector2(cos(an) * s * 0.9, s * 0.5 + sin(an) * s * 0.9))
			draw_colored_polygon(pts, col)
		"sow":
			draw_set_transform(c + Vector2(0, s * 0.35), -0.5, Vector2(1, 0.6))
			draw_circle(Vector2.ZERO, s * 0.45, col)
			draw_set_transform(Vector2.ZERO)
			draw_line(c + Vector2(0, s * 0.1), c + Vector2(0, -s * 0.6), col, w)
			draw_colored_polygon(_oval(c + Vector2(s * 0.3, -s * 0.65), s * 0.3, s * 0.15), col)
		"seeds":
			for i in 3:
				var at := c + Vector2((i - 1) * s * 0.65, (i % 2) * s * 0.35 - s * 0.1)
				draw_set_transform(at, -0.5 + i * 0.4, Vector2(1, 0.6))
				draw_circle(Vector2.ZERO, s * 0.32, col)
				draw_set_transform(Vector2.ZERO)
		"pond":
			draw_polyline(_oval(c, s * 0.9, s * 0.45) + PackedVector2Array([c + Vector2(s * 0.9, 0)]), col, w)
			draw_polyline(_oval(c, s * 0.45, s * 0.2) + PackedVector2Array([c + Vector2(s * 0.45, 0)]), col, w * 0.7)
		"extend":
			for d in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
				var tip: Vector2 = c + d * s * 0.85
				draw_line(c + d * s * 0.2, tip, col, w)
				draw_line(tip, tip - Vector2(d.x * s * 0.4, 0), col, w)
				draw_line(tip, tip - Vector2(0, d.y * s * 0.4), col, w)
		"plus":
			draw_line(c + Vector2(-s * 0.7, 0), c + Vector2(s * 0.7, 0), col, w * 1.2)
			draw_line(c + Vector2(0, -s * 0.7), c + Vector2(0, s * 0.7), col, w * 1.2)
		"minus":
			draw_line(c + Vector2(-s * 0.7, 0), c + Vector2(s * 0.7, 0), col, w * 1.2)
		"feed":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 0.8, -s * 0.2), c + Vector2(s * 0.8, -s * 0.2), c + Vector2(s * 0.55, s * 0.85), c + Vector2(-s * 0.55, s * 0.85)]), col)
			draw_circle(c + Vector2(-s * 0.3, -s * 0.4), s * 0.25, col)
			draw_circle(c + Vector2(s * 0.2, -s * 0.5), s * 0.3, col)
		"fit":
			for d in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
				var cn: Vector2 = c + d * s * 0.75
				draw_line(cn, cn - Vector2(d.x * s * 0.5, 0), col, w)
				draw_line(cn, cn - Vector2(0, d.y * s * 0.5), col, w)
		"market":
			draw_circle(c + Vector2(0, s * 0.1), s * 0.75, col)
			draw_circle(c + Vector2(0, s * 0.1), s * 0.5, Color(INK, 0.6))
			_t(c + Vector2(0, s * 0.45), "M", m.rocker, int(s * 1.0), col, true)
		"battle":
			for j in 2:
				var o := Vector2(-s * 0.28 + j * s * 0.5, j * s * 0.1)
				var pts := PackedVector2Array()
				var rot := -0.25 + j * 0.45
				for v in [Vector2(-0.38, -0.55), Vector2(0.38, -0.55), Vector2(0.38, 0.55), Vector2(-0.38, 0.55), Vector2(-0.38, -0.55)]:
					pts.append(c + o + (v * s * 1.5).rotated(rot))
				draw_colored_polygon(pts.slice(0, 4), Color(0.1, 0.05, 0.12, 0.9))
				draw_polyline(pts, col, w)
			_star(c + Vector2(s * 0.22, s * 0.1), s * 0.3, col)
		"wardrobe":
			# a coat hanger
			draw_arc(c + Vector2(0, -s * 0.55), s * 0.18, PI, TAU * 1.15, 10, col, w)
			draw_line(c + Vector2(0, -s * 0.37), c + Vector2(0, -s * 0.2), col, w)
			draw_polyline(PackedVector2Array([c + Vector2(-s * 0.85, s * 0.45), c + Vector2(0, -s * 0.2), c + Vector2(s * 0.85, s * 0.45), c + Vector2(-s * 0.85, s * 0.45)]), col, w)
		"lock", "unlock":
			var bw := s * 0.9
			draw_rect(Rect2(c + Vector2(-bw / 2, -s * 0.1), Vector2(bw, s * 0.8)), col)
			var sh := c + Vector2(0, -s * 0.1)
			draw_arc(sh + (Vector2(s * 0.22, 0) if k == "unlock" else Vector2.ZERO), s * 0.3, PI, TAU if k == "lock" else TAU * 0.92, 16, col, w)
		"merge":
			draw_line(c + Vector2(-s * 0.9, -s * 0.7), c + Vector2(0, 0), col, w)
			draw_line(c + Vector2(s * 0.9, -s * 0.7), c + Vector2(0, 0), col, w)
			draw_line(c, c + Vector2(0, s * 0.5), col, w)
			_star(c + Vector2(0, s * 0.6), s * 0.45, col)
		"look":
			draw_colored_polygon(_oval(c, s * 0.95, s * 0.5), col)
			draw_circle(c, s * 0.38, Color(INK, 0.9))
			draw_circle(c, s * 0.16, col)
		"stop":
			draw_rect(Rect2(c - Vector2(s, s) * 0.6, Vector2(s, s) * 1.2), col)
		"next":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 0.6, -s * 0.7), c + Vector2(s * 0.3, 0), c + Vector2(-s * 0.6, s * 0.7)]), col)
			draw_line(c + Vector2(s * 0.55, -s * 0.7), c + Vector2(s * 0.55, s * 0.7), col, w)
		_:
			draw_circle(c, s * 0.4, col)


func _draw_panel() -> void:
	if not solo_settings:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.55))
	var pr := Rect2(24, 140, 672, 900) if PT else Rect2(200, 40, 880, 640)
	if solo_settings:
		# its own screen: the panel takes (nearly) the whole screen, rows grow
		pr = Rect2(10, 14, size.x - 20, H() - 28) if PT else Rect2(30, 8, size.x - 60, H() - 16)
	elif panel == "tree":
		pr = Rect2(10, 108, 700, 1160) if PT else Rect2(60, 20, 1160, 680)
	elif panel == "settings":
		pr = Rect2(14, 96, 692, 1120) if PT else Rect2(90, 10, 1100, 700)
	_iron_panel(pr)
	var x := pr.position.x + 24
	var y := pr.position.y + 56
	var w := pr.size.x - 48
	if panel in ["stories", "paths", "achievements"]:
		# the Journal: three tabs on one book
		var tabs := [["stories", "Stories"], ["paths", "Your paths"], ["achievements", "Achievements"]]
		var tw2 := minf(200.0, (pr.size.x - 40) / 3.0)
		for i in tabs.size():
			var tr := Rect2(pr.position.x + 20 + i * (tw2 + 6), pr.position.y - 46, tw2, 50)
			_button(tr, tabs[i][1], "panel", tabs[i][0], panel == tabs[i][0], true, 17)
	match panel:
		"letter":
			_t(Vector2(x, y), "FAN MAIL", m.metal, 34, SPECTRE)
			if letter.size() >= 2:
				var who: String = str(letter[0])
				var names := {"grimgor": "Grimgor the Hoarder", "vex": "Sister Vex"}
				_t(Vector2(x, y + 32), "From " + names.get(who, who.capitalize()), m.rocker, 18, EMBER)
				_wrap(Vector2(x, y + 70), str(letter[1]), 18, BONE, w)
			_t(Vector2(x, pr.end.y - 110), "+1 Mulch for reading it.", m.body, 15, MINT)
			_button(Rect2(pr.end.x - 200, pr.end.y - 84, 176, 64), "Close", "close_panel", null, false, true, 20)
		"market":
			_draw_market(pr)
		"seeds":
			_draw_seeds(pr)
		"more":
			# 10 Dec (Nero 10:44): icons, and far fewer choices. Six tiles; help, dev and the
			# title moved into Settings, stories/paths/achievements into the Journal.
			_t(Vector2(x, y), "MORE", m.metal, 34, SPECTRE)
			var it := [["songbook", "Songbook", "panel", "songs"], ["journal", "Journal", "panel", "stories"], ["tree", "Fusion Tree", "panel", "tree"],
				["merch", "Merch Stand", "merch", null], ["wardrobe", "Plant Skins", "wardrobe", null], ["friends", "Friends", "panel", "friends"], ["settings", "Settings", "panel", "settings"]]
			if R.feat.market:
				it.insert(4, ["sell", "Market", "market", null])
			if R.feat.bands:
				it.insert(3, ["band", "Band Book", "panel", "book"])
			var cols := 3 if PT or it.size() <= 6 else 4
			var tw := (w - 16.0 * (cols - 1)) / cols
			var th := tw * 1.08
			for i in it.size():
				_menu_tile(Rect2(x + (i % cols) * (tw + 16), y + 30 + (i / cols) * (th + 16), tw, th), it[i][0], it[i][1], it[i][2], it[i][3])
			_close_btn(pr)
		"book":
			_draw_book(pr)
		"dev":
			_t(Vector2(x, y), "DEV TOOLS", m.metal, 34, SPECTRE)
			_wrap(Vector2(x, y + 30), "For testing (Nero 13:24). Skipping time works like being away: plants grow, flowers breed, requests pile up; the weather holds still.", 14, Color(BONE, 0.8), w)
			var skips := [[600, "+10 min"], [3600, "+1 hour"], [6 * 3600, "+6 hours"], [86400, "+1 day"], [7 * 86400, "+1 week"]]
			for i in skips.size():
				_button(Rect2(x + (i % 3) * ((w - 16) / 3 + 8), y + 90 + (i / 3) * 70, (w - 16) / 3, 58), skips[i][1], "dev_skip", skips[i][0], false, true, 20)
			var more := [["dev_seeds", "Seeds: " + ("unlimited" if R.dev_seeds else "limited")], ["dev_weather", "Next weather"], ["dev_song", "Sing now"], ["dev_mulch", "+50 Mulch"], ["dev_ripen", "Ripen giants"], ["dev_request", "New request"], ["dev_classic", "Classic year: " + ("shown" if m.save.get("dev_classic", false) else "hidden")], ["dev_later", "Later systems: " + ("on" if R.feat.bands else "off")], ["dev_plus", "Bud +30"], ["dev_reset", "Reset plot"]]
			for i in more.size():
				_button(Rect2(x + (i % 3) * ((w - 16) / 3 + 8), y + 250 + (i / 3) * 70, (w - 16) / 3, 58), more[i][1], more[i][0], null, false, true, 18)
			_button(Rect2(pr.end.x - 200, pr.end.y - 76, 176, 56), "Close", "close_panel")
		"achievements":
			_draw_achievements(pr)
		"songs":
			_draw_songs(pr)
		"tree":
			_draw_tree(pr)
		"paths":
			_draw_paths(pr)
		"stories":
			_draw_stories(pr)
		"story":
			_draw_story(pr)
		"friends":
			_draw_friends(pr)
		"settings":
			_draw_settings(pr)
		"help":
			_draw_manual(pr)
		"away":
			_t(Vector2(x, y), "WHILE YOU WERE AWAY", m.metal, 34, SPECTRE)
			var yy := y + 44
			for s in away_lines:
				yy += _wrap(Vector2(x, yy), s, 18, BONE, w) + 12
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
				_t(cr.position + Vector2(cr.size.x - 14 - m.rocker.get_string_size("+%d Mulch" % q.reward, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(16)).x, 26), "+%d Mulch" % q.reward, m.rocker, 16, MINT)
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

## Giants glow: a Titan a gold ring, a Colossus orbiting embers, a God a halo, cracks and lightning.
func _draw_giant_fx(base: Vector2, lv: int, fr: Rect2) -> void:
	var t: float = m.t_total
	var cen := Vector2(fr.get_center().x, fr.get_center().y)
	draw_colored_polygon(_oval(Vector2(base.x, base.y - 4), fr.size.x * 0.45, CELL * 0.18), Color(0, 0, 0, 0.35))
	draw_arc(Vector2(base.x, base.y - 4), fr.size.x * 0.46, 0, TAU, 48, Color("#ffd36a", 0.35 + 0.15 * sin(t * 2.0)), 3.0)
	if lv >= 4:
		for i in 8:
			var a := t * 0.7 + i * TAU / 8.0
			draw_circle(cen + Vector2(cos(a) * fr.size.x * 0.48, sin(a) * fr.size.y * 0.3), 4.0, Color(EMBER, 0.8))
	if lv >= 5:
		draw_arc(cen - Vector2(0, fr.size.y * 0.42), fr.size.x * 0.22, PI, TAU, 32, Color("#fff2b0", 0.8), 5.0)
		for i in 5:
			var a0 := i * TAU / 5.0 + 0.3
			draw_polyline(PackedVector2Array([Vector2(base.x, base.y - 2), Vector2(base.x, base.y - 2) + Vector2.from_angle(a0) * fr.size.x * 0.2, Vector2(base.x, base.y - 2) + Vector2.from_angle(a0 + 0.3) * fr.size.x * 0.4]), Color("#2a0f14", 0.8), 3.0)
		if fmod(t, 6.0) < 0.15:
			var lx := fr.position.x + fmod(t * 97.0, fr.size.x)
			draw_polyline(PackedVector2Array([Vector2(lx, fr.position.y - 40), Vector2(lx + 14, fr.position.y + 20), Vector2(lx - 6, fr.position.y + 50), Vector2(lx + 10, cen.y)]), Color(1, 1, 0.85, 0.9), 4.0)

## A short buzz on phones (Settings: haptics off, or reduce motion).
func _buzz(ms: int) -> void:
	if m.save.get("haptics_off", false) or not OS.has_feature("mobile"):
		return
	Input.vibrate_handheld(ms)

## Idle life: a few fireflies drift over the plot, brighter at night. Calm, never clickable.
func _draw_fireflies() -> void:
	if m.reduce_motion or not panel.is_empty():
		return
	var a := _plot_area()
	var tt: float = m.t_total
	for i in 9:
		var ph := i * 1.7
		var p := a.position + Vector2(fmod(i * 0.37 + tt * 0.013 * (1 + i % 3), 1.0) * a.size.x, fmod(i * 0.61 + sin(tt * 0.2 + ph) * 0.05, 1.0) * a.size.y * 0.8 + a.size.y * 0.1)
		p += Vector2(sin(tt * 0.9 + ph) * 18.0, cos(tt * 0.7 + ph * 1.3) * 12.0)
		var lit := 0.5 + 0.5 * sin(tt * 2.2 + ph * 2.0)
		draw_circle(p, 9.0, Color(1.0, 0.92, 0.5, 0.10 * lit))
		draw_circle(p, 4.0, Color(1.0, 0.95, 0.6, 0.25 * lit))
		draw_circle(p, 1.8, Color(1, 1, 0.85, 0.75 * lit))

func _draw_drag() -> void:
	if drag_from.x < 0 or drag_pos == Vector2.ZERO:
		return
	var c := R.plant(drag_from)
	if c.is_empty():
		return
	var over := _cell_at(drag_pos)
	if over.x >= 0:
		var oa := R.anchor(over)
		var ok := R.can_merge(oa, drag_from) == "ok"
		var fz := not ok and R.can_fuse(oa, drag_from) == "ok"
		if fz:
			draw_rect(_foot_rect(oa), Color(LILAC, 0.95), false, 4.0)
			_t(_foot_rect(oa).get_center() - Vector2(0, CELL * 0.6), "FUSE!", m.metal, 22, LILAC, true)
		var free := R.is_free(over) and QR.foot(c) == 1
		draw_rect(_foot_rect(oa) if not R.plant(oa).is_empty() else _cell_rect(over), Color(MINT, 0.9) if ok else (Color(LILAC, 0.8) if free else Color("#c2243b", 0.6)), false, 4.0)
		if ok:
			_t(_foot_rect(oa).get_center() - Vector2(0, CELL * 0.6), "MERGE!", m.metal, 22, EMBER, true)
	# it does not want to go (Nero 11:20): it thrashes, kicks its roots and sheds bits as you carry it
	var tt: float = m.t_total
	var fb := drag_pos + Vector2(0, CELL * 0.3)
	# merge snap (feel pass): over a twin it can merge or fuse with, the carried plant leans into it
	var snap := Vector2i(-1, -1)
	if over.x >= 0:
		var oa2 := R.anchor(over)
		if R.can_merge(oa2, drag_from) == "ok" or R.can_fuse(oa2, drag_from) == "ok":
			snap = oa2
			fb = fb.lerp(_plant_base(oa2), 0.55)
	if snap != snap_q:
		snap_q = snap
		if snap.x >= 0:
			_buzz(12)
	var jit := Vector2(sin(tt * 37.0) * 3.0, cos(tt * 29.0) * 2.0) * (0.0 if m.reduce_motion else 1.0)
	var rot := (sin(tt * 13.0) * 0.28 + sin(tt * 31.0) * 0.08) * (0.0 if m.reduce_motion else 1.0)
	var sq := 0.12 * sin(tt * 18.0)
	var piv := fb + jit
	# 13 Dec (art desk lift set): plain plants swap to their painted lift pose (roots, clods, outrage);
	# hybrids, fusions and skinned plants hang the painted root ball under their own model
	var lt := _lift_tex(c)
	var keep = m.cv
	m.cv = self
	m.rage = 1.0
	draw_set_transform_matrix(Transform2D(rot, Vector2(1.0 + sq, 1.0 - sq), 0.0, piv) * Transform2D(0.0, -fb))
	if lt == null:
		var ro := _qtex("lift/roots_overlay_hi.png")
		if ro != null:
			var rw := CELL * 0.62
			var rh := rw * ro.get_size().y / ro.get_size().x
			draw_texture_rect(ro, Rect2(fb + Vector2(-rw / 2.0, -rh * 0.12), Vector2(rw, rh)), false)
	m.lift_tex = lt
	m._draw_plant(fb, c, CELL / 82.0 * 1.1, 0.0)
	m.lift_tex = null
	draw_set_transform_matrix(Transform2D())
	m.rage = 0.0
	m.cv = keep
	if not m.reduce_motion and randf() < 0.25:
		_emit(piv + Vector2(randf_range(-1, 1) * CELL * 0.2, -CELL * 0.4), 1, "chunk", _sap(c), 160, 120, 0.8, 0.8)
	if not m.reduce_motion and randf() < 0.3:
		_emit(piv + Vector2(0, -CELL * 0.5), 1, "drop", [Color("#d6ecff")], 120, 160, 0.6, 0.5)

func _lift_tex(c: Dictionary) -> CanvasTexture:
	if c.has("fusion") or str(c.get("graft", "")) != "" or QR.lvl(c) < 1 or QR.lvl(c) >= 3 or m.skin_for(c) != "" or QR.is_flower(c):   # seedlings keep their small body + the root ball
		return null
	return m._paint("res://assets/quiet/lift/%s_lift.png" % str(c.species))

func _drop(p: Vector2) -> void:
	var from := drag_from
	drag_from = Vector2i(-1, -1)
	last_drop = drag_pos + Vector2(0, CELL * 0.3)
	drag_pos = Vector2.ZERO
	var over := _cell_at(p)
	if over.x < 0 or from.x < 0:
		return
	var oa := R.anchor(over)
	if oa == from:
		return
	if not R.plant(oa).is_empty():
		if QR.ident(R.plant(oa)) == QR.ident(R.plant(from)):
			_do_merge(oa, from)
		else:
			_do_fuse(oa, from)
		return
	if R.move(from, over):
		sel = over
		pops[over] = 0.0
		m._sfx("chord")
		_save()
	elif QR.foot(R.plant(from)) > 1:
		_toast("Giants that big don't move. They have roots in the underworld.")
	else:
		_toast("It can only move onto free soil.")

func _star(c: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2.0 + i * PI / 5.0
		pts.append(c + Vector2.from_angle(a) * (r if i % 2 == 0 else r * 0.45))
	draw_colored_polygon(pts, col)

func _offer(tr: String) -> int:
	if haggled.has(tr):
		return haggled[tr]
	for o in R.quotes(market_q):
		if o.id == tr:
			return o.pay
	return 0

## Market day at the fence: three traders quote for the plant you brought, and the price board.
func _draw_market(pr: Rect2) -> void:
	var x := pr.position.x + 24
	var y := pr.position.y + 52
	var w := pr.size.x - 48
	_t(Vector2(x, y), "MARKET DAY", m.metal, 34, SPECTRE)
	_t(Vector2(x, y + 26), "Prices drift every few minutes and lean back to normal. Selling one lowers its price a little.", m.body, 13, Color(BONE, 0.8))
	var yy := y + 44
	var c := R.plant(market_q) if market_q.x >= 0 else {}
	if not c.is_empty() and QR.stage(c) >= 1:
		var keep = m.cv
		m.cv = self
		m.rage = 0.0
		m.sprite_anim = ""
		m._draw_plant(Vector2(x + 60, yy + 118), c, 1.5, sin(m.t_total) * 0.04)
		m.cv = keep
		_t(Vector2(x + 140, yy + 30), QR.form_name(c) + " " + "★".repeat(int(c.get("stars", 0))), m.rocker, 20, SPECTRE)
		_t(Vector2(x + 140, yy + 56), "Market price %d Mulch" % R.price(market_q), m.body, 15, EMBER)
		_wrap(Vector2(x + 140, yy + 80), "Each trader has tastes. Haggle once: one who likes it adds a fifth, one who doesn't just says no.", 13, Color(BONE, 0.75), w - 140, 3)
		yy += 140
		var qs := R.quotes(market_q)
		var ch := 128.0 if PT else 112.0
		for i in qs.size():
			var o: Dictionary = qs[i]
			var tr: Dictionary = QR.TRADERS[o.id]
			var cr := Rect2(x, yy, w, ch)
			draw_rect(cr, Color(INK, 0.92))
			draw_rect(cr, Color(MINT, 0.8) if o.likes else Color(LILAC, 0.4), false, 2.0)
			_trader(cr.position + Vector2(48, ch / 2.0 + 6), o.id, 30.0)
			_t(cr.position + Vector2(96, 26), tr.name + ("  ♥ likes this" if o.likes else ""), m.rocker, 16, EMBER if o.likes else SPECTRE)
			var said: String = market_line.get(o.id, tr.hi[(market_q.x * 3 + market_q.y + i) % tr.hi.size()])
			_wrap(cr.position + Vector2(96, 50), "\"%s\"" % said, 14, BONE, cr.size.x - 96 - 190, 3)
			var off := _offer(o.id)
			_button(Rect2(cr.end.x - 182, cr.position.y + 12, 168, 54), "Sell · %d" % off, "sell_to", o.id, true, true, 20)
			_button(Rect2(cr.end.x - 182, cr.position.y + 72, 168, 44 if PT else 34), "Haggle", "haggle", o.id, false, not haggled.has(o.id), 16)
			yy += ch + 10
	else:
		_wrap(Vector2(x, yy + 20), "Bring a grown plant: tap it on the plot, then Sell. Two grown plants of one kind touching can Merge into one with a star instead: it sings for more and sells for more.", 16, BONE, w, 4)
		yy += 110
	# the price board
	_t(Vector2(x, yy + 22), "Today's moods at the fence", m.rocker, 17, SPECTRE)
	yy += 34
	var cols := 2 if PT else 3
	var cw := (w - (cols - 1) * 10) / cols
	for i in D.SPECIES_ORDER.size():
		var sp: String = D.SPECIES_ORDER[i]
		var mood: float = R.market.get(sp, 1.0)
		var prev: float = R.market_prev.get(sp, mood)
		var rr := Rect2(x + (i % cols) * (cw + 10), yy + (i / cols) * 30, cw, 26)
		if rr.end.y > pr.end.y - 90:
			break
		var arrow := "▲" if mood > prev + 0.005 else ("▼" if mood < prev - 0.005 else "·")
		_t(rr.position + Vector2(4, 19), D.SPECIES[sp].common.capitalize(), m.body, 14, BONE)
		var ms := "%d%% %s" % [roundi(mood * 100.0), arrow]
		_t(Vector2(rr.end.x - 8 - m.body.get_string_size(ms, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(14)).x, rr.position.y + 19), ms, m.body, 14, MINT if mood >= 1.0 else Color("#ff8a8a"))
	_button(Rect2(pr.end.x - 200, pr.end.y - 84, 176, 64), "Close", "close_panel", null, false, true, 20)

## A trader's face: the painted portrait from assets/quiet/market/ when it lands, else horns and a skull.
func _trader(c: Vector2, id: String, r: float) -> void:
	var tex: Texture2D = _qtex("market/trader_%s.png" % id)
	if tex != null:
		draw_texture_rect(tex, Rect2(c - Vector2(r, r) * 1.3, Vector2(r, r) * 2.6), false)
		return
	var col := Color(QR.TRADERS[id].col)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.6, -r * 0.5), c + Vector2(-r * 1.2, -r * 1.4), c + Vector2(-r * 0.2, -r * 0.8)]), BONE.darkened(0.2))
	draw_colored_polygon(PackedVector2Array([c + Vector2(r * 0.6, -r * 0.5), c + Vector2(r * 1.2, -r * 1.4), c + Vector2(r * 0.2, -r * 0.8)]), BONE.darkened(0.2))
	draw_circle(c, r * 0.85, BONE)
	draw_circle(c + Vector2(-r * 0.3, -r * 0.05), r * 0.2, INK)
	draw_circle(c + Vector2(r * 0.3, -r * 0.05), r * 0.2, INK)
	draw_rect(Rect2(c + Vector2(-r * 0.3, r * 0.35), Vector2(r * 0.6, r * 0.12)), INK)
	draw_rect(Rect2(c + Vector2(-r, r * 0.8), Vector2(r * 2, r * 0.5)), col)

## The seed picker: big cards with the seedling drawn, a tap sows it on the square you touched.
func _draw_seeds(pr: Rect2) -> void:
	var x := pr.position.x + 24
	var y := pr.position.y + 52
	var w := pr.size.x - 48
	_t(Vector2(x, y), "SEEDS", m.metal, 34, SPECTRE)
	var unl := R.unlimited or R.dev_seeds
	_wrap(Vector2(x, y + 22), "Unlimited (%s)." % ("dev mode" if R.dev_seeds else "the greenhouse is open") if unl else "Seed packets are 3★ at the Merch Stand (3 seeds each, or take one directly). Requests pay 2 seeds, a sale 1, a lifted seedling gives its seed back. Hybrids come from your flowers.", 13, Color(BONE, 0.8), w, 3)
	var ss := _seeds()
	var cols := 3 if PT else 5
	var cw := (w - (cols - 1) * 12) / cols
	var ch := 150.0 if PT else 128.0
	var keep = m.cv
	for i in ss.size():
		var k: String = ss[i]
		var cr := Rect2(x + (i % cols) * (cw + 12), y + 62 + (i / cols) * (ch + 12), cw, ch)
		var have := R.has_seed(k)
		if cr.end.y > pr.end.y - 96:
			break
		var on := k == seed
		var st := _qtex_abs("res://assets/battle/ui/seed_tile%s.png" % ("_selected" if on else ""))
		if st != null:
			_nine(st, cr.grow(3), [40, 40, 40, 40], 0.5)
		else:
			draw_rect(cr, Color(EMBER, 0.25) if on else Color(INK, 0.92))
			draw_rect(cr, EMBER if on else Color(LILAC, 0.5), false, 2.0)
		m.cv = self
		m.rage = 0.0
		m.sprite_anim = ""
		m._draw_plant(cr.position + Vector2(cw / 2.0, ch - 40), QR.new_plant(k), 1.15, 0.0)
		m.cv = keep
		var lbl := D.seed_label(k).capitalize() + ("" if unl and not "+" in k else " ×%d" % R.seed_count(k))
		if not have:
			draw_rect(cr.grow(-2), Color(0, 0, 0, 0.55))
		var fs := 16
		while fs > 11 and m.rocker.get_string_size(lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(fs)).x > cw - 10:
			fs -= 1
		_t(Vector2(cr.get_center().x, cr.end.y - 12), lbl, m.rocker, fs, BONE if have else Color(BONE, 0.45), true)
		btns.append([cr, "seed", k])
	_button(Rect2(x, pr.end.y - 84, 260, 64), "Merch Stand", "merch", null, false, true, 20)
	_button(Rect2(pr.end.x - 200, pr.end.y - 84, 176, 64), "Close", "close_panel", null, false, true, 20)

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
		if a < 0.99:
			break       # painted models can't fade, so they leave with the first frame of the fade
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
	while fs > 22 and m.metal.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(fs)).x > W - 48:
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
	_t(Vector2(x, y + 28), "%d of %d · no dates, no streaks." % [R.achieved.size(), R.achievements_live().size()], m.body, 13, Color(BONE, 0.8))
	var yy := y + 52
	var two := not PT
	for i in R.achievements_live().size():
		var ac: Array = R.achievements_live()[i]
		var got := R.achieved.has(ac[0])
		var cw := (w - 12) / 2.0 if two else w
		var rr := Rect2(x + (i % 2) * (cw + 12) if two else x, yy + (i / 2 if two else i) * (52 if not two else 56), cw, 46 if not two else 50)
		draw_rect(rr, Color(INK, 0.9))
		draw_rect(rr, EMBER if got else Color(LILAC, 0.3), false, 1.5)
		_t(rr.position + Vector2(12, 20), ("★ " if got else "☆ ") + ac[1], m.rocker, 15, SPECTRE if got else Color(BONE, 0.6))
		_t(rr.position + Vector2(12, 39), ac[2], m.body, 12, Color(MINT, 0.85) if got else Color(BONE, 0.45))
	_button(Rect2(pr.end.x - 200, pr.end.y - 66, 176, 44), "Close", "close_panel")


# ------------------------------------------------------------------ Perform (Nero 15:47)

## A plant (or a band, or a merged flower band, which plays as one multi-tile plant) takes the
## stage: its full painting on the back wall, the plant itself big and moving to the beat, lights,
## particles in its type's style, a crowd. The song is its genre's Suno track from
## res://assets/quiet/songs/ when it exists (see SUNO.md for the list), else the type's demo riff.
const BPM := {"pit": 168.0, "epic": 140.0, "grim": 96.0, "doom": 62.0}

func _song_file(slot: String) -> String:
	for ext in ["ogg", "mp3", "wav"]:
		var p := "res://assets/quiet/songs/%s.%s" % [slot, ext]
		if ResourceLoader.exists(p):
			return p
	return ""

## The plant's own song slot if its file exists, else the nearest song of its species (the tier below,
## then above), else the old per-species solo, else "" (the type's demo riff plays).
func _song_for(c: Dictionary) -> String:
	var own := QR.song_slot(c)
	if _song_file(own) != "":
		return own
	var fl := QR.is_flower(c)
	var tiers: Array = ["s", "f", "t3", "t4", "t5"] if fl else ["s", "g", "f", "t3", "t4", "t5"]
	var here := tiers.find(QR.tier_code(QR.lvl(c), fl))
	for d in range(1, tiers.size()):
		for j in [here - d, here + d]:
			if j >= 0 and j < tiers.size():
				var sl := "song_%s_%s" % [c.species, tiers[j]]
				if _song_file(sl) != "":
					return sl
	if _song_file("solo_" + c.species) != "":
		return "solo_" + c.species
	return own

func _perform(kind: String) -> void:
	var q := sel if sel.x >= 0 else ring
	var c := R.plant(q)
	if c.is_empty():
		return
	var cells: Array = [q]
	var ty := R.ptype(c)
	var nm := QR.form_name(c)
	var genre: String = D.SPECIES[c.species].genre
	var slot := _song_for(c)
	var lead: String = c.species
	if kind == "fband":
		var fb := _fband_at(q)
		if fb.is_empty():
			return
		cells = fb.cells.duplicate()
		nm = QR.band_name(fb.key)
		genre = QR.band_genre(fb.key)
		var sp := QR.key_species(fb.key)
		lead = sp[0]
		for x in sp:
			if sp.count(x) > sp.count(lead):
				lead = x
		ty = D.SPECIES[lead].type
		slot = "fband_%s" % lead
	elif kind == "band":
		var b := _band_at(q)
		if b.is_empty():
			return
		cells = b.cells.duplicate()
		ty = b.type
		nm = "The %s band" % D.TYPES[ty].name
		var gs: Array = []
		for x in cells:
			var g: String = D.SPECIES[R.plant(x).species].genre.split(" (")[0]
			if not g in gs:
				gs.append(g)
		genre = " meets ".join(gs)
		slot = "band_%s" % ty
	cells.sort_custom(func(a, b2): return a.x < b2.x or (a.x == b2.x and a.y < b2.y))
	var path := _song_file(slot)
	perf = {"kind": kind, "cells": cells, "type": ty, "name": nm, "genre": genre, "lead": lead, "t": 0.0, "slot": slot, "has_song": path != "", "last_beat": -1}
	perf_parts.clear()
	ring = Vector2i(-1, -1)
	sel = q
	song = {}
	player.stop()
	if path == "":
		path = "res://assets/audio/back_%s.wav" % ty
	if ResourceLoader.exists(path) and not m.save.get("mute", false):
		perf_player.stream = load(path)
		perf_player.play()
		m.duck_music(true)
	R.stats["performs"] = int(R.stats.get("performs", 0)) + 1
	R.check_achievements()
	_take_events()

func _unduck() -> void:
	if perf.is_empty():
		m.duck_music(false)

func _stop_perform() -> void:
	perf = {}
	perf_parts.clear()
	perf_player.stop()
	m.duck_music(false)
	next_song = maxf(next_song, 15.0)

## The next act: the next plant (or band) on the plot after this one, in reading order.
func _perf_next() -> void:
	if perf.is_empty():
		return
	var cur: Array = perf.cells
	var sq := R.squares()
	var start := sq.find(cur[0])
	for i in range(1, sq.size() + 1):
		var q: Vector2i = sq[(start + i) % sq.size()]
		if R.plant(q).is_empty() or q in cur:
			continue
		sel = q
		_perform("fband" if not _fband_at(q).is_empty() else "solo")
		return

func _perf_tick(dt: float) -> void:
	perf.t += dt
	var ty: String = perf.type
	var beat := int(perf.t * BPM[ty] / 60.0)
	var W := size.x
	var Hh := size.y
	var floor_y := Hh * (0.70 if PT else 0.78)
	var tint: Color = D.TYPES[ty].tint
	if beat != perf.last_beat:
		perf.last_beat = beat
		match ty:
			"pit":
				for i in 10:
					perf_parts.append([Vector2(randf_range(W * 0.2, W * 0.8), floor_y), Vector2(randf_range(-220, 220), randf_range(-620, -380)), 0.0, 1.1, "spark", Color("#ffb070").lerp(Color("#fff0c0"), randf())])
			"epic":
				for i in 5:
					perf_parts.append([Vector2(randf() * W, -10), Vector2(randf_range(-40, 40), randf_range(120, 220)), 0.0, 6.0, "confetti", [MINT, LILAC, EMBER, SPECTRE][randi() % 4]])
			"doom":
				for i in 2:
					perf_parts.append([Vector2(randf_range(0, W), floor_y + 20), Vector2(randf_range(-12, 12), randf_range(-40, -20)), 0.0, 7.0, "smoke", Color(0.75, 0.68, 0.85)])
			"grim":
				for i in 4:
					perf_parts.append([Vector2(randf() * W, -10), Vector2(randf_range(-30, 30), randf_range(50, 90)), 0.0, 9.0, "ash", Color(0.15, 0.12, 0.18) if randf() < 0.6 else Color(0.92, 0.9, 1.0)])
		if beat % 2 == 0:
			for q in perf.cells:
				perf_parts.append([_perf_spot(perf.cells.find(q)) + Vector2(randf_range(-30, 30), -_perf_scale() * 120.0), Vector2(randf_range(-30, 30), -90), 0.0, 2.4, "note", tint.lightened(0.35)])
	for p in perf_parts:
		p[2] += dt
		match p[4]:
			"spark":
				var v: Vector2 = p[1]
				v.y += 900.0 * dt
				p[1] = v
			"confetti", "ash":
				var v2: Vector2 = p[1]
				v2.x = sin(p[2] * 2.0 + p[0].y * 0.01) * 50.0
				p[1] = v2
			"smoke":
				p[1] *= 0.995
		p[0] += p[1] * dt
	perf_parts = perf_parts.filter(func(p): return p[2] < p[3])
	if perf_parts.size() > 400:
		perf_parts = perf_parts.slice(perf_parts.size() - 400)

func _perf_scale() -> float:
	var n: int = perf.cells.size()
	var s := 3.8 if n == 1 else (3.0 if n == 2 else (2.4 if n == 3 else 2.0))
	return s * (1.0 if PT else 0.85)

## Where the i-th performer stands.
func _perf_spot(i: int) -> Vector2:
	var n: int = perf.cells.size()
	var W := size.x
	var floor_y := size.y * (0.70 if PT else 0.78)
	var span := W * (0.72 if PT else 0.5)
	var cx := W / 2.0 if PT else W * 0.64
	var x := cx if n == 1 else cx - span / 2.0 + span * i / (n - 1)
	var y := floor_y + (14.0 if i % 2 == 1 and n > 2 else 0.0)
	return Vector2(x, y)

func _draw_perform() -> void:
	var W := size.x
	var Hh := size.y
	var t: float = perf.t
	var ty: String = perf.type
	var tint: Color = D.TYPES[ty].tint
	var bpm: float = BPM[ty]
	var beat := t * bpm / 60.0
	var bp := 1.0 - fmod(beat, 1.0)
	var calm: bool = m.reduce_motion
	var floor_y := Hh * (0.70 if PT else 0.78)
	var bg: Texture2D = _qtex("stage/stage_%s.png" % ty)
	if bg != null:
		var ts := bg.get_size()
		var k := maxf(W / ts.x, Hh / ts.y)
		draw_texture_rect(bg, Rect2((Vector2(W, Hh) - ts * k) / 2.0, ts * k), false)
	else:
		for i in 32:
			var u := float(i) / 32
			draw_rect(Rect2(0, Hh * u, W, Hh / 32.0 + 1), Color("#0b0510").lerp(tint.darkened(0.62), 1.0 - absf(u - 0.5) * 1.8))
		# the back wall: the plant's full painting, framed like a gig poster
		var sheet: Texture2D = m._paint("res://assets/concept/sheet_%s.webp" % perf.lead)
		if sheet != null:
			var pw := W * (0.86 if PT else 0.34)
			var ph := pw / 1.5
			var pr := Rect2(W / 2.0 - pw / 2.0, 150.0, pw, ph) if PT else Rect2(48, 150, pw, ph)
			var glow := 0.55 + 0.25 * bp
			draw_rect(pr.grow(10), Color(INK, 0.9))
			draw_texture_rect(sheet, pr, false, Color(glow, glow, glow * 1.05, 1.0))
			draw_rect(pr.grow(10), Color(tint, 0.8), false, 4.0)
		# the truss and its lamps
		draw_rect(Rect2(0, 112 if PT else 92, W, 12), Color("#2a2230"))
		for i in 6:
			var lx := W * (0.1 + 0.16 * i)
			var ly := 124.0 if PT else 104.0
			var sweep: float = 0.0 if calm else sin(t * 0.9 + i * 1.3) * 0.4
			var dir := Vector2.from_angle(PI / 2.0 + sweep)
			var L := floor_y - ly + 40.0
			var perp := Vector2(-dir.y, dir.x)
			var lc: Color = tint.lightened(0.5) if i % 2 == 0 else Color(1, 0.95, 0.85)
			draw_colored_polygon(PackedVector2Array([Vector2(lx, ly) + perp * 8, Vector2(lx, ly) + dir * L + perp * 110, Vector2(lx, ly) + dir * L - perp * 110, Vector2(lx, ly) - perp * 8]), Color(lc, 0.07 + 0.07 * bp))
			draw_circle(Vector2(lx, ly), 10, Color(lc, 0.9))
		# the floor
		draw_rect(Rect2(0, floor_y, W, Hh - floor_y), Color("#160c1c"))
		draw_rect(Rect2(0, floor_y, W, 5), Color(tint, 0.9))
		for i in 9:
			var fx := W * i / 8.0
			draw_line(Vector2(W / 2.0 + (fx - W / 2.0) * 0.4, floor_y), Vector2(fx, Hh), Color(1, 1, 1, 0.05), 2.0)
	# smoke and ash behind the band
	for p in perf_parts:
		var u: float = p[2] / p[3]
		if p[4] == "smoke":
			draw_circle(p[0], 40.0 + u * 120.0, Color(p[5], 0.1 * (1.0 - u)))
	# the performers, moving to the beat
	var keep = m.cv
	m.cv = self
	var sc := _perf_scale()
	for i in perf.cells.size():
		var q: Vector2i = perf.cells[i]
		var c := R.plant(q)
		if c.is_empty():
			continue
		var at := _perf_spot(i)
		var ph: float = beat * PI + i * 0.7
		var bob := 0.0
		var sway := 0.0
		if not calm:
			match ty:
				"pit":
					bob = absf(sin(ph)) * 18.0
					sway = sin(ph) * 0.14
				"grim":
					bob = absf(sin(ph)) * 10.0
					sway = sin(ph * 2.0) * 0.18
				"doom":
					bob = absf(sin(ph)) * 6.0
					sway = sin(t * 0.8 + i) * 0.1
				"epic":
					bob = absf(sin(ph)) * 14.0
					sway = sin(t * 1.2 + i) * 0.07
		draw_colored_polygon(_oval(at + Vector2(0, 6), 60.0 * sc / 3.0, 14.0 * sc / 3.0), Color(0, 0, 0, 0.45))
		m.rage = 0.5 + 0.5 * bp
		m.sprite_anim = ""
		var grow_k := 1.6 if QR.stage(c) == 0 else (1.2 if QR.stage(c) == 1 else 1.0)
		m._draw_plant(at - Vector2(0, bob), c, sc * grow_k * (1.0 + 0.03 * bp), sway)
	m.rage = 0.0
	m.cv = keep
	# sparks, confetti, ash and notes in front
	for p in perf_parts:
		var u: float = p[2] / p[3]
		match p[4]:
			"spark":
				draw_line(p[0], p[0] - p[1] * 0.025, Color(p[5], 1.0 - u), 3.0)
			"confetti":
				draw_set_transform(p[0], p[2] * 5.0, Vector2(1, 0.5 + 0.5 * sin(p[2] * 7.0)))
				draw_rect(Rect2(-6, -4, 12, 8), Color(p[5], 1.0 - u * u))
				draw_set_transform(Vector2.ZERO)
			"ash":
				draw_circle(p[0], 3.0, Color(p[5], 0.8 * (1.0 - u)))
			"note":
				_note(p[0], 9.0, Color(p[5], 1.0 - u), int(p[0].x) % 2 == 0)
	# the crowd, horns up on every fourth beat
	var crowd_y := Hh - (150.0 if PT else 70.0)
	for i in 14:
		var cx := W * (i + 0.5) / 14.0
		var cb := 0.0 if calm else absf(sin(beat * PI + i * 1.1)) * 8.0
		var hc := Vector2(cx, crowd_y + 30 - cb + (i % 3) * 6)
		var sil := Color("#07030a")
		draw_circle(hc, 26, sil)
		draw_colored_polygon(PackedVector2Array([hc + Vector2(-20, -12), hc + Vector2(-34, -44), hc + Vector2(-8, -20)]), sil)
		draw_colored_polygon(PackedVector2Array([hc + Vector2(20, -12), hc + Vector2(34, -44), hc + Vector2(8, -20)]), sil)
		draw_rect(Rect2(hc.x - 34, hc.y + 18, 68, Hh - hc.y), sil)
		if int(beat) % 4 == i % 4 and not calm:
			var arm := hc + Vector2(30, -70)
			draw_line(hc + Vector2(24, 20), arm, sil, 12.0)
			draw_circle(arm, 11, sil)
			draw_line(arm, arm + Vector2(-6, -22), sil, 5.0)
			draw_line(arm, arm + Vector2(8, -22), sil, 5.0)
	# the words: name, genre, and a shouted line every four beats
	var nm: String = perf.name
	var fs := 42 if PT else 46
	while fs > 22 and m.metal.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(fs)).x > W - 40:
		fs -= 2
	_t(Vector2(W / 2 + 3, 58), nm, m.metal, fs, Color("#c2243b"), true)
	_t(Vector2(W / 2, 55), nm, m.metal, fs, SPECTRE, true)
	_t(Vector2(W / 2, 90), perf.genre + ("" if perf.has_song else "  ·  demo riff (its song is coming)"), m.rocker, 16, EMBER, true)
	var lines: Array = SL.SHOUTS.get(ty, ["..."])
	var li := int(beat / 4.0)
	var la := sin(fmod(beat, 4.0) / 4.0 * PI)
	var line: String = lines[(li * 7 + perf.cells[0].x) % lines.size()]
	var lw: float = m.metal.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(22)).x + 32
	var top := _perf_spot(0) - Vector2(0, sc * 120.0 + 40.0)
	var br := Rect2(clampf(top.x - lw / 2.0, 8, W - lw - 8), top.y, lw, 40)
	draw_rect(br, Color(INK, 0.9 * la))
	draw_rect(br, Color(tint, la), false, 2.0)
	_t(br.position + Vector2(16, 28), line, m.metal, 22, Color(SPECTRE, la))
	# stop and next, big and round, over the crowd
	var rad := 42.0 if PT else 34.0
	var by := Hh - rad - (36.0 if PT else 20.0)
	_round(Vector2(W / 2.0 - rad * 1.8, by), rad, "stop", "Stop", "perf_stop")
	_round(Vector2(W / 2.0 + rad * 1.8, by), rad, "next", "Next act", "perf_next")

# ------------------------------------------------------------------ garden events (Nero 15:47 "too still")

## Little things turn up while the plot is open: dead leaves to prune, weeds to pull, the Inquiry's
## crow, a groupie snail, fan mail, a ghost, a mosh pit. They wait until you tap them (nothing is
## missed by looking away), at most 4 at once, a new one every 35-80 s.
const L := preload("res://scripts/lines.gd")
const CRITTER_HELP := {
	"leaf": "A dead leaf. Tap to prune it: a little growth and 1 compost.",
	"weed": "An Inquiry weed, regulation beige. Tap to pull it: 1 compost.",
	"crow": "The Inquiry's crow, taking notes. Tap to shoo it.",
	"snail": "A groupie snail on tour. Tap it and it waters its whole row.",
	"letter": "Fan mail over the fence. Tap to read it.",
	"ghost": "The ghost of a plant you sold or lifted, humming. Tap and it starts a song.",
	"mosh": "A mosh pit broke out. Tap to join in: both plants grow.",
}

func _spawn_critter() -> void:
	var grown: Array = []
	var growing: Array = []
	var empty: Array = []
	var taken := {}
	for cr in critters:
		taken[cr.q] = true
	for q in R.squares():
		if taken.has(q):
			continue
		var c := R.plant(q)
		if c.is_empty():
			if R.is_free(q):
				empty.append(q)
		else:
			if QR.stage(c) >= 1:
				grown.append(q)
			if R.to_next(c) > 0.0:
				growing.append(q)
	var pool: Array = []
	if not growing.is_empty():
		pool.append_array(["leaf", "leaf", "leaf"])
	if not empty.is_empty():
		pool.append_array(["weed", "weed", "letter"])
	if not grown.is_empty():
		pool.append_array(["crow", "snail"])
	if int(R.stats.get("sold", 0)) > 0 or int(R.stats.get("merges", 0)) > 0:
		pool.append("ghost")
	var pits: Array = []
	for b in R.bands():
		if b.type == "pit":
			pits.append(b)
	if not pits.is_empty():
		pool.append("mosh")
	if pool.is_empty():
		return
	var kind: String = pool[randi() % pool.size()]
	var q := Vector2i(-1, -1)
	match kind:
		"leaf": q = growing[randi() % growing.size()]
		"weed", "letter": q = empty[randi() % empty.size()]
		"crow", "ghost": q = (grown + empty)[randi() % (grown.size() + empty.size())] if not (grown + empty).is_empty() else Vector2i(-1, -1)
		"snail": q = grown[randi() % grown.size()]
		"mosh":
			var b: Dictionary = pits[randi() % pits.size()]
			q = b.cells[0]
	if q.x < 0:
		return
	critters.append({"kind": kind, "q": q, "t": 0.0, "x": -0.5})

func _critter_pos(cr: Dictionary) -> Vector2:
	var c := _cell_center(cr.q)
	var t: float = cr.t
	match cr.kind:
		"leaf": return c + Vector2(CELL * 0.26, -CELL * 0.1 + sin(t * 2.0) * 2.0)
		"weed": return c + Vector2(0, CELL * 0.18)
		"crow": return c + Vector2(-CELL * 0.22, -CELL * 0.62 + absf(sin(t * 3.0)) * -3.0)
		"snail": return ORG + Vector2((fposmod(cr.x, R.size().x + 1.0) - 0.5) * CELL, (cr.q.y + 0.85) * CELL)
		"letter": return c + Vector2(0, CELL * 0.1)
		"ghost": return c + Vector2(sin(t * 0.8) * CELL * 0.3, -CELL * 0.5 + sin(t * 1.3) * 6.0)
		"mosh": return c + Vector2(0, -CELL * 0.85)
	return c

func _critter_hit(p: Vector2) -> int:
	for i in range(critters.size() - 1, -1, -1):
		if _critter_pos(critters[i]).distance_to(p) < maxf(34.0, CELL * 0.3):
			return i
	return -1

func _critter_tap(i: int) -> void:
	var cr: Dictionary = critters[i]
	critters.remove_at(i)
	var q: Vector2i = cr.q
	rings.append([q, 0.0, MINT])
	match cr.kind:
		"leaf":
			R.boost(q, 3.0)
			R.add_compost(1)
			m._sfx("crack")
			_toast("Pruned. The plant perks up. Compost %d." % R.compost)
		"weed":
			R.add_compost(1)
			m._sfx("crack")
			_toast(["Pulled. It was filing a complaint about you.", "Out it comes. It had no opinions at all.", "Weed pulled. It smelled of paperwork."][randi() % 3] + " Compost %d." % R.compost)
		"crow":
			if m.gacha != null:
				m.gacha.add_resource("mulch", 2)
			m._sfx("growl")
			_toast("The crow flaps off with nothing to report. It dropped 2 Mulch.")
		"snail":
			var n := 0
			for x in R.size().x:
				if R.water(Vector2i(x, q.y)):
					splash[Vector2i(x, q.y)] = 0.0
					n += 1
			_toast("The snail waters its whole row on the way out (%d %s). Rock and roll." % [n, "plant" if n == 1 else "plants"])
		"letter":
			letter = L.DISPATCHES[randi() % L.DISPATCHES.size()]
			if m.gacha != null:
				m.gacha.add_resource("mulch", 1)
			var lsp: String = D.SPECIES_ORDER[randi() % D.SPECIES_ORDER.size()]
			R.add_seeds(lsp, 1)
			letter = [letter[0], str(letter[1]) + "\n\n(A %s seed fell out of the envelope.)" % D.SPECIES[lsp].common]
			panel = "letter"
		"ghost":
			next_song = 0.0
			_toast("The ghost hums a few bars. Somebody picks up the tune.")
		"mosh":
			var b := _band_at(q)
			for x in (b.cells if not b.is_empty() else [q]):
				R.boost(x, 4.0)
				pops[x] = 0.0
			m._sfx("slam")
			_toast("You join the pit. Everyone in the band grows a little.")
	R.stats["critters"] = int(R.stats.get("critters", 0)) + 1
	_save()

func _critter_tick(dt: float) -> void:
	for cr in critters:
		cr.t += dt
		if cr.kind == "snail":
			cr.x += dt * 0.08
	# a critter whose square changed under it goes away quietly (the leaf of a lifted plant...)
	critters = critters.filter(func(cr): return R.inside(cr.q) and (cr.kind in ["weed", "letter", "ghost", "crow"] or not R.plant(cr.q).is_empty()))
	if panel != "" or not cer.is_empty():
		return
	critter_t -= dt
	if critter_t <= 0.0:
		critter_t = randf_range(35.0, 80.0)
		if critters.size() < 4:
			_spawn_critter()

func _draw_critters() -> void:
	for cr in critters:
		var p := _critter_pos(cr)
		var s := CELL / 100.0
		var t: float = cr.t
		var bob := absf(sin(m.t_total * 2.5 + p.x)) * 3.0
		draw_circle(p, 26.0 * s + 4.0, Color(1, 1, 1, 0.08 + 0.06 * sin(m.t_total * 3.0)))
		match cr.kind:
			"leaf":
				draw_set_transform(p, 0.6 + sin(t * 2.0) * 0.15, Vector2(1, 0.5))
				draw_circle(Vector2.ZERO, 14 * s, Color("#8a5a2a"))
				draw_set_transform(Vector2.ZERO)
				draw_line(p + Vector2(-12, -8) * s, p + Vector2(12, 8) * s, Color("#4a2e14"), 2.0)
			"weed":
				for j in 5:
					var bx := p.x + (j - 2) * 6 * s
					draw_line(Vector2(bx, p.y), Vector2(bx + sin(m.t_total + j) * 4 * s, p.y - (16 + (j % 2) * 8) * s), Color("#b9ad94"), 3.0 * s + 1.0)
			"crow":
				var bp := p - Vector2(0, bob)
				draw_colored_polygon(_oval(bp, 16 * s, 11 * s), Color("#141018"))
				draw_circle(bp + Vector2(12, -8) * s, 8 * s, Color("#141018"))
				draw_colored_polygon(PackedVector2Array([bp + Vector2(18, -9) * s, bp + Vector2(28, -6) * s, bp + Vector2(18, -4) * s]), Color("#e0b040"))
				draw_circle(bp + Vector2(14, -10) * s, 2 * s + 0.5, Color.WHITE)
				draw_colored_polygon(PackedVector2Array([bp + Vector2(-4, -4) * s, bp + Vector2(-22, -16 - absf(sin(t * 8.0)) * 6) * s, bp + Vector2(-14, 2) * s]), Color("#241c2a"))
			"snail":
				draw_colored_polygon(_oval(p + Vector2(4, 4) * s, 18 * s, 6 * s), Color("#c9b39a"))
				draw_circle(p + Vector2(-2, -6) * s, 12 * s, Color("#7b3fe4"))
				draw_arc(p + Vector2(-2, -6) * s, 6 * s, 0, TAU * 0.8, 16, Color("#f1d6ff"), 2.0)
				draw_line(p + Vector2(18, 0) * s, p + Vector2(24, -12) * s, Color("#c9b39a"), 2.0)
				draw_line(p + Vector2(20, 0) * s, p + Vector2(30, -10) * s, Color("#c9b39a"), 2.0)
			"letter":
				var lp := p - Vector2(0, bob)
				draw_rect(Rect2(lp - Vector2(18, 12) * s, Vector2(36, 24) * s), BONE)
				draw_polyline(PackedVector2Array([lp + Vector2(-18, -12) * s, lp + Vector2(0, 2) * s, lp + Vector2(18, -12) * s]), Color("#8a6a4a"), 2.0)
				draw_circle(lp + Vector2(0, 2) * s, 4 * s, Color("#c2243b"))
			"ghost":
				var gc := Color(0.9, 0.92, 1.0, 0.55 + 0.2 * sin(t * 2.0))
				draw_circle(p, 14 * s, gc)
				draw_rect(Rect2(p + Vector2(-14, 0) * s, Vector2(28, 16) * s), gc)
				draw_circle(p + Vector2(-5, -2) * s, 2.5 * s, INK)
				draw_circle(p + Vector2(5, -2) * s, 2.5 * s, INK)
				_note(p + Vector2(18, -10) * s, 5 * s, gc)
			"mosh":
				for j in 3:
					_note(p + Vector2((j - 1) * 16, -absf(sin(m.t_total * 6.0 + j)) * 10.0), 6.0, EMBER, j == 1)
				_t(p + Vector2(0, 18), "MOSH!", m.metal, 16, EMBER, true)

# ------------------------------------------------------------------ the full-art reveal (Nero 17:16)

const REVEAL_MAX_UP := 1.7
var _opaque_cache := {}

## A painting too small to cover the screen sharply: shown whole, at most REVEAL_MAX_UP real
## pixels per painted pixel, over a dark stage lit in the plant's colour.
func _reveal_framed(art: Texture2D, t: float, a: float, tint: Color, scr: float, name_y: float) -> void:
	var W := size.x
	var Hh := size.y
	var ts := art.get_size()
	draw_rect(Rect2(0, 0, W, Hh), Color(0.03, 0.01, 0.05, a))
	var top := 96.0
	var bot := name_y - 40.0
	var kf := minf(minf((W - 40.0) / ts.x, (bot - top) / ts.y), REVEAL_MAX_UP / scr)
	var zoom := 1.0 + (0.0 if m.reduce_motion else 0.05 * exp(-t * 0.8) + 0.01 * sin(t * 0.7))
	var sz := ts * kf * zoom
	var cen := Vector2(W * 0.5, (top + bot) * 0.5)
	# the stage light: soft rings of the plant's colour behind the painting
	for i in 10:
		var rr := maxf(sz.x, sz.y) * (0.95 - i * 0.07)
		draw_circle(cen, rr, Color(tint.darkened(0.2), 0.035 * a))
	# rays from above
	if not m.reduce_motion:
		for i in 5:
			var rx := W * (0.18 + i * 0.16) + sin(t * 0.5 + i) * 18.0
			draw_colored_polygon(PackedVector2Array([Vector2(rx - 10, 0), Vector2(rx + 10, 0), Vector2(rx + 90, Hh * 0.8), Vector2(rx - 90, Hh * 0.8)]), Color(tint.lightened(0.4), 0.025 * a))
	var al := clampf((t - 0.05) / 0.35, 0.0, 1.0) * a
	var breathe := 0.0 if m.reduce_motion else sin(t * 1.6) * 0.006
	var piv := Vector2(cen.x, cen.y + sz.y * 0.5)
	draw_set_transform_matrix(Transform2D(Vector2(1.0 - breathe * 0.5, 0), Vector2(0, 1.0 + breathe), piv) * Transform2D(0.0, -piv))
	var r := Rect2(cen - sz * 0.5, sz)
	if not _opaque_cache.has(art.resource_path):
		var im := art.get_image()
		_opaque_cache[art.resource_path] = im == null or im.detect_alpha() == Image.ALPHA_NONE
	var opaque: bool = _opaque_cache[art.resource_path]
	if opaque:
		# a painted card: shadow, then a thin gilded edge
		draw_rect(r.grow(10).grow_individual(0, 0, 0, 6), Color(0, 0, 0, 0.45 * al))
		draw_rect(r.grow(4), Color("#c9a24a", al))
		draw_rect(r.grow(2), Color("#2a1630", al))
	else:
		# a plant cut-out stands on a shadow
		var fy := r.end.y - sz.y * 0.03
		for i in 6:
			draw_circle(Vector2(cen.x, fy), sz.x * (0.36 - i * 0.05), Color(0, 0, 0, 0.08 * al))
	draw_texture_rect(art, r, false, Color(1, 1, 1, al))
	draw_set_transform_matrix(Transform2D())

## A plant's full painting, big: the first time a form or a merge level appears (and any time from
## Look). The painting is the per-level art from assets/quiet/tiers/ when the art desk has made it,
## else the species' painted sheet; the plant itself stands in front, breathing.
func _draw_reveal() -> void:
	# 10 Dec (Nero 11:11): the painterly plant, full screen, animated in code (not a card), with
	# its name, what is happening (evolution, merge or fusion), and a small chart of its line on top.
	var W := size.x
	var Hh := size.y
	var t: float = reveal.t
	var sp: String = reveal.species
	var lv: int = reveal.lvl
	var tint: Color = D.TYPES[D.SPECIES[sp].type].tint
	var a := clampf(t * 4.0, 0.0, 1.0)
	var c := {"type": "plant", "species": sp, "form": reveal.form, "graft": reveal.get("graft", ""), "g": 0.0, "look": ""}
	if lv >= 3:
		c["tier"] = lv
	if reveal.has("fusion"):
		c["fusion"] = reveal.fusion
	var kind := "look"
	if reveal.has("fusion") or reveal.get("graft", "") != "" or reveal.get("why", "") == "fusion":
		kind = "fusion"
	elif lv >= 3 or reveal.get("why", "") == "merge":
		kind = "merge"
	elif reveal.new:
		kind = "evolution"
	# the painting: tier CG, fusion art, or the plant's own painterly card crop
	var art: Texture2D = null
	var hyb: bool = reveal.has("fusion") or reveal.get("graft", "") != ""
	if lv >= 3 and hyb:
		# a hybrid/fusion giant: its own CG when painted, else its own fusion art (never the base ladder)
		var hid: String = str(reveal.fusion) if reveal.has("fusion") else sp + "_" + str(reveal.graft)
		art = _qtex("tiers/%s_t%d_cg.jpg" % [hid, lv])
		if art == null:
			art = _qtex("fusions/%s.png" % hid)
	if lv >= 3 and art == null and not hyb:
		art = _qtex("tiers/%s_t%d_cg.png" % [sp, lv])
		if art == null:
			art = _qtex("tiers/%s_t%d_cg.jpg" % [sp, lv])
		if art == null:
			art = _qtex("tiers/%s_t%d.png" % [sp, lv])
	if art == null and kind == "fusion":
		art = _qtex("fusions/%s.png" % (reveal.fusion if reveal.has("fusion") else sp + "_" + reveal.graft))
	if art == null:
		var cp := "res://assets/merch/cards/%s.jpg" % sp
		if not _qtex_cache.has(cp):
			_qtex_cache[cp] = load(cp) if ResourceLoader.exists(cp) else null
		art = _qtex_cache[cp]
	if art == null:
		art = m._paint("res://assets/concept/sheet_%s.webp" % sp)
	draw_rect(Rect2(0, 0, W, Hh), Color(0.03, 0.01, 0.05, a))
	# Nero 22:59 "blurry are the full arts": a phone draws the 720 canvas at 1.5-2x, so a painting
	# cropped to cover the screen gets stretched 2-3.5x (512 cards, 448 tier models, landscape God
	# CGs). When cover would stretch it past REVEAL_MAX_UP real pixels, show it whole and sharp
	# instead, framed on a dark stage in the plant's colours.
	var scr := maxf(1.0, float(get_window().size.x) / maxf(1.0, get_viewport_rect().size.x))
	if art != null and maxf(W / art.get_size().x, Hh / art.get_size().y) * scr > REVEAL_MAX_UP:
		_reveal_framed(art, t, a, tint, scr, Hh * (0.74 if PT else 0.7))
		art = null
	if art != null:
		var ts := art.get_size()
		var zoom := 1.0 + (0.0 if m.reduce_motion else 0.08 * exp(-t * 0.6) + 0.015 * sin(t * 0.7))
		var k := maxf(W / ts.x, Hh / ts.y) * zoom
		var src := Vector2(W, Hh) / k
		var foc := Vector2(0.5, 0.42)
		var pos := (ts * foc - src * 0.5 + Vector2(sin(t * 0.4) * ts.x * 0.01, 0)).clamp(Vector2.ZERO, ts - src)
		var breathe := 0.0 if m.reduce_motion else sin(t * 1.6) * 0.006
		var sway := 0.0 if m.reduce_motion else sin(t * 0.9) * 0.012
		# breathing and a slow sway, pivoting on the bottom of the screen
		var piv := Vector2(W * 0.5, Hh)
		draw_set_transform_matrix(Transform2D(Vector2(1.0 - breathe * 0.5, 0), Vector2(sway, 1.0 + breathe), piv) * Transform2D(0.0, -piv))
		draw_texture_rect_region(art, Rect2(-20, -20, W + 40, Hh + 40), Rect2(pos, src), Color(1, 1, 1, clampf((t - 0.05) / 0.35, 0.0, 1.0)))
		draw_set_transform_matrix(Transform2D())
	# grade: dark at top for the chart, dark at the bottom for the name
	for i in 20:
		var k0 := float(i) / 20.0
		var k1 := float(i + 1) / 20.0
		var c0 := Color(0.02, 0.0, 0.04, (0.75 * clampf(1.0 - k0 / 0.22, 0.0, 1.0) + 0.92 * pow(clampf((k0 - 0.55) / 0.45, 0.0, 1.0), 1.5)) * a)
		var c1 := Color(0.02, 0.0, 0.04, (0.75 * clampf(1.0 - k1 / 0.22, 0.0, 1.0) + 0.92 * pow(clampf((k1 - 0.55) / 0.45, 0.0, 1.0), 1.5)) * a)
		draw_polygon(PackedVector2Array([Vector2(0, Hh * k0), Vector2(W, Hh * k0), Vector2(W, Hh * k1), Vector2(0, Hh * k1)]), PackedColorArray([c0, c0, c1, c1]))
	# a light sweep across the painting, and motes in the plant's colours
	if not m.reduce_motion:
		var sx := fmod(t * 0.35, 1.6) - 0.3
		var lx := W * sx
		draw_colored_polygon(PackedVector2Array([Vector2(lx - 60, 0), Vector2(lx + 20, 0), Vector2(lx - 220, Hh), Vector2(lx - 300, Hh)]), Color(1, 0.95, 0.85, 0.06 * a))
		var cols := _sap(c)
		for i in 26:
			var ph := float(i) * 0.37
			var y := fmod(1.0 - fmod(t * (0.04 + 0.03 * fmod(ph, 1.0)) + ph, 1.0), 1.0) * Hh
			var x := fmod(ph * 271.0, W) + sin(t + ph) * 14.0
			draw_circle(Vector2(x, y), 2.0 + fmod(ph * 3.0, 2.0), Color(cols[i % 3], 0.5 * a))
	# the entrance: a white slash and a burst, for new things
	if reveal.new and t < 0.6 and not m.reduce_motion:
		var u := t / 0.6
		var w2 := lerpf(2.0, 140.0, clampf(u * 3.0, 0.0, 1.0))
		draw_colored_polygon(PackedVector2Array([Vector2(-W * 0.2, Hh * 0.62 + w2), Vector2(-W * 0.2, Hh * 0.62 - w2), Vector2(W * 1.2, Hh * 0.38 - w2), Vector2(W * 1.2, Hh * 0.38 + w2)]), Color(1, 0.96, 0.88, 1.0 - u))
	_reveal_chart(kind, c, lv, a)
	# what is happening, and the name
	var head := "IN YOUR GARDEN"
	if reveal.new:
		match kind:
			"fusion":
				head = "FUSION"
			"merge":
				head = ["MERGE", "MERGE", "MERGE", "TITAN!", "COLOSSUS!", "PLANT GOD OF DESTRUCTION"][clampi(lv, 0, 5)]
			_:
				head = ["EVOLUTION", "EVOLUTION · GROWN UP", "EVOLUTION · FINAL FORM"][clampi(lv, 0, 2)]
	var cx := W / 2.0
	var hy := Hh * (0.74 if PT else 0.7)
	var slam := 1.0 + (0.0 if m.reduce_motion else 1.2 * exp(-maxf(0.0, t - 0.2) * 9.0))
	var hfs := int((26 if PT else 24) * minf(slam, 1.6))
	_t(Vector2(cx, hy), head, m.rocker, hfs, Color("#ffd36a" if lv >= 3 or kind == "fusion" else EMBER, a), true)
	var nm := (QR.ladder_name(c) if lv >= 3 else QR.form_name(c)).to_upper()
	var nfs := 64 if PT else 60
	while nfs > 26 and m.metal.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(nfs)).x > W - 50:
		nfs -= 2
	var ny := hy + nfs * 1.05
	var na := clampf((t - 0.25) / 0.3, 0.0, 1.0)
	_t(Vector2(cx, ny + (1.0 - na) * 30.0), nm, m.metal, nfs, Color(BONE, na), true)
	_t(Vector2(cx, ny + 34), D.SPECIES[sp].genre.to_upper() + "  ·  " + D.TYPES[D.SPECIES[sp].type].name.to_upper(), m.rocker, 17, Color(tint.lightened(0.35), na), true)
	var sh_lines: Dictionary = QS.SHOUTS.get("fusion" if kind == "fusion" else ("merge" if lv >= 3 else "grow"), {})
	var sl: Array = sh_lines.get(D.SPECIES[sp].type, [])
	if reveal.new and not sl.is_empty() and t > 0.6:
		var line := "\"%s\"" % sl[int(reveal.get("plus", 0) + lv) % sl.size()]
		var shown := line.substr(0, int((t - 0.6) * 40.0))
		var qf := _fs(22)
		draw_multiline_string(m.rocker, Vector2(40, ny + 74) + Vector2(1, 2), shown, HORIZONTAL_ALIGNMENT_CENTER, W - 80, qf, 3, Color(0, 0, 0, 0.6))
		draw_multiline_string(m.rocker, Vector2(40, ny + 74), shown, HORIZONTAL_ALIGNMENT_CENTER, W - 80, qf, 3, Color(BONE, 0.95))
	if t > 0.9:
		var pulse := 1.0 if m.reduce_motion else 0.6 + 0.4 * sin(m.t_total * 4.0)
		_t(Vector2(cx, Hh - 28), "tap to go on" + (" (%d more)" % reveal_q.size() if reveal_q.size() > 0 else ""), m.body, 16, Color(LILAC, pulse), true)

## The small chart on top: the evolution line, the merge ladder, or the fusion recipe.
func _reveal_chart(kind: String, c: Dictionary, lv: int, a: float) -> void:
	var W := size.x
	var nodes: Array = []   # [label, state]: 0 past, 1 now, 2 ahead
	var joiner := "›"
	if kind == "fusion":
		var parts: Array = []
		if c.has("fusion") and QR.FUSIONS.has(c.fusion):
			for o in QR.FUSIONS[c.fusion].of:
				parts.append(QR.fusion_name(o) if QR.FUSIONS.has(o) else str(o).replace("+", " × ").capitalize())
		else:
			parts = [str(c.species).capitalize(), str(c.get("graft", "?")).capitalize()]
		for p2 in parts:
			nodes.append([p2, 0])
		nodes.append([QR.form_name(c), 1])
		joiner = "+"
	elif kind == "merge" or lv >= 3:
		var lad := ["Final", "Titan", "Colossus", "God"]
		for i in lad.size():
			var li := i + 2
			nodes.append([lad[i], 0 if li < lv else (1 if li == lv else 2)])
		if lv < 3:
			nodes[0][1] = 1
	else:
		var st := ["Seedling", "Grown", "Final", "Titan", "Colossus", "God"]
		var cur := QR.stage(c)
		for i in st.size():
			nodes.append([st[i], 0 if i < cur else (1 if i == cur else 2)])
	var fs := 15 if PT else 14
	var gap := 22.0
	var total := 0.0
	for nd in nodes:
		total += m.rocker.get_string_size(nd[0], HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(fs)).x + 22.0
	total += gap * (nodes.size() - 1)
	while total > W - 30 and fs > 10:
		fs -= 1
		total = 0.0
		for nd in nodes:
			total += m.rocker.get_string_size(nd[0], HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(fs)).x + 22.0
		total += gap * (nodes.size() - 1)
	var x := (W - total) / 2.0
	var y := 28.0 if PT else 18.0
	for i in nodes.size():
		var nd: Array = nodes[i]
		var w: float = m.rocker.get_string_size(nd[0], HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(fs)).x + 22.0
		var r := Rect2(x, y, w, fs + 16)
		var col: Color = Color("#ffd36a") if nd[1] == 1 else (Color(BONE, 0.85) if nd[1] == 0 else Color(BONE, 0.35))
		_plaque(r, col, a * (1.0 if nd[1] != 2 else 0.6))
		if nd[1] == 1:
			var gl := 0.5 + 0.5 * sin(m.t_total * 4.0)
			draw_rect(r.grow(3), Color(col, 0.35 * gl * a), false, 2.0)
		_t(Vector2(r.get_center().x, r.end.y - 9), nd[0], m.rocker, fs, Color(col, a), true)
		x += w
		if i < nodes.size() - 1:
			var jn := joiner if not (kind == "fusion" and i == nodes.size() - 2) else "="
			_t(Vector2(x + gap / 2.0, r.end.y - 8), jn, m.rocker, fs + 2, Color(BONE, 0.6 * a), true)
			x += gap


# ------------------------------------------------------------------ v0.14 panels: Songbook, Fusion Tree, paths, stories, friends, settings

func _close_btn(pr: Rect2) -> void:
	_button(Rect2(pr.end.x - 200, pr.end.y - 76, 176, 56), "Close", "close_panel")

func _pager(pr: Rect2, pages: int) -> void:
	list_page = clampi(list_page, 0, maxi(0, pages - 1))
	var x := pr.position.x + 24
	_t(Vector2(x, pr.end.y - 40), "%d / %d" % [list_page + 1, maxi(1, pages)], m.body, 15, Color(BONE, 0.7))
	_button(Rect2(x + 70, pr.end.y - 76, 110, 56), "Prev", "page", -1, false, list_page > 0, 18)
	_button(Rect2(x + 190, pr.end.y - 76, 110, 56), "Next", "page", 1, false, list_page < pages - 1, 18)

## A readable name for a song slot.
func _slot_name(slot: String) -> String:
	if slot.begins_with("fuse_"):
		var id := slot.trim_prefix("fuse_")
		if QR.FUSIONS.has(id):
			return str(QR.FUSIONS[id].name)
		var p := id.split("_")
		for i in range(1, p.size()):
			var a := "_".join(p.slice(0, i))
			var b := "_".join(p.slice(i))
			if D.SPECIES.has(a) and D.SPECIES.has(b):
				return D.cross_name(a + "+" + b)
		return id
	var parts := slot.trim_prefix("song_").rsplit("_", true, 1)
	var sp: String = parts[0]
	var nm: String = D.SPECIES[sp].common.capitalize()
	return nm + " · " + {"s": "seedling", "g": "grown", "f": "in bloom" if D.is_flower(sp) else "final form", "t3": "Titan", "t4": "Colossus", "t5": "Plant God"}[parts[1]]

func _listen(slot: String) -> void:
	var path := _song_file(slot)
	if path == "":
		_toast("That song isn't recorded yet. It joins the game as the songs are made.")
		return
	if m.save.get("mute", false):
		_toast("Sound is off in Settings.")
		return
	player.stop()
	perf_player.stream = load(path)
	perf_player.play()
	m.duck_music(true)
	if not perf_player.finished.is_connected(_unduck):
		perf_player.finished.connect(_unduck)
	_toast("Playing: %s." % _slot_name(slot))

func _draw_songs(pr: Rect2) -> void:
	var x := pr.position.x + 24
	var y := pr.position.y + 52
	var w := pr.size.x - 48
	var all := QR.all_song_slots()
	var open := 0
	var made := 0
	for sl in all:
		if R.song_open(sl):
			open += 1
		if _song_file(sl) != "":
			made += 1
	_t(Vector2(x, y), "THE SONGBOOK", m.metal, 34, SPECTRE)
	_wrap(Vector2(x, y + 24), "Every plant you reach unlocks its song: each stage of each kind, and every fusion. %d of %d unlocked · %d recorded so far. Tap Sing on a plant to watch it perform." % [open, all.size(), made], 14, Color(BONE, 0.8), w, 3)
	var rows := 11 if PT else 7
	var pages := ceili(all.size() / float(rows))
	list_page = clampi(list_page, 0, pages - 1)
	var yy := y + 84
	for i in range(list_page * rows, mini(all.size(), (list_page + 1) * rows)):
		var sl: String = all[i]
		var op := R.song_open(sl)
		var has := _song_file(sl) != ""
		var rr := Rect2(x, yy, w, 56)
		draw_rect(rr, Color(INK, 0.9))
		draw_rect(rr, EMBER if op and has else (Color(MINT, 0.6) if op else Color(LILAC, 0.25)), false, 1.5)
		_t(rr.position + Vector2(14, 24), _slot_name(sl) if op else "??? · locked", m.rocker, 16, SPECTRE if op else Color(BONE, 0.45))
		_t(rr.position + Vector2(14, 45), (sl + (" · recorded" if has else " · not recorded yet")) if op else "Reach this plant to unlock its song.", m.body, 12, Color(MINT, 0.8) if op else Color(BONE, 0.35))
		if op:
			_button(Rect2(rr.end.x - 120, rr.position.y + 6, 110, 44), "Listen", "listen", sl, has, has, 16)
		yy += 62
	_pager(pr, pages)
	_close_btn(pr)

## Nero 14:29: "Fusion tree is really hard to read: make an actual fusion tree with everything
## unsealed and little icons". A real tree: the six base plants on top, the 15 hybrids, then each
## ring of fusions down to The First Garden. Every entry shows its name and art; tap one to light
## its parents and children and read how it's made. Icons: quiet-art/ui/tree/<id>.png when the art
## desk paints them, else a crop of the entry's own painting.
func _tree_key(id: String) -> String:
	return id.replace("+", "_")

func _tree_tex(id: String) -> Array:
	var t := _qtex("ui/tree/%s.png" % _tree_key(id))
	if t != null:
		return [t, Rect2(Vector2.ZERO, t.get_size())]
	if D.SPECIES.has(id):
		var cp := "res://assets/merch/cards/%s.jpg" % id
		if not _qtex_cache.has(cp):
			_qtex_cache[cp] = load(cp) if ResourceLoader.exists(cp) else null
		t = _qtex_cache[cp]
	else:
		t = _qtex("fusions/%s.png" % _tree_key(id))
	if t == null:
		return []
	var sz := t.get_size()
	var side := sz.x * 0.78
	return [t, Rect2(Vector2((sz.x - side) / 2.0, sz.y * 0.1), Vector2(side, side))]

func _tree_layout(pr: Rect2) -> Dictionary:
	var ids := QR.fusion_ids()
	var rows: Array = [D.PLANTS.duplicate(), [], [], [], []]
	for id in ids:
		rows[QR.fusion_gen(id)].append(id)
	var pos := {}
	var size_of := {}
	var x0 := pr.position.x + 20
	var w := pr.size.x - 40
	var y := pr.position.y + (118 if PT else 96)
	var lines: Array = [[rows[0], 80.0 if PT else 64.0]]
	if PT:
		lines.append([rows[1].slice(0, 5), 62.0])
		lines.append([rows[1].slice(5, 10), 62.0])
		lines.append([rows[1].slice(10, 15), 62.0])
	else:
		lines.append([rows[1].slice(0, 8), 56.0])
		lines.append([rows[1].slice(8, 15), 56.0])
	lines.append([rows[2], 78.0 if PT else 64.0])
	lines.append([rows[3], 92.0 if PT else 72.0])
	lines.append([rows[4], 110.0 if PT else 84.0])
	for ln in lines:
		var arr: Array = ln[0]
		var ic: float = ln[1]
		var step := w / float(arr.size())
		for i in arr.size():
			pos[arr[i]] = Vector2(x0 + step * (i + 0.5), y + ic / 2.0)
			size_of[arr[i]] = ic
		y += ic + (40.0 if PT else 30.0)
	return {"pos": pos, "size": size_of, "bottom": y}

func _tree_found(id: String) -> bool:
	return D.SPECIES.has(id) or R.fusions_found.has(id)

func _draw_tree(pr: Rect2) -> void:
	var x := pr.position.x + 24
	var y := pr.position.y + 52
	var w := pr.size.x - 48
	var ids := QR.fusion_ids()
	_t(Vector2(x, y), "THE FUSION TREE", m.metal, 34, SPECTRE)
	_wrap(Vector2(x, y + 24), "Fuse two grown plants of different kinds into their hybrid, then the right two hybrids into the next ring. %d of %d found. Tap any entry." % [R.fusions_found.size(), ids.size()], 14, Color(BONE, 0.8), w, 2)
	var lay := _tree_layout(pr)
	var pos: Dictionary = lay.pos
	var sz: Dictionary = lay.size
	var lit := {}
	if tree_sel != "":
		lit[tree_sel] = true
		if not D.SPECIES.has(tree_sel):
			for p2 in QR.fusion_parents(tree_sel):
				lit[str(p2)] = true
		for id in ids:
			if tree_sel in QR.fusion_parents(id):
				lit[id] = true
	# branches: every child to its two parents, the lit ones in gold
	for id in ids:
		for p2 in QR.fusion_parents(id):
			var pk := str(p2)
			if not pos.has(pk):
				continue
			var a: Vector2 = pos[pk] + Vector2(0, sz[pk] / 2.0 + 14)
			var b: Vector2 = pos[id] - Vector2(0, sz[id] / 2.0)
			var on: bool = tree_sel != "" and lit.has(id) and lit.has(pk) and (id == tree_sel or pk == tree_sel)
			var col := Color("#ffd36a", 0.95) if on else Color(LILAC, 0.16 if tree_sel != "" else 0.28)
			var pts := PackedVector2Array()
			for k in 13:
				var f := k / 12.0
				var mid := a.lerp(b, f)
				pts.append(Vector2(mid.x, lerpf(a.y, b.y, f * f * (3.0 - 2.0 * f))))
			draw_polyline(pts, col, 3.0 if on else 1.4)
	# nodes
	for id in pos:
		var c: Vector2 = pos[id]
		var r: float = sz[id] / 2.0
		var found := _tree_found(id)
		var g := 0 if D.SPECIES.has(id) else QR.fusion_gen(id)
		var rim: Color = [Color(BONE, 0.8), EMBER, Color("#c07aff"), Color("#ffd36a"), Color("#ffffff")][g]
		var dim := 1.0 if (tree_sel == "" or lit.has(id)) else 0.45
		draw_circle(c + Vector2(0, 3), r + 3, Color(0, 0, 0, 0.5))
		var tx: Array = _tree_tex(id)
		var box := Rect2(c - Vector2(r, r), Vector2(r, r) * 2.0)
		if not tx.is_empty():
			draw_texture_rect_region(tx[0], box, tx[1], Color(1, 1, 1, dim) if found else Color(0.55, 0.5, 0.62, dim))
		else:
			draw_rect(box, Color(INK, dim))
		if _qtex("ui/tree/%s.png" % _tree_key(id)) != null:
			# the art desk's round portraits carry their own iron rim: a ring of the ring's colour
			draw_arc(c, r + 2, 0, TAU, 40, Color(rim, (1.0 if found else 0.5) * dim), 4.0 if id == tree_sel else 2.5)
		else:
			draw_rect(box, Color(rim, (1.0 if found else 0.5) * dim), false, 3.0 if id == tree_sel else 2.0)
		if found and not D.SPECIES.has(id):
			# found: a small gold star on the rim
			_star(c + Vector2(r * 0.72, -r * 0.72), 8.0, Color("#ffd36a", dim))
		var nm: String = D.SPECIES[id].common.capitalize() if D.SPECIES.has(id) else QR.fusion_name(id)
		nm = nm.trim_prefix("The ")
		var room: float = (pr.size.x - 40) / 5.0 - 6.0
		var fs: int = 13 if r < 36 else 15
		while fs > 9 and m.rocker.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(fs)).x > room:
			fs -= 1
		_t(c + Vector2(0, r + 15), nm, m.rocker, fs, Color(SPECTRE if found else BONE, dim), true)
		btns.append([box.grow(6), "tree_sel", id])
	# the chosen entry, read out
	var ib := Rect2(pr.position.x + 20, pr.end.y - (150 if PT else 120), pr.size.x - 260, 96 if PT else 80)
	_plaque(ib, LILAC, 1.0)
	if tree_sel == "":
		_wrap(ib.position + Vector2(14, 24), "Gold rims are rarer rings. A star marks what you've found; nothing is hidden, so tap any entry to see what makes it.", 14, Color(BONE, 0.85), ib.size.x - 28, 3)
	else:
		var nm2: String = D.SPECIES[tree_sel].common.capitalize() if D.SPECIES.has(tree_sel) else QR.fusion_name(tree_sel)
		_t(ib.position + Vector2(14, 26), nm2 + ("" if _tree_found(tree_sel) else "  ·  not found yet"), m.rocker, 17, SPECTRE)
		var how := ""
		if D.SPECIES.has(tree_sel):
			var kids: Array = []
			for id in ids:
				if tree_sel in QR.fusion_parents(id):
					kids.append(QR.fusion_name(id))
			how = "A base plant. Fuses into: " + ", ".join(kids) + "."
		else:
			var pn: Array = []
			for p2 in QR.fusion_parents(tree_sel):
				pn.append(QR.fusion_name(str(p2)) if (QR.FUSIONS.has(str(p2)) or "+" in str(p2)) else D.SPECIES[str(p2)].common.capitalize())
			how = "Made from %s + %s (both grown, side by side or dragged together)." % [pn[0], pn[1]]
		_wrap(ib.position + Vector2(14, 50), how, 14, Color(MINT, 0.9), ib.size.x - 28, 3)
	_close_btn(pr)

func _draw_paths(pr: Rect2) -> void:
	var x := pr.position.x + 24
	var y := pr.position.y + 52
	var w := pr.size.x - 48
	_t(Vector2(x, y), "YOUR PATHS", m.metal, 34, SPECTRE)
	_wrap(Vector2(x, y + 24), "Two ways to garden, and you walk both at once. Ranks never expire and nobody is ahead of you.", 14, Color(BONE, 0.8), w, 2)
	var yy := y + 76
	for id in ["merger", "collector"]:
		var pth: Dictionary = QR.PATHS[id]
		var rk := R.path_rank(id)
		var rr := Rect2(x, yy, w, 300 if PT else 220)
		draw_rect(rr, Color(INK, 0.9))
		draw_rect(rr, EMBER, false, 2.0)
		_t(rr.position + Vector2(16, 34), "%s · %s" % [pth.name.to_upper(), pth.titles[rk]], m.metal, 24, SPECTRE)
		_t(rr.position + Vector2(16, 60), "Rank %d of 5" % rk, m.rocker, 15, MINT)
		for j in range(1, 6):
			var done := R.path_met(id, j)
			var ly := rr.position.y + 70 + j * (36 if PT else 26)
			_t(Vector2(rr.position.x + 16, ly), ("★ " if done else "☆ ") + "%s: %s" % [pth.titles[j], pth.how[j]], m.body, 15 if PT else 13, BONE if done else Color(BONE, 0.5))
		yy += rr.size.y + 14
	_close_btn(pr)

func _draw_stories(pr: Rect2) -> void:
	var x := pr.position.x + 24
	var y := pr.position.y + 52
	var w := pr.size.x - 48
	_t(Vector2(x, y), "STORIES", m.metal, 34, SPECTRE)
	_wrap(Vector2(x, y + 24), "The Skulled Ones garden in secret. These are the bits that got out. %d of %d unlocked." % [R.stories.size(), QS.STORIES.size()], 14, Color(BONE, 0.8), w, 2)
	var yy := y + 70
	var hh := 60.0 if PT else 44.0
	for st in QS.STORIES:
		var got := R.stories.has(st.id)
		var rr := Rect2(x, yy, w, hh)
		draw_rect(rr, Color(INK, 0.9))
		draw_rect(rr, EMBER if got else Color(LILAC, 0.25), false, 1.5)
		_t(rr.position + Vector2(14, 26 if PT else 20), st.title if got else "??? (locked)", m.rocker, 16, SPECTRE if got else Color(BONE, 0.5))
		_t(rr.position + Vector2(14, 50 if PT else 38), "Tap to read." if got else "Unlock: " + str(st.unlock), m.body, 12, Color(MINT, 0.8) if got else Color(BONE, 0.45))
		if got:
			btns.append([rr, "read", st.id])
		yy += hh + 8
	_close_btn(pr)

func _draw_story(pr: Rect2) -> void:
	var x := pr.position.x + 24
	var y := pr.position.y + 52
	var w := pr.size.x - 48
	var st := QS.by_id(story_id)
	if st.is_empty():
		return
	var art := _qtex("stories/%s.png" % story_id)
	var ty := y + 30
	if art != null:
		var k := minf(w / art.get_size().x, (360.0 if PT else 220.0) / art.get_size().y)
		draw_texture_rect(art, Rect2(x, y + 20, art.get_size().x * k, art.get_size().y * k), false)
		ty += art.get_size().y * k + 10
	_t(Vector2(x, y), str(st.title).to_upper(), m.metal, 28, SPECTRE)
	_wrap(Vector2(x, ty + 20), str(st.text), 19 if PT else 17, BONE, w)
	_button(Rect2(x, pr.end.y - 76, 200, 56), "All stories", "panel", "stories")
	_close_btn(pr)

func _draw_friends(pr: Rect2) -> void:
	var x := pr.position.x + 24
	var y := pr.position.y + 52
	var w := pr.size.x - 48
	_t(Vector2(x, y), "FRIENDS", m.metal, 34, SPECTRE)
	_wrap(Vector2(x, y + 24), "No servers, no accounts. Give seeds as a code your friend types in; type theirs below. A gift is %d seeds of one kind, or one hybrid seed. Each code opens once per garden." % QR.GIFT_N, 14, Color(BONE, 0.8), w, 3)
	var yy := y + 92
	_t(Vector2(x, yy), "GIVE", m.rocker, 18, EMBER)
	var ss := _seeds()
	var cols := 4 if PT else 6
	var cw := (w - (cols - 1) * 8) / cols
	for i in mini(ss.size(), cols * 4):
		var k: String = ss[i]
		var br := Rect2(x + (i % cols) * (cw + 8), yy + 14 + (i / cols) * 54, cw, 46)
		var lbl := D.seed_label(k).capitalize()
		_button(br, lbl + ("" if R.unlimited or R.dev_seeds else " ×%d" % R.seed_count(k)), "gift_seed", k, gift_seed == k, true, 13)
	yy += 14 + ceili(mini(ss.size(), cols * 4) / float(cols)) * 54 + 6
	_button(Rect2(x, yy, 300, 56), "Make a gift code", "make_gift", null, true, gift_seed != "", 18)
	if gift_code != "":
		_t(Vector2(x + 320, yy + 38), gift_code, m.metal, 30, MINT)
		_t(Vector2(x, yy + 80), "Copied. Send it to your friend any way you like.", m.body, 14, Color(BONE, 0.8))
	yy += 120
	_t(Vector2(x, yy), "OPEN A FRIEND'S CODE", m.rocker, 18, EMBER)
	if code_edit != null:
		code_edit.position = Vector2(x, yy + 14)
		code_edit.size = Vector2(minf(320.0, w - 220), 56)
	_button(Rect2(x + minf(320.0, w - 220) + 16, yy + 14, 180, 56), "Open", "take_gift", null, true, true, 18)
	_t(Vector2(x, yy + 100), "Opened so far: %d · given: %d" % [R.gifts_in.size(), int(R.stats.get("gifts_out", 0))], m.body, 14, Color(BONE, 0.7))
	_close_btn(pr)

var vex_face: Texture2D
## The tutorial: Sister Vex's note over the info card, and a pulsing ring on what to touch.
func _draw_tut() -> void:
	var st: Dictionary = tut.cur()
	var t: float = 0.0 if m.reduce_motion else m.t_total
	var pulse := 0.5 + 0.5 * sin(t * 5.0)
	var mk: String = st.mark
	var targets: Array = []   # rects
	if panel == "more":
		mk = "merch" if st.goal == "pull" else ""
	match mk:
		"cell_empty":
			for q in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
				if R.can_sow(q):
					targets.append(_foot_rect(q))
					break
		"plant", "pair":
			var sz: Vector2i = R.size()
			for y in sz.y:
				for x in sz.x:
					var q := Vector2i(x, y)
					var c: Dictionary = R.plant(q)
					if not c.is_empty() and R.anchor(q) == q and (mk == "plant" or QR.lvl(c) >= 1):
						targets.append(_foot_rect(q))
		_:
			if mk != "":
				var act := mk
				var arg = null
				if ":" in mk:
					act = mk.split(":")[0]
					arg = mk.split(":")[1]
				for b in btns:
					if b[1] == act and (arg == null or str(b[2]) == arg):
						targets.append(b[0])
						break
	for r in targets.slice(0, 4):
		var rr: Rect2 = r.grow(6.0 + pulse * 6.0)
		draw_rect(rr, Color(EMBER, 0.35 + 0.5 * pulse), false, 4.0)
		draw_rect(rr.grow(4), Color(BONE, 0.25 * pulse), false, 2.0)
	if panel != "":
		return
	var cr := _card_rect()
	_iron_panel(cr, EMBER)
	btns.append([cr, "tut_noop", null])   # the info card's own buttons sit under the note
	if vex_face == null and ResourceLoader.exists("res://assets/battle/gardeners/sister_vex.png"):
		vex_face = load("res://assets/battle/gardeners/sister_vex.png")   # kept on the node: a texture freed after _draw renders white
	var face: Texture2D = vex_face
	var x := cr.position.x + 18
	var fw := 0.0
	if face != null and PT:
		fw = 150.0
		var fr := Rect2(cr.position.x + 14, cr.position.y + 14, fw, cr.size.y - 28)
		var ts := face.get_size()
		var k := minf(fr.size.x / ts.x, fr.size.y / ts.y)
		draw_texture_rect(face, Rect2(fr.get_center() - ts * k / 2.0, ts * k), false)
		x += fw
	var w := cr.end.x - x - 18
	_t(Vector2(x, cr.position.y + 36), "SISTER VEX · %d/%d  %s" % [tut.step + 1, tut.STEPS.size(), st.title], m.rocker, 17, EMBER)
	_wrap(Vector2(x, cr.position.y + 64), st.text, 15, BONE, w, 5)
	var by := cr.end.y - 60
	if st.goal == "ok":
		_button(Rect2(cr.end.x - 214, by, 196, 48), str(st.get("ok", "Got it")), "tut_ok", null, true, true, 18)
	else:
		_button(Rect2(cr.end.x - 214, by, 196, 48), "Skip tutorial", "tut_skip", null, false, true, 16)

## QA 1.0 (10 Dec): How it works, the game as it is now (the old Field Manual taught the retired
## classic year). Five short pages; the tutorial teaches by doing, this is the reference.
const MANUAL := [
	["THE QUIET PLOT", [
		"Plants grow by the minute, even while you're away. Nothing wilts, nothing dies, nothing is lost.",
		"Sow seeds on any empty square. A plant within one step of a pond grows at full speed; a dry one at half.",
		"Baptise gives every thirsty plant holy water: it drinks for an hour. Holy water refills while you're away (8 hours fills it) and comes with 3-star seed packets.",
		"The bottom bar does whole-plot jobs: Sow best square, Sow all, Merge all, Auto fuse, Baptise all. A locked plant (Lock on its ring) is never touched by them."]],
	["MERGE AND FUSE", [
		"MERGE: drag a plant onto another of the same kind, at any stage. They become a fresh bud that keeps their growth as a bonus (+N on the plant).",
		"FUSE: drag a grown plant onto a grown plant of another kind. Two kinds make a hybrid; higher fusions take two fusions. Fusions fill 2 by 2 squares.",
		"The Fusion Tree (More) shows every fusion, what it is made of, and which ones you've found.",
		"A blooming flower between two different grown plants slowly breeds a hybrid seed."]],
	["GIANTS", [
		"Past +%d a merge raises a TITAN (4 by 4). Two ripe Titans make a COLOSSUS (6 by 6); two ripe Colossi make the PLANT GOD (8 by 8)." % QR.TITAN_AT,
		"Giants ripen with time, like everything else. The away report tells you how far along they are.",
		"Every plant you reach unlocks its song in the Songbook. Tap Sing on a plant to watch it perform.",
		"Skin on a plant's ring (or Plant Skins in More) changes its look. Looks never change strength."]],
	["CARD BATTLES", [
		"Play cards to plant in your garden, then press FIGHT. Plants fight on their own. Win rounds to take the match (first to 3; Settings > Wins to take changes it). Survivors stay and grow.",
		"Sideways (the usual view) both gardens share the middle row: a square there holds one plant of either side. Upright, each side has its own 5 by 3 grid.",
		"Each round gives water to spend on cards (4 + the round, up to 8) and a fresh hand. Sow onto a twin to merge it, right there on the grid.",
		"The FRONT row is for brawlers (melee +1). The BACK row is for shooters (ranged and lob +1 attack; melee and pierce get +25% health there). Tap a plant card once to see who it will hit, tap again to plant.",
		"Raise a God and keep it on the Altar through a fight: its Overgod rises and you win outright."]],
	["STORY AND THE STAND", [
		"Story: the Skulled One's garden and the rivals next door. Each chapter ends in a card battle.",
		"The Merch Stand sells seed packets for Mulch. Every plant can also be picked directly, and banners never close.",
		"Mulch comes from battles, time passing, watering thirsty plants, requests over the fence and little garden events.",
		"Settings: sound, text size and speed, motion, vibration, big reveals, Unchain time, tips, and the duel options (card hint, battle view, wins to take, rival skill)."]],
]
func _draw_manual(pr: Rect2) -> void:
	var x := pr.position.x + 24
	var y := pr.position.y + 56
	var w := pr.size.x - 48
	var pages := _manual_pages()
	list_page = clampi(list_page, 0, pages.size() - 1)
	var pg: Array = pages[list_page]
	_t(Vector2(x, y), str(pg[0]), m.metal, 40, SPECTRE)
	var yy := y + 34
	var fs := 18 if PT else 14
	if solo_settings:
		fs = 19 if PT else 19   # Settings accessibility: readable on its own screen
	for ln in pg[1]:
		var s2: String = ln
		draw_circle(Vector2(x + 6, yy + 12), 5.0, EMBER)
		_wrap(Vector2(x + 22, yy + 20), s2, fs, BONE, w - 22)
		yy += (_fs(fs) * 1.3) * ceilf(m.body.get_string_size(s2, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(fs)).x / (w - 30)) + 26
	_pager(pr, pages.size())
	_button(Rect2(pr.end.x - 200, pr.end.y - 76, 176, 56), "Done", "close_panel", null, true)

## QA 1.0 (10 Dec): the ONE Settings, from the title and from More. Sound, text, motion, reveals,
## Unchain time, tips, How it works. Dev tools hide until the word SETTINGS is tapped 7 times
## (or a debug build); F9 still opens them on a keyboard.
var dev_taps := 0
## Nero 21 Dec 15:55 "from settings, I can still get to the old garden": Settings opened from the title
## (with the Quiet Plot retired, dev_classic off) is a screen of its own. Nothing of the plot is drawn or
## tappable behind it, a tap outside does nothing, Escape / Close / To the title go back to the title.
var solo_settings := false
func _dev_rows() -> bool:
	return dev_shown() and (not solo_settings or bool(m.save.get("dev_unlocked", false)))
func _manual_pages() -> Array:
	return MANUAL.slice(3) if solo_settings else MANUAL   # solo: only Card Battles + Story and the Stand
var clear_armed := 0.0   # "Clear exported" needs a second tap within 3 s
func dev_shown() -> bool:
	return OS.is_debug_build() or bool(m.save.get("dev_unlocked", false))

var ROW_H := 50.0
## Settings accessibility (Nero 21 Dec 15:56): solo Settings uses bigger rows, labels and buttons
var SET_LF := 18      # row label size
var SET_BF := 17      # button text size
var SET_LW := 0.0     # label column width (0 = old 150 phone / 170 PC)
func _lw() -> float:
	return SET_LW if SET_LW > 0.0 else (150.0 if PT else 170.0)
func _set_row(x: float, y: float, w: float, label: String, opts: Array, cur, action: String) -> void:
	_t(Vector2(x, y + ROW_H * 0.5 + SET_LF * 0.45), label, m.rocker, SET_LF, BONE)
	var lw := _lw()
	var bw := (w - lw - 8.0 * (opts.size() - 1)) / opts.size()
	for i in opts.size():
		_button(Rect2(x + lw + i * (bw + 8), y, bw, ROW_H), opts[i][1], action, opts[i][0], cur == opts[i][0], true, SET_BF)

func _vol_row(x: float, y: float, w: float, label: String, bus: String) -> void:
	_t(Vector2(x, y + ROW_H * 0.5 + SET_LF * 0.45), label, m.rocker, SET_LF, BONE)
	var lw := _lw()
	var v: int = m.vol(bus)
	var bh := ROW_H
	_button(Rect2(x + lw, y, 54, bh), "-", "vol", [bus, v - 1], false, v > 0, 24)
	_button(Rect2(x + w - 54, y, 54, bh), "+", "vol", [bus, v + 1], false, v < 10, 24)
	var bx := x + lw + 64
	var bwid := w - lw - 128
	var sw := bwid / 10.0
	for i in 10:
		var r := Rect2(bx + i * sw + 2, y + (bh - 34.0) / 2.0, sw - 4, 34)
		draw_rect(r, Color(EMBER, 0.95) if i < v else Color(0, 0, 0, 0.45))
		draw_rect(r, Color(LILAC, 0.4), false, 1.0)
		btns.append([Rect2(bx + i * sw, y, sw, 54), "vol", [bus, i + 1]])
	# the level sits on a dark plate so it reads over the lit and the dark segments alike
	var lvl: String = "OFF" if v == 0 else "%d" % (v * 10) + "%"
	if solo_settings:
		var tw: float = m.rocker.get_string_size(lvl, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(SET_BF)).x + 16.0
		draw_rect(Rect2(bx + bwid / 2.0 - tw / 2.0, y + bh / 2.0 - 14.0, tw, 28.0), Color(INK, 0.85))
	_t(Vector2(bx + bwid / 2.0, y + bh / 2.0 + 7.0), lvl, m.rocker, SET_BF if solo_settings else 16, BONE, true)

func _draw_settings(pr: Rect2) -> void:
	# 14 Dec 19:55 (Nero "Settings is broken: the interface cuts it"): rows ran under the bottom bar.
	# PC: two columns (sound, text, motion | tips, Card Run, logs) on a taller panel; phone: one column,
	# the dropped Ten-packs row hidden and the dev modes share one row, so all rows clear the bar.
	# 21 Dec (Nero "improve Settings' accessibility"): opened from the title it is its own screen, so the
	# rows, labels and buttons grow, every label says what it sets, and only player buttons sit at the bottom.
	var big := solo_settings
	var x := pr.position.x + 24
	var y := pr.position.y + 52
	var w := pr.size.x - 48
	_t(Vector2(x, y), "SETTINGS", m.metal, 34, SPECTRE)
	btns.append([Rect2(x, y - 34, 220, 44), "dev_tap", null])
	if not PT:
		w = (pr.size.x - 72) / 2.0
	# phone: rows a little tighter so the Hand row (Nero 23:19) and the dev rows still clear the bar
	var rs := 48.0 if not PT else 49.0   # PC 48 (was 54): the Wins row (20 Dec) still clears the bottom buttons
	var bh := 44.0 if not PT else 45.0
	var hf := 18   # section heading size
	SET_LF = 18
	SET_BF = 17
	SET_LW = 0.0
	if big:
		rs = 51.0 if not PT else 54.0
		bh = 46.0 if not PT else 50.0
		hf = 20
		SET_LF = 20
		SET_BF = 19
		SET_LW = 196.0 if not PT else 178.0
	ROW_H = bh
	var hd := 30.0 if big else 28.0
	var yy := y + 26
	_set_head(x, yy, w, "SOUND", hf, big)
	yy += hd
	for r in [["Music", "Music"], ["Sounds", "SFX"], ["Voices", "Voice"]]:
		_vol_row(x, yy, w, r[0], r[1])
		yy += rs
	yy += 6
	_set_head(x, yy, w, "TEXT", hf, big)
	yy += hd
	_set_row(x, yy, w, "Text size" if big else "Size", [[0, "Normal"], [1, "Large"], [2, "Larger"]], m.text_size(), "text_size")
	yy += rs
	_set_row(x, yy, w, "Text speed" if big else "Speed", [[0, "Slow"], [1, "Normal"], [2, "Fast"], [3, "Instant"]], m.text_speed(), "text_speed")
	yy += rs + 6
	_set_head(x, yy, w, "MOTION", hf, big)
	yy += hd
	var rm: bool = m.reduce_motion
	_set_row(x, yy, w, "Motion" if big else "Reduce", [[false, "Full motion"], [true, "Reduce motion"]], rm, "reduce_motion")
	yy += rs
	_set_row(x, yy, w, "Vibration" if big else "Buzz", [[false, "Phone buzz on"], [true, "No buzz"]], bool(m.save.get("haptics_off", false)), "haptics_off")
	yy += rs
	var mode: String = m.save.get("evo_anim", "first")
	_set_row(x, yy, w, "Big reveals" if big else "Reveals", [["always", "Every time"], ["day", "Once a day"], ["first", "First time"]], mode, "evo")
	yy += rs
	if not PT:
		x += w + 24
		yy = y + 26
	_set_head(x, yy, w, "BANNERS AND TIPS", hf, big)
	yy += hd
	var un: bool = m.save.get("unchain_time", false)
	_button(Rect2(x, yy, w, bh), "Time unchained: every banner open, no dates" if un else "Unchain time (open every banner now)", "unchain", not un, un, true, SET_BF + 1)
	yy += rs
	var tips: bool = m.save.get("tips", true)
	_set_row(x, yy, w, "Tips", [[true, "Sister Vex helps"], [false, "No tips"]], tips, "tips")
	yy += rs
	# Ten-packs row hidden: packs are dropped (Nero 15:52 "don't use packs!"); pack_mode code kept
	if not PT or big:
		yy += 6
		_set_head(x, yy, w, "DUELS" if big else "CARD RUN", hf, big)
		yy += hd
	_set_row(x, yy, w, "Card hint", [[true, "Glow the best card"], [false, "No hint"]], bool(m.save.get("suggest_card", true)), "suggest_card")
	yy += rs
	# Nero 20 Dec 11:26 "test a horizontal layout": the battle turns sideways (board left, hand open right)
	_set_row(x, yy, w, "Battle view" if big else "Battle", [["side", "Sideways"], ["tall", "Upright"]], str(m.save.get("battle_view", "side")), "battle_view")
	yy += rs
	# Nero 23:19 "cards in hand are still pretty hard to read": hand layout; Nero 23:42 picked the fan moved down
	_set_row(x, yy, w, "Upright hand" if big else "Hand", [["fan", "Fan"], ["rows", "Two rows"], ["tiles", "Tiles"]], str(m.save.get("hand_layout", "fan")), "hand_layout")
	yy += rs
	# Nero 20 Dec 13:14 "an option that changes the number of needed wins, up to 5": round wins to take a match
	var wn: int = int(m.save.get("wins_needed", 5 if bool(m.save.get("sw_five", false)) else 3))
	_set_row(x, yy, w, "Wins to take" if big else "Wins", [[1, "1"], [2, "2"], [3, "3"], [4, "4"], [5, "5"]], wn, "wins_needed")
	yy += rs
	# Nero 14:59: rival difficulty (until set: Easy for the first 3 matches, then Normal)
	var lv: int = int(m.save.get("difficulty", 0 if int(m.save.get("battles_played", 0)) < 3 else 1))
	_set_row(x, yy, w, "Rival skill" if big else "Rival", [[0, "Easy"], [1, "Normal"], [2, "Hard"]], lv, "difficulty")
	yy += rs
	# Nero 19:26 14 Dec: Card Run switches, all off by default, each tried on its own
	_toggle_row(x, yy, w, "Extra rules" if big else "Try", [["sw_toggle", "sw_draw2", "Keep + draw 2"], ["sw_toggle", "sw_patches", "Patches"]])
	yy += rs
	# Nero 18:09 / 19:09 14 Dec: lane clash and the 0.18.5 long game are dev only, on one row
	if _dev_rows():
		_toggle_row(x, yy, w, "Dev modes", [["dev_mode", "lane_clash_dev", "Lane clash"], ["dev_mode", "long_game_dev", "Long game"]])
		yy += rs
	_set_row(x, yy, w, "Match logs" if big else "Export logs", [["new", "Only new"], ["all", "All"], ["clear", "Clear exported" if clear_armed <= 0.0 else "Tap to clear"]], str(m.save.get("log_export", "new")), "log_export")
	yy += rs
	var ex := [["How it works", "panel", "help"], ["Replay tutorial", "tut_again", null], ["Export logs", "export_logs", null], ["To the title", "back", null]]
	if big:
		# solo: no Quiet Plot tutorial, and Close already goes to the title
		ex = [["How it works", "panel", "help"], ["Export match logs", "export_logs", null]]
	if _dev_rows():
		ex.append(["Dev tools", "panel", "dev"])
	var cols := ex.size() + 1
	var full := pr.size.x - 48
	var bw := (full - 8.0 * (cols - 1)) / cols
	var by := pr.end.y - (80.0 if big else 76.0)
	var bhh := 62.0 if big else 56.0
	for i in ex.size():
		_button(Rect2(pr.position.x + 24 + i * (bw + 8), by, bw, bhh), ex[i][0], ex[i][1], ex[i][2], false, true, 19 if big else 16)
	_button(Rect2(pr.position.x + 24 + ex.size() * (bw + 8), by, bw, bhh), "Back to the title" if big else "Close", "close_panel", null, big, true, 19 if big else 18)

## A section heading in Settings; solo Settings adds a thin rule under it so the groups read apart.
func _set_head(x: float, y: float, w: float, txt: String, fs: int, rule: bool) -> void:
	_t(Vector2(x, y + 18), txt, m.rocker, fs, EMBER)
	if rule:
		var tw: float = m.rocker.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(fs)).x
		draw_line(Vector2(x + tw + 12, y + 12), Vector2(x + w, y + 12), Color(EMBER, 0.35), 2.0)

## A row of on/off toggles that each flip their own save key: [action, key, label]. "dev_mode" keys
## hold "on"/"off", the rest bools.
func _toggle_row(x: float, y: float, w: float, label: String, opts: Array) -> void:
	_t(Vector2(x, y + ROW_H * 0.5 + SET_LF * 0.45), label, m.rocker, SET_LF, BONE)
	var lw := _lw()
	var bw := (w - lw - 8.0 * (opts.size() - 1)) / opts.size()
	for i in opts.size():
		var o: Array = opts[i]
		var on: bool = str(m.save.get(o[1], "off")) == "on" if o[0] == "dev_mode" else bool(m.save.get(o[1], false))
		_button(Rect2(x + lw + i * (bw + 8), y, bw, ROW_H), o[2], o[0], o[1], on, true, SET_BF)

func _draw_shouts() -> void:
	for sh in shouts:
		var q: Vector2i = sh[0]
		if R.plant(q).is_empty():
			continue
		var a := clampf(minf(sh[2] * 4.0, (3.2 - sh[2]) * 2.0), 0.0, 1.0)
		var fr := _foot_rect(q)
		var tip := Vector2(fr.get_center().x, maxf(_plot_area().position.y + 34.0, fr.position.y - CELL * 0.35 - sh[2] * 6.0))
		var txt: String = sh[1]
		var fs := 15
		var tw: float = m.rocker.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(fs)).x
		var br := Rect2(tip.x - tw / 2.0 - 10, tip.y - 30, tw + 20, 28)
		br.position.x = clampf(br.position.x, 4.0, size.x - br.size.x - 4.0)
		draw_rect(br, Color(BONE, 0.95 * a))
		draw_rect(br, Color(INK, a), false, 2.0)
		draw_colored_polygon(PackedVector2Array([tip + Vector2(-6, -3), tip + Vector2(6, -3), tip + Vector2(0, 8)]), Color(BONE, 0.95 * a))
		_t(br.position + Vector2(10, 20), txt, m.rocker, fs, Color(INK, a))


# ------------------------------------------------------------------ merge sparkle and evolution clues (Nero 20:11)

## The more a plant carries from merges, the more it shines: motes at +2, a glow at +6, rising sparks at
## +14, a halo at +26, and gold lightning once it's close to a Titan (+34). Giants keep their own fx.
## behind = drawn under the plant (glows), else over it (motes and sparks).
func _draw_merge_fx(base: Vector2, c: Dictionary, q: Vector2i, front: bool) -> void:
	var p := int(c.get("plus", 0))
	if p < 2 or QR.lvl(c) >= 3:
		return
	var t: float = 0.0 if m.reduce_motion else m.t_total
	var ph := float(q.x * 1.3 + q.y * 2.1)
	var u := clampf(float(p) / QR.TITAN_AT, 0.0, 1.0)
	var col: Color = LILAC.lerp(Color("#ffd36a"), u)
	var mid := base + Vector2(0, -CELL * 0.42)
	if not front:
		if p >= 6:
			var pulse := 0.5 + 0.5 * sin(t * 2.2 + ph)
			for i in 3:
				draw_circle(mid, CELL * (0.30 + 0.08 * i + 0.04 * pulse), Color(col, (0.07 + 0.08 * u) * (1.0 - i * 0.25)))
			draw_colored_polygon(_oval(base + Vector2(0, -2), CELL * 0.36, CELL * 0.1), Color(col, 0.25 + 0.2 * pulse))
		if p >= 26:
			var hr := CELL * (0.48 + 0.03 * sin(t * 3.0 + ph))
			draw_arc(mid, hr, 0, TAU, 40, Color(col, 0.55), 2.0)
			draw_arc(mid, hr + 5.0, t * 1.5, t * 1.5 + PI * 0.6, 14, Color(Color("#ffd36a"), 0.8), 2.0)
		return
	# orbiting motes: more of them as the bonus grows
	var n := 3 if p < 6 else (6 if p < 14 else 9)
	for i in n:
		var a := t * (1.2 + 0.1 * i) + i * TAU / n + ph
		var off := Vector2(cos(a) * CELL * 0.38, sin(a) * CELL * 0.14 - CELL * 0.05 * sin(a * 0.5))
		var tw := 0.6 + 0.4 * sin(t * 6.0 + i)
		_sparkle(mid + off, 3.0 + 2.0 * u, Color(col, tw))
	# rising sparks
	if p >= 14:
		for i in 4:
			var k := fmod(t * 0.7 + i * 0.25 + ph * 0.1, 1.0)
			var sp := base + Vector2(sin(i * 2.4 + ph) * CELL * 0.3, -CELL * (0.1 + 0.9 * k))
			draw_circle(sp, 2.5 * (1.0 - k) + 1.0, Color(Color("#ffd36a"), 1.0 - k))
	# close to a Titan: gold crackle
	if p >= 34 and int(t * 3.0 + ph) % 3 == 0:
		var z0 := mid + Vector2(-CELL * 0.3, -CELL * 0.35)
		var pts := PackedVector2Array([z0])
		for j in 5:
			pts.append(z0 + Vector2(CELL * 0.12 * (j + 1), (CELL * 0.08) * (1 if j % 2 == 0 else -1)))
		draw_polyline(pts, Color("#ffd36a", 0.9), 2.0)

func _sparkle(c: Vector2, r: float, col: Color) -> void:
	draw_line(c + Vector2(-r, 0), c + Vector2(r, 0), col, 1.5)
	draw_line(c + Vector2(0, -r), c + Vector2(0, r), col, 1.5)
	draw_circle(c, r * 0.35, col)

## Nero 14 Dec 19:40 "the plants' arts are too small": plants below giant size draw 1.35x (they
## may reach up into the square behind, back rows are drawn first).
static var PLANT_K := 1.35

## Under each plant: the growth bar to its next stage (gold and blinking when nearly there), and for
## merged plants a second bar toward a Titan, with "+p/40".
func _draw_clues(q: Vector2i, c: Dictionary) -> void:
	var r := _cell_rect(q)
	var x0 := r.position.x + 8
	var w := CELL - 16
	if QR.locked(c):
		var lc := r.position + Vector2(16, 16)
		draw_circle(lc, 13, Color(0.08, 0.03, 0.08, 0.85))
		draw_arc(lc, 13, 0, TAU, 20, Color("#ffd36a", 0.9), 1.5)
		_icon("lock", lc + Vector2(0, -1), 10, Color("#ffd36a"))
	if QR.lvl(c) < 3:
		var nx := R.to_next(c)
		if nx > 0.0:
			var u := 0.0
			if QR.stage(c) == 0:
				u = clampf(c.g / QR.ADULT_G, 0.0, 1.0)
			else:
				u = clampf((c.g - QR.ADULT_G) / (QR.FINAL_G - QR.ADULT_G), 0.0, 1.0)
			var near := u >= 0.8
			# Nero 19:40-19:41: no bars over the plants; growth shows as life around it instead
			_grow_motes(Vector2(r.get_center().x, r.position.y + CELL * 0.92), u, q, near)
		var p := int(c.get("plus", 0))
		if p > 0:
			var v := clampf(float(p) / QR.TITAN_AT, 0.0, 1.0)
			# Nero 14:29 "merged two Dawnmoss, no counter changed": the carried bonus as a number too
			var tag := Rect2(x0 + w - 40, r.position.y + 4, 36, 20)
			draw_rect(tag, Color(0.08, 0.03, 0.08, 0.85))
			draw_rect(tag, Color(LILAC.lerp(Color("#ffd36a"), v), 0.9), false, 1.5)
			_t(Vector2(tag.get_center().x, tag.end.y - 4), "+%d" % p, m.rocker, 14, LILAC.lerp(Color("#ffd36a"), v), true)
	else:
		# giants: ripening toward their next merge
		if QR.lvl(c) < 5:
			var need: float = QR.RIPE_G.get(QR.lvl(c), 1.0)
			var v2 := clampf(float(c.get("rg", 0.0)) / need, 0.0, 1.0)
			var fr := _foot_rect(q)
			_grow_motes(Vector2(fr.get_center().x, fr.end.y - CELL * 0.1), v2, q, v2 >= 0.999, fr.size.x / CELL)

## Growth as happenings, not bars (Nero 14 Dec 19:41): motes of light rise from the soil around a
## plant, more and faster the closer it is to its next stage; near the change they turn gold and a
## glint crowns it. Stateless (driven by the clock and the square), so nothing to keep in sync.
func _grow_motes(base: Vector2, u: float, q: Vector2i, near: bool, span := 1.0) -> void:
	var n := (1 + int(u * 5.0)) * maxi(1, int(span))
	var col: Color = Color("#ffd36a") if near else MINT
	var seed := float(q.x * 7 + q.y * 13)
	var still: bool = m.reduce_motion
	for i in n:
		var ph := fposmod((0.0 if still else m.t_total) * (0.35 + 0.45 * u) + i / float(n) + seed * 0.137, 1.0)
		var sx := sin(seed * 3.1 + i * 2.39) * CELL * 0.36 * span
		var p := base + Vector2(sx + sin(ph * TAU + i) * 4.0, -ph * CELL * (0.75 + 0.25 * u))
		var a := sin(ph * PI) * (0.45 + 0.5 * u)
		var rr := 1.6 + 1.6 * u
		draw_circle(p, rr * 2.2, Color(col, a * 0.18))
		draw_circle(p, rr, Color(col.lightened(0.3), a))
	if near:
		var tw := 0.5 + 0.5 * sin((0.0 if still else m.t_total) * 4.0 + seed)
		var gp := base + Vector2(0, -CELL * 1.05)
		var gs := 5.0 + 3.0 * tw
		draw_line(gp + Vector2(-gs, 0), gp + Vector2(gs, 0), Color(col, 0.5 + 0.5 * tw), 2.0)
		draw_line(gp + Vector2(0, -gs), gp + Vector2(0, gs), Color(col, 0.5 + 0.5 * tw), 2.0)

## When a plant is selected: its twins pulse gold with what a merge would give (a crown when it makes
## a Titan), and fusion partners pulse lilac with what they'd make (or ??? before it's discovered).
func _draw_twin_hints() -> void:
	if sel.x < 0 or not R.inside(sel):
		return
	var c := R.plant(sel)
	if c.is_empty():
		return
	var pulse := 1.0 if m.reduce_motion else 0.55 + 0.45 * sin(m.t_total * 4.0)
	for q in R.squares():
		if q == sel or R.at(q).has("under"):
			continue
		var o := R.plant(q)
		if o.is_empty():
			continue
		var fr := _foot_rect(q)
		var cm := R.can_merge(sel, q)
		if cm in ["ok", "ripen", "room"]:
			draw_rect(fr.grow(-3), Color("#ffd36a", pulse), false, 3.0)
			var lab := "MERGE"
			if QR.lvl(c) < 3:
				var tot := QR.merge_plus(c, o)
				lab = "TITAN!" if tot >= QR.TITAN_AT else "+%d" % tot
			elif cm == "ripen":
				lab = "RIPENING"
			_tag(Vector2(fr.get_center().x, fr.get_center().y + 6), lab, Color("#ffd36a"))
		elif R.can_fuse(sel, q) == "ok":
			draw_rect(fr.grow(-3), Color(LILAC, pulse), false, 3.0)
			var id := QR.fuse_result(c, o)
			_tag(Vector2(fr.get_center().x, fr.get_center().y + 6), QR.fusion_name(id) if R.fusions_found.has(id) else "FUSE: ???", LILAC)

func _tag(at: Vector2, s: String, col: Color) -> void:
	var fs := 12
	var tw: float = m.rocker.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(fs)).x + 10
	var br := Rect2(at.x - tw / 2.0 - 4, at.y - 11, tw + 8, 20)
	_plaque(br, col)
	_t(br.position + Vector2(9, 14), s, m.rocker, fs, col)

## A fusion's own painted model (art desk: assets/quiet/fusions/<id>_model.png), or null.
func _fusion_model(c: Dictionary) -> Texture2D:
	var id := ""
	if c.has("fusion"):
		id = str(c.fusion)
	elif c.get("graft", "") != "":
		id = c.species + "_" + c.graft
	if id == "":
		return null
	# the art desk painted each hybrid/fusion at every stage (quiet-art/fusions/stages): a seedling
	# no longer wears the grown model (Nero 14:35: "fusions are reusing wrong assets")
	var st := ""
	match str(c.get("form", "S")):
		"S": st = "seedling"
		"A": st = "grown"
		"B": st = "blooming"
	if st != "":
		var t := _qtex("fusions/stages/%s_%s.png" % [id, st])
		if t != null:
			return t
	return _qtex("fusions/%s_model.png" % id)


## 10 Dec styling pass (Nero 10:43: text, bars, tiles and the fan-out still looked scuffed).
## A small forged plaque for tags and labels: rounded dark plate, bevel, coloured rule.
func _plaque(r: Rect2, col: Color, a := 1.0) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(_pc("well", 1), 0.94 * a)
	sb.set_corner_radius_all(int(minf(r.size.y * 0.5, 9.0)))
	sb.border_color = Color(col, 0.85 * a)
	sb.set_border_width_all(1)
	sb.shadow_color = Color(0, 0, 0, 0.45 * a)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0, 2)
	draw_style_box(sb, r)
	draw_line(r.position + Vector2(6, 2), Vector2(r.end.x - 6, r.position.y + 2), Color(1, 1, 1, 0.12 * a), 1.0)

## A capsule gauge in an iron case: gradient fill, gloss, a bright cap at the end of the fill.
func _gauge(r: Rect2, u: float, col: Color, ticks: Array = []) -> void:
	var rad := int(r.size.y * 0.5 + 1)
	var case := StyleBoxFlat.new()
	case.bg_color = Color(0.02, 0.01, 0.03, 0.82)
	case.set_corner_radius_all(rad + 1)
	case.border_color = Color(_pc("edge"), 0.9)
	case.set_border_width_all(1)
	draw_style_box(case, r.grow(1.5))
	u = clampf(u, 0.0, 1.0)
	if u > 0.0:
		var fr := Rect2(r.position, Vector2(maxf(r.size.y, r.size.x * u), r.size.y))
		var fill := StyleBoxFlat.new()
		fill.bg_color = col
		fill.set_corner_radius_all(rad)
		draw_style_box(fill, fr)
		var top := StyleBoxFlat.new()
		top.bg_color = Color(1, 1, 1, 0.28)
		top.set_corner_radius_all(rad)
		draw_style_box(top, Rect2(fr.position + Vector2(1, 0.5), Vector2(fr.size.x - 2, fr.size.y * 0.45)))
		draw_circle(Vector2(fr.end.x - r.size.y * 0.5, fr.get_center().y), r.size.y * 0.75, Color(col.lightened(0.5), 0.35))
	for k in ticks:
		draw_rect(Rect2(r.position.x + r.size.x * k, r.position.y, 1, r.size.y), Color(0, 0, 0, 0.7))

## Glowing corner brackets instead of a plain box round the selected square.
func _brackets(r: Rect2, col: Color, th := 3.0) -> void:
	var L := minf(r.size.x, r.size.y) * 0.26
	var pulse := 1.0 if m.reduce_motion else 0.75 + 0.25 * sin(m.t_total * 4.0)
	for i in 4:
		var c := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)][i] as Vector2
		var dx := L if i in [0, 3] else -L
		var dy := L if i in [0, 1] else -L
		for g in [[th * 3.0, 0.18], [th, 1.0]]:
			draw_polyline(PackedVector2Array([c + Vector2(dx, 0), c, c + Vector2(0, dy)]), Color(col, g[1] * pulse), g[0])
	draw_rect(r, Color(col, 0.08 * pulse))

## A forged medallion button face: dark dished iron, bevel light from the top, accent rim.
func _medallion(c: Vector2, rad: float, on: bool, hot: bool) -> void:
	draw_circle(c + Vector2(0, rad * 0.1), rad * 1.04, Color(0, 0, 0, 0.45))
	var rim_lo := _pc("iron", 2)
	var rim_hi := _pc("edge")
	draw_circle(c, rad, rim_lo)
	draw_arc(c, rad - 2.0, PI * 1.05, PI * 1.95, 24, Color(rim_hi, 0.9 if hot else 0.4), 3.0)
	var face_hi := Color("#ffb066") if on else _pc("btn", 0)
	var face_lo := Color("#c2532a") if on else _pc("btn", 2)
	var n := 6
	for i in n:
		var k := float(i) / n
		draw_circle(c - Vector2(0, rad * 0.12 * (1.0 - k)), rad * (0.84 - 0.1 * k), face_lo.lerp(face_hi, k * 0.9))
	draw_arc(c, rad * 0.84, 0, TAU, 48, Color(0, 0, 0, 0.55), 2.0)
	draw_arc(c, rad * 0.93, 0, TAU, 48, Color(BONE if on else LILAC, 0.95 if hot else 0.3), 2.0)
	for j in 4:
		var rp := c + Vector2.from_angle(PI * 0.25 + j * PI * 0.5) * rad * 0.885
		draw_circle(rp, maxf(1.6, rad * 0.05), _pc("rivet", -1, 0.9 if hot else 0.4))
	if not hot:
		draw_circle(c, rad, Color(0, 0, 0, 0.35))


## A big menu tile: the painted medallion icon over a forged plate, the name under it.
func _menu_tile(r: Rect2, icon: String, label: String, action: String, arg) -> void:
	_skin_button(r, false, true)
	var rad := minf(r.size.x, r.size.y) * 0.3
	var c := Vector2(r.get_center().x, r.position.y + r.size.y * 0.42)
	var tex: Texture2D = _qtex("ui/icon_%s.png" % icon)
	if tex != null:
		draw_circle(c + Vector2(0, rad * 0.12), rad * 1.02, Color(0, 0, 0, 0.45))
		draw_texture_rect(tex, Rect2(c - Vector2(rad, rad) * 1.08, Vector2(rad, rad) * 2.16), false)
	else:
		_medallion(c, rad, false, true)
		_icon(icon, c, rad * 0.5, BONE)
	_t(Vector2(r.get_center().x, r.end.y - r.size.y * 0.1), label, m.rocker, 20 if PT else 18, BONE, true)
	btns.append([r, action, arg])


## Plant actions (10 Dec, Nero 10:54: the painted medallion ring on the plants felt heavy; he wants
## it well organized and accessible). ACT_STYLE: "ring" (painted medallions round the plant),
## "flat" (the same ring, small flat buttons with line icons), "bar" (a docked action bar along the
## bottom of the plot, always in the same place), "menu" (a short labelled list beside the plant).
static var ACT_STYLE := "ring"   # Nero 11:00: the painted ring, smaller (he first picked the bar, then changed his mind)

func _flat_round(c: Vector2, rad: float, icon: String, label: String, id: String, hot: bool, on: bool) -> void:
	draw_circle(c + Vector2(0, 2), rad, Color(0, 0, 0, 0.35))
	draw_circle(c, rad, Color(EMBER, 0.95) if on else Color(_pc("well", 1), 0.94))
	draw_arc(c, rad - 1, 0, TAU, 40, Color(LILAC, 0.8 if hot else 0.25), 1.5)
	_icon(icon, c, rad * 0.45, INK if on else (BONE if hot else Color(BONE, 0.35)))
	var hit := Rect2(c - Vector2(rad, rad), Vector2(rad, rad) * 2)
	var fs := 15 if PT else 13
	var lw: float = m.rocker.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(fs)).x
	_t(Vector2(c.x, c.y + rad + fs + 2), label, m.rocker, fs, BONE if hot else Color(BONE, 0.4), true)
	hit = hit.merge(Rect2(c.x - lw / 2, c.y + rad, lw, fs + 6))
	if hot:
		btns.append([hit, "ring", id])

## A docked bar: the selected thing's name on the left edge, equal-width buttons, big hit areas.
func _draw_act_bar(acts: Array) -> void:
	var a := _plot_area()
	var h := 104.0 if PT else 84.0
	var r := Rect2(a.position.x + 8, a.end.y - h - 8, a.size.x - 16, h)
	if _backdrop() != null:
		# below the painted bed, on the flagstones, so the plot stays clear
		r = Rect2(16, a.end.y + (_card_rect().position.y - a.end.y - h) * 0.5, size.x - 32, h)
	var u := clampf(ring_t / 0.14, 0.0, 1.0)
	r.position.y += (1.0 - u) * 30.0
	_brackets((_cell_rect(ring) if ring_ext else _foot_rect(ring)).grow(-3), EMBER, 3.5)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(_pc("well", 1), 0.96)
	sb.set_corner_radius_all(16)
	sb.border_color = Color(LILAC, 0.45)
	sb.set_border_width_all(1)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 12
	draw_style_box(sb, r)
	var n := acts.size()
	var gap := 6.0
	var bw := (r.size.x - 16 - gap * (n - 1)) / n
	for i in n:
		var ac: Array = acts[i]
		var br := Rect2(r.position.x + 8 + i * (bw + gap), r.position.y + 8, bw, r.size.y - 16)
		var hot: bool = ac[3]
		var on: bool = ac[0] == "lift" and dig_armed == ring
		var bsb := StyleBoxFlat.new()
		bsb.set_corner_radius_all(11)
		bsb.bg_color = Color(EMBER, 0.95) if on else (Color(1, 1, 1, 0.06) if hot else Color(1, 1, 1, 0.02))
		draw_style_box(bsb, br)
		var ic := Vector2(br.get_center().x, br.position.y + br.size.y * 0.38)
		_icon(ac[2], ic, minf(br.size.y * 0.17, bw * 0.2), INK if on else (BONE if hot else Color(BONE, 0.3)))
		var lab: String = ac[1]
		var fs := 15 if PT else 13
		while fs > 10 and m.rocker.get_string_size(lab, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(fs)).x > bw - 8:
			fs -= 1
		_t(Vector2(br.get_center().x, br.end.y - 12), lab, m.rocker, fs, INK if on else (BONE if hot else Color(BONE, 0.35)), true)
		if hot:
			btns.append([br, "ring", ac[0]])

## A short labelled list beside the plant, like a context menu: one row per action.
func _draw_act_menu(acts: Array) -> void:
	var a := _plot_area()
	var fr := _cell_rect(ring) if ring_ext else _foot_rect(ring)
	_brackets(fr.grow(-3), EMBER, 3.5)
	var rh := 52.0 if PT else 42.0
	var w := 210.0 if PT else 180.0
	var h := rh * acts.size() + 12
	var right := fr.end.x + 10 + w < a.end.x
	var x := fr.end.x + 10 if right else fr.position.x - 10 - w
	x = clampf(x, a.position.x + 6, a.end.x - w - 6)
	var y := clampf(fr.get_center().y - h / 2, a.position.y + 6, a.end.y - h - 6)
	var r := Rect2(x, y, w, h)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(_pc("well", 1), 0.96)
	sb.set_corner_radius_all(14)
	sb.border_color = Color(LILAC, 0.45)
	sb.set_border_width_all(1)
	sb.shadow_color = Color(0, 0, 0, 0.5)
	sb.shadow_size = 10
	draw_style_box(sb, r)
	var tip := Vector2(r.position.x if right else r.end.x, fr.get_center().y)
	tip.y = clampf(tip.y, r.position.y + 16, r.end.y - 16)
	var d := -1.0 if right else 1.0
	draw_colored_polygon(PackedVector2Array([tip + Vector2(0, -9), tip + Vector2(d * 9, 0), tip + Vector2(0, 9)]), Color(_pc("well", 1), 0.96))
	for i in acts.size():
		var ac: Array = acts[i]
		var rr := Rect2(r.position.x + 6, r.position.y + 6 + i * rh, w - 12, rh)
		var hot: bool = ac[3]
		var on: bool = ac[0] == "lift" and dig_armed == ring
		if on:
			var hs := StyleBoxFlat.new()
			hs.bg_color = Color(EMBER, 0.95)
			hs.set_corner_radius_all(9)
			draw_style_box(hs, rr)
		if i > 0:
			draw_line(Vector2(rr.position.x + 10, rr.position.y), Vector2(rr.end.x - 10, rr.position.y), Color(1, 1, 1, 0.07), 1.0)
		var col := INK if on else (BONE if hot else Color(BONE, 0.35))
		_icon(ac[2], Vector2(rr.position.x + 24, rr.get_center().y), rh * 0.2, col)
		_t(Vector2(rr.position.x + 50, rr.get_center().y + 6), ac[1], m.rocker, 18 if PT else 15, col)
		if hot:
			btns.append([rr, "ring", ac[0]])


# ------------------------------------------------------------------ juice (10 Dec)
## Nero 11:02: every base action must feel rewarding (animation, drawing, sound). 11:03: "super
## splatter, fragments flying all over, juice spraying around and on the screen sometimes, but it's
## all plants, so it's mostly fun" (licence row CG-030: Fruit Ninja checked, kept to our own look).
## Nero 11:05: "Water is just water for now, what if it looks like gore for fun?"
static var WATER_STYLE := "water"   # "water", "blood", "ichor"
const WATER_COLS := {"water": [Color("#9ec9ff"), Color("#d6ecff")], "blood": [Color("#b0122a"), Color("#e0263f"), Color("#6e0a18")], "ichor": [Color("#2a0f3a"), Color("#6b2a8c"), Color("#120616")]}
var fx: Array = []        # particles: {p, v, life, t, col, sz, kind, rot, vr, g}
## Over the top (Nero 11:11: "MORE fragments, splatter and things"): every count is multiplied.
static var JUICE_K := 1.8
var props: Array = []     # the art desk's tools, shown in use for a moment: {tex, p, t, life, kind}
var stains: Array = []    # wet patches on the soil: {p, r, col, t}
var splats: Array = []    # sap on the screen glass: {p, r, col, t, blobs}
var floaters: Array = []  # big rising text: {p, s, col, t, big}
var squish := {}          # square -> [seconds, strength]
var shake := 0.0
var flash := 0.0
var flash_col := Color.WHITE
var _qs := {}

func _qsfx(n: String, var_pitch := 0.06) -> void:
	if not _qs.has(n):
		var path := "res://assets/audio/%s.wav" % n
		if not ResourceLoader.exists(path):
			_qs[n] = null
			return
		var pl := AudioStreamPlayer.new()
		pl.stream = load(path)
		pl.volume_db = -4.0
		pl.max_polyphony = 4
		add_child(pl)
		_qs[n] = pl
	var pp: AudioStreamPlayer = _qs[n]
	if pp != null:
		pp.pitch_scale = 1.0 + randf_range(-var_pitch, var_pitch)
		pp.play()

func _sap(c: Dictionary) -> Array:
	# a plant's juice: its leaf green and its petal colour
	var sp: Dictionary = D.SPECIES.get(str(c.get("species", "daisy")), {})
	return [sp.get("leaf", Color("#7fb069")), sp.get("petal", Color("#f6f1e7")), sp.get("heart", Color("#f2c14e"))]

func _shake_off() -> Vector2:
	if shake <= 0.01 or m.reduce_motion:
		return Vector2.ZERO
	return Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake * 14.0

func _emit(at: Vector2, n: int, kind: String, cols: Array, speed: float, up := 0.0, sz := 1.0, life := 1.0) -> void:
	n = int(n * JUICE_K)
	if m.reduce_motion:
		n = int(ceil(n * 0.3))
	for i in n:
		var a := randf() * TAU
		var v := Vector2.from_angle(a) * speed * randf_range(0.35, 1.0) * CELL / 96.0
		v.y -= up * CELL / 96.0 * randf_range(0.6, 1.0)
		fx.append({"p": at, "v": v, "life": life * randf_range(0.7, 1.2), "t": 0.0, "col": cols[i % cols.size()],
			"sz": sz * randf_range(0.6, 1.3) * CELL / 96.0, "kind": kind, "rot": randf() * TAU, "vr": randf_range(-9, 9), "tex": _frag_tex() if kind == "chunk" else null,
			"g": 900.0 if kind in ["chunk", "drop", "dirt", "petal"] else 0.0})

func _float(at: Vector2, txt: String, col: Color, big := false) -> void:
	floaters.append({"p": at, "s": txt, "col": col, "t": 0.0, "big": big})

func _splat(cols: Array, n: int) -> void:
	# Nero 11:20: stains felt bad. Now torn plant bits slap onto the glass, cling, slide and drop off.
	if m.reduce_motion:
		return
	for i in n:
		var p := Vector2(randf_range(0.1, 0.9) * size.x, randf_range(0.18, 0.7) * H())
		splats.append({"p": p, "tex": _frag_tex(), "col": cols[i % cols.size()], "t": -i * 0.05, "rot": randf() * TAU, "sz": randf_range(70, 130), "vy": 0.0})
	_qsfx("q_tap", 0.3)

func _juice(kind: String, q: Vector2i, x := {}) -> void:
	var c := R.plant(q)
	var cols: Array = _sap(c) if not c.is_empty() else _sap(x.get("c", {}))
	var fr := _foot_rect(q) if R.inside(q) else Rect2(_cell_center(q) - Vector2(CELL, CELL) * 0.5, Vector2(CELL, CELL))
	var base := fr.get_center() + Vector2(0, fr.size.y * 0.3)
	var mid := fr.get_center()
	var dirt := [Color("#5b3a29"), Color("#7b4e3b"), Color("#3e281c")]
	match kind:
		"sow":
			_prop("tool_seed_pouch", mid + Vector2(CELL * 0.35, -CELL * 0.75), 0.6, "shake")
			_emit(base, 18, "dirt", dirt, 260, 260, 1.0, 0.8)
			_emit(base + Vector2(0, -CELL * 0.2), 8, "spark", [MINT, Color("#ffd36a")], 140, 120, 0.8, 0.7)
			squish[q] = [0.0, 0.28]
			_qsfx("q_sow")
		"water":
			var wc: Array = WATER_COLS.get(WATER_STYLE, WATER_COLS["water"])
			if WATER_STYLE != "water":
				_emit(base, 10, "drop", wc, 300, 260, 1.3, 1.0)
				if randf() < 0.35:
					_splat(wc, 1)
			_prop("tool_watering_can", mid + Vector2(-CELL * 0.75, -CELL * 1.15), 0.8, "pour")
			stains.append({"p": base, "r": CELL * (0.42 if WATER_STYLE != "water" else 0.32), "col": wc[0], "t": 0.0})
			for i in 30:
				fx.append({"p": mid + Vector2(-CELL * 0.55 + randf_range(-0.06, 0.06) * CELL, -CELL * 1.25), "v": Vector2(CELL * randf_range(1.6, 2.1), randf_range(-60, 40)), "life": 0.55,
					"t": -i * 0.025, "col": wc[i % wc.size()], "sz": randf_range(2.5, 4.5) * CELL / 96.0, "kind": "rain", "rot": 0.0, "vr": 0.0, "g": 600.0})
			_emit(base, 16, "drop", wc + [cols[0]], 240, 200, 1.0, 0.8)
			squish[q] = [0.25, 0.18]
			_qsfx("q_water")
		"feed":
			_prop("tool_compost_sack", mid + Vector2(CELL * 0.45, -CELL * 0.9), 0.7, "pour")
			_emit(mid + Vector2(0, -CELL * 0.5), 14, "dirt", dirt, 120, -60, 0.9, 0.8)
			_emit(mid, 12, "spark", [MINT, Color("#d7ff9e")], 180, 160, 0.9, 0.9)
			squish[q] = [0.0, 0.22]
			_qsfx("q_feed")
		"grow":
			var fin: bool = x.get("final", false)
			_emit(mid, 22 if fin else 14, "spark", [Color("#ffd36a"), SPECTRE, cols[1]], 320, 120, 1.1, 1.0)
			_emit(mid, 10 if fin else 6, "petal", [cols[1], cols[2]], 260, 300, 1.2, 1.4)
			squish[q] = [0.0, 0.3]
			_float(mid + Vector2(0, -CELL * 0.6), "FINAL FORM!" if fin else "GREW!", Color("#ffd36a") if fin else MINT, fin)
			_qsfx("q_grow")
		"lift":
			var at: Vector2 = x.get("at", base)
			_prop("tool_trowel", at + Vector2(CELL * 0.3, -CELL * 0.2), 0.55, "dig")
			_emit(at, 26, "dirt", dirt, 380, 380, 1.1, 1.0)
			_emit(at + Vector2(0, -CELL * 0.4), 18, "chunk", cols, 420, 420, 1.3, 1.3)
			_emit(at + Vector2(0, -CELL * 0.4), 22, "drop", cols, 460, 300, 1.0, 1.0)
			shake = maxf(shake, 0.35)
			if randf() < 0.3:
				_splat(cols, 1)
			_qsfx("q_lift")
		"merge", "titan", "fuse":
			var big := kind == "titan"
			var from: Vector2 = x.get("from", mid)
			# the partner's sap is sucked in along the drag line
			for i in 16:
				var p0 := from.lerp(mid, randf() * 0.5) + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * CELL * 0.3
				fx.append({"p": p0, "v": (mid - p0) * 3.0, "life": 0.35, "t": 0.0, "col": cols[i % 2], "sz": 3.0 * CELL / 96.0, "kind": "spark", "rot": 0.0, "vr": 0.0, "g": 0.0})
			# bigger merges raise more of everything (Nero 11:20)
			var lvn := QR.lvl(c) if not c.is_empty() else 0
			var k := clampf(1.0 + float(x.get("plus", 0)) / 12.0, 1.0, 3.0)
			if big:
				k = [2.4, 3.4, 4.6][clampi(lvn - 3, 0, 2)]
			_emit(mid, int(26 * k), "chunk", cols + [Color("#ffd36a")] if big else cols, 520 * k, 380, 1.3 * (1.3 if big else 1.0), 1.4)
			_emit(mid, int(34 * k), "drop", cols, 600 * k, 340, 1.1, 1.2)
			_emit(mid, int(16 * k), "spark", [Color("#ffd36a"), SPECTRE, LILAC if kind == "fuse" else EMBER], 420 * k, 80, 1.2, 1.0)
			if kind == "fuse":
				_emit(mid, 20, "petal", [LILAC, cols[1], SPECTRE], 360, 300, 1.4, 1.6)
			flash = 0.9 if big else 0.55
			flash_col = Color("#fff2c8") if kind != "fuse" else Color("#f1d6ff")
			shake = maxf(shake, 1.0 if big else 0.5)
			squish[q] = [0.0, 0.42 if big else 0.32]
			var plus := int(x.get("plus", 0))
			if big:
				_float(mid + Vector2(0, -CELL), QR.ladder_name(c).to_upper() + "!", Color("#ffd36a"), true)
			elif kind == "fuse":
				_float(mid + Vector2(0, -CELL * 0.7), "FUSED!", LILAC, true)
			elif plus > 0:
				_float(mid + Vector2(0, -CELL * 0.7), "+%d" % plus, Color("#ffd36a"), true)
			_splat(cols, int(2 + k * 1.5))
			shake = maxf(shake, 0.35 + 0.2 * k)
			if not x.get("silent", false):
				_qsfx("q_titan" if big else ("q_fuse" if kind == "fuse" else "q_merge"), 0.03)
			_buzz(int(18 + 14 * k) if not big else 70)

func _juice_tick(dt: float) -> void:
	for fl in flights:
		fl.t += dt
		if fl.t >= fl.dur and not fl.done:
			fl.done = true
			var jx: Dictionary = fl.x
			jx["silent"] = true
			_juice(fl.kind, fl.q, jx)
	flights = flights.filter(func(fl): return not fl.done)
	shake = maxf(0.0, shake - dt * 2.2)
	flash = maxf(0.0, flash - dt * 2.5)
	for k in squish.keys():
		squish[k][0] += dt
		if squish[k][0] > 1.2:
			squish.erase(k)
	for f in fx:
		f.t += dt
		if f.t < 0.0:
			continue
		f.v.y += f.g * dt
		f.v *= 1.0 - (1.6 if f.kind == "petal" else 0.6) * dt
		if f.kind == "petal":
			f.v.x += sin(f.t * 6.0 + f.rot) * 120.0 * dt
		f.p += f.v * dt
		f.rot += f.vr * dt
	fx = fx.filter(func(f): return f.t < f.life)
	for pr in props:
		pr.t += dt
	props = props.filter(func(pr): return pr.t < pr.life)
	for st in stains:
		st.t += dt
	stains = stains.filter(func(st): return st.t < 4.0)
	for sp in splats:
		sp.t += dt
		if sp.t > 0.7:
			sp.vy += (sp.t - 0.7) * 220.0 * dt
			sp.rot += dt * 0.3
	splats = splats.filter(func(sp): return sp.t < 2.8)
	for fl in floaters:
		fl.t += dt
	floaters = floaters.filter(func(fl): return fl.t < 1.4)

func _draw_fx() -> void:
	for fl in flights:
		var u: float = clampf(fl.t / fl.dur, 0.0, 1.0)
		var e := u * u * (3.0 - 2.0 * u) if fl.kind != "fuse" else u * u
		var p: Vector2 = fl.from.lerp(fl.to, e) + Vector2(0, -sin(u * PI) * CELL * (0.9 if fl.kind == "titan" else 0.6))
		if fl.kind == "fuse":
			p += Vector2.from_angle(u * TAU * 1.5) * CELL * 0.35 * (1.0 - u)
		# a trail of sap behind it
		var tc: Array = _sap(fl.c)
		for i in 5:
			var ub := clampf(u - i * 0.06, 0.0, 1.0)
			var tp: Vector2 = fl.from.lerp(fl.to, ub * ub * (3.0 - 2.0 * ub)) + Vector2(0, -sin(ub * PI) * CELL * 0.6)
			draw_circle(tp + Vector2(0, -CELL * 0.3), CELL * 0.06 * (1.0 - i * 0.15), Color(tc[i % 2], 0.5 * (1.0 - i * 0.18)))
		var keep = m.cv
		m.cv = self
		m.rage = 1.0
		var sc := CELL / 82.0 * (1.0 - 0.45 * u * u) * (1.0 + 0.15 * sin(u * PI))
		draw_set_transform_matrix(Transform2D(u * TAU * (0.25 if fl.kind != "fuse" else 1.0) * (1 if fl.from.x < fl.to.x else -1), p) * Transform2D(0.0, -p))
		m._draw_plant(p, fl.c, sc, 0.0)
		draw_set_transform_matrix(Transform2D())
		m.rage = 0.0
		m.cv = keep
	if flash > 0.0:
		draw_rect(_plot_area(), Color(flash_col, flash * 0.45))
	for pr in props:
		var u: float = pr.t / pr.life
		var pa := clampf(u / 0.12, 0.0, 1.0) * clampf((1.0 - u) / 0.2, 0.0, 1.0)
		var ang := 0.0
		var off := Vector2.ZERO
		match pr.kind:
			"pour":
				ang = 0.75 * clampf(u / 0.3, 0.0, 1.0)
			"shake":
				ang = sin(pr.t * 40.0) * 0.25
			"dig":
				ang = -0.6 + 1.2 * clampf(u / 0.5, 0.0, 1.0)
				off = Vector2(0, -sin(clampf(u / 0.5, 0.0, 1.0) * PI) * CELL * 0.3)
		var ps := CELL * 0.85
		draw_set_transform(pr.p + off, ang, Vector2.ONE)
		draw_texture_rect(pr.tex, Rect2(Vector2(-ps, -ps) * 0.5, Vector2(ps, ps)), false, Color(1, 1, 1, pa))
		draw_set_transform(Vector2.ZERO)
	for st in stains:
		var sa := clampf((4.0 - st.t) / 1.5, 0.0, 1.0) * clampf(st.t / 0.3, 0.0, 1.0)
		var sr: float = st.r * (0.6 + 0.4 * clampf(st.t / 0.5, 0.0, 1.0))
		var stx := _jtex("stain_%s_%d" % ["red" if WATER_STYLE == "blood" else "green", 1 + (int(st.p.x) % 2)]) if WATER_STYLE != "water" else null
		if stx != null:
			draw_texture_rect(stx, Rect2(st.p - Vector2(sr * 1.3, sr * 0.75), Vector2(sr * 2.6, sr * 1.5)), false, Color(1, 1, 1, 0.9 * sa))
			continue
		draw_colored_polygon(_oval(st.p, sr, sr * 0.38), Color(st.col, 0.55 * sa))
		draw_colored_polygon(_oval(st.p + Vector2(-sr * 0.2, -sr * 0.06), sr * 0.3, sr * 0.08), Color(1, 1, 1, 0.25 * sa))
	for f in fx:
		if f.t < 0.0:
			continue
		var u: float = f.t / f.life
		var a := clampf(1.0 - (u - 0.6) / 0.4, 0.0, 1.0)
		var col: Color = Color(f.col, a)
		var s: float = f.sz
		match f.kind:
			"chunk":
				# a torn leaf, petal or stem fragment (art desk), tinted with the plant's colours, tumbling
				var ftx: Texture2D = f.get("tex")
				if ftx != null:
					var fsz := 26.0 * s
					draw_set_transform(f.p, f.rot, Vector2(1.0, 0.55 + 0.45 * absf(sin(f.rot * 1.7))))
					draw_texture_rect(ftx, Rect2(Vector2(-fsz, -fsz) * 0.5, Vector2(fsz, fsz)), false, col.lightened(0.15))
					draw_set_transform(Vector2.ZERO)
					continue
				var d := Vector2.from_angle(f.rot)
				var o := d.orthogonal()
				draw_colored_polygon(PackedVector2Array([f.p + d * 7 * s, f.p + o * 3 * s, f.p - d * 5 * s + o * 1.5 * s, f.p - o * 3.5 * s]), col)
				draw_line(f.p - d * 4 * s, f.p + d * 6 * s, Color(col.darkened(0.35), a), 1.0)
			"drop":
				var vv: Vector2 = f.v
				var tail := vv.normalized() * minf(vv.length() * 0.03, 10.0) * s
				draw_line(f.p - tail, f.p, Color(col, a * 0.7), 3.0 * s)
				draw_circle(f.p, 2.6 * s, col)
				draw_circle(f.p - Vector2(0.8, 0.8) * s, 0.9 * s, Color(1, 1, 1, 0.6 * a))
			"rain":
				draw_line(f.p, f.p + Vector2(0, 9 * s / 3.0), col, 2.0)
			"dirt":
				draw_rect(Rect2(f.p - Vector2(2, 2) * s, Vector2(4, 4) * s), col)
			"petal":
				var pts := PackedVector2Array()
				for i in 8:
					var an := i * TAU / 8.0
					pts.append(f.p + Vector2(cos(an) * 6.0 * s, sin(an) * 3.0 * s * absf(sin(f.rot))).rotated(f.rot * 0.3))
				draw_colored_polygon(pts, col)
			_:
				draw_circle(f.p, 2.2 * s, col)
				draw_circle(f.p, 4.5 * s, Color(col, a * 0.25))
	for fl in floaters:
		var u2: float = fl.t / 1.4
		var pop := 1.0 + 0.6 * exp(-fl.t * 10.0) * sin(fl.t * 30.0)
		var fs := int((38 if fl.big else 24) * pop)
		var a2 := clampf((1.0 - u2) / 0.3, 0.0, 1.0)
		_t(fl.p + Vector2(0, -60.0 * (1.0 - exp(-fl.t * 3.0))), fl.s, m.metal, fs, Color(fl.col, a2), true)

## Plant bits stuck on the glass: a slap (squash), a cling, then they slide down and drop off.
func _draw_splats() -> void:
	for sp in splats:
		if sp.t < 0.0:
			continue
		var tx: Texture2D = sp.tex
		if tx == null:
			continue
		var a := clampf((2.8 - sp.t) / 0.5, 0.0, 1.0)
		var slap := 1.0 + 0.5 * exp(-sp.t * 14.0)
		var sz: float = sp.sz * slap
		var pos: Vector2 = sp.p + Vector2(0, sp.vy)
		draw_set_transform(pos + Vector2(4, 6), sp.rot, Vector2(1.0, 0.8))
		draw_texture_rect(tx, Rect2(Vector2(-sz, -sz) * 0.5, Vector2(sz, sz)), false, Color(0, 0, 0, 0.35 * a))
		draw_set_transform(pos, sp.rot, Vector2(1.0, 0.8 + 0.2 / slap))
		draw_texture_rect(tx, Rect2(Vector2(-sz, -sz) * 0.5, Vector2(sz, sz)), false, Color(Color(sp.col).lightened(0.1), a))
		draw_set_transform(Vector2.ZERO)

## Merges and fusions are no longer instant (Nero 11:05): the partner leaps from its own square in
## an arc, trailing sap, and lands in the other; the splatter and the shout come on impact.
var flights: Array = []
var last_drop := Vector2.ZERO
var reveal_hold := 0.0

func _plant_base(q: Vector2i) -> Vector2:
	var fr := _foot_rect(q)
	return Vector2(fr.get_center().x, fr.end.y - CELL * 0.08)

func _fly(c: Dictionary, from: Vector2, to: Vector2, dur: float, kind: String, q: Vector2i, x: Dictionary) -> void:
	if m.reduce_motion:
		_juice(kind, q, x)
		return
	reveal_hold = dur + 1.1   # let the landing and the splatter play before any full-screen reveal
	flights.append({"c": c, "from": from, "to": to, "t": 0.0, "dur": dur, "kind": kind, "q": q, "x": x, "done": false})
	squish[q] = [0.0, 0.12]
	_qsfx("q_titan" if kind == "titan" else ("q_fuse" if kind == "fuse" else "q_merge"), 0.03)


## Auto sow (Nero 11:05: "auto sow (selects tiles automatically)"). AUTO_SOW: "one" = a Sow button
## that plants the picked seed on the best free square; "all" = Sow all fills every free square;
## "both" = the two buttons side by side.
static var AUTO_SOW := "both"
var sow_q: Array = []   # squares waiting to be sown by Sow all, one every 0.08 s for a cascade
var sow_t := 0.0

func _free_soil() -> Array:
	var out: Array = []
	for q in R.squares():
		if R.can_sow(q):
			out.append(q)
	return out

## Best square: beside a plant of the same species (a merge waiting to happen), near a pond, then
## near the middle of the bed.
func _best_spot(sp: String, taken: Array = []) -> Vector2i:
	var best := Vector2i(-1, -1)
	var bs := -1e9
	var cen := Vector2(R.size()) * 0.5
	for q in _free_soil():
		if q in taken:
			continue
		var sc := -Vector2(q).distance_to(cen) * 0.3
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = q + d
			if not R.inside(n):
				continue
			var c := R.plant(n)
			if not c.is_empty() and str(c.species) == sp.split("+")[0]:
				sc += 5.0
			if R.at(n).t == "pond":
				sc += 3.0
		for t2 in taken:
			if (t2 - q).length_squared() == 1:
				sc += 4.0
		if sc > bs:
			bs = sc
			best = q
	return best

func _auto_sow(all: bool) -> void:
	if not R.has_seed(seed):
		_toast("No %s seeds left. Seeds picks another; the Merch Stand has packets." % D.seed_label(seed))
		return
	var taken: Array = []
	var n := 0
	while true:
		var q := _best_spot(seed, taken)
		if q.x < 0:
			break
		taken.append(q)
		n += 1
		if not all:
			break
		if not (R.unlimited or R.dev_seeds) and n >= R.seed_count(seed):
			break
	if taken.is_empty():
		_toast("No free soil left. Extend the fence, or lift something.")
		return
	sow_q += taken
	sow_t = 0.0
	ring = Vector2i(-1, -1)

func _sow_tick(dt: float) -> void:
	if sow_q.is_empty():
		return
	sow_t -= dt
	if sow_t > 0.0:
		return
	sow_t = 0.08
	var q: Vector2i = sow_q.pop_front()
	if R.sow(q, seed):
		pops[q] = 0.0
		rings.append([q, 0.0, MINT])
		_juice("sow", q)
		if sow_q.is_empty():
			_save()
	else:
		sow_q.clear()


var _jt := {}
func _jtex(n: String) -> Texture2D:
	if not _jt.has(n):
		var p := "res://assets/quiet/juice/%s.png" % n
		_jt[n] = load(p) if ResourceLoader.exists(p) else null
	return _jt[n]

func _frag_tex() -> Texture2D:
	return _jtex("frag_%s_%d" % [["leaf", "petal", "stem"][randi() % 3], randi_range(1, 8)])

## Painted splat in the nearest family: red for reds and the blood water, ichor for dark violets,
## green for everything else.
func _splat_tex(c: Color) -> Texture2D:
	var fam := "green"
	if c.v < 0.3 or (c.h > 0.7 and c.h < 0.9 and c.s > 0.3 and c.v < 0.55):
		fam = "ichor"
	elif (c.h < 0.06 or c.h > 0.9) and c.s > 0.45:
		fam = "red"
	return _jtex("splat_%s_%d" % [fam, randi_range(1, 6)])

func _prop(n: String, at: Vector2, life: float, kind: String) -> void:
	var tx := _jtex(n)
	if tx != null and not m.reduce_motion:
		props.append({"tex": tx, "p": at, "t": 0.0, "life": life, "kind": kind})
