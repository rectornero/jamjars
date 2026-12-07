extends Control
## Contrary Quest: Shooting Stars. Screens: title, hangar, Rescue Call (the kit gacha), sortie, result,
## settings, credits. Everything is built in code.

const D := preload("res://scripts/data.gd")
const Cards := preload("res://scripts/cards.gd")
const VERSION := "0.21"
const G := preload("res://addons/jj_kit/jj_gacha.gd")
const Wallet := preload("res://addons/jj_kit/jj_lumens_stub.gd")
const Settings := preload("res://addons/jj_kit/jj_settings.gd")
const Panel_ := preload("res://addons/jj_kit/jj_gacha_panel.gd")
const Sortie := preload("res://scripts/sortie.gd")
const ShipView := preload("res://scripts/ship_view.gd")
const Art := preload("res://scripts/ship_art.gd")
const SAVE := "user://shooting_stars_save.json"

const INK := Color("#120c22")
const PLUM := Color("#2b2350")
const GOLD := Color("#e7b45a")
const PAPER := Color("#f4ead8")
const SKY := Color("#bfe8ff")

var settings
var gacha
var save := {}
var font: Font
var title_font: Font
var root: Control
var music: AudioStreamPlayer
var players: Array = []
var sfx := {}
var icons := {}
var icon_holder: Node
var sel := {"ship": "contrary", "pilot": "nero", "gear": [], "stage": 0}
var sortie: Node
var last_result := {}


func _ready() -> void:
	settings = Settings.new()
	settings.load_settings()
	# Pad A/B work in menus too.
	var ja := InputEventJoypadButton.new(); ja.button_index = JOY_BUTTON_A
	if not InputMap.action_has_event("ui_accept", ja): InputMap.action_add_event("ui_accept", ja)
	var jb := InputEventJoypadButton.new(); jb.button_index = JOY_BUTTON_B
	if not InputMap.action_has_event("ui_cancel", jb): InputMap.action_add_event("ui_cancel", jb)
	font = load("res://assets/fonts/Nunito.ttf")
	title_font = load("res://assets/fonts/Oxanium.ttf")
	var th := Theme.new()
	th.default_font = font
	th.default_font_size = settings.font_size(18)
	theme = th
	_load_save()
	_setup_gacha()
	_setup_audio()
	_make_icons()
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	settings.changed.connect(_apply_volume)
	_apply_volume()
	if OS.get_cmdline_user_args().has("shot"):
		return
	_title()


# ---------------------------------------------------------------- save and gacha

func _load_save() -> void:
	save = {"gacha": {}, "gear": [], "cleared": [], "gentle": false, "sel": sel.duplicate(true), "earned_total": 0, "sorties": 0, "best": {}}
	# A save cut short (crash or power loss mid-write) leaves the last whole one in SAVE; the .tmp is only a fallback.
	var d = _read_json(SAVE)
	if not d is Dictionary:
		d = _read_json(SAVE + ".tmp")
	if d is Dictionary:
		_clean_save(d)
		save.merge(d, true)
	sel = save.sel


## Parse a save file without logging an engine error when it is empty or corrupt.
func _read_json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK:
		return null
	return j.data


## Keep only well-formed fields of a loaded save; anything missing or of the wrong type falls back to the defaults.
func _clean_save(d: Dictionary) -> void:
	for k in ["gacha", "best"]:
		if d.has(k) and not d[k] is Dictionary: d.erase(k)
	for k in ["earned_total", "sorties"]:
		if d.has(k): d[k] = maxi(0, int(d[k])) if (d[k] is float or d[k] is int) else 0
	if d.has("gentle") and not d.gentle is bool: d.erase("gentle")
	if d.has("seed") and not ((d.seed is float or d.seed is int) and int(d.seed) > 0): d.erase("seed")
	d["gear"] = _str_list(d.get("gear", []), D.GEAR)
	var stage_ids := {}
	for st in D.STAGES: stage_ids[st.id] = true
	d["cleared"] = _str_list(d.get("cleared", []), stage_ids)
	var best := {}
	for id in d.get("best", {}):
		var b = d.best[id]
		if stage_ids.has(id) and b is Dictionary and D.SHIPS.has(str(b.get("ship", ""))) and D.PILOTS.has(str(b.get("pilot", ""))) \
				and _num(b.get("hits")) and _num(b.get("time")):
			best[id] = {"hits": int(b.hits), "time": float(b.time), "ship": str(b.ship), "pilot": str(b.pilot)}
			if b.has("bosses"): best[id]["bosses"] = int(b.bosses) if _num(b.bosses) else 0
	d["best"] = best
	var s: Dictionary = d.get("sel") if d.get("sel") is Dictionary else {}
	var ns := {"ship": "contrary", "pilot": "nero", "gear": [], "stage": 0}
	if D.SHIPS.has(str(s.get("ship", ""))): ns.ship = str(s.ship)
	if D.PILOTS.has(str(s.get("pilot", ""))): ns.pilot = str(s.pilot)
	ns.gear = _str_list(s.get("gear", []), D.GEAR).slice(0, 2)
	if _num(s.get("stage")): ns.stage = clampi(int(s.stage), 0, D.STAGES.size() - 1)
	d["sel"] = ns


func _num(v) -> bool:
	return v is float or v is int


## Distinct strings from v that are keys of known, in order; anything else is dropped.
func _str_list(v, known: Dictionary) -> Array:
	var out := []
	if v is Array:
		for x in v:
			if x is String and known.has(x) and not out.has(x):
				out.append(x)
	return out


func _write_save() -> void:
	save.gacha = gacha.to_dict()
	save.sel = sel
	# Write the whole save to a side file, then swap it in, so a crash mid-write never leaves half a save.
	var tmp := SAVE + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if not f:
		return
	f.store_string(JSON.stringify(save))
	f.close()
	var dir := DirAccess.open("user://")
	if dir and dir.rename(tmp.get_file(), SAVE.get_file()) == OK:
		return
	# Rename refused (some file systems): fall back to a direct write; the .tmp stays as a whole copy.
	f = FileAccess.open(SAVE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(save))
		f.close()


func _setup_gacha() -> void:
	# A seed kept in the save (OS.get_unique_id() is not available on the web build).
	if not save.has("seed"):
		randomize()
		save["seed"] = randi() & 0x7fffffff
	gacha = G.new(int(save.seed))
	gacha.wallet = Wallet.open("shooting-stars")
	var pool := []
	for id in D.SHIPS:
		var s: Dictionary = D.SHIPS[id]
		if s.rarity == "":
			continue
		pool.append({"id": id, "name": s.name, "rarity": s.rarity, "blurb": "%s. %s" % [D.FACTIONS[s.faction].name, s.blurb]})
	gacha.add_banner({"id": "rescue", "title": "RESCUE CALL", "tagline": "Send a call for help. A ship answers and lands at the dock.",
		"cost": {D.SPARK: D.PULL_COST, "lumens": 1}, "pool": pool, "art": load("res://assets/ui/rescue_banner.jpg")})
	gacha.from_dict(save.get("gacha", {}))


func _owns_ship(id: String) -> bool:
	return id == "contrary" or gacha.owns(id)


func _owns_gear(id: String) -> bool:
	return gacha.greenhouse or save.gear.has(id)


func _stage_open(i: int) -> bool:
	return i == 0 or gacha.greenhouse or save.cleared.has(D.STAGES[i - 1].id)


# ---------------------------------------------------------------- audio

func _setup_audio() -> void:
	music = AudioStreamPlayer.new()
	add_child(music)
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	var map := {"shot": "fx_zap_hit", "pop": "fx_impact", "spark": "claim", "special": "fx_ult_impact", "hurt": "fx_shutdown",
		"boss": "warp", "boss_down": "fanfare5", "warp": "land", "click": "ui_click", "back": "ui_back", "heal": "b_heal",
		"common": "deal", "rare": "flip3", "epic": "flip4", "legend": "fanfare5", "megimander": "kv_megimander_0"}
	for k in map:
		var path := "res://assets/sfx/%s.wav" % map[k]
		if ResourceLoader.exists(path):
			sfx[k] = load(path)


func _play(n: String) -> void:
	if not sfx.has(n):
		return
	for p in players:
		if not p.playing:
			p.stream = sfx[n]
			p.volume_db = -14.0 if n == "shot" else (-6.0 if n == "spark" else -3.0)
			p.play()
			return


func _music(n: String) -> void:
	var path := "res://assets/music/%s.ogg" % n
	if not ResourceLoader.exists(path):
		return
	var s: AudioStream = load(path)
	if music.stream == s and music.playing:
		return
	if s is AudioStreamOggVorbis:
		s.loop = true
	music.stream = s
	music.play()


func _apply_volume() -> void:
	var m := float(settings.get_value("master_volume"))
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.001, m)))
	if music:
		music.volume_db = linear_to_db(maxf(0.001, float(settings.get_value("music_volume")))) - 8.0


# ---------------------------------------------------------------- ship icons (rendered once, for cards and lists)

func _make_icons() -> void:
	icon_holder = Node.new()
	add_child(icon_holder)
	for id in D.SHIPS:
		var vp := SubViewport.new()
		vp.size = Vector2i(200, 120)
		vp.transparent_bg = true
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		var sv := ShipView.new()
		sv.ship_id = id
		sv.k = 1.2 if id != "contrary" else 0.75
		sv.still = true
		sv.size = Vector2(200, 120)
		vp.add_child(sv)
		icon_holder.add_child(vp)
		icons[id] = vp.get_texture()


# ---------------------------------------------------------------- ui helpers

func _clear() -> void:
	for c in root.get_children():
		c.queue_free()


func _lbl(t: String, size := 18, col := PAPER, title := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", settings.font_size(size))
	l.add_theme_color_override("font_color", col)
	if title:
		l.add_theme_font_override("font", title_font)
	return l


func _btn(t: String, cb: Callable, primary := false, size := 18) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", settings.font_size(size))
	b.add_theme_font_override("font", title_font)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = (GOLD if primary else PLUM)
		if st == "hover" or st == "focus": sb.bg_color = sb.bg_color.lightened(0.15)
		if st == "pressed": sb.bg_color = sb.bg_color.darkened(0.2)
		if st == "disabled": sb.bg_color = Color(0.2, 0.18, 0.26)
		sb.border_color = GOLD if not primary else PAPER
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(6)
		sb.content_margin_left = 14; sb.content_margin_right = 14; sb.content_margin_top = 6; sb.content_margin_bottom = 6
		b.add_theme_stylebox_override(st, sb)
	b.add_theme_color_override("font_color", INK if primary else PAPER)
	b.add_theme_color_override("font_hover_color", INK if primary else Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.35))
	b.pressed.connect(func(): _play("click"); cb.call())
	return b


func _panel(col := Color(0.07, 0.05, 0.13, 0.88)) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.border_color = Color(GOLD, 0.7)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.content_margin_left = 14; sb.content_margin_right = 14; sb.content_margin_top = 10; sb.content_margin_bottom = 10
	p.add_theme_stylebox_override("panel", sb)
	return p


func _bg(path: String, dim := 0.45) -> void:
	var tr := TextureRect.new()
	tr.texture = load(path)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(tr)
	var c := ColorRect.new()
	c.color = Color(0.05, 0.03, 0.1, dim)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(c)


# ---------------------------------------------------------------- title

func _title() -> void:
	_clear()
	_music("music_bridge")
	_bg("res://assets/dock.jpg", 0.55)
	var big := TextureRect.new()
	big.texture = load("res://assets/ships/contrary_big.png")
	big.position = Vector2(560, 250)
	big.size = Vector2(680, 356)
	big.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	big.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	root.add_child(big)
	if not settings.get_value("reduce_motion"):
		var tw := big.create_tween().set_loops()
		tw.tween_property(big, "position:y", 236.0, 2.0).set_trans(Tween.TRANS_SINE)
		tw.tween_property(big, "position:y", 250.0, 2.0).set_trans(Tween.TRANS_SINE)
	var v := VBoxContainer.new()
	v.position = Vector2(70, 70)
	v.add_theme_constant_override("separation", 10)
	root.add_child(v)
	v.add_child(_lbl("CONTRARY QUEST", 26, GOLD, true))
	v.add_child(_lbl("SHOOTING STARS", 64, PAPER, true))
	v.add_child(_lbl("Answer the call. Pick a ship, pick a friend, fly the Great Space Ocean.", 18, SKY))
	var gap := Control.new(); gap.custom_minimum_size.y = 20; v.add_child(gap)
	var b1 := _btn("Hangar and sortie", _hangar, true, 24)
	v.add_child(b1)
	v.add_child(_btn("Rescue Call (ships)", _rescue, false, 20))
	v.add_child(_btn("The Yards (who builds what)", _yards, false, 18))
	v.add_child(_btn("Settings", _settings_screen, false, 18))
	v.add_child(_btn("Credits and licences", _credits, false, 18))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var gen := CheckBox.new()
	gen.text = "Gentle (+2 hull, slower shots)"
	gen.button_pressed = bool(save.gentle)
	gen.toggled.connect(func(on): save.gentle = on; _write_save())
	row.add_child(gen)
	var gh := CheckBox.new()
	gh.text = "Open the hangar (unlock everything)"
	gh.button_pressed = gacha.greenhouse
	gh.toggled.connect(func(on): gacha.unlock_all(on); _write_save())
	row.add_child(gh)
	v.add_child(row)
	if OS.get_name() != "Web":
		v.add_child(_btn("Quit", func(): get_tree().quit(), false, 16))
	b1.grab_focus()
	var foot := _lbl("A Jam Jar by Artache · v%s. Terasparks come only from flying. No money, no timers, odds always printed." % VERSION, 14, Color(1, 1, 1, 0.6))
	foot.position = Vector2(70, 680)
	root.add_child(foot)


# ---------------------------------------------------------------- hangar

func _hangar() -> void:
	_clear()
	_music("music_bridge")
	_bg("res://assets/bridge.jpg", 0.72)
	if not _owns_ship(sel.ship): sel.ship = "contrary"
	sel.gear = sel.gear.filter(func(g): return _owns_gear(g))
	# Top bar
	var top := HBoxContainer.new()
	top.position = Vector2(20, 12)
	top.size = Vector2(1240, 40)
	top.add_theme_constant_override("separation", 14)
	root.add_child(top)
	top.add_child(_btn("< Title", _title, false, 16))
	top.add_child(_lbl("HANGAR", 28, GOLD, true))
	var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; top.add_child(sp)
	top.add_child(_lbl("%d Terasparks" % gacha.balance(D.SPARK), 20, SKY, true))
	top.add_child(_btn("Rescue Call", _rescue, false, 16))

	# Left: ships
	var lp := _panel()
	lp.position = Vector2(20, 64); lp.size = Vector2(300, 520)
	root.add_child(lp)
	var lv := VBoxContainer.new()
	lp.add_child(lv)
	lv.add_child(_lbl("Ships", 20, GOLD, true))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(270, 460)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lv.add_child(sc)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(list)
	for id in D.SHIPS:
		var s: Dictionary = D.SHIPS[id]
		var owned := _owns_ship(id)
		var b := Button.new()
		b.icon = icons[id]
		b.expand_icon = true
		b.custom_minimum_size = Vector2(250, 56)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var rar: String = "" if s.rarity == "" else ("  %s %s" % [G.RARITIES[s.rarity].shape, G.RARITIES[s.rarity].word])
		b.text = ("%s%s" % [s.name, rar]) if owned else "%s (not yours yet)" % s.name
		b.disabled = not owned
		b.add_theme_font_size_override("font_size", settings.font_size(14))
		b.add_theme_constant_override("icon_max_width", 80)
		if id == sel.ship:
			b.add_theme_color_override("font_color", GOLD)
		b.pressed.connect(func(): sel.ship = id; _write_save(); _hangar())
		list.add_child(b)

	# Centre: the ship
	var s2: Dictionary = D.SHIPS[sel.ship]
	var f2: Dictionary = D.FACTIONS[s2.faction]
	var cp := _panel()
	cp.position = Vector2(336, 64); cp.size = Vector2(500, 520)
	root.add_child(cp)
	var cv := VBoxContainer.new()
	cv.add_theme_constant_override("separation", 6)
	cp.add_child(cv)
	cv.add_child(_lbl(s2.name, 30, PAPER, true))
	var rr: String = "Yours from the start" if s2.rarity == "" else "%s %s" % [G.RARITIES[s2.rarity].shape, G.RARITIES[s2.rarity].word]
	cv.add_child(_lbl("%s  ·  %s" % [f2.name, rr], 16, GOLD))
	var view := ShipView.new()
	view.ship_id = sel.ship
	view.k = 2.0 if sel.ship != "contrary" else 1.5
	view.custom_minimum_size = Vector2(470, 200)
	cv.add_child(view)
	var w: Dictionary = s2.weapon
	cv.add_child(_lbl("Hull %d   ·   Speed %d%%   ·   Guns: %s" % [s2.hull, int(s2.speed * 100), _wpn_text(w)], 16, SKY))
	var bl := _lbl(s2.blurb, 16, PAPER)
	bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bl.custom_minimum_size.x = 460
	cv.add_child(bl)
	var fb := _lbl(f2.blurb, 14, Color(1, 1, 1, 0.65))
	fb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fb.custom_minimum_size.x = 460
	cv.add_child(fb)
	cv.add_child(_lbl("Every ship has the same firepower budget. Rarer means stranger, not stronger.", 13, Color(1, 1, 1, 0.5)))
	# Which shooting star cards this build pulls toward (ship guns, yard, pilot, gear).
	var tags := ["wpn:" + String(w.kind), "fac:" + String(s2.faction), "pilot:" + String(sel.pilot)]
	for g in sel.gear: tags.append("gear:" + String(g))
	var favoured := []
	for cid in Cards.CARDS:
		if tags.has(Cards.CARDS[cid].tag):
			favoured.append(Cards.CARDS[cid].name)
	var fv := _lbl("Shooting stars this build favours: " + ", ".join(favoured), 14, Color("#ffe3a3"))
	fv.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fv.custom_minimum_size.x = 460
	cv.add_child(fv)

	# Right: pilot and gear
	var rp := _panel()
	rp.position = Vector2(852, 64); rp.size = Vector2(408, 520)
	root.add_child(rp)
	var rv := VBoxContainer.new()
	rv.add_theme_constant_override("separation", 6)
	rp.add_child(rv)
	rv.add_child(_lbl("Pilot (every crew member flies)", 18, GOLD, true))
	var grid := GridContainer.new()
	grid.columns = 5
	rv.add_child(grid)
	for pid in D.PILOT_ORDER:
		var tb := TextureButton.new()
		tb.texture_normal = load("res://assets/pilots/%s.jpg" % pid)
		tb.ignore_texture_size = true
		tb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_COVERED
		tb.custom_minimum_size = Vector2(66, 66)
		tb.tooltip_text = D.PILOTS[pid].name
		if pid != sel.pilot:
			tb.modulate = Color(0.55, 0.55, 0.65)
		tb.pressed.connect(func(): sel.pilot = pid; _write_save(); _play("click"); _hangar())
		var frame := PanelContainer.new()
		var fsb := StyleBoxFlat.new()
		fsb.bg_color = Color(0, 0, 0, 0)
		fsb.border_color = GOLD if pid == sel.pilot else Color(0, 0, 0, 0)
		fsb.set_border_width_all(3)
		fsb.set_content_margin_all(3)
		frame.add_theme_stylebox_override("panel", fsb)
		frame.add_child(tb)
		grid.add_child(frame)
	var pl: Dictionary = D.PILOTS[sel.pilot]
	rv.add_child(_lbl("%s, %s" % [pl.name, pl.role], 17, PAPER, true))
	var sd := _lbl("Special: %s. %s" % [pl.special, pl.desc], 14, SKY)
	sd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sd.custom_minimum_size.x = 380
	rv.add_child(sd)
	rv.add_child(_lbl("Gear (pick two; earned by clearing stages)", 16, GOLD, true))
	var gg := GridContainer.new()
	gg.columns = 2
	rv.add_child(gg)
	for gid in D.GEAR:
		var g: Dictionary = D.GEAR[gid]
		var cb := Button.new()
		cb.toggle_mode = true
		cb.custom_minimum_size = Vector2(188, 30)
		cb.add_theme_font_size_override("font_size", settings.font_size(13))
		var have := _owns_gear(gid)
		cb.text = g.name if have else "? (clear a stage)"
		cb.disabled = not have
		cb.button_pressed = sel.gear.has(gid)
		cb.tooltip_text = "%s, from %s. %s" % [g.name, g.from, g.desc] if have else "Clear stages to earn it."
		cb.toggled.connect(func(on):
			if on and not sel.gear.has(gid):
				sel.gear.append(gid)
				if sel.gear.size() > 2: sel.gear.pop_front()
			elif not on:
				sel.gear.erase(gid)
			_write_save(); _hangar())
		gg.add_child(cb)
	var gtxt := []
	for gid in sel.gear:
		gtxt.append("%s: %s" % [D.GEAR[gid].name, D.GEAR[gid].desc])
	var gd := _lbl("\n".join(gtxt) if gtxt.size() > 0 else "No gear equipped.", 13, Color(1, 1, 1, 0.75))
	gd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gd.custom_minimum_size.x = 380
	rv.add_child(gd)

	# Bottom: the route
	var bp := _panel()
	bp.position = Vector2(20, 598); bp.size = Vector2(1240, 108)
	root.add_child(bp)
	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", 10)
	bp.add_child(bh)
	for i in D.STAGES.size():
		var st: Dictionary = D.STAGES[i]
		var done: bool = save.cleared.has(st.id)
		var big_text: bool = settings.font_size(15) > 16
		var b := _btn(("%d%s" % [i + 1, " ✓" if done else ""]) if big_text else "%d %s%s" % [i + 1, st.name, " ✓" if done else ""], func(): sel.stage = i; _write_save(); _hangar(), i == sel.stage, 15)
		b.disabled = not _stage_open(i)
		b.custom_minimum_size = Vector2(150 if not big_text else 90, 46)
		b.tooltip_text = "%s. %s\nFirst clear earns: %s" % [st.where, st.intro, ", ".join(st.gear.map(func(x): return D.GEAR[x].name))] if not st.gear.is_empty() else "%s. %s\nNo gear here, only the logbook." % [st.where, st.intro]
		var best: Dictionary = save.get("best", {}).get(st.id, {})
		if not best.is_empty():
			if st.get("endless", false):
				b.tooltip_text += "\nLogbook best: %.0f s, %d bosses (%s, flown by %s)" % [best.time, int(best.get("bosses", 0)), D.SHIPS[best.ship].name, D.PILOTS[best.pilot].name.split(",")[0]]
			else:
				b.tooltip_text += "\nLogbook best: %d hits taken, %.0f s (%s, flown by %s)" % [best.hits, best.time, D.SHIPS[best.ship].name, D.PILOTS[best.pilot].name.split(",")[0]]
		bh.add_child(b)
	var sp2 := Control.new(); sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL; bh.add_child(sp2)
	var go := _btn("LAUNCH", _launch, true, 26)
	go.custom_minimum_size = Vector2(150, 60)
	bh.add_child(go)
	go.grab_focus()


func _wpn_text(w: Dictionary) -> String:
	match w.kind:
		"straight": return "%d forward" % w.n
		"spread": return "%d-way spread" % w.n
		"pierce": return "piercing lance"
		"wave": return "%d singing wave%s" % [w.n, "s" if w.n > 1 else ""]
		"homing": return "%d homing" % w.n
		"bomb": return "parcel that bursts into %d" % w.frag
		"rampup": return "rate climbs while firing"
		"jackpot": return "rolls its damage (odds on the side)"
		"escorts": return "two escorts that block shots"
	return w.kind


# ---------------------------------------------------------------- sortie and result

func _launch() -> void:
	_clear()
	save.sorties = int(save.get("sorties", 0)) + 1
	_music("music_battle")
	sortie = Sortie.new()
	sortie.setup({"ship": sel.ship, "pilot": sel.pilot, "gear": sel.gear.duplicate(), "stage": sel.stage, "gentle": bool(save.gentle),
		"reduce_motion": bool(settings.get_value("reduce_motion")), "font": font, "title_font": title_font, "play": _play})
	sortie.finished.connect(_on_finished)
	root.add_child(sortie)


func _on_finished(r: Dictionary) -> void:
	last_result = r
	var st: Dictionary = D.STAGES[r.stage]
	var new_gear := []
	var first := false
	if r.cleared and not save.cleared.has(st.id):
		save.cleared.append(st.id)
		first = true
		for g in st.gear:
			if not save.gear.has(g):
				save.gear.append(g)
				new_gear.append(g)
	gacha.add_resource(D.SPARK, int(r.sparks))
	r["best"] = false
	if r.get("endless", false) and not r.retreated:
		if not save.has("best"): save["best"] = {}
		var eb: Dictionary = save.best.get(st.id, {})
		if eb.is_empty() or float(r.time) > float(eb.time):
			save.best[st.id] = {"hits": int(r.hits), "time": float(r.time), "bosses": int(r.bosses), "ship": String(r.ship), "pilot": String(r.pilot)}
			r["best"] = true
	elif r.cleared:
		if not save.has("best"): save["best"] = {}
		var b: Dictionary = save.best.get(st.id, {})
		if b.is_empty() or int(r.hits) < int(b.hits) or (int(r.hits) == int(b.hits) and float(r.time) < float(b.time)):
			save.best[st.id] = {"hits": int(r.hits), "time": float(r.time), "ship": String(r.ship), "pilot": String(r.pilot)}
			r["best"] = not b.is_empty()
	save.earned_total = int(save.get("earned_total", 0)) + int(r.sparks)
	if r.cleared and first and sel.stage < D.STAGES.size() - 1:
		sel.stage += 1
	_write_save()
	await get_tree().create_timer(0.6).timeout
	_result(r, new_gear)


func _result(r: Dictionary, new_gear: Array) -> void:
	_clear()
	_music("music_bridge")
	var pid: String = r.pilot
	_bg("res://assets/bridge.jpg", 0.75)
	var p := _panel()
	p.position = Vector2(240, 70); p.size = Vector2(800, 580)
	root.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	var st: Dictionary = D.STAGES[r.stage]
	var home: bool = r.cleared and int(r.stage) == D.STAGES.size() - 1
	var stamp := ("HOME AGAIN" if home else "STAR CAUGHT") if r.cleared else ("HEADED HOME" if r.retreated else "ADRIFT")
	if r.get("endless", false) and not r.retreated:
		stamp = "STARFALL: %d" % int(r.bosses)
	v.add_child(_lbl(stamp, 54, GOLD if r.cleared else Color("#ff9a9a"), true))
	if home:
		var hl := _lbl("The Contrary ties up at Sonnet's harbour. Aria counts heads, Laura counts Terasparks, Zephir is already asleep. Every stage stays open: fly any of them again, in any ship.", 16, GOLD)
		hl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hl.custom_minimum_size = Vector2(760, 0)
		v.add_child(hl)
	if r.get("best", false):
		if r.get("endless", false):
			v.add_child(_lbl("Longest Starfall yet: %.0f s and %d bosses. It's in the logbook (hover the stage in the hangar)." % [r.time, r.bosses], 15, SKY))
		else:
			v.add_child(_lbl("New best run for this stage: %d hits taken, %.0f s. It's in the logbook (hover the stage in the hangar)." % [r.hits, r.time], 15, SKY))
	v.add_child(_lbl("%s · %s · %s" % [st.name, D.SHIPS[r.ship].name, D.PILOTS[pid].name], 18, PAPER))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	v.add_child(h)
	var face := TextureRect.new()
	face.texture = load("res://assets/pilots/%s.jpg" % pid)
	face.custom_minimum_size = Vector2(150, 150)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	h.add_child(face)
	var hv := VBoxContainer.new()
	h.add_child(hv)
	hv.add_child(_lbl("+%d Terasparks: %d foes, %d hits taken%s" % [r.sparks, r.kills, r.hits, (", %d paid to Megistus" % r.lost) if r.lost > 0 else ""], 20, SKY))
	hv.add_child(_lbl("That's %d pulls' worth at the dock, or save up to Take a ship directly." % int(gacha.balance(D.SPARK) / D.PULL_COST), 15, PAPER))
	var lines: Array = D.CREW_CHEERS["clear" if r.cleared else "lost"]
	if D.PILOT_RESULT.has(pid):
		hv.add_child(_lbl(D.PILOT_RESULT[pid]["clear" if r.cleared else "lost"], 16, Color(1, 1, 1, 0.9)))
	var who: String = String(D.PILOTS[pid].name).split(",")[0]
	var others := lines.filter(func(x): return not String(x).begins_with(who + ":"))
	if not others.is_empty():
		hv.add_child(_lbl(others[randi() % others.size()], 14, Color(1, 1, 1, 0.65)))
	if not r.get("cards", []).is_empty():
		var cl := _lbl("Cards caught: " + ", ".join(r.cards), 14, Color("#ffe3a3"))
		cl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cl.custom_minimum_size = Vector2(580, 0)
		hv.add_child(cl)
	for g in new_gear:
		hv.add_child(_lbl("New gear: %s (%s). %s" % [D.GEAR[g].name, D.GEAR[g].from, D.GEAR[g].desc], 15, GOLD))
	var card := "Contrary Quest: Shooting Stars · %s · %s · %s with %s · %d Terasparks · %d hits taken · %.0f s" % [
		stamp, st.name, D.SHIPS[r.ship].name, D.PILOTS[pid].name, r.sparks, r.hits, r.time]
	if not r.get("cards", []).is_empty():
		card += " · cards: " + ", ".join(r.cards)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	v.add_child(row)
	var nxt: bool = r.cleared and sel.stage != r.stage
	var again := _btn(("Next: %s" % D.STAGES[sel.stage].name) if nxt else "Fly again", _launch, true, 20)
	row.add_child(again)
	row.add_child(_btn("Hangar", _hangar, false, 20))
	row.add_child(_btn("Rescue Call", _rescue, false, 20))
	row.add_child(_btn("Copy result card", func(): DisplayServer.clipboard_set(card), false, 16))
	# Focus arrives late so a held Space/pad A from the sortie doesn't launch the next one.
	get_tree().create_timer(1.2).timeout.connect(func(): if is_instance_valid(again): again.grab_focus())


# ---------------------------------------------------------------- the Rescue Call (kit gacha)

func _rescue() -> void:
	_clear()
	_music("music_duel")
	var theme_d: Dictionary = preload("res://addons/jj_kit/jj_gacha_theme.gd").from_folder("res://assets/ui", {"banner": "rescue_banner",
		"sign": Rect2(0.29, 0.06, 0.42, 0.13), "art_scale": 0.5})
	theme_d.merge({
		"colors": {"ink": PAPER, "bone": PAPER, "velvet": Color("#160f2a"), "blood": Color("#c2243b"), "spectre": Color("#f1d6ff"), "gold": GOLD,
			"rarity": {"common": Color("#bfe3c8"), "rare": Color("#9fd0ff"), "epic": Color("#b07bff"), "legend": Color("#ffcf5a")}},
		"fonts": {"title": title_font, "body": font, "accent": title_font},
		"lines": {"rummage": ["Aria: Calling... calling... someone's answering!", "Aria: Oh, a ship! A real one! Mind the gap.", "Aria: The dock lights are on. Here they come."],
			"legend": "Aria: Oh! That's... that's a very rare ship. I'll put the kettle on."},
		"sounds": {"common": sfx.get("common"), "rare": sfx.get("rare"), "epic": sfx.get("epic"), "legend": sfx.get("legend")},
		"words": {"collection": "The Dock", "unlocked": "Hangar open: every ship is yours to fly."},
		"icons": {},
	}, true)
	for id in D.SHIPS:
		theme_d.icons[D.SHIPS[id].name] = icons[id]
	var panel = Panel_.new()
	panel.setup(gacha, settings, {}, {D.SPARK: "Terasparks", "lumens": "Lumens"}, theme_d)
	panel.closed.connect(func(): _write_save(); _hangar())
	if not gacha.changed.is_connected(_write_save):
		gacha.changed.connect(_write_save)
	root.add_child(panel)


# ---------------------------------------------------------------- settings and credits

func _settings_screen() -> void:
	_clear()
	_bg("res://assets/bridge.jpg", 0.8)
	var p := _panel()
	p.position = Vector2(340, 80); p.size = Vector2(600, 540)
	root.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	v.add_child(_lbl("Settings", 34, GOLD, true))
	var ts := OptionButton.new()
	for s in [1.0, 1.25, 1.5]:
		ts.add_item("Text size %d%%" % int(s * 100))
	ts.selected = [1.0, 1.25, 1.5].find(float(settings.get_value("text_scale")))
	ts.item_selected.connect(func(i): settings.set_value("text_scale", [1.0, 1.25, 1.5][i]); _settings_screen())
	v.add_child(ts)
	var rm := CheckBox.new()
	rm.text = "Reduce motion (no shake or flashes; reveals show at once)"
	rm.button_pressed = bool(settings.get_value("reduce_motion"))
	rm.toggled.connect(func(on): settings.set_value("reduce_motion", on))
	v.add_child(rm)
	for key in ["master_volume", "music_volume"]:
		v.add_child(_lbl("Master volume" if key == "master_volume" else "Music volume", 16))
		var sl := HSlider.new()
		sl.min_value = 0.0; sl.max_value = 1.0; sl.step = 0.05
		sl.value = float(settings.get_value(key))
		sl.custom_minimum_size.x = 500
		sl.value_changed.connect(func(x): settings.set_value(key, x))
		v.add_child(sl)
	v.add_child(_lbl("Odds are always shown. That one isn't a setting.", 15, SKY))
	v.add_child(_lbl("Guns fire on their own, so nothing needs mashing.\nMove: arrows, WASD or stick. Special: Space, K, X, right click or pad A. Pause: Esc.", 15, PAPER))
	var b := _btn("Back", _title, true, 18)
	v.add_child(b)
	b.grab_focus()


func _yards() -> void:
	# Faction codex: the six yards, their colours and their ships (unowned ones shown dark).
	_clear()
	_music("music_bridge")
	_bg("res://assets/dock.jpg", 0.8)
	root.add_child(_lbl_at("THE YARDS", Vector2(40, 18), 40, GOLD))
	root.add_child(_lbl_at("Who builds the ships you can call. Rarer is stranger, never stronger.", Vector2(44, 72), 17, SKY))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.position = Vector2(30, 110)
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	root.add_child(grid)
	for fid in D.FACTIONS:
		var fc: Dictionary = D.FACTIONS[fid]
		var p := _panel()
		p.custom_minimum_size = Vector2(394, 262)
		grid.add_child(p)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 6)
		p.add_child(v)
		v.add_child(_lbl(fc.name, 22, GOLD, true))
		var hr := HBoxContainer.new()
		for c in [fc.hull, fc.trim, fc.glow]:
			var sw := ColorRect.new()
			sw.color = c
			sw.custom_minimum_size = Vector2(36, 10)
			hr.add_child(sw)
		var tag := _lbl("   Starchasers canon" if fc.canon else "   Jam Jar only", 13, SKY if fc.canon else Color("#ffb38a"))
		hr.add_child(tag)
		v.add_child(hr)
		var bl := _lbl(String(fc.blurb), 14, PAPER)
		bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		bl.custom_minimum_size = Vector2(364, 0)
		v.add_child(bl)
		var ships := HFlowContainer.new()
		ships.custom_minimum_size = Vector2(364, 0)
		v.add_child(ships)
		for sid in D.SHIPS:
			if D.SHIPS[sid].faction != fid:
				continue
			var tr := TextureRect.new()
			tr.texture = icons[sid]
			tr.custom_minimum_size = Vector2(110, 66)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			var own := _owns_ship(sid)
			tr.modulate = Color(1, 1, 1) if own else Color(0.15, 0.12, 0.22)
			tr.tooltip_text = D.SHIPS[sid].name + ("" if own else " (not yours yet)")
			tr.mouse_filter = Control.MOUSE_FILTER_PASS
			ships.add_child(tr)
	var b := _btn("Back", _title, true, 18)
	b.position = Vector2(1120, 24)
	root.add_child(b)
	b.grab_focus()


func _lbl_at(t: String, at: Vector2, size: int, col: Color) -> Label:
	var l := _lbl(t, size, col, true)
	l.position = at
	return l


func _credits() -> void:
	_clear()
	_bg("res://assets/bridge.jpg", 0.85)
	var p := _panel()
	p.position = Vector2(160, 40); p.size = Vector2(960, 640)
	root.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	v.add_child(_lbl("Credits and licences", 30, GOLD, true))
	var txt := FileAccess.get_file_as_string("res://CREDITS.txt")
	var l := _lbl(txt, 14, PAPER)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(920, 0)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(930, 520)
	sc.add_child(l)
	v.add_child(sc)
	var b := _btn("Back", _title, true, 18)
	v.add_child(b)
	b.grab_focus()
