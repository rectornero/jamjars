extends RefCounted
## Moments album: a page of the log book with the moments you shared, each as a little photo.
##   Album.add(save, id, key, title := "", evening := -1) -> bool   record a moment once (per person, key, shore leave)
##   Album.make_page(save, spread := 0, text_scale := 1.0) -> Control   a full-screen log spread, eight moments to a spread
## A moment shows res://assets/album/<id>_<key>.png when that picture exists; otherwise a code-drawn placeholder card
## with its title and "evening n". The art desk can drop pictures in later with no code change.
## Save key "album": an Array of {id, key, title, evening, leave}. Moments stay across shore leaves, like endings.
## Keys main.gd records (see DECISIONS.md, v1.4): first_date, first_night, story_end. Other features add first_kiss and
## anniversary with the same call.

const D := preload("res://scripts/data.gd")
const LogBook := preload("res://scripts/log_book.gd")
const KEY := "album"
const DIR := "res://assets/album/"
const PER_SPREAD := 8
const HEADER := "Moments album"
const TITLES := {
	"first_date": "First date with %s",
	"first_night": "First night with %s",
	"story_end": "How our story ended, with %s",
	"first_kiss": "First kiss with %s",
	"anniversary": "Our anniversary, %s and me",
}
const INK := Color("#2b1d2e")
const PLUM := Color("#3a2450")
const ROSE := Color("#e46b8a")
const PAPER := Color("#f5e9d4")
const NIGHT := Color("#22152f")


static func _who(id: String) -> String:
	return String(D.CAST[id].name) if D.CAST.has(id) else id.capitalize()


static func _colour(id: String) -> Color:
	return Color(String(D.CAST[id].color)) if D.CAST.has(id) else ROSE


static func moments(save: Dictionary) -> Array:
	if not save.has(KEY) or not (save[KEY] is Array):
		save[KEY] = []
	return save[KEY]


static func has(save: Dictionary, id: String, key: String) -> bool:
	var leave := int(save.get("leaves", 1))
	for m in moments(save):
		if m.get("id", "") == id and m.get("key", "") == key and int(m.get("leave", 1)) == leave:
			return true
	return false


## Record a moment for the current evening (save.evenings, so call it after the evening is counted).
## Returns false when this person already has this moment in this shore leave.
static func add(save: Dictionary, id: String, key: String, title := "", evening := -1) -> bool:
	if id == "" or key == "" or has(save, id, key):
		return false
	var t := title
	if t == "":
		t = (TITLES[key] % _who(id)) if TITLES.has(key) else "%s: %s" % [_who(id), key.replace("_", " ")]
	moments(save).append({"id": id, "key": key, "title": t,
		"evening": int(save.get("evenings", 0)) if evening < 0 else evening, "leave": int(save.get("leaves", 1))})
	return true


static func picture_path(id: String, key: String) -> String:
	return DIR + "%s_%s.png" % [id, key]


static func has_picture(id: String, key: String) -> bool:
	return ResourceLoader.exists(picture_path(id, key))


static func caption(m: Dictionary) -> String:
	var s := "evening %d" % int(m.get("evening", 0))
	if int(m.get("leave", 1)) > 1:
		s += ", shore leave %d" % int(m.leave)
	return s


static func spreads(save: Dictionary) -> int:
	return max(1, ceili(moments(save).size() / float(PER_SPREAD)))


static func _font(path: String) -> Font:
	return load(path) if ResourceLoader.exists(path) else ThemeDB.fallback_font


static func _label(t: String, size: int, font: Font, col: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


## One photo: a pinned print with a white border, the picture (or a placeholder), and a handwritten caption.
static func make_card(m: Dictionary, text_scale := 1.0) -> Control:
	var id := String(m.get("id", ""))
	var key := String(m.get("key", ""))
	var f_body := _font("res://assets/fonts/Nunito.ttf")
	var f_hand := _font("res://assets/fonts/Caveat.ttf")
	var card := PanelContainer.new()
	card.name = "Moment_%s_%s" % [id, key]   # make_page adds the index so names stay unique
	card.custom_minimum_size = Vector2(250, 222)
	card.size = card.custom_minimum_size
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#fffaf0")
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(10)
	sb.shadow_color = Color(0, 0, 0, 0.22)
	sb.shadow_size = 5
	sb.shadow_offset = Vector2(2, 3)
	card.add_theme_stylebox_override("panel", sb)
	card.mouse_filter = Control.MOUSE_FILTER_PASS
	card.tooltip_text = "%s · %s" % [String(m.get("title", "")), caption(m)]
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(v)
	var col := _colour(id)
	if has_picture(id, key):
		var tr := TextureRect.new()
		tr.name = "Picture"
		tr.texture = load(picture_path(id, key))
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.custom_minimum_size = Vector2(230, 140)
		tr.clip_contents = true
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(tr)
	else:
		# placeholder print: the person's colour, a soft vignette, a small heart and the moment's title
		var ph := PanelContainer.new()
		ph.name = "Placeholder"
		ph.custom_minimum_size = Vector2(230, 140)
		ph.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var ps := StyleBoxFlat.new()
		ps.bg_color = col.lerp(PAPER, 0.35)
		ps.border_color = col.darkened(0.3)
		ps.set_border_width_all(2)
		ps.set_corner_radius_all(3)
		ps.set_content_margin_all(8)
		ph.add_theme_stylebox_override("panel", ps)
		var pv := VBoxContainer.new()
		pv.alignment = BoxContainer.ALIGNMENT_CENTER
		pv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ph.add_child(pv)
		var heart := _label("♥", roundi(26 * text_scale), f_body, Color(PAPER, 0.9))
		heart.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pv.add_child(heart)
		var pt := _label(String(m.get("title", "")), roundi(16 * text_scale), f_body, NIGHT)
		pt.name = "Title"
		pt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pv.add_child(pt)
		var pe := _label(caption(m), roundi(15 * text_scale), f_hand, Color(NIGHT, 0.75))
		pe.name = "Evening"
		pe.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pv.add_child(pe)
		v.add_child(ph)
	var cap := _label("%s · %s" % [String(m.get("title", "")), caption(m)], roundi(16 * text_scale), f_hand, INK)
	cap.name = "Caption"
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.custom_minimum_size = Vector2(230, 0)
	v.add_child(cap)
	return card


## A full-screen log spread (1280x720 layout): header, the book, up to eight photos (four per page) and page buttons.
static func make_page(save: Dictionary, spread := 0, text_scale := 1.0) -> Control:
	var page := Control.new()
	page.name = "MomentsAlbum"
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fill(page, save, spread, text_scale)
	return page


static func _fill(page: Control, save: Dictionary, spread: int, text_scale: float) -> void:
	for c in page.get_children():
		page.remove_child(c)
		c.queue_free()
	var f_title := _font("res://assets/fonts/Cinzel.ttf")
	var f_hand := _font("res://assets/fonts/Caveat.ttf")
	var total := spreads(save)
	spread = clampi(spread, 0, total - 1)
	page.set_meta("spread", spread)
	var book := LogBook.new()
	book.font_hand = f_hand
	book.page_no = 50 + spread
	book.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_child(book)
	var head := _label(HEADER, roundi(26 * text_scale), f_title, PAPER)
	head.autowrap_mode = TextServer.AUTOWRAP_OFF
	head.add_theme_color_override("font_outline_color", NIGHT)
	head.add_theme_constant_override("outline_size", 5)
	head.position = Vector2(30, 18)
	page.add_child(head)
	var all := moments(save)
	if all.is_empty():
		var e := _label("No moments yet. They collect themselves as you go: a first date, a first night, the way a story ends.", roundi(22 * text_scale), f_hand, Color(INK, 0.75))
		e.name = "Empty"
		e.position = Vector2(80, 140)
		e.size = Vector2(520, 200)
		e.custom_minimum_size = Vector2(520, 0)
		page.add_child(e)
		return
	# four slots per page, slightly tilted like prints tucked into the book
	var slots := [Vector2(78, 92), Vector2(352, 104), Vector2(70, 362), Vector2(346, 350),
		Vector2(700, 96), Vector2(972, 88), Vector2(694, 356), Vector2(966, 366)]
	var tilts := [-2.0, 1.5, 1.0, -1.5, 1.2, -2.0, -1.0, 2.0]
	var from := spread * PER_SPREAD
	for k in range(from, min(from + PER_SPREAD, all.size())):
		var card := make_card(all[k], text_scale)
		var i := k - from
		card.name = "Moment_%d_%s_%s" % [k, String(all[k].get("id", "")), String(all[k].get("key", ""))]
		card.position = slots[i]
		card.pivot_offset = card.size / 2.0
		card.rotation_degrees = tilts[i]
		page.add_child(card)
	if total > 1:
		var info := _label("spread %d of %d" % [spread + 1, total], roundi(18 * text_scale), f_hand, PAPER)
		info.autowrap_mode = TextServer.AUTOWRAP_OFF
		info.position = Vector2(600, 682)
		page.add_child(info)
		if spread > 0:
			var prev := Button.new()
			prev.name = "Prev"
			prev.text = "‹ Earlier"
			prev.position = Vector2(470, 678)
			prev.pressed.connect(func(): _fill(page, save, spread - 1, text_scale))
			page.add_child(prev)
		if spread < total - 1:
			var nxt := Button.new()
			nxt.name = "Next"
			nxt.text = "Later ›"
			nxt.position = Vector2(730, 678)
			nxt.pressed.connect(func(): _fill(page, save, spread + 1, text_scale))
			page.add_child(nxt)
