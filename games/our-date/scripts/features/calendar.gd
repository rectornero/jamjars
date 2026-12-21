extends RefCounted
## The resort calendar: crew nights (lanterns, storm, hot springs) and a birthday for each date, on in-game evenings.
## Counts evenings only (save.evenings), never the real clock. Words: calendar_data.gd. Wiring: DECISIONS.md, v1.4.
##
##   beat(save) -> Dictionary        tonight's beat, or {}. A beat whose evening went by unplayed (a game evening,
##                                   a date left half-way) comes on the next evening instead: nothing is missed.
##   scene(save, beat) -> Array      the short crew or birthday scene (steps)
##   with_steps(save, beat, id)      what tonight's date says, with a small warm choice (steps)
##   wrap(save, id, queue, hearts := true)   beat scene + with_steps + queue; marks the beat seen (once an evening)
##   rollback(save)                  "Leave the date": the beat comes back next evening
##   button_label(save), button_tooltip(save)   for the picker button
##   make_page(save) -> Control      a code-drawn log page with the calendar; closes itself
##
## Time unchained: past LEAVE_NIGHTS the calendar comes round again (evening 31 is day 1 of round two), birthdays
## become half-birthdays. Save keys: cal_seen (tags "<leave>:<key>@<round>", this leave only), cal_live.

const CD := preload("res://scripts/features/calendar_data.gd")
const D := preload("res://scripts/data.gd")
const LN := preload("res://scripts/last_night.gd")


static func cycle_len() -> int:
	return LN.LEAVE_NIGHTS


## The evening about to be played (1-based).
static func evening(save: Dictionary) -> int:
	return int(save.get("evenings", 0)) + 1


static func day_of(ev: int) -> int:
	return ((maxi(ev, 1) - 1) % cycle_len()) + 1


static func round_of(ev: int) -> int:
	return (maxi(ev, 1) - 1) / cycle_len()


static func title_of(b: Dictionary, rnd := 0) -> String:
	if String(b.kind) == "birthday":
		var nm: String = D.CAST[b.who].name
		return ("%s's half-birthday" % nm) if rnd > 0 else ("%s's birthday" % nm)
	var t: String = CD.CREW_TITLES[b.key]
	return t if rnd == 0 else t + ", again"


static func _tag(save: Dictionary, key: String, rnd: int) -> String:
	return "%d:%s@%d" % [int(save.get("leaves", 1)), key, rnd]


static func seen(save: Dictionary, key: String, rnd := 0) -> bool:
	return (save.get("cal_seen", []) as Array).has(_tag(save, key, rnd))


## Tonight's beat: the one due tonight, else the earliest earlier one not yet played this leave. {} if none.
static func beat(save: Dictionary) -> Dictionary:
	var ev := evening(save)
	var now_round := round_of(ev)
	var now_day := day_of(ev)
	for b in CD.BEATS:   # a beat due tonight comes first; one that went by unplayed follows on a later evening
		if int(b.day) == now_day and not seen(save, b.key, now_round):
			return _info(b, now_round, ev)
	for rnd in range(now_round + 1):
		for b in CD.BEATS:
			if rnd == now_round and int(b.day) > now_day:
				continue
			if seen(save, b.key, rnd):
				continue
			return _info(b, rnd, ev)
	return {}


static func _info(b: Dictionary, rnd: int, ev: int) -> Dictionary:
	var due := rnd * cycle_len() + int(b.day)
	return {"key": b.key, "kind": b.kind, "who": String(b.get("who", "")), "day": int(b.day),
		"round": rnd, "due": due, "evening": ev, "late": due < ev, "title": title_of(b, rnd)}


static func scene(save: Dictionary, b: Dictionary) -> Array:
	if b.is_empty():
		return []
	var out: Array = []
	if int(b.get("round", 0)) > 0:
		out.append(["n", CD.REPEAT_BIRTHDAY if b.kind == "birthday" else CD.REPEAT_CREW])
	if b.get("late", false):
		out.append(["n", "The calendar says it was meant to be the other evening. The crew has decided it's tonight. Nobody argues with the crew."])
	var src: Array = CD.BIRTHDAY_SCENES[b.who] if b.kind == "birthday" else CD.CREW_SCENES[b.key]
	out.append_array(src)
	return _fill(out, b)


static func with_steps(save: Dictionary, b: Dictionary, id: String) -> Array:
	if b.is_empty() or not CD.WITH.has(id):
		return []
	var k: String = String(b.key)
	if b.kind == "birthday":
		k = "own" if String(b.who) == id else "other"
	return _fill(CD.WITH[id].get(k, []), b)


## One call per evening, when the steps are built: returns beat + date's line + the evening, and marks the beat seen.
## hearts false (a night together): the choice still plays but gives no hearts, like the ask before a night.
static func wrap(save: Dictionary, id: String, queue: Array, hearts := true) -> Array:
	var b := beat(save)
	if b.is_empty():
		save["cal_live"] = {}
		return queue
	_mark(save, b)
	save["cal_live"] = {"key": b.key, "round": b.round, "evening": b.evening}
	var ws := with_steps(save, b, id)
	if not hearts:
		for st in ws:
			if st[0] == "c":
				for o in st[1]:
					o[1] = 0
	return scene(save, b) + ws + queue


## The evening was left before its end: the beat is due again next evening.
static func rollback(save: Dictionary) -> void:
	var live: Dictionary = save.get("cal_live", {})
	if live.is_empty() or int(live.get("evening", -1)) != evening(save):
		return
	var s: Array = save.get("cal_seen", [])
	s.erase(_tag(save, live.key, int(live.round)))
	save["cal_seen"] = s
	save["cal_live"] = {}


static func _mark(save: Dictionary, b: Dictionary) -> void:
	var pre := "%d:" % int(save.get("leaves", 1))
	var keep: Array = []
	for t in save.get("cal_seen", []):
		if String(t).begins_with(pre):   # older leaves drop out, so the list never grows past a leave
			keep.append(t)
	var t := _tag(save, b.key, int(b.round))
	if not keep.has(t):
		keep.append(t)
	save["cal_seen"] = keep


static func _fill(steps: Array, b: Dictionary) -> Array:
	var who := ""
	if String(b.get("who", "")) != "":
		who = D.CAST[b.who].name
	return _fill_any(steps.duplicate(true), who)


static func _fill_any(x, who: String):
	if x is String:
		return x.replace("{who}", who)
	if x is Array:
		var out: Array = []
		for y in x:
			out.append(_fill_any(y, who))
		return out
	return x


## Short, for the picker's top bar: "Calendar ♥" when tonight has a beat. The tooltip names it.
static func button_label(save: Dictionary) -> String:
	return "Calendar ♥" if not beat(save).is_empty() else "Calendar"


static func button_tooltip(save: Dictionary) -> String:
	var b := beat(save)
	return ("Tonight: %s. Whoever you spend the evening with, it comes too." % b.title) if not b.is_empty() else "The resort calendar: what's coming up this shore leave."


## Every beat in the round being played, in order, each with its status: "seen", "tonight" or "soon".
static func entries(save: Dictionary) -> Array:
	var ev := evening(save)
	var rnd := round_of(ev)
	var tonight := beat(save)
	var out: Array = []
	for b in CD.BEATS:
		var st := "soon"
		if seen(save, b.key, rnd):
			st = "seen"
		elif not tonight.is_empty() and tonight.key == b.key and int(tonight.round) == rnd:
			st = "tonight"
		out.append({"key": b.key, "kind": b.kind, "who": String(b.get("who", "")), "day": int(b.day),
			"evening": rnd * cycle_len() + int(b.day), "title": title_of(b, rnd), "status": st})
	return out


static func make_page(save: Dictionary) -> Control:
	var p := CalendarPage.new()
	p.save = save
	return p


## The log page: a parchment sheet with the thirty evenings as a grid of little squares (code-drawn icons on beat
## evenings, tonight ringed in rose), and one beat at a time on a pinned note on the right (Q5 follow-up, 21 Dec:
## it was a list). Click "Close" or press Escape.
class CalendarPage extends Control:
	const PAGE := Color("#f3e6cc")
	const EDGE := Color("#e2cfa9")
	const INK := Color("#2b1d2e")
	const ROSE := Color("#e46b8a")
	const PLUM := Color("#3a2450")
	const GOLD := Color("#e8b45a")
	const SEA := Color("#4f8fb0")
	const SHEET := Rect2(70, 50, 1140, 620)
	const GRID_POS := Vector2(100, 150)
	const CELL := Vector2(98, 92)
	const COLS := 6

	const NOTE := Rect2(748, 146, 410, 360)

	var save: Dictionary = {}
	var f_title: Font
	var f_hand: Font
	var f_body: Font
	var _ents: Array = []
	var _sel := 0
	var _n_title: Label
	var _n_blurb: Label

	func _init() -> void:
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_STOP
		f_title = _font("res://assets/fonts/Cinzel.ttf")
		f_hand = _font("res://assets/fonts/Caveat.ttf")
		f_body = _font("res://assets/fonts/Nunito.ttf")

	static func _font(p: String) -> Font:
		return load(p) if ResourceLoader.exists(p) else ThemeDB.fallback_font

	func _ready() -> void:
		var Cal = load("res://scripts/features/calendar.gd")
		var ev: int = Cal.evening(save)
		var rnd: int = Cal.round_of(ev)
		var head := Label.new()
		head.text = "Resort calendar · Halcyon Shore" + ("  (time unchained, round %d)" % (rnd + 1) if rnd > 0 else "")
		head.add_theme_font_override("font", f_title)
		head.add_theme_font_size_override("font_size", 26)
		head.add_theme_color_override("font_color", PLUM)
		head.position = Vector2(100, 66)
		add_child(head)
		var sub := Label.new()
		sub.text = "Evening %d. Beats come on the evening they're due, or the next one you play." % ev
		sub.add_theme_font_override("font", f_hand)
		sub.add_theme_font_size_override("font_size", 19)
		sub.add_theme_color_override("font_color", Color(INK, 0.75))
		sub.position = Vector2(100, 104)
		add_child(sub)
		# Q5 follow-up (21 Dec): no list beside the grid. One beat at a time on a pinned note (tonight's, else the next
		# one); tap a marked evening, or use the pen arrows or Left/Right, to read another.
		_ents = Cal.entries(save)
		_ents.sort_custom(func(a, b): return int(a.evening) < int(b.evening))
		_sel = 0
		for i in _ents.size():
			if _ents[i].status == "tonight":
				_sel = i
				break
		if _ents.size() > 0 and _ents[_sel].status != "tonight":
			_sel = _ents.size() - 1
			for i in _ents.size():
				if _ents[i].status == "soon":
					_sel = i
					break
		var n: int = Cal.cycle_len()
		for i in _ents.size():
			var e: Dictionary = _ents[i]
			var d := int(e.day)
			var b := Button.new()
			b.name = "Day%d" % d
			b.flat = true
			b.focus_mode = Control.FOCUS_ALL
			b.tooltip_text = "Evening %d: %s" % [e.evening, e.title]
			for st in ["normal", "hover", "pressed", "focus", "hover_pressed"]:
				b.add_theme_stylebox_override(st, StyleBoxEmpty.new())
			b.position = GRID_POS + Vector2(((d - 1) % COLS) * CELL.x, ((d - 1) / COLS) * CELL.y)
			b.size = CELL - Vector2(8, 8)
			b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			b.pressed.connect(_pick.bind(i))
			b.focus_entered.connect(_pick.bind(i))
			b.mouse_entered.connect(queue_redraw)
			b.mouse_exited.connect(queue_redraw)
			add_child(b)
		_n_title = _line("", 40, f_hand, PLUM)
		_n_title.position = NOTE.position + Vector2(28, 150)
		_n_title.custom_minimum_size = Vector2(NOTE.size.x - 56, 0)
		_n_title.size = Vector2(NOTE.size.x - 56, 0)
		add_child(_n_title)
		_n_blurb = _line("", 26, f_hand, Color(INK, 0.85))
		_n_blurb.position = NOTE.position + Vector2(28, 210)
		_n_blurb.custom_minimum_size = Vector2(NOTE.size.x - 56, 0)
		_n_blurb.size = Vector2(NOTE.size.x - 56, 0)
		add_child(_n_blurb)
		for k in [-1, 1]:
			var a := Button.new()
			a.name = "Earlier" if k < 0 else "Later"
			a.text = "‹ earlier" if k < 0 else "later ›"
			a.flat = true
			a.add_theme_font_override("font", f_hand)
			a.add_theme_font_size_override("font_size", 24)
			for cn in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
				a.add_theme_color_override(cn, ROSE.darkened(0.15) if cn == "font_color" else ROSE.darkened(0.4))
			a.position = Vector2(NOTE.position.x + 20.0 if k < 0 else NOTE.end.x - 110.0, NOTE.end.y + 6.0)
			a.pressed.connect(func(): _step(k))
			add_child(a)
		var seen_n := _ents.filter(func(x): return x.status == "seen").size()
		var tally := _line("%d celebrated, %d still to come. Tap a marked evening to read it." % [seen_n, _ents.size() - seen_n], 18, f_hand, Color(INK, 0.65))
		tally.position = Vector2(NOTE.position.x, NOTE.end.y + 52.0)
		tally.custom_minimum_size = Vector2(NOTE.size.x, 0)
		add_child(tally)
		_show()
		var close := Button.new()
		close.text = "Close"
		close.add_theme_font_override("font", f_body)
		close.add_theme_font_size_override("font_size", 18)
		close.position = Vector2(1090, 612)
		close.pressed.connect(queue_free)
		add_child(close)

	func _line(t: String, fs: int, f: Font, col: Color) -> Label:
		var l := Label.new()
		l.text = t
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(420, 0)
		l.add_theme_font_override("font", f)
		l.add_theme_font_size_override("font_size", fs)
		l.add_theme_color_override("font_color", col)
		return l

	func _unhandled_key_input(e: InputEvent) -> void:
		if e.is_pressed() and e is InputEventKey and e.keycode == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			queue_free()
		elif e.is_pressed() and e is InputEventKey and e.keycode in [KEY_LEFT, KEY_RIGHT] and not (get_viewport().gui_get_focus_owner() is Button and String(get_viewport().gui_get_focus_owner().name).begins_with("Day")):
			get_viewport().set_input_as_handled()
			_step(-1 if e.keycode == KEY_LEFT else 1)

	func _pick(i: int) -> void:
		_sel = clampi(i, 0, _ents.size() - 1)
		_show()

	func _step(k: int) -> void:
		if _ents.is_empty():
			return
		_sel = posmod(_sel + k, _ents.size())
		_show()

	## Fills the pinned note with the selected beat (its icon and ribbon are drawn in _draw).
	func _show() -> void:
		if _ents.is_empty() or _n_title == null:
			return
		var e: Dictionary = _ents[_sel]
		_n_title.text = String(e.title)
		_n_blurb.text = CD.BLURBS["birthday" if e.kind == "birthday" else e.key]
		_n_title.add_theme_color_override("font_color", Color(PLUM, 0.55) if e.status == "seen" else PLUM)
		queue_redraw()

	func _draw() -> void:
		var Cal = load("res://scripts/features/calendar.gd")
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.04, 0.1, 0.6))
		for i in 3:
			draw_rect(Rect2(SHEET.position + Vector2(4 - i, 4 - i), SHEET.size), EDGE)
		draw_rect(SHEET, PAGE)
		draw_rect(SHEET.grow(-8), Color(ROSE, 0.35), false, 2.0)
		_draw_note()
		var ev: int = Cal.evening(save)
		var rnd: int = Cal.round_of(ev)
		var today: int = Cal.day_of(ev)
		var by_day := {}
		for e in Cal.entries(save):
			by_day[e.day] = e
		var n: int = Cal.cycle_len()
		for d in range(1, n + 1):
			var cpos := GRID_POS + Vector2(((d - 1) % COLS) * CELL.x, ((d - 1) / COLS) * CELL.y)
			var r := Rect2(cpos, CELL - Vector2(8, 8))
			var past := d < today
			draw_rect(r, Color(1, 1, 1, 0.35) if not past else Color(INK, 0.06))
			draw_rect(r, Color(INK, 0.25), false, 1.0)
			draw_string(f_hand, r.position + Vector2(6, 22), str(rnd * n + d), HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(INK, 0.45 if past else 0.8))
			if by_day.has(d):
				var e: Dictionary = by_day[d]
				var c := r.get_center() + Vector2(10, 2)
				var faded: bool = e.status == "seen"
				_icon(e, c, faded)
				if faded:
					draw_string(f_body, r.position + Vector2(r.size.x - 20, 20), "✓", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(INK, 0.6))
			if d == today:
				draw_rect(r.grow(2), ROSE, false, 3.0)
			if not _ents.is_empty() and int(_ents[_sel].day) == d:   # the one on the note
				draw_rect(r.grow(5), GOLD, false, 2.5)
		draw_string(f_hand, Vector2(GRID_POS.x, GRID_POS.y + 5 * CELL.y + 22), "Ringed: tonight.  Lanterns, storm cloud, steam, cake: crew nights and birthdays.", HORIZONTAL_ALIGNMENT_LEFT, 600, 17, Color(INK, 0.65))

	## The pinned note on the right: a ribbon for when it is, the beat's icon drawn large, a pin.
	func _draw_note() -> void:
		if _ents.is_empty():
			return
		var e: Dictionary = _ents[_sel]
		var r := NOTE
		draw_rect(Rect2(r.position + Vector2(4, 6), r.size), Color(0, 0, 0, 0.18))
		draw_rect(r, Color("#fbf6ec"))
		draw_rect(r.grow(-6), Color(ROSE, 0.25), false, 1.0)
		var when := "Tonight" if e.status == "tonight" else ("Celebrated, evening %d" % e.evening if e.status == "seen" else "Evening %d" % e.evening)
		var rc := ROSE if e.status == "tonight" else (Color(INK, 0.35) if e.status == "seen" else Color("#7fa98e"))
		var rib := Rect2(r.position + Vector2(-10, 22), Vector2(f_hand.get_string_size(when, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x + 36.0, 34))
		draw_rect(rib, rc)
		draw_colored_polygon(PackedVector2Array([rib.position + Vector2(0, rib.size.y), rib.position + Vector2(10, rib.size.y), rib.position + Vector2(10, rib.size.y + 8)]), rc.darkened(0.4))
		draw_string(f_hand, rib.position + Vector2(20, 25), when, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color("#fff6f0"))
		draw_set_transform(Vector2(r.end.x - 74.0, r.position.y + 76.0), 0.0, Vector2(2.0, 2.0))
		_icon(e, Vector2.ZERO, e.status == "seen")
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_circle(Vector2(r.get_center().x, r.position.y + 4.0), 6.0, ROSE)
		draw_circle(Vector2(r.get_center().x - 1.5, r.position.y + 2.5), 2.0, Color(1, 1, 1, 0.7))
		draw_string(f_hand, Vector2(r.position.x + 28, r.end.y - 20), "%d of %d" % [_sel + 1, _ents.size()], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(INK, 0.5))

	func _icon(e: Dictionary, c: Vector2, faded: bool) -> void:
		var a := 0.4 if faded else 1.0
		match String(e.key):
			"lantern":
				draw_circle(c, 22, Color(GOLD, 0.25 * a))
				draw_rect(Rect2(c + Vector2(-10, -13), Vector2(20, 26)), Color("#e8743a", a))
				draw_line(c + Vector2(-12, -14), c + Vector2(12, -14), Color(INK, a), 2.0)
				draw_line(c + Vector2(-12, 14), c + Vector2(12, 14), Color(INK, a), 2.0)
				draw_line(c + Vector2(0, -14), c + Vector2(0, -20), Color(INK, a), 1.5)
				draw_circle(c, 4, Color(GOLD.lightened(0.4), a))
			"storm":
				for o in [Vector2(-10, -4), Vector2(4, -10), Vector2(14, -2), Vector2(0, 0)]:
					draw_circle(c + o, 10, Color("#6d6a86", a))
				for i in 4:
					var x := -12.0 + i * 8.0
					draw_line(c + Vector2(x, 12), c + Vector2(x - 4, 22), Color(SEA, a), 2.0)
				draw_polyline(PackedVector2Array([c + Vector2(6, 6), c + Vector2(1, 15), c + Vector2(7, 15), c + Vector2(2, 25)]), Color(GOLD, a), 2.0)
			"springs":
				for i in 2:
					var yy := 10.0 + i * 8.0
					var pts := PackedVector2Array()
					for k in 9:
						pts.append(c + Vector2(-20 + k * 5, yy + sin(k * 1.4) * 2.5))
					draw_polyline(pts, Color(SEA, a), 2.0)
				for sx in [-9, 0, 9]:
					var st := PackedVector2Array()
					for k in 7:
						st.append(c + Vector2(sx + sin(k * 1.2) * 3.0, 4 - k * 4))
					draw_polyline(st, Color(INK, 0.35 * a), 1.5)
			_:
				var col := Color(D.CAST[e.who].color) if D.CAST.has(e.who) else ROSE
				draw_rect(Rect2(c + Vector2(-16, -2), Vector2(32, 16)), Color(col, a))
				draw_rect(Rect2(c + Vector2(-16, -4), Vector2(32, 5)), Color(PAGE.lightened(0.5), a))
				draw_line(c + Vector2(0, -4), c + Vector2(0, -14), Color(INK, a), 2.0)
				draw_circle(c + Vector2(0, -17), 3, Color(GOLD, a))
				draw_string(f_hand, c + Vector2(-36, 32), String(D.CAST[e.who].name) if D.CAST.has(e.who) else "", HORIZONTAL_ALIGNMENT_CENTER, 72, 14, Color(INK, 0.8 * a))
