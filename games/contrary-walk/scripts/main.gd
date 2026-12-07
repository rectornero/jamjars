extends Control
## Contrary Walk: screens, input and glue. Rules live in walk_state.gd, words in story.gd,
## the street in street.gd, people in figures.gd, the hand-drawn look in sketch.gd.

const K := preload("res://scripts/sketch.gd")
const F := preload("res://scripts/figures.gd")
const S := preload("res://scripts/story.gd")
const WS := preload("res://scripts/walk_state.gd")
const B := preload("res://scripts/banners.gd")
const G := preload("res://addons/jj_kit/jj_gacha.gd")
const W := preload("res://addons/jj_kit/jj_lumens_stub.gd")
const SET := preload("res://addons/jj_kit/jj_settings.gd")
const SAVE_PATH := "user://contrary_walk.json"
const VERSION := "0.6.1"

var body_font: Font = preload("res://assets/fonts/PatrickHand-Regular.ttf")
var title_font: Font = preload("res://assets/fonts/GloriaHallelujah.ttf")

var settings
var gacha
var state
var street
var ui: Control          # everything on top of the street
var overlay: Control     # one overlay at a time (talk, notebook, cards, menus)
var hud: Control
var mode := "title"
var save := {}
var outfit := {"hat": "", "neck": "", "hand": "", "pal": ""}
var dk_target := 0.0
var boil_t := 0.0
var held_dir := 0.0
var _talk := {}          # current conversation
var _selected: Array = []
var _cards := {}
var _toast: Label
var _toast_t := 0.0
var _music_light: AudioStreamPlayer
var _music_dark: AudioStreamPlayer
var _sfx := {}
var _new_today := 0


# --- Setup ------------------------------------------------------------------

func _ready() -> void:
	settings = SET.new()
	settings.load_settings()
	settings.changed.connect(_apply_settings)
	_load()
	street = preload("res://scripts/street.gd").new()
	street.font = body_font
	state = WS.new()
	street.state = state
	add_child(street)
	_paper_grain()
	ui = Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui)
	_audio()
	_apply_settings()
	_title()


var _vignette: TextureRect


## Paper grain over the street (it reads as drawn on paper) and a vignette that closes in as the Row darkens.
func _paper_grain() -> void:
	var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for y in 256:
		for x in 256:
			var v := rng.randf()
			var fibre := 0.5 + 0.5 * sin(x * 0.21 + y * 0.05 + rng.randf() * 0.6)
			img.set_pixel(x, y, Color(0.35, 0.25, 0.3, (v * 0.8 + fibre * 0.2) * 0.1))
	var grain := TextureRect.new()
	grain.texture = ImageTexture.create_from_image(img)
	grain.stretch_mode = TextureRect.STRETCH_TILE
	grain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	grain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(grain)
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0))
	g.set_color(1, Color(0.05, 0.02, 0.08, 1))
	g.add_point(0.55, Color(0, 0, 0, 0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.05, 1.05)
	gt.width = 256
	gt.height = 256
	_vignette = TextureRect.new()
	_vignette.texture = gt
	_vignette.stretch_mode = TextureRect.STRETCH_SCALE
	_vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vignette.modulate.a = 0.0
	add_child(_vignette)


func _audio() -> void:
	_music_light = AudioStreamPlayer.new()
	_music_dark = AudioStreamPlayer.new()
	for p in [_music_light, _music_dark]:
		add_child(p)
	var ml = _try_load("res://assets/audio/walk_light.ogg")
	var md = _try_load("res://assets/audio/walk_dark.ogg")
	if ml:
		ml.loop = true
		_music_light.stream = ml
		_music_light.play()
	if md:
		md.loop = true
		_music_dark.stream = md
		_music_dark.play()
	for n in ["step", "note", "tie", "wrong", "truth", "door", "page",
			"voice_ned", "voice_pell", "voice_okafor", "voice_rafi", "voice_fairweather", "voice_bea", "voice_constance", "voice_ruth"]:
		var s = _try_load("res://assets/audio/%s.wav" % n)
		if s:
			var p := AudioStreamPlayer.new()
			p.stream = s
			add_child(p)
			_sfx[n] = p


func _try_load(path: String):
	return load(path) if ResourceLoader.exists(path) else null


func _play(n: String) -> void:
	if _sfx.has(n):
		_sfx[n].play()


func _apply_settings() -> void:
	K.contrast = settings.get_value("high_contrast")
	street.still = settings.get_value("reduce_motion")
	var master: float = settings.get_value("master_volume")
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(master, 0.0001)))
	_mix_music()


func _mix_music() -> void:
	var mv: float = settings.get_value("music_volume")
	if _music_light:
		_music_light.volume_db = linear_to_db(maxf(mv * (1.0 - K.dk) * 0.6, 0.0001))
		_music_dark.volume_db = linear_to_db(maxf(mv * K.dk * 0.6, 0.0001))


# --- Save -------------------------------------------------------------------

func _load() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f:
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			save = d
	gacha = G.new(int(save.get("seed", 0)))
	if not save.has("seed"):
		save["seed"] = randi() % 1000000 + 1
		gacha = G.new(int(save.seed))
	gacha.wallet = W.open("contrary-walk")
	for b in B.banners():
		gacha.add_banner(b)
	gacha.from_dict(save.get("gacha", {}))
	if not save.get("welcome", false):
		save["welcome"] = true
		gacha.add_resource("pebbles", 15)  # one-time welcome, never repeated
	outfit.merge(save.get("outfit", {}), true)


func _save() -> void:
	save["gacha"] = gacha.to_dict()
	save["outfit"] = outfit
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(save))


# --- Frame ------------------------------------------------------------------

func _process(delta: float) -> void:
	if not settings.get_value("reduce_motion"):
		boil_t += delta
		if boil_t > 0.16:
			boil_t = 0.0
			K.boil = (K.boil + 1) % 3
			get_tree().call_group("sketch", "queue_redraw")
	var step := delta * 0.4
	if settings.get_value("reduce_motion"):
		step = 1.0
	if not is_equal_approx(K.dk, dk_target):
		K.dk = move_toward(K.dk, dk_target, step)
		_mix_music()
		get_tree().call_group("sketch", "queue_redraw")
	_vignette.modulate.a = K.dk * 0.75
	var dir := 0.0
	if mode == "ghost":
		_ghost_t += delta
		dir = 1.0 if street.ned_x < 3120.0 else 0.0
		var want := clampi(int(_ghost_t / 2.0), 0, S.TRUTHS.size())
		while state.truths.size() < want:
			state.truths.append(S.TRUTHS[state.truths.size()].id)
			dk_target = state.darkness()
		if dir == 0.0 and _ghost_t > 16.0:
			_title()
	if mode == "walk":
		dir = Input.get_axis("ui_left", "ui_right")
		if Input.is_key_pressed(KEY_A):
			dir = -1.0
		if Input.is_key_pressed(KEY_D):
			dir = 1.0
	street.quiet = mode == "ghost" or mode == "title"
	var was: bool = street.moving
	street.update(delta, dir)
	if street.moving and not was:
		_play("step")
	if mode == "walk" and street.target_x < 0.0 and _pending != "" and street.near == _pending:
		var p := _pending
		_pending = ""
		_interact(p)
	if _toast and _toast_t > 0.0:
		_toast_t -= delta
		_toast.modulate.a = clampf(_toast_t, 0.0, 1.0)
	if hud:
		_refresh_hud()


var _pending := ""

## Keys on cards: E/Space/Enter press the card's go-on button, Esc its stay/back button.
## The hedge choice has no go-on button on purpose: an ending is always picked with a click.
const CARD_OK := ["Out of the gate", "Go in", "Sleep", "Back to the notebook", "See how the walk went", "Back to the title"]
const CARD_BACK := ["Keep walking", "Not yet", "Back to the notebook"]


func _press_card_button(labels: Array) -> void:
	if overlay == null:
		return
	for b in overlay.find_children("*", "Button", true, false):
		if b.text in labels and not b.disabled and b.is_visible_in_tree():
			b.pressed.emit()
			return


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		var k: int = e.keycode
		match mode:
			"ghost":
				_title()
				get_viewport().set_input_as_handled()
				return
			"walk":
				if k in [KEY_E, KEY_SPACE, KEY_ENTER] and street.near != "":
					_interact(street.near)
				elif k == KEY_N or k == KEY_TAB:
					_notebook()
				elif k == KEY_ESCAPE:
					_pause()
			"talk":
				if k in [KEY_E, KEY_SPACE, KEY_ENTER]:
					_talk_next()
			"notebook":
				if k in [KEY_N, KEY_TAB, KEY_ESCAPE]:
					_close_to_walk()
			"pause":
				if k == KEY_ESCAPE:
					_close_to_walk()
			"menu":
				if k == KEY_ESCAPE and _menu_back.is_valid():
					_menu_back.call()
			"card", "truth":
				if k in [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
					_press_card_button(CARD_OK)
				elif k == KEY_ESCAPE:
					_press_card_button(CARD_BACK)
		get_viewport().set_input_as_handled()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if mode == "ghost":
			_title()
		elif mode == "walk":
			var wx: float = e.position.x * (1280.0 / get_viewport_rect().size.x) + street.cam_x
			var hit: String = street.target_at(wx)
			if hit != "" and hit == street.near:
				_interact(hit)
			else:
				if hit != "":
					var hx: float = street.x_of(hit)
					street.target_x = hx - signf(hx - street.ned_x) * 50.0  # stop beside them, not on top
				else:
					street.target_x = wx
				_pending = hit
		elif mode == "talk":
			_talk_next()


# --- UI builders (hand-drawn) -----------------------------------------------

class SketchBox extends Control:
	const K2 := preload("res://scripts/sketch.gd")
	var fill := Color.WHITE
	var ink := Color.BLACK
	var dark := false
	var host: Control
	var seed_i := 0
	var width := 2.2
	var pad := 0.0
	func _ready() -> void:
		add_to_group("sketch")
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		show_behind_parent = true
	func _draw() -> void:
		var f := fill
		var b := host as BaseButton
		if b:
			if b.disabled:
				f = f.lerp(Color(0.6, 0.6, 0.6), 0.5)
			elif b.button_pressed and b.toggle_mode:
				f = f.lerp(Color("#ffd3dc"), 0.6)
			elif b.is_hovered() or b.has_focus():
				f = f.lightened(0.18)
		K2.rect(self, Rect2(Vector2(2, 2) - Vector2(pad, pad), size - Vector2(4, 4) + Vector2(pad, pad) * 2.0), f, ink, width, seed_i)


func _box(host: Control, fill: Color, ink := Color(-1, 0, 0), w := 2.2, pad := 0.0) -> SketchBox:
	var sb := SketchBox.new()
	sb.pad = pad
	sb.host = host
	sb.fill = fill
	sb.ink = ink if ink.r >= 0 else K.c("ink")
	sb.seed_i = randi() % 1000
	sb.width = w
	host.add_child(sb)
	if host is BaseButton:
		host.mouse_entered.connect(sb.queue_redraw)
		host.mouse_exited.connect(sb.queue_redraw)
		host.focus_entered.connect(sb.queue_redraw)
		host.focus_exited.connect(sb.queue_redraw)
		if host.toggle_mode:
			host.toggled.connect(func(_v): sb.queue_redraw())
	return sb


func _fs(n: int) -> int:
	return settings.font_size(n)


func _ink() -> Color:
	return Color.BLACK if K.contrast else Color("#3a2c42")


func _label(t: String, size := 22, title := false, col := Color(-1, 0, 0)) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", title_font if title else body_font)
	l.add_theme_font_size_override("font_size", _fs(size))
	l.add_theme_color_override("font_color", col if col.r >= 0 else _ink())
	if t.length() > 34:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _button(t: String, cb: Callable, size := 24, fill := Color("#fff6e6"), toggle := false) -> Button:
	var b := Button.new()
	b.text = t
	b.toggle_mode = toggle
	b.focus_mode = Control.FOCUS_NONE  # Space/E stay with the walk, not a remembered button
	b.add_theme_font_override("font", body_font)
	b.add_theme_font_size_override("font_size", _fs(size))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, _ink())
	b.add_theme_color_override("font_disabled_color", Color(_ink(), 0.45))
	var empty := StyleBoxEmpty.new()
	empty.content_margin_left = 18; empty.content_margin_right = 18
	empty.content_margin_top = 6; empty.content_margin_bottom = 8
	for s in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(s, empty)
	_box(b, fill)
	if not toggle:
		b.pressed.connect(func(): _play("page"); cb.call())
	else:
		b.toggled.connect(func(_v): cb.call())
	return b


func _paper(parent: Control, r: Rect2, fill := Color("#fffaf0"), margin := 22) -> MarginContainer:
	var m := MarginContainer.new()
	m.position = r.position
	m.size = r.size
	for side in ["left", "right", "top", "bottom"]:
		m.add_theme_constant_override("margin_" + side, margin)
	_box(m, fill, Color(-1, 0, 0), 2.2, margin)
	parent.add_child(m)
	return m


func _clear_overlay() -> void:
	if overlay:
		overlay.queue_free()
	overlay = Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(overlay)


func _dim(a := 0.55) -> ColorRect:
	var d := ColorRect.new()
	d.color = Color(0.12, 0.08, 0.14, a)
	d.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(d)
	return d


var _menu_back := Callable()


## A column of widgets. Inside a paper panel at large text sizes it scrolls, so nothing falls off the screen.
func _vbox(parent: Control, sep := 12) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	if parent is MarginContainer and float(settings.get_value("text_scale")) > 1.01:
		var sc := ScrollContainer.new()
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		parent.add_child(sc)
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sc.add_child(v)
		return v
	parent.add_child(v)
	return v


func _hbox(parent: Control, sep := 12) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	parent.add_child(h)
	return h


func toast(t: String) -> void:
	if _toast == null:
		_toast = _label("", 22)
		_toast.position = Vector2(820, 84)
		_toast.size = Vector2(440, 60)
		_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_toast.add_theme_color_override("font_outline_color", Color("#fffaf0"))
		_toast.add_theme_constant_override("outline_size", 6)
		ui.add_child(_toast)
	_toast.text = t
	_toast_t = 3.0
	ui.move_child(_toast, -1)


# --- Title ------------------------------------------------------------------

func _title() -> void:
	mode = "title"
	if hud:
		hud.queue_free()
		hud = null
	state = WS.new()
	street.state = state
	street.ned_x = 520.0
	street.outfit = outfit
	dk_target = 0.0
	_clear_overlay()
	_dim(0.15)
	var p := _paper(overlay, Rect2(70, 60, 520, 600), Color("#fffaf0"), 30)
	var v := _vbox(p, 10)
	v.add_child(_label("Contrary Walk", 54, true))
	v.add_child(_label("Same walk. Every day. Until the pieces fit.", 24))
	var gap := Control.new(); gap.custom_minimum_size.y = 6; v.add_child(gap)
	var run = save.get("run", null)
	if run is Dictionary:
		v.add_child(_button("Continue the walk (day %d)" % int(run.get("day", 1)), _continue, 26, Color("#d6f0dc")))
	v.add_child(_button("New walk", _new_run, 26, Color("#d6f0dc") if not (run is Dictionary) else Color("#fff6e6")))
	v.add_child(_button("The Lost & Found Box  (%d Pebbles)" % gacha.balance("pebbles"), _gacha, 22, Color("#f6d9e4")))
	v.add_child(_button("Wardrobe", _wardrobe, 22))
	v.add_child(_button("Watch a ghost walk (the whole Row, pastel to dark)", _ghost, 18))
	v.add_child(_button("Settings", func(): _settings(_title), 22))
	v.add_child(_button("Credits and licences", _credits, 22))
	var best = save.get("best", null)
	if best is Dictionary:
		v.add_child(_label("Best walk: %s, %d of 5 truths, %d days." % [best.stamp, int(best.truths), int(best.days)], 18))
	v.add_child(_label("A Jam Jar by Artache · v%s · no timers, no money, odds always shown." % VERSION, 16, false, Color(_ink(), 0.7)))


var _ghost_t := 0.0


## Attract mode: Ned walks the whole Row on his own while the five truths land, one every two seconds.
func _ghost() -> void:
	mode = "ghost"
	_ghost_t = 0.0
	state = WS.new()
	state.day = 6
	street.state = state
	street.ned_x = S.HOME_X + 60.0
	street.cam_x = 0.0
	street.thought_seen = {}
	dk_target = 0.0
	K.dk = 0.0
	_clear_overlay()
	var l := _label("Ghost walk · any key or click to stop", 20, false, Color(_ink(), 0.8))
	l.autowrap_mode = TextServer.AUTOWRAP_OFF
	l.position = Vector2(20, 680)
	l.add_theme_color_override("font_outline_color", Color("#fffaf0"))
	l.add_theme_constant_override("outline_size", 6)
	overlay.add_child(l)


func _new_run() -> void:
	state = WS.new()
	street.state = state
	street.ned_x = S.HOME_X + 60.0
	street.cam_x = 0.0
	save["run"] = state.to_dict()
	_save()
	dk_target = 0.0
	_morning()


func _continue() -> void:
	state = WS.new()
	state.from_dict(save.run)
	_resume_dawn = true
	_pieces_at_dawn = int(save.run.get("dawn_pieces", state.pieces.size()))
	_truths_at_dawn = int(save.run.get("dawn_truths", state.truths.size()))
	street.state = state
	street.ned_x = S.HOME_X + 60.0
	dk_target = state.darkness()
	K.dk = dk_target
	_morning()


# --- The walk ---------------------------------------------------------------

var _resume_dawn := false
var _pieces_at_dawn := 0
var _truths_at_dawn := 0


func _morning() -> void:
	mode = "card"
	_new_today = 0
	if not _resume_dawn:
		_pieces_at_dawn = state.pieces.size()
		_truths_at_dawn = state.truths.size()
	_resume_dawn = false
	_clear_overlay()
	_dim(0.35)
	var p := _paper(overlay, Rect2(290, 150, 700, 380), Color("#fffaf0"), 34)
	var v := _vbox(p, 14)
	v.add_child(_label("Day %d" % state.day, 44, true))
	var line: String = S.MORNINGS[mini(state.truths.size(), S.MORNINGS.size() - 1)]
	v.add_child(_label(line, 26))
	if state.day == 1:
		v.add_child(_label("Walk with A/D or the arrows, or click where to go. E or click to talk. N opens the notebook. Go home to end the day.", 19, false, Color(_ink(), 0.75)))
	v.add_child(_button("Out of the gate", _close_to_walk, 26, Color("#d6f0dc")))


func _close_to_walk() -> void:
	mode = "walk"
	_clear_overlay()
	if hud == null:
		_build_hud()


func _build_hud() -> void:
	hud = Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(hud)
	ui.move_child(hud, 0)
	var top := _paper(hud, Rect2(16, 12, 1248, 58), Color(1, 0.98, 0.94, 0.92), 10)
	var h := _hbox(top, 18)
	var day := _label("", 26, true)
	day.name = "Day"
	day.custom_minimum_size.x = 120
	h.add_child(day)
	var info := _label("", 20)
	info.name = "Info"
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(info)
	var nb := _button("Notebook (N)", _notebook, 20, Color("#f6d9e4"))
	nb.name = "NB"
	h.add_child(nb)
	h.add_child(_button("Menu", _pause, 20))
	var prompt := _label("", 22)
	prompt.name = "Prompt"
	prompt.position = Vector2(340, 664)
	prompt.size = Vector2(600, 40)
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_color_override("font_outline_color", Color("#fffaf0"))
	prompt.add_theme_constant_override("outline_size", 6)
	hud.add_child(prompt)


func _refresh_hud() -> void:
	var day: Label = hud.find_child("Day", true, false)
	if day == null:
		return
	day.text = "Day %d" % state.day
	var info: Label = hud.find_child("Info", true, false)
	info.text = "%d pieces · %d of %d truths" % [state.pieces.size(), state.truths.size(), S.TRUTHS.size()]
	var nb: Button = hud.find_child("NB", true, false)
	var nag: bool = state.can_tie()
	var want := "Notebook (N)  ✱ something fits" if nag else "Notebook (N)"
	if nb.text != want:
		nb.text = want
	var prompt: Label = hud.find_child("Prompt", true, false)
	prompt.visible = mode == "walk"
	if street.near == "":
		prompt.text = ""
	elif S.PEOPLE.has(street.near):
		prompt.text = "E: talk to %s" % S.PEOPLE[street.near].name
	else:
		var lb: Dictionary = S.label(street.near, state.day)
		prompt.text = "E: %s (%s)" % [lb.verb, lb.name]


func _interact(id: String) -> void:
	if id == "home":
		_go_home()
		return
	if id == "hedge" and state.all_known():
		_hedge_choice()
		return
	var r: Dictionary = state.meet(id)
	if id == "hedge":
		r = {"say": [["ned", "Freshly dug earth under the chicken wire. Pudding was right. But I can't prove what's under there. Not yet. (%d of %d truths)" % [state.truths.size(), S.TRUTHS.size()]]], "piece": ""}
	_talk = {"who": id, "lines": r.say, "i": 0, "piece": r.piece}
	if r.piece != "":
		_new_today += 1
	_save_run()
	_show_talk()


func _show_talk() -> void:
	mode = "talk"
	_clear_overlay()
	var line: Array = _talk.lines[_talk.i]
	var speaker: String = line[0]
	var p := _paper(overlay, Rect2(60, 92, 1160, 220), Color("#fffaf0"), 20)
	var h := _hbox(p, 20)
	var por := Portrait.new()
	por.who = speaker
	por.custom_minimum_size = Vector2(170, 170)
	h.add_child(por)
	var v := _vbox(h, 6)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var nm: String = "Ned" if speaker == "ned" else S.PEOPLE[speaker].name
	_play("voice_" + speaker)
	v.add_child(_label(nm, 26, true))
	var txt := _label(line[1], 26)
	txt.custom_minimum_size.x = 900
	v.add_child(txt)
	if not settings.get_value("reduce_motion"):
		txt.visible_ratio = 0.0
		create_tween().tween_property(txt, "visible_ratio", 1.0, clampf(line[1].length() / 70.0, 0.3, 1.8))
	_talk["label"] = txt
	var more := _label("click or E ▸", 18, false, Color(_ink(), 0.6))
	more.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.add_child(more)
	var catcher := Control.new()
	catcher.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	catcher.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			_talk_next())
	overlay.add_child(catcher)


func _talk_next() -> void:
	var txt: Label = _talk.get("label")
	if txt and txt.visible_ratio < 1.0:
		txt.visible_ratio = 1.0
		return
	_talk.i += 1
	if _talk.i < _talk.lines.size():
		_show_talk()
		return
	_close_to_walk()
	if _talk.piece != "":
		_play("note")
		if state.pieces.size() == 1:
			toast("✎ First piece in the notebook. Press N to read it.")
		elif state.can_tie() and state.truths.is_empty():
			toast("✎ Something doesn't add up. Open the notebook (N) and tie two pieces.")
		else:
			toast("✎ Into the notebook: %s" % S.PIECES[_talk.piece].who)


class Portrait extends Control:
	const F2 := preload("res://scripts/figures.gd")
	const K2 := preload("res://scripts/sketch.gd")
	var who := "ned"
	var outfit := {}
	var full := false
	func _ready() -> void:
		add_to_group("sketch")
		clip_contents = true
	func _draw() -> void:
		K2.rect(self, Rect2(Vector2(4, 4), size - Vector2(8, 8)), K2.c("sky_low"), K2.c("ink"), 2.0, 5)
		var k := 1.9 if who != "bea" else 2.4
		if full:
			F2.person(self, who, Vector2(size.x * 0.5, size.y - 40.0), 3.2, 0.0, 1, outfit, 9)
			if outfit.get("pal", "") != "":
				F2.dog(self, Vector2(size.x * 0.5 - 90.0, size.y - 36.0), 1.6, 1, 0.0, Color("#f4e2c8"), 777)
			return
		F2.person(self, who, Vector2(size.x * 0.5, minf(size.y * 0.42, 90.0) + 108.0 * k * F2.LOOK[who].h), k, 0.0, 1, outfit, 9)


func _go_home() -> void:
	mode = "card"
	_clear_overlay()
	_dim(0.35)
	var p := _paper(overlay, Rect2(340, 210, 600, 280), Color("#fffaf0"), 30)
	var v := _vbox(p, 14)
	v.add_child(_label("Home", 40, true))
	var unseen := 0
	for id in S.PEOPLE:
		if S.present(id, state.truths) and not state.talked_today.has(id):
			unseen += 1
	var t := "Go in and end day %d?" % state.day
	if unseen > 0:
		t += " You haven't seen %d of the neighbours today." % unseen
	v.add_child(_label(t, 24))
	var h := _hbox(v, 16)
	h.add_child(_button("Go in", _evening, 24, Color("#d6f0dc")))
	h.add_child(_button("Keep walking", _close_to_walk, 24))


func _evening() -> void:
	_play("door")
	var day: int = state.day
	var new_pieces: Array = state.pieces.slice(_pieces_at_dawn)
	var new_truths: Array = state.truths.slice(_truths_at_dawn)
	state.end_day()
	_save_run()
	mode = "card"
	_clear_overlay()
	_dim(0.5)
	var p := _paper(overlay, Rect2(240, 70, 800, 580), Color("#fbf3e2").lerp(Color("#cfc4b4"), K.dk * 0.5), 34)
	var v := _vbox(p, 10)
	v.add_child(_label("Evening, day %d" % day, 40, true))
	if new_pieces.is_empty() and new_truths.is_empty():
		v.add_child(_label(["Walked. Came home. Nothing new. That's the Row for you.", "Nothing new today. Which is its own kind of new, lately.", "Nothing new. I keep looking anyway."][mini(state.truths.size() / 2, 2)], 24))
	for pid in new_pieces.slice(0, 6):
		var txt: String = S.PIECES[pid].text
		if txt.length() > 90:
			txt = txt.substr(0, 88) + "..."
		v.add_child(_label("· %s: %s" % [S.PIECES[pid].who, txt], 20))
	if new_pieces.size() > 6:
		v.add_child(_label("...and %d more in the notebook." % (new_pieces.size() - 6), 20))
	for tid in new_truths:
		v.add_child(_label("Today I found out: %s." % S.truth(tid).title, 22, false, Color("#c2243b")))
	var sp := Control.new(); sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	v.add_child(_button("Sleep", _morning, 24, Color("#d6f0dc")))


func _save_run() -> void:
	save["run"] = state.to_dict()
	save.run["dawn_pieces"] = _pieces_at_dawn
	save.run["dawn_truths"] = _truths_at_dawn
	_save()


# --- Notebook ---------------------------------------------------------------

func _notebook() -> void:
	mode = "notebook"
	_selected = []
	_cards = {}
	_clear_overlay()
	_dim(0.45)
	var cork := _paper(overlay, Rect2(30, 30, 1220, 660), Color("#e8cfae").lerp(Color("#4a3a30"), K.dk * 0.7), 22)
	var h := _hbox(cork, 20)
	var left := _vbox(h, 8)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_child(_label("Ned's notebook", 36, true))
	left.add_child(_label("Pick two pieces and tie them with red string. Wrong ties cost nothing.", 20))
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(sc)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	sc.add_child(grid)
	if state.pieces.is_empty():
		var none := _label("Nothing yet. Talk to people; read the board.", 22)
		none.custom_minimum_size.x = 780
		grid.add_child(none)
	for pid in state.pieces:
		var pc: Dictionary = S.PIECES[pid]
		var used := false
		for tid in state.truths:
			for pair in S.truth(tid).pairs:
				if pair.has(pid):
					used = true
		var b := _button("", func(): _pick(pid), 17, Color("#fffaf0") if not used else Color("#e6e0ea"), true)
		b.custom_minimum_size = Vector2(262, 150.0 * float(settings.get_value("text_scale")) ** 2)
		b.clip_text = false
		var v := VBoxContainer.new()
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		v.offset_left = 12; v.offset_right = -12; v.offset_top = 8; v.offset_bottom = -8
		b.add_child(v)
		var who := _label(pc.who + ("  (tied)" if used else ""), 18, true)
		who.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(who)
		var tx := _label(pc.text, 16)
		tx.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(tx)
		grid.add_child(b)
		_cards[pid] = b
	var right := _vbox(h, 10)
	right.custom_minimum_size.x = 330
	right.add_child(_label("Truths", 32, true))
	for tid in state.truths:
		var t: Dictionary = S.truth(tid)
		var tp := PanelContainer.new()
		var em := StyleBoxEmpty.new()
		em.set_content_margin_all(10)
		tp.add_theme_stylebox_override("panel", em)
		_box(tp, Color("#3a2c42"), Color("#1a1420"), 2.0, 10)
		var tl := _label("· " + t.title, 19, false, Color("#f6d9e4"))
		tl.custom_minimum_size.x = 300
		tp.add_child(tl)
		right.add_child(tp)
	if state.truths.size() < S.TRUTHS.size():
		right.add_child(_label("%d still hidden." % (S.TRUTHS.size() - state.truths.size()), 18))
	var tie := _button("Tie them together", _tie, 24, Color("#f6c3cc"))
	tie.name = "Tie"
	tie.disabled = true
	right.add_child(tie)
	right.add_child(_button("Mull it over (hint)", func(): toast(state.hint()), 20))
	var sp := Control.new(); sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(sp)
	right.add_child(_button("Close (N)", _close_to_walk, 22))
	var string_layer := RedString.new()
	string_layer.main = self
	overlay.add_child(string_layer)


func _pick(pid: String) -> void:
	if _selected.has(pid):
		_selected.erase(pid)
	else:
		_selected.append(pid)
		if _selected.size() > 2:
			var old: String = _selected.pop_front()
			_cards[old].set_pressed_no_signal(false)
	for id in _cards:
		_cards[id].set_pressed_no_signal(_selected.has(id))
		_cards[id].get_child(0).queue_redraw()
	var tie: Button = overlay.find_child("Tie", true, false)
	if tie:
		tie.disabled = _selected.size() != 2
	get_tree().call_group("redstring", "queue_redraw")


func _tie() -> void:
	if _selected.size() != 2:
		return
	var t: Dictionary = state.tie(_selected[0], _selected[1])
	_save_run()
	if t.is_empty():
		_play("wrong")
		toast(S.WRONG[(state.wrong_ties + _selected[0].length()) % S.WRONG.size()])
		return
	_play("truth")
	_truth_card(t)


class RedString extends Control:
	const K2 := preload("res://scripts/sketch.gd")
	var main
	func _ready() -> void:
		add_to_group("redstring")
		add_to_group("sketch")
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	func _draw() -> void:
		if main._selected.size() < 1:
			return
		var pts := []
		for id in main._selected:
			var c: Control = main._cards.get(id)
			if c and c.is_visible_in_tree():
				var gr: Rect2 = c.get_global_rect()
				pts.append(Vector2(gr.get_center().x, gr.position.y + 12) - get_global_rect().position)
		for p in pts:
			draw_circle(p, 7.0, Color("#c2243b"))
			draw_circle(p, 3.0, Color("#ffffff"))
		if pts.size() == 2:
			var mid: Vector2 = (pts[0] + pts[1]) * 0.5 + Vector2(0, 40)
			var curve := PackedVector2Array()
			for i in 21:
				var t := i / 20.0
				curve.append(pts[0].lerp(mid, t).lerp(mid.lerp(pts[1], t), t))
			draw_polyline(curve, Color("#c2243b"), 3.0, true)


func _truth_card(t: Dictionary) -> void:
	mode = "truth"
	_clear_overlay()
	_dim(0.7)
	var p := _paper(overlay, Rect2(240, 140, 800, 420), Color("#2e2236"), 36)
	var v := _vbox(p, 16)
	v.add_child(_label("Truth %d of %d" % [state.truths.size(), S.TRUTHS.size()], 22, false, Color("#d9c3d9")))
	v.add_child(_label(t.title, 40, true, Color("#f6d9e4")))
	v.add_child(_label(t.text, 26, false, Color("#fff4ea")))
	v.add_child(_label("The Row looks different now.", 20, false, Color("#c9b0c9")))
	v.add_child(_button("Back to the notebook", func(): _notebook(), 22, Color("#f6d9e4")))
	dk_target = state.darkness()


# --- Ending -----------------------------------------------------------------

func _hedge_choice() -> void:
	mode = "card"
	_clear_overlay()
	_dim(0.7)
	var p := _paper(overlay, Rect2(220, 110, 840, 500), Color("#2e2236"), 36)
	var v := _vbox(p, 14)
	v.add_child(_label("No. 9's back hedge", 40, true, Color("#f6d9e4")))
	v.add_child(_label("Freshly dug earth under the chicken wire. Pudding was right. Ned knows enough now. He has known for a few days.", 24, false, Color("#fff4ea")))
	v.add_child(_label("What does he do with it?", 24, false, Color("#fff4ea")))
	v.add_child(_button("Write it all down and post it to the police in town", func(): _end("tell"), 22, Color("#d6f0dc")))
	v.add_child(_button("Pin every piece to the Committee noticeboard, for the whole Row", func(): _end("pin"), 22, Color("#fbe7b5")))
	v.add_child(_button("Put the notebook in a drawer and keep walking", func(): _end("walk"), 22, Color("#f6d9e4")))
	v.add_child(_button("Not yet", _close_to_walk, 20))


func _end(which: String) -> void:
	state.ending = which
	mode = "card"
	var e: Dictionary = S.ENDINGS[which]
	dk_target = 0.0 if which == "walk" else 0.35
	_clear_overlay()
	_dim(0.6)
	var p := _paper(overlay, Rect2(200, 70, 880, 580), Color("#fffaf0"), 36)
	var v := _vbox(p, 14)
	var stamp := _label(e.stamp, 44, true, Color("#c2243b"))
	stamp.rotation = -0.03
	v.add_child(stamp)
	for l in e.lines:
		v.add_child(_label(l, 23))
	v.add_child(_button("See how the walk went", _result, 22, Color("#d6f0dc")))


func _result() -> void:
	var earned: Dictionary = state.pebbles_earned()
	gacha.add_resource("pebbles", earned.amount)
	var e: Dictionary = S.ENDINGS[state.ending]
	var best = save.get("best", null)
	if not (best is Dictionary) or state.truths.size() > int(best.truths) or (state.truths.size() == int(best.truths) and state.day < int(best.days)):
		save["best"] = {"stamp": e.stamp, "truths": state.truths.size(), "days": state.day}
	save.erase("run")
	_save()
	mode = "card"
	_clear_overlay()
	_dim(0.4)
	var p := _paper(overlay, Rect2(260, 90, 760, 540), Color("#fffaf0"), 34)
	var v := _vbox(p, 12)
	v.add_child(_label(e.stamp, 44, true, Color("#c2243b")))
	v.add_child(_label("%d days on the Row · %d of %d truths · %d threads cut" % [state.day, state.truths.size(), S.TRUTHS.size(), state.wrong_ties], 24))
	v.add_child(_label("+%d Pebbles (%s)" % [earned.amount, earned.why], 22))
	v.add_child(_label("Pebbles open the Lost & Found Box at the Committee Hall. Everything in it is cosmetic.", 18, false, Color(_ink(), 0.75)))
	var card := "Contrary Walk · %s · %d days · %d/5 truths · %d threads cut" % [e.stamp, state.day, state.truths.size(), state.wrong_ties]
	v.add_child(_button("Copy result card", func(): DisplayServer.clipboard_set(card); toast("Copied."), 20))
	v.add_child(_button("Back to the title", _title, 24, Color("#d6f0dc")))


# --- Menus ------------------------------------------------------------------

func _pause() -> void:
	mode = "pause"
	_clear_overlay()
	_dim(0.4)
	var p := _paper(overlay, Rect2(440, 160, 400, 380), Color("#fffaf0"), 30)
	var v := _vbox(p, 12)
	v.add_child(_label("Paused", 40, true))
	v.add_child(_button("Back to the walk", _close_to_walk, 22, Color("#d6f0dc")))
	v.add_child(_button("Notebook", _notebook, 22))
	v.add_child(_button("Settings", func(): _settings(_pause), 22))
	v.add_child(_button("Save and go to the title", func(): _save_run(); _title(), 22))


func _settings(back: Callable) -> void:
	mode = "menu"
	_menu_back = back
	_clear_overlay()
	_dim(0.45)
	var p := _paper(overlay, Rect2(340, 90, 600, 540), Color("#fffaf0"), 30)
	var v := _vbox(p, 10)
	v.add_child(_label("Settings", 40, true))
	var ts := _hbox(v)
	ts.add_child(_label("Text size", 22))
	for f in [1.0, 1.25, 1.5]:
		ts.add_child(_button("%d%%" % int(f * 100), func(): settings.set_value("text_scale", f); _settings(back), 20,
			Color("#d6f0dc") if is_equal_approx(settings.get_value("text_scale"), f) else Color("#fff6e6")))
	for key in [["reduce_motion", "Reduce motion (no line boil, no sliding)"], ["high_contrast", "High contrast ink"]]:
		var on: bool = settings.get_value(key[0])
		v.add_child(_button(("☑ " if on else "☐ ") + key[1], func(): settings.set_value(key[0], not settings.get_value(key[0])); _settings(back), 20))
	for key in [["master_volume", "Volume"], ["music_volume", "Music"]]:
		var h := _hbox(v)
		h.add_child(_label(key[1], 22))
		var sl := HSlider.new()
		sl.min_value = 0.0; sl.max_value = 1.0; sl.step = 0.05
		sl.value = settings.get_value(key[0])
		sl.custom_minimum_size.x = 300
		sl.value_changed.connect(func(x): settings.set_value(key[0], x))
		h.add_child(sl)
	v.add_child(_label("☑ Odds always shown (not a setting: Artache always prints odds)", 18, false, Color(_ink(), 0.7)))
	v.add_child(_label("Days are walks, not real days. Nothing here reads the clock.", 18, false, Color(_ink(), 0.7)))
	v.add_child(_button("Back", back, 22, Color("#d6f0dc")))


func _credits() -> void:
	mode = "menu"
	_menu_back = _title
	_clear_overlay()
	_dim(0.45)
	var p := _paper(overlay, Rect2(240, 80, 800, 560), Color("#fffaf0"), 30)
	var v := _vbox(p, 10)
	v.add_child(_label("Credits and licences", 36, true))
	for l in [
		"A Jam Jar by Artache. Design, words and code: Claude for Artache, directed by Nero.",
		"Everything you see is drawn in code, by hand-drawn rules: no image files, no AI images.",
		"Music and sounds: made in code for this game (studio-owned).",
		"Fonts: Patrick Hand by Patrick Wagesreiter, Gloria Hallelujah by Kimberly Geswein. SIL Open Font License 1.1.",
		"Engine: Godot 4.5.1 (MIT).",
		"The Lost & Found Box is a free parody gacha: cosmetic only, odds printed, every item can be taken directly, no money, ever.",
		"Linden Row and everyone on it are made up."]:
		v.add_child(_label(l, 20))
	v.add_child(_button("Back", _title, 22, Color("#d6f0dc")))


func _wardrobe() -> void:
	mode = "menu"
	_menu_back = _title
	_clear_overlay()
	_dim(0.45)
	var p := _paper(overlay, Rect2(200, 70, 880, 580), Color("#fffaf0"), 30)
	var h := _hbox(p, 24)
	var por := Portrait.new()
	por.who = "ned"
	por.outfit = outfit
	por.full = true
	por.custom_minimum_size = Vector2(300, 500)
	h.add_child(por)
	var v := _vbox(h, 10)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(_label("Wardrobe", 40, true))
	v.add_child(_label("Things from the Lost & Found Box. Looks only: nobody on the Row says anything different.", 18))
	for slot in [["hat", "Hat"], ["neck", "Neck"], ["hand", "In hand"], ["pal", "Company"]]:
		var hh := _hbox(v, 8)
		var cur: String = outfit.get(slot[0], "")
		var nm := "Ned's own" if slot[0] == "hat" else "Nothing"
		for it in B.names_in(slot[0]):
			if it.id == cur:
				nm = it.name
		var opts := [""]
		for it in B.names_in(slot[0]):
			if gacha.owns(it.id):
				opts.append(it.id)
		hh.add_child(_label(slot[1] + ":", 22))
		var lab := _label(nm, 22)
		lab.custom_minimum_size.x = 300
		hh.add_child(lab)
		var nxt := _button("Change ▸", func():
			var i := opts.find(outfit.get(slot[0], ""))
			outfit[slot[0]] = opts[(i + 1) % opts.size()]
			_save()
			_wardrobe(), 18)
		nxt.disabled = opts.size() < 2
		hh.add_child(nxt)
	var owned := 0
	for it in B.ITEMS:
		if gacha.owns(it.id):
			owned += 1
	v.add_child(_label("%d of %d found." % [owned, B.ITEMS.size()], 18))
	v.add_child(_button("Back", _title, 22, Color("#d6f0dc")))


# --- Gacha ------------------------------------------------------------------

func _gacha() -> void:
	mode = "gacha"
	_clear_overlay()
	var vp := SubViewport.new()
	vp.size = Vector2i(1280, 768)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var stall := Node2D.new()
	stall.set_script(preload("res://scripts/stall.gd"))
	stall.set_meta("font", body_font)
	stall.add_to_group("sketch")
	vp.add_child(stall)
	overlay.add_child(vp)
	var theme = preload("res://addons/jj_kit/jj_gacha_theme.gd").from_folder("res://assets/ui", {
		"fonts": {"title": title_font, "body": body_font, "accent": body_font},
		"colors": {"ink": Color("#3a2c42"), "bone": Color("#fff6e6"), "velvet": Color("#4a3b5c"), "blood": Color("#e0506a"),
			"spectre": Color("#f6d9e4"), "gold": Color("#f2b880"),
			"rarity": {"common": Color("#cdeedd"), "rare": Color("#cde4f4"), "epic": Color("#d9ccf1"), "legend": Color("#fbe7b5")}},
		"lines": {"rummage": ["Mrs. Dabney rummages. \"Lost, found, lost again.\"", "\"Everything in here belonged to someone who moved away.\"", "\"Don't read the name tapes, dear.\""],
			"legend": "\"Nobody's come back for him. Nobody comes back for anything here.\""},
		"sign": stall.SIGN,
	})
	theme["banner"] = vp.get_texture()
	var panel = preload("res://addons/jj_kit/jj_gacha_panel.gd").new()
	panel.setup(gacha, settings, {}, {"pebbles": "Pebbles", "lumens": "Lumens"}, theme)
	overlay.add_child(panel)
	panel.closed.connect(func(): _save(); _title())
