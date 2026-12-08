extends RefCounted
## Photos they send (Nero-approved): after some evenings and milestones a date sends you a photo, with a line in
## their own voice. Four a date, 32 in all (words in photos_data.gd, art brief in art-requests/photos.md).
## Each one goes into the Moments album through Album.add(save, id, "photo_<key>", title), so it shows there with
## res://assets/album/<id>_photo_<key>.png when the art desk has drawn it, or the album's placeholder card.
## At most one photo an evening; each once per shore leave (the album keeps them across leaves). No clock.
##
## API (wiring: DECISIONS.md "v1.5 closeness"):
##   Photos.after_evening(save, id, activity) -> {} or {id, key, title, caption}
##        call once an evening has been counted (after save.evenings goes up and the milestone is in the album).
##        activity: "date", "help", "rest", "night", "game" ("declined" counts for nothing).
##   Photos.result_line(ph) -> String          "Mara sent you a photo: A letter to Nadir."
##   Photos.make_note(ph, text_scale) -> Control   that line, the caption and a "Look at it" button for the result card
##   Photos.make_view(ph, opts) -> Control     full-screen print with the caption; signals closed
##   Photos.caption_for(save, id, key) -> String   the sender's line for an album moment "photo_<key>" (or "")
## Save key "photos": {leave, count {id: evenings with them}, sent {id: [keys]}, last (evening), log [..]}.

const D := preload("res://scripts/data.gd")
const PD := preload("res://scripts/features/photos_data.gd")
const Album := preload("res://scripts/features/album.gd")

const KEY := "photos"
const PREFIX := "photo_"

const C_INK := Color("#2b1d2e")
const C_PLUM := Color("#3a2450")
const C_PAPER := Color("#f5e9d4")
const C_ROSE := Color("#e46b8a")
const C_GOLD := Color("#e8b45a")
const C_NIGHT := Color("#22152f")


static func state(save: Dictionary) -> Dictionary:
	if not save.has(KEY) or not (save[KEY] is Dictionary):
		save[KEY] = {}
	var st: Dictionary = save[KEY]
	var leave := int(save.get("leaves", 1))
	if int(st.get("leave", -1)) != leave:   # a new shore leave: counts and sent photos start over, the log stays
		st["leave"] = leave
		st["count"] = {}
		st["sent"] = {}
		st["last"] = -1
	for k in ["count", "sent"]:
		if not (st.get(k) is Dictionary):
			st[k] = {}
	if not (st.get("log") is Array):
		st["log"] = []
	return st


static func list(id: String) -> Array:
	return PD.PHOTOS.get(id, [])


static func find(id: String, key: String) -> Dictionary:
	for p in list(id):
		if p.key == key:
			return p
	return {}


static func album_key(key: String) -> String:
	return PREFIX + key


static func picture_path(id: String, key: String) -> String:
	return Album.picture_path(id, album_key(key))


static func evenings_with(save: Dictionary, id: String) -> int:
	return int(state(save).count.get(id, 0))


static func sent(save: Dictionary, id: String) -> Array:
	return state(save).sent.get(id, [])


static func _ready_now(save: Dictionary, id: String, p: Dictionary, activity: String, n: int) -> bool:
	var w: Dictionary = p.get("when", {})
	if w.has("moment"):
		return Album.has(save, id, String(w.moment))
	if n < int(w.get("after", 1)):
		return false
	if w.has("acts"):
		return (w.acts as Array).has(activity)
	return true


## Call once an evening with id has been counted. Returns the photo they send tonight, or {}.
static func after_evening(save: Dictionary, id: String, activity: String) -> Dictionary:
	if not PD.PHOTOS.has(id) or activity == "declined":
		return {}
	var st := state(save)
	var n := int(st.count.get(id, 0)) + 1
	st.count[id] = n
	var ev := int(save.get("evenings", 0))
	if int(st.get("last", -1)) == ev:
		return {}   # one photo an evening
	var done: Array = st.sent.get(id, [])
	for p in list(id):
		if done.has(p.key) or not _ready_now(save, id, p, activity, n):
			continue
		if not Album.add(save, id, album_key(p.key), String(p.title)):
			done.append(p.key)   # already in this leave's album: count it as sent
			st.sent[id] = done
			continue
		done.append(p.key)
		st.sent[id] = done
		st["last"] = ev
		var ph := {"id": id, "key": String(p.key), "title": String(p.title), "caption": String(p.caption)}
		var rec := ph.duplicate()
		rec["evening"] = ev
		rec["leave"] = int(save.get("leaves", 1))
		st.log.append(rec)
		return ph
	return {}


static func caption_for(save: Dictionary, id: String, key: String) -> String:
	var k := key.trim_prefix(PREFIX)
	var p := find(id, k)
	return String(p.caption) if not p.is_empty() else ""


static func _who(id: String) -> String:
	return String(D.CAST[id].name) if D.CAST.has(id) else id.capitalize()


static func _colour(id: String) -> Color:
	return Color(String(D.CAST[id].color)) if D.CAST.has(id) else C_ROSE


static func result_line(ph: Dictionary) -> String:
	if ph.is_empty():
		return ""
	return PD.SENT % [_who(String(ph.id)), String(ph.title)]


static func _font(path: String) -> Font:
	return load(path) if ResourceLoader.exists(path) else ThemeDB.fallback_font


static func _label(t: String, size: int, font: Font, col: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


static func _button(t: String, size: int, primary := false) -> Button:
	var b := Button.new()
	b.text = t
	b.add_theme_font_override("font", _font("res://assets/fonts/Cinzel.ttf" if primary else "res://assets/fonts/Nunito.ttf"))
	b.add_theme_font_size_override("font_size", size)
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		var base := C_ROSE if primary else C_PAPER
		sb.bg_color = base.lightened(0.12) if st in ["hover", "focus"] else (base.darkened(0.12) if st == "pressed" else base)
		sb.set_corner_radius_all(18)
		sb.border_color = C_GOLD if st != "normal" else C_ROSE
		sb.set_border_width_all(2)
		sb.content_margin_left = 14; sb.content_margin_right = 14
		sb.content_margin_top = 5; sb.content_margin_bottom = 5
		b.add_theme_stylebox_override(st, sb)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, C_PAPER if primary else C_INK)
	return b


## For the result card's right page: who sent what, their line, and a button that opens the print.
static func make_note(ph: Dictionary, ts := 1.0) -> Control:
	var v := VBoxContainer.new()
	v.name = "PhotoNote"
	v.add_theme_constant_override("separation", 2)
	if ph.is_empty():
		v.visible = false
		return v
	var hand := _font("res://assets/fonts/Caveat.ttf")
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	var l := _label(result_line(ph), roundi(18 * ts), hand, _colour(String(ph.id)).darkened(0.4))
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.custom_minimum_size = Vector2(340, 0)
	h.add_child(l)
	var b := _button(PD.LOOK, roundi(13 * ts))
	b.name = "LookPhoto"
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(func():
		var view := make_view(ph, {"text_scale": ts})
		v.get_viewport().add_child(view))
	h.add_child(b)
	var c := _label("“%s”" % String(ph.caption), roundi(16 * ts), hand, Color(C_INK, 0.75))
	c.name = "Caption"
	c.custom_minimum_size = Vector2(480, 0)
	v.add_child(c)
	return v


## A full-screen print: the picture (or a code-drawn placeholder in their colour) and their caption underneath.
static func make_view(ph: Dictionary, opts := {}) -> Control:
	var ts := float(opts.get("text_scale", 1.0))
	var id := String(ph.get("id", ""))
	var key := String(ph.get("key", ""))
	var col := _colour(id)
	var view := PhotoView.new()
	view.name = "PhotoView"
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	view.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(C_NIGHT, 0.7)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	view.add_child(dim)
	var card := PanelContainer.new()
	card.name = "Print"
	card.position = Vector2(300, 40)
	card.custom_minimum_size = Vector2(680, 0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#fffaf0")
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(18)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(3, 5)
	card.add_theme_stylebox_override("panel", sb)
	card.pivot_offset = Vector2(340, 300)
	card.rotation_degrees = -1.2 if not bool(opts.get("reduced", false)) else 0.0
	view.add_child(card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	card.add_child(v)
	var path := picture_path(id, key)
	if ResourceLoader.exists(path):
		var tr := TextureRect.new()
		tr.name = "Picture"
		tr.texture = load(path)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.custom_minimum_size = Vector2(644, 483)   # 4:3, like the 960x720 art
		tr.clip_contents = true
		v.add_child(tr)
	else:
		var ph_art := Placeholder.new()
		ph_art.name = "Placeholder"
		ph_art.col = col
		ph_art.title = String(ph.get("title", ""))
		ph_art.custom_minimum_size = Vector2(644, 400)
		v.add_child(ph_art)
	var hand := _font("res://assets/fonts/Caveat.ttf")
	var cap := _label("“%s”  ♥ %s" % [String(ph.get("caption", "")), _who(id)], roundi(24 * ts), hand, C_INK)
	cap.name = "Caption"
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.custom_minimum_size = Vector2(644, 0)
	v.add_child(cap)
	var b := _button(PD.CLOSE, roundi(15 * ts), true)
	b.name = "Close"
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	b.pressed.connect(view.close)
	v.add_child(b)
	return view


class PhotoView extends Control:
	signal closed

	func close() -> void:
		closed.emit()
		queue_free()

	func _unhandled_input(e: InputEvent) -> void:
		if is_visible_in_tree() and e.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			close()


## Until the art desk's picture exists: a soft photo in their colour, a horizon, a little sun and the title.
class Placeholder extends Control:
	var col := Color.WHITE
	var title := ""

	func _draw() -> void:
		var w := size.x
		var h := size.y
		for i in 10:
			draw_rect(Rect2(0, h * i / 10.0, w, h / 10.0 + 1), col.lerp(Color("#f5e9d4"), 0.25 + i * 0.05))
		draw_rect(Rect2(0, h * 0.62, w, h * 0.38), col.darkened(0.25))
		draw_circle(Vector2(w * 0.78, h * 0.28), h * 0.09, Color(1, 1, 0.9, 0.85))
		var f: Font = load("res://assets/fonts/Nunito.ttf") if ResourceLoader.exists("res://assets/fonts/Nunito.ttf") else ThemeDB.fallback_font
		draw_string(f, Vector2(0, h * 0.5), "♥", HORIZONTAL_ALIGNMENT_CENTER, w, 40, Color(1, 1, 1, 0.9))
		draw_string(f, Vector2(0, h * 0.82), title, HORIZONTAL_ALIGNMENT_CENTER, w, 26, Color("#f5e9d4"))
		draw_rect(Rect2(Vector2.ZERO, size), col.darkened(0.4), false, 2.0)
