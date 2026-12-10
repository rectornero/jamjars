extends Control
## The date's log (pink-pen "log" on the letter paper): the lines so far on a tall sheet of the same
## letter paper over a soft dark veil. "close", a tap outside the sheet, Escape or L closes it.

signal closed

const LetterBox := preload("res://scripts/ui/letter_box.gd")
const PenButton := preload("res://scripts/ui/pen_button.gd")

var _reduced := false


func setup(lines: Array, colors: Dictionary, default_color: Color, f_body: Font, f_hand: Font, body_size: int, reduced: bool) -> void:
	_reduced = reduced
	mouse_filter = Control.MOUSE_FILTER_PASS   # taps fall through to main, which closes it
	var veil := ColorRect.new()
	veil.color = Color(0.08, 0.04, 0.12, 0.62)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(veil)
	var paper := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = LetterBox.PAPER
	sb.set_corner_radius_all(6)
	sb.shadow_color = LetterBox.SHADOW
	sb.shadow_size = 26
	sb.shadow_offset = Vector2(0, 14)
	sb.border_color = Color("#eadcc4")
	sb.set_border_width_all(1)
	var painted := LetterBox.paper_style("res://assets/ui/log_paper.png", 60, 60)
	if painted:   # the art desk's painted sheet, with the flat box only for the shadow underneath
		var under := Panel.new()
		sb.bg_color = Color(sb.bg_color, 0.0)
		sb.border_color = Color(0, 0, 0, 0)
		under.add_theme_stylebox_override("panel", sb)
		under.position = Vector2(246, 46)
		under.size = Vector2(788, 628)
		under.rotation = deg_to_rad(0.3)
		under.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(under)
		paper.add_theme_stylebox_override("panel", painted)
	else:
		paper.add_theme_stylebox_override("panel", sb)
	paper.position = Vector2(240, 40)
	paper.size = Vector2(800, 640)
	paper.mouse_filter = Control.MOUSE_FILTER_STOP   # taps on the sheet (scrolling) keep it open
	paper.rotation = deg_to_rad(0.3)
	add_child(paper)
	var head := Label.new()
	head.text = "Tonight so far"
	head.add_theme_font_override("font", f_hand)
	head.add_theme_font_size_override("font_size", 34)
	head.add_theme_color_override("font_color", PenButton.PINK_DARK)
	head.position = Vector2(40, 18)
	paper.add_child(head)
	var close: Control = PenButton.new()
	close.setup("close", "close", f_hand, 22)
	close.position = Vector2(800 - 40 - close.size.x, 26)
	close.pressed.connect(func(): closed.emit())
	paper.add_child(close)
	var sc := ScrollContainer.new()
	sc.position = Vector2(40, 72)
	sc.size = Vector2(720, 540)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	paper.add_child(sc)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(700, 0)
	v.add_theme_constant_override("separation", 12)
	sc.add_child(v)
	for l in lines:
		var rt := RichTextLabel.new()
		rt.bbcode_enabled = true
		rt.fit_content = true
		rt.scroll_active = false
		rt.custom_minimum_size = Vector2(700, 0)
		rt.mouse_filter = Control.MOUSE_FILTER_PASS
		rt.add_theme_font_override("normal_font", f_body)
		rt.add_theme_font_override("italics_font", f_body)
		rt.add_theme_font_override("bold_font", f_hand)
		rt.add_theme_font_size_override("normal_font_size", body_size)
		rt.add_theme_font_size_override("italics_font_size", body_size - 1)
		rt.add_theme_font_size_override("bold_font_size", body_size + 6)
		rt.add_theme_color_override("default_color", LetterBox.INK)
		var who := String(l[0])
		var txt := String(l[1]).replace("[", "[lb]")
		if who == "":
			rt.text = "[i][color=#6a5a70]%s[/color][/i]" % txt
		else:
			var c: Color = colors.get(who, default_color)
			rt.text = "[b][color=#%s]%s[/color][/b]   %s" % [c.darkened(0.25).to_html(false), who, txt]
		v.add_child(rt)
	_to_end.call_deferred(sc)
	if not reduced:
		modulate = Color(1, 1, 1, 0)
		create_tween().tween_property(self, "modulate:a", 1.0, 0.22)


func _to_end(sc: ScrollContainer) -> void:
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if is_instance_valid(sc):
		sc.scroll_vertical = int(sc.get_v_scroll_bar().max_value)


func leave() -> void:
	if _reduced:
		queue_free()
		return
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.18)
	tw.tween_callback(queue_free)
