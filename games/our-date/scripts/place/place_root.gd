extends Control
## "Evenings with the crew": the Our Place friendship layer inside Our Date.
## Our Date instances this full-rect and frees it when `exit` fires.
const Buses := preload("res://scripts/audio_buses.gd")
const LetterBox := preload("res://scripts/ui/letter_box.gd")
const PenButton := preload("res://scripts/ui/pen_button.gd")
const W_INK := Color("#3a2840")
const W_ROSE := Color("#c25478")

signal exit
## Contrary Quest: Our Place. Screens are built in code: title, the ship (rooms and crew),
## talks, Our Place decor, bonds journal, evening card, settings, credits and the Little Contract.

const Data := preload("res://scripts/place/data.gd")
const State := preload("res://scripts/place/state.gd")
const Banners := preload("res://scripts/place/banners.gd")
const G := preload("res://addons/jj_kit/jj_gacha.gd")
const W := preload("res://addons/jj_kit/jj_lumens_stub.gd")
const S := preload("res://addons/jj_kit/jj_settings.gd")
const GachaPanel := preload("res://addons/jj_kit/jj_gacha_panel.gd")
const GachaTheme := preload("res://addons/jj_kit/jj_gacha_theme.gd")

const NIGHT := Color("#120c2e")
const CREAM := Color("#fbf4e4")
const CREAM2 := Color("#f3e6c8")
const INK := Color("#2a2140")
const INK_SOFT := Color("#655a78")
const GOLD := Color("#e2a72e")
const GOLD_DEEP := Color("#a97814")
const CORAL := Color("#ee6f6a")
const LILAC := Color("#9c7fd6")

var st
var settings
var gacha
var f_title: Font
var f_body: Font
var f_hand: Font

var room := "ourplace"
var layer_room: Control
var layer_ui: Control
var layer_over: Control
var music: AudioStreamPlayer
var sfx: AudioStreamPlayer
var voice: AudioStreamPlayer
var _voice_timer: Timer
var _voice_pitch := 1.0
## Each crew member's voice blip pitch while their words type out (code-made tone, no recordings).
const VOICE := {"nero": 0.9, "laura": 1.12, "charlotte": 1.32, "aria": 1.2, "zephir": 0.82, "lucene": 1.26, "mara": 0.76, "matilda": 0.97}

# talk runner
var _steps: Array = []
var _talk_id := ""
var _talk_box: Control
var _talk_sprite: TextureRect
var _talk_text: RichTextLabel
var _talk_name: Label
var _talk_face: TextureRect
var _talk_choices: VBoxContainer
var _talk_hint: Label
var _waiting_click := false
var _talk_gain := 0
var _talk_kind := ""
var _typing: Tween

var _tex_cache := {}
var shot_mode := false
## One game (Nero 10 Dec 18:52/18:58): the dating game opens this as the afternoon on the ship. Set both before
## add_child: host_save = the dating save (the crew state lives in host_save["crew"]), day = the dating day.
var host_save = null
var day := 0
var afternoon := false
## One Keepsake Capsule: the dating game's gacha. When set, the afternoon pays Postcards into it (1 barley = 1 Postcard)
## and the crew's Little Contract stays hidden (kept in code for the guys' version and the old crew door).
var host_gacha = null


func _ready() -> void:
	f_title = _weight("res://assets/place/fonts/Oxanium.ttf", 700)
	f_body = _weight("res://assets/place/fonts/Nunito.ttf", 600)
	f_hand = _weight("res://assets/place/fonts/Caveat.ttf", 700)
	Buses.ensure()
	settings = S.new()
	settings.path = "user://our_date_settings.cfg"   # one settings file for both modes (1.0 review)
	settings.load_settings()
	st = State.new()
	if host_save != null:
		afternoon = true
		st.attach(host_save)
		st.start_afternoon(day)
		room = "ourplace" if st.people_in("ourplace").size() > 0 else "galley"
	else:
		st.load_save()
	_make_gacha()
	if afternoon and host_gacha != null:
		_move_barley()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer_room = _full(Control.new()); add_child(layer_room)
	layer_ui = _full(Control.new()); add_child(layer_ui)
	layer_over = _full(Control.new()); add_child(layer_over)
	layer_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	music = AudioStreamPlayer.new(); add_child(music); music.bus = Buses.bus("Music")
	sfx = AudioStreamPlayer.new(); add_child(sfx); sfx.bus = Buses.bus("Sound")
	voice = AudioStreamPlayer.new(); add_child(voice); voice.bus = Buses.bus("Voices")
	voice.stream = _make_blip()
	_voice_timer = Timer.new(); _voice_timer.wait_time = 0.075; add_child(_voice_timer)
	_voice_timer.timeout.connect(_voice_tick)
	_apply_volume()
	settings.changed.connect(_apply_volume)
	if not shot_mode:
		_play_music("res://assets/place/audio/music_home.ogg")
	if afternoon:
		st.intro_seen = true
		show_ship()
	else:
		show_title()


func _leave() -> void:
	_save()
	if music:
		music.stop()
	exit.emit()


func _weight(path: String, w: int) -> Font:
	var fv := FontVariation.new()
	fv.base_font = load(path)
	fv.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): w}
	return fv


func _make_gacha() -> void:
	gacha = G.new(hash(st.player_name) + 1)
	gacha.wallet = W.open("cq-our-place")
	for b in Banners.banners():
		gacha.add_banner(b)
	gacha.from_dict(st.gacha_state)


func _save() -> void:
	st.gacha_state = gacha.to_dict()
	st.save()


## One capsule: barley saved up in the old crew game moves into Postcards once, one for one. Keepsakes already won stay.
func _move_barley() -> void:
	if bool(host_save.get("barley_moved", false)):
		return
	var b: int = gacha.balance("barley")
	if b > 0 and gacha._pay("barley", b):
		host_gacha.add_resource("postcards", b)
	host_save["barley_moved"] = b
	_save()


## What the afternoon pays, in the capsule's own currency.
func _earn(b: int) -> void:
	if host_gacha != null:
		host_gacha.add_resource("postcards", b)
	else:
		gacha.add_resource("barley", b)


func _apply_volume() -> void:
	Buses.apply(settings)   # master, music, sound and voices live on the buses now
	music.volume_db = linear_to_db(0.8)
	sfx.volume_db = 0.0
	voice.volume_db = linear_to_db(0.22)


## A soft 40 ms "talk" blip: a sine with its octave, shaped so it never clicks.
func _make_blip() -> AudioStreamWAV:
	var rate := 22050
	var n := int(rate * 0.04)
	var data := PackedByteArray(); data.resize(n * 2)
	for i in n:
		var t := float(i) / rate
		var env := sin(PI * float(i) / n)
		var v := (sin(TAU * 440.0 * t) * 0.7 + sin(TAU * 880.0 * t) * 0.3) * env * 0.6
		data.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS; w.mix_rate = rate; w.stereo = false; w.data = data
	return w


func _voice_tick() -> void:
	if _talk_text == null or not is_instance_valid(_talk_text) or _talk_text.visible_ratio >= 1.0:
		_voice_timer.stop()
		return
	voice.pitch_scale = _voice_pitch * randf_range(0.94, 1.06)
	voice.play()


var _music_path := ""

func _play_music(path: String) -> void:
	if path == _music_path and music.playing:
		return
	_music_path = path
	var s = load(path)
	if s is AudioStreamOggVorbis:
		s.loop = true
	music.stream = s
	music.play()


func _click() -> void:
	if shot_mode:
		return
	sfx.stream = load("res://assets/place/audio/ui_click.wav")
	sfx.play()


# --- Builders -------------------------------------------------------------------------

func _full(c: Control) -> Control:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c


func _fs(base: int) -> int:
	return settings.font_size(base)


func _tex(path: String, pixel := false) -> Texture2D:
	var key := path + ("#px" if pixel else "")
	if _tex_cache.has(key):
		return _tex_cache[key]
	var t: Texture2D = load(path)
	_tex_cache[key] = t
	return t


func _label(t: String, size := 18, font: Font = null, col := INK) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font if font else f_body)
	l.add_theme_font_size_override("font_size", _fs(size))
	l.add_theme_color_override("font_color", col)
	return l


func _box(bg: Color, border := Color(0, 0, 0, 0), radius := 14, pad := 14) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	if settings.get_value("high_contrast"):
		sb.bg_color = Color(bg.r, bg.g, bg.b, 1.0)
	sb.set_corner_radius_all(radius)
	sb.border_color = border
	if border.a > 0:
		sb.set_border_width_all(2)
	sb.content_margin_left = pad; sb.content_margin_right = pad
	sb.content_margin_top = pad * 0.7; sb.content_margin_bottom = pad * 0.7
	return sb


func _panel(bg := Color(CREAM, 0.94), border := GOLD) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _box(bg, border))
	return p


func _button(t: String, cb: Callable, kind := "", size := 18) -> Button:
	var b := Button.new()
	b.text = t
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_override("font", f_title)
	b.add_theme_font_size_override("font_size", _fs(size))
	var base := CREAM
	var fg := INK
	var edge := GOLD_DEEP
	if kind == "primary":
		base = GOLD; fg = NIGHT; edge = GOLD_DEEP
	elif kind == "ghost":
		base = Color(NIGHT, 0.72); fg = CREAM; edge = Color(CREAM, 0.6)
	elif kind == "choice":
		base = Color("#fffdf7"); fg = INK; edge = Color(LILAC, 0.8)
		if afternoon:
			edge = Color(W_ROSE, 0.55); fg = W_INK
			b.add_theme_font_override("font", _w_body)
	var n := _box(base, edge, 999 if kind != "choice" else 12, 18)
	var h := _box(base.lightened(0.12), GOLD, 999 if kind != "choice" else 12, 18)
	var p := _box(base.darkened(0.1), GOLD_DEEP, 999 if kind != "choice" else 12, 18)
	var d := _box(Color(base, 0.45), Color(edge, 0.4), 999 if kind != "choice" else 12, 18)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("focus", h)
	b.add_theme_stylebox_override("disabled", d)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_color_override("font_focus_color", fg)
	b.add_theme_color_override("font_disabled_color", Color(fg, 0.5))
	if kind == "choice":
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.pressed.connect(func(): _click(); cb.call())
	return b


func _clear(n: Node) -> void:
	for c in n.get_children():
		c.queue_free()


## Slow drifting motes (lamp dust indoors, sea sparkle on shore leave). Off with Reduce motion.
func _motes() -> void:
	if shot_mode or settings.get_value("reduce_motion"):
		return
	var outdoors: bool = room in ["beach", "gardens"]
	var dot := Image.create(6, 6, false, Image.FORMAT_RGBA8)
	for y in 6:
		for x in 6:
			var d := Vector2(x - 2.5, y - 2.5).length() / 3.0
			dot.set_pixel(x, y, Color(1, 1, 1, clampf(1.0 - d, 0.0, 1.0)))
	var p := CPUParticles2D.new()
	p.texture = ImageTexture.create_from_image(dot)
	p.amount = 44
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(660, 380)
	p.position = Vector2(640, 360)
	p.direction = Vector2(0.3, -1)
	p.spread = 40
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 4; p.initial_velocity_max = 12
	p.scale_amount_min = 1.0; p.scale_amount_max = 2.2
	var ramp := Gradient.new()
	var tint := Color("#bfe6ff") if outdoors else Color("#ffd98a")
	ramp.set_color(0, Color(tint, 0.0)); ramp.set_color(1, Color(tint, 0.0)); ramp.add_point(0.5, Color(tint, 0.8))
	p.color_ramp = ramp
	layer_room.add_child(p)


func _bg(path: String, dim := 0.0) -> void:
	_clear(layer_room)
	var t := TextureRect.new()
	t.texture = _tex(path)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_full(t)
	layer_room.add_child(t)
	if dim > 0:
		var c := ColorRect.new()
		c.color = Color(NIGHT, dim)
		layer_room.add_child(_full(c))


func _lantern_row(id: String, px := 14, on_light := false) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 3)
	var lit: int = st.lanterns(id)
	for i in Data.LANTERNS:
		var l := Label.new()
		l.text = "◆" if i < lit else "◇"
		l.add_theme_font_size_override("font_size", _fs(px))
		if on_light:
			l.add_theme_color_override("font_color", GOLD_DEEP if i < lit else INK_SOFT)
		else:
			l.add_theme_color_override("font_color", GOLD if i < lit else Color(CREAM, 0.7))
			l.add_theme_color_override("font_outline_color", NIGHT)
			l.add_theme_constant_override("outline_size", 4)
		h.add_child(l)
	return h


# --- Title --------------------------------------------------------------------------

func show_title() -> void:
	_clear(layer_ui); _clear(layer_over)
	_bg(Data.ROOMS.beach.tex, 0.35)
	# a soft night shade on the left so the words read over the busy beach
	var g := Gradient.new()
	g.set_color(0, Color(NIGHT, 0.82)); g.set_color(1, Color(NIGHT, 0.0))
	var gt := GradientTexture2D.new(); gt.gradient = g; gt.width = 256; gt.height = 4
	gt.fill_from = Vector2(0.35, 0); gt.fill_to = Vector2(1, 0)
	var shade := TextureRect.new(); shade.texture = gt
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.position = Vector2.ZERO; shade.size = Vector2(820, 720)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer_ui.add_child(shade)
	var v := VBoxContainer.new()
	v.position = Vector2(80, 64)
	v.custom_minimum_size = Vector2(620, 0)
	v.add_theme_constant_override("separation", 8)
	layer_ui.add_child(v)
	var small := _label("CONTRARY QUEST", 26, f_title, GOLD)
	small.add_theme_color_override("font_outline_color", NIGHT)
	small.add_theme_constant_override("outline_size", 6)
	v.add_child(small)
	var big := _label("Our Place", 80, f_title, CREAM)
	big.add_theme_color_override("font_outline_color", NIGHT)
	big.add_theme_constant_override("outline_size", 10)
	v.add_child(big)
	var sub := _label("Evenings with the crew", 30, f_hand, GOLD)
	sub.add_theme_color_override("font_outline_color", NIGHT)
	sub.add_theme_constant_override("outline_size", 6)
	v.add_child(sub)
	var tag := _label("Sit with the crew of the Contrary as friends. Talk about their lives, and yours.", 21, f_body, CREAM2)
	tag.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tag.add_theme_color_override("font_outline_color", NIGHT)
	tag.add_theme_constant_override("outline_size", 6)
	v.add_child(tag)
	var gap := Control.new(); gap.custom_minimum_size.y = 6; v.add_child(gap)
	var has_save: bool = st.intro_seen
	var bw := VBoxContainer.new()
	bw.add_theme_constant_override("separation", 8)
	bw.custom_minimum_size.x = 340
	bw.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v.add_child(bw)
	if has_save:
		bw.add_child(_button("Continue  ·  Evening %d" % st.evening, func(): show_ship(), "primary", 22))
		bw.add_child(_button("Start over", func(): _confirm_restart(), "ghost"))
	else:
		bw.add_child(_button("Come aboard", func(): show_name(), "primary", 22))
	bw.add_child(_button("The Little Contract", func(): show_gacha(func(): show_title()), "ghost"))
	bw.add_child(_button("Settings", func(): show_settings(func(): show_title()), "ghost"))
	bw.add_child(_button("Credits and licences", func(): show_credits(), "ghost"))
	bw.add_child(_button("Back to the title", func(): _leave(), "ghost"))
	# crew lineup on the right
	var x := 700.0
	for id in ["aria", "nero", "charlotte"]:
		var t := TextureRect.new()
		t.texture = _tex("res://assets/place/crew/%s_happy.png" % id)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		t.size = Vector2(220, 520)
		t.position = Vector2(x, 190)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer_ui.add_child(t)
		x += 175
	var foot := _label("A Jam Jar from Artache · Starchasers characters, JJ-only stories", 14, f_body, Color(CREAM, 0.8))
	foot.position = Vector2(80, 692)
	layer_ui.add_child(foot)


func _confirm_restart() -> void:
	_clear(layer_over)
	var dim := ColorRect.new(); dim.color = Color(NIGHT, 0.7)
	layer_over.add_child(_full(dim))
	var p := _panel()
	p.position = Vector2(380, 250); p.custom_minimum_size = Vector2(520, 0)
	layer_over.add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); p.add_child(v)
	var l := _label("Start over? Bonds, answers and keepsakes reset. Your Little Contract decor stays.", 19)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(l)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); v.add_child(h)
	h.add_child(_button("Keep my evenings", func(): _clear(layer_over)))
	h.add_child(_button("Start over", func():
		var g = st.gacha_state
		st.wipe()
		st = State.new()
		st.gacha_state = gacha.to_dict()
		_clear(layer_over)
		show_name(), "primary"))


func show_name() -> void:
	_clear(layer_ui); _clear(layer_over)
	_bg(Data.ROOMS.gardens.tex, 0.45)
	var p := _panel()
	p.position = Vector2(340, 170); p.custom_minimum_size = Vector2(600, 0)
	layer_ui.add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); p.add_child(v)
	for line in Data.INTRO:
		var l := _label(line, 20)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
	v.add_child(_label("What should the crew call you?", 18, f_title, INK_SOFT))
	var e := LineEdit.new()
	e.text = "" if st.player_name == "Passenger" else st.player_name
	e.placeholder_text = "Passenger"
	e.max_length = 18
	e.add_theme_font_override("font", f_body)
	e.add_theme_font_size_override("font_size", _fs(22))
	v.add_child(e)
	var go := func():
		var n := e.text.strip_edges()
		st.player_name = n if n != "" else "Passenger"
		st.intro_seen = true
		_save()
		show_ship()
	e.text_submitted.connect(func(_t): go.call())
	v.add_child(_button("Step into Our Place", go, "primary", 20))
	e.grab_focus.call_deferred()


# --- The ship -------------------------------------------------------------------------

func show_ship() -> void:
	_clear(layer_ui); _clear(layer_over)
	_talk_box = null
	if not shot_mode:
		_play_music("res://assets/place/audio/%s.ogg" % Data.ROOM_MUSIC.get(room, "music_home"))
	_bg(Data.ROOMS[room].tex)
	_motes()
	if room == "ourplace":
		_draw_decor()
	_draw_crew_in_room()
	_draw_cat()
	_draw_hud()
	if not st.guide_seen:
		st.guide_seen = true
		_save()
		var lines := []
		for g in Data.GUIDE:
			lines.append(["sline", g[0], g[1], g[2]])
		play_scene(lines, func(): show_ship())
	elif st.duo_key(room) != "" and st.sits_left > 0:
		var k: String = st.duo_key(room)
		var ids: PackedStringArray = k.split("+")
		var db := _button("Sit with %s and %s" % [Data.CREW[ids[0]].name, Data.CREW[ids[1]].name], func():
			st.sit_duo(k)
			_save()
			var lines := []
			for g in Data.DUOS[k]:
				lines.append(["sline", g[0], g[1], g[2]])
			play_scene(lines, func(): show_ship(), Array(ids)), "primary", 18)
		db.tooltip_text = "Uses one seat. They'll both still be here to sit with alone."
		if afternoon:   # the same choice, as pink pen on a slip of paper
			var dp := _paper(20, 8)
			dp.add_child(_pen("heart", "sit with %s and %s" % [Data.CREW[ids[0]].name, Data.CREW[ids[1]].name], db.pressed.emit, 26))
			dp.tooltip_text = "Uses one visit. They'll both still be here to visit alone."
			layer_ui.add_child(dp)
			dp.position = Vector2(640 - dp.get_combined_minimum_size().x / 2.0, 628)
			db.visible = false
			layer_ui.add_child(db)
		else:
			layer_ui.add_child(db)
			db.position = Vector2(640 - db.get_combined_minimum_size().x / 2.0, 640)
	if room == "ourplace" and st.all_finales() and st.guide_seen:
		var gb := _button("Gather everyone in Our Place" if not st.gathered else "Gather everyone for a toast", func():
			var lines := []
			if not st.gathered:
				for g in Data.GATHERING:
					lines.append(["sline", g[0], g[1], g[2]])
			else:
				# gathering again: the toast, one cup each for something you told the crew
				for cid in Data.CREW_ORDER:
					var e: String = st.toast_echo(cid)
					var t: String = Data.TOAST[cid]
					lines.append(["sline", cid, "happy", t % ([e, e] if t.count("%s") == 2 else [e])])
				for g in Data.TOAST_END:
					lines.append(["sline", g[0], g[1], g[2]])
			play_scene(lines, func():
				st.gathered = true
				_save()
				show_ship(), true), "primary", 20)
		gb.position = Vector2(520, 585)
		layer_ui.add_child(gb)


## The afternoon in the dating game's warm style: letter paper and pink pen instead of the navy-and-gold bars.
var _w_title: Font = preload("res://assets/fonts/Cinzel.ttf")
var _w_hand: Font = preload("res://assets/fonts/Caveat.ttf")
var _w_body: Font = preload("res://assets/fonts/Nunito.ttf")


func _paper(mx := 22, my := 14) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := LetterBox.paper_style("res://assets/ui/letter_paper.png", 60, 40)
	if sb == null:
		p.add_theme_stylebox_override("panel", _box(Color("#fbf3e4"), Color("#e0789a", 0.6), 8, 14))
		return p
	sb.content_margin_left = mx; sb.content_margin_right = mx
	sb.content_margin_top = my; sb.content_margin_bottom = my
	p.add_theme_stylebox_override("panel", sb)
	return p


func _wl(t: String, size: int, font: Font, col := W_INK) -> Label:
	var l := _label(t, size, font, col)
	return l


func _pen(icon: String, word: String, cb: Callable, size := 24) -> Control:
	var pb: Control = PenButton.new()
	pb.setup(icon, word, _w_hand, _fs(size))
	pb.pressed.connect(func(): _click(); cb.call())
	return pb


func _draw_hud_warm() -> void:
	# the day, on a slip of letter paper, top left
	var head := _paper(24, 10)
	head.position = Vector2(16, 12)
	layer_ui.add_child(head)
	var hv := VBoxContainer.new(); hv.add_theme_constant_override("separation", -4); head.add_child(hv)
	hv.add_child(_wl("Day %d · afternoon on the Contrary" % st.evening, 22, _w_title))
	var hearts := ""
	for i in st.sits_max:
		hearts += "♥ " if i < st.sits_left else "♡ "
	var left_txt := ("two visits before the evening" if st.sits_left == st.sits_max else ("one more visit" if st.sits_left == 1 else "the visits are done"))
	hv.add_child(_wl("%s   %s" % [left_txt, hearts.strip_edges()], 24, _w_hand, W_ROSE))
	# pink-pen options, top right
	var opts := _paper(18, 8)
	layer_ui.add_child(opts)
	var oh := HBoxContainer.new(); oh.add_theme_constant_override("separation", 14); opts.add_child(oh)
	oh.add_child(_pen("heart", "bonds", func(): show_bonds()))
	if host_gacha == null:
		oh.add_child(_pen("log", "Little Contract · %d barley" % gacha.balance("barley"), func(): show_gacha(func(): show_ship())))
	opts.position = Vector2(1264 - opts.get_combined_minimum_size().x, 12)
	# the rooms: paper tags down the left, the one you're in marked in pen
	var rl := VBoxContainer.new()
	rl.position = Vector2(16, 104)
	rl.add_theme_constant_override("separation", 6)
	layer_ui.add_child(rl)
	for r in Data.ROOM_ORDER:
		var people: Array = st.people_in(r)
		var names := []
		for id in people:
			names.append(Data.CREW[id].name)
		var tag := _paper(16, 6)
		tag.custom_minimum_size = Vector2(236, 0)
		tag.mouse_filter = Control.MOUSE_FILTER_STOP
		tag.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		if r != room:
			tag.modulate = Color(1, 1, 1, 0.86)
		var tv := VBoxContainer.new(); tv.add_theme_constant_override("separation", -6); tag.add_child(tv)
		tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var nm := _wl(("♥  " if r == room else "") + Data.ROOMS[r].name, 16, _w_title, W_ROSE if r == room else W_INK)
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tv.add_child(nm)
		var who := _wl(", ".join(names) if not names.is_empty() else "nobody this afternoon", 21, _w_hand, Color(W_INK, 0.8 if not names.is_empty() else 0.45))
		who.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tv.add_child(who)
		tag.gui_input.connect(func(e: InputEvent):
			if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventScreenTouch and e.pressed):
				_click(); room = r; show_ship())
		rl.add_child(tag)
	# where you are
	var cap := _paper(20, 10)
	cap.position = Vector2(272, 104)
	cap.custom_minimum_size = Vector2(0, 0)
	layer_ui.add_child(cap)
	var cv := VBoxContainer.new(); cv.add_theme_constant_override("separation", -2); cap.add_child(cv)
	cv.add_child(_wl(Data.ROOMS[room].name, 22, _w_title))
	var bl := _wl(Data.ROOMS[room].blurb, 24, _w_hand, Color(W_INK, 0.85))
	cv.add_child(bl)
	# on to the evening, bottom right
	var go := _paper(20, 10)
	layer_ui.add_child(go)
	var word := "straight to the evening" if st.sits_left > 0 else "on to the evening"
	go.add_child(_pen("skip", word, func(): _end_afternoon(), 28))
	go.position = Vector2(1264 - go.get_combined_minimum_size().x, 720 - 16 - go.get_combined_minimum_size().y)
	if st.people_in(room).is_empty():
		var hint := _paper(24, 12)
		hint.add_child(_wl("Nobody's here this afternoon. Try another room.", 26, _w_hand))
		layer_ui.add_child(hint)
		hint.position = Vector2(640 - hint.get_combined_minimum_size().x / 2.0 + 120, 330)


func _draw_hud() -> void:
	if afternoon:
		_draw_hud_warm()
		return
	# top bar
	var bar := PanelContainer.new()
	bar.add_theme_stylebox_override("panel", _box(Color(NIGHT, 0.82), Color(GOLD, 0.5), 0, 12))
	bar.position = Vector2(0, 0); bar.size = Vector2(1280, 54)
	bar.custom_minimum_size = Vector2(1280, 54)
	layer_ui.add_child(bar)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 22); bar.add_child(h)
	h.add_child(_label(("Day %d · afternoon on the Contrary" if afternoon else "Evening %d") % st.evening, 22, f_title, GOLD))
	var sits := ""
	for i in st.sits_max:
		sits += ("♥ " if afternoon else "● ") if i < st.sits_left else ("♡ " if afternoon else "○ ")
	h.add_child(_label(("Visits left  " if afternoon else "Seats left tonight  ") + sits.strip_edges(), 18, f_body, CREAM))
	h.add_child(_label("Barley %d" % gacha.balance("barley"), 18, f_body, CREAM))
	var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(sp)
	h.add_child(_button("Bonds", func(): show_bonds(), "ghost", 16))
	h.add_child(_button("Little Contract", func(): show_gacha(func(): show_ship()), "ghost", 16))
	if not afternoon:   # one game: settings and the title live in the dating game
		h.add_child(_button("Settings", func(): show_settings(func(): show_ship()), "ghost", 16))
		h.add_child(_button("Title", func(): _save(); show_title(), "ghost", 16))

	# room list on the left
	var rl := VBoxContainer.new()
	rl.position = Vector2(14, 70)
	rl.add_theme_constant_override("separation", 8)
	layer_ui.add_child(rl)
	for r in Data.ROOM_ORDER:
		var people: Array = st.people_in(r)
		var names := []
		for id in people:
			names.append(Data.CREW[id].name)
		var t: String = Data.ROOMS[r].name
		if not names.is_empty():
			t += "\n" + ", ".join(names)
		var b := _button(t, func(): room = r; show_ship(), "primary" if r == room else "ghost", 15)
		b.custom_minimum_size = Vector2(230, 0)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		rl.add_child(b)

	# room caption
	var cap := _panel(Color(NIGHT, 0.7), Color(GOLD, 0.4))
	cap.position = Vector2(270, 70)
	layer_ui.add_child(cap)
	var cv := VBoxContainer.new(); cap.add_child(cv)
	cv.add_child(_label(Data.ROOMS[room].name, 24, f_title, GOLD))
	cv.add_child(_label(Data.ROOMS[room].blurb, 16, f_body, CREAM))
	if room == "ourplace":
		cv.add_child(_label("Decor from the Little Contract and keepsakes from the crew go here.", 14, f_body, CREAM2))

	# end the evening
	var end_txt := "Turn in for the night" if st.sits_left > 0 else "Turn in (the night is full)"
	if afternoon:
		end_txt = "Straight to the evening" if st.sits_left > 0 else "On to the evening"
	var eb := _button(end_txt, func():
		if afternoon:
			_end_afternoon()
		else:
			show_evening_end(), "primary" if st.sits_left == 0 else "ghost", 18)
	eb.position = Vector2(1010, 650)
	layer_ui.add_child(eb)

	if st.people_in(room).is_empty():
		var hint := _label("Nobody's here this evening. Try another room.", 20, f_body, CREAM)
		hint.add_theme_color_override("font_outline_color", NIGHT)
		hint.add_theme_constant_override("outline_size", 6)
		hint.position = Vector2(520, 360)
		layer_ui.add_child(hint)


func _draw_crew_in_room() -> void:
	var people: Array = st.people_in(room)
	var n := people.size()
	var xs := {1: [700.0], 2: [560.0, 860.0], 3: [470.0, 720.0, 970.0]}
	for i in n:
		var id: String = people[i]
		var x: float = xs.get(n, [700.0])[i] if n <= 3 else 400.0 + i * 180.0
		var holder := Control.new()
		holder.position = Vector2(x - 110, 170)
		holder.size = Vector2(220, 560)
		layer_room.add_child(holder)
		var t := TextureRect.new()
		t.texture = _tex("res://assets/place/crew/%s_neutral.png" % id)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.size = Vector2(220, 500)
		t.position = Vector2(0, 40)
		holder.add_child(t)
		var sat: bool = st.sat_with.has(id)
		var can: bool = not sat and st.sits_left > 0
		var tag := _paper(16, 8) if afternoon else _panel(Color(NIGHT, 0.82), Color(Data.CREW[id].color))
		tag.position = Vector2(10, 0)
		holder.add_child(tag)
		var tv := VBoxContainer.new(); tv.add_theme_constant_override("separation", 0); tag.add_child(tv)
		tv.add_child(_label(Data.CREW[id].name, 20, _w_title if afternoon else f_title, Color(Data.CREW[id].color).darkened(0.4) if afternoon else CREAM))
		tv.add_child(_lantern_row(id))
		var kind: String = st.next_kind(id)
		var hint := ""
		if sat:
			hint = "Already sat together tonight"
		elif st.sits_left <= 0:
			hint = "The night is full"
		elif kind == "story":
			hint = "Has something to tell you"
		elif kind == "finale":
			hint = "Wants to bring you something"
		else:
			hint = "Up for a chat"
		if afternoon:
			hint = hint.replace("tonight", "today").replace("The night is full", "No visits left today")
			tv.add_child(_label(hint, 20, _w_hand, W_ROSE))
		else:
			tv.add_child(_label(hint, 13, f_body, Color(CREAM2, 0.9)))
		if not can:
			t.modulate = Color(0.7, 0.7, 0.75)
		var btn := Button.new()
		btn.flat = true
		btn.size = holder.size
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if can else Control.CURSOR_ARROW
		btn.disabled = not can
		btn.tooltip_text = "Sit with %s" % Data.CREW[id].name if can else hint
		btn.pressed.connect(func(): _click(); start_talk(id))
		btn.mouse_entered.connect(func():
			if can and not settings.get_value("reduce_motion"):
				var tw := create_tween(); tw.tween_property(t, "position:y", 30.0, 0.12))
		btn.mouse_exited.connect(func():
			if not settings.get_value("reduce_motion"):
				var tw := create_tween(); tw.tween_property(t, "position:y", 40.0, 0.12))
		holder.add_child(btn)


func _draw_cat() -> void:
	# The guide cat, drawn in code (a small black cat; Starchasers' guide, our own drawing).
	var cat := Control.new()
	cat.position = Vector2(1180, 560)
	cat.size = Vector2(70, 70)
	cat.draw.connect(func():
		var c := Color("#16121f")
		cat.draw_circle(Vector2(35, 44), 20, c)               # body
		cat.draw_circle(Vector2(35, 22), 13, c)               # head
		cat.draw_colored_polygon(PackedVector2Array([Vector2(24, 16), Vector2(26, 2), Vector2(32, 12)]), c)
		cat.draw_colored_polygon(PackedVector2Array([Vector2(46, 16), Vector2(44, 2), Vector2(38, 12)]), c)
		cat.draw_line(Vector2(54, 54), Vector2(64, 34), c, 5.0, true)  # tail
		cat.draw_circle(Vector2(30, 22), 2.4, GOLD)
		cat.draw_circle(Vector2(40, 22), 2.4, GOLD))
	layer_ui.add_child(cat)
	var b := Button.new(); b.flat = true; b.size = cat.size; b.tooltip_text = "The cat"
	b.pressed.connect(func():
		_click()
		_toast(Data.CAT_TIPS[(st.evening + randi()) % Data.CAT_TIPS.size()], 5.0))
	cat.add_child(b)


func _decor_slots() -> Dictionary:
	return {
		"wall_big": [Vector2(1137, 222), Vector2(345, 300)],
		"wall": [Vector2(1068, 340), Vector2(1206, 340), Vector2(1068, 452), Vector2(1206, 452), Vector2(868, 146), Vector2(976, 146)],
		"floor": [Vector2(330, 560), Vector2(1180, 610), Vector2(420, 640), Vector2(1060, 640), Vector2(150, 610), Vector2(250, 640), Vector2(520, 660), Vector2(900, 660), Vector2(1230, 700), Vector2(160, 700)],
		"table": [Vector2(600, 470), Vector2(680, 470), Vector2(760, 470), Vector2(840, 470), Vector2(920, 470), Vector2(560, 520)],
	}


func _draw_decor() -> void:
	var slots := _decor_slots()
	var used := {"wall": 0, "wall_big": 0, "floor": 0, "table": 0}
	var any_table := false
	for b in gacha.banner_order:
		for it in gacha.banners[b].pool:
			if not gacha.owns(it.id):
				continue
			var slot: String = it.get("slot", "floor")
			if slot == "wall" and it.rarity == "legend":
				slot = "wall_big"
			if used[slot] >= slots[slot].size():
				continue
			var pos: Vector2 = slots[slot][used[slot]]
			used[slot] += 1
			if slot == "table":
				any_table = true
			_place_item(it, pos, slot)
	# keepsakes from the crew sit on their own shelf
	if not st.keepsakes.is_empty():
		var shelf := ColorRect.new()
		shelf.color = Color("#5a3b2a")
		shelf.position = Vector2(300, 452); shelf.size = Vector2(110 * st.keepsakes.size() + 20, 12)
		layer_room.add_child(shelf)
		var x := 310.0
		for k in st.keepsakes:
			for id in Data.CREW_ORDER:
				if Data.CREW[id].keepsake.id == k:
					var t := TextureRect.new()
					t.texture = _tex(Data.CREW[id].keepsake.tex)
					t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					t.position = Vector2(x, 358); t.size = Vector2(100, 100)
					t.tooltip_text = Data.CREW[id].keepsake.name
					layer_room.add_child(t)
					x += 110
	if any_table:
		var tb := ColorRect.new()
		tb.color = Color("#6b4632")
		tb.position = Vector2(540, 500); tb.size = Vector2(440, 16)
		layer_room.add_child(tb)
		layer_room.move_child(tb, 1)


func _place_item(it: Dictionary, pos: Vector2, slot: String) -> void:
	var t := TextureRect.new()
	t.texture = _tex(it.tex)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var sz: Vector2
	if it.get("px", false):
		t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sz = t.texture.get_size() * 3.0
	elif slot == "wall_big":
		sz = Vector2(176, 99)
	elif slot == "wall":
		sz = Vector2(128, 88) if String(it.tex).ends_with(".jpg") else Vector2(92, 92)
		if it.id == "pressed_flower" and st.gathered:
			sz = Vector2(124, 124)
	else:
		sz = Vector2(70, 70)
	t.size = sz
	t.position = pos - Vector2(sz.x / 2, sz.y)
	t.tooltip_text = it.name
	if slot.begins_with("wall") and String(it.tex).ends_with(".jpg"):
		var frame := ColorRect.new()
		frame.color = Color("#3b2618") if it.rarity != "legend" else GOLD_DEEP
		frame.position = t.position - Vector2(6, 6); frame.size = sz + Vector2(12, 12)
		layer_room.add_child(frame)
	if it.id == "pressed_flower" and st.gathered:
		_group_photo(t.position + sz * Vector2(0.31, 0.30), sz * Vector2(0.39, 0.47))
		t.tooltip_text = "The frame: everyone in Our Place"
	layer_room.add_child(t)


## After the gathering, the empty frame finally holds a picture: the whole crew, small.
func _group_photo(pos: Vector2, size: Vector2) -> void:
	var box := Control.new(); box.clip_contents = true
	box.position = pos; box.size = size; box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer_room.add_child(box)
	var bg := ColorRect.new(); bg.color = Color("#f6e7c8"); bg.size = size
	box.add_child(bg)
	var cols := 4
	var cell := Vector2(size.x / cols, size.y / 2.0)
	var big := Vector2.ONE * minf(cell.x * 1.3, cell.y)
	for i in Data.CREW_ORDER.size():
		var f := TextureRect.new()
		f.texture = _tex("res://assets/place/faces/%s.png" % Data.CREW_ORDER[i])
		f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		f.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var c := Vector2((i % cols + 0.5) * cell.x, (i / cols + 0.5) * cell.y)
		f.position = c - big / 2.0
		f.size = big
		f.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(f)


# --- Talks --------------------------------------------------------------------------

func start_talk(id: String) -> void:
	_talk_id = id
	_talk_gain = 0
	st.sit(id)
	var kind: String = st.next_kind(id)
	_talk_kind = kind
	_steps = []
	var c: Dictionary = Data.CREW[id]
	var hello: String = c.hello[(st.evening + st.talks_done[id]) % c.hello.size()]
	_steps.append(["line", "neutral", hello])
	var memory: String = st.recall_line(id) if st.talks_done[id] % 2 == 1 else ""
	if memory == "":
		memory = st.gossip_line(id)
	if memory == "":
		memory = st.recall_line(id)
	if memory != "":
		_steps.append(["line", "happy", memory])
	var qid := ""
	if kind == "story":
		var talk: Dictionary = Data.TALKS[id][st.talks_done[id]]
		_steps.append(["title", talk.title])
		for l in talk.lines:
			_steps.append(["line", l[0], l[1]])
		_steps.append(["listen", talk.listen])
		qid = talk.ask
		if st.answers.has(qid) and st.answers[qid].to == id:
			qid = st.pick_question(id)
		_steps.append(["question", qid])
		_steps.append(["end_story"])
	elif kind == "finale":
		_steps.append(["title", "Our Place"])
		for l in Data.FINALE[id]:
			_steps.append(["line", l[0], l[1]])
		_steps.append(["keepsake"])
		_steps.append(["end_finale"])
	else:
		var ch: Array = st.next_chatter(id)
		if not ch.is_empty():
			_steps.append(["line", ch[0], ch[1]])
		_steps.append(["ask_them"])
		qid = st.pick_question(id)
		_steps.append(["question", qid])
		_steps.append(["end_small"])
	_build_talk_ui(id)
	_next_step()


## A short scene with several speakers (Laura's guide, the gathering). Uses the talk box.
func play_scene(lines: Array, done: Callable, everyone: Variant = false) -> void:
	_steps = lines.duplicate()
	_steps.append(["done", done])
	_talk_id = lines[0][1]
	_build_talk_ui(_talk_id)
	var skip_btn := layer_ui.get_child(layer_ui.get_child_count() - 1)
	if skip_btn is Button:
		skip_btn.text = "Skip"
		for c in skip_btn.pressed.get_connections():
			skip_btn.pressed.disconnect(c.callable)
		skip_btn.pressed.connect(func(): _steps = []; _waiting_click = false; done.call())
	_duo_sprites = {}
	if everyone is Array:
		_talk_sprite.visible = false
		for i in everyone.size():
			var t := TextureRect.new()
			t.texture = _tex("res://assets/place/crew/%s_happy.png" % everyone[i])
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			t.size = Vector2(320, 520)
			t.position = Vector2(250 + i * 460, 30)
			_duo_sprites[everyone[i]] = t
			t.mouse_filter = Control.MOUSE_FILTER_IGNORE
			layer_ui.add_child(t)
			layer_ui.move_child(t, 0)
	elif everyone:
		_talk_sprite.visible = false
		var ids: Array = Data.CREW_ORDER
		for i in ids.size():
			var t := TextureRect.new()
			t.texture = _tex("res://assets/place/crew/%s_happy.png" % ids[i])
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			t.size = Vector2(170, 420)
			t.position = Vector2(40 + i * 150, 90 + (i % 2) * 20)
			t.mouse_filter = Control.MOUSE_FILTER_IGNORE
			layer_ui.add_child(t)
			layer_ui.move_child(t, 0)
	_next_step()


var _duo_sprites := {}

func _speaker(id: String) -> void:
	_talk_id = id
	_refresh_lamps(id)
	for k in _duo_sprites:
		if is_instance_valid(_duo_sprites[k]):
			_duo_sprites[k].modulate = Color.WHITE if k == id else Color(0.72, 0.7, 0.8)
	_talk_face.texture = _tex("res://assets/place/faces/%s.png" % id)
	_talk_name.add_theme_color_override("font_color", Color(Data.CREW[id].color).darkened(0.25))
	_talk_name.text = Data.CREW[id].name


func _build_talk_ui(id: String) -> void:
	_clear(layer_ui); _clear(layer_over)
	_bg(Data.ROOMS[room].tex, 0.25)
	_talk_sprite = TextureRect.new()
	_talk_sprite.texture = _tex("res://assets/place/crew/%s_neutral.png" % id)
	_talk_sprite.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_talk_sprite.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_talk_sprite.position = Vector2(470, 30); _talk_sprite.size = Vector2(340, 560)
	_talk_sprite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_talk_sprite.pivot_offset = Vector2(170, 560)
	layer_ui.add_child(_talk_sprite)
	if not settings.get_value("reduce_motion") and not shot_mode:
		var br := create_tween().set_loops()
		br.bind_node(_talk_sprite)
		br.tween_property(_talk_sprite, "scale", Vector2(1.0, 1.012), 1.6).set_trans(Tween.TRANS_SINE)
		br.tween_property(_talk_sprite, "scale", Vector2(1.0, 1.0), 1.6).set_trans(Tween.TRANS_SINE)
	var box := PanelContainer.new()
	box.add_theme_stylebox_override("panel", _box(Color(CREAM, 0.97), GOLD, 18, 22))
	box.position = Vector2(120, 470); box.size = Vector2(1040, 230)
	box.custom_minimum_size = Vector2(1040, 230)
	if afternoon:   # the dating game's letter paper, full width, like a date's text box
		var ps := LetterBox.paper_style("res://assets/ui/letter_paper.png", 60, 40)
		if ps:
			ps.content_margin_left = 34; ps.content_margin_right = 34
			ps.content_margin_top = 24; ps.content_margin_bottom = 24
			box.add_theme_stylebox_override("panel", ps)
		box.position = Vector2(60, 468); box.size = Vector2(1160, 236)
		box.custom_minimum_size = Vector2(1160, 236)
	layer_ui.add_child(box)
	_talk_box = box
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 18); box.add_child(h)
	var left := VBoxContainer.new(); left.custom_minimum_size.x = 120; h.add_child(left)
	_talk_face = TextureRect.new()
	_talk_face.texture = _tex("res://assets/place/faces/%s.png" % id)
	_talk_face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_talk_face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_talk_face.custom_minimum_size = Vector2(110, 110)
	left.add_child(_talk_face)
	_talk_name = _label(Data.CREW[id].name, 20, _w_title if afternoon else f_title, Color(Data.CREW[id].color).darkened(0.25))
	_talk_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left.add_child(_talk_name)
	_talk_lamps = VBoxContainer.new()
	left.add_child(_talk_lamps)
	_refresh_lamps(id)
	var right := VBoxContainer.new(); right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 8)
	h.add_child(right)
	_talk_text = RichTextLabel.new()
	_talk_text.bbcode_enabled = true
	_talk_text.fit_content = true
	_talk_text.scroll_active = false
	_talk_text.add_theme_font_override("normal_font", _w_body if afternoon else f_body)
	_talk_text.add_theme_font_size_override("normal_font_size", _fs(22))
	_talk_text.add_theme_color_override("default_color", INK)
	_talk_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_child(_talk_text)
	_talk_choices = VBoxContainer.new()
	_talk_choices.add_theme_constant_override("separation", 6)
	right.add_child(_talk_choices)
	_talk_hint = _label("Click or press Space", 13, f_body, INK_SOFT)
	if afternoon:
		_talk_hint.text = ("tap to go on  ♥" if OS.has_feature("mobile") else "click, Space or Enter  ♥")
		_talk_hint.add_theme_font_override("font", _w_hand)
		_talk_hint.add_theme_font_size_override("font_size", _fs(20))
		_talk_hint.add_theme_color_override("font_color", Color(W_ROSE, 0.85))
	_talk_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right.add_child(_talk_hint)
	if afternoon:
		var lp := _paper(16, 6)
		lp.add_child(_pen("close", "leave the talk", func(): _abort_talk(), 22))
		layer_ui.add_child(lp)
		lp.position = Vector2(1264 - lp.get_combined_minimum_size().x, 12)
	else:
		var skip := _button("Leave the talk", func(): _abort_talk(), "ghost", 14)
		skip.position = Vector2(1100, 14)
		layer_ui.add_child(skip)


func _abort_talk() -> void:
	# Leaving early keeps whatever warmth was already shared. The seat still counts, nothing is lost.
	_steps = []
	_waiting_click = false
	_save()
	show_ship()


func _mood(m: String) -> void:
	var path := "res://assets/place/crew/%s_%s.png" % [_talk_id, m]
	if ResourceLoader.exists(path):
		_talk_sprite.texture = _tex(path)
		if not settings.get_value("reduce_motion"):
			_talk_sprite.position.y = 36
			create_tween().tween_property(_talk_sprite, "position:y", 30.0, 0.15)


func _say(text: String, who := "") -> void:
	_clear(_talk_choices)
	var name: String = Data.CREW[_talk_id].name if who == "" else who
	_talk_name.text = name
	_talk_text.text = text.replace("{name}", st.player_name)
	if not settings.get_value("reduce_motion") and not shot_mode:
		_talk_text.visible_ratio = 0.0
		if _typing:
			_typing.kill()
		_typing = create_tween()
		_typing.tween_property(_talk_text, "visible_ratio", 1.0, clampf(text.length() / 70.0, 0.25, 1.6))
		var vid: String = _talk_id
		for cid in VOICE:
			if Data.CREW[cid].name == name:
				vid = cid
		_voice_pitch = VOICE.get(vid, 1.05)
		_voice_timer.start()
	else:
		_talk_text.visible_ratio = 1.0
	_talk_hint.visible = true
	_waiting_click = true


func _next_step() -> void:
	_waiting_click = false
	if _steps.is_empty():
		return
	var s: Array = _steps.pop_front()
	match s[0]:
		"line":
			_mood(s[1])
			_say(s[2])
		"title":
			_toast("✦ " + s[1], 2.0)
			_next_step()
		"sline":
			_speaker(s[1])
			_mood(s[2])
			_say(s[3])
		"done":
			_waiting_click = false
			s[1].call()
		"listen":
			_ask_listen(s[1])
		"question":
			_ask_question(s[1])
		"ask_them":
			_ask_them()
		"keepsake":
			_show_keepsake()
		"end_story":
			st.finish_story(_talk_id)
			_end_talk("A lantern is lit for %s." % Data.CREW[_talk_id].name)
		"end_finale":
			st.finish_finale(_talk_id)
			_end_talk("%s brought something to Our Place." % Data.CREW[_talk_id].name)
		"end_small":
			st.add_warmth(_talk_id, Data.SMALL_TALK_WARMTH)
			_talk_gain += Data.SMALL_TALK_WARMTH
			_end_talk("")


func _ask_listen(replies: Dictionary) -> void:
	_talk_hint.visible = false
	_talk_text.text = "[color=#655a78][i]How do you listen?[/i][/color]"
	_talk_text.visible_ratio = 1.0
	_clear(_talk_choices)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 8)
	_talk_choices.add_child(row)
	for style in Data.LISTEN_ORDER:
		var b := _button(Data.LISTEN[style], func():
			var w: int = st.listen(_talk_id, style)
			_talk_gain += w
			var r: Array = replies[style]
			_mood(r[0])
			_say(r[1]), "choice", 16)
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(b)


## Your turn to ask first, on an ordinary visit. Skipping is always fine.
func _ask_them() -> void:
	var topics: Array = st.ask_topics(_talk_id)
	if topics.is_empty():
		_next_step()
		return
	_talk_hint.visible = false
	_talk_text.text = "[color=#655a78][i]Ask %s something?[/i][/color]" % Data.CREW[_talk_id].name
	_talk_text.visible_ratio = 1.0
	_waiting_click = false
	_clear(_talk_choices)
	for t in topics:
		var b := _button(Data.ASK_TOPICS[t], func():
			var r: Array = st.ask_them(_talk_id, t)
			_talk_gain += 1
			_mood(r[0])
			_say(r[1]), "choice", 17)
		_talk_choices.add_child(b)
	var skip := _button("Let them ask you instead", func(): _next_step(), "ghost", 15)
	skip.size_flags_horizontal = Control.SIZE_SHRINK_END
	_talk_choices.add_child(skip)


func _ask_question(qid: String) -> void:
	var q: Dictionary = Data.QUESTIONS[qid]
	_mood("neutral")
	_say("Can I ask you something, %s? %s" % [st.player_name, q.q])
	_waiting_click = false
	_talk_hint.visible = false
	var known := ""
	if st.answers.has(qid):
		known = st.answers[qid].text
	for i in q.a.size():
		var a: Array = q.a[i]
		var txt: String = a[1]
		if txt == known:
			txt += "   (what you said before)"
		var b := _button(txt, func():
			var r: Dictionary = st.answer(_talk_id, qid, i)
			_talk_gain += r.warmth
			if r.new:
				st.evening_log.append({"new_answer": true})
			_mood(r.mood)
			_say(r.line), "choice", 17)
		_talk_choices.add_child(b)


func _show_keepsake() -> void:
	var k: Dictionary = Data.CREW[_talk_id].keepsake
	_mood("happy")
	_clear(_talk_choices)
	_talk_text.text = "[b]%s[/b]\n%s" % [k.name, k.blurb]
	_talk_text.visible_ratio = 1.0
	var t := TextureRect.new()
	t.texture = _tex(k.tex)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.position = Vector2(860, 200); t.size = Vector2(220, 220)
	layer_ui.add_child(t)
	_waiting_click = true


var _talk_lamps: VBoxContainer

func _refresh_lamps(id: String) -> void:
	if _talk_lamps == null or not is_instance_valid(_talk_lamps):
		return
	_clear(_talk_lamps)
	var r := _lantern_row(id, 14, true)
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	_talk_lamps.add_child(r)


func _end_talk(note: String) -> void:
	_waiting_click = false
	_save()
	_clear(_talk_choices)
	var id := _talk_id
	_refresh_lamps(id)
	var lines := []
	if note != "":
		lines.append(note)
	if _talk_gain > 0:
		lines.append("Warmth shared: +%d" % _talk_gain)
	var nk: String = st.next_kind(id)
	if nk == "small" and st.talks_done[id] < 5:
		lines.append("Next story with %s: %d more warmth (any chat counts)." % [Data.CREW[id].name, st.warmth_to_next(id)])
	elif nk == "story":
		lines.append("%s has another story ready." % Data.CREW[id].name)
	elif nk == "finale":
		lines.append("%s wants to bring something to Our Place." % Data.CREW[id].name)
	_talk_text.text = "[color=#655a78]" + "\n".join(lines) + "[/color]"
	_talk_text.visible_ratio = 1.0
	_talk_hint.visible = false
	var b := _button("Back to the ship", func(): show_ship(), "primary", 18)
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	_talk_choices.add_child(b)
	b.grab_focus.call_deferred()


func _input(e: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	# number keys pick a choice in a talk (1 = first)
	if e is InputEventKey and e.pressed and not e.echo and not _waiting_click \
			and _talk_box != null and is_instance_valid(_talk_box) and _talk_choices != null and is_instance_valid(_talk_choices):
		var k: int = e.keycode - KEY_1
		if k >= 0 and k < 9:
			var bs: Array = []
			for c in _talk_choices.get_children():
				if c is Button and not c.is_queued_for_deletion():
					bs.append(c)
				elif c is HBoxContainer:
					for cc in c.get_children():
						if cc is Button and not cc.is_queued_for_deletion():
							bs.append(cc)
			if k < bs.size():
				get_viewport().set_input_as_handled()
				bs[k].emit_signal("pressed")
				return
	if not _waiting_click or _talk_box == null or not is_instance_valid(_talk_box):
		return
	var go := false
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		go = true
	elif e is InputEventKey and e.pressed and (e.keycode == KEY_SPACE or e.keycode == KEY_ENTER):
		go = true
	if go:
		get_viewport().set_input_as_handled()
		if _talk_text.visible_ratio < 1.0:
			if _typing:
				_typing.kill()
			_talk_text.visible_ratio = 1.0
			return
		_next_step()


# --- Evening end --------------------------------------------------------------------

## One game: the afternoon is over (both visits made, or skipped). Barley for it, then back to the dating day.
func _end_afternoon() -> void:
	_earn(st.end_afternoon())
	_leave()


func show_evening_end() -> void:
	var sat: Array = st.sat_with.duplicate()
	var b: int = st.end_evening()
	gacha.add_resource("barley", b)
	_save()
	_clear(layer_ui); _clear(layer_over)
	_bg(Data.ROOMS.beach.tex, 0.55)
	var p := _panel()
	p.position = Vector2(310, 90); p.custom_minimum_size = Vector2(660, 0)
	layer_ui.add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); p.add_child(v)
	v.add_child(_label("Evening %d is over" % (st.evening - 1), 32, f_title, INK))
	var who := []
	for id in sat:
		who.append(Data.CREW[id].name)
	var l1 := _label("You sat with " + (", ".join(who) if not who.is_empty() else "the quiet, which is also allowed") + ".", 19)
	l1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(l1)
	if not sat.is_empty():
		var fr := HBoxContainer.new(); fr.add_theme_constant_override("separation", 18); v.add_child(fr)
		for id in sat:
			var col := VBoxContainer.new(); col.add_theme_constant_override("separation", 2); fr.add_child(col)
			var f := TextureRect.new(); f.texture = _tex("res://assets/place/faces/%s.png" % id)
			f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; f.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			f.custom_minimum_size = Vector2(84, 84)
			col.add_child(f)
			var lr := _lantern_row(id, 12, true)
			lr.alignment = BoxContainer.ALIGNMENT_CENTER
			col.add_child(lr)
	v.add_child(_label("+%d Barley for the Little Contract" % b, 22, f_title, GOLD_DEEP))
	var plan := []
	for r in Data.ROOM_ORDER:
		var ppl: Array = st.people_in(r)
		if ppl.is_empty():
			continue
		var names := []
		for id in ppl:
			names.append(Data.CREW[id].name)
		plan.append("%s  ·  %s" % [Data.ROOMS[r].name, " & ".join(names)])
	v.add_child(_label("Tomorrow evening", 18, f_title, INK))
	var pg := GridContainer.new(); pg.columns = 2
	pg.add_theme_constant_override("h_separation", 20); pg.add_theme_constant_override("v_separation", 0)
	v.add_child(pg)
	for line in plan:
		var pl := _label(line, 15, f_body, INK_SOFT)
		pl.custom_minimum_size = Vector2(310, 0)
		pg.add_child(pl)
	var l2 := _label("Barley comes from finished evenings, not from days. Nothing fades while you're away.", 15, f_body, INK_SOFT)
	l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(l2)
	if st.all_finales():
		var l3 := _label("Everyone has brought something to Our Place. It's yours. It's ours. Stay as long as you like.", 18, f_hand, CORAL)
		l3.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l3)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); v.add_child(h)
	h.add_child(_button("Next evening", func(): room = "ourplace"; show_ship(), "primary", 20))
	h.add_child(_button("Little Contract", func(): show_gacha(func(): room = "ourplace"; show_ship())))


# --- Bonds journal ------------------------------------------------------------------

func show_bonds() -> void:
	_clear(layer_over)
	var dim := ColorRect.new(); dim.color = Color(NIGHT, 0.8)
	layer_over.add_child(_full(dim))
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	var p := _panel()
	p.position = Vector2(40, 20); p.size = Vector2(1200, 680); p.custom_minimum_size = Vector2(1200, 680)
	layer_over.add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); p.add_child(v)
	var top := HBoxContainer.new(); v.add_child(top)
	top.add_child(_label("Bonds", 30, f_title, INK))
	var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; top.add_child(sp)
	top.add_child(_button("Close", func(): _clear(layer_over)))
	var grid := GridContainer.new(); grid.columns = 4
	grid.add_theme_constant_override("h_separation", 12); grid.add_theme_constant_override("v_separation", 8)
	v.add_child(grid)
	for id in Data.CREW_ORDER:
		var c: Dictionary = Data.CREW[id]
		var card := _panel(Color("#fffdf7"), Color(c.color))
		card.custom_minimum_size = Vector2(278, 200)
		grid.add_child(card)
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); card.add_child(h)
		var f := TextureRect.new(); f.texture = _tex("res://assets/place/faces/%s.png" % id)
		f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; f.custom_minimum_size = Vector2(72, 72)
		f.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		h.add_child(f)
		var cv := VBoxContainer.new(); cv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; cv.custom_minimum_size.x = 170
		cv.add_theme_constant_override("separation", 2); h.add_child(cv)
		var nm := _label(c.name, 19, f_title, INK)
		cv.add_child(nm)
		cv.add_child(_label(c.role, 13, f_body, INK_SOFT))
		var lr := _lantern_row(id, 16)
		for l in lr.get_children():
			l.add_theme_color_override("font_color", GOLD_DEEP if l.text == "◆" else INK_SOFT)
		cv.add_child(lr)
		var learned := []
		for i in mini(st.talks_done[id], 4):
			learned.append(Data.TALKS[id][i].title)
		var l1 := _label("Every story heard" if st.talks_done[id] >= 5 else "Stories heard: %d of 4" % learned.size(), 13, f_body, INK_SOFT)
		l1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cv.add_child(l1)
		var told := 0
		for q in st.answers:
			if st.answers[q].to == id:
				told += 1
		var l2 := _label("You told %s %d %s. Tonight: %s" % [c.name, told, "thing" if told == 1 else "things", Data.ROOMS[st.room_of(id)].name], 13, f_body, INK_SOFT)
		l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cv.add_child(l2)
		if st.talks_done[id] >= 5:
			var l3 := _label("Keepsake: " + c.keepsake.name, 15, f_hand, CORAL)
			l3.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			cv.add_child(l3)
		cv.add_child(_label("Memories ›", 13, f_title, Color(LILAC).darkened(0.25)))
		var open := Button.new(); open.flat = true
		var hov := StyleBoxFlat.new(); hov.bg_color = Color(LILAC, 0.10); hov.set_corner_radius_all(14)
		open.add_theme_stylebox_override("hover", hov)
		open.add_theme_stylebox_override("focus", hov)
		open.tooltip_text = "Memories with %s: read their stories again" % c.name
		open.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		open.pressed.connect(func(): _click(); show_memories(id))
		card.add_child(open)
	var n_known: int = st.answers.size()
	var head := "The crew don't know much about %s yet. When they ask, answer how you like: there are no wrong answers." % st.player_name
	if n_known > 0:
		head = "What the crew know about %s (%d %s, and they pass %s around):" % [st.player_name, n_known, "thing" if n_known == 1 else "things", "it" if n_known == 1 else "them"]
	v.add_child(_label(head, 16, f_body, INK))
	if n_known > 0:
		var known := GridContainer.new()
		known.columns = 2
		known.add_theme_constant_override("h_separation", 24)
		known.add_theme_constant_override("v_separation", 0)
		var ks := ScrollContainer.new()
		ks.custom_minimum_size = Vector2(1150, 84)
		ks.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		v.add_child(ks)
		ks.add_child(known)
		for qid in Data.QUESTIONS.keys():
			if not st.answers.has(qid):
				continue
			var a: Dictionary = st.answers[qid]
			var who: String = Data.CREW[a.to].name if Data.CREW.has(a.to) else "someone"
			var l := _label("You %s. (told %s)" % [a.echo, who], 14, f_body, Color(INK, 0.85))
			l.custom_minimum_size = Vector2(560, 0)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			known.add_child(l)


## Memories: everything a person has told you, and their stories to read again (no rewards, no seats).
func show_memories(id: String) -> void:
	_clear(layer_over)
	var c: Dictionary = Data.CREW[id]
	var dim := ColorRect.new(); dim.color = Color(NIGHT, 0.8)
	layer_over.add_child(_full(dim))
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	var p := _panel(Color("#fffdf7"), Color(c.color))
	p.position = Vector2(190, 40); p.custom_minimum_size = Vector2(900, 640); p.size = Vector2(900, 640)
	layer_over.add_child(p)
	var spr := TextureRect.new(); spr.texture = _tex("res://assets/place/crew/%s_happy.png" % id)
	spr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; spr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	spr.position = Vector2(830, 330); spr.size = Vector2(250, 348)
	spr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer_over.add_child(spr)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 10); p.add_child(v)
	var top := HBoxContainer.new(); top.add_theme_constant_override("separation", 14); v.add_child(top)
	var f := TextureRect.new(); f.texture = _tex("res://assets/place/faces/%s.png" % id)
	f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; f.custom_minimum_size = Vector2(64, 64)
	f.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	top.add_child(f)
	top.add_child(_label("Memories with " + c.name, 28, f_title, INK))
	var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; top.add_child(sp)
	top.add_child(_button("Back to Bonds", func(): show_bonds()))
	v.add_child(_label("Stories they told you. Read any of them again; it costs nothing.", 15, f_body, INK_SOFT))
	var row := HFlowContainer.new(); row.add_theme_constant_override("h_separation", 8); row.add_theme_constant_override("v_separation", 8)
	v.add_child(row)
	var n: int = mini(st.talks_done[id], 4)
	for i in n:
		var talk: Dictionary = Data.TALKS[id][i]
		var rb := _button("▸ " + talk.title, func(): _replay(id, talk.title, talk.lines), "choice", 16)
		rb.autowrap_mode = TextServer.AUTOWRAP_OFF
		row.add_child(rb)
	if st.talks_done[id] >= 5:
		var fb := _button("▸ Our Place", func(): _replay(id, "Our Place", Data.FINALE[id]), "choice", 16)
		fb.autowrap_mode = TextServer.AUTOWRAP_OFF
		row.add_child(fb)
	if n == 0:
		row.add_child(_label("None yet. Sit with %s and they'll start." % c.name, 15, f_hand, CORAL))
	if st.liked.has(id):
		v.add_child(_label("%s lights up when you: %s." % [c.name, Data.LISTEN[st.liked[id]].to_lower()], 17, f_hand, CORAL))
	var asked: Array = st.asked_them.get(id, [])
	if not asked.is_empty():
		v.add_child(_label("When you asked", 18, f_title, INK))
		for t in Data.ASK_ORDER:
			if asked.has(t):
				var l := _label("%s  \"%s\"" % [Data.ASK_TOPICS[t], Data.ASK_ANSWERS[id][t][1]], 14, f_body, INK_SOFT)
				l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				l.custom_minimum_size.x = 620
				l.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
				v.add_child(l)
	if st.talks_done[id] >= 5:
		var k := _label("Keepsake in Our Place: %s. %s" % [c.keepsake.name, c.keepsake.blurb], 17, f_hand, CORAL)
		k.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		k.custom_minimum_size.x = 620
		k.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		v.add_child(k)


func _replay(id: String, title: String, lines: Array) -> void:
	_clear(layer_over)
	var sl := []
	for l in lines:
		sl.append(["sline", id, l[0], l[1]])
	play_scene(sl, func(): show_ship(); show_memories(id))
	_toast("✦ " + title, 2.0)


# --- Settings and credits --------------------------------------------------------------

func show_settings(back: Callable) -> void:
	_clear(layer_over)
	var dim := ColorRect.new(); dim.color = Color(NIGHT, 0.82)
	layer_over.add_child(_full(dim))
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	var p := _panel()
	p.position = Vector2(340, 90); p.custom_minimum_size = Vector2(600, 0)
	layer_over.add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 12); p.add_child(v)
	v.add_child(_label("Settings", 30, f_title, INK))
	var ts := HBoxContainer.new(); ts.add_theme_constant_override("separation", 8); v.add_child(ts)
	ts.add_child(_label("Text size", 18))
	for s in [1.0, 1.25, 1.5]:
		ts.add_child(_button("%d%%" % int(s * 100), func(): settings.set_value("text_scale", s); _reopen(back), "primary" if is_equal_approx(settings.get_value("text_scale"), s) else ""))
	for key in [["reduce_motion", "Reduce motion"], ["high_contrast", "High contrast panels"]]:
		var cb := CheckButton.new()
		cb.text = key[1]
		cb.button_pressed = settings.get_value(key[0])
		cb.add_theme_font_override("font", f_body)
		cb.add_theme_font_size_override("font_size", _fs(18))
		cb.add_theme_color_override("font_color", INK)
		cb.add_theme_color_override("font_hover_color", INK)
		cb.add_theme_color_override("font_pressed_color", INK)
		cb.toggled.connect(func(on): settings.set_value(key[0], on))
		v.add_child(cb)
	for key in [["master_volume", "Volume"], ["music_volume", "Music"]]:
		var h := HBoxContainer.new(); v.add_child(h)
		var l := _label(key[1], 18); l.custom_minimum_size.x = 120; h.add_child(l)
		var sl := HSlider.new(); sl.min_value = 0; sl.max_value = 1; sl.step = 0.05
		sl.value = settings.get_value(key[0]); sl.custom_minimum_size.x = 300
		sl.value_changed.connect(func(x): settings.set_value(key[0], x))
		h.add_child(sl)
	v.add_child(_button("Have Laura show me around again", func(): st.guide_seen = false; _save(); _toast("Laura will show you around next time you're aboard.", 2.5), "", 15))
	v.add_child(_label("Odds are always shown at the Little Contract. That one isn't a setting.", 14, f_body, INK_SOFT))
	v.add_child(_button("Done", func(): _clear(layer_over); back.call(), "primary"))


func _reopen(back: Callable) -> void:
	back.call()
	show_settings(back)


func show_credits() -> void:
	_clear(layer_over)
	var dim := ColorRect.new(); dim.color = Color(NIGHT, 0.86)
	layer_over.add_child(_full(dim))
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	var p := _panel()
	p.position = Vector2(200, 60); p.custom_minimum_size = Vector2(880, 0)
	layer_over.add_child(p)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 8); p.add_child(v)
	v.add_child(_label("Credits and licences", 28, f_title, INK))
	for line in [
		"Evenings with the crew (from Contrary Quest: Our Place), the friendship side of Contrary Quest: Our Place. A Jam Jar by Artache. Directed by Nero.",
		"Characters, rooms, props and postcards from Contrary Quest: Starchasers (Artache). Pictures made with",
		"ChatGPT Images on Nero's account (AI-generated art). Crew looks are the approved Starchasers redesign (11 Nov).",
		"Original designs of the crew from the Popular Fantasy Character Pack, (C) Yutaro Tsuyuki.",
		"Music and UI sounds from the Starchasers soundtrack, made in-house in code.",
		"Fonts: Oxanium, Nunito, Caveat, SIL Open Font License 1.1 (licence files in assets/place/fonts).",
		"Made with the Godot Engine (MIT licence, godotengine.org/license).",
		"The talks, duo scenes, questions and the guide cat drawing are new for this Jam Jar and aren't Starchasers canon.",
		"The Little Contract stalls, cards and the voice tones are drawn and made in code for this jar.",
	]:
		var l := _label(line, 16)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
	v.add_child(_button("Close", func(): _clear(layer_over), "primary"))


# --- Gacha --------------------------------------------------------------------------

func show_gacha(back: Callable) -> void:
	_clear(layer_ui); _clear(layer_over)
	var theme: Dictionary = GachaTheme.from_folder("res://assets/place/ui", {
		"sign": Rect2(0.297, 0.128, 0.406, 0.131),
		"fonts": {"title": f_title, "body": f_body, "accent": f_hand},
		"colors": {"ink": INK, "bone": CREAM, "velvet": NIGHT, "blood": CORAL, "spectre": CREAM, "gold": GOLD,
			"rarity": {"common": Color("#8fc6a0"), "rare": Color("#6fa8dc"), "epic": LILAC, "legend": GOLD}},
		"lines": {"rummage": ["Aria: Welcome, welcome! Off duty, but I can't help it.", "Aria: Everything here is just for decorating. Promise."],
			"legend": "Aria: Oh! That one's my favourite. Don't tell the Hall."},
	})
	var arts := {"little_contract": _tex("res://assets/place/ui/stall_little_contract.jpg"), "sonnet_post": _tex("res://assets/place/ui/stall_sonnet_post.jpg")}
	for b in gacha.banner_order:
		gacha.banners[b]["art"] = arts.get(b)
	var panel = GachaPanel.new()
	panel.setup(gacha, settings, {}, {"barley": "Barley", "lumens": "Lumens"}, theme)
	layer_over.add_child(panel)
	layer_over.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.closed.connect(func():
		_save()
		panel.queue_free()
		layer_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
		back.call())


# --- Toast --------------------------------------------------------------------------

func _toast(text: String, secs := 2.5) -> void:
	var p := _paper(22, 8) if afternoon else _panel(Color(NIGHT, 0.9), GOLD)
	var l := _label(text.replace("✦ ", "") if afternoon else text, 26 if afternoon else 18, _w_hand if afternoon else f_body, W_ROSE if afternoon else CREAM)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 520
	p.add_child(l)
	p.position = Vector2(120, 14) if _talk_box != null and is_instance_valid(_talk_box) else Vector2(380, 74)
	if afternoon:
		p.position = Vector2(60, 14) if _talk_box != null and is_instance_valid(_talk_box) else Vector2(272, 190)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer_over.add_child(p)
	var tw := create_tween()
	tw.tween_interval(secs)
	tw.tween_property(p, "modulate:a", 0.0, 0.4)
	tw.tween_callback(p.queue_free)
