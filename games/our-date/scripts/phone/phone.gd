extends Control
## The phone (Nero, 9 Dec 2026): "The game turns vertical when in phone mode. It should be deep, and have many reply
## options that create long conversations that look like the character is actually typing." Group chat (the crew's
## Pier Post), direct messages, deep chats that branch (chats_data.gd), photos inside messages, and the calls log with
## voicemails, all in one phone. Licence notes: PHONE.md (checked against Mystic Messenger).
##
## Opening it turns the game to portrait: the window's content becomes 720x1280 (a windowed game also turns its
## window upright); closing turns it back before `finished` is sent. No real clock anywhere: messages are dated by
## evening, nothing expires, nothing is missed, and a reply only ever helps.
##
## How it feels alive: before each message the sender is "typing" (dots in a bubble and under their name) for as long
## as their message would take them; "~" in the data is typing that stops and starts again; after you send, your
## message is "Seen" first, then they start typing. Each person types in their own way (TYPING below). A received
## message chirps in their keyboard voice. A tap or Space hurries the typing along; nothing is ever skipped.
## Art: assets/phone/ui/<name>.png and photos assets/phone/photos/<id>_<key>.png from GPT Images (art desk); until
## then everything is drawn in code.
##
##   Phone.make(save, opts) -> Control    opts: text_scale, reduced, open (a person id or "crew"); signal finished
## Logic and save: scripts/features/pocket.gd (Pocket.chat_*), scripts/features/calls.gd. Owner: stages thread.

signal finished

const P := preload("res://scripts/features/pocket.gd")
const PD := preload("res://scripts/features/pocket_data.gd")
const Calls := preload("res://scripts/features/calls.gd")
const D := preload("res://scripts/data.gd")
const Voices := preload("res://scripts/features/voices.gd")
const Stages := preload("res://scripts/features/stages.gd")

const SIZE := Vector2i(720, 1280)
const C_NIGHT := Color("#1b1026")
const C_PLUM := Color("#3a2450")
const C_PAPER := Color("#f5e9d4")
const C_INK := Color("#2b1d2e")
const C_ROSE := Color("#e46b8a")
const C_SOFT := Color("#cdb8de")
const C_MINE := Color("#e46b8a")
## Seconds per letter, the most a message takes, and their habits.
const TYPING := {
	"aria": {"per": 0.05, "max": 3.4, "doubt": 60},   # careful; long messages make her stop and start again
	"delia": {"per": 0.048, "max": 3.0, "doubt": 0},  # steady, whole sentences
	"clem": {"per": 0.028, "max": 1.8, "doubt": 0},   # quick
	"mara": {"per": 0.03, "max": 1.6, "doubt": 0, "burst": true},   # bursts of short messages, barely a breath between
}
const STAGE_NAME := {"strangers": "getting to know you", "dating": "dating", "lovers": "together"}

var save: Dictionary = {}
var text_scale := 1.0
var reduced := false
var open_who := ""

var f_title: Font = preload("res://assets/fonts/Cinzel.ttf")
var f_body: Font = preload("res://assets/fonts/Nunito.ttf")
var f_hand: Font = preload("res://assets/fonts/Caveat.ttf")

var _old_scale := Vector2i.ZERO
var _old_size := Vector2i.ZERO
var _old_aspect := 0
var _portrait := false
var _page: Control
var _who := ""            # the open conversation ("crew" or a person), "" on the list
var _list: VBoxContainer
var _scroll: ScrollContainer
var _sub: Label           # under the name: "typing…" or their stage
var _typing_row: Control
var _dots: Label
var _replies: VBoxContainer
var _input: Label
var _gen := 0             # bumps when the page changes, so old playback stops
var _hurry := false
var _voices
var _t := 0.0


static func make(p_save: Dictionary, opts := {}) -> Control:
	var s: Control = load("res://scripts/phone/phone.gd").new()
	s.save = p_save
	s.text_scale = float(opts.get("text_scale", 1.0))
	s.reduced = bool(opts.get("reduced", false))
	s.open_who = str(opts.get("open", ""))
	return s


# --- Portrait -----------------------------------------------------------------------------------------------------

func _enter_tree() -> void:
	portrait(true)


func _exit_tree() -> void:
	portrait(false)


func portrait(on: bool) -> void:
	var w := get_window()
	if w == null or on == _portrait:
		return
	_portrait = on
	var windowed := w.mode == Window.MODE_WINDOWED and DisplayServer.get_name() != "headless"
	if OS.has_feature("mobile"):   # on a phone the screen itself turns upright, and back
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT if on else DisplayServer.SCREEN_LANDSCAPE)
	if on:
		_old_scale = w.content_scale_size
		_old_size = w.size
		_old_aspect = w.content_scale_aspect
		w.content_scale_size = SIZE
		w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
		if windowed:
			var h := w.size.y
			var nw := int(round(h * float(SIZE.x) / float(SIZE.y)))
			w.position += Vector2i((w.size.x - nw) / 2, 0)
			w.size = Vector2i(nw, h)
	else:
		w.content_scale_size = _old_scale
		w.content_scale_aspect = _old_aspect
		if windowed and _old_size != Vector2i.ZERO:
			w.position -= Vector2i((_old_size.x - w.size.x) / 2, 0)
			w.size = _old_size


func is_portrait() -> bool:
	return _portrait


# --- Building -----------------------------------------------------------------------------------------------------

func _fs(n: int) -> int:
	return int(round(n * text_scale))


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_voices = Voices.new()
	add_child(_voices)
	_voices.enabled = bool(save.get("voice_blips", true))
	var bg := _art("wallpaper")
	if bg != null:
		var tr := TextureRect.new()
		tr.texture = bg
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.position = Vector2.ZERO   # fixed to the phone frame, like _draw (the phone's own size can be 0 here)
		tr.size = Vector2(SIZE)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(tr)
		var veil := ColorRect.new()   # keeps the list and bubbles readable over the painting
		veil.color = Color(C_NIGHT, 0.45)
		veil.size = Vector2(SIZE)
		veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(veil)
	if open_who != "" and _has(open_who):
		_open(open_who)
	else:
		_show_list()


func _process(delta: float) -> void:
	_t += delta
	if _dots != null and is_instance_valid(_dots):
		var n := int(_t * 3.0) % 4
		_dots.text = ["·  ·  ·", "•  ·  ·", "·  •  ·", "·  ·  •"][n]


func _draw() -> void:
	if _art("wallpaper") == null:
		draw_rect(Rect2(Vector2.ZERO, Vector2(SIZE)), C_NIGHT)
		for i in 7:   # soft sea light, low on the screen
			draw_circle(Vector2(360 + sin(i * 1.7) * 240, 1100 + i * 30), 260 - i * 20, Color(0.31, 0.58, 0.66, 0.035))
	draw_rect(Rect2(0, 0, SIZE.x, 54), Color(0, 0, 0, 0.25))


func _art(name: String) -> Texture2D:
	var p := "res://assets/phone/ui/%s.png" % name
	return load(p) if ResourceLoader.exists(p) else null


func _clear_page() -> void:
	_gen += 1
	_hurry = false
	_dots = null
	if _page != null and is_instance_valid(_page):
		_page.queue_free()
	_page = Control.new()
	_page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_page.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_page)
	var bar := _label("Halcyon Shore", 15, f_body, C_SOFT)
	bar.position = Vector2(24, 16)
	_page.add_child(bar)
	var ev := _label("Evening %d" % maxi(1, int(save.get("evenings", 0))), 15, f_body, C_SOFT)
	ev.position = Vector2(540, 16)
	ev.size = Vector2(156, 24)
	ev.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_page.add_child(ev)


func _label(t: String, sz: int, f: Font, col: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", _fs(sz))
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _box(col: Color, r := 22, border := Color(0, 0, 0, 0)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.set_corner_radius_all(r)
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 12
	s.content_margin_bottom = 12
	if border.a > 0:
		s.set_border_width_all(2)
		s.border_color = border
	return s


func _button(t: String, cb: Callable, col := C_PLUM, fg := C_PAPER, sz := 20) -> Button:
	var b := Button.new()
	b.text = t
	b.add_theme_font_override("font", f_body)
	b.add_theme_font_size_override("font_size", _fs(sz))
	for st in ["normal", "hover", "pressed", "focus"]:
		var c := col.lightened(0.08) if st == "hover" else col
		b.add_theme_stylebox_override(st, _box(c, 18, C_ROSE if st == "focus" else Color(0, 0, 0, 0)))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, fg)
	b.pressed.connect(cb)
	b.focus_mode = Control.FOCUS_ALL
	return b


func _name(who: String) -> String:
	return PD.GROUP_NAME if who == "crew" else P.person_name(who)


func _color(who: String) -> Color:
	return C_SOFT if who == "crew" else P.person_color(who)


func _avatar(who: String, d := 64) -> Control:
	var tex: Texture2D = _art("avatar_" + who)
	if tex != null:
		var tr := TextureRect.new()
		tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.custom_minimum_size = Vector2(d, d)
		return tr
	var p := Panel.new()
	p.custom_minimum_size = Vector2(d, d)
	var s := StyleBoxFlat.new()
	s.bg_color = _color(who)
	s.set_corner_radius_all(d / 2)
	p.add_theme_stylebox_override("panel", s)
	var l := _label("✦" if who == "crew" else _name(who).substr(0, 1), int(d * 0.42), f_title, C_NIGHT)
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p


func _has(who: String) -> bool:
	for c in P.conversations(save):
		if c.who == who:
			return true
	return false


# --- The list -----------------------------------------------------------------------------------------------------

func _show_list() -> void:
	_clear_page()
	_who = ""
	var t := _label("Messages", 34, f_title, C_PAPER)
	t.position = Vector2(28, 66)
	_page.add_child(t)
	var sc := ScrollContainer.new()
	sc.position = Vector2(0, 130)
	sc.size = Vector2(720, 1000)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_page.add_child(sc)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(720, 0)
	v.add_theme_constant_override("separation", 4)
	sc.add_child(v)
	var convs := P.conversations(save)
	if convs.is_empty():
		var e := _label("Nothing yet. After an evening out, people write.", 20, f_body, C_SOFT)
		e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		e.custom_minimum_size = Vector2(640, 0)
		var m := MarginContainer.new()
		m.add_theme_constant_override("margin_left", 40)
		m.add_child(e)
		v.add_child(m)
	for c in convs:
		v.add_child(_row(c))
	var tabs := HBoxContainer.new()
	tabs.position = Vector2(24, 1150)
	tabs.size = Vector2(672, 90)
	tabs.add_theme_constant_override("separation", 12)
	_page.add_child(tabs)
	var u := Calls.unheard(save)
	for b in [_button("Messages", _show_list, C_ROSE, C_NIGHT), _button("Calls" + ((" · %d" % u) if u > 0 else ""), _show_calls), _button("Put it away", close)]:
		b.custom_minimum_size = Vector2(216, 76)
		tabs.add_child(b)


func _row(c: Dictionary) -> Control:
	var who: String = c.who
	var b := Button.new()
	b.custom_minimum_size = Vector2(720, 108)
	b.flat = true
	b.focus_mode = Control.FOCUS_ALL
	var hl := StyleBoxFlat.new()
	hl.bg_color = Color(1, 1, 1, 0.06)
	b.add_theme_stylebox_override("hover", hl)
	b.add_theme_stylebox_override("focus", hl)
	b.pressed.connect(func(): _open(who))
	var av := _avatar(who, 68)
	av.position = Vector2(26, 20)
	b.add_child(av)
	var n := _label(_name(who), 23, f_body, C_PAPER)
	n.position = Vector2(112, 18)
	b.add_child(n)
	var pv := _label(_preview(who), 18, f_body, C_SOFT)
	pv.position = Vector2(112, 56)
	pv.clip_text = true
	pv.size = Vector2(500, 30)
	pv.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	b.add_child(pv)
	if int(c.unread) > 0 or int(c.waiting) > 0:
		var dot := Panel.new()
		var s := StyleBoxFlat.new()
		s.bg_color = C_ROSE
		s.set_corner_radius_all(14)
		dot.add_theme_stylebox_override("panel", s)
		dot.position = Vector2(650, 40)
		dot.size = Vector2(28, 28)
		b.add_child(dot)
	return b


func _preview(who: String) -> String:
	var last := ""
	for e in P._inbox(save):
		if who == "crew" and e.t == "group" and not (e.lines as Array).is_empty():
			last = "%s: %s" % [_name(e.lines[-1][0]) if str(e.lines[-1][0]) != "n" else "", e.lines[-1][1]]
		elif e.t == "dm" and str(e.id) == who:
			last = str(e.open[-1]) if int(e.pick) < 0 else ("You: " + str(e.opts[e.pick]))
		elif e.t == "chat" and str(e.id) == who:
			if not (e.pend as Array).is_empty():
				last = "New message"
			elif not (e.log as Array).is_empty():
				var l: Dictionary = e.log[-1]
				last = ("You: " if l.f == "me" else "") + (str(l.m) if l.has("m") else "Sent a photo")
	return last


# --- A conversation -----------------------------------------------------------------------------------------------

func _open(who: String) -> void:
	_clear_page()
	_who = who
	var back := _button("‹", _show_list, Color(0, 0, 0, 0), C_PAPER, 40)
	back.position = Vector2(8, 58)
	back.size = Vector2(64, 76)
	_page.add_child(back)
	var av := _avatar(who, 60)
	av.position = Vector2(78, 66)
	_page.add_child(av)
	var n := _label(_name(who), 25, f_body, C_PAPER)
	n.position = Vector2(152, 62)
	_page.add_child(n)
	_sub = _label(_status(who), 16, f_body, C_SOFT)
	_sub.position = Vector2(152, 100)
	_page.add_child(_sub)
	_scroll = ScrollContainer.new()
	_scroll.position = Vector2(0, 150)
	_scroll.size = Vector2(720, 860)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_page.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.custom_minimum_size = Vector2(720, 0)
	_list.add_theme_constant_override("separation", 8)
	_scroll.add_child(_list)
	_list.add_child(_spacer(8))
	_replies = VBoxContainer.new()
	_replies.position = Vector2(20, 1010)
	_replies.size = Vector2(680, 150)
	_replies.alignment = BoxContainer.ALIGNMENT_END
	_replies.add_theme_constant_override("separation", 8)
	_page.add_child(_replies)
	var bar := PanelContainer.new()
	bar.add_theme_stylebox_override("panel", _box(Color(1, 1, 1, 0.1), 30))
	bar.position = Vector2(20, 1176)
	bar.size = Vector2(680, 76)
	bar.custom_minimum_size = Vector2(680, 76)
	_page.add_child(bar)
	_input = _label("", 20, f_body, C_PAPER)
	_input.custom_minimum_size = Vector2(640, 0)
	_input.clip_text = true
	bar.add_child(_input)
	_play(who)


func _status(who: String) -> String:
	if who == "crew":
		return PD.GROUP_SUB
	return STAGE_NAME.get(Stages.stage(save, who), "")


func _spacer(h: int) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c


## Everything in this conversation, oldest first; what hasn't been read yet plays with typing.
func _play(who: String) -> void:
	var g := _gen
	var box := P._inbox(save)
	for i in box.size():
		if g != _gen:
			return
		var e: Dictionary = box[i]
		if who == "crew" and e.t == "group":
			_day(int(e.ev))
			var fresh := not bool(e.get("read", false))
			e.read = true
			for l in e.lines:
				var w: String = str(l[0])
				if w == "n":
					_note(str(l[1]))
					continue
				if fresh:
					await _typing(w, str(l[1]), g)
					if g != _gen:
						return
				_bubble(w, str(l[1]), true, fresh)
		elif e.t == "dm" and str(e.id) == who:
			_day(int(e.ev))
			var fresh := not bool(e.get("read", false))
			e.read = true
			if e.has("note"):   # the note you slipped under her door last night (your_notes.gd)
				_note("You left a note under her door: \"%s\"" % str(e.note))
			for t in e.open:
				if fresh:
					await _typing(who, str(t), g)
					if g != _gen:
						return
				_bubble(who, str(t), false, fresh)
			if int(e.pick) >= 0:
				_bubble("me", str(e.opts[e.pick]), false, false)
				for t in e.back:
					_bubble(who, str(t), false, false)
			else:
				var k: int = await _ask(e.opts, g)
				if g != _gen:
					return
				var back := P.reply(save, i, k)
				await _send(str(e.opts[k]), g)
				for t in back:
					await _typing(who, str(t), g)
					if g != _gen:
						return
					_bubble(who, str(t), false, true)
		elif e.t == "chat" and str(e.id) == who:
			_day(int(e.ev))
			e.read = true
			for l in e.log:
				_logged(who, l)
			while g == _gen:
				while not (e.pend as Array).is_empty() and g == _gen:
					var m = e.pend[0]
					if m is String and m == "~":
						await _typing(who, "a long pause", g, true)
					else:
						await _typing(who, str(m.c) if m is Dictionary else str(m), g)
					if g != _gen:
						return
					P.chat_pop(save, i)
					if not (m is String and m == "~"):
						_logged(who, e.log[-1], true)
				var opts := P.chat_opts(save, i)
				if opts.is_empty():
					break
				var k: int = await _ask(opts, g)
				if g != _gen:
					return
				P.chat_reply(save, i, k)
				await _send(opts[k], g)
	_sub.text = _status(who) if is_instance_valid(_sub) else ""


func _logged(who: String, l: Dictionary, fresh := false) -> void:
	if l.f == "me":
		_bubble("me", str(l.m), false, fresh)
	elif l.has("p"):
		_photo(who, str(l.p), str(l.c), fresh)
	else:
		_bubble(who, str(l.m), false, fresh)


func _day(ev: int) -> void:
	_note("Evening %d" % maxi(1, ev))


func _note(t: String) -> void:
	var l := _label(t, 15, f_body, C_SOFT)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size = Vector2(720, 30)
	_list.add_child(l)


## A message bubble. who "me" is yours (right, rose); a group bubble shows the sender's name.
func _bubble(who: String, text: String, named := false, fresh := false) -> void:
	var mine := who == "me"
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END if mine else BoxContainer.ALIGNMENT_BEGIN
	row.add_theme_constant_override("separation", 10)
	if not mine:
		row.add_child(_spacer(0))
		row.get_child(0).custom_minimum_size = Vector2(14, 0)
		if named:
			var av := _avatar(who, 44)
			av.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			row.add_child(av)
	var pc := PanelContainer.new()
	var col := C_MINE if mine else Color(C_PAPER, 0.95)
	pc.add_theme_stylebox_override("panel", _box(col, 24))
	var v := VBoxContainer.new()
	pc.add_child(v)
	if named and not mine:
		v.add_child(_label(_name(who), 15, f_body, _color(who).darkened(0.35)))
	var l := _label(text, 21, f_body, C_NIGHT if mine else C_INK)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var w := f_body.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(21)).x + 4
	l.custom_minimum_size = Vector2(minf(w, 470.0), 0)
	v.add_child(l)
	row.add_child(pc)
	if mine:
		row.add_child(_spacer(0))
		row.get_child(-1).custom_minimum_size = Vector2(14, 0)
	_list.add_child(row)
	if fresh and not reduced:
		pc.modulate.a = 0.0
		pc.pivot_offset = Vector2(0 if not mine else 400, 20)
		pc.scale = Vector2(0.94, 0.94)
		var tw := create_tween().set_parallel()
		tw.tween_property(pc, "modulate:a", 1.0, 0.18)
		tw.tween_property(pc, "scale", Vector2.ONE, 0.18)
	if fresh and not mine:
		_chirp(who, text)
	_to_bottom()


func _photo(who: String, key: String, caption: String, fresh := false) -> void:
	var row := HBoxContainer.new()
	row.add_child(_spacer(0))
	row.get_child(0).custom_minimum_size = Vector2(14, 0)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _box(Color(C_PAPER, 0.95), 24))
	var v := VBoxContainer.new()
	pc.add_child(v)
	var p := "res://assets/phone/photos/%s_%s.png" % [who, key]
	var pic: Control
	if ResourceLoader.exists(p):
		var tr := TextureRect.new()
		tr.texture = load(p)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic = tr
	else:   # until the art desk paints it: a soft card in their colour
		var ph := Panel.new()
		var s := StyleBoxFlat.new()
		s.bg_color = _color(who).lerp(C_NIGHT, 0.35)
		s.set_corner_radius_all(14)
		ph.add_theme_stylebox_override("panel", s)
		var cam := _label("photo", 22, f_hand, Color(C_PAPER, 0.8))
		cam.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		cam.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cam.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ph.add_child(cam)
		pic = ph
	pic.custom_minimum_size = Vector2(420, 315)
	v.add_child(pic)
	var c := _label(caption, 17, f_hand, C_INK)
	c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	c.custom_minimum_size = Vector2(420, 0)
	v.add_child(c)
	row.add_child(pc)
	_list.add_child(row)
	if fresh:
		_chirp(who, caption)
	_to_bottom()


func _to_bottom() -> void:
	if _scroll == null:
		return
	await get_tree().process_frame
	if is_instance_valid(_scroll):
		_scroll.scroll_vertical = int(_scroll.get_v_scroll_bar().max_value)


func _chirp(who: String, text: String) -> void:
	if not Voices.KEYBOARD.has(who):
		return
	var t := text.strip_edges()
	for k in mini(2, t.length()):
		_voices.blip(who, t[k], "bright" if k == 1 else "neutral")


func _wait(sec: float, g: int) -> void:
	var left := sec
	while left > 0.0 and g == _gen:
		await get_tree().process_frame
		left -= get_process_delta_time() * (6.0 if _hurry else 1.0)


## They are typing (dots in a bubble, "typing…" under their name) for as long as text would take them.
## stop: typing that stops and starts again, and sends nothing.
func _typing(who: String, text: String, g: int, stop := false) -> void:
	if reduced:
		return
	var ty: Dictionary = TYPING.get(who, {"per": 0.04, "max": 2.4, "doubt": 0})
	var dur := clampf(text.length() * float(ty.per), 0.6, float(ty.max))
	if bool(ty.get("burst", false)) and text.length() < 30:
		dur *= 0.6
	_hurry = false
	await _wait(0.35, g)
	_show_typing(who, true)
	if stop:
		await _wait(1.1, g)
		_show_typing(who, false)
		await _wait(0.9, g)
		return
	if int(ty.doubt) > 0 and text.length() > int(ty.doubt):   # she stops, thinks, and starts again
		await _wait(dur * 0.5, g)
		_show_typing(who, false)
		await _wait(0.8, g)
		_show_typing(who, true)
	await _wait(dur, g)
	_show_typing(who, false)


func _show_typing(who: String, on: bool) -> void:
	if not is_instance_valid(_list):
		return
	if _typing_row != null and is_instance_valid(_typing_row):
		_typing_row.queue_free()
		_typing_row = null
		_dots = null
	if is_instance_valid(_sub):
		_sub.text = ("%s is typing…" % _name(who)) if on else _status(_who)
	if not on:
		return
	var row := HBoxContainer.new()
	row.add_child(_spacer(0))
	row.get_child(0).custom_minimum_size = Vector2(14, 0)
	var pc := PanelContainer.new()
	pc.add_theme_stylebox_override("panel", _box(Color(C_PAPER, 0.75), 24))
	_dots = _label("·  ·  ·", 34, f_body, C_INK)
	pc.add_child(_dots)
	row.add_child(pc)
	_list.add_child(row)
	_typing_row = row
	_to_bottom()


## Reply options as cards above the input bar; resolves to the index picked.
signal _picked(k: int)


func _ask(opts: Array, g: int) -> int:
	for c in _replies.get_children():
		c.queue_free()
	for k in opts.size():
		var b := _button(str(opts[k]), func(): _picked.emit(k), Color(C_PAPER, 0.92), C_INK, 19)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(680, 56)
		_replies.add_child(b)
	_replies.position.y = 1160 - opts.size() * 64
	_scroll.size.y = _replies.position.y - 160
	_to_bottom()
	if _replies.get_child_count() > 0:
		(_replies.get_child(0) as Button).grab_focus()
	var k: int = await _picked
	for c in _replies.get_children():
		c.queue_free()
	_scroll.size.y = 860
	return k


## Your reply types into the input bar, sends, and is Seen before they answer.
func _send(text: String, g: int) -> void:
	if not reduced:
		for n in range(1, text.length() + 1, 2):
			if g != _gen:
				return
			_input.text = text.substr(0, n)
			await _wait(0.018, g)
	_input.text = ""
	_bubble("me", text, false, true)
	if reduced:
		return
	await _wait(0.7, g)
	var seen := _label("Seen", 14, f_body, C_SOFT)
	seen.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	seen.custom_minimum_size = Vector2(696, 20)
	if is_instance_valid(_list):
		_list.add_child(seen)
	_to_bottom()


# --- Calls --------------------------------------------------------------------------------------------------------

func _show_calls() -> void:
	_clear_page()
	_who = ""
	var t := _label("Calls", 34, f_title, C_PAPER)
	t.position = Vector2(28, 66)
	_page.add_child(t)
	var sc := ScrollContainer.new()
	sc.position = Vector2(0, 130)
	sc.size = Vector2(720, 1000)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_page.add_child(sc)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(720, 0)
	sc.add_child(v)
	var st = save.get("calls", {})
	var answered: Array = st.get("answered", []) if st is Dictionary and st.get("answered") is Array else []
	var any := false
	for vm in Calls.voicemails(save):
		any = true
		v.add_child(_call_row(str(vm.id), "Voicemail · %s" % vm.title, not bool(vm.heard), func(): _voicemail(vm)))
	for key in answered:
		var c := Calls.call_by_key(str(key))
		if c.is_empty():
			continue
		var id := str(key).split("_")[0]
		any = true
		v.add_child(_call_row(id, "Late call · %s" % c.title, false, func(): _transcript(id, str(key))))
	if not any:
		var e := _label("No calls yet. Some nights, someone rings.", 20, f_body, C_SOFT)
		e.position = Vector2(40, 10)
		v.add_child(e)
	var tabs := HBoxContainer.new()
	tabs.position = Vector2(24, 1150)
	tabs.add_theme_constant_override("separation", 12)
	_page.add_child(tabs)
	for b in [_button("Messages", _show_list), _button("Calls", _show_calls, C_ROSE, C_NIGHT), _button("Put it away", close)]:
		b.custom_minimum_size = Vector2(216, 76)
		tabs.add_child(b)


func _call_row(who: String, title: String, new: bool, cb: Callable) -> Control:
	var b := Button.new()
	b.flat = true
	b.custom_minimum_size = Vector2(720, 100)
	b.pressed.connect(cb)
	var av := _avatar(who, 60)
	av.position = Vector2(26, 20)
	b.add_child(av)
	var n := _label(_name(who), 22, f_body, C_ROSE if new else C_PAPER)
	n.position = Vector2(104, 16)
	b.add_child(n)
	var s := _label(title, 17, f_body, C_SOFT)
	s.position = Vector2(104, 54)
	b.add_child(s)
	return b


func _voicemail(vm: Dictionary) -> void:
	Calls.mark_heard(save, str(vm.key))
	_open_call_page(str(vm.id), "Voicemail")
	var g := _gen
	await _typing(str(vm.id), str(vm.text), g)
	if g == _gen:
		_bubble(str(vm.id), str(vm.text), false, true)


func _transcript(id: String, key: String) -> void:
	_open_call_page(id, "Late call")
	var c := Calls.call_by_key(key)
	var st = save.get("calls", {})
	var picks: Array = (st.get("picks", {}) as Dictionary).get(key, []) if st is Dictionary and st.get("picks") is Dictionary else []
	var a1 := 0
	var a2 := 0
	if picks.size() > 0:
		for k in (c.ask as Array).size():
			if Calls.label(save, c.ask[k]) == str(picks[0]):
				a1 = k
	if picks.size() > 1:
		for k in (c.ask2 as Array).size():
			if Calls.label(save, c.ask2[k]) == str(picks[1]):
				a2 = k
	for l in Calls.script_for(save, c, a1, a2):
		_bubble("me" if l[0] == "you" else id, str(l[1]), false, false)


func _open_call_page(id: String, what: String) -> void:
	_clear_page()
	_who = id
	var back := _button("‹", _show_calls, Color(0, 0, 0, 0), C_PAPER, 40)
	back.position = Vector2(8, 58)
	_page.add_child(back)
	var n := _label("%s · %s" % [_name(id), what], 24, f_body, C_PAPER)
	n.position = Vector2(84, 70)
	_page.add_child(n)
	_sub = _label("", 16, f_body, C_SOFT)
	_sub.position = Vector2(84, 104)
	_page.add_child(_sub)
	_scroll = ScrollContainer.new()
	_scroll.position = Vector2(0, 150)
	_scroll.size = Vector2(720, 1100)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_page.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.custom_minimum_size = Vector2(720, 0)
	_list.add_theme_constant_override("separation", 8)
	_scroll.add_child(_list)


# --- Input and closing --------------------------------------------------------------------------------------------

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			if _who != "":
				_show_list()
			else:
				close()
		elif e.keycode in [KEY_SPACE, KEY_ENTER]:
			_hurry = true
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		_hurry = true


func close() -> void:
	_gen += 1
	portrait(false)
	finished.emit()
