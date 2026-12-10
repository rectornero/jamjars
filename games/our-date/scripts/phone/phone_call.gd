extends "res://scripts/features/calls.gd"
## A late call on the phone, upright (Nero 9 Dec 00:14: "The game turns vertical when in phone mode").
## The same call as calls.gd (same words, same rules, same save, same public API: pick_up, let_ring, choose,
## goodnight, lines_shown, signal finished), drawn as an incoming call on the phone instead of the bedside set:
## their name and picture, rings that pulse while it rings, their voice as a line in their colour, and what they
## say as captions that type out with their keyboard voice (voices.gd), so the call has a sound in the cloud too.
## Calls.make() opens this one; pass opts.landscape = true for the old bedside screen.
## Art hooks (GPT Images, art desk): assets/phone/ui/wallpaper.png, assets/phone/ui/avatar_<id>.png.

const Voices := preload("res://scripts/features/voices.gd")
const SIZE := Vector2i(720, 1280)
const C_GREEN := Color("#5fae7a")

var _voices
var _caps: Array = []          # caption RichTextLabels still typing, in order
var _old_scale := Vector2i.ZERO
var _old_size := Vector2i.ZERO
var _old_aspect := 0
var _portrait := false


func _enter_tree() -> void:
	portrait(true)


func _exit_tree() -> void:
	portrait(false)


## Same as phone.gd: the window turns upright while the call is open and turns back after.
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


func _art(name: String) -> Texture2D:
	var p := "res://assets/phone/ui/%s.png" % name
	return load(p) if ResourceLoader.exists(p) else null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_voices = Voices.new()
	add_child(_voices)
	_voices.enabled = bool(save.get("voice_blips", true))
	_voices.reduced = reduced
	if call_d.is_empty():
		_done = true
		finished.emit.call_deferred(false)
		return
	var bg := _art("wallpaper")
	if bg != null:
		var tr := TextureRect.new()
		tr.texture = bg
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tr.modulate = Color(1, 1, 1, 0.35)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(tr)
	var av := _art("avatar_" + caller)
	if av != null:
		var a := TextureRect.new()
		a.texture = av
		a.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		a.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		a.position = Vector2(270, 210)
		a.size = Vector2(180, 180)
		a.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(a)
	var col := VBoxContainer.new()
	col.position = Vector2(30, 540)
	col.size = Vector2(660, 716)
	col.add_theme_constant_override("separation", 10)
	add_child(col)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.custom_minimum_size = Vector2(640, 0)
	_list.add_theme_constant_override("separation", 10)
	_scroll.add_child(_list)
	_choices = VBoxContainer.new()
	_choices.add_theme_constant_override("separation", 8)
	col.add_child(_choices)
	_row = HBoxContainer.new()
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.add_theme_constant_override("separation", 16)
	col.add_child(_row)
	_add_line(["n", "Your phone buzzes on the bedside table. Everyone else is asleep."])
	_add_line(["n", "%s is calling." % cname()])
	_buttons()


func _unhandled_input(e: InputEvent) -> void:
	var hurry: bool = e.is_action_pressed("ui_accept") or (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT)
	if hurry and _voices != null and _voices.busy():
		_voices.finish()
		get_viewport().set_input_as_handled()
		return
	super._unhandled_input(e)


func _button(t: String, cb: Callable, primary := false, wide := false) -> Button:
	var b: Button = super._button(t, cb, primary, wide)
	b.add_theme_font_size_override("font_size", _fs(24 if primary else 22))
	if wide:
		b.custom_minimum_size = Vector2(640, 0)
	else:
		b.custom_minimum_size = Vector2(240, 64)
	if t == "Pick up":
		_tint(b, C_GREEN)
	return b


func _tint(b: Button, c: Color) -> void:
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb: StyleBoxFlat = (b.get_theme_stylebox(st) as StyleBoxFlat).duplicate()
		sb.bg_color = c.lightened(0.12) if st in ["hover", "focus"] else (c.darkened(0.1) if st == "pressed" else c)
		sb.border_color = C_GOLD if st != "normal" else c.darkened(0.25)
		sb.set_corner_radius_all(32)
		b.add_theme_stylebox_override(st, sb)


## A caption: theirs on the left in their colour (typed out with their keyboard voice), yours on the right,
## what happens around the call in small italics down the middle.
func _add_line(l: Array) -> void:
	_shown += 1
	_speaker = str(l[0])
	var txt: String = str(l[1]).replace("[", "[lb]")
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.scroll_active = false
	rt.add_theme_font_override("normal_font", f_body)
	rt.add_theme_font_override("italics_font", f_body)
	rt.add_theme_font_size_override("normal_font_size", _fs(24))
	rt.add_theme_font_size_override("italics_font_size", _fs(21))
	var wrap := MarginContainer.new()
	match _speaker:
		"n":
			rt.custom_minimum_size = Vector2(600, 0)
			rt.text = "[center][i][color=#cdb8de]%s[/color][/i][/center]" % txt
			wrap.add_theme_constant_override("margin_left", 20)
			_list.add_child(wrap)
			wrap.add_child(rt)
		"you":
			rt.custom_minimum_size = Vector2(500, 0)
			rt.text = "[right]%s[/right]" % txt
			rt.add_theme_color_override("default_color", C_PAPER)
			_list.add_child(_bubble(rt, C_ROSE.darkened(0.2), true))
		_:
			rt.custom_minimum_size = Vector2(540, 0)
			rt.text = txt
			rt.add_theme_color_override("default_color", C_INK)
			_list.add_child(_bubble(rt, person_color(_speaker).lightened(0.55), false))
			_talk_left = clampf(txt.length() * 0.045, 1.2, 6.0)
			if is_inside_tree() and _voices != null:
				_voices.finish()
				_voices.type_line(rt, _speaker, "neutral")
	if _scroll.is_inside_tree():
		_scroll_down.call_deferred()
	queue_redraw()


func _bubble(rt: RichTextLabel, c: Color, mine: bool) -> Control:
	var row := HBoxContainer.new()
	if mine:
		row.alignment = BoxContainer.ALIGNMENT_END
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = c
	sb.set_corner_radius_all(22)
	if mine:
		sb.corner_radius_bottom_right = 6
	else:
		sb.corner_radius_bottom_left = 6
	sb.content_margin_left = 18; sb.content_margin_right = 18
	sb.content_margin_top = 10; sb.content_margin_bottom = 10
	p.add_theme_stylebox_override("panel", sb)
	p.add_child(rt)
	row.add_child(p)
	return row


func next_line() -> void:
	if _voices != null and _voices.busy():
		_voices.finish()
		return
	super.next_line()


func let_ring() -> void:
	if state != "ring":
		return
	record(save, caller, false)
	state = "rang"
	_add_line(["n", "You let it ring. Four buzzes, five. Then quiet."])
	_add_line(["n", "One voicemail from %s. It keeps: play it any time from your phone, under Calls." % cname()])
	_buttons()


func _hang_up() -> void:
	state = "end"
	_talk_left = 0.0
	record(save, caller, true, _picks)
	_add_line(["n", "The call ends. The screen stays warm in your hand a little longer."])
	_buttons()


func _draw() -> void:
	var col := person_color(caller)
	if _art("wallpaper") == null:
		for i in 32:
			draw_rect(Rect2(0, i * 40.0, SIZE.x, 41), C_NIGHT.lerp(col.darkened(0.7), i / 31.0 * 0.6))
	draw_rect(Rect2(0, 0, SIZE.x, 54), Color(0, 0, 0, 0.25))
	var ringing := state == "ring"
	var lifted := state in ["talk", "ask", "ask2"]
	# their name and what the call is doing
	draw_string(f_title, Vector2(0, 118), cname(), HORIZONTAL_ALIGNMENT_CENTER, SIZE.x, 46, C_PAPER)
	var sub := "calling…" if ringing else ("on the line" if lifted else ("voicemail waiting" if state == "rang" else "call ended"))
	draw_string(f_body, Vector2(0, 158), sub, HORIZONTAL_ALIGNMENT_CENTER, SIZE.x, 22, col.lightened(0.35))
	# their picture (a drawn initial until the art lands), with rings that pulse outward while it rings
	var c := Vector2(360, 300)
	if ringing:
		for k in 3:
			var ph := 0.0 if reduced else fmod(_t * 0.6 + k / 3.0, 1.0)
			draw_arc(c, 96 + ph * 50.0, 0, TAU, 64, Color(col, 0.5 * (1.0 - ph)), 3.0, true)
	if _art("avatar_" + caller) == null:
		draw_circle(c, 90, col)
		draw_string(f_title, c + Vector2(-100, 28), cname().substr(0, 1), HORIZONTAL_ALIGNMENT_CENTER, 200, 76, C_NIGHT)
	else:
		draw_arc(c, 92, 0, TAU, 64, col, 4.0, true)
	# their voice
	var band := Rect2(60, 420, 600, 90)
	if lifted:
		var amp := _talk if _speaker == caller else 0.08
		draw_voice(self, band, col, amp, 0.0 if reduced else _t)
	else:
		draw_line(Vector2(band.position.x, band.get_center().y), Vector2(band.end.x, band.get_center().y), Color(col, 0.35), 2.0, true)


## Back to sleep: the game turns back to landscape at once, before the morning screens build themselves.
func _close() -> void:
	if _done:
		return
	portrait(false)
	super._close()
