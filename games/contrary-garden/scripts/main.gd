extends Control
## Contrary Garden: screen, input, heavy metal effects. Rules live in garden.gd.

const D := preload("res://scripts/data.gd")
const GardenT := preload("res://scripts/garden.gd")

# Pastel metal palette (Nero, 2026-12-07: keep it, it sharpens the oxymoron)
const C_SKY := Color("#e9dcf2")
const C_SKY2 := Color("#f7e3d7")
const C_SOIL := Color("#8a5a44")
const C_SOIL2 := Color("#7b4e3b")
const C_PATH := Color("#efe3d3")
const C_INK := Color("#1d1024")
const C_INK_SOFT := Color("#5a4466")
const C_BLOOD := Color("#c2243b")
const C_EMBER := Color("#ff9a3c")
const C_VOID := Color("#7b3fe4")
const C_MINT := Color("#bfe3c8")
const C_PANEL := Color(1, 1, 1, 0.72)
const C_LILAC := Color("#c9a6dc")   # Thorn Lilac, Pastel Metal sheet addition
const C_SPECTRE := Color("#e6dcff")

const CELL := 82.0
const PLOT := Vector2(112, 196)

var g: Garden
var metal: Font
var rocker: Font
var body: Font

var gesture := "baptise"
var seed_species := "daisy"
var hover := Vector2i(-1, -1)
var mode_gentle := false
var reduce_motion := false
var history: Array = []
var save := {"discovered": {}, "unlocked": D.STARTER_SPECIES.duplicate(), "greenhouse": false, "years": 0, "wins": 0}

# effects
var fx: Array = []
var shake := 0.0
var flash := 0.0
var flash_col := Color.WHITE
var anim_queue: Array = []
var anim_t := 0.0
var t_total := 0.0
var screen := "title"   # title, play, end, herbarium
var toast := ""
var toast_t := 0.0
var stamp := ""
var stamp_t := 0.0
var abstain_t := 0.0
var forecast := {}            # cell -> epitaph, for the grave forecast
var forecast_key := ""
var bang := {}                # cell -> time left of the headbang
var hitstop := 0.0
var flying: Array = []        # uprooted plants spinning off screen
var frosted := false          # corpse paint after the Long Frost
var pending_fights: Array = []

# ui nodes
var btns := {}
var seed_btns := {}
var abstain_btn: Button
var undo_btn: Button
var info: RichTextLabel
var side: RichTextLabel
var dispatch_lbl: RichTextLabel
var offer_box: HBoxContainer
var ui_root: Control
var title_root: Control
var end_root: Control
var herb_root: Control
var top: Control
var cv: CanvasItem

var audio := {}

func _ready() -> void:
	metal = load("res://assets/fonts/MetalMania-Regular.ttf")
	rocker = load("res://assets/fonts/NewRocker-Regular.ttf")
	body = load("res://assets/fonts/Inter.ttf")
	_load_save()
	_load_audio()
	_build_ui()
	_show_title()

# ================================================================= save

func _load_save() -> void:
	var cf := ConfigFile.new()
	if cf.load("user://contrary_garden.cfg") == OK:
		for k in save.keys():
			save[k] = cf.get_value("save", k, save[k])

func _write_save() -> void:
	var cf := ConfigFile.new()
	for k in save.keys():
		cf.set_value("save", k, save[k])
	cf.save("user://contrary_garden.cfg")

func _unlocked() -> Array:
	return D.SPECIES_ORDER.duplicate() if save.greenhouse else save.unlocked

# ================================================================= audio

func _load_audio() -> void:
	for n in ["chord", "riff", "ambient", "frost", "slam"]:
		var path := "res://assets/audio/%s.wav" % n
		if ResourceLoader.exists(path):
			var p := AudioStreamPlayer.new()
			p.stream = load(path)
			p.volume_db = -6.0 if n != "ambient" else -14.0
			add_child(p)
			audio[n] = p
	if audio.has("ambient"):
		var s: AudioStreamWAV = audio.ambient.stream
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_end = s.data.size() / 2
		audio.ambient.play()

func _sfx(n: String) -> void:
	if audio.has(n):
		audio[n].play()

# ================================================================= UI build

func _label(parent: Node, text: String, font: Font, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	parent.add_child(l)
	return l

func _button(parent: Node, text: String, size: int = 22) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_override("font", metal)
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", C_INK)
	b.add_theme_color_override("font_hover_color", C_BLOOD)
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#f8efe6")
	sb.border_color = C_INK
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	var hv := sb.duplicate()
	hv.bg_color = Color("#fff7ef")
	hv.border_color = C_BLOOD
	var pr := sb.duplicate()
	pr.bg_color = C_INK
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", hv)
	b.add_theme_stylebox_override("pressed", pr)
	b.add_theme_stylebox_override("focus", hv)
	parent.add_child(b)
	return b

func _rich(parent: Node, size: int) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.add_theme_font_override("normal_font", body)
	r.add_theme_font_override("bold_font", rocker)
	r.add_theme_font_size_override("normal_font_size", size)
	r.add_theme_font_size_override("bold_font_size", size + 1)
	r.add_theme_color_override("default_color", C_INK)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r

func _build_ui() -> void:
	ui_root = Control.new()
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui_root)

	var panel := VBoxContainer.new()
	panel.position = Vector2(730, 86)
	panel.size = Vector2(530, 620)
	panel.add_theme_constant_override("separation", 8)
	ui_root.add_child(panel)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	panel.add_child(grid)
	for k in D.GESTURE_ORDER:
		var b := _button(grid, D.GESTURES[k].label, 22)
		b.custom_minimum_size = Vector2(170, 44)
		b.tooltip_text = D.GESTURES[k].help
		b.pressed.connect(_pick_gesture.bind(k))
		btns[k] = b

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	panel.add_child(row)
	_label(row, "Seed:", rocker, 17, C_INK_SOFT)
	for sp in D.SPECIES_ORDER:
		var b := _button(row, sp.capitalize(), 15)
		b.add_theme_font_override("font", rocker)
		b.custom_minimum_size = Vector2(0, 34)
		b.pressed.connect(_pick_seed.bind(sp))
		seed_btns[sp] = b

	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 6)
	panel.add_child(row2)
	abstain_btn = _button(row2, "ABSTAIN", 26)
	abstain_btn.custom_minimum_size = Vector2(250, 50)
	abstain_btn.tooltip_text = "Do nothing at all today. Three per season. The most metal move."
	abstain_btn.pressed.connect(_do_abstain)
	var fire := StyleBoxFlat.new()
	fire.bg_color = Color("#2a0f1c")
	fire.border_color = C_EMBER
	fire.set_border_width_all(3)
	fire.set_corner_radius_all(4)
	abstain_btn.add_theme_stylebox_override("normal", fire)
	abstain_btn.add_theme_color_override("font_color", C_EMBER)
	undo_btn = _button(row2, "Undo", 18)
	undo_btn.custom_minimum_size = Vector2(90, 50)
	undo_btn.pressed.connect(_undo)
	var herb := _button(row2, "Herbarium", 18)
	herb.custom_minimum_size = Vector2(140, 50)
	herb.pressed.connect(_show_herbarium)

	info = _rich(panel, 15)
	info.custom_minimum_size = Vector2(530, 96)
	side = _rich(panel, 14)
	side.custom_minimum_size = Vector2(530, 60)
	offer_box = HBoxContainer.new()
	offer_box.add_theme_constant_override("separation", 6)
	panel.add_child(offer_box)
	dispatch_lbl = _rich(panel, 15)
	dispatch_lbl.custom_minimum_size = Vector2(530, 100)

	_build_title()
	_build_end()
	_build_herbarium()
	top = Control.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top)
	top.draw.connect(_draw_top)

func _overlay_root() -> Control:
	var r := ColorRect.new()
	r.color = Color(0.11, 0.05, 0.14, 0.88)
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(r)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.add_child(cc)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 14)
	v.custom_minimum_size = Vector2(760, 0)
	cc.add_child(v)
	return r

func _build_title() -> void:
	title_root = _overlay_root()
	var v: VBoxContainer = title_root.get_child(0).get_child(0)
	var t := _label(v, "Contrary Garden", metal, 76, Color("#f1d6ff"))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var s := _label(v, "My Grass Looks Darker", rocker, 30, C_EMBER)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var p := _label(v, "The only enemy in this garden is the gardener.", body, 18, Color("#e9dcf2"))
	p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var b1 := _button(v, "Begin the year (Hardcore)", 28)
	b1.pressed.connect(_start.bind(false))
	var b2 := _button(v, "Begin the year (Gentle: undo allowed)", 22)
	b2.pressed.connect(_start.bind(true))
	var gh := CheckButton.new()
	gh.text = "Open the greenhouse (unlock every seed and form now)"
	gh.button_pressed = save.greenhouse
	gh.add_theme_color_override("font_color", Color("#e9dcf2"))
	gh.toggled.connect(func(on): save.greenhouse = on; _write_save())
	v.add_child(gh)
	var rm := CheckButton.new()
	rm.text = "Reduce motion (no shaking or flashing)"
	rm.add_theme_color_override("font_color", Color("#e9dcf2"))
	rm.toggled.connect(func(on): reduce_motion = on)
	v.add_child(rm)
	var how := _rich(v, 14)
	how.add_theme_color_override("default_color", Color("#e9dcf2"))
	how.text = "[center]Each day you must make one gesture. Every gesture disturbs the squares in its shape, and a disturbed plant loses its [b]stillness[/b]. Plants evolve only when left still long enough. Touching plants fight each night; a plant that loses and lives earns a scar, and only scarred plants reach their final form. On the last night of Winter, the Long Frost kills every seedling. Skip a day with an Abstain: three per season.[/center]"

func _build_end() -> void:
	end_root = _overlay_root()
	end_root.visible = false

func _build_herbarium() -> void:
	herb_root = _overlay_root()
	herb_root.visible = false

# ================================================================= flow

func _show_title() -> void:
	screen = "title"
	title_root.visible = true
	end_root.visible = false
	herb_root.visible = false
	ui_root.visible = false
	queue_redraw()

func _start(gentle: bool) -> void:
	mode_gentle = gentle
	g = GardenT.new()
	g.discovered = save.discovered.duplicate()
	frosted = false
	g.setup(randi() % 1000000, _unlocked())
	history.clear()
	seed_species = "daisy"
	title_root.visible = false
	ui_root.visible = true
	screen = "play"
	_sfx("slam")
	_burst(PLOT + Vector2(CELL * 3, CELL * 3), "lightning", 1)
	_refresh()

func _pick_gesture(k: String) -> void:
	gesture = k
	_refresh()

func _pick_seed(sp: String) -> void:
	if g.seeds.get(sp, 0) > 0:
		seed_species = sp
		gesture = "sow"
	_refresh()

func _do_abstain() -> void:
	if screen != "play" or not anim_queue.is_empty():
		return
	var snap := g.snapshot()
	_note_fights()
	if g.abstain():
		history.append(snap)
		_sfx("riff")
		_abstain_fx()
		_react("abstain")
		_after_night()

func _undo() -> void:
	if not mode_gentle or history.is_empty():
		return
	g.restore(history.pop_back())
	_toast("Undone. The Gods of Death look away, politely.")
	_refresh()

func _cell_at(pos: Vector2) -> Vector2i:
	var q := (pos - PLOT) / CELL
	var p := Vector2i(floori(q.x), floori(q.y))
	return p if g and g.inside(p) else Vector2i(-1, -1)

func _gui_input(e: InputEvent) -> void:
	if screen != "play":
		return
	if e is InputEventMouseMotion:
		var p := _cell_at(e.position)
		if p != hover:
			hover = p
			_refresh()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if not anim_queue.is_empty():
			anim_queue.pop_front()
			anim_t = 0.0
			return
		var p := _cell_at(e.position)
		if p.x < 0:
			return
		var why := g.can_do(gesture, p, seed_species)
		if why != "":
			_toast(why)
			return
		var snap := g.snapshot()
		var center := PLOT + Vector2(p) * CELL + Vector2(CELL, CELL) / 2
		_gesture_fx(gesture, center, p)
		g.act(gesture, p, seed_species)
		history.append(snap)
		for q in g.ripple_squares(gesture, p):
			bang[q] = 0.35
		_stamp(D.GESTURES[gesture].label)
		_react("raise" if gesture == "stone" else gesture)
		if g.gestures_today >= GardenT.MAX_GESTURES:
			_note_fights()
			g.end_day()
			_after_night()
		else:
			_refresh()

func _unhandled_key_input(e: InputEvent) -> void:
	if screen != "play" or not (e is InputEventKey) or not e.pressed:
		return
	var keys := {KEY_1: "baptise", KEY_2: "sever", KEY_3: "sow", KEY_4: "stone", KEY_5: "uproot", KEY_6: "coax"}
	if keys.has(e.keycode):
		_pick_gesture(keys[e.keycode])
	elif e.keycode == KEY_A:
		_do_abstain()
	elif e.keycode == KEY_Z and e.ctrl_pressed:
		_undo()
	elif e.keycode == KEY_SPACE and not anim_queue.is_empty():
		anim_queue.pop_front()
		anim_t = 0.0

func _note_fights() -> void:
	pending_fights = g.contests()

func _after_night() -> void:
	for e in pending_fights:
		if e.winner == -1 or e.has("border"):
			continue
		var a := PLOT + Vector2(e.a) * CELL + Vector2(CELL, CELL) / 2
		var b := PLOT + Vector2(e.b) * CELL + Vector2(CELL, CELL) / 2
		_burst(a.lerp(b, 0.5), "spark", 10, C_EMBER)
		var loser: Vector2i = e.b if e.winner == 0 else e.a
		fx.append({"kind": "slash", "pos": PLOT + Vector2(loser) * CELL + Vector2(CELL, CELL) / 2, "vel": Vector2.ZERO, "life": 0.25, "max": 0.25, "size": 22.0, "col": C_BLOOD})
	if not pending_fights.is_empty():
		_kick(6)
	pending_fights = []
	for d in g.deaths:
		var c := PLOT + Vector2(d.pos) * CELL + Vector2(CELL, CELL) / 2
		_burst(c, "smoke", 14)
		_burst(c, "shard", 10)
	for ev in g.events:
		anim_queue.append(ev)
		if ev.first:
			save.discovered[ev.name] = true
			# discovering a final form unlocks the next species for good
			if ev.form.ends_with("F"):
				for sp in D.SPECIES_ORDER:
					if not sp in save.unlocked:
						save.unlocked.append(sp)
						_toast("New seed unlocked forever: %s." % sp)
						break
	if not g.events.is_empty():
		anim_t = 0.0
		_sfx("riff")
		_react("evolve")
	elif not g.deaths.is_empty():
		_react("death")
	if g.day_in_season() == 1 and g.day > 1:
		_burst(Vector2(640, 360), "lightning", 2)
	elif not g.over:
		_burst(Vector2(randf_range(760, 1240), 30), "lightning", 1)
		_kick(3)
	if g.over:
		save.years += 1
		if g.won:
			save.wins += 1
		_write_save()
		_sfx("frost")
		_frost_fx()
		_show_end_later()
	elif not g.events.is_empty():
		_write_save()
	_refresh()

func _show_end_later() -> void:
	await get_tree().create_timer(2.2 if anim_queue.is_empty() else 5.0).timeout
	while not anim_queue.is_empty():
		await get_tree().create_timer(0.3).timeout
	_show_end()

func _show_end() -> void:
	screen = "end"
	for ch in end_root.get_child(0).get_child(0).get_children():
		ch.queue_free()
	var v: VBoxContainer = end_root.get_child(0).get_child(0)
	var t := _label(v, "The Commission Stands" if g.won else "The Frost Has Spoken", metal, 60, C_EMBER if g.won else Color("#cfe3ff"))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var alive := 0
	var grand := 0
	var graves := 0
	for c in g.cells:
		if c.type == "plant":
			alive += 1
			if GardenT.stage(c) == 2:
				grand += 1
		elif c.type == "grave":
			graves += 1
	var r := _rich(v, 18)
	r.add_theme_color_override("default_color", Color("#f3e8f7"))
	var verdict := "Every living thing in your garden fought and lived. The Skulled Ones call you, with great disgust, a Master Caretaker." if (alive > 0 and graves == 0) else ("The Gods of Death nod, slowly." if g.won else "The Gods of Death are not angry. Only disappointed.")
	r.text = "[center]Commission: [b]%s[/b] %s\nSurvivors: %d   Final forms: %d   Graves: %d\n\n%s\n\nYear code: %d · Years tended: %d · Commissions won: %d[/center]" % [g.commission.name, "survived the Frost." if g.won else "did not survive.", alive, grand, graves, verdict, g.seed_code, save.years, save.wins]
	var b := _button(v, "Begin another year", 26)
	b.pressed.connect(func(): end_root.visible = false; _start(mode_gentle))
	var b2 := _button(v, "Back to the gate", 20)
	b2.pressed.connect(func(): end_root.visible = false; _show_title())
	end_root.visible = true
	ui_root.visible = false

func _show_herbarium() -> void:
	for ch in herb_root.get_child(0).get_child(0).get_children():
		ch.queue_free()
	var v: VBoxContainer = herb_root.get_child(0).get_child(0)
	var t := _label(v, "The Herbarium", metal, 54, Color("#f1d6ff"))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var r := _rich(v, 15)
	r.add_theme_color_override("default_color", Color("#f3e8f7"))
	var txt := "[center]"
	for sp in D.SPECIES_ORDER:
		var line := "[b]%s[/b]   " % sp.capitalize()
		for k in ["S", "A", "B", "AF", "BF"]:
			var n: String = D.SPECIES[sp].forms[k]
			line += (n if (save.discovered.has(n) or save.greenhouse) else "? ? ?") + "   ·   "
		txt += line.trim_suffix("   ·   ") + "\n"
	txt += "\nUnknown forms show as ? ? ?. A riddle: adults turn by what stands beside them; final forms come only to the scarred.[/center]"
	r.text = txt
	var b := _button(v, "Close", 22)
	b.pressed.connect(func(): herb_root.visible = false)
	herb_root.visible = true

func _react(event: String) -> void:
	var r := g.reaction(event)
	if not r.is_empty():
		_toast("%s: %s" % [g.neighbour_name(r[0]), r[1]])

func _stamp(t: String) -> void:
	stamp = t.to_upper()
	stamp_t = 0.6

func _end_day() -> void:
	if screen == "play" and anim_queue.is_empty() and g.end_day():
		_after_night()

func _toast(s: String) -> void:
	toast = s
	toast_t = clampf(1.5 + s.length() / 30.0, 2.6, 7.0)

# ================================================================= refresh

func _refresh() -> void:
	if g == null:
		queue_redraw()
		return
	for k in btns:
		var b: Button = btns[k]
		b.modulate = Color(1, 1, 1) if k == gesture else Color(1, 1, 1, 0.78)
		b.add_theme_color_override("font_color", C_BLOOD if k == gesture else C_INK)
	var un := _unlocked()
	for sp in seed_btns:
		var b: Button = seed_btns[sp]
		var n: int = g.seeds.get(sp, 0)
		b.visible = sp in un or n > 0
		b.text = "%s %d" % [sp.capitalize(), n]
		b.disabled = n <= 0
		b.add_theme_color_override("font_color", C_BLOOD if (sp == seed_species and gesture == "sow") else C_INK)
	abstain_btn.text = "ABSTAIN x%d" % g.abstains
	abstain_btn.disabled = g.abstains <= 0
	undo_btn.visible = mode_gentle
	undo_btn.disabled = history.is_empty()

	# grave forecast for the hovered gesture (same rules as the night)
	var fk := "%s|%s|%s|%d|%d" % [gesture, hover, seed_species, g.day, history.size()]
	if fk != forecast_key:
		forecast_key = fk
		forecast = {}
		if hover.x >= 0 and g.can_do(gesture, hover, seed_species) == "" and GardenT.MAX_GESTURES - g.gestures_today <= 1:
			for d in g.forecast(gesture, hover, seed_species).deaths:
				forecast[d.pos] = d.epitaph
	# info about the hovered square
	var t := "[b]%s[/b]: %s" % [D.GESTURES[gesture].label, D.GESTURES[gesture].help]
	if gesture == "sow":
		t += " Seed: [b]%s[/b]." % seed_species
	if hover.x >= 0:
		var c := g.at(hover)
		match c.type:
			"plant":
				var need := g.still_needed(c)
				var nxt := ""
				if GardenT.stage(c) == 0:
					nxt = "becomes %s" % D.SPECIES[c.species].forms[g.adult_branch(hover)]
				elif GardenT.stage(c) == 1:
					nxt = "final form needs a scar" if c.scars < 1 else "becomes %s" % D.SPECIES[c.species].forms[c.form + "F"]
				else:
					nxt = "final form"
				t = "[b]%s[/b] (%s)\nStillness %d/%d, %s.  Water %d (drinks %d tonight).  Scars %d.  Fury %d.  Power %d.%s%s" % [
					GardenT.form_name(c), D.SPECIES[c.species].common, c.still, need, nxt, c.water, g.thirst(c), c.scars, c.get("fury", 0), g.power(c),
					"  Sheltered by stones." if g.sheltered(hover) else "", "  Severed: not fighting." if c.trim > 0 else ""]
			"grave":
				t = "[b]Here lies the %s.[/b]\n%s" % [c.name, c.epitaph]
			"stone":
				t = "[b]A stone.[/b] Plants beside a stone turn into their first adult form. Two stones beside a plant shelter it from ripples."
	if not forecast.is_empty():
		t += "\n[color=#c2243b][b]Grave forecast:[/b] this ends with %d death%s tonight.[/color]" % [forecast.size(), "" if forecast.size() == 1 else "s"]
	info.text = t

	var s := "[b]Day %d of %d[/b] · %s, day %d · Commission: [b]%s[/b] alive after the Long Frost." % [g.day, D.YEAR_DAYS, g.season_name(), g.day_in_season(), g.commission.name]
	for n in g.neighbours:
		s += "\n" + g.plan_text(n)
	side.text = s

	for ch in offer_box.get_children():
		ch.queue_free()
	if not g.offer.is_empty():
		_label(offer_box, "Sister Vex offers 2 %s seeds for one Abstain." % g.offer.species, body, 14, C_INK)
		var y := _button(offer_box, "Take", 16)
		y.pressed.connect(func(): if g.take_offer(): _refresh())
		var no := _button(offer_box, "Decline", 16)
		no.pressed.connect(func(): g.decline_offer(); _refresh())

	var dsp := g.dispatch()
	dispatch_lbl.text = "[b]%s, over the fence:[/b]\n[i]\"%s\"[/i]" % [g.neighbour_name(dsp[0]), dsp[1]]
	queue_redraw()

# ================================================================= effects

func _process(dt: float) -> void:
	t_total += dt
	if hitstop > 0:
		hitstop -= dt
		queue_redraw()
		if top:
			top.queue_redraw()
		return
	for f in flying:
		f.t += dt
		f.pos += f.vel * dt
		f.vel.y += 900 * dt
	flying = flying.filter(func(f): return f.t < 1.4)
	var alive: Array = []
	for p in fx:
		if p.get("delay", 0.0) > 0:
			p.delay -= dt
			alive.append(p)
			continue
		p.life -= dt
		if p.life > 0:
			p.pos += p.vel * dt
			p.vel += p.get("grav", Vector2.ZERO) * dt
			p.vel *= p.get("drag", 1.0)
			alive.append(p)
	fx = alive
	shake = maxf(0.0, shake - dt * 30.0)
	flash = maxf(0.0, flash - dt * 2.5)
	if toast_t > 0:
		toast_t -= dt
	stamp_t = maxf(0.0, stamp_t - dt)
	abstain_t = maxf(0.0, abstain_t - dt)
	for k in bang.keys():
		bang[k] -= dt
		if bang[k] <= 0:
			bang.erase(k)
	if not anim_queue.is_empty():
		var before := anim_t
		anim_t += dt
		if before < 0.55 and anim_t >= 0.55:
			var ev: Dictionary = anim_queue[0]
			_evolve_fx(ev)
		if anim_t > 2.6:
			anim_queue.pop_front()
			anim_t = 0.0
	if screen == "play" and randf() < dt * 3.0:
		# drifting embers, always
		fx.append({"kind": "ember", "pos": Vector2(randf_range(0, 1280), 730), "vel": Vector2(randf_range(-10, 10), randf_range(-40, -20)), "life": 9.0, "max": 9.0, "size": randf_range(1.5, 3.0), "col": C_EMBER})
	queue_redraw()
	if top:
		top.queue_redraw()

func _hit(sec: float) -> void:
	hitstop = minf(sec, 0.06) if reduce_motion else sec

func _kick(amount: float) -> void:
	if not reduce_motion:
		shake = maxf(shake, amount)

func _flash(c: Color, a: float) -> void:
	if not reduce_motion:
		flash_col = c
		flash = a

func _burst(at: Vector2, kind: String, n: int, col: Color = C_EMBER) -> void:
	for i in n:
		var a := randf() * TAU
		var sp := randf_range(60, 260)
		var p := {"kind": kind, "pos": at, "vel": Vector2.from_angle(a) * sp, "life": randf_range(0.5, 1.1), "size": randf_range(2, 5), "col": col}
		match kind:
			"spark":
				p.grav = Vector2(0, 400)
			"ember":
				p.vel = Vector2.from_angle(a) * sp * 0.4 + Vector2(0, -60)
				p.life = randf_range(0.8, 1.6)
			"shard":
				p.grav = Vector2(0, 600)
				p.rot = randf() * TAU
				p.col = col
			"smoke":
				p.vel *= 0.25
				p.life = randf_range(0.8, 1.4)
				p.size = randf_range(8, 16)
				p.col = Color(0.25, 0.2, 0.3, 0.6)
			"lightning":
				p.vel = Vector2.ZERO
				p.life = 0.35
				p.seed = randi()
				p.pos = at
			"ring":
				p.vel = Vector2.ZERO
				p.life = 0.6
		p.max = p.life
		fx.append(p)

func _gesture_fx(k: String, at: Vector2, cell: Vector2i) -> void:
	_sfx("chord")
	var order := 0
	for q in g.ripple_squares(k, cell):
		var cc := PLOT + Vector2(q) * CELL + Vector2(CELL, CELL) / 2
		var ringc := Color("#bfe3c8") if k == "baptise" else C_BLOOD
		fx.append({"kind": "ring", "pos": cc, "vel": Vector2.ZERO, "life": 0.45, "max": 0.45, "size": 30.0, "col": ringc, "delay": order * 0.06})
		order += 1
	match k:
		"baptise":
			_burst(at, "spark", 24, Color("#9fd8ff"))
			_burst(at, "smoke", 6, Color("#f7c9b0"))
			_kick(4)
			_hit(0.05)
			_toast("Baptised in holy water. It hisses.")
		"sever":
			fx.append({"kind": "slash", "pos": at, "vel": Vector2.ZERO, "life": 0.3, "max": 0.3, "size": 50.0, "col": C_BLOOD})
			_burst(at, "shard", 10, Color("#7fb069"))
			_burst(at, "spark", 12, C_EMBER)
			_kick(8)
			_hit(0.09)
		"sow":
			fx.append({"kind": "meteor", "pos": at + Vector2(-60, -260), "vel": Vector2(200, 866), "life": 0.3, "max": 0.3, "size": 6.0, "col": C_EMBER})
			_burst(at, "ember", 26)
			_burst(at, "smoke", 6, Color("#7b4e3b"))
			_kick(6)
			_hit(0.06)
			fx.append({"kind": "firering", "pos": at, "vel": Vector2.ZERO, "life": 0.7, "max": 0.7, "size": 36.0, "col": C_EMBER})
		"stone":
			_burst(at, "smoke", 14)
			_burst(at, "shard", 12, Color("#8d8296"))
			_kick(12)
			_hit(0.1)
			_sfx("slam")
		"uproot":
			var uc := g.at(cell)
			if uc.type == "plant":
				flying.append({"c": uc.duplicate(true), "pos": at + Vector2(0, 16), "vel": Vector2(randf_range(-260, 260), -620), "t": 0.0})
			_burst(at, "shard", 18, C_SOIL)
			_hit(0.09)
			_burst(at, "smoke", 8)
			_kick(8)
		"coax":
			for i in 14:
				var a := float(i) / 14.0 * TAU
				fx.append({"kind": "rune", "pos": at + Vector2.from_angle(a) * 34, "vel": Vector2.from_angle(a + PI / 2) * 60, "life": 0.9, "max": 0.9, "size": 7.0, "col": C_VOID})

func _abstain_fx() -> void:
	abstain_t = 2.0
	for y in D.SIZE:
		for x in D.SIZE:
			if g.at(Vector2i(x, y)).type == "plant":
				var c := PLOT + Vector2(x, y) * CELL + Vector2(CELL, CELL) / 2
				for i in 4:
					fx.append({"kind": "ember", "pos": c + Vector2(randf_range(-14, 14), 0), "vel": Vector2(randf_range(-8, 8), randf_range(-50, -25)), "life": 2.0, "max": 2.0, "size": 2.5, "col": C_EMBER})
	_flash(C_EMBER, 0.4)
	_burst(Vector2(PLOT.x + CELL * 3, PLOT.y + CELL * 3), "lightning", 1)
	fx.append({"kind": "firering", "pos": PLOT + Vector2(CELL * 3, CELL * 3), "vel": Vector2.ZERO, "life": 1.6, "max": 1.6, "size": CELL * 3.3, "col": C_EMBER})
	for y in D.SIZE:
		for x in D.SIZE:
			bang[Vector2i(x, y)] = 2.0
	_kick(14)
	_hit(0.15)
	_toast("ABSTAINED. The garden holds its breath.")

func _evolve_fx(ev: Dictionary) -> void:
	var at := PLOT + Vector2(ev.pos) * CELL + Vector2(CELL, CELL) / 2
	_burst(Vector2(640, 330), "lightning", 3)
	_burst(Vector2(640, 330), "ember", 60)
	_burst(Vector2(640, 330), "shard", 30, D.SPECIES[ev.species].petal)
	fx.append({"kind": "ring", "pos": Vector2(640, 330), "vel": Vector2.ZERO, "life": 0.8, "max": 0.8, "size": 260.0, "col": C_EMBER})
	_burst(at, "ember", 20)
	_flash(C_SPECTRE, 0.6)
	_kick(18)
	_hit(0.15)
	_sfx("slam")

func _frost_fx() -> void:
	frosted = true
	_flash(Color("#dff3ff"), 0.6)
	for i in 90:
		fx.append({"kind": "snow", "pos": Vector2(randf_range(0, 1280), randf_range(-200, 0)), "vel": Vector2(randf_range(-20, 20), randf_range(60, 140)), "life": 6.0, "max": 6.0, "size": randf_range(2, 4), "col": Color.WHITE})
	_kick(14)

# ================================================================= drawing

func _draw() -> void:
	cv = self
	var off := Vector2(randf_range(-shake, shake), randf_range(-shake, shake)) if shake > 0 else Vector2.ZERO
	cv.draw_set_transform(off)
	_draw_backdrop()
	if g != null and screen != "title":
		_draw_header()
		_draw_neighbours()
		_draw_plot()
		_draw_telegraph()
		_draw_hover()
	cv.draw_set_transform(Vector2.ZERO)

## Drawn above every button: effects, the evolution show, flashes and toasts.
func _draw_top() -> void:
	cv = top
	var off := Vector2(randf_range(-shake, shake), randf_range(-shake, shake)) if shake > 0 else Vector2.ZERO
	cv.draw_set_transform(off)
	_draw_fx()
	if not anim_queue.is_empty():
		_draw_evolution(anim_queue[0], anim_t)
	for f in flying:
		cv.draw_set_transform(f.pos + off, f.t * 9.0, Vector2.ONE)
		_draw_plant(Vector2.ZERO, f.c, 1.0, 0.0)
	cv.draw_set_transform(Vector2.ZERO)
	if screen == "play" and anim_queue.is_empty():
		for q in forecast.keys():
			var gc := PLOT + Vector2(q) * CELL + Vector2(CELL / 2, 14)
			cv.draw_rect(Rect2(gc + Vector2(-9, -6), Vector2(18, 18)), Color("#d9d2e3"))
			cv.draw_circle(gc + Vector2(0, -6), 9, Color("#d9d2e3"))
			cv.draw_string(metal, gc + Vector2(-5, 9), "x", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, C_BLOOD)
	if abstain_t > 0:
		var a := minf(1.0, abstain_t) * minf(1.0, (2.0 - abstain_t) * 3.0)
		cv.draw_rect(Rect2(Vector2.ZERO, size), Color(0.11, 0.05, 0.14, 0.6 * a))
		var w := metal.get_string_size("ABSTAIN", HORIZONTAL_ALIGNMENT_LEFT, -1, 110).x
		cv.draw_string(metal, Vector2(640 - w / 2, 390), "ABSTAIN", HORIZONTAL_ALIGNMENT_LEFT, -1, 110, Color(C_EMBER, a))
		for i in 24:
			var ang := float(i) / 24 * TAU + t_total
			var base := Vector2(640, 350) + Vector2.from_angle(ang) * Vector2(300, 120)
			cv.draw_colored_polygon(PackedVector2Array([base + Vector2(-6, 0), base + Vector2(0, -26 * a), base + Vector2(6, 0)]), Color(C_EMBER, a * 0.8))
	if stamp_t > 0:
		var a2 := minf(1.0, stamp_t * 3.0)
		var fs := int(70 + (0.6 - stamp_t) * 40)
		var w2 := metal.get_string_size(stamp, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		cv.draw_string(metal, Vector2(PLOT.x + CELL * 3 - w2 / 2, PLOT.y + CELL * 3 + 20), stamp, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(C_INK, a2))
	if flash > 0:
		cv.draw_rect(Rect2(Vector2.ZERO, size), Color(flash_col, flash * 0.6))
	if toast_t > 0 and toast != "":
		var maxw := 560.0
		var sz := body.get_multiline_string_size(toast, HORIZONTAL_ALIGNMENT_LEFT, maxw, 16)
		var r := Rect2(Vector2(PLOT.x + CELL * 3 - minf(sz.x, maxw) / 2 - 14, 14), Vector2(minf(sz.x, maxw) + 28, sz.y + 16))
		var ta := minf(1.0, toast_t * 2.0)
		cv.draw_rect(r, Color(C_INK, 0.9 * ta))
		cv.draw_rect(r, Color(C_LILAC, ta), false, 2.0)
		cv.draw_multiline_string(body, r.position + Vector2(14, 24), toast, HORIZONTAL_ALIGNMENT_LEFT, maxw, 16, -1, Color(0.95, 0.91, 0.97, ta))

func _draw_backdrop() -> void:
	var h := size.y
	var bands := 24
	for i in bands:
		var t := float(i) / bands
		cv.draw_rect(Rect2(0, h * t, size.x, h / bands + 1), C_SKY.lerp(C_SKY2, t))
	# thorny frame
	for side_i in 2:
		var x := 8.0 if side_i == 0 else size.x - 8.0
		var pts := PackedVector2Array()
		for i in 60:
			pts.append(Vector2(x + sin(i * 0.7) * 4, i * 12.5))
		cv.draw_polyline(pts, Color(C_INK, 0.55), 3.0)
		for i in 30:
			var y := i * 25.0 + 8
			var dir := 1.0 if side_i == 0 else -1.0
			cv.draw_colored_polygon(PackedVector2Array([Vector2(x, y), Vector2(x + dir * 12, y + 4), Vector2(x, y + 7)]), Color(C_INK, 0.55))

func _draw_header() -> void:
	cv.draw_string(metal, Vector2(28, 66), "Contrary Garden", HORIZONTAL_ALIGNMENT_LEFT, -1, 54, C_INK)
	cv.draw_string(rocker, Vector2(34, 98), "My Grass Looks Darker", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, C_BLOOD)
	var d := "Day %d · %s" % [g.day if g.day <= D.YEAR_DAYS else D.YEAR_DAYS, g.season_name()]
	cv.draw_string(metal, Vector2(730, 62), d, HORIZONTAL_ALIGNMENT_LEFT, -1, 46, C_INK)
	# frost countdown bar
	var bar := Rect2(Vector2(730, 72), Vector2(520, 8))
	cv.draw_rect(bar, Color(C_INK, 0.15))
	cv.draw_rect(Rect2(bar.position, Vector2(bar.size.x * float(g.day - 1) / D.YEAR_DAYS, 8)), Color("#9ec9ff"))
	cv.draw_string(body, Vector2(1120, 66), "Long Frost: night %d" % D.YEAR_DAYS, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, C_INK_SOFT)

func _draw_neighbours() -> void:
	for n in g.neighbours:
		for i in D.SIZE:
			var r: Rect2
			if n.side == "east":
				r = Rect2(PLOT + Vector2(CELL * D.SIZE + 12, CELL * i), Vector2(CELL * 0.62, CELL))
			else:
				r = Rect2(PLOT + Vector2(CELL * i, -CELL * 0.62 - 12), Vector2(CELL, CELL * 0.62))
			cv.draw_rect(r.grow(-3), Color("#d9c7e3") if n.id == "vex" else Color("#d8b8b0"))
			var c: Dictionary = n.border[i]
			if c.type == "plant":
				_draw_plant(r.get_center() + Vector2(0, 10), c, 0.62, 0.0)
		# fence
		var a: Vector2
		var b: Vector2
		if n.side == "east":
			a = PLOT + Vector2(CELL * D.SIZE + 6, -6)
			b = a + Vector2(0, CELL * D.SIZE + 12)
		else:
			a = PLOT + Vector2(-6, -6)
			b = a + Vector2(CELL * D.SIZE + 12, 0)
		cv.draw_line(a, b, C_INK, 3)
		var steps := 18
		for k in steps + 1:
			var p := a.lerp(b, float(k) / steps)
			cv.draw_line(p + Vector2(-4, -4), p + Vector2(4, 4), C_INK, 2)
		var label_pos := (PLOT + Vector2(CELL * D.SIZE + 10, CELL * D.SIZE + 26)) if n.side == "east" else (PLOT + Vector2(0, -CELL * 0.62 - 20))
		cv.draw_string(rocker, label_pos, n.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, C_INK_SOFT)

func _draw_plot() -> void:
	var frame := Rect2(PLOT - Vector2(6, 6), Vector2(CELL * D.SIZE + 12, CELL * D.SIZE + 12))
	cv.draw_rect(frame, Color("#5d8c4f"))
	for y in D.SIZE:
		for x in D.SIZE:
			var p := Vector2i(x, y)
			var r := Rect2(PLOT + Vector2(x, y) * CELL, Vector2(CELL, CELL)).grow(-2)
			cv.draw_rect(r, C_SOIL if (x + y) % 2 == 0 else C_SOIL2)
			var c := g.at(p)
			var center := r.get_center()
			match c.type:
				"stone":
					_draw_stone(center)
				"grave":
					_draw_grave(center, c)
				"plant":
					var sway := 0.0 if reduce_motion else sin(t_total * 2.0 + x + y * 1.7) * 0.06
					if _in_preview(p) and not reduce_motion:
						sway += 0.1 * (1.0 if p.x >= hover.x else -1.0)
					var sc := 1.0
					if bang.has(p) and not reduce_motion:
						sc = 1.0 - absf(sin(bang[p] / 0.35 * PI)) * 0.15
					elif GardenT.stage(c) >= 1 and not reduce_motion:
						# adults nod on the beat, finals headbang lightly, each with its own offset
						var beat := sin(t_total * 4.2 + float(x * 7 + y * 3))
						sc = 1.0 - maxf(0.0, beat) * (0.03 if GardenT.stage(c) == 1 else 0.07)
					_draw_plant(center + Vector2(0, 16), c, sc, sway)
					_draw_badges(r, c, p)

func _in_preview(p: Vector2i) -> bool:
	if hover.x < 0 or g.can_do(gesture, hover, seed_species) != "":
		return false
	if gesture == "baptise" and p == hover:
		return false
	return p in g.ripple_squares(gesture, hover) and not (p != hover and g.sheltered(p))

func _draw_badges(r: Rect2, c: Dictionary, p: Vector2i) -> void:
	# Fury horns, top centre: peach, ember, blood
	var fury: int = c.get("fury", 0)
	for i in fury:
		var hc: Color = [Color("#ffb38a"), C_EMBER, C_BLOOD][i]
		var o := r.position + Vector2(r.size.x / 2 - 10 + i * 10, 14)
		cv.draw_colored_polygon(PackedVector2Array([o, o + Vector2(3, -10), o + Vector2(5, 0)]), hc)
	# stillness / needed, bottom right
	var txt := "%d/%d" % [c.still, g.still_needed(c)] if GardenT.stage(c) < 2 else "MAX"
	if GardenT.stage(c) == 1 and c.scars < 1 and c.still >= g.still_needed(c):
		txt = "scar!"
	cv.draw_string(body, r.position + Vector2(r.size.x - 34, r.size.y - 6), txt, HORIZONTAL_ALIGNMENT_RIGHT, 32, 12, Color("#ffe9d6"))
	# water drops, top left; red if it will go thirsty tonight
	var danger: bool = c.water - g.thirst(c) < 0
	for i in c.water:
		cv.draw_circle(r.position + Vector2(8 + i * 9, 9), 3.2, Color("#8fd0ff"))
	if danger:
		cv.draw_circle(r.position + Vector2(8 + c.water * 9, 9), 4.0, C_BLOOD, false, 2.0)
	# scars, top right: red slashes
	for i in c.scars:
		var o := r.position + Vector2(r.size.x - 10 - i * 8, 6)
		cv.draw_line(o, o + Vector2(-5, 9), C_BLOOD, 2.5)
	if c.wilt > 0:
		cv.draw_string(body, r.position + Vector2(4, r.size.y - 6), "wilting", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#ffd0d0"))
	if g.sheltered(p):
		cv.draw_arc(r.get_center(), r.size.x * 0.46, PI * 1.1, PI * 1.9, 12, Color("#cfc6d8"), 2.0)

func _draw_stone(at: Vector2) -> void:
	var pts := PackedVector2Array([at + Vector2(-22, 20), at + Vector2(-26, -2), at + Vector2(-12, -24), at + Vector2(10, -26), at + Vector2(24, -6), at + Vector2(22, 20)])
	cv.draw_colored_polygon(pts, Color("#a59cb0"))
	cv.draw_colored_polygon(PackedVector2Array([at + Vector2(-12, -24), at + Vector2(10, -26), at + Vector2(4, -10), at + Vector2(-10, -12)]), Color("#cbc3d4"))
	cv.draw_polyline(pts + PackedVector2Array([pts[0]]), C_INK, 2.0)
	# a little rune
	cv.draw_line(at + Vector2(-4, -6), at + Vector2(4, 8), C_INK_SOFT, 2)
	cv.draw_line(at + Vector2(4, -6), at + Vector2(-2, 2), C_INK_SOFT, 2)

func _draw_grave(at: Vector2, c: Dictionary) -> void:
	var r := Rect2(at + Vector2(-18, -20), Vector2(36, 42))
	cv.draw_rect(Rect2(r.position + Vector2(0, 14), Vector2(36, 28)), Color("#d9d2e3"))
	cv.draw_circle(r.position + Vector2(18, 16), 18, Color("#d9d2e3"))
	# tiny skull
	cv.draw_circle(at + Vector2(0, 0), 7, C_INK_SOFT)
	cv.draw_circle(at + Vector2(-3, -1), 2, Color("#d9d2e3"))
	cv.draw_circle(at + Vector2(3, -1), 2, Color("#d9d2e3"))
	cv.draw_line(at + Vector2(-8, -5), at + Vector2(-12, -11), C_INK_SOFT, 2)
	cv.draw_line(at + Vector2(8, -5), at + Vector2(12, -11), C_INK_SOFT, 2)

## The plant itself: spiky, thorned, and grander with every stage.
func _draw_plant(base: Vector2, c: Dictionary, sc: float, sway: float) -> void:
	var sp: Dictionary = D.SPECIES[c.species]
	var st := GardenT.stage(c)
	var petal: Color = sp.petal
	var heart: Color = sp.heart
	var leaf: Color = sp.leaf
	var a_form: bool = c.form.begins_with("A")
	if st >= 1 and a_form:
		petal = petal.lerp(Color("#c9c4e8"), 0.35)
	elif st >= 1:
		petal = petal.lerp(Color("#ffb38a"), 0.25)
	if st == 2:
		petal = petal.lerp(Color("#2b1d40") if a_form else C_BLOOD, 0.45)
	var hgt := (16.0 + st * 14.0) * sc
	var top := base + Vector2(sin(sway) * hgt, -hgt)
	# grand aura: flames or void behind
	if st == 2:
		var aura := C_VOID if a_form else C_EMBER
		for i in 7:
			var ang := -PI / 2 + (i - 3) * 0.35
			var flick := 0.0 if reduce_motion else sin(t_total * 9.0 + i) * 3.0
			var tip := top + Vector2.from_angle(ang) * (30.0 + flick) * sc
			cv.draw_colored_polygon(PackedVector2Array([top + Vector2.from_angle(ang - 0.3) * 8 * sc, tip, top + Vector2.from_angle(ang + 0.3) * 8 * sc]), Color(aura, 0.55))
	# stem with thorns
	cv.draw_line(base, top, leaf.darkened(0.25), (3.0 + st) * sc)
	for i in 3:
		var t := 0.3 + i * 0.22
		var p := base.lerp(top, t)
		var dir := 1.0 if i % 2 == 0 else -1.0
		cv.draw_colored_polygon(PackedVector2Array([p, p + Vector2(dir * 6, -2) * sc, p + Vector2(0, -4) * sc]), C_INK)
	# jagged leaves
	for dir in [-1.0, 1.0]:
		var lp := base.lerp(top, 0.35)
		var tip := lp + Vector2(dir * 18, -8) * sc * (1.0 + st * 0.2)
		cv.draw_colored_polygon(PackedVector2Array([lp, lp + Vector2(dir * 8, -12) * sc, tip, lp + Vector2(dir * 10, 2) * sc]), leaf)
	if st == 0:
		# sprout: two sharp leaves and a tiny bud
		cv.draw_circle(top, 4 * sc, petal)
		return
	# flower: a spiky star of petals
	var n := 9 if c.species != "thistle" else 14
	var r_out := (12.0 + st * 6.0) * sc
	var r_in := r_out * 0.45
	var pts := PackedVector2Array()
	var spin := 0.0 if reduce_motion else t_total * 0.3 * (1 if st == 2 else 0)
	for i in n * 2:
		var ang := spin + float(i) / (n * 2) * TAU
		var rr := r_out if i % 2 == 0 else r_in
		pts.append(top + Vector2.from_angle(ang) * rr)
	cv.draw_colored_polygon(pts, petal)
	cv.draw_polyline(pts + PackedVector2Array([pts[0]]), C_INK, 1.5)
	cv.draw_circle(top, r_in * 0.8, heart)
	if st == 2:
		# a void or a sun in the heart, and goat horns
		cv.draw_circle(top, r_in * 0.45, Color("#120a1c") if a_form else Color("#fff0a8"))
		for dir in [-1.0, 1.0]:
			var h0 := top + Vector2(dir * r_in * 0.7, -r_in * 0.5)
			cv.draw_colored_polygon(PackedVector2Array([h0, h0 + Vector2(dir * 10, -14) * sc, h0 + Vector2(dir * 3, -4) * sc]), Color("#efe6d6"))
		# chain of three links under the flower
		for i in 3:
			cv.draw_arc(top + Vector2(0, r_out + 4 + i * 6) * Vector2(1, 1), 3.0 * sc, 0, TAU, 8, Color("#c8c2cf"), 1.5)
	# scars become rivets: armour on the stem
	for i in mini(c.get("scars", 0), 3):
		var rp := base.lerp(top, 0.25 + i * 0.18) + Vector2(4 * sc, 0)
		cv.draw_circle(rp, 2.6 * sc, Color("#c8c2cf"))
		cv.draw_circle(rp, 1.2 * sc, C_INK)
	if frosted:
		# corpse paint: white face, black eye marks
		cv.draw_circle(top, r_in * 0.8, Color("#f4f6fb"))
		for dir in [-1.0, 1.0]:
			cv.draw_line(top + Vector2(dir * r_in * 0.35, -r_in * 0.3), top + Vector2(dir * r_in * 0.35, r_in * 0.35), C_INK, 2.0 * sc)

func _draw_telegraph() -> void:
	# tonight's fights: a red bolt from winner to loser
	for e in g.contests():
		var a := PLOT + Vector2(e.a) * CELL + Vector2(CELL, CELL) / 2
		var b: Vector2
		if e.has("border"):
			b = (PLOT + Vector2(CELL * D.SIZE + 12 + CELL * 0.31, CELL * e.bi + CELL / 2)) if e.border == "grimgor" else (PLOT + Vector2(CELL * e.bi + CELL / 2, -12 - CELL * 0.31))
		else:
			b = PLOT + Vector2(e.b) * CELL + Vector2(CELL, CELL) / 2
		var col := Color("#ffffff", 0.6) if e.winner == -1 else (C_BLOOD if e.diff >= 3 else Color("#ff7a59"))
		var from := a if e.winner != 1 else b
		var to := b if e.winner != 1 else a
		var mid := from.lerp(to, 0.5) + (to - from).orthogonal().normalized() * 6
		cv.draw_polyline(PackedVector2Array([from.lerp(to, 0.25), mid, from.lerp(to, 0.75)]), col, 3.0)
		if e.winner != -1:
			var dirv := (to - from).normalized()
			var tip := from.lerp(to, 0.75)
			cv.draw_colored_polygon(PackedVector2Array([tip, tip - dirv * 9 + dirv.orthogonal() * 6, tip - dirv * 9 - dirv.orthogonal() * 6]), col)

func _draw_hover() -> void:
	if hover.x < 0 or not anim_queue.is_empty():
		return
	var ok := g.can_do(gesture, hover, seed_species) == ""
	for q in g.ripple_squares(gesture, hover):
		var r := Rect2(PLOT + Vector2(q) * CELL, Vector2(CELL, CELL)).grow(-4)
		var c := g.at(q)
		var shielded: bool = q != hover and g.sheltered(q)
		var col := Color("#cfc6d8") if shielded else C_BLOOD
		if not shielded:
			var pulse := 0.5 + 0.5 * sin(t_total * TAU / 0.6)
			cv.draw_rect(r, Color(C_LILAC, 0.18 + 0.17 * pulse))
		var dash := 8.0
		for side_i in 4:
			var p0: Vector2 = [r.position, r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y)][side_i]
			var p1: Vector2 = [r.position + Vector2(r.size.x, 0), r.end, r.position + Vector2(0, r.size.y), r.position][side_i]
			var L := p0.distance_to(p1)
			var k := 0.0
			while k < L:
				cv.draw_line(p0.lerp(p1, k / L), p0.lerp(p1, minf(k + dash, L) / L), col, 2.0)
				k += dash * 2
		if c.type == "plant" and not shielded and not (gesture == "baptise" and q == hover):
			cv.draw_rect(Rect2(r.position + Vector2(2, r.size.y - 34), Vector2(66, 30)), Color(C_INK, 0.75))
			cv.draw_string(body, r.position + Vector2(6, r.size.y - 20), "%d -> 0" % c.still, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#ffd6dd"))
			cv.draw_string(body, r.position + Vector2(6, r.size.y - 7), "+1 Fury", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("#ffb38a"))
	var hr := Rect2(PLOT + Vector2(hover) * CELL, Vector2(CELL, CELL)).grow(-2)
	cv.draw_rect(hr, Color(1, 1, 1, 0.9) if ok else Color(0.2, 0.2, 0.2, 0.5), false, 3.0)

func _draw_fx() -> void:
	for p in fx:
		var k: float = p.life / p.max
		var col: Color = p.col
		match p.kind:
			"spark":
				cv.draw_line(p.pos, p.pos - p.vel * 0.03, Color(col, k), 2.0)
			"ember":
				cv.draw_circle(p.pos, p.size * 1.8, Color(col, k * 0.25))
				cv.draw_circle(p.pos, p.size, Color(col, k))
			"shard":
				var rot: float = p.get("rot", 0.0) + (1.0 - k) * 8.0
				var s: float = p.size * 1.6
				cv.draw_colored_polygon(PackedVector2Array([p.pos + Vector2.from_angle(rot) * s, p.pos + Vector2.from_angle(rot + 2.4) * s * 0.6, p.pos + Vector2.from_angle(rot + 3.9) * s * 0.7]), Color(col, k))
			"smoke":
				cv.draw_circle(p.pos, p.size * (2.0 - k), Color(col, col.a * k))
			"ring":
				cv.draw_arc(p.pos, p.size * (1.4 - k * 0.6), 0, TAU, 40, Color(col, k), 3.0)
			"firering":
				for i in 12:
					var a := float(i) / 12 * TAU
					var rr: float = p.size * (1.3 - k * 0.5)
					var base: Vector2 = p.pos + Vector2.from_angle(a) * rr
					cv.draw_colored_polygon(PackedVector2Array([base + Vector2(-4, 0), base + Vector2(0, -14 * k), base + Vector2(4, 0)]), Color(C_EMBER, k))
			"meteor":
				for i in 6:
					cv.draw_circle(p.pos - p.vel.normalized() * i * 10, p.size * (1.0 - i * 0.14), Color(C_EMBER, 0.9 - i * 0.14))
			"slash":
				cv.draw_line(p.pos + Vector2(-p.size, p.size * 0.6), p.pos + Vector2(p.size, -p.size * 0.6), Color(col, k), 6.0 * k + 1)
			"rune":
				cv.draw_string(metal, p.pos, "x", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(col, k))
			"snow":
				cv.draw_circle(p.pos, p.size, Color(1, 1, 1, minf(1.0, k * 2.0)))
			"lightning":
				var rng := RandomNumberGenerator.new()
				rng.seed = p.seed
				var pts := PackedVector2Array()
				var x: float = p.pos.x
				var y := 0.0
				while y < p.pos.y + 40:
					pts.append(Vector2(x, y))
					y += rng.randf_range(18, 40)
					x += rng.randf_range(-26, 26)
				cv.draw_polyline(pts, Color(C_VOID, k * 0.6), 9.0)
				cv.draw_polyline(pts, Color(1, 1, 1, k), 3.0)

func _draw_evolution(ev: Dictionary, t: float) -> void:
	var dim := clampf(t / 0.3, 0, 1) * (1.0 - clampf((t - 2.2) / 0.4, 0, 1))
	cv.draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.03, 0.12, 0.92 * dim))
	var center := Vector2(640, 430)
	var fake := {"species": ev.species, "form": ev.form, "scars": 1, "still": 0}
	var before_form: String = "S" if ev.form.length() == 1 else ev.form.substr(0, 1)
	var before := {"species": ev.species, "form": before_form, "scars": 0}
	var grow := clampf((t - 0.55) / 0.5, 0, 1)
	if t < 0.55:
		var quiver := 0.0 if reduce_motion else sin(t * 70.0) * 0.08 * (t / 0.55)
		_draw_plant(center, before, 3.0, quiver)
	else:
		_draw_plant(center, fake, 3.0 + (1.0 - grow) * 1.5, 0.0)
	if t > 0.6:
		var a := clampf((t - 0.6) / 0.25, 0, 1) * dim
		var title: String = ev.name
		var fs := 58
		var w := metal.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		cv.draw_string(metal, Vector2(640 - w / 2, 150), title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#f1d6ff", a))
		var sub := "common %s" % D.SPECIES[ev.species].common
		var w2 := body.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		cv.draw_string(body, Vector2(640 - w2 / 2, 182), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#e9dcf2", a))
		if ev.first:
			var nf := "NEW FORM PRESSED INTO THE HERBARIUM"
			var w3 := rocker.get_string_size(nf, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
			cv.draw_string(rocker, Vector2(640 - w3 / 2, 560), nf, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(C_EMBER, a))
		var hint := "click to continue"
		cv.draw_string(body, Vector2(600, 600), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#cbb8d6", a * 0.8))
