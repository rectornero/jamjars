extends Control
## Contrary Nonna: Let Her Win. Screens: title, the week, the table, result, Biscuit Tin, table setting,
## settings, how to play, credits. Everything is drawn in code in the riso look.

const R := preload("res://scripts/rules.gd")
const E := preload("res://scripts/evenings.gd")
const L := preload("res://scripts/lines.gd")
const A := preload("res://scripts/art.gd")
const K := preload("res://scripts/riso.gd")
const BN := preload("res://scripts/banners.gd")
const G := preload("res://addons/jj_kit/jj_gacha.gd")
const W := preload("res://addons/jj_kit/jj_lumens_stub.gd")
const S := preload("res://addons/jj_kit/jj_settings.gd")
const TableScene := preload("res://scripts/table.gd")
const SAVE_PATH := "user://contrary_nonna.json"
const VERSION := "0.5.4"

var font_title: Font = preload("res://assets/fonts/BagelFatOne-Regular.ttf")
var font_body: Font = preload("res://assets/fonts/AtkinsonHyperlegible-Regular.ttf")
var font_bold: Font = preload("res://assets/fonts/AtkinsonHyperlegible-Bold.ttf")
var font_hand: Font = preload("res://assets/fonts/Caveat.ttf")

var settings
var gacha
var save := {}
var screen := "title"
var t := 0.0
var _ui: Control
var _table
var _result := {}
var _result_ev := {}
var _result_line := ""
var _grain: ColorRect
var _sfx := {}
var _players: Array = []
var _theme: Theme
var _music: AudioStreamPlayer
var _result_t0 := 0
var _week_tab := 0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	settings = S.new()
	settings.path = "user://jj_settings.cfg"
	settings.load_settings()
	settings.changed.connect(_apply_settings)
	_load()
	gacha = G.new(int(save.get("seed", 77)))
	gacha.wallet = W.open("contrary-nonna")
	for b in BN.banners():
		gacha.add_banner(b)
	gacha.from_dict(save.get("gacha", {}))
	for k in ["card", "sweep", "hm", "gasp", "stamp", "tin", "click", "ooh"]:
		var p := "res://assets/sfx/%s.wav" % k
		if ResourceLoader.exists(p):
			_sfx[k] = load(p)
	for i in 4:
		var pl := AudioStreamPlayer.new()
		add_child(pl)
		_players.append(pl)
	_music = AudioStreamPlayer.new()
	add_child(_music)
	if ResourceLoader.exists("res://assets/music/kitchen_waltz.wav"):
		_music.stream = load("res://assets/music/kitchen_waltz.wav")
		_music.finished.connect(func(): _music.play())
	_theme = _make_theme()
	theme = _theme
	_ui = Control.new()
	_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ui)
	_grain = ColorRect.new()
	_grain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_grain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = "shader_type canvas_item;\nuniform float strength = 0.5;\nfloat h(vec2 p){return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);}\nvoid fragment(){ float n = h(floor(FRAGCOORD.xy / 2.0)); float m = h(floor(FRAGCOORD.xy / 3.0) + 7.0); COLOR = vec4(0.12, 0.18, 0.42, step(0.965, n) * 0.22 * strength + step(0.985, m) * 0.12 * strength); }"
	var mat := ShaderMaterial.new()
	mat.shader = sh
	_grain.material = mat
	add_child(_grain)
	_apply_settings()
	show_screen("title")


# --- Helpers used by the table ---------------------------------------------------

func fs(base: int) -> int:
	return settings.font_size(base)


func reduced() -> bool:
	return bool(settings.get_value("reduce_motion"))


func speed() -> float:
	return float(save.get("prefs", {}).get("speed", 1.0))


func pref(key: String, default = null):
	return save.get("prefs", {}).get(key, default)


func set_pref(key: String, v) -> void:
	if not save.has("prefs"):
		save["prefs"] = {}
	save.prefs[key] = v
	_save()


func equipped(kind: String) -> String:
	var id: String = save.get("equipped", {}).get(kind, BN.DEFAULTS[kind])
	if id != BN.DEFAULTS[kind] and not gacha.owns(id):
		return BN.DEFAULTS[kind]
	return id


func sfx(key: String) -> void:
	if not _sfx.has(key):
		return
	for pl in _players:
		if not pl.playing:
			pl.stream = _sfx[key]
			pl.volume_db = linear_to_db(maxf(0.001, float(settings.get_value("master_volume"))))
			pl.play()
			return


func _apply_settings() -> void:
	if _music and _music.stream:
		var mv := float(settings.get_value("master_volume")) * float(settings.get_value("music_volume")) * 0.6
		_music.volume_db = linear_to_db(maxf(0.0001, mv))
		if mv <= 0.001:
			_music.stop()
		elif not _music.playing:
			_music.play()
	if _grain:
		_grain.visible = not bool(settings.get_value("high_contrast"))
	if _theme:
		_theme.default_font_size = fs(20)
	if settings.get("values") != null and _ui != null and screen in ["settings"]:
		show_screen("settings")


# --- Save --------------------------------------------------------------------------

func _load() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if d is Dictionary:
			save = d
	if not save.has("seed"):
		save["seed"] = int(Time.get_unix_time_from_system()) % 100000
	for k in ["week", "equipped", "prefs", "stats"]:
		if not save.has(k):
			save[k] = {}
	if not save.prefs.has("hints"):
		save.prefs["hints"] = true
	settings.values["hints"] = save.prefs.hints


func _save() -> void:
	if gacha != null:
		save["gacha"] = gacha.to_dict()
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(save))


# --- Theme -------------------------------------------------------------------------

func _box(bg: Color, border: Color, shadow: Color, bw := 3) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(10)
	sb.shadow_color = shadow
	sb.shadow_size = 1
	sb.shadow_offset = Vector2(5, 5)
	sb.shadow_size = 1
	sb.content_margin_left = 18; sb.content_margin_right = 18
	sb.content_margin_top = 8; sb.content_margin_bottom = 8
	return sb


func _make_theme() -> Theme:
	var th := Theme.new()
	th.default_font = font_body
	th.default_font_size = fs(20)
	th.set_stylebox("normal", "Button", _box(K.PAPER, K.BLUE, Color(K.PINK, 0.9)))
	th.set_stylebox("hover", "Button", _box(Color("#ffe3f2"), K.BLUE, Color(K.PINK, 1.0)))
	th.set_stylebox("pressed", "Button", _box(K.PINK, K.BLUE, Color(K.BLUE, 0.9)))
	th.set_stylebox("focus", "Button", _box(Color(0, 0, 0, 0), K.PINK, Color(0, 0, 0, 0), 3))
	th.set_stylebox("disabled", "Button", _box(K.PAPER_DARK, Color(K.BLUE, 0.4), Color(0, 0, 0, 0)))
	th.set_color("font_color", "Button", K.INK)
	th.set_color("font_hover_color", "Button", K.INK)
	th.set_color("font_pressed_color", "Button", K.PAPER)
	th.set_color("font_disabled_color", "Button", Color(K.INK, 0.4))
	th.set_font("font", "Button", font_title)
	th.set_color("font_color", "Label", K.INK)
	var panel := _box(K.PAPER, K.BLUE, Color(K.PINK, 0.8))
	panel.content_margin_left = 24; panel.content_margin_right = 24; panel.content_margin_top = 18; panel.content_margin_bottom = 18
	th.set_stylebox("panel", "PanelContainer", panel)
	return th


func _btn(parent: Node, text: String, cb: Callable, size := 22, min_w := 260) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", fs(size))
	b.custom_minimum_size = Vector2(min_w, 0)
	b.pressed.connect(func(): sfx("click"); cb.call())
	parent.add_child(b)
	return b


func _lbl(parent: Node, text: String, size := 20, font: Font = null, col := K.INK, wrap := true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", fs(size))
	if font:
		l.add_theme_font_override("font", font)
	l.add_theme_color_override("font_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l


# --- Screens -----------------------------------------------------------------------

func show_screen(name: String, arg = null) -> void:
	screen = name
	for c in _ui.get_children():
		c.queue_free()
	_table = null
	match name:
		"title": _title()
		"week": _week()
		"table": _start_table(arg)
		"ghost": _start_table(arg, true)
		"result": _result_screen()
		"tin": _tin()
		"setting": _setting()
		"settings": _settings_screen()
		"howto": _howto()
		"credits": _credits()
	queue_redraw()


func _process(delta: float) -> void:
	if not reduced():
		t += delta
	if screen in ["title", "result"]:
		queue_redraw()


func _draw() -> void:
	if screen == "table" or screen == "ghost" or screen == "tin":
		return
	A.tablecloth(self, Rect2(Vector2.ZERO, size), equipped("cloth"))
	match screen:
		"title":
			A.nonna(self, Vector2(930, 430), 1.35, 0.15 + 0.15 * sin(t * 0.7), "smile", true, t)
			if _perfect_week():
				_sash(Vector2(930, 430), 1.35)
			K.headline(self, font_title, Vector2(60, 150), "Contrary Nonna", fs(92), K.BLUE, K.PINK)
			K.headline(self, font_title, Vector2(66, 214), "Let Her Win", fs(48), K.PINK, K.BLUE)
			A.teacup(self, Vector2(1150, 640), equipped("cup"), t, not reduced())
			for i in 3:
				var r := Rect2(Vector2(560 + i * 70, 520 + i * 6), Vector2(100, 150))
				draw_set_transform(r.get_center(), -0.25 + i * 0.22, Vector2.ONE)
				A.card_face(self, font_bold, Rect2(-r.size * 0.5, r.size), [0, 12, 29][i], -1)
				draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
		"result":
			_draw_result()


func _overlay_panel(rect: Rect2) -> PanelContainer:
	var p := PanelContainer.new()
	p.position = rect.position
	p.size = rect.size
	p.custom_minimum_size = rect.size
	_ui.add_child(p)
	return p


func _title() -> void:
	var v := VBoxContainer.new()
	v.position = Vector2(70, 260)
	v.add_theme_constant_override("separation", 12)
	_ui.add_child(v)
	_lbl(v, "Card night at Nonna's. She has to win. Lose by a little, and don't get caught.", 20, font_bold).custom_minimum_size.x = 460
	_btn(v, "Play the week", func(): show_screen("week"), 26)
	_btn(v, "Nonna's Biscuit Tin", func(): show_screen("tin"))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	_btn(h, "Table setting", func(): show_screen("setting"), 18, 170)
	_btn(h, "How to play", func(): show_screen("howto"), 18, 150)
	var h2 := HBoxContainer.new()
	h2.add_theme_constant_override("separation", 10)
	v.add_child(h2)
	_btn(h2, "Settings", func(): show_screen("settings"), 18, 120)
	_btn(h2, "Watch a ghost evening", func(): show_screen("ghost", E.EVENINGS[1]), 18, 200)
	_btn(h2, "Credits", func(): show_screen("credits"), 18, 100)
	_lbl(v, "Biscuits: %d   ·   A Jam Jar by Artache   ·   v%s" % [gacha.balance("biscuits"), VERSION], 16, font_body, Color(K.INK, 0.8))


func _week() -> void:
	K.PAPER  # keep the preload warm
	var top := Label.new()
	_ui.add_child(top)
	top.position = Vector2(60, 30)
	var wk: Array = E.WEEKS[_week_tab]
	top.text = "A week at Nonna's" if _week_tab == 0 else "Week two: the family hears"
	top.add_theme_font_override("font", font_title)
	top.add_theme_font_size_override("font_size", fs(48))
	top.add_theme_color_override("font_color", K.BLUE)
	var perfect_count := 0
	for e0 in wk:
		if save.week.get(e0.id, "") == "perfect":
			perfect_count += 1
	var sub_txt := "Every evening is open. Pick one. Your best result is stamped on its card.  Perfect evenings: %d of 7." % perfect_count
	if _week_tab == 1:
		sub_txt = "Word got around. Relatives drop by, the lights go out, and Pia has a bet on.  Perfect evenings: %d of 7." % perfect_count
	if perfect_count == 7 and _week_tab == 1:
		sub_txt = "A PERFECT SECOND WEEK. The family now calls you 'the diplomat'. Nobody knows why. Nonna doesn't ask."
	elif perfect_count == 7:
		sub_txt = "A PERFECT WEEK. She's telling the whole street, and the street is telling the next street."
	var sub := _lbl(_ui, sub_txt, 18, font_bold, K.PINK if perfect_count == 7 else K.INK)
	sub.position = Vector2(64, 100)
	sub.size = Vector2(1150, 30)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.position = Vector2(60, 140)
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 16)
	_ui.add_child(grid)
	for ev in wk:
		var p := PanelContainer.new()
		p.custom_minimum_size = Vector2(277, 236)
		grid.add_child(p)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 4)
		p.add_child(v)
		_lbl(v, ev.day, 28, font_title, K.BLUE, false)
		_lbl(v, ev.name, 17, font_bold, K.PINK)
		var tw := _lbl(v, ev.twist, 15, font_body)
		tw.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var best: String = save.week.get(ev.id, "")
		_lbl(v, ("Best: " + _stamp_word(best)) if best != "" else "Not played yet", 15, font_bold, K.PINK if best == "perfect" else K.INK)
		var e2: Dictionary = ev
		_btn(v, "Sit down", func(): show_screen("table", e2), 18, 200)
	var back := VBoxContainer.new()
	grid.add_child(back)
	back.add_theme_constant_override("separation", 10)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	back.add_child(tabs)
	var b1 := _btn(tabs, ("> " if _week_tab == 0 else "") + "Week one", func(): _week_tab = 0; show_screen("week"), 16, 96)
	var b2 := _btn(tabs, ("> " if _week_tab == 1 else "") + "Week two", func(): _week_tab = 1; show_screen("week"), 16, 96)
	b1.disabled = _week_tab == 0
	b2.disabled = _week_tab == 1
	_btn(back, "Back", func(): show_screen("title"), 20, 200)
	_btn(back, "Biscuit Tin", func(): show_screen("tin"), 20, 200)
	_lbl(back, "Biscuits: %d" % gacha.balance("biscuits"), 18, font_bold)
	# a note stuck on the fridge, in her handwriting
	var played := int(save.stats.get("evenings", 0))
	var caught := int(save.stats.get("caught", 0))
	var note := "Tesoro,\ncards on Monday?\n- N."
	if perfect_count == 7:
		note = "To my champion\n(me). Same time\nnext week. - N."
	elif caught >= 3:
		note = "Caught you %d times.\nI keep count.\n- N." % caught
	elif perfect_count >= 4:
		note = "Pia says I'm on\na streak. Pia is\nright. - N."
	elif played >= 1:
		note = "Evenings: %d.\nBring biscuits.\n- N." % played
	var paper := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = K.YELLOW
	sb.border_color = K.BLUE
	sb.set_border_width_all(2)
	sb.shadow_color = Color(K.PINK, 0.8)
	sb.shadow_offset = Vector2(5, 5)
	sb.shadow_size = 1
	sb.content_margin_left = 14
	sb.content_margin_right = 10
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	paper.add_theme_stylebox_override("panel", sb)
	paper.rotation = -0.04
	paper.custom_minimum_size = Vector2(200, 0)
	back.add_child(paper)
	_lbl(paper, note, 21, font_hand, K.INK, false)


func _perfect_week() -> bool:
	for e0 in E.EVENINGS:
		if save.week.get(e0.id, "") != "perfect":
			return false
	return true


func _sash(c: Vector2, s: float) -> void:
	# after a perfect week she wears a sash she made herself
	var a := c + Vector2(-78, 52) * s
	var b := c + Vector2(96, 132) * s
	var n := (b - a).normalized().orthogonal() * 16.0 * s
	var band := PackedVector2Array([a - n, b - n, b + n, a + n])
	K.two_ink(self, band, K.YELLOW, K.PINK)
	K.outline(self, band, K.BLUE, 2.0)
	draw_set_transform((a + b) * 0.5, (b - a).angle(), Vector2.ONE)
	draw_string(font_bold, Vector2(-110, 7) * s / 1.35, "UNDEFEATED", HORIZONTAL_ALIGNMENT_CENTER, 220 * s / 1.35, fs(17), K.BLUE)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _stamp_word(id: String) -> String:
	return {"perfect": "Perfect evening", "lovely": "Lovely evening", "easy": "Too easy", "draw": "A draw", "won": "You won", "caught": "Caught"}.get(id, id)


func _start_table(ev, ghost := false) -> void:
	if ev == null:
		ev = E.EVENINGS[0]
	_table = TableScene.new()
	_table.main = self
	_ui.add_child(_table)
	var seed_value := int(save.get("seed", 1)) * 31 + int(save.stats.get("evenings", 0)) * 7919 + (999 if ghost else 0)
	_table.start(ev, seed_value, ghost)
	_table.finished.connect(func(v): _on_finished(v, ev, ghost))
	_table.menu.connect(func(): show_screen("title" if ghost else "week"))
	var b := Button.new()
	b.text = "Leave the table"
	b.add_theme_font_size_override("font_size", fs(16))
	b.position = Vector2(1010, 640)
	b.pressed.connect(func(): show_screen("title" if ghost else "week"))
	_ui.add_child(b)
	var sp := Button.new()
	sp.text = "Speed: %s" % {0.5: "fast", 1.0: "normal", 1.6: "slow"}.get(speed(), "normal")
	sp.add_theme_font_size_override("font_size", fs(14))
	sp.position = Vector2(1010, 584)
	sp.pressed.connect(func():
		var nxt: float = {1.0: 0.5, 0.5: 1.6, 1.6: 1.0}.get(speed(), 1.0)
		set_pref("speed", nxt)
		sp.text = "Speed: %s" % {0.5: "fast", 1.0: "normal", 1.6: "slow"}.get(nxt, "normal"))
	_ui.add_child(sp)


func _on_finished(v: Dictionary, ev: Dictionary, ghost: bool) -> void:
	_result = v.duplicate()
	_result_ev = ev
	_result["her"] = _table.g.score[R.NONNA]
	_result["mine"] = _table.g.score[R.ME]
	_result["peak"] = int(_table.g.peak)
	_result["ghost"] = ghost
	var loud := {}
	for h in _table.g.history:
		if float(h.rise) > float(loud.get("rise", 0.0)):
			loud = h
	if not loud.is_empty() and float(loud.rise) >= 3.0:
		var on_what := ("on her " + R.card_name(loud.lead)) if loud.leader == R.NONNA else "as your lead"
		_result["loudest"] = "Loudest moment: trick %d, your %s %s (eyebrow +%d)." % [int(loud.trick) + 1, R.card_name(loud.my_card), on_what, int(round(float(loud.rise)))]
	else:
		_result["loudest"] = "She never raised an eyebrow."
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	_result_line = L.pick(L.RESULT[v.id], rng)
	var special: Dictionary = L.RESULT_EVENING.get(String(_result_ev.get("id", "")), {})
	if special.has(v.id):
		_result_line = special[v.id]
	if not ghost:
		gacha.add_resource("biscuits", v.biscuits)
		save.stats["evenings"] = int(save.stats.get("evenings", 0)) + 1
		save.stats[v.id] = int(save.stats.get(v.id, 0)) + 1
		var order := ["caught", "won", "easy", "draw", "lovely", "perfect"]
		var prev: String = save.week.get(ev.id, "")
		if prev == "" or order.find(v.id) > order.find(prev):
			save.week[ev.id] = v.id
		_save()
	_result_t0 = Time.get_ticks_msec()
	show_screen("result")
	if not reduced():
		await get_tree().create_timer(0.22).timeout
	sfx("stamp")


func _result_screen() -> void:
	var v := VBoxContainer.new()
	v.position = Vector2(700, 500)
	v.add_theme_constant_override("separation", 10)
	_ui.add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	var ev := _result_ev
	_btn(h, "Again", func(): show_screen("table", ev), 20, 140)
	_btn(h, "The week", func(): show_screen("week"), 20, 160)
	_btn(h, "Biscuit Tin", func(): show_screen("tin"), 20, 180)
	_btn(v, "Copy the result card", func(): DisplayServer.clipboard_set(_result_card()), 16, 300)


func _result_card() -> String:
	return "Contrary Nonna: Let Her Win\n%s, %s: %s\nNonna %d, me %d. Her eyebrow peaked at %d%%.\n\"%s\"" % [_result_ev.get("day", ""), _result_ev.get("name", ""), _result.get("stamp", ""), _result.get("her", 0), _result.get("mine", 0), _result.get("peak", 0), _result_line]


func _draw_result() -> void:
	var mood: String = {"perfect": "proud", "lovely": "smile", "easy": "flat", "draw": "smile", "won": "flat", "caught": "shock"}.get(_result.get("id", ""), "smile")
	var brow: float = 1.0 if _result.get("id", "") == "caught" else (0.5 if _result.get("id", "") in ["easy", "won"] else 0.0)
	A.nonna(self, Vector2(260, 420), 1.2, brow, mood, _result_ev.get("id", "") != "mon", t)
	var br := Rect2(470, 60, 560, 150)
	var inner := A.bubble(self, br, Vector2(380, 230))
	draw_multiline_string(font_hand, inner.position + Vector2(0, fs(28)), _result_line, HORIZONTAL_ALIGNMENT_LEFT, inner.size.x, fs(28), 4, K.INK)
	# the stamp
	var c := Vector2(860, 300)
	var age := (Time.get_ticks_msec() - _result_t0) / 1000.0
	var slam := 1.0 if reduced() else lerpf(2.2, 1.0, clampf(age / 0.22, 0.0, 1.0))
	var jolt := Vector2.ZERO
	if not reduced() and age > 0.22 and age < 0.42:
		jolt = Vector2(sin(age * 90.0), cos(age * 70.0)) * 4.0 * (0.42 - age) / 0.2
	draw_set_transform(c + jolt, -0.12, Vector2(slam, slam))
	var col: Color = K.PINK if _result.get("id", "") in ["perfect", "lovely", "draw"] else K.BLUE
	var sr := Rect2(-260, -60, 520, 110)
	draw_rect(sr, Color(col, 0.12))
	draw_rect(sr, col, false, 6.0)
	draw_rect(sr.grow(-10), col, false, 2.0)
	draw_string(font_title, Vector2(-260, 18), _result.get("stamp", ""), HORIZONTAL_ALIGNMENT_CENTER, 520, fs(52), col)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	if _result.get("id", "") in ["perfect", "lovely"] and not reduced() and age < 4.0:
		var rng := RandomNumberGenerator.new()
		rng.seed = 77
		var n := 40 if _result.get("id", "") == "perfect" else 18
		for i in n:
			var x0 := rng.randf_range(0, size.x)
			var sp := rng.randf_range(160, 320)
			var yy := -40.0 + (age - rng.randf_range(0.2, 1.2)) * sp
			if yy < -30.0 or yy > size.y + 30.0:
				continue
			var bp := Vector2(x0 + sin(age * 3.0 + i) * 20.0, yy)
			draw_circle(bp + Vector2(2, 2), 11, Color(K.PINK, 0.8))
			draw_circle(bp, 11, Color("#e9b872"))
			for k2 in 4:
				draw_circle(bp + Vector2(cos(k2 * 1.6 + i), sin(k2 * 1.6 + i)) * 5.0, 1.6, Color("#8a5a2b"))
	var y := 400.0
	var x := 560.0
	var back := Rect2(540, 368, 700, 112)
	K.halftone_rect(self, Rect2(back.position + Vector2(6, 6), back.size), Color(K.BLUE, 0.6), 0.8, 6)
	draw_rect(back, K.PAPER)
	draw_rect(back, K.BLUE, false, 2.5)
	draw_string(font_bold, Vector2(x, y), "Nonna %d, you %d.  Her eyebrow peaked at %d%%." % [_result.get("her", 0), _result.get("mine", 0), _result.get("peak", 0)], HORIZONTAL_ALIGNMENT_LEFT, 680, fs(20), K.INK)
	y += 34
	if _result.get("ghost", false):
		draw_string(font_body, Vector2(x, y), "A ghost evening: no biscuits for watching.", HORIZONTAL_ALIGNMENT_LEFT, 680, fs(18), K.INK)
	else:
		var shown_b := int(_result.get("biscuits", 0))
		if not reduced():
			shown_b = int(round(lerpf(0.0, float(shown_b), clampf((age - 0.4) / 0.8, 0.0, 1.0))))
		draw_string(font_body, Vector2(x, y), "+%d Biscuits: %s." % [shown_b, _result.get("why", "")], HORIZONTAL_ALIGNMENT_LEFT, 680, fs(18), K.INK)
	y += 30
	draw_string(font_bold, Vector2(x, y), _result.get("loudest", ""), HORIZONTAL_ALIGNMENT_LEFT, 670, mini(fs(15), 18), K.PINK)


func _tin() -> void:
	var names := {"biscuits": "Biscuits", "lumens": "Lumens"}
	var th = load("res://addons/jj_kit/jj_gacha_theme.gd").from_folder("res://assets/ui", {
		"banner": "biscuit_banner",
		"sign": Rect2(0.2, 0.08, 0.6, 0.16),
		"fonts": {"title": font_title, "body": font_body, "accent": font_bold},
		"colors": {"ink": K.INK, "bone": K.PAPER, "velvet": Color("#2a2350"), "blood": K.PINK, "spectre": K.PAPER, "gold": K.YELLOW,
			"rarity": {"common": Color("#9fb8e8"), "rare": K.PINK, "epic": K.PURPLE, "legend": K.YELLOW}},
		"lines": {"rummage": ["Let me look... buttons, buttons, a receipt from 1988...", "No biscuits in the biscuit tin. Never were. Look, this is better."], "legend": "Your grandfather's deck. Be careful with it. ...Fine, be normal with it."},
		"sounds": {"common": _sfx.get("card"), "rare": _sfx.get("tin"), "epic": _sfx.get("tin"), "legend": _sfx.get("stamp"), "toss": _sfx.get("sweep")},
	})
	var panel = load("res://addons/jj_kit/jj_gacha_panel.gd").new()
	panel.setup(gacha, settings, {}, names, th)
	_ui.add_child(panel)
	panel.closed.connect(func(): _save(); show_screen("title"))
	if not gacha.changed.is_connected(_save):
		gacha.changed.connect(_save)
	# this jar calls the collection "The Cupboard", not the Fence
	await get_tree().process_frame
	for n in panel.find_children("*", "Label", true, false):
		if n.text == "The Fence":
			n.text = "The Cupboard"


func _setting() -> void:
	var p := _overlay_panel(Rect2(60, 40, 1160, 640))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	_lbl(v, "Table setting", 40, font_title, K.BLUE)
	_lbl(v, "Lay the table with anything from the Biscuit Tin. Looks only: nothing here changes the cards.", 18, font_body)
	for kind in ["back", "cloth", "cup"]:
		_lbl(v, {"back": "Card backs", "cloth": "Tablecloths", "cup": "Cups"}[kind], 22, font_title, K.PINK)
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 8)
		flow.add_theme_constant_override("v_separation", 8)
		v.add_child(flow)
		var ids := [BN.DEFAULTS[kind]]
		for it in BN.ITEMS:
			if it.kind == kind:
				ids.append(it.id)
		for id in ids:
			var owned: bool = id == BN.DEFAULTS[kind] or gacha.owns(id)
			var nm: String = "Plain" if id == BN.DEFAULTS[kind] else gacha.item(id).get("name", id)
			var b := Button.new()
			b.text = ("✓ " if equipped(kind) == id else "") + (nm if owned else "? " + nm)
			b.disabled = not owned
			b.add_theme_font_size_override("font_size", fs(15))
			var k2: String = kind
			var id2: String = id
			b.pressed.connect(func():
				save.equipped[k2] = id2
				_save()
				show_screen("setting"))
			flow.add_child(b)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	_btn(h, "Back", func(): show_screen("title"), 20, 160)
	_btn(h, "Biscuit Tin", func(): show_screen("tin"), 20, 200)


func _settings_screen() -> void:
	var p := _overlay_panel(Rect2(240, 60, 800, 600))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	_lbl(v, "Settings", 40, font_title, K.BLUE)
	var ts: float = settings.get_value("text_scale")
	_btn(v, "Text size: %d%%" % int(ts * 100), func():
		settings.set_value("text_scale", {1.0: 1.25, 1.25: 1.5, 1.5: 1.0}.get(ts, 1.0))
		_theme.default_font_size = fs(20)
		show_screen("settings"), 20, 420)
	_btn(v, "Reduce motion: %s" % ("on" if reduced() else "off"), func():
		settings.set_value("reduce_motion", not reduced()); show_screen("settings"), 20, 420)
	_btn(v, "High contrast (no paper grain): %s" % ("on" if settings.get_value("high_contrast") else "off"), func():
		settings.set_value("high_contrast", not settings.get_value("high_contrast")); show_screen("settings"), 20, 420)
	_btn(v, "Card hints: %s" % ("on" if pref("hints", true) else "off"), func():
		set_pref("hints", not pref("hints", true)); settings.values["hints"] = pref("hints", true); show_screen("settings"), 20, 420)
	var vol: float = settings.get_value("master_volume")
	_btn(v, "Volume: %d%%" % int(round(vol * 100)), func():
		var nv: float = 0.0 if vol >= 0.99 else minf(1.0, snappedf(vol + 0.2, 0.2))
		settings.set_value("master_volume", nv); show_screen("settings"), 20, 420)
	var mvol: float = settings.get_value("music_volume")
	_btn(v, "Music (Nonna's kitchen waltz): %d%%" % int(round(mvol * 100)), func():
		var nv: float = 0.0 if mvol >= 0.99 else minf(1.0, snappedf(mvol + 0.2, 0.2))
		settings.set_value("music_volume", nv); show_screen("settings"), 20, 420)
	_lbl(v, "Odds are always printed in the Biscuit Tin. That one isn't a setting.", 16, font_body)
	_lbl(v, "Keys: 1, 2, 3 preview and play your cards (press twice with hints on).", 16, font_body)
	_btn(v, "Back", func(): show_screen("title"), 20, 160)


func _howto() -> void:
	var p := _overlay_panel(Rect2(140, 40, 1000, 640))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	_lbl(v, "How to lose to Nonna", 40, font_title, K.BLUE)
	var txt := "The cards (Briscola, the Italian classic). 40 cards in four suits: Cups, Coins, Swords, Batons. You each hold 3 cards. The card under the deck sets the trump suit (marked with a yellow star).\n\nA trick: one of you leads, the other answers with any card. The higher card of the led suit wins, but any trump beats any other suit. If the answer is a different suit and not trump, the leader wins. The winner takes both cards, draws first and leads next.\n\nPoints: Ace 11, Three 10, King 4, Knight 3, Jack 2, the rest 0. Order: Ace, Three, King, Knight, Jack, 7, 6, 5, 4, 2. 120 points in the deck.\n\nYour job: Nonna must win (61 or more), but only just: 61 to 68 is a Perfect evening. Watch her eyebrow. Handing her an Ace or a Three on a trick you could have won is loud. Passing up a trick with a plain card is quiet. Winning a trick yourself calms her down. If the eyebrow fills up, she asks if you're letting her win, and the evening is over.\n\nBiscuits come from each finished evening (more for a graceful loss). They buy card backs, tablecloths and cups in the Biscuit Tin. Looks only."
	var l := _lbl(v, txt, 18, font_body)
	l.custom_minimum_size.x = 940
	_btn(v, "Back", func(): show_screen("title"), 20, 160)


func _credits() -> void:
	var p := _overlay_panel(Rect2(240, 60, 800, 600))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	_lbl(v, "Credits", 40, font_title, K.BLUE)
	_lbl(v, "Contrary Nonna: Let Her Win. A Jam Jar by Artache. With AI. For People.\nDesign, code and art: Claude for Nero (Artache), December 2026. All art is drawn in code.\nBriscola is a traditional public-domain card game.\n\nGodot Engine 4.5.1 (MIT licence).\nFonts (SIL Open Font License 1.1): Bagel Fat One by Kim Jung-Hwa and Lee Ho-Seok; Atkinson Hyperlegible by the Braille Institute; Caveat by Impallari Type.\nSounds and the kitchen waltz: made in code (original melody).\n\nNo timers, no daily rewards, no money on chance. The Biscuit Tin prints its odds and every item can be taken directly.", 17, font_body)
	_btn(v, "Back", func(): show_screen("title"), 20, 160)
