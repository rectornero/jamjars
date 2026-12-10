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
## evenings, tonight ringed in rose), and the beats listed on the right. Click "Close" or press Escape.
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

	var save: Dictionary = {}
	var f_title: Font
	var f_hand: Font
	var f_body: Font
	var _list: VBoxContainer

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
		var scr := ScrollContainer.new()
		scr.position = Vector2(730, 140)
		scr.size = Vector2(450, 450)
		scr.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		add_child(scr)
		_list = VBoxContainer.new()
		_list.custom_minimum_size = Vector2(430, 0)
		_list.add_theme_constant_override("separation", 4)
		scr.add_child(_list)
		var ents: Array = Cal.entries(save)
		var ordered: Array = ents.filter(func(x): return x.status != "seen") + ents.filter(func(x): return x.status == "seen")
		for e in ordered:   # what's coming first, what's been celebrated after
			var col := INK if e.status != "seen" else Color(INK, 0.45)
			if e.status == "tonight":
				col = ROSE.darkened(0.25)
			var mark: String = {"seen": "✓ ", "tonight": "♥ ", "soon": "· "}[e.status]
			_list.add_child(_line("%sEvening %d: %s%s" % [mark, e.evening, e.title, "  (tonight)" if e.status == "tonight" else ""], 18, f_body, col))
			var blurb: String = CD.BLURBS["birthday" if e.kind == "birthday" else e.key]
			_list.add_child(_line("    " + blurb, 15, f_hand, Color(col, 0.8)))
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

	func _draw() -> void:
		var Cal = load("res://scripts/features/calendar.gd")
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.04, 0.1, 0.6))
		for i in 3:
			draw_rect(Rect2(SHEET.position + Vector2(4 - i, 4 - i), SHEET.size), EDGE)
		draw_rect(SHEET, PAGE)
		draw_rect(SHEET.grow(-8), Color(ROSE, 0.35), false, 2.0)
		var y := SHEET.position.y + 46.0
		while y < SHEET.end.y - 10:
			draw_line(Vector2(712, y), Vector2(SHEET.end.x - 16, y), Color("#c9b48d", 0.35), 1.0)
			y += 28.0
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
		draw_string(f_hand, Vector2(GRID_POS.x, GRID_POS.y + 5 * CELL.y + 22), "Ringed: tonight.  Lanterns, storm cloud, steam, cake: crew nights and birthdays.", HORIZONTAL_ALIGNMENT_LEFT, 600, 17, Color(INK, 0.65))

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
