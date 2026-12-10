extends Control
## Notes under your door: some mornings (at most one a morning) a short handwritten note from one of your dates is
## waiting under your door. Each person writes on their own paper, in their own ink and hand, drawn in code
## (scripts/features/notes_data.gd STYLES). Every note is kept on the "Notes" page of the Ship's Log.
## 64 notes, 8 a person, each set off by something that happened (notes_data.gd TRIGGERS). Wiring: DECISIONS.md "v1.5 closeness".
##
##   Notes.morning(save) -> Dictionary        the note under the door this morning ({} when none); call once a morning,
##                                            before breakfast. It is kept in the log at once. {id, key, lines, evening, leave}
##   Notes.make(save, note, opts) -> Control  full-screen "under your door" scene, signal finished().
##                                            opts: text_scale (1.0), reduced (false: the note slides out from under the door)
##   Notes.make_page(save, opts) -> Control   the Notes page of the Ship's Log, 4 to a spread, newest first, its own
##                                            Earlier / Later buttons (main adds Back). opts: text_scale, spread
##   Notes.ready(save) -> Array               [[id, trigger], ...] that could be written this morning, best first. Pure.
##   Notes.kept(save) -> Array                the notes you have, oldest first
##   Notes.paper(id, lines, size, text_scale) -> Control   one note drawn in its writer's style (for other screens)
##
## Save key "notes" = {got: [{id, key, evening, leave}], day: "leave:evenings" of the last morning looked at,
##   last: "leave:evenings" of the last note, seen: {id: "leave:evenings" of the last evening spent with them}}.
## No clock, no randomness: the morning is save.evenings, like breakfast.

signal finished

const ND := preload("res://scripts/features/notes_data.gd")
const D := preload("res://scripts/data.gd")
const LogBook := preload("res://scripts/log_book.gd")
const Gifts := preload("res://scripts/features/gifts.gd")
const Calendar := preload("res://scripts/features/calendar.gd")
const CalData := preload("res://scripts/features/calendar_data.gd")
const Mysteries := preload("res://scripts/features/mysteries.gd")

const KEY := "notes"
const NOTE_GAP := 3          # mornings between two notes (a birthday or a morning after a night doesn't wait)
const NO_WAIT := ["birthday", "night"]
const LAST_EVENING := ["night", "gift", "game", "first"]   # about last evening: only from the person you spent it with
const FOND_HEARTS := 12
const MISSED_AFTER := 5      # evenings without them before they write
const MISSED_HEARTS := 3
const PER_SPREAD := 4

const C_PAPER := Color("#f5e9d4")
const C_INK := Color("#2b1d2e")
const C_ROSE := Color("#e46b8a")
const C_GOLD := Color("#e8b45a")
const C_NIGHT := Color("#22152f")

var save: Dictionary = {}
var note: Dictionary = {}
var text_scale := 1.0
var reduced := false
var _done := false


# --- Fonts ------------------------------------------------------------------------

static func font(which: String) -> Font:
	match which:
		"title":
			return load("res://assets/fonts/Cinzel.ttf")
		"body":
			return load("res://assets/fonts/Nunito.ttf")
	return load("res://assets/fonts/Caveat.ttf")


static func who(id: String) -> String:
	return String(D.CAST[id].name) if D.CAST.has(id) else id.capitalize()


# --- The save ---------------------------------------------------------------------

static func _state(save: Dictionary) -> Dictionary:
	var st = save.get(KEY)
	if not (st is Dictionary):
		st = {}
		save[KEY] = st
	if not (st.get("got") is Array):
		st["got"] = []
	if not (st.get("seen") is Dictionary):
		st["seen"] = {}
	return st


static func kept(save: Dictionary) -> Array:
	var st = save.get(KEY)
	if st is Dictionary and st.get("got") is Array:
		return st.got
	return []


static func has_note(save: Dictionary, id: String, key: String) -> bool:
	for n in kept(save):
		if n.get("id", "") == id and n.get("key", "") == key:
			return true
	return false


static func day_key(save: Dictionary) -> String:
	return "%d:%d" % [int(save.get("leaves", 1)), int(save.get("evenings", 0))]


static func _evening_of(save: Dictionary, stamp: String) -> int:
	var p := stamp.split(":")
	if p.size() != 2 or int(p[0]) != int(save.get("leaves", 1)):
		return -9999   # another shore leave
	return int(p[1])


## Whom you spent last evening with, and how: {id, kind} or {} (breakfast.gd keeps it: breakfast_last).
static func last_evening(save: Dictionary) -> Dictionary:
	var bl = save.get("breakfast_last", {})
	if bl is Dictionary and str(bl.get("key", "")) == day_key(save) and D.CAST.has(str(bl.get("id", ""))):
		return {"id": str(bl.id), "kind": str(bl.get("kind", "date"))}
	return {}


static func _hearts(save: Dictionary, id: String) -> int:
	return int((save.get("hearts", {}) as Dictionary).get(id, 0))


static func _loved_last_night(save: Dictionary, id: String) -> bool:
	var gl = save.get("gift_last", {})
	var ev := int(save.get("evenings", 0))
	if not (gl is Dictionary) or str(gl.get(id, "")) != "%d:%d" % [int(save.get("leaves", 1)), ev - 1]:
		return false
	var given := Gifts.given(save, id)
	return not given.is_empty() and Gifts.tier(id, str(given.back())) == "love"


static func _birthday_tomorrow(save: Dictionary, id: String) -> bool:
	var today := Calendar.day_of(Calendar.evening(save))
	for b in CalData.BEATS:
		if str(b.kind) == "birthday" and str(b.who) == id and int(b.day) - 1 == today:
			return true
	return false


static func _seen_evening(save: Dictionary, id: String) -> int:
	var st = save.get(KEY)
	var e := -9999
	if st is Dictionary and st.get("seen") is Dictionary and st.seen.has(id):
		e = _evening_of(save, str(st.seen[id]))
	var le := last_evening(save)
	if le.get("id", "") == id:
		e = int(save.get("evenings", 0))
	return e


static func _fits(save: Dictionary, id: String, trig: String, le: Dictionary) -> bool:
	var ev := int(save.get("evenings", 0))
	var with_them: bool = le.get("id", "") == id
	match trig:
		"birthday":
			return _hearts(save, id) >= 1 and _birthday_tomorrow(save, id)
		"night":
			return with_them and le.kind == "night"
		"gift":
			return with_them and _loved_last_night(save, id)
		"game":
			return with_them and le.kind == "game"
		"first":
			return with_them
		"clue":
			return Mysteries.has(id) and Mysteries.clues_found(save, id) >= 1
		"fond":
			return _hearts(save, id) >= FOND_HEARTS
		"missed":
			var seen := _seen_evening(save, id)
			return _hearts(save, id) >= MISSED_HEARTS and seen > -9999 and ev - seen >= MISSED_AFTER
	return false


## Every note that could be written this morning, best first: by trigger (TRIGGERS order), then the person you saw
## last evening, then the picker order turned round by the evening count so nobody always goes first. Pure.
static func ready(save: Dictionary) -> Array:
	var out: Array = []
	if int(save.get("evenings", 0)) <= 0:
		return out
	var le := last_evening(save)
	var order: Array = []
	if le.has("id") and D.ORDER.has(str(le.id)):   # an old save's last evening with someone hidden in this version
		order.append(le.id)
	var n: int = D.ORDER.size()
	var ev := int(save.get("evenings", 0))
	for i in n:
		var id: String = D.ORDER[(i + ev) % n]
		if not order.has(id):
			order.append(id)
	for trig in ND.TRIGGERS:
		for id in order:
			if not ND.NOTES.has(id) or has_note(save, id, trig):
				continue
			if _fits(save, id, trig, le):
				out.append([id, trig])
	return out


static func _gap_ok(save: Dictionary, trig: String) -> bool:
	if NO_WAIT.has(trig):
		return true
	var st = save.get(KEY)
	if not (st is Dictionary) or not st.has("last"):
		return true
	return int(save.get("evenings", 0)) - _evening_of(save, str(st["last"])) >= NOTE_GAP


## This morning's note, or {}. Looks once a morning (a second call the same morning returns {}), keeps the note in
## the log straight away, and remembers whom you spent last evening with (for "missed").
static func morning(save: Dictionary) -> Dictionary:
	if int(save.get("evenings", 0)) <= 0:
		return {}
	var st := _state(save)
	var today := day_key(save)
	if str(st.get("day", "")) == today:
		return {}
	var pick: Array = []
	for r in ready(save):
		if _gap_ok(save, r[1]):
			pick = r
			break
	st["day"] = today
	var le := last_evening(save)
	if le.has("id"):
		st.seen[le.id] = today
	if pick.is_empty():
		return {}
	var n := {"id": pick[0], "key": pick[1], "evening": int(save.get("evenings", 0)), "leave": int(save.get("leaves", 1))}
	(st.got as Array).append(n)
	st["last"] = today
	var out := n.duplicate()
	out["lines"] = lines_of(pick[0], pick[1])
	return out


static func lines_of(id: String, key: String) -> Array:
	return (ND.NOTES.get(id, {}) as Dictionary).get(key, [])


# --- One note, drawn in its writer's hand -----------------------------------------

static func paper(id: String, lines: Array, sz: Vector2, scale_text := 1.0) -> Control:
	var p := NotePaper.new()
	p.id = id
	p.lines = lines
	p.text_scale = scale_text
	p.size = sz
	p.custom_minimum_size = sz
	p.pivot_offset = sz / 2.0
	p.rotation_degrees = float((ND.STYLES.get(id, {}) as Dictionary).get("tilt", 0.0))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


class NotePaper extends Control:
	var id := ""
	var lines: Array = []
	var text_scale := 1.0
	var _last: Label

	func _ready() -> void:
		_layout()
		await get_tree().process_frame
		queue_redraw()   # once the words are laid out, for Mara's underline

	static func _font(which: String) -> Font:
		match which:
			"title":
				return load("res://assets/fonts/Cinzel.ttf")
			"body":
				return load("res://assets/fonts/Nunito.ttf")
		return load("res://assets/fonts/Caveat.ttf")

	func _st() -> Dictionary:
		return ND.STYLES.get(id, {"kind": "plain", "paper": "#fffaf0", "ink": "#2b1d2e", "accent": "#e46b8a", "font": "hand", "size": 26, "sig": ""})

	func _text() -> Array:
		var st := _st()
		var out: Array = []
		for i in lines.size():
			var t := str(lines[i])
			if st.get("list", false):
				t = "%d. %s" % [i + 1, t]
			if st.get("upper", false):
				t = t.to_upper()
			out.append(t)
		return out

	func _draw() -> void:
		var st := _st()
		var r := Rect2(Vector2.ZERO, size)
		var k := size.x / 520.0
		var paper := Color(str(st.paper))
		var ink := Color(str(st.ink))
		var acc := Color(str(st.accent))
		# shadow under every kind of paper
		draw_rect(Rect2(r.position + Vector2(6, 8) * k, r.size), Color(0, 0, 0, 0.22))
		match str(st.kind):
			"stationery":
				draw_rect(r, paper)
				draw_rect(Rect2(r.position, Vector2(r.size.x, 40 * k)), Color(acc, 0.35))
				draw_line(Vector2(0, 40 * k), Vector2(r.size.x, 40 * k), acc, 2.0 * k)
				_star(Vector2(r.size.x - 26 * k, 20 * k), 9 * k, acc)
				var y := 82.0 * k
				while y < r.size.y - 16 * k:
					draw_line(Vector2(22 * k, y), Vector2(r.size.x - 22 * k, y), Color(acc, 0.3), 1.0)
					y += 34.0 * k
				draw_rect(r, Color(acc, 0.8), false, 2.0 * k)
			"grid":
				var torn := PackedVector2Array()
				var x := 0.0
				var i := 0
				while x <= r.size.x:
					torn.append(Vector2(x, (6.0 if i % 2 == 0 else 0.0) * k))
					x += 14.0 * k
					i += 1
				torn.append(Vector2(r.size.x, r.size.y - 46 * k))
				torn.append(Vector2(r.size.x - 46 * k, r.size.y))
				torn.append(Vector2(0, r.size.y))
				draw_colored_polygon(torn, paper)
				var g := 22.0 * k
				var gx := g
				while gx < r.size.x:
					draw_line(Vector2(gx, 8 * k), Vector2(gx, r.size.y - (46 * k if gx > r.size.x - 46 * k else 0.0)), Color(acc, 0.28), 1.0)
					gx += g
				var gy := g
				while gy < r.size.y:
					draw_line(Vector2(0, gy), Vector2(r.size.x - (46 * k if gy > r.size.y - 46 * k else 0.0), gy), Color(acc, 0.28), 1.0)
					gy += g
				# the folded corner
				draw_colored_polygon(PackedVector2Array([Vector2(r.size.x, r.size.y - 46 * k), Vector2(r.size.x - 46 * k, r.size.y - 46 * k), Vector2(r.size.x - 46 * k, r.size.y)]), paper.darkened(0.12))
			"tag":
				var c := 34.0 * k
				var tag := PackedVector2Array([Vector2(c, 0), Vector2(r.size.x, 0), Vector2(r.size.x, r.size.y), Vector2(c, r.size.y), Vector2(0, r.size.y - c), Vector2(0, c)])
				draw_colored_polygon(tag, paper)
				draw_polyline(tag + PackedVector2Array([tag[0]]), paper.darkened(0.25), 2.0 * k)
				var hole := Vector2(30 * k, r.size.y / 2.0)
				draw_circle(hole, 15 * k, paper.lightened(0.25))
				draw_circle(hole, 8 * k, Color("#3a2a20"))
				var str_pts := PackedVector2Array()
				for s in 12:
					var t := s / 11.0
					str_pts.append(hole + Vector2(-t * 60 * k, sin(t * 3.0) * -50 * k - t * 30 * k))
				draw_polyline(str_pts, Color("#efe6d2"), 3.0 * k, true)
				_chamomile(Vector2(r.size.x - 48 * k, r.size.y - 44 * k), 22 * k)
			"card":
				var sb := StyleBoxFlat.new()
				sb.bg_color = paper
				sb.set_corner_radius_all(int(22 * k))
				sb.border_color = Color("#d8d0c0")
				sb.set_border_width_all(int(max(1.0, 2 * k)))
				draw_style_box(sb, r)
				draw_rect(r.grow(-12 * k), Color(acc, 0.6), false, 1.5 * k)
				draw_rect(r.grow(-17 * k), Color(acc, 0.35), false, 1.0 * k)
				for pip in [Vector2(31 * k, 62 * k), Vector2(r.size.x - 31 * k, r.size.y - 62 * k)]:
					_heart(pip, 9 * k, acc)
			"chalk":
				draw_rect(r, acc)
				draw_rect(r.grow(-14 * k), paper)
				for s in 5:
					var p := Vector2(r.size.x * (0.15 + 0.17 * s), r.size.y * (0.3 + 0.12 * (s % 3)))
					draw_circle(p, (26 + 9 * (s % 2)) * k, Color(ink, 0.04))
				# tally marks along the bottom: two gates of five and two more
				var tx := 30.0 * k
				var ty := r.size.y - 44 * k
				for gi in 2:
					for m in 4:
						draw_line(Vector2(tx + m * 9 * k, ty), Vector2(tx + m * 9 * k, ty + 22 * k), Color(ink, 0.75), 2.5 * k)
					draw_line(Vector2(tx - 4 * k, ty + 18 * k), Vector2(tx + 32 * k, ty + 4 * k), Color(ink, 0.75), 2.5 * k)
					tx += 52 * k
				for m in 2:
					draw_line(Vector2(tx + m * 9 * k, ty), Vector2(tx + m * 9 * k, ty + 22 * k), Color(ink, 0.75), 2.5 * k)
			"staff":
				draw_rect(r, paper)
				# staves of five faint lines, the words written across them
				var sy := 40.0 * k
				while sy + 40 * k < r.size.y - 30 * k:
					for ln in 5:
						draw_line(Vector2(20 * k, sy + ln * 8 * k), Vector2(r.size.x - 20 * k, sy + ln * 8 * k), Color(acc, 0.32), 1.0)
					sy += 72.0 * k
				# a little tuning fork in the corner, and a ruled margin
				var fb := Vector2(r.size.x - 40 * k, r.size.y - 22 * k)
				draw_line(fb, fb + Vector2(0, -18 * k), acc, 2.5 * k)
				draw_line(fb + Vector2(-6 * k, -18 * k), fb + Vector2(6 * k, -18 * k), acc, 2.5 * k)
				for side in [-1, 1]:
					draw_line(fb + Vector2(side * 6 * k, -18 * k), fb + Vector2(side * 6 * k, -46 * k), acc, 2.5 * k)
				draw_line(Vector2(14 * k, 0), Vector2(14 * k, r.size.y), Color(acc, 0.5), 1.0)
				draw_rect(r, paper.darkened(0.15), false, 1.0)
			"singed":
				var burn := PackedVector2Array([Vector2(0, 0), Vector2(r.size.x - 70 * k, 0), Vector2(r.size.x - 52 * k, 10 * k), Vector2(r.size.x - 30 * k, 4 * k), Vector2(r.size.x - 18 * k, 26 * k), Vector2(r.size.x, 40 * k), Vector2(r.size.x, r.size.y), Vector2(0, r.size.y)])
				draw_colored_polygon(burn, paper)
				var scorch := PackedVector2Array([Vector2(r.size.x - 70 * k, 0), Vector2(r.size.x - 52 * k, 10 * k), Vector2(r.size.x - 30 * k, 4 * k), Vector2(r.size.x - 18 * k, 26 * k), Vector2(r.size.x, 40 * k), Vector2(r.size.x, 78 * k), Vector2(r.size.x - 40 * k, 50 * k), Vector2(r.size.x - 96 * k, 18 * k)])
				draw_colored_polygon(scorch, Color("#a8743f"))
				draw_polyline(burn.slice(1, 6), Color("#3a1f10"), 3.0 * k)
				for s in 4:
					draw_circle(Vector2(r.size.x - (40 + s * 22) * k, (30 + s * 7) * k), 2.5 * k, Color("#5a3218", 0.7))
			"notebook":
				draw_rect(r, paper)
				var ly := 48.0 * k
				while ly < r.size.y - 8 * k:
					draw_line(Vector2(0, ly), Vector2(r.size.x, ly), Color("#9cc3dd", 0.6), 1.0)
					ly += 32.0 * k
				draw_line(Vector2(56 * k, 0), Vector2(56 * k, r.size.y), Color("#e07a7a", 0.8), 1.5 * k)
				var hy := 40.0 * k
				while hy < r.size.y:
					draw_circle(Vector2(22 * k, hy), 7 * k, Color(0.15, 0.1, 0.15, 0.55))
					hy += 64.0 * k
				_gerald(Vector2(r.size.x - 46 * k, r.size.y - 44 * k), 20 * k, ink)
			_:
				draw_rect(r, paper)
		if str(st.kind) == "notebook" and _last != null and is_instance_valid(_last):
			# Mara underlines the last line twice
			var lr := _last.get_global_rect()
			var o := get_global_transform().affine_inverse() * lr.position
			var f := _font(str(st.get("font", "hand")))
			var fs := _last.get_theme_font_size("font_size")
			var w := minf(f.get_string_size(_last.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x, lr.size.x)
			var y := o.y + lr.size.y - 2 * k
			draw_line(Vector2(o.x, y), Vector2(o.x + w, y), ink, 2.5 * k)
			draw_line(Vector2(o.x + 4 * k, y + 5 * k), Vector2(o.x + w - 6 * k, y + 5 * k), ink, 2.0 * k)

	## Where the words go on each kind of paper.
	static func _area(kind: String, r: Rect2, k: float) -> Rect2:
		match kind:
			"stationery":
				return r.grow_individual(-30 * k, -52 * k, -30 * k, -24 * k)
			"grid":
				return r.grow_individual(-36 * k, -46 * k, -50 * k, -40 * k)
			"tag":
				return r.grow_individual(-64 * k, -30 * k, -40 * k, -34 * k)
			"card":
				return r.grow_individual(-62 * k, -34 * k, -62 * k, -34 * k)
			"chalk":
				return r.grow_individual(-34 * k, -30 * k, -34 * k, -56 * k)
			"staff":
				return r.grow_individual(-34 * k, -30 * k, -40 * k, -44 * k)
			"singed":
				return r.grow_individual(-30 * k, -40 * k, -40 * k, -30 * k)
			"notebook":
				return r.grow_individual(-74 * k, -26 * k, -86 * k, -30 * k)
		return r.grow(-34 * k)

	func _lbl(t: String, f: Font, fs: int, col: Color, w := -1.0) -> Label:
		var l := Label.new()
		l.text = t
		l.add_theme_font_override("font", f)
		l.add_theme_font_size_override("font_size", fs)
		l.add_theme_color_override("font_color", col)
		l.add_theme_constant_override("line_spacing", 0)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if w > 0:
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			l.custom_minimum_size = Vector2(w, 0)
		return l

	## The words, as Labels over the drawn paper: the lines and the signature, shrunk until they fit.
	func _layout() -> void:
		var st := _st()
		var k := size.x / 520.0
		var r := Rect2(Vector2.ZERO, size)
		var area := _area(str(st.kind), r, k)
		var ink := Color(str(st.ink))
		var acc := Color(str(st.accent))
		var f := _font(str(st.get("font", "hand")))
		var txt := _text()
		var sig := str(st.get("sig", ""))
		if st.get("upper", false):
			sig = sig.to_upper()
		var fs := int(round(float(st.get("size", 26)) * k * text_scale))
		var gap := int(round(6 * k))
		while fs > 8:
			var h := 0.0
			for t in txt:
				h += f.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, area.size.x, fs).y + gap
			h += f.get_height(fs) + 6 * k
			if h * 1.08 <= area.size.y:
				break
			fs -= 1
		var box := VBoxContainer.new()
		box.name = "Words"
		box.position = area.position
		box.size = Vector2(area.size.x, 0)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_theme_constant_override("separation", gap)
		add_child(box)
		for t in txt:
			_last = _lbl(t, f, fs, ink, area.size.x)
			box.add_child(_last)
		if sig != "":
			var sl := _lbl(sig, f, fs, ink, area.size.x)
			sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			sl.name = "Signature"
			box.add_child(sl)
		# printed bits of the paper itself
		match str(st.kind):
			"stationery":
				var hd := _lbl("THE SUMMONING HALL  ·  FROM THE DESK OF THE HOSTESS", _font("title"), maxi(7, int(13 * k)), Color(ink, 0.8))
				hd.position = Vector2(22 * k, 10 * k)
				add_child(hd)
			"grid":
				var hd := _lbl("FIELD MANUAL  ·  p. 41", _font("body"), maxi(7, int(12 * k)), Color(ink, 0.5))
				hd.position = Vector2(18 * k, 12 * k)
				add_child(hd)
			"card":
				for at in [Vector2(23 * k, 14 * k), Vector2(r.size.x - 39 * k, r.size.y - 48 * k)]:
					var pip := _lbl("3", _font("body"), maxi(8, int(22 * k)), acc)
					pip.position = at
					add_child(pip)

	func _heart(c: Vector2, rad: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in 24:
			var t := i / 24.0 * TAU
			pts.append(c + Vector2(16 * pow(sin(t), 3), -(13 * cos(t) - 5 * cos(2 * t) - 2 * cos(3 * t) - cos(4 * t))) * rad / 16.0)
		draw_colored_polygon(pts, col)

	func _star(c: Vector2, rad: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in 10:
			var a := -PI / 2.0 + i * PI / 5.0
			pts.append(c + Vector2(cos(a), sin(a)) * (rad if i % 2 == 0 else rad * 0.45))
		draw_colored_polygon(pts, col)

	func _chamomile(c: Vector2, rad: float) -> void:
		draw_line(c + Vector2(0, rad * 0.6), c + Vector2(-rad * 0.6, rad * 2.0), Color("#6f8a4a"), 2.0)
		for i in 12:
			var a := i * TAU / 12.0
			draw_circle(c + Vector2(cos(a), sin(a)) * rad * 0.62, rad * 0.32, Color("#fbf8ee", 0.95))
		draw_circle(c, rad * 0.38, Color("#e8b43a"))

	func _gerald(c: Vector2, rad: float, col: Color) -> void:
		draw_arc(c + Vector2(-rad * 0.75, -rad * 0.75), rad * 0.38, 0, TAU, 16, col, 2.0)
		draw_arc(c + Vector2(rad * 0.75, -rad * 0.75), rad * 0.38, 0, TAU, 16, col, 2.0)
		draw_arc(c, rad, 0, TAU, 24, col, 2.5)
		draw_circle(c + Vector2(-rad * 0.35, -rad * 0.15), rad * 0.09, col)
		draw_circle(c + Vector2(rad * 0.35, -rad * 0.15), rad * 0.09, col)
		draw_arc(c + Vector2(0, rad * 0.3), rad * 0.3, 0.2, PI - 0.2, 10, col, 2.0)


# --- Under your door (the morning scene) -------------------------------------------

static func make(save: Dictionary, note: Dictionary, opts := {}) -> Control:
	var s: Control = load("res://scripts/features/notes.gd").new()
	s.save = save
	s.note = note
	s.text_scale = float(opts.get("text_scale", 1.0))
	s.reduced = bool(opts.get("reduced", false))
	return s


func _fs(n: int) -> int:
	return int(round(n * text_scale))


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var id := str(note.get("id", ""))
	var head := _lbl("Under your door this morning", 28, font("title"), C_PAPER)
	head.autowrap_mode = TextServer.AUTOWRAP_OFF
	head.position = Vector2(30, 18)
	add_child(head)
	var sub := _lbl("A note from %s, folded once and slid under the door before you were up." % who(id), 20, font("hand"), Color(C_PAPER, 0.85))
	sub.position = Vector2(32, 62)
	sub.size = Vector2(760, 0)
	add_child(sub)
	var lines: Array = note.get("lines", lines_of(id, str(note.get("key", ""))))
	var p := paper(id, lines, Vector2(520, 340), text_scale)
	p.name = "Note"
	var rest := Vector2(380, 150)
	p.position = rest
	add_child(p)
	if not reduced:
		# it slides out from under the door and turns face up
		p.position = Vector2(820, 640)
		p.scale = Vector2(0.3, 0.3)
		p.modulate.a = 0.0
		var tw := create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(p, "position", rest, 0.8)
		tw.tween_property(p, "scale", Vector2.ONE, 0.8)
		tw.tween_property(p, "modulate:a", 1.0, 0.35)
	var keep := Button.new()
	keep.name = "Keep"
	keep.text = "Keep it in the Ship's Log"
	keep.add_theme_font_override("font", font("title"))
	keep.add_theme_font_size_override("font_size", _fs(18))
	var sb := StyleBoxFlat.new()
	sb.bg_color = C_ROSE
	sb.set_corner_radius_all(20)
	sb.content_margin_left = 18; sb.content_margin_right = 18
	sb.content_margin_top = 8; sb.content_margin_bottom = 8
	keep.add_theme_stylebox_override("normal", sb)
	var sbh := sb.duplicate()
	sbh.bg_color = C_ROSE.lightened(0.12)
	sbh.border_color = C_GOLD
	sbh.set_border_width_all(2)
	keep.add_theme_stylebox_override("hover", sbh)
	keep.add_theme_stylebox_override("focus", sbh)
	keep.add_theme_stylebox_override("pressed", sbh)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		keep.add_theme_color_override(k, C_PAPER)
	keep.position = Vector2(30, 668)
	keep.pressed.connect(_finish)
	add_child(keep)
	keep.grab_focus.call_deferred()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_ESCAPE]:
		_finish()


func _finish() -> void:
	if _done:
		return
	_done = true
	finished.emit()


func _lbl(t: String, sz: int, f: Font, col: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", _fs(sz))
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


## Your cabin in the morning: a wall, a floorboard strip, the door with a line of light under it.
func _draw() -> void:
	for i in 24:
		draw_rect(Rect2(0, i * 30.0, 1280, 31), Color("#3b2a3f").lerp(Color("#5a3d4f"), i / 23.0))
	draw_rect(Rect2(0, 600, 1280, 120), Color("#6b4a32"))
	for x in range(0, 1280, 160):
		draw_line(Vector2(x, 600), Vector2(x, 720), Color("#4e3423"), 2.0)
	var door := Rect2(940, 120, 250, 480)
	draw_rect(door.grow(10), Color("#2a1a22"))
	draw_rect(door, Color("#7a5238"))
	for r in [Rect2(970, 150, 190, 180), Rect2(970, 370, 190, 200)]:
		draw_rect(r, Color("#6a4630"))
		draw_rect(r, Color("#4e3423"), false, 3.0)
	draw_circle(Vector2(1168, 380), 9, C_GOLD)
	draw_rect(Rect2(940, 596, 250, 5), Color("#ffe7b0", 0.85))   # light under the door
	var sx := 1190.0
	draw_rect(Rect2(sx - 260, 600, 300, 18), Color(1, 0.9, 0.7, 0.08))


# --- The Notes page of the Ship's Log -----------------------------------------------

static func spreads(save: Dictionary) -> int:
	return maxi(1, int(ceil(kept(save).size() / float(PER_SPREAD))))


static func make_page(save: Dictionary, opts := {}) -> Control:
	var page := Control.new()
	page.name = "NotesPage"
	page.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fill_page(page, save, int(opts.get("spread", 0)), float(opts.get("text_scale", 1.0)))
	return page


static func _fill_page(page: Control, save: Dictionary, spread: int, ts: float) -> void:
	for c in page.get_children():
		page.remove_child(c)
		c.queue_free()
	var total := spreads(save)
	spread = clampi(spread, 0, total - 1)
	page.set_meta("spread", spread)
	var book := LogBook.new()
	book.font_hand = font("hand")
	book.page_no = 70 + spread
	book.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	page.add_child(book)
	var head := Label.new()
	head.text = "Ship's Log · notes under your door"
	head.add_theme_font_override("font", font("title"))
	head.add_theme_font_size_override("font_size", int(round(26 * ts)))
	head.add_theme_color_override("font_color", C_PAPER)
	head.add_theme_color_override("font_outline_color", C_NIGHT)
	head.add_theme_constant_override("outline_size", 5)
	head.position = Vector2(30, 18)
	page.add_child(head)
	var all := kept(save).duplicate()
	all.reverse()   # newest first
	if all.is_empty():
		var e := Label.new()
		e.name = "Empty"
		e.text = "No notes yet. Some mornings there'll be one under your door: after an evening together, before a birthday, when somebody's been thinking about you."
		e.add_theme_font_override("font", font("hand"))
		e.add_theme_font_size_override("font_size", int(round(24 * ts)))
		e.add_theme_color_override("font_color", Color(C_INK, 0.75))
		e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		e.position = Vector2(80, 140)
		e.size = Vector2(520, 200)
		page.add_child(e)
		return
	var slots := [Vector2(96, 92), Vector2(110, 372), Vector2(716, 96), Vector2(704, 368)]
	var from := spread * PER_SPREAD
	for i in PER_SPREAD:
		if from + i >= all.size():
			break
		var n: Dictionary = all[from + i]
		var id := str(n.get("id", ""))
		var p := paper(id, lines_of(id, str(n.get("key", ""))), Vector2(440, 236), ts)
		p.name = "Note%d" % i
		p.position = slots[i]
		page.add_child(p)
		var cap := Label.new()
		cap.text = "%s · evening %d%s" % [who(id), int(n.get("evening", 0)), ("" if int(n.get("leave", 1)) == int(save.get("leaves", 1)) else ", an earlier shore leave")]
		cap.add_theme_font_override("font", font("hand"))
		cap.add_theme_font_size_override("font_size", int(round(17 * ts)))
		cap.add_theme_color_override("font_color", Color(C_INK, 0.7))
		cap.position = slots[i] + Vector2(10, 246)
		page.add_child(cap)
	var count := Label.new()
	count.text = "%d of %d notes kept" % [kept(save).size(), ND.NOTES.size() * ND.TRIGGERS.size()]
	count.add_theme_font_override("font", font("hand"))
	count.add_theme_font_size_override("font_size", int(round(18 * ts)))
	count.add_theme_color_override("font_color", C_PAPER)
	count.position = Vector2(760, 682)
	page.add_child(count)
	if total > 1:
		var nav := HBoxContainer.new()
		nav.position = Vector2(1000, 678)
		nav.add_theme_constant_override("separation", 10)
		page.add_child(nav)
		for b in [["‹ Later", spread - 1, spread > 0], ["Earlier ›", spread + 1, spread < total - 1]]:
			var btn := Button.new()
			btn.text = b[0]
			btn.disabled = not b[2]
			btn.add_theme_font_override("font", font("body"))
			btn.add_theme_font_size_override("font_size", int(round(15 * ts)))
			var target: int = b[1]
			btn.pressed.connect(func(): _fill_page(page, save, target, ts))
			nav.add_child(btn)
