extends Node2D
## Contrary Quest: All Aboard. Screens, drawing and input. Rules live in rules.gd.

const D := preload("res://scripts/data.gd")
const R := preload("res://scripts/rules.gd")
const B := preload("res://scripts/banners.gd")
const G := preload("res://addons/jj_kit/jj_gacha.gd")
const W := preload("res://addons/jj_kit/jj_lumens_stub.gd")
const S := preload("res://addons/jj_kit/jj_settings.gd")
const SAVE := "user://all_aboard_save.json"
const VERSION := "0.5.1"

const INK := Color("#231e33")
const NIGHT := Color("#0d0b1e")
const VELLUM := Color("#f4efe4")
const GOLD := Color("#e3b866")
const GOLD_DEEP := Color("#9a6b17")
const VIOLET := Color("#5b43a6")
const ROSE := Color("#a8394c")
const LILAC := Color("#cfc6ff")

var settings
var gacha
var save := {}
var game                     # rules.gd instance
var screen := "title"
var difficulty := "standard"
var speed := 1.0
var paused := false
var t := 0.0

var f_title: Font
var f_body: Font
var f_hand: Font
var tex := {}
var snd := {}
var music: AudioStreamPlayer
var sfx_players: Array = []

var ui: Control
var layer: CanvasLayer
var hud := {}
var placing := ""            # crew id being placed
var moving := ""             # crew id being moved
var selected := ""
var mouse := Vector2.ZERO
var floats: Array = []       # {text, pos, t, col, big}
var sparks: Array = []       # {pos, vel, t, col}
var hearts: Array = []
var cat_d := -1.0
var ticker := ""
var ticker_t := 0.0
var ending_step := 0
var result := {}
var stars := []
var bubbles := {}            # crew id -> {text, t}: speech bubbles over the crew
var shore := -1              # Shore leave map, or -1 for the whole run
var gave_up := false
var shake := 0.0             # screen shake strength (px), off with reduce motion
var banner := {}             # {text, t}: big centred wave title
var rings: Array = []        # {pos, t}: gold rings where guests board


func _ready() -> void:
	settings = S.new()
	settings.load_settings()
	f_title = load("res://assets/fonts/Oxanium[wght].ttf")
	f_body = load("res://assets/fonts/Nunito[wght].ttf")
	f_hand = load("res://assets/fonts/Caveat[wght].ttf")
	# the web build has no system fonts: DejaVu Sans covers the stall's rarity shapes and arrows
	var dv: Font = load("res://assets/fonts/DejaVuSans.ttf")
	for f in [f_title, f_body, f_hand]:
		f.fallbacks = [dv]
	ThemeDB.fallback_font = f_body
	for id in D.CREW_ORDER:
		tex[id] = load("res://assets/crew/%s_idle.png" % id)
	tex["cat"] = load("res://assets/crew/guide_cat_walk.png")
	for k in D.FAUNA:
		tex[k] = load("res://assets/fauna/%s.png" % k)
	for m in D.MAPS:
		tex[m.bg] = load(m.bg)
	tex["ship"] = load("res://assets/art/ship.png")
	tex["sit"] = load("res://assets/art/sit_with_leech.jpg")
	tex["engine"] = load("res://assets/art/leech_engine.jpg")
	for s in ["b_place", "ui_click", "ui_back", "claim", "pop", "fx_hit_sun", "fx_hit_star", "fx_hit_flame", "fx_clock", "timestop",
			"b_heal", "levelup", "fanfare5", "b_win", "bonk", "wahwah", "b_charge", "chapter", "settle", "deal", "flip3",
			"kv_nero_0", "kv_nero_1", "kv_laura_0", "kv_laura_1", "kv_charlotte_0", "kv_charlotte_1", "kv_zephir_0", "kv_aria_0", "kv_aria_1", "fx_spark_shower", "b_ult"]:
		var p := "res://assets/sfx/%s.wav" % s
		if ResourceLoader.exists(p):
			snd[s] = load(p)
	snd["jingle"] = load("res://assets/sfx/artache_jingle.ogg")
	music = AudioStreamPlayer.new()
	add_child(music)
	for i in range(8):
		var p := AudioStreamPlayer.new()
		add_child(p)
		sfx_players.append(p)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in range(160):
		stars.append([Vector2(rng.randf() * 1280, rng.randf() * 720), rng.randf()])
	_load_save()
	layer = CanvasLayer.new()
	add_child(layer)
	_apply_volume()
	_title()


# ---------------------------------------------------------------- save, gacha

func _load_save() -> void:
	if FileAccess.file_exists(SAVE):
		var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
		if d is Dictionary:
			save = d
	if not save.has("seed"):
		save["seed"] = int(Time.get_unix_time_from_system()) % 100000
	gacha = G.new(int(save.seed))
	gacha.wallet = W.open("all-aboard")
	for b in B.banners():
		b["art"] = load("res://assets/art/stall.jpg")
		gacha.add_banner(b)
	gacha.from_dict(save.get("gacha", {}))
	difficulty = save.get("difficulty", "standard")


func _write_save() -> void:
	save["gacha"] = gacha.to_dict()
	save["difficulty"] = difficulty
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(save))


func hat() -> String:
	var h: String = save.get("hat", "")
	if h != "" and not gacha.owns(h):
		return ""
	return h


# ---------------------------------------------------------------- sound

func play(name: String, vol := 0.0) -> void:
	if not snd.has(name):
		return
	for p in sfx_players:
		if not p.playing:
			p.stream = snd[name]
			p.volume_db = vol
			p.play()
			return


func _music(path: String) -> void:
	var s = load(path)
	if music.stream == s and music.playing:
		return
	if s is AudioStreamOggVorbis:
		s.loop = true
	music.stream = s
	music.play()


func _apply_volume() -> void:
	var mv: float = settings.get_value("master_volume")
	AudioServer.set_bus_volume_db(0, linear_to_db(max(0.001, mv)))
	if music:
		music.volume_db = linear_to_db(max(0.001, float(settings.get_value("music_volume")))) - 4.0


# ---------------------------------------------------------------- ui helpers

func fs(n: int) -> int:
	return settings.font_size(n)


func _clear_ui() -> void:
	if ui:
		ui.queue_free()
	ui = Control.new()
	ui.size = Vector2(1280, 720)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(ui)
	hud.clear()


func _label(parent: Node, text: String, size := 18, col := VELLUM, font: Font = null, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font if font else f_body)
	l.add_theme_font_size_override("font_size", fs(size))
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = align
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _box(bg: Color, border := GOLD_DEEP, radius := 10, bw := 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	if settings.get_value("high_contrast"):
		sb.bg_color = Color(bg.r * 0.6, bg.g * 0.6, bg.b * 0.6, 1.0)
		sb.border_color = Color.WHITE
	return sb


func _button(parent: Node, text: String, cb: Callable, primary := false, size := 18) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", f_title)
	b.add_theme_font_size_override("font_size", fs(size))
	var base := Color("#3a2f63") if primary else Color("#1c1733")
	b.add_theme_stylebox_override("normal", _box(Color(base, 0.94), GOLD if primary else GOLD_DEEP))
	b.add_theme_stylebox_override("hover", _box(base.lightened(0.18), GOLD))
	b.add_theme_stylebox_override("pressed", _box(base.darkened(0.2), GOLD))
	b.add_theme_stylebox_override("disabled", _box(Color(0.12, 0.11, 0.18, 0.8), Color(0.3, 0.3, 0.35)))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.focus_mode = Control.FOCUS_NONE   # Space calls the wave; it must never press the last clicked button
	b.add_theme_color_override("font_color", GOLD if primary else VELLUM)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(0.55, 0.55, 0.6))
	b.pressed.connect(func(): play("ui_click", -6.0); cb.call())
	parent.add_child(b)
	return b


func _panel(parent: Node, rect: Rect2, bg := Color(0.07, 0.06, 0.14, 0.9)) -> Panel:
	var p := Panel.new()
	p.position = rect.position
	p.size = rect.size
	p.add_theme_stylebox_override("panel", _box(bg))
	parent.add_child(p)
	return p


func _vbox(parent: Node, pos: Vector2, w: float, sep := 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.position = pos
	v.custom_minimum_size.x = w
	v.size.x = w
	v.add_theme_constant_override("separation", sep)
	parent.add_child(v)
	return v


func _frame(id: String) -> AtlasTexture:
	var a := AtlasTexture.new()
	a.atlas = tex[id]
	a.region = Rect2(0, 0, 72, 96)
	return a


# ---------------------------------------------------------------- title

func _title() -> void:
	screen = "title"
	game = null
	_clear_ui()
	_music("res://assets/music/music_home.ogg")
	var v := _vbox(ui, Vector2(80, 250), 420, 12)
	_button(v, "Play: " + D.DIFFICULTY[difficulty].name, func(): shore = -1; _start_run(), true, 24)
	_button(v, "Shore leave: play one map", _shore_screen)
	_button(v, "Shift: change difficulty", func():
		var keys := D.DIFFICULTY.keys()
		difficulty = keys[(keys.find(difficulty) + 1) % keys.size()]
		_write_save(); _title())
	_button(v, "Jimmy & Jesse's Rate-Up Stall", _stall)
	_button(v, "Welcome hat: " + _hat_name(hat()), _cycle_hat)
	_button(v, "How to play", _help)
	_button(v, "Settings", _settings_screen)
	_button(v, "Credits and licences", _credits)
	if not OS.has_feature("web"):
		_button(v, "Quit", func(): get_tree().quit())
	var best = save.get("best", {})
	if best is Dictionary and not best.is_empty():
		_label(ui, "Best: %s, %d moved in (%s)" % [best.get("verdict", ""), int(best.get("aboard", 0)), best.get("diff", "")], 16, LILAC).position = Vector2(80, 670)
	_label(ui, "v" + VERSION + "  ·  A Jam Jar by Artache", 14, Color(1, 1, 1, 0.5)).position = Vector2(1040, 690)
	queue_redraw()


func _shore_screen() -> void:
	screen = "shore"
	_clear_ui()
	_label(ui, "SHORE LEAVE", 40, GOLD, f_title).position = Vector2(80, 60)
	var sub := _label(ui, "Play one map of Weary Reach on its own. Every map is open. Shift: %s. The crew start fresh, with a few extra favours on later maps." % D.DIFFICULTY[difficulty].name, 18, VELLUM)
	sub.position = Vector2(80, 118)
	sub.size = Vector2(1120, 50)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for i in range(D.MAPS.size()):
		var m = D.MAPS[i]
		var x := 60.0 + i * 295.0
		var tr := TextureRect.new()
		tr.texture = tex[m.bg]
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.position = Vector2(x, 190)
		tr.size = Vector2(275, 155)
		ui.add_child(tr)
		var v := _vbox(ui, Vector2(x, 356), 275, 8)
		_label(v, m.name, 24, GOLD, f_title)
		var n := 0
		for w in m.waves:
			for g in w:
				n += int(g[1])
		var l := _label(v, "%d waves, %d creatures%s" % [m.waves.size(), n, ", and the Stamina Leech" if i == D.MAPS.size() - 1 else ""], 16, LILAC)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_button(v, "Go ashore", func(): shore = i; _start_run(), true, 18)
	var b := _button(ui, "Back", _title)
	b.position = Vector2(80, 640)
	queue_redraw()


func _hat_name(h: String) -> String:
	if h == "":
		return "none"
	return gacha.item(h).get("name", h)


func _cycle_hat() -> void:
	var owned := [""]
	for b in B.banners():
		for it in b.pool:
			if gacha.owns(it.id):
				owned.append(it.id)
	var i := owned.find(hat())
	save["hat"] = owned[(i + 1) % owned.size()]
	_write_save()
	_title()


func _help() -> void:
	screen = "help"
	_clear_ui()
	_panel(ui, Rect2(140, 60, 1000, 600), Color(0.07, 0.06, 0.14, 0.94))
	var v := _vbox(ui, Vector2(180, 90), 920, 10)
	_label(v, "HOW TO PLAY", 30, GOLD, f_title)
	var txt := [
		"The Creep has gilded the creatures of the Weary Reach, and they are charging the Contrary. Nobody here fights them.",
		"Click a crew member at the bottom, then click beside the route to ask them for a favour. Each of the six is hired once and comes along to every map.",
		"Each one takes the shine off in their own way. A creature with no shine left is calm, trots aboard and moves in. Calm creatures thank you with Favours.",
		"A creature that arrives still shining barges in and makes a Mess. At 25 Mess Laura closes the doors and the run ends. Nobody is ever hurt.",
		"Click a placed crew member to coax them (Lazy, Mildly bothered, Actually trying) or move them. The last coax picks a habit: more reach or more speed. Moving takes a moment: nobody here runs.",
		"You call each wave yourself. There is no clock. Space calls the next wave, 2 toggles double speed, P pauses, Esc cancels. Shore leave on the title plays any one map.",
		"Finish a run to earn Thank-you Notes for Jimmy and Jesse's stall. Everything there is a hat for your guests. Odds are printed and you can just buy what you want.",
	]
	for s in txt:
		var l := _label(v, "•  " + s, 18, VELLUM)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 900
	var crew_txt := ""
	for id in D.CREW_ORDER:
		crew_txt += "%s, %s: %s\n" % [D.CREW[id].name, D.CREW[id].role.to_lower(), D.CREW[id].blurb]
	var l2 := _label(v, crew_txt, 14, LILAC)
	l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l2.custom_minimum_size.x = 900
	_button(ui, "Back", _title).position = Vector2(1040, 600)


func _credits() -> void:
	screen = "credits"
	_clear_ui()
	_panel(ui, Rect2(140, 50, 1000, 620), Color(0.07, 0.06, 0.14, 0.94))
	var v := _vbox(ui, Vector2(180, 80), 920, 6)
	_label(v, "CREDITS AND LICENCES", 28, GOLD, f_title)
	var lines := [
		"Contrary Quest: All Aboard. A Jam Jar by Artache. Directed by Nero. Built with Claude (Anthropic).",
		"Characters, creatures and world from Contrary Quest: Starchasers (Nero's own). Art reused from Starchasers: crew walk sprites, Weary Reach fauna, the Stamina Leech, Weary Reach maps, the Contrary, story CGs. Made with AI image tools (ChatGPT Images) on Nero's account and owned by Nero.",
		"Original designs of Nero, Aria, Charlotte, Laura, Zephir and Mara from the Popular Fantasy Character Pack, (C) Yutaro Tsuyuki. The art in this game is the Starchasers redesign.",
		"Music and sound effects synthesised in house for Starchasers. Dawn horizon motif: Artache.",
		"Fonts: Oxanium (The Oxanium Project Authors), Nunito (Vernon Adams et al.), Caveat (The Caveat Project Authors), all SIL Open Font License 1.1. DejaVu Sans (Bitstream Vera / DejaVu free licence).",
		"Made with Godot Engine (MIT licence, (c) 2014-present Godot Engine contributors, (c) 2007-2014 Juan Linietsky, Ariel Manzur).",
		"This game contains AI-generated art. It never connects to the internet, sells nothing and has no timers.",
	]
	for s in lines:
		var l := _label(v, s, 16, VELLUM)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 900
	_button(ui, "Back", _title).position = Vector2(1040, 600)


func _settings_screen() -> void:
	screen = "settings"
	_clear_ui()
	_panel(ui, Rect2(340, 90, 600, 540), Color(0.07, 0.06, 0.14, 0.94))
	var v := _vbox(ui, Vector2(380, 120), 520, 10)
	_label(v, "SETTINGS", 28, GOLD, f_title)
	var ts: float = settings.get_value("text_scale")
	_button(v, "Text size: %d%%" % int(ts * 100), func():
		var n := 1.25 if ts < 1.2 else (1.5 if ts < 1.4 else 1.0)
		settings.set_value("text_scale", n); settings.save(); _settings_screen())
	for key in ["reduce_motion", "high_contrast"]:
		var on: bool = settings.get_value(key)
		var nm := "Reduce motion" if key == "reduce_motion" else "High contrast"
		_button(v, "%s: %s" % [nm, "on" if on else "off"], func():
			settings.set_value(key, not on); settings.save(); _settings_screen())
	for key in ["master_volume", "music_volume"]:
		var vol: float = settings.get_value(key)
		var nm := "Volume" if key == "master_volume" else "Music"
		_button(v, "%s: %d%%" % [nm, int(round(vol * 100))], func():
			var n := vol + 0.2
			if n > 1.01: n = 0.0
			settings.set_value(key, n); settings.save(); _apply_volume(); _settings_screen())
	_label(v, "Odds on the stall are always shown. That one doesn't switch off.", 14, LILAC)
	_button(v, "Back", (func(): _back_from_settings()))


func _back_from_settings() -> void:
	if game != null and not game.over:
		paused = false
		_play_ui()
	else:
		_title()


# ---------------------------------------------------------------- stall (the kit gacha)

func _stall() -> void:
	screen = "stall"
	_clear_ui()
	var panel = preload("res://addons/jj_kit/jj_gacha_panel.gd").new()
	var theme := {"sign": Rect2(0.30, 0.24, 0.40, 0.13), "fonts": {"title": f_title, "body": f_body, "accent": f_hand},
		"colors": {"ink": INK, "bone": VELLUM, "velvet": NIGHT, "blood": ROSE, "spectre": LILAC, "gold": GOLD,
			"rarity": {"common": Color("#bfe3c8"), "rare": Color("#9fb7ff"), "epic": Color("#c9a6dc"), "legend": GOLD}},
		"lines": {"rummage": ["Jesse, the odds are printed. We have to print them now.", "Rate-up! Totally real rate-up!", "Don't tell Aria we're parked here."],
			"legend": "Jimmy: \"That one was real?\" Jesse: \"They're all real, Jimmy. That's the joke.\""},
		"sounds": {"common": snd.get("flip3"), "rare": snd.get("deal"), "epic": snd.get("fx_spark_shower"), "legend": snd.get("fanfare5")}}
	panel.setup(gacha, settings, {}, {"notes": "Thank-you Notes", "lumens": "Lumens"}, theme)
	ui.add_child(panel)
	panel.closed.connect(func(): _write_save(); _title())
	queue_redraw()


# ---------------------------------------------------------------- play

func _start_run() -> void:
	game = R.new(difficulty, int(Time.get_ticks_msec()) + int(save.seed), shore)
	bubbles.clear()
	gave_up = false
	speed = 1.0
	paused = false
	placing = ""
	moving = ""
	selected = ""
	floats.clear()
	sparks.clear()
	_enter_map()


func _enter_map() -> void:
	screen = "play"
	_music(D.MAPS[game.map_i].music)
	_say(D.MAPS[game.map_i].name + ". Place the crew, then call the first wave.")
	play("chapter", -4.0)
	_play_ui()


func _play_ui() -> void:
	screen = "play"
	_clear_ui()
	# top bar
	var top := _panel(ui, Rect2(0, 0, 1280, 56), Color(0.05, 0.04, 0.11, 0.86))
	top.mouse_filter = Control.MOUSE_FILTER_STOP
	hud.map = _label(ui, "", 20, GOLD, f_title)
	hud.map.position = Vector2(16, 12)
	hud.stats = _label(ui, "", 18, VELLUM, f_body)
	hud.stats.position = Vector2(330, 14)
	var hb := HBoxContainer.new()
	hb.position = Vector2(1000, 8)
	hb.add_theme_constant_override("separation", 6)
	ui.add_child(hb)
	hud.speed = _button(hb, "1x", _toggle_speed, false, 15)
	hud.pause = _button(hb, "Pause", _toggle_pause, false, 15)
	_button(hb, "Menu", _menu, false, 15)
	# bottom crew bar
	var bot := _panel(ui, Rect2(0, 630, 1280, 90), Color(0.05, 0.04, 0.11, 0.9))
	bot.mouse_filter = Control.MOUSE_FILTER_STOP
	hud.cards = {}
	var x := 10.0
	for id in D.CREW_ORDER:
		var b := Button.new()
		b.position = Vector2(x, 638)
		b.size = Vector2(134, 76)
		b.icon = _frame(id)
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 40)
		b.add_theme_font_override("font", f_body)
		b.add_theme_font_size_override("font_size", fs(12))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_stylebox_override("normal", _box(Color(0.1, 0.08, 0.2, 0.95), GOLD_DEEP, 8))
		b.add_theme_stylebox_override("hover", _box(Color(0.18, 0.14, 0.32, 0.95), GOLD, 8))
		b.add_theme_stylebox_override("pressed", _box(Color(0.25, 0.2, 0.4, 0.95), GOLD, 8))
		b.add_theme_stylebox_override("disabled", _box(Color(0.08, 0.07, 0.12, 0.95), Color(0.3, 0.3, 0.35), 8))
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.add_theme_color_override("font_color", VELLUM)
		b.add_theme_color_override("font_disabled_color", Color(0.6, 0.6, 0.65))
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(_card_pressed.bind(id))
		ui.add_child(b)
		hud.cards[id] = b
		x += 137
	hud.wave = _button(ui, "Call the next wave", _call_wave, true, 20)
	hud.wave.position = Vector2(972, 642)
	hud.wave.size = Vector2(300, 44)
	hud.next = _label(ui, "", 12, LILAC)
	hud.next.position = Vector2(974, 692)
	# selected crew panel
	hud.sel = _panel(ui, Rect2(10, 440, 420, 184), Color(0.07, 0.06, 0.14, 0.94))
	hud.sel.mouse_filter = Control.MOUSE_FILTER_STOP
	hud.sel_v = _vbox(hud.sel, Vector2(14, 10), 392, 4)
	hud.sel.visible = false
	# ticker
	hud.ticker = _label(ui, "", 22, VELLUM, f_hand, HORIZONTAL_ALIGNMENT_CENTER)
	hud.ticker.position = Vector2(340, 590)
	hud.ticker.size = Vector2(600, 30)
	hud.ticker.add_theme_color_override("font_outline_color", NIGHT)
	hud.ticker.add_theme_constant_override("outline_size", 6)
	# overlay (map done)
	hud.overlay = Control.new()
	hud.overlay.size = Vector2(1280, 720)
	hud.overlay.visible = false
	ui.add_child(hud.overlay)
	_refresh_hud()


func _refresh_hud() -> void:
	if game == null or not hud.has("stats"):
		return
	var m = D.MAPS[game.map_i]
	hud.map.text = m.name
	var wv: int = game.shown_wave()
	hud.stats.text = "Wave %d of %d     Favours %d     Aboard %d     Mess %d / %d" % [max(1, wv), game.shown_total(), game.favours, game.aboard, game.mess, D.MESS_MAX]
	hud.speed.text = "%dx" % int(speed)
	hud.pause.text = "Resume" if paused else "Pause"
	for id in D.CREW_ORDER:
		var c = game.crew[id]
		var b: Button = hud.cards[id]
		var cost: int = game.hire_cost(id)
		if c.placed:
			b.text = "%s\n%s" % [D.CREW[id].name, D.LEVEL_NAMES[c.lvl]]
		elif c.hired:
			b.text = "%s\nOn the bench: free" % D.CREW[id].name
		else:
			b.text = "%s\nAsk: %d favours" % [D.CREW[id].name, cost]
		b.disabled = (not c.placed) and game.favours < cost
		b.modulate = Color(1.3, 1.2, 0.8) if (placing == id or selected == id or moving == id) else Color.WHITE
	hud.wave.disabled = not game.can_start_wave()
	if game.wave_active:
		hud.wave.text = "Wave in progress"
	elif game.map_done:
		hud.wave.text = "Map clear"
	else:
		hud.wave.text = "Call wave %d" % (game.shown_wave() + 1)
	hud.next.text = _next_preview()
	_refresh_sel()


func _next_preview() -> String:
	if game.wave_i + 1 >= game.waves().size():
		return ""
	var counts := {}
	for g in game.waves()[game.wave_i + 1]:
		counts[g[0]] = counts.get(g[0], 0) + int(g[1])
	var parts := []
	for k in counts:
		parts.append("%d %s" % [counts[k], D.FAUNA[k].name])
	return "Next: " + ", ".join(parts)


func _refresh_sel() -> void:
	if not hud.has("sel"):
		return
	hud.sel.visible = selected != ""
	if selected == "":
		return
	for ch in hud.sel_v.get_children():
		ch.queue_free()
	var c = game.crew[selected]
	var st: Dictionary = D.CREW[selected]
	_label(hud.sel_v, "%s, %s" % [st.name, st.role.to_lower()], 20, GOLD, f_title)
	_label(hud.sel_v, "Level %d: %s%s%s" % [c.lvl + 1, D.LEVEL_NAMES[c.lvl], "   (drained by the Leech)" if c.drained else "", "   (Lucene's notes: faster)" if c.buffed else ""], 14, LILAC)
	var uc0: int = game.upgrade_cost(selected)
	var btxt: String = st.blurb
	if c.lvl == 1 and uc0 > 0:
		btxt = "One last coax, and %s picks up a habit for good: %s (+20%% range) or %s (+25%% speed)." % [st.name, D.HABITS[selected].reach, D.HABITS[selected].pace]
	elif c.habit != "":
		btxt = st.blurb + "  Habit: " + D.HABITS[selected][c.habit] + "."
	var l := _label(hud.sel_v, btxt, 13, VELLUM)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 390
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 8)
	hud.sel_v.add_child(hb)
	var uc: int = game.upgrade_cost(selected)
	if c.lvl == 1 and uc > 0:
		# the last coax: pick a habit
		var hb2 := HBoxContainer.new()
		hb2.add_theme_constant_override("separation", 8)
		hud.sel_v.add_child(hb2)
		hud.sel_v.move_child(hb2, hb.get_index())
		for hk in ["reach", "pace"]:
			var hbtn := _button(hb2, "%s: %d" % [D.HABITS[selected][hk], uc], func(): if game.upgrade(selected, hk): play("levelup", -4.0); _refresh_hud(), false, 14)
			hbtn.disabled = game.favours < uc
			hbtn.tooltip_text = "+20% range" if hk == "reach" else "+25% speed"
	else:
		var ub := _button(hb, "Coax: %d" % uc if uc > 0 else D.HABITS[selected].get(c.habit, "Fully bothered"), func(): if game.upgrade(selected): play("levelup", -4.0); _refresh_hud(), false, 15)
		ub.disabled = uc < 0 or game.favours < uc
	_button(hb, "Move", func(): moving = selected; placing = ""; _say("Where to? Somewhere with a chair, ideally."); _refresh_hud(), false, 15)
	_button(hb, "Close", func(): selected = ""; _refresh_hud(), false, 15)


func _card_pressed(id: String) -> void:
	if game.crew[id].placed:
		selected = id
		placing = ""
		moving = ""
	else:
		placing = id
		selected = ""
		moving = ""
		_say("Click beside the route to place %s. Right click to cancel." % D.CREW[id].name)
	_refresh_hud()


func _call_wave() -> void:
	if game.can_start_wave():
		game.start_wave()
		cat_d = 0.0
		play("b_charge", -6.0)
		_refresh_hud()


func _toggle_speed() -> void:
	speed = 2.0 if speed < 1.5 else 1.0
	_refresh_hud()


func _toggle_pause() -> void:
	paused = not paused
	_refresh_hud()


func _menu() -> void:
	paused = true
	_clear_ui()
	_panel(ui, Rect2(440, 200, 400, 300), Color(0.07, 0.06, 0.14, 0.96))
	var v := _vbox(ui, Vector2(480, 230), 320, 10)
	_label(v, "PAUSED", 26, GOLD, f_title)
	_button(v, "Back to the route", func(): paused = false; _play_ui(), true)
	_button(v, "Settings", _settings_screen)
	_button(v, "Give up the run", func(): game.over = true; game.won = false; gave_up = true; _finish())
	_button(v, "Title", _title)


func _say(s: String) -> void:
	ticker = s
	ticker_t = 4.0
	if hud.has("ticker"):
		hud.ticker.text = s


func _process(delta: float) -> void:
	t += delta
	if screen == "play" and game != null and not paused and not hud.overlay.visible:
		var steps := int(speed)
		var dt: float = min(delta, 0.05)
		for i in range(steps):
			game.tick(dt)
			_handle_events()
			if game.over:
				break
		if cat_d >= 0.0:
			cat_d += 170.0 * dt * speed
			if cat_d > game.total_len:
				cat_d = -1.0
		if game.over:
			_finish()
			return
		if game.map_done and not hud.overlay.visible:
			_map_done()
	_update_fx(delta * (speed if screen == "play" and not paused else 1.0))
	if ticker_t > 0.0:
		ticker_t -= delta
		if ticker_t <= 0.0 and hud.has("ticker"):
			hud.ticker.text = ""
	if Engine.get_process_frames() % 6 == 0 and screen == "play":
		_refresh_hud_light()
	queue_redraw()


func _refresh_hud_light() -> void:
	if hud.has("stats") and game != null:
		hud.stats.text = "Wave %d of %d     Favours %d     Aboard %d     Mess %d / %d" % [max(1, game.shown_wave()), game.shown_total(), game.favours, game.aboard, game.mess, D.MESS_MAX]
		for id in D.CREW_ORDER:
			var c = game.crew[id]
			hud.cards[id].disabled = (not c.placed) and game.favours < game.hire_cost(id)
		hud.wave.disabled = not game.can_start_wave()
		if not game.wave_active and hud.wave.text == "Wave in progress":
			_refresh_hud()


func _handle_events() -> void:
	for e in game.events:
		match e.type:
			"calm":
				hearts.append({"pos": e.pos + Vector2(0, -30), "t": 1.2})
				_burst(e.pos + Vector2(0, -20), GOLD, 7)
				_float("+%d" % D.FAUNA[e.kind].favours, e.pos + Vector2(14, -40), GOLD)
				play("b_heal", -10.0)
			"board":
				play("pop", -12.0)
				rings.append({"pos": game.path[game.path.size() - 1], "t": 0.6})
			"barge":
				_float("Mess +%d" % e.mess, game.path[game.path.size() - 1] + Vector2(70, -30), ROSE, true)
				play("bonk", -4.0)
				_shake(5.0 + 2.0 * e.mess)
				if randf() < 0.5:
					_say(D.BARGE_LINES[randi() % D.BARGE_LINES.size()])
			"act":
				var f := _fauna_by_uid(e.uid)
				var p: Vector2 = f.pos if not f.is_empty() else game.crew[e.id].pos
				match e.id:
					"nero":
						_float("Sit. Talk.", p + Vector2(0, -50), LILAC)
						play("settle", -6.0)
					"laura":
						_float("%d → %d" % [int(ceil(e.from)), int(ceil(e.to))], p + Vector2(0, -52), VELLUM)
						play("fx_hit_star", -12.0)
					"zephir":
						_float("rewind", p + Vector2(0, -50), Color("#7fd6e8"))
						play("fx_clock", -8.0)
						_burst(p, Color("#7fd6e8"), 8)
					"lucene":
						_burst(p, Color("#fff2b0"), 4)
					"mara":
						var mp: Vector2 = game.crew.mara.pos
						_float("STOMP", mp + Vector2(0, -60), Color("#ffb27a"))
						_burst(mp + Vector2(0, 26), Color("#ffb27a"), 10)
						rings.append({"pos": mp + Vector2(0, 26), "t": 0.6})
						_shake(2.5)
						play("fx_hit_sun", -10.0)
				if randf() < 0.04 and not bubbles.has(e.id):
					var st: Dictionary = D.CREW[e.id]
					_bubble(e.id, st.lines[randi() % st.lines.size()])
			"wave":
				_say(D.WAVE_LINES[randi() % D.WAVE_LINES.size()])
				banner = {"text": "WAVE %d" % int(e.n), "t": 1.6}
			"wave_done":
				_float("Wave settled: +%d favours" % e.bonus, Vector2(640, 120), GOLD, true)
				play("claim", -4.0)
				call_deferred("_refresh_hud")
			"place":
				play("b_place", -4.0)
				var st2: Dictionary = D.CREW[e.id]
				_bubble(e.id, st2.lines[0])
				var v := "kv_%s_0" % e.id
				if snd.has(v):
					play(v, -6.0)
			"leech":
				_say("Something big is coming up the Hollow. It looks... tired.")
				_shake(14.0)
				banner = {"text": "THE STAMINA LEECH", "t": 2.4}
				_music("res://assets/music/music_showdown.ogg")
				play("timestop", -2.0)
			"leech_calm":
				_say("The Leech stops. It looks up at Nero. It wanted to be full. Just once.")
				play("fanfare5", -2.0)
				_burst(e.get("pos", Vector2(640, 360)), GOLD, 30)
			"closed":
				play("wahwah", -2.0)
			"upgrade":
				var lines3: Array = D.CREW[e.id].get("up_lines", [])
				if not lines3.is_empty():
					_bubble(e.id, lines3[min(e.lvl, lines3.size()) - 1])
	game.events.clear()


func _fauna_by_uid(uid: int) -> Dictionary:
	for f in game.fauna:
		if f.uid == uid:
			return f
	return {}


func _shake(px: float) -> void:
	if not settings.get_value("reduce_motion"):
		shake = max(shake, px)


func _bubble(id: String, text: String) -> void:
	bubbles[id] = {"text": text, "t": 2.8}


func _float(s: String, p: Vector2, col: Color, big := false) -> void:
	floats.append({"text": s, "pos": p, "t": 1.4, "col": col, "big": big})


func _burst(p: Vector2, col: Color, n: int) -> void:
	if settings.get_value("reduce_motion"):
		n = int(n / 3)
	for i in range(n):
		var a := randf() * TAU
		sparks.append({"pos": p, "vel": Vector2(cos(a), sin(a)) * randf_range(40, 140), "t": randf_range(0.4, 0.9), "col": col})


func _update_fx(dt: float) -> void:
	for f in floats:
		f.t -= dt
		f.pos.y -= 26.0 * dt
	floats = floats.filter(func(f): return f.t > 0.0)
	for s in sparks:
		s.t -= dt
		s.pos += s.vel * dt
		s.vel *= 0.93
	sparks = sparks.filter(func(s): return s.t > 0.0)
	for h in hearts:
		h.t -= dt
		h.pos.y -= 30.0 * dt
	hearts = hearts.filter(func(h): return h.t > 0.0)
	for r in rings:
		r.t -= dt
	rings = rings.filter(func(r): return r.t > 0.0)
	if not banner.is_empty():
		banner.t -= dt
		if banner.t <= 0.0:
			banner = {}
	shake = max(0.0, shake - 40.0 * dt)
	position = Vector2(randf_range(-shake, shake), randf_range(-shake, shake)) if shake > 0.0 and screen == "play" else Vector2.ZERO
	for id in bubbles.keys():
		bubbles[id].t -= dt
		if bubbles[id].t <= 0.0:
			bubbles.erase(id)


func _map_done() -> void:
	hud.overlay.visible = true
	for ch in hud.overlay.get_children():
		ch.queue_free()
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	dim.size = Vector2(1280, 720)
	hud.overlay.add_child(dim)
	_panel(hud.overlay, Rect2(370, 70, 540, 500), Color(0.07, 0.06, 0.14, 0.96))
	var v := _vbox(hud.overlay, Vector2(405, 92), 470, 7)
	var m = D.MAPS[game.map_i]
	_label(v, m.name.to_upper() + " IS QUIET", 26, GOLD, f_title)
	_label(v, "%d have moved in so far. Mess: %d of %d." % [game.aboard, game.mess, D.MESS_MAX], 18, VELLUM)
	_label(v, "The crew walk on with you and wait on the bench. Placing them again is free.", 15, LILAC).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if game.map_i < D.MAP_TALKS.size():
		for ln in D.MAP_TALKS[game.map_i]:
			var tl := _label(v, "%s: %s" % [D.CREW[ln[0]].name, ln[1].replace("{n}", str(game.aboard))], 21, VELLUM, f_hand)
			tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var nm: String = D.MAPS[game.map_i + 1].name if game.map_i + 1 < D.MAPS.size() else ""
	_label(v, "On the road to %s you find something. Take one:" % nm, 15, GOLD)
	for fd in D.FINDS:
		var fb := _button(v, fd.name, func():
			game.start_map(game.map_i + 1)
			game.take_find(fd.id)
			selected = ""; placing = ""; moving = ""
			_enter_map()
			_say(fd.name + ": " + fd.what), false, 16)
		fb.tooltip_text = fd.what
		var fl := _label(v, fd.what, 13, LILAC)
		fl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	play("fanfare5", -6.0)


func _finish() -> void:
	if screen == "ending" or screen == "result":
		return
	if game.won and game.leech_calmed:
		screen = "ending"
		ending_step = 0
		_clear_ui()
		_music("res://assets/music/music_tender.ogg")
		_ending_ui()
	else:
		_results()


func _ending_ui() -> void:
	_clear_ui()
	var lines := [
		"Nero doesn't finish it. He sits down next to the Leech and asks what it actually wanted.\nIt wanted to be full. Just once.",
		"\"Honestly, same.\" The Contrary has an engine room, and a ship always needs a battery.\nThe Hollow's lamps stay lit tonight.",
	]
	var p := _panel(ui, Rect2(140, 560, 1000, 120), Color(0.05, 0.04, 0.11, 0.88))
	var l := _label(p, lines[ending_step], 22, VELLUM, f_body, HORIZONTAL_ALIGNMENT_CENTER)
	l.position = Vector2(20, 18)
	l.size = Vector2(960, 90)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var b := _button(ui, "Next" if ending_step == 0 else "See the results", func():
		ending_step += 1
		if ending_step >= 2: _results()
		else: _ending_ui(), true, 18)
	b.position = Vector2(1000, 500)
	queue_redraw()


func _results() -> void:
	screen = "result"
	_clear_ui()
	_music("res://assets/music/music_home.ogg")
	var r: float = game.ratio()
	var verdict: Array = D.VERDICTS[D.VERDICTS.size() - 1]
	if game.won:
		for vd in D.VERDICTS:
			if r >= vd[0] - 0.0001:
				verdict = vd
				break
		if verdict[0] >= 1.0 and not game.leech_calmed and (game.only_map < 0 or game.only_map == D.MAPS.size() - 1):
			verdict = D.VERDICTS[1]
	var notes: Dictionary = game.notes_earned()
	if gave_up:
		notes = {"n": 0, "why": "No Thank-you Notes for a run you gave up. Nobody minds."}
	if notes.n > 0:
		gacha.add_resource("notes", notes.n)
	var best = save.get("best", {})
	if game.only_map < 0 and (not (best is Dictionary) or int(best.get("aboard", -1)) < game.aboard):
		save["best"] = {"verdict": verdict[1], "aboard": game.aboard, "diff": D.DIFFICULTY[difficulty].name}
	_write_save()
	result = {"verdict": verdict[1], "line": verdict[2], "aboard": game.aboard, "met": game.met, "mess": game.mess, "notes": notes}
	_panel(ui, Rect2(240, 70, 800, 420), Color(0.07, 0.06, 0.14, 0.95))
	var v := _vbox(ui, Vector2(290, 100), 700, 10)
	var vl := _label(v, verdict[1], 52, GOLD, f_title, HORIZONTAL_ALIGNMENT_CENTER)
	vl.custom_minimum_size.x = 700
	vl.rotation_degrees = 0
	var l1 := _label(v, verdict[2], 20, VELLUM, f_body, HORIZONTAL_ALIGNMENT_CENTER)
	l1.custom_minimum_size.x = 700
	_label(v, "Moved in: %d of %d met     Mess: %d of %d     Shift: %s%s" % [game.aboard, game.met, game.mess, D.MESS_MAX, D.DIFFICULTY[difficulty].name, ("     Shore leave: " + D.MAPS[game.only_map].name) if game.only_map >= 0 else ""], 18, LILAC, f_body, HORIZONTAL_ALIGNMENT_CENTER).custom_minimum_size.x = 700
	if game.leech_calmed:
		_label(v, "The Stamina Leech lives in the engine room now, under a blanket.", 18, VELLUM, f_hand, HORIZONTAL_ALIGNMENT_CENTER).custom_minimum_size.x = 700
	_label(v, notes.why if (notes.n > 0 or gave_up) else "No Thank-you Notes this time (nobody moved in).", 18, GOLD, f_body, HORIZONTAL_ALIGNMENT_CENTER).custom_minimum_size.x = 700
	var acts := []
	for id in D.CREW_ORDER:
		if game.crew[id].hired:
			acts.append("%s %s" % [D.CREW[id].name, D.LEVEL_NAMES[game.crew[id].lvl].to_lower()])
	var l2 := _label(v, "Crew: " + (", ".join(acts) if not acts.is_empty() else "nobody was asked"), 15, LILAC, f_body, HORIZONTAL_ALIGNMENT_CENTER)
	l2.custom_minimum_size.x = 700
	l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not game.aboard_by.is_empty():
		var gl := HBoxContainer.new()
		gl.add_theme_constant_override("separation", 6)
		gl.alignment = BoxContainer.ALIGNMENT_CENTER
		gl.custom_minimum_size = Vector2(700, 56)
		v.add_child(gl)
		_label(gl, "Guest list:", 16, LILAC, f_body)
		for k in D.FAUNA:
			if int(game.aboard_by.get(k, 0)) > 0:
				var tr := TextureRect.new()
				tr.texture = tex[k]
				tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				tr.custom_minimum_size = Vector2(44, 44)
				tr.tooltip_text = D.FAUNA[k].name
				gl.add_child(tr)
				_label(gl, "x%d " % int(game.aboard_by[k]), 16, GOLD, f_title)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	v.add_child(hb)
	_button(hb, "Copy result card", func():
		DisplayServer.clipboard_set("Contrary Quest: All Aboard\n%s: %d of %d moved in, mess %d/%d (%s)%s" % [verdict[1], game.aboard, game.met, game.mess, D.MESS_MAX, D.DIFFICULTY[difficulty].name, "\nThe Leech moved into the engine room." if game.leech_calmed else ""])
		_say("Copied."))
	_button(hb, "The stall", _stall)
	_button(hb, "Play again", _start_run, true)
	_button(hb, "Title", _title)
	play("b_win" if game.won else "wahwah", -4.0)
	queue_redraw()


# ---------------------------------------------------------------- input

func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if screen == "play":
			match ev.keycode:
				KEY_SPACE: _call_wave()
				KEY_2: _toggle_speed()
				KEY_P: _toggle_pause()
				KEY_ESCAPE:
					if placing != "" or moving != "" or selected != "":
						placing = ""; moving = ""; selected = ""; _refresh_hud()
					else:
						_menu()
	if screen != "play" or game == null:
		return
	if ev is InputEventMouseMotion:
		mouse = ev.position
	if ev is InputEventMouseButton and ev.pressed:
		mouse = ev.position
		if ev.button_index == MOUSE_BUTTON_RIGHT:
			placing = ""; moving = ""; selected = ""
			_refresh_hud()
			return
		if ev.button_index != MOUSE_BUTTON_LEFT or hud.overlay.visible:
			return
		if mouse.y < 56 or mouse.y > 630:
			return
		if placing != "":
			if game.place(placing, mouse):
				selected = ""
				placing = ""
			else:
				_say("Not there. Too close to the route or to someone else." if game.favours >= game.hire_cost(placing) else "Not enough favours yet.")
				play("ui_back", -6.0)
			_refresh_hud()
			return
		if moving != "":
			if game.move(moving, mouse):
				moving = ""
			else:
				_say("Not there.")
			_refresh_hud()
			return
		var hit := ""
		for id in game.crew:
			var c = game.crew[id]
			if c.placed and c.pos.distance_to(mouse) < 34:
				hit = id
		selected = hit
		_refresh_hud()


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	match screen:
		"title", "help", "credits", "settings", "stall", "shore":
			_draw_night()
			if screen == "title":
				_draw_title()
		"play":
			_draw_field()
		"ending":
			var img: Texture2D = tex.sit if ending_step == 0 else tex.engine
			draw_texture_rect(img, Rect2(0, 0, 1280, 720), false)
		"result":
			_draw_night()
			if game != null and game.leech_calmed:
				draw_texture_rect(tex.engine, Rect2(0, 0, 1280, 720), false, Color(1, 1, 1, 0.35))


func _draw_night() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), NIGHT)
	for s in stars:
		var a: float = 0.25 + 0.5 * s[1] + (0.15 * sin(t * 1.5 + s[1] * 20.0) if not settings.get_value("reduce_motion") else 0.0)
		draw_circle(s[0], 0.6 + s[1] * 1.4, Color(GOLD if s[1] > 0.85 else LILAC, a))


func _draw_title() -> void:
	var bob := 0.0 if settings.get_value("reduce_motion") else sin(t * 0.8) * 6.0
	draw_texture_rect(tex.ship, Rect2(560, 150 + bob, 680, 356), false)
	draw_string(f_title, Vector2(80, 120), "CONTRARY QUEST", HORIZONTAL_ALIGNMENT_LEFT, -1, fs(26), LILAC)
	draw_string(f_title, Vector2(76, 200), "ALL ABOARD", HORIZONTAL_ALIGNMENT_LEFT, -1, fs(76), GOLD)
	draw_string(f_hand, Vector2(82, 236), "A tower defence where nobody gets defeated.", HORIZONTAL_ALIGNMENT_LEFT, -1, fs(26), VELLUM)
	# the crew stand on the gangway
	var x := 640.0
	for id in D.CREW_ORDER:
		var fr := int(t * 4.0 + x) % 4
		draw_texture_rect_region(tex[id], Rect2(x, 520, 72, 96), Rect2(fr * 72, 0, 72, 96))
		x += 90.0
	var h := hat()
	if h != "":
		_draw_hat(h, Vector2(1180, 560), 26.0)


func _draw_field() -> void:
	var m = D.MAPS[game.map_i]
	draw_texture_rect(tex[m.bg], Rect2(0, 0, 1280, 720), false)
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.05, 0.03, 0.12, 0.18))
	# the route
	var pts: PackedVector2Array = game.path
	draw_polyline(pts, Color(0.08, 0.05, 0.12, 0.35), 50.0, true)
	draw_polyline(pts, Color(0.96, 0.9, 0.72, 0.30), 40.0, true)
	for k in range(pts.size() - 1):
		var a: Vector2 = pts[k]
		var b: Vector2 = pts[k + 1]
		var l := a.distance_to(b)
		var n := int(l / 28.0)
		var off := fmod(t * 20.0, 28.0) if not settings.get_value("reduce_motion") else 0.0
		for i in range(n):
			var p := a.lerp(b, clamp((i * 28.0 + off) / l, 0.0, 1.0))
			draw_circle(p, 2.2, Color(GOLD, 0.7))
	var end_p: Vector2 = pts[pts.size() - 1]
	if m.end == "edge":
		draw_texture_rect(tex.ship, Rect2(-150, end_p.y - 110, 300, 157), false, Color(1, 1, 1, 0.95))
	draw_string(f_hand, end_p + Vector2(20, -62) if m.end == "ramp" else Vector2(16, end_p.y - 120), "the Contrary", HORIZONTAL_ALIGNMENT_LEFT, -1, fs(24), GOLD)
	# mess meter near the door
	var mr := Rect2(end_p.x + (10 if m.end == "ramp" else 150), end_p.y + 40, 100, 10)
	mr.position.x = clamp(mr.position.x, 10, 1170)
	draw_rect(mr, Color(0, 0, 0, 0.6))
	draw_rect(Rect2(mr.position, Vector2(mr.size.x * game.mess / float(D.MESS_MAX), mr.size.y)), ROSE)
	draw_string(f_body, mr.position + Vector2(0, -4), "Mess", HORIZONTAL_ALIGNMENT_LEFT, -1, fs(12), VELLUM)
	# ranges and auras
	for id in game.crew:
		var c = game.crew[id]
		if not c.placed:
			continue
		var L: int = c.lvl
		var rr: float = game.crew_range(id)
		if id == "aria":
			var pulse := 0.06 + 0.03 * sin(t * 3.0)
			draw_circle(c.pos, rr, Color(1.0, 0.6, 0.8, pulse))
		if selected == id or moving == id:
			draw_arc(c.pos, rr, 0, TAU, 64, Color(GOLD, 0.8), 2.0)
			if id == "lucene":
				draw_arc(c.pos, D.CREW.lucene.buff_range, 0, TAU, 64, Color(1, 0.95, 0.6, 0.5), 1.0)
	# beams and buff threads
	for id in game.crew:
		var c = game.crew[id]
		if id == "charlotte" and c.beam >= 0:
			var f := _fauna_by_uid(c.beam)
			if not f.is_empty():
				var a: Vector2 = c.pos + Vector2(10, -34)
				var w := 5.0 + 2.0 * sin(t * 30.0)
				draw_line(a, f.pos, Color(1.0, 0.55, 0.15, 0.85), w)
				draw_line(a, f.pos, Color(1.0, 0.95, 0.6, 0.9), w * 0.4)
		if c.buffed and id != "lucene":
			draw_dashed_line(game.crew.lucene.pos + Vector2(0, -20), c.pos + Vector2(0, -20), Color(1, 0.95, 0.6, 0.35), 1.5, 6.0)
	# fauna, back to front by y
	var list: Array = game.fauna.duplicate()
	list.sort_custom(func(a, b): return a.pos.y < b.pos.y)
	for f in list:
		_draw_creature(f)
	# crew
	var crew_list := []
	for id in game.crew:
		if game.crew[id].placed:
			crew_list.append(id)
	crew_list.sort_custom(func(a, b): return game.crew[a].pos.y < game.crew[b].pos.y)
	for id in crew_list:
		_draw_crew(id, game.crew[id].pos, 1.0)
	for id in crew_list:
		if bubbles.has(id):
			_draw_bubble(game.crew[id].pos + Vector2(0, -74), bubbles[id].text, clamp(bubbles[id].t * 3.0, 0.0, 1.0))
	# the guide cat walks the route ahead of each wave
	if cat_d >= 0.0:
		var cp: Vector2 = game.pos_at(cat_d)
		var dv: Vector2 = game.dir_at(cat_d)
		var row := 1 if dv.x < -0.5 else (2 if dv.x > 0.5 else (3 if dv.y < 0 else 0))
		var fr := int(t * 8.0) % 3
		draw_texture_rect_region(tex.cat, Rect2(cp + Vector2(-20, -30), Vector2(39, 33)), Rect2(fr * 26, row * 22, 26, 22))
	# hover: crew range and creature card
	if placing == "" and moving == "":
		for id in game.crew:
			var hc = game.crew[id]
			if hc.placed and id != selected and hc.pos.distance_to(mouse) < 34:
				draw_arc(hc.pos, game.crew_range(id), 0, TAU, 64, Color(VELLUM, 0.5), 1.5)
		var hf := {}
		for f in game.fauna:
			if f.pos.distance_to(mouse + Vector2(0, 20)) < 32:
				hf = f
		if not hf.is_empty():
			var fd: Dictionary = D.FAUNA[hf.kind]
			var txt := "%s  ·  shine %d / %d" % [fd.name, int(ceil(hf.shine)), int(hf.max)] if not hf.calm else "%s  ·  calm, moving in" % fd.name
			var bx := Rect2(mouse + Vector2(16, -62), Vector2(330, 48))
			bx.position.x = min(bx.position.x, 1270 - bx.size.x)
			draw_rect(bx, Color(0.05, 0.04, 0.11, 0.9))
			draw_rect(bx, GOLD_DEEP, false, 1.5)
			draw_string(f_body, bx.position + Vector2(8, 19), txt, HORIZONTAL_ALIGNMENT_LEFT, 316, fs(14), GOLD)
			draw_string(f_body, bx.position + Vector2(8, 39), fd.trait, HORIZONTAL_ALIGNMENT_LEFT, 316, fs(12), VELLUM)
	# placing ghost
	var ghost := placing if placing != "" else moving
	if ghost != "":
		var ok: bool = game.valid_spot(mouse, ghost) and (moving != "" or game.favours >= game.hire_cost(ghost))
		draw_circle(mouse, game.crew_range(ghost), Color(0.6, 1.0, 0.6, 0.12) if ok else Color(1.0, 0.4, 0.4, 0.12))
		draw_arc(mouse, game.crew_range(ghost), 0, TAU, 64, Color(0.7, 1, 0.7, 0.7) if ok else Color(1, 0.5, 0.5, 0.7), 2.0)
		_draw_crew(ghost, mouse, 0.6)
	# first-time nudge
	var anyone := false
	for id in game.crew:
		anyone = anyone or game.crew[id].placed
	if not anyone and placing == "" and game.map_i == 0:
		var by: float = 600.0 - abs(sin(t * 3.0)) * 10.0
		draw_string_outline(f_hand, Vector2(10, by - 14), "Pick someone to ask for a favour", HORIZONTAL_ALIGNMENT_LEFT, -1, fs(26), 6, NIGHT)
		draw_string(f_hand, Vector2(10, by - 14), "Pick someone to ask for a favour", HORIZONTAL_ALIGNMENT_LEFT, -1, fs(26), GOLD)
		draw_colored_polygon(PackedVector2Array([Vector2(70, by), Vector2(90, by), Vector2(80, by + 16)]), GOLD)
	elif anyone and game.wave_i < 0 and not game.wave_active and placing == "" and game.map_i == 0:
		var by2: float = 600.0 - abs(sin(t * 3.0)) * 10.0
		draw_string_outline(f_hand, Vector2(900, by2 - 14), "Ready? Call the first wave (Space)", HORIZONTAL_ALIGNMENT_LEFT, -1, fs(26), 6, NIGHT)
		draw_string(f_hand, Vector2(900, by2 - 14), "Ready? Call the first wave (Space)", HORIZONTAL_ALIGNMENT_LEFT, -1, fs(26), GOLD)
		draw_colored_polygon(PackedVector2Array([Vector2(1100, by2), Vector2(1120, by2), Vector2(1110, by2 + 16)]), GOLD)
	# fx
	for s in sparks:
		draw_circle(s.pos, 2.5, Color(s.col, clamp(s.t * 1.5, 0.0, 1.0)))
	for h in hearts:
		_draw_heart(h.pos, 9.0, Color(1.0, 0.45, 0.6, clamp(h.t, 0.0, 1.0)))
	for fl in floats:
		var sz := fs(26) if fl.big else fs(18)
		var col: Color = fl.col
		col.a = clamp(fl.t, 0.0, 1.0)
		draw_string_outline(f_hand, fl.pos - Vector2(40, 0), fl.text, HORIZONTAL_ALIGNMENT_CENTER, 80 if not fl.big else 400, sz, 5, Color(NIGHT, col.a))
		draw_string(f_hand, fl.pos - Vector2(40, 0), fl.text, HORIZONTAL_ALIGNMENT_CENTER, 80 if not fl.big else 400, sz, col)
	for r in rings:
		var k: float = 1.0 - r.t / 0.6
		draw_arc(r.pos, 14.0 + 46.0 * k, 0, TAU, 40, Color(GOLD, 1.0 - k), 3.0)
	if not banner.is_empty():
		var ba: float = clamp(banner.t * 2.0, 0.0, 1.0)
		var bsz := fs(54)
		var by3 := 300.0
		draw_rect(Rect2(0, by3 - 58, 1280, 80), Color(0.05, 0.04, 0.11, 0.55 * ba))
		draw_string_outline(f_title, Vector2(0, by3), banner.text, HORIZONTAL_ALIGNMENT_CENTER, 1280, bsz, 8, Color(NIGHT, ba))
		draw_string(f_title, Vector2(0, by3), banner.text, HORIZONTAL_ALIGNMENT_CENTER, 1280, bsz, Color(GOLD, ba))
	if paused:
		draw_string_outline(f_title, Vector2(0, 340), "PAUSED", HORIZONTAL_ALIGNMENT_CENTER, 1280, fs(48), 8, NIGHT)
		draw_string(f_title, Vector2(0, 340), "PAUSED", HORIZONTAL_ALIGNMENT_CENTER, 1280, fs(48), GOLD)


func _draw_crew(id: String, p: Vector2, alpha: float) -> void:
	var c = game.crew[id]
	var fr := int(t * 4.0 + p.x * 0.01) % 4
	var col := Color(1, 1, 1, alpha)
	if c.drained:
		col = Color(0.65, 0.65, 0.9, alpha)
	if c.inactive > 0.0:
		col.a *= 0.6
	draw_circle(p + Vector2(0, 30), 18.0, Color(0, 0, 0, 0.25 * alpha))
	draw_texture_rect_region(tex[id], Rect2(p + Vector2(-36, -62), Vector2(72, 96)), Rect2(fr * 72, 0, 72, 96), col)
	if alpha >= 1.0:
		for i in range(c.lvl):
			_draw_star(p + Vector2(-10 + i * 12, 40), 5.0, GOLD)
		if id == "nero" and c.idle > 1.0:
			draw_string(f_hand, p + Vector2(18, -56 - sin(t * 2.0) * 4.0), "z" + ("z" if c.idle > 2.5 else ""), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(20), LILAC)
		if c.drained:
			draw_string(f_hand, p + Vector2(-30, -66), "so tired", HORIZONTAL_ALIGNMENT_LEFT, -1, fs(16), Color("#b8b8ff"))
		if c.inactive > 0.0:
			draw_string(f_hand, p + Vector2(-26, -66), "strolling", HORIZONTAL_ALIGNMENT_LEFT, -1, fs(16), VELLUM)


func _draw_bubble(tip: Vector2, text: String, a: float) -> void:
	var sz := fs(17)
	var w: float = min(300.0, f_hand.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x + 22.0)
	var r := Rect2(tip + Vector2(-w / 2, -40), Vector2(w, 32))
	r.position.x = clamp(r.position.x, 6.0, 1274.0 - w)
	r.position.y = max(r.position.y, 62.0)
	var bg := Color(VELLUM, 0.95 * a)
	draw_colored_polygon(PackedVector2Array([Vector2(tip.x - 7, r.end.y - 1), Vector2(tip.x + 7, r.end.y - 1), Vector2(tip.x, r.end.y + 9)]), bg)
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = Color(GOLD_DEEP, a)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	draw_style_box(sb, r)
	draw_string(f_hand, r.position + Vector2(11, 23), text, HORIZONTAL_ALIGNMENT_LEFT, w - 16, sz, Color(INK, a))


func _draw_creature(f: Dictionary) -> void:
	var tx: Texture2D = tex[f.kind]
	var h: float = D.FAUNA[f.kind].h
	var sz := Vector2(tx.get_width() * h / tx.get_height(), h)
	var dv: Vector2 = game.dir_at(f.d)
	var flip := dv.x > 0.3
	var hop := 0.0
	if not settings.get_value("reduce_motion"):
		hop = abs(sin(t * (9.0 if f.calm else 6.0) + f.uid)) * (7.0 if f.calm else 3.0)
	var base: Vector2 = f.pos + Vector2(0, 14)
	draw_circle(base, sz.x * 0.3, Color(0, 0, 0, 0.22))
	var ratio: float = f.shine / max(1.0, f.max)
	var col := Color(1, 1, 1).lerp(Color(1.45, 1.2, 0.45), ratio * 0.75)
	if f.hit_flash > 0.0:
		col = col.lerp(Color(2, 2, 2), 0.4)
	var rect := Rect2(base + Vector2(-sz.x / 2, -sz.y - hop), sz)
	if flip:
		draw_set_transform(Vector2(base.x * 2.0, 0), 0, Vector2(-1, 1))
		draw_texture_rect(tx, rect, false, col)
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	else:
		draw_texture_rect(tx, rect, false, col)
	if not f.calm:
		# gold glints while it still shines
		if ratio > 0.0 and not settings.get_value("reduce_motion"):
			var gi := int(t * 6.0 + f.uid) % 5
			if gi == 0:
				draw_circle(rect.position + Vector2(randf() * sz.x, randf() * sz.y), 2.0, GOLD)
		var bw: float = clamp(sz.x * 0.8, 36.0, 120.0)
		var bp: Vector2 = base + Vector2(-bw / 2, -sz.y - hop - 10)
		draw_rect(Rect2(bp, Vector2(bw, 6)), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(bp, Vector2(bw * ratio, 6)), GOLD)
		if f.boss:
			draw_string_outline(f_title, bp + Vector2(0, -6), "The Stamina Leech", HORIZONTAL_ALIGNMENT_LEFT, -1, fs(16), 5, NIGHT)
			draw_string(f_title, bp + Vector2(0, -6), "The Stamina Leech", HORIZONTAL_ALIGNMENT_LEFT, -1, fs(16), GOLD)
			draw_arc(f.pos, 200.0, 0, TAU, 72, Color(0.6, 0.5, 1.0, 0.25), 2.0)
	else:
		var hh := hat()
		if hh != "":
			_draw_hat(hh, rect.position + Vector2(sz.x * 0.5, 6), clamp(sz.y * 0.35, 14.0, 30.0))


func _draw_heart(p: Vector2, r: float, col: Color) -> void:
	draw_circle(p + Vector2(-r * 0.5, 0), r * 0.55, col)
	draw_circle(p + Vector2(r * 0.5, 0), r * 0.55, col)
	draw_colored_polygon(PackedVector2Array([p + Vector2(-r * 1.02, r * 0.15), p + Vector2(r * 1.02, r * 0.15), p + Vector2(0, r * 1.2)]), col)


func _draw_star(p: Vector2, r: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in range(10):
		var a := -PI / 2 + i * PI / 5
		var rr := r if i % 2 == 0 else r * 0.45
		pts.append(p + Vector2(cos(a), sin(a)) * rr)
	draw_colored_polygon(pts, col)


func _draw_hat(h: String, p: Vector2, s: float) -> void:
	# Code-drawn hats for guests who moved in. p = top centre of the head.
	match h:
		"party_cone":
			draw_colored_polygon(PackedVector2Array([p + Vector2(-s * 0.4, 0), p + Vector2(s * 0.4, 0), p + Vector2(0, -s)]), Color("#ff7aa8"))
			draw_circle(p + Vector2(0, -s), s * 0.12, GOLD)
		"paper_crown":
			draw_colored_polygon(PackedVector2Array([p + Vector2(-s * 0.5, 0), p + Vector2(s * 0.5, 0), p + Vector2(s * 0.5, -s * 0.5), p + Vector2(s * 0.25, -s * 0.25), p + Vector2(0, -s * 0.55), p + Vector2(-s * 0.25, -s * 0.25), p + Vector2(-s * 0.5, -s * 0.5)]), Color("#f4efe4"))
		"beanie":
			draw_circle(p + Vector2(0, -s * 0.1), s * 0.45, Color("#5fa8a0"))
			draw_rect(Rect2(p + Vector2(-s * 0.5, -s * 0.1), Vector2(s, s * 0.22)), Color("#3f7f78"))
			draw_circle(p + Vector2(0, -s * 0.6), s * 0.14, Color("#f4efe4"))
		"daisy_chain":
			for i in range(5):
				var q := p + Vector2(-s * 0.5 + i * s * 0.25, -s * 0.05)
				draw_circle(q, s * 0.13, Color.WHITE)
				draw_circle(q, s * 0.05, GOLD)
		"bow":
			draw_colored_polygon(PackedVector2Array([p, p + Vector2(-s * 0.5, -s * 0.3), p + Vector2(-s * 0.5, s * 0.2)]), ROSE)
			draw_colored_polygon(PackedVector2Array([p, p + Vector2(s * 0.5, -s * 0.3), p + Vector2(s * 0.5, s * 0.2)]), ROSE)
			draw_circle(p, s * 0.1, Color("#ff9ab0"))
		"sailor_cap":
			draw_circle(p + Vector2(0, -s * 0.1), s * 0.42, Color.WHITE)
			draw_rect(Rect2(p + Vector2(-s * 0.45, -s * 0.05), Vector2(s * 0.9, s * 0.18)), Color("#2b3a7a"))
		"tricorne":
			draw_colored_polygon(PackedVector2Array([p + Vector2(-s * 0.65, 0), p + Vector2(s * 0.65, 0), p + Vector2(s * 0.3, -s * 0.5), p + Vector2(-s * 0.3, -s * 0.5)]), Color("#1d1430"))
			draw_line(p + Vector2(-s * 0.6, -s * 0.02), p + Vector2(s * 0.6, -s * 0.02), GOLD, 2.0)
		"witch_hat":
			draw_colored_polygon(PackedVector2Array([p + Vector2(-s * 0.7, 0), p + Vector2(s * 0.7, 0), p + Vector2(s * 0.1, -s * 0.3), p + Vector2(s * 0.35, -s * 1.1), p + Vector2(-s * 0.25, -s * 0.3)]), Color("#2f4a44"))
			_draw_star(p + Vector2(0, -s * 0.3), s * 0.14, GOLD)
		"beret":
			draw_circle(p + Vector2(0, -s * 0.12), s * 0.5, Color("#d89a2b"))
			_draw_star(p + Vector2(s * 0.25, -s * 0.2), s * 0.13, Color("#fff2b0"))
		"lantern_halo":
			draw_arc(p + Vector2(0, -s * 0.5), s * 0.5, 0, TAU, 32, Color(1.0, 0.75, 0.85, 0.9), 3.0)
			_draw_heart(p + Vector2(0, -s * 0.55), s * 0.18, Color("#ff9ab0"))
		"goggles":
			draw_line(p + Vector2(-s * 0.6, 0), p + Vector2(s * 0.6, 0), Color("#5a3a1e"), 3.0)
			draw_circle(p + Vector2(-s * 0.25, -s * 0.05), s * 0.2, Color("#8a6a3a"))
			draw_circle(p + Vector2(s * 0.25, -s * 0.05), s * 0.2, Color("#8a6a3a"))
			draw_circle(p + Vector2(-s * 0.25, -s * 0.05), s * 0.12, Color("#9fd8ff"))
			draw_circle(p + Vector2(s * 0.25, -s * 0.05), s * 0.12, Color("#9fd8ff"))
		"tiny_contrary":
			draw_texture_rect(tex.ship, Rect2(p + Vector2(-s * 0.9, -s * 0.95), Vector2(s * 1.8, s * 0.94)), false)
