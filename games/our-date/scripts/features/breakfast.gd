extends Control
## Breakfast with the whole crew, every day, before you pick the evening (Nero-approved feature).
## The crew is on holiday at a seaside resort with hot springs; the Contrary is tied up at the pier.
## Short (4-8 lines), skippable, drawn in code inside the Ship's Log frame: a long breakfast table on the left page
## (dates as head crops of their figures, friends as their crew faces), the conversation on the right page.
##
## API (wiring in main.gd: DECISIONS.md, v1.4):
##   Breakfast.due(save) -> bool                       true once per day (day = shore leave + evening count)
##   Breakfast.make(save, opts) -> Control             full-rect screen; signals finished(), chose(id)
##   Breakfast.note_evening(save, id, kind, finale)    remember who last evening was with (call when an evening ends)
##   Breakfast.plan(save) -> Dictionary                pure: what today's breakfast will say (tests use it)
##   Breakfast.apply(save, plan, chosen)               writes the breakfast_* keys; make() calls it on finish/skip
## Nothing runs on the real clock, nothing is lost, and the only reward is +2 closeness for who you sit beside.
## Save keys (all prefixed breakfast_): day, seen, last, farce_day, farce_pair, endings_seen, beside, count.

signal finished
signal chose(id: String)

const D := preload("res://scripts/data.gd")
const N := preload("res://scripts/needs.gd")
const B := preload("res://scripts/features/breakfast_data.gd")
const LogBook := preload("res://scripts/log_book.gd")

const FARCE_GAP := 3          # days between two double-booking scenes
const FARCE_CLOSE := 80       # both closeness at or above this also triggers it
const SEAT_BONUS := 2         # closeness for the one you sit beside (the only reward; nothing is ever taken away)

const C_INK := Color("#2b1d2e")
const C_PLUM := Color("#3a2450")
const C_PAPER := Color("#f5e9d4")
const C_ROSE := Color("#e46b8a")
const C_GOLD := Color("#e8b45a")

var save: Dictionary = {}
var plan_d: Dictionary = {}
var text_scale := 1.0
var reduced := false
var chosen_id := ""

var f_title: Font = preload("res://assets/fonts/Cinzel.ttf")
var f_body: Font = preload("res://assets/fonts/Nunito.ttf")
var f_hand: Font = preload("res://assets/fonts/Caveat.ttf")

var _queue: Array = []
var _shown := 0
var _done := false
var _table: Control
var _list: VBoxContainer
var _scroll: ScrollContainer
var _btns: HBoxContainer
var _next_btn: Button


# --- Pure logic ---------------------------------------------------------------

static func day_key(save: Dictionary) -> String:
	return "%d:%d" % [int(save.get("leaves", 1)), int(save.get("evenings", 0))]


static func due(save: Dictionary) -> bool:
	return str(save.get("breakfast_day", "")) != day_key(save)


## Call when an evening ends (after save.evenings has gone up). kind: main's _kind, or "game" for a game together.
static func note_evening(save: Dictionary, id: String, kind: String, finale := "") -> void:
	var k := kind
	if finale == "stay":
		k = "night"
	elif k in ["route", "quiet", "epilogue", "friends", ""]:
		k = "date"
	save["breakfast_last"] = {"id": id, "kind": k, "key": day_key(save)}


static func pname(save: Dictionary) -> String:
	var n: String = str(save.get("name", ""))
	return n if n != "" else "Stargazer"


static func person_name(id: String) -> String:
	if D.CAST.has(id):
		return D.CAST[id].name
	if B.FRIENDS.has(id):
		return B.FRIENDS[id].name
	return ""


static func person_color(id: String) -> Color:
	if D.CAST.has(id):
		return Color(D.CAST[id].color)
	if B.FRIENDS.has(id):
		return Color(B.FRIENDS[id].color)
	return C_INK


static func _fill(t: String, save: Dictionary, who := "", a := "", b := "", n := 0) -> String:
	return t.replace("{you}", pname(save)).replace("{who}", person_name(who)).replace("{a}", person_name(a)).replace("{b}", person_name(b)).replace("{n}", str(n))


static func _opps(save: Dictionary, id: String) -> int:
	var o = save.get("opps", {})
	return int(o.get(id, 0)) if o is Dictionary else 0


static func _closeness(save: Dictionary, id: String) -> int:
	var nd = save.get("needs", {})
	if not (nd is Dictionary) or not (nd.get(id, {}) is Dictionary):
		return N.START
	return int(nd.get(id, {}).get("closeness", N.START))


static func _total_nights(save: Dictionary) -> int:
	var t := 0
	var nn = save.get("nights", {})
	if nn is Dictionary:
		for k in nn:
			t += int(nn[k])
	return t


## Pick from a gossip list: rotate by day, never a line spoken by the person it is about.
static func _pick(list: Array, subject: String, r: int) -> Array:
	var ok: Array = []
	for e in list:
		if e[0] != subject:
			ok.append(e)
	return ok[r % ok.size()]


## The double-booking farce, deterministic: two dates both hold a ready opportunity, or both sit at closeness 80+.
static func farce(save: Dictionary) -> Dictionary:
	var ev := int(save.get("evenings", 0))
	var last_key: String = str(save.get("breakfast_farce_day", ""))
	if last_key != "":
		var parts := last_key.split(":")
		if parts.size() == 2 and int(parts[0]) == int(save.get("leaves", 1)) and ev - int(parts[1]) < FARCE_GAP:
			return {}
	var cands: Array = []
	for why in ["opps", "close"]:
		for i in D.ORDER.size():
			for j in range(i + 1, D.ORDER.size()):
				var a: String = D.ORDER[i]
				var b: String = D.ORDER[j]
				var hit := (_opps(save, a) >= 1 and _opps(save, b) >= 1) if why == "opps" else (_closeness(save, a) >= FARCE_CLOSE and _closeness(save, b) >= FARCE_CLOSE)
				if hit:
					cands.append({"a": a, "b": b, "why": why, "pair": a + "+" + b})
	if cands.is_empty():
		return {}
	var prev: String = str(save.get("breakfast_farce_pair", ""))
	for c in cands:
		if c.pair != prev:
			return c
	return cands[0]


## Today's breakfast. Pure: reads the save, changes nothing.
static func plan(save: Dictionary) -> Dictionary:
	var ev := int(save.get("evenings", 0))
	var day := ev + 1
	var r := absi(int(save.get("seed", 1))) + day
	var lines: Array = []
	var p := {"day": day, "key": day_key(save), "beat": "", "gossip": "", "subject": "", "farce": {}, "lines": lines, "beside": ""}
	lines.append(["n", B.FIRST_OPENER if ev == 0 else B.OPENERS[r % B.OPENERS.size()]])
	var fz := farce(save)
	if not fz.is_empty() and ev > 0:
		var a: String = fz.a
		var b: String = fz.b
		p.farce = fz
		lines.append(["n", _fill(B.FARCE_SETUPS[r % B.FARCE_SETUPS.size()], save, "", a, b)])
		lines.append([a, B.CLAIM[a][r % 2]])
		lines.append([b, B.CLAIM[b][(r + 1) % 2]])
		var cr: Array = B.CROWD[r % B.CROWD.size()]
		lines.append([cr[0], _fill(cr[1], save)])
		return p
	# the rotating pool: the first beat not yet seen, counted from a seed-and-day offset
	var seen: Array = save.get("breakfast_seen", [])
	var unseen: Array = []
	for bt in B.BEATS:
		if not seen.has(bt.id):
			unseen.append(bt)
	if unseen.is_empty():
		unseen = B.BEATS.duplicate()
	var beat: Dictionary = unseen[r % unseen.size()]
	p.beat = beat.id
	for l in beat.lines:
		lines.append([l[0], _fill(l[1], save)])
	# the crew notices
	var g := gossip(save)
	p.gossip = g.kind
	p.subject = g.subject
	lines.append_array(g.lines)
	var bl = save.get("breakfast_last", {})
	if bl is Dictionary and str(bl.get("key", "")) == p.key:
		p.beside = str(bl.get("id", ""))
	return p


## What the crew gossips about today: {kind, subject, lines}. Order: a new ending, last evening (or, on odd days
## when nobody spent the night, a ready opportunity), then running nights, then kind teasing.
static func gossip(save: Dictionary) -> Dictionary:
	var ev := int(save.get("evenings", 0))
	var day := ev + 1
	var r := absi(int(save.get("seed", 1))) + day
	if ev == 0:
		return {"kind": "first", "subject": "", "lines": [[B.FIRST[0][0], _fill(B.FIRST[0][1], save)], [B.FIRST[1][0], _fill(B.FIRST[1][1], save)]]}
	# endings reached since the last breakfast
	var seen: Array = save.get("breakfast_endings_seen", [])
	var ending = save.get("ending", {})
	if ending is Dictionary:
		for id in D.ORDER:
			var e: String = str(ending.get(id, ""))
			if e == "" or seen.has(id + ":" + e):
				continue
			var grp := "friends" if e == "friends" else ("door" if e == "door" else ("story" if e.begins_with("story_") else "stay"))
			var t: Array = _pick(B.ENDINGS[grp], id, r)
			return {"kind": "ending_" + grp, "subject": id, "lines": [[t[0], _fill(t[1], save, id)], [id, B.CAUGHT[id][r % B.CAUGHT[id].size()]]]}
	var ready := ""
	for k in D.ORDER.size():
		var o: String = D.ORDER[(k + day) % D.ORDER.size()]
		if _opps(save, o) >= 1 and int(save.get("nights", {}).get(o, 0) if save.get("nights", {}) is Dictionary else 0) < N.STORY_NIGHTS:
			ready = o
			break
	var bl = save.get("breakfast_last", {})
	var last_ok: bool = bl is Dictionary and str(bl.get("key", "")) == day_key(save) and D.CAST.has(str(bl.get("id", "")))
	var last_kind: String = str(bl.get("kind", "date")) if last_ok else ""
	if ready != "" and (not last_ok or (last_kind != "night" and day % 2 == 1)):
		var t: Array = _pick(B.READY, ready, r)
		return {"kind": "ready", "subject": ready, "lines": [[t[0], _fill(t[1], save, ready)], [ready, B.READY_REPLY[ready][r % 2]]]}
	if last_ok:
		var id: String = bl.id
		var kind: String = last_kind if B.LAST.has(last_kind) else "date"
		var t: Array = _pick(B.LAST[kind], id, r)
		var reply: Array = B.MORNING[id] if kind == "night" else B.CAUGHT[id]
		return {"kind": "last_" + kind, "subject": id, "lines": [[t[0], _fill(t[1], save, id)], [id, reply[r % reply.size()]]]}
	var tn := _total_nights(save)
	if tn >= 2 and day % 3 == 0:
		var t: Array = B.RUNNING[r % B.RUNNING.size()]
		return {"kind": "running", "subject": "", "lines": [[t[0], _fill(t[1], save, "", "", "", tn)]]}
	var t: Array = B.TEASE[r % B.TEASE.size()]
	return {"kind": "tease", "subject": "", "lines": [[t[0], _fill(t[1], save)]]}


## The farce's two closing lines once you've picked a seat.
static func after_choice(save: Dictionary, p: Dictionary, chosen: String) -> Array:
	if p.farce.is_empty() or not (chosen in [p.farce.a, p.farce.b]):
		return []
	var other: String = p.farce.b if chosen == p.farce.a else p.farce.a
	var r := absi(int(save.get("seed", 1))) + int(p.day)
	return [[chosen, B.CHOSEN[chosen][r % 2]], [other, B.GRACIOUS[other][r % 2]]]


## Writes today's breakfast into the save (the caller saves to disk). chosen = "" when skipped or no farce.
static func apply(save: Dictionary, p: Dictionary, chosen := "") -> void:
	save["breakfast_day"] = p.key
	save["breakfast_count"] = int(save.get("breakfast_count", 0)) + 1
	if p.beat != "":
		var seen: Array = save.get("breakfast_seen", [])
		if not seen.has(p.beat):
			seen.append(p.beat)
		if seen.size() >= B.BEATS.size():
			seen = [p.beat]   # the whole pool has played: start again, but never with the beat just heard
		save["breakfast_seen"] = seen
	var beside: String = p.beside
	if not p.farce.is_empty():
		save["breakfast_farce_day"] = p.key
		save["breakfast_farce_pair"] = p.farce.pair
		if chosen in [p.farce.a, p.farce.b]:
			N.nudge(save, chosen, "closeness", SEAT_BONUS)
			beside = chosen
	save["breakfast_beside"] = beside
	var es: Array = save.get("breakfast_endings_seen", [])
	var ending = save.get("ending", {})
	if ending is Dictionary:
		for id in ending:
			var k := "%s:%s" % [id, ending[id]]
			if str(ending[id]) != "" and not es.has(k):
				es.append(k)
	save["breakfast_endings_seen"] = es


static func make(save: Dictionary, opts := {}) -> Control:
	var b: Control = load("res://scripts/features/breakfast.gd").new()
	b.save = save
	b.plan_d = plan(save)
	b.text_scale = float(opts.get("text_scale", 1.0))
	b.reduced = bool(opts.get("reduced", false))
	return b


# --- Screen -------------------------------------------------------------------

func _fs(n: int) -> int:
	return int(round(n * text_scale))


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if plan_d.is_empty():
		plan_d = plan(save)
	var book := LogBook.new()
	book.font_hand = f_hand
	book.page_no = int(plan_d.day)
	book.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	book.resized.connect(book.queue_redraw)   # log_book.gd draws from its size; keep it in step
	add_child(book)
	_table = TableArt.new()
	_table.owner_bf = self
	_table.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_table.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_table)
	_table.setup(plan_d)
	var head := _label("Ship's Log · breakfast, day %d" % int(plan_d.day), 26, f_title, C_PAPER)
	head.position = Vector2(30, 18)
	head.autowrap_mode = TextServer.AUTOWRAP_OFF
	add_child(head)
	var sub := _label("The whole crew, one table, on the terrace above the springs", 19, f_hand, C_PLUM)
	sub.position = Vector2(64, 84)
	sub.size = Vector2(440, 30)
	add_child(sub)
	# the right page gets its own heading, so the talk reads as a page of the log, not a chat dump (1.0 review)
	var rhead := _label("At the table", 24, f_title, C_PLUM)
	rhead.position = Vector2(682, 78)
	rhead.autowrap_mode = TextServer.AUTOWRAP_OFF
	add_child(rhead)
	var pen := Line2D.new()   # a soft pink pen stroke under it
	pen.width = 3.0
	pen.default_color = Color(C_ROSE, 0.75)
	pen.joint_mode = Line2D.LINE_JOINT_ROUND
	pen.begin_cap_mode = Line2D.LINE_CAP_ROUND
	pen.end_cap_mode = Line2D.LINE_CAP_ROUND
	for k in 9:
		pen.add_point(Vector2(682 + k * 24.0, 118 + sin(k * 1.3) * 1.6 + k * 0.2))
	add_child(pen)
	_scroll = ScrollContainer.new()
	_scroll.position = Vector2(672, 132)
	_scroll.size = Vector2(556, 446)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER   # still scrolls by wheel or drag; no grey bar on the paper
	add_child(_scroll)
	_list = VBoxContainer.new()
	_list.custom_minimum_size = Vector2(536, 0)
	_list.add_theme_constant_override("separation", 14)
	_scroll.add_child(_list)
	_btns = HBoxContainer.new()
	_btns.position = Vector2(682, 590)
	_btns.add_theme_constant_override("separation", 12)
	add_child(_btns)
	_queue = (plan_d.lines as Array).duplicate()
	_show_next()


## Morning sea and sky round the edges of the book (drawn under it), so the resort shows.
func _draw() -> void:
	for i in 24:
		draw_rect(Rect2(0, i * 30.0, 1280, 31), Color("#2c5670").lerp(Color("#4f93a8"), i / 23.0))
	for i in 6:
		draw_line(Vector2(0, 690 + i * 5), Vector2(1280, 690 + i * 5), Color(1, 1, 1, 0.08), 1.0)


func _label(t: String, size: int, font: Font, col: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", _fs(size))
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _button(t: String, cb: Callable, primary := false) -> Button:
	var b := Button.new()
	b.text = t
	b.add_theme_font_override("font", f_title if primary else f_body)
	b.add_theme_font_size_override("font_size", _fs(17 if primary else 15))
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		var base := C_ROSE if primary else C_PAPER
		sb.bg_color = base.lightened(0.12) if st in ["hover", "focus"] else (base.darkened(0.12) if st == "pressed" else base)
		sb.set_corner_radius_all(20)
		sb.border_color = C_GOLD if st != "normal" else (C_ROSE.darkened(0.25) if primary else C_ROSE)
		sb.set_border_width_all(2)
		sb.content_margin_left = 16; sb.content_margin_right = 16
		sb.content_margin_top = 7; sb.content_margin_bottom = 7
		b.add_theme_stylebox_override(st, sb)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, C_PAPER if primary else C_INK)
	b.pressed.connect(cb)
	return b


func _buttons() -> void:
	for c in _btns.get_children():
		c.queue_free()
	_next_btn = null
	if _done:
		return
	if not _queue.is_empty():
		_next_btn = _button("Pass the barley", _show_next, true)
		_btns.add_child(_next_btn)
	elif not (plan_d.farce as Dictionary).is_empty() and chosen_id == "":
		for id in [plan_d.farce.a, plan_d.farce.b]:
			var cb := _button("Sit beside %s" % person_name(id), _choose.bind(id), true)
			_btns.add_child(cb)
	else:
		_next_btn = _button("On with the day", _finish, true)
		_btns.add_child(_next_btn)
	if not _queue.is_empty() or (chosen_id == "" and not (plan_d.farce as Dictionary).is_empty()):
		_btns.add_child(_button("Skip breakfast", _finish))
	if _next_btn and is_inside_tree():
		_next_btn.grab_focus.call_deferred()


## Next line. Public so tests (and a click-anywhere handler) can drive it.
func _show_next() -> void:
	if _queue.is_empty():
		_buttons()
		return
	var l: Array = _queue.pop_front()
	_shown += 1
	_add_line(l)
	_table.speak(str(l[0]))
	_buttons()


func _add_line(l: Array) -> void:
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.scroll_active = false
	rt.mouse_filter = Control.MOUSE_FILTER_PASS
	rt.add_theme_font_override("normal_font", f_hand)
	rt.add_theme_font_override("bold_font", f_title)
	rt.add_theme_font_override("italics_font", f_body)
	rt.add_theme_font_size_override("normal_font_size", _fs(27))
	rt.add_theme_font_size_override("bold_font_size", _fs(17))
	rt.add_theme_font_size_override("italics_font_size", _fs(19))
	rt.add_theme_color_override("default_color", C_INK)
	rt.add_theme_constant_override("line_separation", -4)
	var txt: String = str(l[1]).replace("[", "[lb]")
	if l[0] == "n":   # the narrator: a darker, bigger aside across the page, no face
		rt.custom_minimum_size = Vector2(520, 0)
		rt.text = "[i][color=#4a3854]%s[/color][/i]" % txt
		var pad := MarginContainer.new()
		pad.add_theme_constant_override("margin_left", 10)
		pad.add_theme_constant_override("margin_top", 4)
		pad.mouse_filter = Control.MOUSE_FILTER_PASS
		pad.add_child(rt)
		_list.add_child(pad)
	else:   # a speaker: a stroke of her colour, her name, the line in hand (no face bubbles: her figure is on the left page)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		row.mouse_filter = Control.MOUSE_FILTER_PASS
		var stroke := ColorRect.new()
		stroke.color = Color(person_color(str(l[0])), 0.75)
		stroke.custom_minimum_size = Vector2(4, 0)
		stroke.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(stroke)
		rt.custom_minimum_size = Vector2(500, 0)
		rt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rt.text = "[b][color=#%s]%s[/color][/b]\n%s" % [person_color(l[0]).darkened(0.35).to_html(false), person_name(l[0]).to_upper(), txt]
		row.add_child(rt)
		_list.add_child(row)
		if not reduced:   # each new line settles in
			row.modulate.a = 0.0
			create_tween().tween_property(row, "modulate:a", 1.0, 0.25)
	if _scroll.is_inside_tree():
		_scroll_down.call_deferred()


func _scroll_down() -> void:
	if not is_inside_tree():
		return
	await get_tree().process_frame   # let the new line lay out first
	if is_instance_valid(_scroll):
		_scroll.scroll_vertical = int(_scroll.get_v_scroll_bar().max_value)


func _choose(id: String) -> void:
	if chosen_id != "" or _done:
		return
	chosen_id = id
	_table.beside = id
	chose.emit(id)
	_queue.append_array(after_choice(save, plan_d, id))
	_show_next()


func _finish() -> void:
	if _done:
		return
	_done = true
	apply(save, plan_d, chosen_id)
	_buttons()
	finished.emit()


## A tap anywhere on the page goes on, like the date screen (phones: the button is not the only way).
func _gui_input(e: InputEvent) -> void:
	var tap: bool = (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventScreenTouch and e.pressed)
	if not tap or _done:
		return
	accept_event()
	if not _queue.is_empty():
		_show_next()


func lines_shown() -> int:
	return _shown


# --- A speaker's face beside her line --------------------------------------------

class FaceChip extends Control:
	var id := ""
	var tex
	var col := Color.WHITE
	var font: Font

	func setup(who: String, t, c: Color, f: Font) -> void:
		id = who; tex = t; col = c; font = f
		custom_minimum_size = Vector2(50, 50)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		var c := Vector2(25, 25)
		var r := 21.0
		draw_circle(c, r + 3, col)
		if tex:
			var pts := PackedVector2Array()
			var uvs := PackedVector2Array()
			var ts: Vector2 = tex.get_size()
			var cr: Array = B.CROP.get(id, [0, 0, int(ts.x)])
			for k in 28:
				var a := TAU * k / 28.0
				var d := Vector2(cos(a), sin(a))
				pts.append(c + d * r)
				uvs.append(Vector2((cr[0] + cr[2] * (0.5 + d.x * 0.5)) / ts.x, (cr[1] + cr[2] * (0.5 + d.y * 0.5)) / ts.y))
			draw_colored_polygon(pts, Color.WHITE, uvs, tex)
		else:
			draw_circle(c, r, col.lightened(0.4))
			draw_string(font, c + Vector2(-25, 9), id.substr(0, 1).to_upper(), HORIZONTAL_ALIGNMENT_CENTER, 50, 26, col.darkened(0.4))


# --- The table, drawn in code ---------------------------------------------------

class TableArt extends Control:
	var owner_bf
	var seats_top: Array = []
	var seats_bottom: Array = []
	var beside := ""
	var speaking := ""
	var _tex := {}
	var _t := 0.0
	## VN figures: the one speaking now stands in front, the one before stays a step back, dimmed.
	var _now := ""
	var _before := ""
	var _since := 0.0
	var _fig := {}

	const TABLE := Rect2(150, 300, 450, 120)
	## The painted terrace (art desk), when it has landed: drawn into the left page's 4:3 window, and the faces sit
	## on its seats. Seat centres are fractions of the painting (top row, bottom row; six each, left to right).
	const PAINTED := "res://assets/bg/breakfast_terrace.jpg"
	const PAINT_RECT := Rect2(64, 150, 560, 420)
	## Seat centres measured on the painting's plates (art desk note, 1536x1152): faces sit just behind the far plates
	## and just in front of the near ones.
	const PAINT_FAR_X := [416, 557, 703, 853, 1000, 1144]
	const PAINT_NEAR_X := [337, 508, 681, 852, 1024, 1189]
	const PAINT_FAR_Y := 512
	const PAINT_NEAR_Y := 846
	const PAINT_SIZE := Vector2(1536, 1152)
	var _paint: Texture2D
	const CLOTH := Color("#fbf6ec")
	const CHECK := Color("#e46b8a")
	const WOOD := Color("#8a5a3c")

	func setup(p: Dictionary) -> void:
		beside = str(p.beside)
		var front: Array = []
		if not (p.farce as Dictionary).is_empty():
			front = [p.farce.a, p.farce.b]
		elif str(p.beside) != "":
			front = [p.beside]
		var order: Array = front.duplicate()
		for id in B.SEATING:
			if not order.has(id):
				order.append(id)
		# alternate far side / near side, so the first two (beside you) sit either side of your end
		seats_top = []
		seats_bottom = []
		for i in order.size():
			(seats_top if i % 2 == 0 else seats_bottom).append(order[i])
		for id in order:
			_tex[id] = _load_face(id)
		_paint = load(PAINTED) if ResourceLoader.exists(PAINTED) else null

	func _fig_tex(id: String):
		if not _fig.has(id):
			var paths := ["res://assets/figures/%s_neutral.png" % id, "res://assets/place/crew/%s_neutral.png" % id]
			_fig[id] = null
			for path in paths:
				if ResourceLoader.exists(path):
					_fig[id] = load(path)
					break
		return _fig[id]

	## Called for each new line: narration keeps whoever was last on stage.
	func speak(id: String) -> void:
		speaking = id
		if id == "n" or id == "" or id == _now or _fig_tex(id) == null:
			queue_redraw()
			return
		_before = _now
		_now = id
		_since = _t
		queue_redraw()

	func _figures() -> void:
		var r := PAINT_RECT
		var a := 1.0 if owner_bf == null or owner_bf.reduced else clampf((_t - _since) / 0.25, 0.0, 1.0)
		if _before != "":
			_figure(_before, r.position.x + r.size.x * 0.27, Color(0.36, 0.34, 0.44, 1.0), 0.0, 0.9)
		if _now != "":
			var cx := r.position.x + r.size.x * (0.66 if _before != "" else 0.5)
			_figure(_now, cx, Color(1, 1, 1, a), (1.0 - a) * 18.0)

	## Waist up, feet below the frame: the top 62% of the figure, its bottom on the frame's bottom edge.
	func _figure(id: String, cx: float, col: Color, rise: float, scale := 1.0) -> void:
		var tex = _fig_tex(id)
		if tex == null:
			return
		var ts: Vector2 = tex.get_size()
		var src := Rect2(0, 0, ts.x, ts.y * 0.62)
		var k := (PAINT_RECT.size.y - 14.0) * scale / src.size.y
		var size := src.size * k
		var dst := Rect2(cx - size.x / 2, PAINT_RECT.end.y - size.y + rise, size.x, size.y - rise)
		src.size.y -= rise / k
		# keep it inside the photo
		if dst.position.x < PAINT_RECT.position.x:
			var cut := PAINT_RECT.position.x - dst.position.x
			src.position.x += cut / k; src.size.x -= cut / k; dst.position.x += cut; dst.size.x -= cut
		if dst.end.x > PAINT_RECT.end.x:
			var cut2 := dst.end.x - PAINT_RECT.end.x
			src.size.x -= cut2 / k; dst.size.x -= cut2
		draw_texture_rect_region(tex, dst, src, col)

	func _load_face(id: String):
		var path := ("res://assets/figures/%s_neutral.png" % id) if D.CAST.has(id) else ("res://assets/place/faces/%s.png" % id)
		return load(path) if ResourceLoader.exists(path) else null

	func _process(delta: float) -> void:
		if owner_bf and not owner_bf.reduced:
			_t += delta
			queue_redraw()

	func _seat_pos(top: bool, i: int) -> Vector2:
		if _paint:
			var px := Vector2((PAINT_FAR_X if top else PAINT_NEAR_X)[clampi(i, 0, 5)], PAINT_FAR_Y if top else PAINT_NEAR_Y)
			return PAINT_RECT.position + PAINT_RECT.size * px / PAINT_SIZE
		var x := TABLE.position.x + TABLE.size.x * (i + 0.5) / 6.0
		return Vector2(x, TABLE.position.y - 58 if top else TABLE.end.y + 58)

	func _draw() -> void:
		var f: Font = owner_bf.f_hand if owner_bf else ThemeDB.fallback_font
		if _paint:   # the painting, taped into the log like a photo, with VN figures standing over the table (Nero 13 Dec)
			draw_rect(PAINT_RECT.grow(10), Color(0, 0, 0, 0.12))
			draw_rect(PAINT_RECT.grow(6), Color("#fffaf0"))
			draw_texture_rect(_paint, PAINT_RECT, false)
			_figures()
			return
		# the terrace boards under the table
		draw_rect(Rect2(64, 150, 560, 420), Color("#e9d7b5"))
		for y in range(150, 570, 30):
			draw_line(Vector2(64, y), Vector2(624, y), Color("#d4bd95"), 1.0)
		# the hot spring behind the table: a stone-rimmed pool, steaming
		_ellipse(Vector2(566, 128), Vector2(50, 16), Color("#9a8f86"))
		_ellipse(Vector2(566, 128), Vector2(43, 11), Color("#8fd0d4"))
		_ellipse(Vector2(558, 126), Vector2(16, 3), Color(1, 1, 1, 0.4))
		for k in 3:
			_steam(Vector2(546 + k * 20, 122), 26.0, Color(1, 1, 1, 0.85), k)
		# table: legs, top, checked cloth
		draw_rect(TABLE.grow(8), WOOD)
		draw_rect(TABLE, CLOTH)
		var x := TABLE.position.x
		while x < TABLE.end.x:
			draw_rect(Rect2(x, TABLE.position.y, 12, 6), Color(CHECK, 0.55))
			draw_rect(Rect2(x, TABLE.end.y - 6, 12, 6), Color(CHECK, 0.55))
			x += 24
		# middle of the table: bread basket, barley pot, spring eggs, the jam jar
		var cy := TABLE.get_center().y
		draw_circle(Vector2(250, cy), 24, Color("#b07a45"))
		for k in 4:
			draw_circle(Vector2(240 + k * 7, cy - 4 + (k % 2) * 6), 8, Color("#e0b071"))
		draw_circle(Vector2(345, cy), 20, Color("#6b4b7a"))
		draw_rect(Rect2(362, cy - 4, 16, 6), Color("#6b4b7a"))
		_steam(Vector2(345, cy - 22), 22.0, Color(1, 1, 1, 0.85))
		draw_circle(Vector2(440, cy), 22, Color("#ffffff"))
		draw_arc(Vector2(440, cy), 22, 0, TAU, 28, Color("#c9b48d"), 2.0)
		for k in 3:
			draw_circle(Vector2(432 + k * 8, cy + (k % 2) * 5 - 2), 7, Color("#f1e6cf"))
		draw_rect(Rect2(518, cy - 16, 22, 28), Color("#c23a5a"))
		draw_rect(Rect2(516, cy - 20, 26, 6), Color("#e8b45a"))
		# plates and cups
		for top in [true, false]:
			var arr: Array = seats_top if top else seats_bottom
			for i in arr.size():
				var sp := _seat_pos(top, i)
				var py := TABLE.position.y + 26 if top else TABLE.end.y - 26
				draw_circle(Vector2(sp.x, py), 15, Color("#ffffff"))
				draw_arc(Vector2(sp.x, py), 15, 0, TAU, 24, Color("#c9b48d"), 1.5)
				draw_circle(Vector2(sp.x + 22, py), 6, Color("#e7d3a8"))
				_steam(Vector2(sp.x + 22, py - 8), 12.0, Color(1, 1, 1, 0.6), i)
		# you, at the head of the table
		var you := Vector2(100, cy)
		draw_circle(you, 30, Color("#f5e9d4"))
		draw_arc(you, 30, 0, TAU, 40, C_ROSE, 3.0)
		draw_string(f, you + Vector2(-9, 9), "♥", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, C_ROSE)
		var yn: String = owner_bf.pname(owner_bf.save) if owner_bf else "you"
		draw_string(f, Vector2(you.x - 40, you.y + 52), yn, HORIZONTAL_ALIGNMENT_CENTER, 80, 17, C_PLUM)
		# the crew
		for top in [true, false]:
			var arr: Array = seats_top if top else seats_bottom
			for i in arr.size():
				_portrait(arr[i], _seat_pos(top, i), top, f)

	func _ellipse(c: Vector2, r: Vector2, col: Color) -> void:
		var pts := PackedVector2Array()
		for k in 28:
			var a := TAU * k / 28.0
			pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
		draw_colored_polygon(pts, col)

	func _steam(at: Vector2, h: float, col: Color, ph := 0) -> void:
		var pts := PackedVector2Array()
		for k in 7:
			var t := k / 6.0
			pts.append(at + Vector2(sin(t * 6.0 + _t * 1.6 + ph) * 3.0, -t * h))
		draw_polyline(pts, col, 2.0, true)

	func _portrait(id: String, c: Vector2, top: bool, f: Font) -> void:
		var col: Color = owner_bf.person_color(id)
		var talk := id == speaking
		var r := 30.0 if not _paint else (24.0 if talk else 21.0)
		if _paint:   # a soft shadow on the painting, so the faces sit at the table instead of floating
			draw_circle(c + Vector2(2, 5), r + 4, Color(0, 0, 0, 0.28))
		if talk:
			draw_circle(c, r + 7, Color(C_GOLD, 0.9))
		draw_circle(c, r + 3, col)
		var tex = _tex.get(id)
		if tex:
			var pts := PackedVector2Array()
			var uvs := PackedVector2Array()
			var ts: Vector2 = tex.get_size()
			var cr: Array = B.CROP.get(id, [0, 0, int(ts.x)])
			for k in 32:
				var a := TAU * k / 32.0
				var d := Vector2(cos(a), sin(a))
				pts.append(c + d * r)
				uvs.append(Vector2((cr[0] + cr[2] * (0.5 + d.x * 0.5)) / ts.x, (cr[1] + cr[2] * (0.5 + d.y * 0.5)) / ts.y))
			draw_colored_polygon(pts, Color.WHITE, uvs, tex)
		else:
			draw_circle(c, r, col.lightened(0.4))
			draw_string(f, c + Vector2(-30, 10), str(owner_bf.person_name(id)).substr(0, 1), HORIZONTAL_ALIGNMENT_CENTER, 60, 30, col.darkened(0.4))
		if id == beside:
			draw_string(f, c + Vector2(r - 4, -r + 12), "♥", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, C_ROSE)
		var ny := c.y - r - 10 if top else c.y + r + 22
		var nm := str(owner_bf.person_name(id))
		if _paint and not talk and id != beside:
			return   # twelve faces sit close on the painting: only the one speaking (and the one beside you) carry a name
		if _paint:   # a little paper tag under the name, so it reads on the painting
			var w := f.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 14.0
			draw_rect(Rect2(c.x - w / 2.0, ny - 17, w, 22), Color("#fbf3e4", 0.92))
			draw_rect(Rect2(c.x - w / 2.0, ny + 3, w, 2), Color(col, 0.8))
		draw_string(f, Vector2(c.x - 40, ny), nm, HORIZONTAL_ALIGNMENT_CENTER, 80, 17, col.darkened(0.45) if not talk else C_ROSE.darkened(0.3))
