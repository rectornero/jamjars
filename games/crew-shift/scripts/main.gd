extends Control
## Contrary Quest: Crew Shift. Screens: title, the night (ship + crew), Laura's log, morning, voyage end,
## settings, credits, how to play, and the two free stalls from the JJ kit.

const D := preload("res://scripts/data.gd")
const R := preload("res://scripts/rules.gd")
const Banners := preload("res://scripts/banners.gd")
const G := preload("res://addons/jj_kit/jj_gacha.gd")
const W := preload("res://addons/jj_kit/jj_lumens_stub.gd")
const S := preload("res://addons/jj_kit/jj_settings.gd")
const GachaPanel := preload("res://addons/jj_kit/jj_gacha_panel.gd")
const GachaTheme := preload("res://addons/jj_kit/jj_gacha_theme.gd")

const SAVE_PATH := "user://crew_shift_save.json"

const NIGHT := Color("#1b1530")
const NIGHT2 := Color("#2a2147")
const CREAM := Color("#f6ead2")
const PAPER := Color("#efe0c2")
const INK := Color("#2a1f3a")
const INK_SOFT := Color("#5d4f70")
const GOLD := Color("#e8b04a")
const GOLD_DEEP := Color("#a8711c")
const CORAL := Color("#e0705a")
const MINT := Color("#8fc6a0")
const MINT_DEEP := Color("#3f7d55")
const LILAC := Color("#b79ad8")

## Where each room sits on the ship cut-away (1280x720 screen).
const RECTS := {
	"bridge": Rect2(16, 58, 820, 150),
	"galley": Rect2(16, 214, 270, 190),
	"bunks": Rect2(291, 214, 270, 190),
	"hold": Rect2(566, 214, 270, 190),
	"engine": Rect2(16, 410, 407, 190),
	"pumphouse": Rect2(429, 410, 407, 190),
}

var settings
var gacha
var st := {}
var placement := {}
var selected := ""
var hovered := ""
var night := {}
var preview := {}
var snapshot := {}
var shot_mode := false

var f_title: Font
var f_body: Font
var f_hand: Font
var layer_bg: TextureRect
var layer_ui: Control
var layer_over: Control
var music: AudioStreamPlayer
var sfx: AudioStreamPlayer
var _tex_cache := {}
var _detail_box: VBoxContainer
var _ring_btn: Button
var _room_nodes := {}
var _ringing := false
var _log_next: Button
var _overlay_closable := false


func _ready() -> void:
	f_title = _font("res://assets/fonts/Oxanium.ttf", 700)
	f_body = _font("res://assets/fonts/Nunito.ttf", 600)
	f_hand = _font("res://assets/fonts/Caveat.ttf", 700)
	settings = S.new()
	settings.path = "user://crew_shift_settings.cfg"
	settings.load_settings()
	_load()
	_make_gacha()
	layer_bg = TextureRect.new()
	layer_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	layer_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(_full(layer_bg))
	layer_ui = Control.new()
	add_child(_full(layer_ui))
	layer_over = Control.new()
	add_child(_full(layer_over))
	layer_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer_ui.mouse_filter = Control.MOUSE_FILTER_PASS
	music = AudioStreamPlayer.new()
	add_child(music)
	sfx = AudioStreamPlayer.new()
	add_child(sfx)
	settings.changed.connect(_apply_volume)
	_apply_volume()
	RenderingServer.set_default_clear_color(NIGHT)
	show_title()


# --- Save ----------------------------------------------------------------------------

func _new_save() -> Dictionary:
	return {"mode": "", "index": 0, "tired": {}, "carry": {}, "stars": [], "laughs": 0, "free_seed": 0,
		"week": 1, "best_week": 0, "weeks_done": 0, "free_best": 0, "gacha": {}, "placement": {}, "seen_help": false, "notebook": {}}


func _load() -> void:
	st = _new_save()
	if FileAccess.file_exists(SAVE_PATH):
		var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
		if d is Dictionary:
			for k in d:
				st[k] = d[k]
	st.index = int(st.index)
	st.laughs = int(st.laughs)


func _save() -> void:
	if gacha:
		st.gacha = gacha.to_dict()
	st.placement = placement
	if shot_mode:
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(st))


func _make_gacha() -> void:
	gacha = G.new(7310 + int(st.get("free_seed", 0)))
	gacha.wallet = W.open("crew-shift")
	for b in Banners.banners():
		gacha.add_banner(b)
	gacha.from_dict(st.get("gacha", {}))


# --- Audio ----------------------------------------------------------------------------

func _apply_volume() -> void:
	var mv: float = settings.get_value("master_volume")
	var mu: float = settings.get_value("music_volume")
	music.volume_db = linear_to_db(maxf(0.001, mv * mu * 0.8))
	sfx.volume_db = linear_to_db(maxf(0.001, mv * 0.9))


var _music_path := ""

func _play_music(path: String) -> void:
	if shot_mode or (path == _music_path and music.playing):
		return
	_music_path = path
	var s = load(path)
	if s is AudioStreamOggVorbis:
		s.loop = true
	music.stream = s
	music.play()


func _sfx(name: String) -> void:
	if shot_mode:
		return
	sfx.stream = load("res://assets/audio/" + name)
	sfx.play()


# --- Builders -------------------------------------------------------------------------

func _font(path: String, w: int) -> Font:
	var base: FontFile = load(path)
	# None of the three fonts has ★ ☆ ✓ ☺ ⚠; the web build has no system fallback, so carry our own.
	var sym: FontFile = load("res://assets/fonts/SymbolsDejaVu.ttf")
	if not sym in base.fallbacks:
		base.fallbacks = base.fallbacks + [sym]
	var fv := FontVariation.new()
	fv.base_font = base
	fv.fallbacks = [sym]
	fv.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): w}
	return fv


func _tex(path: String) -> Texture2D:
	if not _tex_cache.has(path):
		_tex_cache[path] = load(path)
	return _tex_cache[path]


func _full(c: Control) -> Control:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c


func _clear(n: Node) -> void:
	for c in n.get_children():
		c.queue_free()


func _fs(base: int) -> int:
	return settings.font_size(base)


func _hc() -> bool:
	return settings.get_value("high_contrast")


func _reduced() -> bool:
	return settings.get_value("reduce_motion") or shot_mode


func _label(t: String, size := 16, font: Font = null, col := CREAM) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font if font else f_body)
	l.add_theme_font_size_override("font_size", _fs(size))
	l.add_theme_color_override("font_color", col)
	return l


func _outlined(l: Label, w := 5) -> Label:
	l.add_theme_color_override("font_outline_color", NIGHT)
	l.add_theme_constant_override("outline_size", w)
	return l


func _box(bg: Color, border: Color, bw := 2, radius := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s


func _panel(bg := Color(NIGHT, 0.92), border := GOLD) -> PanelContainer:
	var p := PanelContainer.new()
	if _hc():
		bg = Color(bg, 1.0)
	p.add_theme_stylebox_override("panel", _box(bg, border))
	return p


func _button(t: String, cb: Callable, kind := "", size := 18) -> Button:
	var b := Button.new()
	b.text = t
	b.add_theme_font_override("font", f_title)
	b.add_theme_font_size_override("font_size", _fs(size))
	var bg := NIGHT2
	var fg := CREAM
	var br := Color(GOLD, 0.7)
	if kind == "primary":
		bg = GOLD
		fg = INK
		br = GOLD_DEEP
	elif kind == "quiet":
		bg = Color(NIGHT, 0.6)
		br = Color(CREAM, 0.3)
	var n := _box(bg, br, 2, 8)
	var h := _box(bg.lightened(0.12), CREAM, 2, 8)
	var p := _box(bg.darkened(0.15), br, 2, 8)
	var d := _box(Color(bg, 0.4), Color(br, 0.4), 2, 8)
	for s in [n, h, p, d]:
		s.content_margin_left = 16
		s.content_margin_right = 16
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("focus", h)
	b.add_theme_stylebox_override("disabled", d)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, fg)
	b.add_theme_color_override("font_disabled_color", Color(fg, 0.45))
	b.pressed.connect(func():
		_sfx("b_select.wav")
		cb.call())
	return b


func _head(c: String, px: int) -> TextureRect:
	var t := TextureRect.new()
	t.texture = _tex("res://assets/crew/%s.png" % c)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	t.custom_minimum_size = Vector2(px, px)
	t.size = Vector2(px, px)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


func _dim(alpha := 0.82) -> ColorRect:
	var c := ColorRect.new()
	c.color = Color(NIGHT, alpha)
	_full(c)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	return c


func _center_box(parent: Control, w: int) -> VBoxContainer:
	var cc := CenterContainer.new()
	parent.add_child(_full(cc))
	var p := _panel(Color(NIGHT, 0.96), GOLD)
	p.custom_minimum_size.x = w
	cc.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	return v


func _toast(text: String, secs := 2.6) -> void:
	var p := _panel(Color(NIGHT, 0.95), GOLD)
	var l := _label(text, 17)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 520
	p.add_child(l)
	p.position = Vector2(200, 60)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.set_meta("toast", true)
	layer_over.add_child(p)
	var tw := create_tween()
	tw.tween_interval(secs)
	tw.tween_property(p, "modulate:a", 0.0, 0.4)
	tw.tween_callback(p.queue_free)


func _stars_text(n: int, of := 3) -> String:
	return "★".repeat(n) + "☆".repeat(maxi(0, of - n))


# --- Title ----------------------------------------------------------------------------

func show_title() -> void:
	_clear(layer_ui)
	_clear(layer_over)
	layer_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer_bg.texture = _tex("res://assets/rooms/galley.jpg")
	layer_bg.modulate = Color(0.55, 0.5, 0.65)
	_play_music("res://assets/audio/music_home.ogg")
	# Two crew busts lean in from the sides.
	var lb := TextureRect.new()
	lb.texture = _tex("res://assets/busts/laura.png")
	lb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	lb.position = Vector2(-30, 120)
	lb.size = Vector2(400, 600)
	lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer_ui.add_child(lb)
	var mb := TextureRect.new()
	mb.texture = _tex("res://assets/busts/mara.png")
	mb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	mb.flip_h = true
	mb.position = Vector2(910, 120)
	mb.size = Vector2(400, 600)
	mb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer_ui.add_child(mb)

	var v := VBoxContainer.new()
	v.position = Vector2(390, 70)
	v.size = Vector2(500, 600)
	v.add_theme_constant_override("separation", 10)
	layer_ui.add_child(v)
	var k := _outlined(_label("CONTRARY QUEST", 22, f_title, GOLD), 6)
	k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(k)
	var t := _outlined(_label("Crew Shift", 76, f_title, CREAM), 12)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var sub := _outlined(_label("Ten crew. Five jobs. One ship that won't run itself.", 18, f_body, CREAM), 5)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	var sp := Control.new()
	sp.custom_minimum_size.y = 14
	v.add_child(sp)
	var mid: bool = st.mode == "week" and st.index > 0 and st.index < 7
	if mid:
		v.add_child(_button("Continue %s: night %d of 7" % [_week_name(), st.index + 1], func(): start_week(false), "primary", 20))
	var wrow := HBoxContainer.new()
	wrow.add_theme_constant_override("separation", 8)
	wrow.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(wrow)
	var w1 := _button("The Week to Sonnet", func(): start_week(true, 1), "" if mid else "primary", 18)
	w1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wrow.add_child(w1)
	var w2 := _button("The Week Home", func(): start_week(true, 2), "" if mid else "primary", 18)
	w2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	w2.tooltip_text = "Seven new nights back from Sonnet. Open from the start; harder than the way out."
	wrow.add_child(w2)
	var free_txt := "Free Shift (endless)"
	if st.mode == "free":
		free_txt = "Continue Free Shift: night %d" % (st.index + 1)
	v.add_child(_button(free_txt, func(): start_free(st.mode != "free"), "", 18))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(row)
	row.add_child(_button("Lost Property", func(): show_gacha(show_title), "", 16))
	row.add_child(_button("Notebook %d/%d" % [_notebook_count(), D.NOTEBOOK.size()], func(): show_notebook(), "", 16))
	row.add_child(_button("How to play", func(): show_help(), "", 16))
	row.add_child(_button("Settings", func(): show_settings(), "", 16))
	row.add_child(_button("Credits", func(): show_credits(), "", 16))
	var info := "Best week: %s   Weeks sailed: %d   Shift Chits: %d" % [
		("%d ★" % int(st.best_week)) if int(st.weeks_done) > 0 else "none yet", int(st.weeks_done), gacha.balance("chits")]
	var il := _outlined(_label(info, 15, f_body, CREAM), 4)
	il.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(il)
	var foot := _outlined(_label("A Jam Jar by Artache. No timers. Nights are turns; take as long as you like.", 13, f_body, Color(CREAM, 0.8)), 4)
	foot.position = Vector2(0, 690)
	foot.size = Vector2(1280, 24)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer_ui.add_child(foot)


# --- Runs -----------------------------------------------------------------------------

func _week_nights() -> Array:
	return D.NIGHTS_HOME if int(st.get("week", 1)) == 2 else D.NIGHTS


func _week_name() -> String:
	return "The Week Home" if int(st.get("week", 1)) == 2 else "The Week to Sonnet"


func start_week(fresh: bool, week := 0) -> void:
	if week != 0 and week != int(st.get("week", 1)):
		fresh = true
	if week != 0:
		st.week = week
	if fresh or st.mode != "week":
		st.mode = "week"
		st.index = 0
		st.tired = {}
		st.carry = {}
		st.stars = []
		st.laughs = 0
		placement = {}
	else:
		placement = st.get("placement", {}).duplicate()
	_begin_night(not fresh)


func start_free(fresh: bool) -> void:
	if fresh or st.mode != "free":
		st.mode = "free"
		st.index = 0
		st.tired = {}
		st.carry = {}
		st.stars = []
		st.laughs = 0
		st.free_seed = randi() % 9000 + 1000 if not shot_mode else 1234
		placement = {}
	else:
		placement = st.get("placement", {}).duplicate()
	_begin_night(not fresh)


func _night_for(index: int) -> Dictionary:
	var n: Dictionary
	if st.mode == "week":
		n = _week_nights()[index].duplicate(true)
		n["wish"] = (D.WISHES_HOME if int(st.get("week", 1)) == 2 else D.WISHES)[index]
		n["n"] = index
	else:
		n = R.free_night(int(st.free_seed), index)
	for r in st.carry:
		n.needs[r] = int(n.needs.get(r, 0)) + int(st.carry[r])
	n["tired"] = st.tired.duplicate()
	n["n"] = index
	n["order"] = st.get("order", "")
	return n


func _begin_night(keep_order := false) -> void:
	if not keep_order:
		st.order = ""
	night = _night_for(int(st.index))
	snapshot = {"index": st.index, "tired": st.tired.duplicate(), "carry": st.carry.duplicate(),
		"stars": st.stars.duplicate(), "laughs": st.laughs, "chits": gacha.balance("chits")}
	# Keep only valid spots.
	var p := {}
	for c in placement:
		if c in D.CREW and placement[c] in D.ROOMS and R.can_place(p, c, placement[c]):
			p[c] = placement[c]
	placement = p
	selected = ""
	_save()
	show_night()
	if not st.get("seen_help", false) and st.mode == "week" and st.index == 0 and not shot_mode:
		st.seen_help = true
		_save()
		show_help()


# --- The night ------------------------------------------------------------------------

func show_night() -> void:
	_clear(layer_ui)
	_clear(layer_over)
	layer_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer_bg.texture = null
	_play_music("res://assets/audio/music_lantern.ogg")
	_refresh()


func _refresh() -> void:
	for c in layer_ui.get_children():
		c.queue_free()
	preview = R.resolve(placement, night)
	_build_top()
	_build_hull()
	for r in D.ROOMS:
		_build_room(r)
	_build_roster()
	_build_bottom()


func _build_top() -> void:
	var bar := HBoxContainer.new()
	bar.position = Vector2(16, 8)
	bar.size = Vector2(1248, 42)
	bar.add_theme_constant_override("separation", 12)
	layer_ui.add_child(bar)
	var title := ""
	if st.mode == "week":
		title = "%s · night %d of 7 · %s" % [_week_name().trim_prefix("The "), st.index + 1, night.title]
	else:
		title = "Free Shift · night %d · %s · code %d" % [st.index + 1, night.title, int(st.free_seed)]
	bar.add_child(_label(title, 22, f_title, CREAM))
	if night.get("twist", "") != "":
		var tw: Dictionary = D.TWISTS[night.twist]
		var chip := _panel(Color(CORAL, 0.25), CORAL)
		chip.add_child(_label("⚠ " + tw.name, 15, f_title, CREAM))
		chip.tooltip_text = tw.text
		bar.add_child(chip)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(sp)
	var total := 0
	for s in st.stars:
		total += int(s)
	if not st.stars.is_empty():
		bar.add_child(_label("%d ★ so far" % total, 17, f_title, GOLD))
	bar.add_child(_label("%d Shift Chits" % gacha.balance("chits"), 17, f_title, MINT))
	bar.add_child(_button("Lost Property", func(): show_gacha(show_night), "quiet", 15))
	bar.add_child(_button("Notebook %d/%d" % [_notebook_count(), D.NOTEBOOK.size()], func(): show_notebook(), "quiet", 15))
	bar.add_child(_button("?", func(): show_help(), "quiet", 15))
	bar.add_child(_button("Menu", func():
		_save()
		show_title(), "quiet", 15))


func _build_hull() -> void:
	# A plain hull outline behind the rooms, so it reads as one ship.
	var hull := Panel.new()
	hull.position = Vector2(8, 52)
	hull.size = Vector2(836, 556)
	var s := _box(Color("#3a2a20"), Color("#8a6a3c"), 4, 18)
	hull.add_theme_stylebox_override("panel", s)
	hull.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer_ui.add_child(hull)


func _build_room(r: String) -> void:
	var rect: Rect2 = RECTS[r]
	var info: Dictionary = D.ROOM[r]
	var room := Button.new()
	room.position = rect.position
	room.size = rect.size
	room.focus_mode = Control.FOCUS_NONE
	var need: int = preview.need.get(r, 0) if r != "bunks" else 0
	var out: int = preview.out.get(r, 0) if r != "bunks" else 0
	var border := Color(CREAM, 0.35)
	if r != "bunks" and need > 0:
		border = MINT if out >= need else CORAL
	if selected != "" and R.can_place(placement, selected, r) and R.room_of(placement, selected) != r:
		border = GOLD
	var sb := _box(Color(0, 0, 0, 0), border, 3, 8)
	room.add_theme_stylebox_override("normal", sb)
	room.add_theme_stylebox_override("hover", _box(Color(1, 1, 1, 0.06), GOLD if selected != "" else border, 3, 8))
	room.add_theme_stylebox_override("pressed", sb)
	room.add_theme_stylebox_override("focus", sb)
	room.pressed.connect(func(): _click_room(r))
	room.clip_contents = true
	layer_ui.add_child(room)
	_room_nodes[r] = room
	# Backdrop.
	if info.tex != "":
		var t := TextureRect.new()
		t.texture = _tex("res://assets/rooms/%s.jpg" % info.tex)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		t.position = Vector2(3, 3)
		t.size = rect.size - Vector2(6, 6)
		t.modulate = Color(0.62, 0.6, 0.72) if not _hc() else Color(0.4, 0.4, 0.45)
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		room.add_child(t)
	else:
		_draw_bunks(room, rect.size)
	# Decor from the stalls (cosmetic only).
	var dx := rect.size.x - 12
	var shown := 0
	for it in _decor_for(r):
		if shown >= 3:
			break
		var d := TextureRect.new()
		d.texture = _tex(it.tex)
		d.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		d.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		d.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
		d.size = Vector2(54, 54)
		dx -= 56
		d.position = Vector2(dx, rect.size.y - 62)
		if it.has("tint"):
			d.modulate = Color(it.tint)
		d.mouse_filter = Control.MOUSE_FILTER_IGNORE
		room.add_child(d)
		shown += 1
	# Header.
	var hdr := HBoxContainer.new()
	hdr.position = Vector2(10, 6)
	hdr.size = Vector2(rect.size.x - 20, 30)
	hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	room.add_child(hdr)
	var name_l := _outlined(_label(info.name.to_upper(), 17, f_title, CREAM), 5)
	hdr.add_child(name_l)
	if preview.noise.has(r):
		var src := ""
		for s in preview.sources:
			if s == r or r in D.ADJ[s]:
				src = preview.sources[s]
				break
		var nl := _outlined(_label("))) noise: " + src, 14, f_body, CORAL), 4)
		nl.position = Vector2(10, 32)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		room.add_child(nl)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hdr.add_child(sp)
	if r == "bunks":
		hdr.add_child(_outlined(_label("rest = fresh tomorrow", 13, f_body, Color(CREAM, 0.8)), 4))
	elif need > 0:
		var col := MINT if out >= need else CORAL
		var nl2 := _outlined(_label("%s %d / %d %s" % [info.verb, out, need, "✓" if out >= need else "×"], 18, f_title, col), 5)
		hdr.add_child(nl2)
	else:
		hdr.add_child(_outlined(_label("%s: not tonight" % info.verb, 14, f_body, Color(CREAM, 0.7)), 4))
	# Crew tokens.
	var who := R.in_room(placement, r)
	var big := r != "bunks"
	var px := 76 if big else 52
	var tx := 12.0
	var ty := rect.size.y - px - 14 if big else 44.0
	for i in who.size():
		var c: String = who[i]
		var pos := Vector2(tx, ty)
		if not big:
			pos = Vector2(12 + (i % 4) * 62, 44 + int(i / 4) * 70)
		_token(room, c, pos, px, big)
		tx += px + 14
	if big and who.size() < D.CAP and selected != "" and R.room_of(placement, selected) != r:
		var hint := _outlined(_label("click to send %s here" % D.CREW[selected].name, 14, f_body, GOLD), 4)
		hint.position = Vector2(tx + 4, ty + px * 0.35)
		hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		room.add_child(hint)


func _draw_bunks(room: Control, sz: Vector2) -> void:
	var bg := ColorRect.new()
	bg.color = Color("#2b2238")
	bg.position = Vector2(3, 3)
	bg.size = sz - Vector2(6, 6)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	room.add_child(bg)
	# Two bunk frames and a porthole, drawn in code.
	for i in 2:
		var x := 18.0 + i * 128
		for j in 2:
			var bunk := ColorRect.new()
			bunk.color = Color("#5b4636")
			bunk.position = Vector2(x, 68 + j * 64)
			bunk.size = Vector2(112, 8)
			bunk.mouse_filter = Control.MOUSE_FILTER_IGNORE
			room.add_child(bunk)
			var blanket := ColorRect.new()
			blanket.color = Color("#6e5a8c") if (i + j) % 2 == 0 else Color("#8a5a5a")
			blanket.position = Vector2(x + 40, 58 + j * 64)
			blanket.size = Vector2(72, 10)
			blanket.mouse_filter = Control.MOUSE_FILTER_IGNORE
			room.add_child(blanket)
		var post := ColorRect.new()
		post.color = Color("#4a3a2c")
		post.position = Vector2(x, 40)
		post.size = Vector2(6, 140)
		post.mouse_filter = Control.MOUSE_FILTER_IGNORE
		room.add_child(post)


func _token(parent: Control, c: String, pos: Vector2, px: int, show_num: bool) -> void:
	var b := Button.new()
	b.position = pos
	b.size = Vector2(px, px)
	b.focus_mode = Control.FOCUS_NONE
	var ring := GOLD if c == selected else (CORAL if preview.tired_next.get(c, false) and false else Color(CREAM, 0.8))
	var tired_now: bool = night.tired.get(c, false) and c != "aria"
	if tired_now and c != selected:
		ring = CORAL
	var sb := _box(Color(NIGHT, 0.85), ring, 3 if c == selected else 2, px / 2)
	b.add_theme_stylebox_override("normal", sb)
	b.add_theme_stylebox_override("hover", _box(Color(NIGHT2, 0.95), GOLD, 3, px / 2))
	b.add_theme_stylebox_override("pressed", sb)
	b.add_theme_stylebox_override("focus", sb)
	b.tooltip_text = _crew_tip(c)
	b.pressed.connect(func(): _click_crew(c))
	b.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT:
			_send(c, "bunks"))
	b.mouse_entered.connect(func(): _hover(c))
	parent.add_child(b)
	var h := _head(c, px - 6)
	h.position = Vector2(3, 3)
	b.add_child(h)
	if show_num and preview.per.has(c):
		var n: int = preview.per[c]
		var badge := _panel(GOLD if n >= 2 else (CREAM if n == 1 else CORAL), INK)
		badge.position = Vector2(px - 26, px - 26)
		var bl := _label(str(n), 15, f_title, INK)
		badge.add_child(bl)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(badge)
	if tired_now:
		var z := _outlined(_label("z", 18, f_title, CORAL), 4)
		z.position = Vector2(2, -6)
		b.add_child(z)


func _crew_tip(c: String) -> String:
	var info: Dictionary = D.CREW[c]
	var t: String = info.name + ", " + info.role
	if preview.per.has(c):
		t += "\nTonight: %d" % preview.per[c]
		var rs: Array = preview.reason.get(c, [])
		if not rs.is_empty():
			t += " (" + ", ".join(rs) + ")"
	return t


func _decor_for(r: String) -> Array:
	var out: Array = []
	for b in gacha.banner_order:
		for it in gacha.banners[b].pool:
			if it.get("room", "") == r and gacha.owns(it.id):
				out.append(it)
	return out


func _build_roster() -> void:
	var x0 := 852.0
	var hdr := _label("THE CREW  ·  click one, then a room", 15, f_title, GOLD)
	hdr.position = Vector2(x0, 56)
	layer_ui.add_child(hdr)
	for i in D.CREW_ORDER.size():
		var c: String = D.CREW_ORDER[i]
		var info: Dictionary = D.CREW[c]
		var card := Button.new()
		card.position = Vector2(x0 + (i % 2) * 210, 80 + int(i / 2) * 60)
		card.size = Vector2(204, 56)
		card.focus_mode = Control.FOCUS_NONE
		var tired_now: bool = night.tired.get(c, false) and c != "aria"
		var br := GOLD if c == selected else (CORAL if tired_now else Color(CREAM, 0.25))
		var bgc := NIGHT2 if c != selected else Color("#3d3160")
		card.add_theme_stylebox_override("normal", _box(bgc, br, 3 if c == selected else 2, 8))
		card.add_theme_stylebox_override("hover", _box(bgc.lightened(0.1), GOLD, 2, 8))
		card.add_theme_stylebox_override("pressed", _box(bgc, GOLD, 3, 8))
		card.add_theme_stylebox_override("focus", _box(bgc, br, 2, 8))
		card.pressed.connect(func(): _click_crew(c))
		card.mouse_entered.connect(func(): _hover(c))
		card.tooltip_text = _crew_tip(c)
		layer_ui.add_child(card)
		var h := _head(c, 46)
		h.position = Vector2(5, 5)
		card.add_child(h)
		var nm := _label("%d  %s" % [(i + 1) % 10, info.name], 15, f_title, CREAM)
		nm.position = Vector2(58, 1)
		nm.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(nm)
		var r := R.room_of(placement, c)
		var where: String = D.ROOM[r].name
		if r != "bunks" and preview.per.has(c):
			where += ": %d" % preview.per[c]
		var wl := _label(where, 14, f_body, MINT if r != "bunks" else Color(CREAM, 0.7))
		wl.position = Vector2(58, 18)
		wl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(wl)
		var state := "tired" if tired_now else ("never tires" if c == "aria" else "fresh")
		var sl := _label(state, 12, f_body, CORAL if tired_now else Color(CREAM, 0.55))
		sl.position = Vector2(58, 36)
		sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(sl)
	# Detail panel.
	var p := _panel(Color(NIGHT2, 0.95), Color(CREAM, 0.25))
	p.position = Vector2(x0, 384)
	p.size = Vector2(414, 166)
	p.custom_minimum_size = Vector2(414, 166)
	layer_ui.add_child(p)
	_detail_box = VBoxContainer.new()
	_detail_box.add_theme_constant_override("separation", 2)
	p.add_child(_detail_box)
	_fill_detail()
	# Captain's orders: pick one of two, or none.
	var orow := HBoxContainer.new()
	orow.position = Vector2(x0, 556)
	orow.size = Vector2(414, 48)
	orow.add_theme_constant_override("separation", 6)
	layer_ui.add_child(orow)
	var ol := _label("Orders:", 14, f_title, GOLD)
	orow.add_child(ol)
	for oid in R.orders_for(int(st.index)):
		var on: bool = st.get("order", "") == oid
		var ob := _button(("✓ " if on else "") + D.ORDERS[oid].name, func():
			st.order = "" if st.get("order", "") == oid else oid
			night["order"] = st.order
			_refresh(), "primary" if on else "", 13)
		ob.tooltip_text = D.ORDERS[oid].text
		ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ob.clip_text = true
		ob.mouse_entered.connect(func(): _show_order(oid))
		orow.add_child(ob)


func _fill_detail() -> void:
	if _detail_box == null or not is_instance_valid(_detail_box):
		return
	_clear(_detail_box)
	var c := selected if selected != "" else hovered
	if c == "":
		var l := _label("Pick someone to see their quirks. Every number on the ship updates as you move people, so you can try things before you ring the bell.", 15, f_body, CREAM)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 388
		_detail_box.add_child(l)
		var l2 := _label("Workers are tired tomorrow (-1). Rest them in quiet Bunks.", 14, f_body, Color(CREAM, 0.7))
		l2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l2.custom_minimum_size.x = 388
		_detail_box.add_child(l2)
		return
	var info: Dictionary = D.CREW[c]
	var hb := HBoxContainer.new()
	hb.add_child(_label(info.name, 18, f_title, GOLD))
	hb.add_child(_label("  " + info.role, 14, f_body, Color(CREAM, 0.75)))
	_detail_box.add_child(hb)
	var skills: Array = []
	for j in info.skills:
		skills.append("%s %d" % [_job_verb(j), info.skills[j]])
	_detail_box.add_child(_label("Good at: " + ", ".join(skills) + "   ·   anything else: 1", 13, f_body, MINT))
	for q in info.quirks:
		var l := _label("• " + q, 13, f_body, CREAM)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 388
		_detail_box.add_child(l)
	if preview.per.has(c):
		var rs: Array = preview.reason.get(c, [])
		var t := "Tonight in the %s: %d" % [D.ROOM[R.room_of(placement, c)].name, preview.per[c]]
		if not rs.is_empty():
			t += " (" + ", ".join(rs) + ")"
		var l3 := _label(t, 13, f_title, GOLD)
		l3.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l3.custom_minimum_size.x = 388
		_detail_box.add_child(l3)


func _show_order(oid: String) -> void:
	if _detail_box == null or not is_instance_valid(_detail_box):
		return
	_clear(_detail_box)
	_detail_box.add_child(_label("Captain's order: " + D.ORDERS[oid].name, 17, f_title, GOLD))
	var l := _label(D.ORDERS[oid].text, 15, f_body, CREAM)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 388
	_detail_box.add_child(l)
	_detail_box.add_child(_label("Click to give it, click again to take it back. One order a night, or none.", 13, f_body, Color(CREAM, 0.7)))
	hovered = ""


func _job_verb(j: String) -> String:
	for r in D.ROOM:
		if D.ROOM[r].job == j:
			return D.ROOM[r].verb
	return j


func _build_bottom() -> void:
	# The night's opening line.
	var intro: String = night.get("intro", "")
	if intro == "" and night.get("twist", "") != "":
		intro = D.TWISTS[night.twist].text
	elif night.get("twist", "") != "":
		intro += "  (" + D.TWISTS[night.twist].text + ")"
	if intro == "":
		intro = "Laura: Another night, another page. Five jobs; what's needed is on each door."
	var row := HBoxContainer.new()
	row.position = Vector2(16, 614)
	row.size = Vector2(820, 96)
	row.add_theme_constant_override("separation", 10)
	layer_ui.add_child(row)
	var speaker := intro.get_slice(":", 0).to_lower()
	if speaker in D.CREW:
		row.add_child(_head(speaker, 64))
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(col)
	var l := _label(intro, 16, f_body, CREAM)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 600
	col.add_child(l)
	var wish: Dictionary = night.get("wish", {})
	if not wish.is_empty():
		var granted: bool = preview.get("wish_met", false)
		var wl := _label(("WISH ✓ " if granted else "WISH: ") + wish.ask + ("" if granted else "  (+3 Chits if granted)"), 15, f_body, MINT if granted else GOLD)
		wl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		wl.custom_minimum_size.x = 600
		col.add_child(wl)
	if not st.carry.is_empty():
		var parts: Array = []
		for r in st.carry:
			parts.append(D.ROOM[r].name)
		l.text += "\nLeft over from last night (+1): " + ", ".join(parts)
	# Buttons.
	var bx := VBoxContainer.new()
	bx.position = Vector2(852, 612)
	bx.size = Vector2(414, 100)
	bx.add_theme_constant_override("separation", 6)
	layer_ui.add_child(bx)
	var ok_n := 0
	for r in D.WORK_ROOMS:
		if preview.out[r] >= preview.need[r]:
			ok_n += 1
	_ring_btn = _button("Ring the bell  (%d of 5 jobs covered)" % ok_n, func(): ring(), "primary", 19)
	bx.add_child(_ring_btn)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	bx.add_child(h)
	var ask := _button("Ask Laura for a plan", func(): _ask_laura(), "", 15)
	ask.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(ask)
	var bed := _button("Everyone to bed", func():
		placement = {}
		selected = ""
		_refresh(), "", 15)
	bed.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(bed)


func _hover(c: String) -> void:
	if hovered == c:
		return
	hovered = c
	if selected == "":
		_fill_detail()


func _click_crew(c: String) -> void:
	if selected == c:
		selected = ""
	elif selected != "" and R.room_of(placement, c) != R.room_of(placement, selected) and R.room_of(placement, c) != "bunks":
		# Clicking someone in another room while holding a person: swap them.
		var a := R.room_of(placement, selected)
		var b := R.room_of(placement, c)
		placement[selected] = b
		placement[c] = a
		_sfx("b_place.wav")
		selected = ""
	else:
		selected = c
	_refresh()


func _click_room(r: String) -> void:
	if selected == "":
		return
	_send(selected, r)


func _send(c: String, r: String) -> void:
	if not R.can_place(placement, c, r):
		# Full: the first person there goes to bed to make room.
		var who := R.in_room(placement, r)
		if not who.is_empty():
			placement[who[0]] = "bunks"
	placement[c] = r
	if r == "bunks":
		placement.erase(c)
	_sfx("b_place.wav")
	selected = ""
	_save()
	_refresh()


func _ask_laura() -> void:
	placement = R.best_placement(night, 60, int(st.index) * 7 + 3)
	for c in placement.keys():
		if placement[c] == "bunks":
			placement.erase(c)
	selected = ""
	_refresh()
	_toast("Laura: I pencilled in a plan. It's only pencil; move anyone you like.")


## True when a screen covers the ship (a toast doesn't count: it used to swallow keys for 3 s after Ask Laura).
func _overlay_up() -> bool:
	for c in layer_over.get_children():
		if not c.has_meta("toast") and not c.is_queued_for_deletion():
			return true
	return false


func _input(e: InputEvent) -> void:
	# _input, not _unhandled_input: a focused button would otherwise eat Enter.
	if not (e is InputEventKey and e.pressed and not e.echo):
		return
	var k: int = e.keycode
	if k >= KEY_KP_0 and k <= KEY_KP_9:
		k = KEY_0 + (k - KEY_KP_0)
	var enter := k == KEY_ENTER or k == KEY_KP_ENTER
	if _overlay_up():
		# An overlay is up: Esc closes it (not the stalls, which have their own Back), Enter turns the log's page.
		if _log_next != null and is_instance_valid(_log_next) and _log_next.is_inside_tree():
			if enter:
				get_viewport().set_input_as_handled()
				_log_next.pressed.emit()
			return
		if k == KEY_ESCAPE and _overlay_closable:
			get_viewport().set_input_as_handled()
			_overlay_close()
			if _ring_btn != null and is_instance_valid(_ring_btn):
				_refresh()
		return
	if _ringing or _ring_btn == null or not is_instance_valid(_ring_btn) or not _ring_btn.is_inside_tree():
		return
	if k >= KEY_0 and k <= KEY_9:
		get_viewport().set_input_as_handled()
		var ci := 9 if k == KEY_0 else k - KEY_1
		if ci < D.CREW_ORDER.size():
			_click_crew(D.CREW_ORDER[ci])
	elif k == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		selected = ""
		_refresh()
	elif enter:
		get_viewport().set_input_as_handled()
		ring()


# --- Ring the bell: Laura's log -------------------------------------------------------

func ring() -> void:
	if _ringing:
		return
	var res := R.resolve(placement, night)
	_sfx("chapter.wav")
	if _reduced():
		_open_log(res)
		return
	# The ship plays the night: noisy rooms shake, each room lights up green or red, then the log opens.
	_ringing = true
	layer_over.mouse_filter = Control.MOUSE_FILTER_STOP
	var tw := create_tween()
	tw.set_parallel(true)
	for r in D.ROOMS:
		var node = _room_nodes.get(r)
		if node == null or not is_instance_valid(node):
			continue
		var col := Color(1, 1, 1)
		if r != "bunks" and res.need[r] > 0:
			col = Color(0.75, 1.25, 0.8) if res.met[r] else Color(1.3, 0.7, 0.65)
		elif res.noise.has(r):
			col = Color(1.2, 0.85, 0.8)
		tw.tween_property(node, "modulate", col, 0.35).set_delay(0.15 * D.ROOMS.find(r))
		if res.noise.has(r):
			var p0: Vector2 = node.position
			for k in 4:
				tw.tween_property(node, "position", p0 + Vector2(3 if k % 2 == 0 else -3, 0), 0.06).set_delay(0.15 * D.ROOMS.find(r) + 0.06 * k)
			tw.tween_property(node, "position", p0, 0.06).set_delay(0.15 * D.ROOMS.find(r) + 0.3)
	tw.set_parallel(false)
	tw.tween_interval(0.6)
	tw.tween_callback(func():
		_ringing = false
		_open_log(res))


func _open_log(res: Dictionary) -> void:
	_clear(layer_over)
	_overlay_closable = false
	layer_over.mouse_filter = Control.MOUSE_FILTER_STOP
	layer_over.add_child(_dim(0.78))
	var cc := CenterContainer.new()
	layer_over.add_child(_full(cc))
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _box(PAPER, GOLD_DEEP, 3, 6))
	p.custom_minimum_size = Vector2(820, 600)
	cc.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	var hb := HBoxContainer.new()
	hb.add_child(_head("laura", 48))
	var tl := _label("  Laura's log · night %d · %s" % [st.index + 1, night.title], 30, f_hand, INK)
	hb.add_child(tl)
	v.add_child(hb)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(790, 300)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(sc)
	var lines := VBoxContainer.new()
	lines.add_theme_constant_override("separation", 4)
	lines.custom_minimum_size.x = 770
	sc.add_child(lines)
	var rows: Array = []
	for ln in res.lines:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		if ln[0] != "" and ln[0] in D.CREW:
			row.add_child(_head(ln[0], 30))
		else:
			var spc := Control.new()
			spc.custom_minimum_size = Vector2(30, 30)
			row.add_child(spc)
		var col := INK
		match ln[2]:
			"good": col = MINT_DEEP
			"bad": col = Color("#b0402c")
			"joke": col = INK
			"flavour": col = INK_SOFT
		var is_new: bool = ln.size() > 3 and _in_notebook(ln[3]) and not st.notebook.has(ln[3])
		var l := _label(ln[1] + ("  ☺" if ln[2] == "joke" else "") + ("   NEW in the notebook" if is_new else ""), 17, f_body, col)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 720
		row.add_child(l)
		lines.add_child(row)
		rows.append(row)
	# The morning tally.
	var tally := VBoxContainer.new()
	tally.add_theme_constant_override("separation", 4)
	v.add_child(tally)
	var jobs := HBoxContainer.new()
	jobs.add_theme_constant_override("separation", 14)
	for r in D.WORK_ROOMS:
		if res.need[r] == 0:
			continue
		var ok: bool = res.met[r]
		jobs.add_child(_label("%s %d/%d %s" % [D.ROOM[r].name, res.out[r], res.need[r], "✓" if ok else "×"], 16, f_title, MINT_DEEP if ok else Color("#b0402c")))
	tally.add_child(jobs)
	var chits := R.chits_for(res)
	var stl := _label(_stars_text(res.stars) + "   %d laughs   +%d Shift Chits (2 + 3 per star + laughs, up to 4)" % [res.laughs, chits], 20, f_title, GOLD_DEEP)
	tally.add_child(stl)
	var morning := ""
	if res.unmet == 0:
		morning = D.MORNING_GOOD[int(st.index) % D.MORNING_GOOD.size()]
	else:
		morning = D.MORNING_SHORT[int(st.index) % D.MORNING_SHORT.size()]
	var ml := _label(morning, 22, f_hand, INK)
	tally.add_child(ml)
	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 10)
	v.add_child(btns)
	var last: bool = st.mode == "week" and int(st.index) == _week_nights().size() - 1
	var next := _button(("Arrive home" if int(st.get("week", 1)) == 2 else "Arrive in Sonnet") if last else "Next night", func(): _finish(res), "primary", 18)
	btns.add_child(next)
	_log_next = next
	btns.add_child(_button("Redo this night", func():
		_clear(layer_over)
		layer_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_refresh(), "", 16))
	var skip := _button("Show all", func():
		for rw in rows:
			rw.modulate.a = 1.0
		tally.modulate.a = 1.0, "quiet", 14)
	btns.add_child(skip)
	# Lines arrive one by one (all at once with reduced motion).
	if not _reduced():
		tally.modulate.a = 0.0
		var tw := create_tween()
		for rw in rows:
			rw.modulate.a = 0.0
			tw.tween_property(rw, "modulate:a", 1.0, 0.25)
			tw.tween_callback(func(): _sfx("boop.wav"))
			tw.tween_interval(0.3)
		tw.tween_property(tally, "modulate:a", 1.0, 0.3)
		tw.tween_callback(func(): _sfx("fanfare5.wav" if res.unmet == 0 else "chime_wrong.wav"))


func _finish(res: Dictionary) -> void:
	var chits := R.chits_for(res)
	gacha.add_resource("chits", chits)
	st.stars.append(res.stars)
	st.laughs = int(st.laughs) + int(res.laughs)
	st.tired = res.tired_next.duplicate()
	var carry := {}
	for r in D.WORK_ROOMS:
		if not res.met[r]:
			carry[r] = 1
	st.carry = carry
	for ln in res.lines:
		if ln.size() > 3 and ln[3] != "missed":
			st.notebook[ln[3]] = true
	st.index = int(st.index) + 1
	_sfx("claim.wav")
	if st.mode == "week" and st.index >= _week_nights().size():
		var total := 0
		for s in st.stars:
			total += int(s)
		st.weeks_done = int(st.weeks_done) + 1
		st.best_week = maxi(int(st.best_week), total)
		_save()
		show_end(total)
		return
	if st.mode == "free":
		st.free_best = maxi(int(st.free_best), int(st.index))
	_begin_night()


# --- Voyage end -----------------------------------------------------------------------

func show_end(total: int) -> void:
	_clear(layer_ui)
	_clear(layer_over)
	layer_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer_bg.texture = _tex("res://assets/rooms/bridge.jpg")
	layer_bg.modulate = Color(0.6, 0.58, 0.7)
	_play_music("res://assets/audio/music_halcyon.ogg")
	var verdict: Array = D.VERDICTS[-1]
	for vd in D.VERDICTS:
		if total >= vd[0]:
			verdict = vd
			break
	var v := _center_box(layer_ui, 700)
	var k := _label(_week_name().to_upper() + " · LOGGED", 18, f_title, GOLD)
	k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(k)
	var stamp := _label(verdict[1], 54, f_title, CORAL)
	stamp.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stamp.pivot_offset = Vector2(330, 30)
	stamp.rotation = -0.05
	v.add_child(stamp)
	var nights_txt := ""
	for s in st.stars:
		nights_txt += _stars_text(int(s)) + "  "
	var nl := _label(nights_txt, 18, f_title, GOLD)
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(nl)
	var tl := _label("%d of 21 stars   ·   %d laughs   ·   %d Shift Chits to spend" % [total, int(st.laughs), gacha.balance("chits")], 18, f_body, CREAM)
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(tl)
	var ql := _label(verdict[2], 24, f_hand, CREAM)
	ql.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ql.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(ql)
	var card := "Contrary Quest: Crew Shift · " + _week_name() + " · %s · %d/21 ★ · %d laughs. Logged, of course." % [verdict[1], total, int(st.laughs)]
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	v.add_child(row)
	row.add_child(_button("Copy result card", func():
		DisplayServer.clipboard_set(card)
		_toast("Copied: " + card), "", 15))
	row.add_child(_button("Lost Property", func(): show_gacha(func(): show_end(total)), "", 15))
	row.add_child(_button("Free Shift", func(): start_free(true), "", 15))
	row.add_child(_button("Title", func():
		st.mode = ""
		_save()
		show_title(), "primary", 15))


# --- Overlays -------------------------------------------------------------------------

func _overlay_open() -> Control:
	_clear(layer_over)
	_overlay_closable = true
	layer_over.mouse_filter = Control.MOUSE_FILTER_STOP
	layer_over.add_child(_dim(0.8))
	return layer_over


func _overlay_close() -> void:
	_overlay_closable = false
	_clear(layer_over)
	layer_over.mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_help() -> void:
	var v := _center_box(_overlay_open(), 760)
	v.add_child(_label("How a night works", 26, f_title, GOLD))
	for t in [
		"1. Each room shows what it needs tonight: Watch on the Bridge, Cook in the Galley, Stow in the Hold, Hush in the Engine room (keep the Leech asleep), Pump in the Pumphouse.",
		"2. Click a crew member, then a room (two per room). Click someone in another room to swap. Right-click sends them to the Bunks. Keys 1-9 and 0 pick crew, Enter rings the bell (and turns the log page), Esc drops a pick or closes a panel.",
		"3. Everyone has quirks that clash or click. Nero naps unless woken, Mara kicks the leak (loudly), Charlotte sleeps through anything, Laura rounds things up. Read their cards.",
		"4. Noise travels one room. It wakes Nero (good), wakes the Leech (bad) and spoils rest in the Bunks.",
		"5. Whoever works tonight is tired tomorrow (-1). Rest them in a quiet Bunks.",
		"6. Captain's orders: each night offers two. Give one (or none): each helps one way and costs another.",
		"7. Ring the bell when you're happy. Nothing is timed. A job you miss comes back tomorrow with +1, and you can always redo a night.",
		"Each finished night earns Shift Chits for the Lost Property stalls: decor for the ship, nothing that changes a number.",
	]:
		var l := _label(t, 16, f_body, CREAM)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 720
		v.add_child(l)
	v.add_child(_button("Got it", func(): _overlay_close(), "primary"))


func _in_notebook(id: String) -> bool:
	for e in D.NOTEBOOK:
		if e[0] == id:
			return true
	return false


func _notebook_count() -> int:
	var n := 0
	for e in D.NOTEBOOK:
		if st.notebook.has(e[0]):
			n += 1
	return n


func show_notebook() -> void:
	var v := _center_box(_overlay_open(), 900)
	v.add_child(_label("The Ship's Notebook  ·  %d of %d clashes and clicks seen" % [_notebook_count(), D.NOTEBOOK.size()], 24, f_title, GOLD))
	v.add_child(_label("Just a collection. The clue says how to see each one.", 14, f_body, Color(CREAM, 0.7)))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 4)
	v.add_child(grid)
	for e in D.NOTEBOOK:
		var seen: bool = st.notebook.has(e[0])
		var h := HBoxContainer.new()
		h.custom_minimum_size.x = 420
		h.add_child(_label(("✓ " + e[1]) if seen else "?  ???", 16, f_title, MINT if seen else Color(CREAM, 0.5)))
		var c := _label("  " + e[2], 13, f_body, Color(CREAM, 0.8 if seen else 0.55))
		c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(c)
		grid.add_child(h)
	v.add_child(_button("Close", func(): _overlay_close(), "primary"))


func show_settings() -> void:
	var v := _center_box(_overlay_open(), 560)
	v.add_child(_label("Settings", 26, f_title, GOLD))
	var ts: float = settings.get_value("text_scale")
	v.add_child(_button("Text size: %d%%" % int(ts * 100), func():
		var nxt := 1.25 if ts < 1.2 else (1.5 if ts < 1.4 else 1.0)
		settings.set_value("text_scale", nxt)
		show_settings(), "", 16))
	v.add_child(_button("Reduce motion: %s" % ("on" if settings.get_value("reduce_motion") else "off"), func():
		settings.set_value("reduce_motion", not settings.get_value("reduce_motion"))
		show_settings(), "", 16))
	v.add_child(_button("High contrast: %s" % ("on" if settings.get_value("high_contrast") else "off"), func():
		settings.set_value("high_contrast", not settings.get_value("high_contrast"))
		show_settings(), "", 16))
	for key in ["master_volume", "music_volume"]:
		var h := HBoxContainer.new()
		h.add_child(_label("Master volume" if key == "master_volume" else "Music volume", 16, f_body, CREAM))
		var s := HSlider.new()
		s.min_value = 0.0
		s.max_value = 1.0
		s.step = 0.05
		s.value = settings.get_value(key)
		s.custom_minimum_size.x = 260
		s.value_changed.connect(func(x): settings.set_value(key, x))
		h.add_child(s)
		v.add_child(h)
	v.add_child(_label("Odds are always printed on the stalls (not a setting).", 14, f_body, Color(CREAM, 0.7)))
	v.add_child(_button("Close", func():
		_overlay_close()
		if _ring_btn != null and is_instance_valid(_ring_btn):
			_refresh()
		else:
			show_title(), "primary"))


func show_credits() -> void:
	var v := _center_box(_overlay_open(), 820)
	v.add_child(_label("Credits", 26, f_title, GOLD))
	for line in [
		"Contrary Quest: Crew Shift. A Jam Jar prototype by Artache. Directed by Nero.",
		"Ship rooms, crew portraits and props from Contrary Quest: Starchasers (Artache). Pictures made with ChatGPT Images on Nero's account (AI-generated art).",
		"Crew looks are the approved Starchasers redesign (11 Nov). Original designs of the crew from the Popular Fantasy Character Pack, (C) Yutaro Tsuyuki.",
		"Music and sounds from the Starchasers soundtrack, made in-house in code. Dawn horizon motif: Artache.",
		"Fonts: Oxanium, Nunito, Caveat, SIL Open Font License 1.1 (licence files in assets/fonts).",
		"Made with the Godot Engine (MIT licence, godotengine.org/license).",
		"The nights, quirks and jokes are new for this Jam Jar and aren't Starchasers canon.",
	]:
		var l := _label(line, 15, f_body, CREAM)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 780
		v.add_child(l)
	v.add_child(_button("Close", func(): _overlay_close(), "primary"))


# --- Gacha ----------------------------------------------------------------------------

func show_gacha(back: Callable) -> void:
	_clear(layer_ui)
	_clear(layer_over)
	_overlay_closable = false
	layer_bg.texture = _tex("res://assets/rooms/hold.jpg")
	layer_bg.modulate = Color(0.55, 0.52, 0.62)
	var theme: Dictionary = GachaTheme.from_folder("res://assets/ui", {
		"sign": Rect2(0.3, 0.03, 0.4, 0.12),
		"fonts": {"title": f_title, "body": f_body, "accent": f_hand},
		"colors": {"ink": INK, "bone": CREAM, "velvet": NIGHT, "blood": CORAL, "spectre": CREAM, "gold": GOLD,
			"rarity": {"common": MINT, "rare": Color("#6fa8dc"), "epic": LILAC, "legend": GOLD}},
		"lines": {"rummage": ["Matilda: Lost property. Nobody claims it, it's yours.", "Mara: If it's food, it's mine. Everything else, go ahead."],
			"legend": "Matilda: ...I'll pretend I didn't see you take that."},
	})
	var arts := {"locker": _tex("res://assets/rooms/hold.jpg"), "leftovers": _tex("res://assets/rooms/galley.jpg")}
	for b in gacha.banner_order:
		gacha.banners[b]["art"] = arts.get(b)
	var panel = GachaPanel.new()
	panel.setup(gacha, settings, {}, {"chits": "Shift Chits", "lumens": "Lumens"}, theme)
	layer_over.add_child(panel)
	layer_over.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.closed.connect(func():
		_save()
		panel.queue_free()
		layer_over.mouse_filter = Control.MOUSE_FILTER_IGNORE
		back.call())
