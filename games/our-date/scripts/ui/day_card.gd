extends Control
## A short title card that opens a part of the day (UX pass 10 Dec, story flow): "Day 5 · morning on Halcyon
## Shore" before the first morning screen, "Evening 5 · the lanterns are coming on" before the Ship's Log picker.
## A warm veil in the colours of that time of day, a title, a handwritten line and one small line of mood.
## It sits over the screen that is already built underneath, holds about a second and a half, then lifts.
## A tap (or any key) lifts it at once. Claude's build of Nero's open story-flow question (option A), 10 Dec.

signal done

const SKIES := {
	"morning": [Color("#ffd9b0"), Color("#f4b3c2")],
	"evening": [Color("#3a2450"), Color("#b8607e")],
}
const INKS := {"morning": [Color("#4a2840"), Color("#9a4f72")], "evening": [Color("#fff1e0"), Color("#ffc8d8")]}

var part := "morning"
var _going := false
var _veil_top: Color
var _veil_bot: Color


func setup(p_part: String, title: String, line: String, mood: String, fonts: Dictionary, reduced: bool) -> void:
	part = p_part if SKIES.has(p_part) else "morning"
	_veil_top = SKIES[part][0]
	_veil_bot = SKIES[part][1]
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(v)
	for row in [[title, fonts.title, 64, INKS[part][0]], [line, fonts.hand, 46, INKS[part][1]], [mood, fonts.body, 22, Color(INKS[part][0], 0.75)]]:
		if String(row[0]) == "":
			continue
		var l := Label.new()
		l.text = row[0]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.add_theme_font_override("font", row[1])
		l.add_theme_font_size_override("font_size", row[2])
		l.add_theme_color_override("font_color", row[3])
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(l)
	modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 1.0, 0.12 if reduced else 0.3).set_trans(Tween.TRANS_SINE)
	tw.tween_interval(1.0 if reduced else 1.5)
	tw.tween_callback(leave)


func _gui_input(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.pressed) or (e is InputEventScreenTouch and e.pressed):
		accept_event()
		leave()


func _unhandled_key_input(e: InputEvent) -> void:
	if e.pressed and not e.echo:
		get_viewport().set_input_as_handled()
		leave()


func leave() -> void:
	if _going:
		return
	_going = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tw := create_tween()
	tw.tween_property(self, "modulate:a", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func():
		done.emit()
		queue_free())


func _draw() -> void:
	var h := size.y
	for i in 24:   # a soft sky, top to bottom, a little see-through so the screen below shows faintly
		var a := 0.9
		var y0 := floorf(h * i / 24.0)
		var y1 := floorf(h * (i + 1) / 24.0)   # bands meet edge to edge: an overlap would show as a darker line through the see-through veil
		draw_rect(Rect2(0, y0, size.x, y1 - y0), Color(_veil_top.lerp(_veil_bot, i / 23.0), a))
	var c := size * Vector2(0.5, 0.5)
	for k in 3:   # a faint glow behind the words
		draw_circle(c, 260.0 - k * 70.0, Color(1, 1, 1, 0.05))
