extends Control
## Late calls (Nero-approved, closeness in the style of a phone dating sim, but with no real-time clock): some
## nights, after an evening ends and before the next breakfast, one date rings the phone by your bunk.
## "Can't sleep. Talk to me?" A short call (7-9 lines, a choice of 3 and a choice of 2), drawn in code: the phone on
## the bedside table, their name on a paper tag tied to the cradle, and their voice as a soft line in their colour.
## Pick up: the call plays, they come back to it at the next breakfast. Let it ring: no penalty, they leave a short
## voicemail you can play later from the Ship's Log ("Voicemails" on the shelf). Words: calls_data.gd. Wiring: DECISIONS.md "v1.5 closeness".
##
## API (static):
##   Calls.due(save) -> String                  the date who calls tonight, or "" (pure; deterministic from the save)
##   Calls.make(save, id, opts) -> Control      full-rect call screen; signal finished(answered: bool). It writes the
##                                              save itself (answered or rung out); the caller only saves to disk.
##                                              opts: text_scale (float), reduced (bool: no shaking or moving line),
##                                              landscape (bool: the old bedside set; default is the upright phone,
##                                              scripts/phone/phone_call.gd, same API)
##   Calls.breakfast_line(save) -> String       what last night's caller says at this morning's breakfast ("" if none)
##   Calls.breakfast_steps(save) -> Array       the same as [[id, text]] for Breakfast's plan_d.lines; marks it used
##   Calls.make_voicemail_page(save, opts) -> Control   the log page of voicemails; signal closed; frees itself
##   Calls.log_label(save) -> String            "Voicemails (n)" / "Voicemails (n new)" for a shelf button
##   Calls.record(save, id, answered, picks)    what the screen does when a call ends (tests and other modules)
##   Calls.script_for(save, call, a1, a2)       the whole call as [[who, text]] for two choices (tests, replays)
##
## When a call comes (no clock, no randomness): only between an evening's end and the next breakfast, from the 2nd
## evening, never two nights running (GAP), never after a night together (you are not in your bunk), at most one a
## night. The caller is, in this order:
##   1. the person you were with tonight, if a milestone (first kiss, tiff made up, ten evenings) happened tonight;
##   2. otherwise the date you're closest to (closeness CLOSE_AT+) on an evening you spent with someone else.
## Either way they need their next call's hearts (HEARTS[k] for their k-th call) and no friends ending.
## Calls play in order, five per date, once each, kept across shore leaves (like the album); a call you let ring is
## done too, and its voicemail waits in the log. Answering gives +ANSWER_CLOSENESS closeness; ringing out costs nothing.
## Save key "calls": {night, last {leave, evening}, done {id: [keys]}, answered [keys], picks {key: [labels]},
##                    vm [{key, id, leave, evening}], heard [keys], bf {day, id, key, used}}.

signal finished(answered: bool)

const CD := preload("res://scripts/features/calls_data.gd")
const D := preload("res://scripts/data.gd")
const N := preload("res://scripts/needs.gd")
const Profile := preload("res://scripts/features/profile.gd")

const KEY := "calls"
const HEARTS := [2, 5, 8, 11, 14]   # hearts needed for a date's 1st..5th call
const CLOSE_AT := 60                # closeness that makes someone miss you on an evening spent elsewhere
const GAP := 2                      # evenings between two calls, at least (so never two nights running)
const FIRST_EVENING := 2            # no call after the very first evening
const ANSWER_CLOSENESS := 3         # picking up; letting it ring costs nothing

const C_NIGHT := Color("#1d1430")
const C_INK := Color("#2b1d2e")
const C_PLUM := Color("#3a2450")
const C_PAPER := Color("#f5e9d4")
const C_CARD := Color("#fffaf0")
const C_ROSE := Color("#e46b8a")
const C_GOLD := Color("#e8b45a")
const C_RULE := Color("#c9b48d")

var save: Dictionary = {}
var caller := ""
var call_d: Dictionary = {}
var text_scale := 1.0
var reduced := false
var state := "ring"   # ring, talk, ask, ask2, end, rang

var f_title: Font = preload("res://assets/fonts/Cinzel.ttf")
var f_body: Font = preload("res://assets/fonts/Nunito.ttf")
var f_hand: Font = preload("res://assets/fonts/Caveat.ttf")

var _queue: Array = []
var _stage := 0          # 0 opening, 1 after the first choice, 2 after the second
var _picks: Array = []
var _done := false
var _t := 0.0
var _talk := 0.0         # how much the line moves (their voice), 0..1
var _talk_left := 0.0
var _speaker := ""
var _list: VBoxContainer
var _scroll: ScrollContainer
var _choices: VBoxContainer
var _row: HBoxContainer
var _next_btn: Button
var _shown := 0


# --- Pure logic -------------------------------------------------------------------

static func day_key(save: Dictionary) -> String:
	return "%d:%d" % [int(save.get("leaves", 1)), int(save.get("evenings", 0))]


static func _read(save: Dictionary) -> Dictionary:
	var st = save.get(KEY)
	return st if st is Dictionary else {}


static func _state(save: Dictionary) -> Dictionary:
	var st = save.get(KEY)
	if not (st is Dictionary):
		st = {}
		save[KEY] = st
	for k in ["done", "picks", "last", "bf"]:
		if not (st.get(k) is Dictionary):
			st[k] = {}
	for k in ["answered", "vm", "heard"]:
		if not (st.get(k) is Array):
			st[k] = []
	if not st.has("night"):
		st["night"] = ""
	return st


static func calls_for(id: String) -> Array:
	return CD.CALLS.get(id, [])


static func call_by_key(key: String) -> Dictionary:
	for id in CD.CALLS:
		for c in CD.CALLS[id]:
			if c.key == key:
				return c
	return {}


static func id_of(key: String) -> String:
	return key.get_slice("_", 0)


static func done_count(save: Dictionary, id: String) -> int:
	var d = _read(save).get("done", {})
	return (d.get(id, []) as Array).size() if d is Dictionary else 0


## The call this person makes next ({} when all five are done).
static func next_call(save: Dictionary, id: String) -> Dictionary:
	var k := done_count(save, id)
	var all := calls_for(id)
	return all[k] if k < all.size() else {}


static func _hearts(save: Dictionary, id: String) -> int:
	var h = save.get("hearts", {})
	return int(h.get(id, 0)) if h is Dictionary else 0


static func _closeness(save: Dictionary, id: String) -> int:
	var nd = save.get("needs", {})
	if not (nd is Dictionary) or not (nd.get(id, {}) is Dictionary):
		return N.START
	return int(nd.get(id, {}).get("closeness", N.START))


## Could this person call at all tonight (a call left, enough hearts, not a friends ending)?
static func eligible(save: Dictionary, id: String) -> bool:
	if not D.CAST.has(id) or next_call(save, id).is_empty():
		return false
	var ended = save.get("ended", {})
	if ended is Dictionary and str(ended.get(id, "")) == "friends":
		return false
	var k := done_count(save, id)
	return _hearts(save, id) >= int(HEARTS[mini(k, HEARTS.size() - 1)])


static func _milestone_tonight(save: Dictionary, id: String) -> bool:
	if int(save.get("ms_leave", -1)) != int(save.get("leaves", 1)):
		return false
	var md = save.get("ms_done", {})
	var mine = md.get(id, {}) if md is Dictionary else {}
	if not (mine is Dictionary):
		return false
	for k in mine:
		if int(mine[k]) == int(save.get("evenings", 0)):
			return true
	return false


## Who rings tonight, or "". Pure: the same save always gives the same answer.
static func due(save: Dictionary) -> String:
	var ev := int(save.get("evenings", 0))
	if ev < FIRST_EVENING:
		return ""
	var today := day_key(save)
	var st := _read(save)
	if str(st.get("night", "")) == today or str(save.get("breakfast_day", "")) == today:
		return ""   # tonight already had its call (or its silence), or it's morning already
	var last = st.get("last", {})
	if last is Dictionary and not last.is_empty() and int(last.get("leave", -1)) == int(save.get("leaves", 1)) and ev - int(last.get("evening", -99)) < GAP:
		return ""
	var bl = save.get("breakfast_last", {})
	if not (bl is Dictionary) or str(bl.get("key", "")) != today:
		return ""   # we don't know how tonight went, so nobody rings
	if str(bl.get("kind", "")) == "night":
		return ""   # a night together: you're not in your bunk
	var was_with: String = str(bl.get("id", ""))
	if was_with != "" and D.ORDER.has(was_with) and eligible(save, was_with) and _milestone_tonight(save, was_with):   # only someone you can date in this version
		return was_with
	var best := ""
	var best_c := -1
	for k in D.ORDER.size():
		var o: String = D.ORDER[(k + ev) % D.ORDER.size()]
		if o == was_with or not eligible(save, o):
			continue
		var c := _closeness(save, o)
		if c >= CLOSE_AT and c > best_c:
			best = o
			best_c = c
	return best


## The call ended: picked up (answered, with the labels you chose) or rung out (a voicemail). Returns the call.
static func record(save: Dictionary, id: String, answered: bool, picks := []) -> Dictionary:
	var c := next_call(save, id)
	if c.is_empty():
		return {}
	var st := _state(save)
	var done: Array = st.done.get(id, [])
	done.append(c.key)
	st.done[id] = done
	st.night = day_key(save)
	st.last = {"leave": int(save.get("leaves", 1)), "evening": int(save.get("evenings", 0))}
	if answered:
		if not (st.answered as Array).has(c.key):
			st.answered.append(c.key)
		st.picks[c.key] = picks.duplicate()
		st.bf = {"day": day_key(save), "id": id, "key": c.key, "used": false}
		if ANSWER_CLOSENESS != 0 and D.EXTRA.has(id):
			N.nudge(save, id, "closeness", ANSWER_CLOSENESS)
	else:
		st.vm.append({"key": c.key, "id": id, "leave": int(save.get("leaves", 1)), "evening": int(save.get("evenings", 0))})
	return c


# --- Words ------------------------------------------------------------------------

static func _matches(save: Dictionary, e: Dictionary) -> bool:
	var v := Profile.answer(save, str(e.get("q", "")))
	if v == "":
		return false
	return (e["is"] as Array).has(v) if e.has("is") else true


## A text or a guest-card line ({q, is, t, else}), filled with the guest-card tokens. "" when nothing plays.
static func text(save: Dictionary, item) -> String:
	var t := ""
	if item is Dictionary:
		t = str(item.t) if _matches(save, item) else str(item.get("else", ""))
	else:
		t = str(item)
	return Profile.fill(save, t) if t != "" else ""


## Lines as [who, text]: who is the caller's id, "n" (narration) or "you".
static func lines(save: Dictionary, id: String, arr) -> Array:
	var out: Array = []
	var items: Array = arr if arr is Array else [arr]
	for it in items:
		if it is Array and it.size() == 2 and str(it[0]) == "n":
			out.append(["n", Profile.fill(save, str(it[1]))])
			continue
		var t := text(save, it)
		if t != "":
			out.append([id, t])
	return out


## The reply to a choice: one line, a guest-card line, or an Array of lines.
static func reply(save: Dictionary, id: String, r) -> Array:
	if r is Array and not (r.size() == 2 and str(r[0]) == "n"):
		return lines(save, id, r)
	return lines(save, id, [r])


static func label(save: Dictionary, opt: Array) -> String:
	return Profile.fill(save, str(opt[0]))


## The whole call for two choices (index into ask, index into ask2).
static func script_for(save: Dictionary, c: Dictionary, a1 := 0, a2 := 0) -> Array:
	var id := id_of(str(c.key))
	var out := lines(save, id, c.open)
	var o1: Array = c.ask[clampi(a1, 0, c.ask.size() - 1)]
	out.append(["you", label(save, o1)])
	out.append_array(reply(save, id, o1[1]))
	out.append_array(lines(save, id, c.mid))
	var o2: Array = c.ask2[clampi(a2, 0, c.ask2.size() - 1)]
	out.append(["you", label(save, o2)])
	out.append_array(reply(save, id, o2[1]))
	out.append_array(lines(save, id, c.close))
	return out


static func voicemail_text(save: Dictionary, key: String) -> String:
	return text(save, call_by_key(key).get("vm", ""))


# --- Breakfast --------------------------------------------------------------------

## Last night's caller, at this morning's breakfast. Pure. "" when you didn't pick up a call last night.
static func breakfast_line(save: Dictionary) -> String:
	var bf = _read(save).get("bf", {})
	if not (bf is Dictionary) or bf.is_empty() or bool(bf.get("used", false)) or str(bf.get("day", "")) != day_key(save):
		return ""
	return text(save, call_by_key(str(bf.get("key", ""))).get("bf", ""))


## For Breakfast: [[caller id, line]] to append to plan_d.lines (marked as said), or [].
static func breakfast_steps(save: Dictionary) -> Array:
	var t := breakfast_line(save)
	if t == "":
		return []
	var bf: Dictionary = _state(save).bf
	bf["used"] = true
	return [[str(bf.id), t]]


# --- Voicemails -------------------------------------------------------------------

## Every voicemail kept, newest first: {key, id, name, title, text, evening, leave, heard}.
static func voicemails(save: Dictionary) -> Array:
	var st := _read(save)
	var heard: Array = st.get("heard", []) if st.get("heard") is Array else []
	var out: Array = []
	for v in (st.get("vm", []) if st.get("vm") is Array else []):
		var c := call_by_key(str(v.key))
		if c.is_empty():
			continue
		out.push_front({"key": v.key, "id": v.id, "name": D.CAST[v.id].name if D.CAST.has(v.id) else str(v.id), "title": c.title,
			"text": voicemail_text(save, v.key), "evening": int(v.get("evening", 0)), "leave": int(v.get("leave", 1)), "heard": heard.has(v.key)})
	return out


static func unheard(save: Dictionary) -> int:
	var n := 0
	for v in voicemails(save):
		if not v.heard:
			n += 1
	return n


static func mark_heard(save: Dictionary, key: String) -> void:
	var h: Array = _state(save).heard
	if not h.has(key):
		h.append(key)


static func log_label(save: Dictionary) -> String:
	var u := unheard(save)
	return ("Voicemails (%d new)" % u) if u > 0 else ("Voicemails (%d)" % voicemails(save).size())


static func make_voicemail_page(save: Dictionary, opts := {}) -> Control:
	var p := VoicemailPage.new()
	p.save = save
	p.text_scale = float(opts.get("text_scale", 1.0))
	p.reduced = bool(opts.get("reduced", false))
	return p


# --- Drawing helpers (shared by the call screen and the voicemail page) -----------

static func person_color(id: String) -> Color:
	return Color(D.CAST[id].color) if D.CAST.has(id) else C_ROSE


## Their voice as a soft line: three strokes, wide and faint to thin and full, tapering at both ends.
static func draw_voice(ci: CanvasItem, r: Rect2, col: Color, amp: float, t: float) -> void:
	var pts := PackedVector2Array()
	var n := 96
	var mid := r.position.y + r.size.y * 0.5
	for k in n + 1:
		var u := float(k) / n
		var env := sin(PI * u)
		var w := sin(k * 0.35 + t * 6.0) * 0.55 + sin(k * 0.83 - t * 9.3) * 0.3 + sin(k * 0.13 + t * 2.1) * 0.35
		pts.append(Vector2(r.position.x + u * r.size.x, mid + env * (3.0 + amp * r.size.y * 0.42) * w))
	ci.draw_polyline(pts, Color(col, 0.12), 9.0, true)
	ci.draw_polyline(pts, Color(col, 0.32), 4.5, true)
	ci.draw_polyline(pts, Color(col.lightened(0.15), 0.95), 2.0, true)


# --- The call screen --------------------------------------------------------------

static func make(save: Dictionary, id: String, opts := {}) -> Control:
	# the call rings on the upright phone (Nero 9 Dec: phone mode is vertical); opts.landscape keeps the bedside set
	var path := "res://scripts/features/calls.gd" if bool(opts.get("landscape", false)) else "res://scripts/phone/phone_call.gd"
	var s: Control = load(path).new()
	s.save = save
	s.caller = id
	s.call_d = next_call(save, id)
	s.text_scale = float(opts.get("text_scale", 1.0))
	s.reduced = bool(opts.get("reduced", false))
	return s


func _fs(n: int) -> int:
	return int(round(n * text_scale))


func cname() -> String:
	return D.CAST[caller].name if D.CAST.has(caller) else caller.capitalize()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if call_d.is_empty():
		_done = true
		finished.emit.call_deferred(false)
		return
	var head := _label("Ship's Log · late, after evening %d" % int(save.get("evenings", 0)), 26, f_title, C_PAPER)
	head.add_theme_font_size_override("font_size", mini(_fs(26), 30))
	head.position = Vector2(30, 18)
	head.autowrap_mode = TextServer.AUTOWRAP_OFF
	add_child(head)
	var panel := Panel.new()
	panel.position = Vector2(660, 196)
	panel.size = Vector2(580, 500)
	var sb := StyleBoxFlat.new()
	sb.bg_color = C_PAPER
	sb.set_corner_radius_all(16)
	sb.border_color = C_RULE
	sb.set_border_width_all(2)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 8
	panel.add_theme_stylebox_override("panel", sb)
	add_child(panel)
	var col := VBoxContainer.new()
	col.position = Vector2(18, 14)
	col.size = Vector2(544, 472)
	col.add_theme_constant_override("separation", 8)
	panel.add_child(col)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.custom_minimum_size = Vector2(524, 0)
	_list.add_theme_constant_override("separation", 8)
	_scroll.add_child(_list)
	_choices = VBoxContainer.new()
	_choices.add_theme_constant_override("separation", 6)
	col.add_child(_choices)
	_row = HBoxContainer.new()
	_row.add_theme_constant_override("separation", 10)
	col.add_child(_row)
	_add_line(["n", "The phone by your bunk is ringing. The whole ship is asleep."])
	_add_line(["n", "The paper tag tied to the cradle says %s." % cname()])
	_buttons()


func _process(delta: float) -> void:
	if reduced:
		_talk = 1.0 if _talk_left > 0.0 else 0.0
		_talk_left = maxf(0.0, _talk_left - delta)
		return
	_t += delta
	if _talk_left > 0.0:
		_talk_left -= delta
		_talk = minf(1.0, _talk + delta * 5.0)
	else:
		_talk = maxf(0.0, _talk - delta * 2.0)
	queue_redraw()


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_accept") and _next_btn and is_instance_valid(_next_btn) and _next_btn.is_visible_in_tree():
		_next_btn.pressed.emit()
		get_viewport().set_input_as_handled()


func _label(t: String, size: int, font: Font, c: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", _fs(size))
	l.add_theme_color_override("font_color", c)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _button(t: String, cb: Callable, primary := false, wide := false) -> Button:
	var b := Button.new()
	b.text = t
	b.add_theme_font_override("font", f_title if primary else f_body)
	b.add_theme_font_size_override("font_size", _fs(16 if primary else 15))
	if wide:
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(544, 0)
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		var base := C_ROSE if primary else C_CARD
		sb.bg_color = base.lightened(0.12) if st in ["hover", "focus"] else (base.darkened(0.1) if st == "pressed" else base)
		sb.set_corner_radius_all(18)
		sb.border_color = C_GOLD if st != "normal" else (C_ROSE.darkened(0.25) if primary else C_RULE)
		sb.set_border_width_all(2)
		sb.content_margin_left = 14; sb.content_margin_right = 14
		sb.content_margin_top = 6; sb.content_margin_bottom = 6
		b.add_theme_stylebox_override(st, sb)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, C_PAPER if primary else C_INK)
	b.pressed.connect(cb)
	return b


func _add_line(l: Array) -> void:
	_shown += 1
	_speaker = str(l[0])
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.scroll_active = false
	rt.custom_minimum_size = Vector2(520, 0)
	rt.add_theme_font_override("normal_font", f_hand)
	rt.add_theme_font_override("bold_font", f_title)
	rt.add_theme_font_override("italics_font", f_body)
	rt.add_theme_font_size_override("normal_font_size", _fs(22))
	rt.add_theme_font_size_override("bold_font_size", _fs(15))
	rt.add_theme_font_size_override("italics_font_size", _fs(15))
	rt.add_theme_color_override("default_color", C_INK)
	var txt: String = str(l[1]).replace("[", "[lb]")
	match _speaker:
		"n":
			rt.text = "[i][color=#5a4a5e]%s[/color][/i]" % txt
		"you":
			rt.text = "[b][color=#%s]YOU[/color][/b]   [color=#%s]%s[/color]" % [C_PLUM.to_html(false), C_PLUM.to_html(false), txt]
		_:
			rt.text = "[b][color=#%s]%s[/color][/b]   %s" % [person_color(_speaker).darkened(0.3).to_html(false), cname().to_upper(), txt]
			_talk_left = clampf(txt.length() * 0.045, 1.2, 6.0)
	_list.add_child(rt)
	if _scroll.is_inside_tree():
		_scroll_down.call_deferred()
	queue_redraw()


func _scroll_down() -> void:
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if is_instance_valid(_scroll):
		_scroll.scroll_vertical = int(_scroll.get_v_scroll_bar().max_value)


func _buttons() -> void:
	for c in _choices.get_children():
		c.queue_free()
	for c in _row.get_children():
		c.queue_free()
	_next_btn = null
	match state:
		"ring":
			_next_btn = _button("Pick up", pick_up, true)
			_row.add_child(_next_btn)
			_row.add_child(_button("Let it ring", let_ring))
		"rang", "end":
			_next_btn = _button("Back to sleep", _close, true)
			_row.add_child(_next_btn)
		"ask", "ask2":
			var opts: Array = call_d.ask if state == "ask" else call_d.ask2
			for i in opts.size():
				_choices.add_child(_button(label(save, opts[i]), choose.bind(i), false, true))
			_row.add_child(_button("Say goodnight", goodnight))
		_:
			_next_btn = _button("Listen" if not _queue.is_empty() and str(_queue[0][0]) == caller else "Go on", next_line, true)
			_row.add_child(_next_btn)
			_row.add_child(_button("Say goodnight", goodnight))
	if _next_btn and is_inside_tree():
		_next_btn.grab_focus.call_deferred()


## Public so tests can drive the screen.
func pick_up() -> void:
	if state != "ring":
		return
	state = "talk"
	_add_line(["n", "You pick up. Somewhere down the corridor, a lamp clicks on."])
	_queue = lines(save, caller, call_d.open)
	_stage = 0
	next_line()


func let_ring() -> void:
	if state != "ring":
		return
	record(save, caller, false)
	state = "rang"
	_add_line(["n", "You let it ring. Four rings, five. Then quiet."])
	_add_line(["n", "A small red light on the phone starts to blink: one message from %s. It keeps. Play it any time from the Ship's Log, under Voicemails." % cname()])
	_buttons()


func next_line() -> void:
	if state in ["ring", "rang", "end", "ask", "ask2"]:
		return
	if not _queue.is_empty():
		_add_line(_queue.pop_front())
		_buttons()
		return
	match _stage:
		0:
			state = "ask"
		1:
			state = "ask2"
		_:
			_hang_up()
			return
	_buttons()


func choose(i: int) -> void:
	if state != "ask" and state != "ask2":
		return
	var opts: Array = call_d.ask if state == "ask" else call_d.ask2
	var o: Array = opts[clampi(i, 0, opts.size() - 1)]
	_picks.append(str(o[0]))
	_add_line(["you", label(save, o)])
	_queue = reply(save, caller, o[1])
	if state == "ask":
		_queue.append_array(lines(save, caller, call_d.mid))
		_stage = 1
	else:
		_queue.append_array(lines(save, caller, call_d.close))
		_stage = 2
	state = "talk"
	next_line()


## Hang up now (always allowed): it still counts as a call you picked up.
func goodnight() -> void:
	if state in ["ring", "rang", "end"]:
		return
	_queue.clear()
	_add_line(["you", "Goodnight, %s. Sleep well." % cname()])
	_hang_up()


func _hang_up() -> void:
	state = "end"
	_talk_left = 0.0
	record(save, caller, true, _picks)
	_add_line(["n", "Click. The handset goes back on its cradle, warm from your hand."])
	_buttons()


func _close() -> void:
	if _done:
		return
	_done = true
	finished.emit(state == "end")


func lines_shown() -> int:
	return _shown


func _draw() -> void:
	# night: deep plum, a little lighter towards the floor
	for i in 24:
		draw_rect(Rect2(0, i * 30.0, 1280, 31), C_NIGHT.lerp(Color("#33204a"), i / 23.0))
	var col := person_color(caller)
	var ringing := state == "ring"
	var burst := ringing and fmod(_t, 2.0) < 1.1
	# the porthole: brass ring, two moons, the sea with a line of moonlight
	var pc := Vector2(170, 196)
	draw_circle(pc, 100, Color("#b48a46"))
	draw_circle(pc, 88, Color("#0f1830"))
	draw_circle(pc + Vector2(-26, -30), 16, Color("#fff4dc"))
	draw_circle(pc + Vector2(22, -46), 9, Color("#e6e0f0"))
	draw_rect(Rect2(pc.x - 80, pc.y + 18, 160, 3), Color("#2c5670", 0.9))
	for k in 5:
		var y := pc.y + 26 + k * 10.0
		var w := 60.0 - k * 9.0
		draw_line(Vector2(pc.x - 26 - w * 0.5 + sin(_t + k) * 3.0, y), Vector2(pc.x - 26 + w * 0.5 + sin(_t + k) * 3.0, y), Color("#fff4dc", 0.35 - k * 0.05), 2.0)
	draw_arc(pc, 88, 0, TAU, 48, Color("#7a5a2a"), 4.0)
	for k in 8:
		draw_circle(pc + Vector2.from_angle(k * TAU / 8.0) * 94, 3.5, Color("#7a5a2a"))
	# the bunk: blanket with a stitched patchwork, a pillow
	draw_rect(Rect2(0, 520, 250, 200), Color("#4a2f62"))
	for k in 4:
		draw_line(Vector2(k * 64.0, 520), Vector2(k * 64.0, 720), Color("#5d3d78"), 2.0)
	draw_line(Vector2(0, 600), Vector2(250, 600), Color("#5d3d78"), 2.0)
	draw_rect(Rect2(0, 512, 260, 12), Color("#6b4a3a"))
	_round(Rect2(26, 462, 180, 64), Color("#efe2c8"), 30)
	# the bedside things sit a little left of the transcript
	var gx := Vector2(-70, 0)
	draw_set_transform(gx, 0.0, Vector2.ONE)
	# the lamp's glow on the wall
	var lamp := Vector2(590, 360)
	for k in 6:
		draw_circle(lamp, 150 - k * 22.0, Color(C_GOLD, 0.035 + k * 0.012))
	# bedside table and lamp
	_round(Rect2(330, 470, 320, 26), Color("#7a4f35"), 6)
	draw_rect(Rect2(350, 496, 280, 224), Color("#6a432c"))
	_round(Rect2(372, 560, 236, 70), Color("#7a4f35"), 6)
	draw_circle(Vector2(490, 595), 6, C_GOLD)
	draw_rect(Rect2(582, 380, 16, 92), Color("#b48a46"))
	draw_colored_polygon(PackedVector2Array([Vector2(548, 384), Vector2(632, 384), Vector2(616, 330), Vector2(564, 330)]), Color("#f3d9a4"))
	_round(Rect2(566, 464, 48, 10), Color("#b48a46"), 4)
	# the phone: base, dial, cradle, the handset (lifted while you talk) and its curly cord
	var shake := Vector2(sin(_t * 60.0) * 2.5, 0) if burst and not reduced else Vector2.ZERO
	var base := Rect2(380, 404, 170, 70)
	_round(base, Color("#e8d9bd"), 18)
	_round(Rect2(base.position + Vector2(0, 52), Vector2(170, 18)), Color("#cdbb98"), 10)
	draw_circle(Vector2(465, 438), 25, Color("#cdbb98"))
	for k in 10:
		draw_circle(Vector2(465, 438) + Vector2.from_angle(k * TAU / 12.0 - 2.1) * 17, 3.6, Color("#e8d9bd"))
	draw_circle(Vector2(465, 438), 6, Color("#a88f64"))
	var lit := state == "rang" and fmod(_t, 1.2) < 0.7
	draw_circle(Vector2(532, 460), 5, Color("#e0503a") if lit or (state == "rang" and reduced) else Color("#7a6a50"))
	draw_rect(Rect2(392, 392, 14, 16), Color("#cdbb98"))
	draw_rect(Rect2(524, 392, 14, 16), Color("#cdbb98"))
	var lifted := state in ["talk", "ask", "ask2"]
	if lifted:
		_cord(Vector2(382, 452), Vector2(660, 236), Vector2(540, 330))
	else:
		var hs := shake + (Vector2(0, -3) if burst and not reduced and fmod(_t, 0.1) < 0.05 else Vector2.ZERO)
		_cord(Vector2(382, 452), Vector2(388, 392) + hs, Vector2(340, 440))
		_handset(Vector2(398, 384) + hs, Vector2(532, 384) + hs)
	# the paper tag on its string, tied to the right horn and hanging over the edge of the table; it sways while
	# the phone rings
	var tie := Vector2(531, 404)
	var ang := deg_to_rad(-5.0 + (sin(_t * 7.0) * 3.0 if burst and not reduced else 0.0))
	var tag_at := Vector2(470, 524)
	draw_polyline(PackedVector2Array([tie, Vector2(548, 470), tag_at + Vector2(12, 0).rotated(ang)]), Color("#8a7a5a"), 1.5, true)
	draw_set_transform(tag_at + gx, ang, Vector2.ONE)
	draw_colored_polygon(PackedVector2Array([Vector2(0, -16), Vector2(16, -26), Vector2(128, -26), Vector2(128, 26), Vector2(16, 26), Vector2(0, 16)]), C_CARD)
	draw_polyline(PackedVector2Array([Vector2(0, -16), Vector2(16, -26), Vector2(128, -26), Vector2(128, 26), Vector2(16, 26), Vector2(0, 16), Vector2(0, -16)]), C_RULE, 1.5, true)
	draw_circle(Vector2(12, 0), 4, Color("#8a7a5a"))
	draw_string(f_hand, Vector2(22, 10), cname(), HORIZONTAL_ALIGNMENT_CENTER, 104, 28, col.darkened(0.35))
	draw_set_transform(gx, 0.0, Vector2.ONE)
	# ring marks round the handset
	if burst:
		for k in 3:
			var a := Color(C_PAPER, 0.5 - k * 0.14)
			draw_arc(Vector2(465, 384), 92 + k * 16, deg_to_rad(200), deg_to_rad(240), 10, a, 3.0, true)
			draw_arc(Vector2(465, 384), 92 + k * 16, deg_to_rad(300), deg_to_rad(340), 10, a, 3.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# their voice: a soft line in their colour above the transcript
	var band := Rect2(660, 84, 580, 100)
	_round(band, Color(1, 1, 1, 0.05), 18)
	draw_string(f_hand, band.position + Vector2(18, 26), ("%s · ringing" % cname()) if ringing else (("%s · on the line" % cname()) if lifted else ("%s · message waiting" % cname() if state == "rang" else "%s · goodnight" % cname())), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, col.lightened(0.35))
	if lifted:
		var amp := _talk if _speaker == caller else 0.08
		draw_voice(self, Rect2(band.position + Vector2(20, 34), Vector2(band.size.x - 40, band.size.y - 40)), col, amp, 0.0 if reduced else _t)
	else:
		draw_line(band.position + Vector2(20, 64), band.position + Vector2(band.size.x - 20, 64), Color(col, 0.35), 2.0, true)


func _round(r: Rect2, c: Color, radius: int) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = c
	sb.set_corner_radius_all(radius)
	draw_style_box(sb, r)


func _handset(a: Vector2, b: Vector2) -> void:
	draw_line(a + Vector2(10, 0), b - Vector2(10, 0), Color("#e8d9bd"), 18.0, true)
	draw_line(a + Vector2(10, -6), b - Vector2(10, 6), Color("#f3e8d2"), 4.0, true)
	for p in [a, b]:
		draw_circle(p + Vector2(0, 6), 17, Color("#e8d9bd"))
		draw_circle(p + Vector2(0, 10), 10, Color("#cdbb98"))


## A curly cord along a curve from a to b (bent towards c).
func _cord(a: Vector2, b: Vector2, c: Vector2) -> void:
	var pts := PackedVector2Array()
	var n := 120
	for k in n + 1:
		var u := float(k) / n
		var p := a.lerp(c, u).lerp(c.lerp(b, u), u)
		var d := (c.lerp(b, u) - a.lerp(c, u)).normalized()
		var side := Vector2(-d.y, d.x)
		pts.append(p + side * sin(u * TAU * 14.0) * 5.0 + d * cos(u * TAU * 14.0) * 2.0)
	draw_polyline(pts, Color("#cdbb98"), 2.5, true)


# --- The voicemail page -----------------------------------------------------------

## Ship's Log page: the messages left when you let the phone ring, newest first. Click one to play it.
class VoicemailPage extends Control:
	signal closed

	const SHEET := Rect2(80, 40, 1120, 640)
	const MACHINE := Rect2(660, 112, 480, 150)

	var save: Dictionary = {}
	var text_scale := 1.0
	var reduced := false
	var f_title: Font = preload("res://assets/fonts/Cinzel.ttf")
	var f_body: Font = preload("res://assets/fonts/Nunito.ttf")
	var f_hand: Font = preload("res://assets/fonts/Caveat.ttf")
	var _C
	var _list: VBoxContainer
	var _msg: Label
	var _from: Label
	var _sel := {}
	var _t := 0.0
	var _play_left := 0.0

	func _ready() -> void:
		_C = load("res://scripts/features/calls.gd")
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_STOP
		var head := _label("Ship's Log · voicemails", 26, f_title, Color("#3a2450"))
		head.position = SHEET.position + Vector2(40, 24)
		head.autowrap_mode = TextServer.AUTOWRAP_OFF
		add_child(head)
		var scr := ScrollContainer.new()
		scr.position = SHEET.position + Vector2(40, 80)
		scr.size = Vector2(500, 470)
		scr.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		add_child(scr)
		_list = VBoxContainer.new()
		_list.custom_minimum_size = Vector2(480, 0)
		_list.add_theme_constant_override("separation", 6)
		scr.add_child(_list)
		_from = _label("", 17, f_body, Color("#3a2450"))
		_from.position = Vector2(MACHINE.position.x, 390)
		_from.size = Vector2(MACHINE.size.x, 30)
		add_child(_from)
		_msg = _label("", 24, f_hand, Color("#2b1d2e"))
		_msg.position = Vector2(MACHINE.position.x, 424)
		_msg.size = Vector2(MACHINE.size.x, 200)
		add_child(_msg)
		var close := _button("Close", _close)
		close.position = SHEET.position + Vector2(40, SHEET.size.y - 56)
		add_child(close)
		_fill_list()
		var all: Array = _C.voicemails(save)
		if all.is_empty():
			_msg.text = "No messages. When someone calls late and you let it ring, they leave one here, and it keeps."
		else:
			_msg.text = "Pick a message on the left to play it."

	func _fs(n: int) -> int:
		return int(round(n * text_scale))

	func _label(t: String, size: int, font: Font, c: Color) -> Label:
		var l := Label.new()
		l.text = t
		l.add_theme_font_override("font", font)
		l.add_theme_font_size_override("font_size", _fs(size))
		l.add_theme_color_override("font_color", c)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		return l

	func _button(t: String, cb: Callable) -> Button:
		var b := Button.new()
		b.text = t
		b.add_theme_font_override("font", f_body)
		b.add_theme_font_size_override("font_size", _fs(15))
		for st in ["normal", "hover", "pressed", "focus"]:
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color("#fffaf0") if st == "normal" else Color("#fbe9ee")
			sb.set_corner_radius_all(14)
			sb.border_color = Color("#c9b48d") if st == "normal" else Color("#e8b45a")
			sb.set_border_width_all(2)
			sb.content_margin_left = 12; sb.content_margin_right = 12
			sb.content_margin_top = 5; sb.content_margin_bottom = 5
			b.add_theme_stylebox_override(st, sb)
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			b.add_theme_color_override(k, Color("#2b1d2e"))
		b.pressed.connect(cb)
		return b

	func _fill_list() -> void:
		for c in _list.get_children():
			c.queue_free()
		for v in _C.voicemails(save):
			var b := _button("%s%s · %s · after evening %d" % ["" if v.heard else "new  ·  ", v.name, v.title, int(v.evening)], play.bind(str(v.key)))
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.custom_minimum_size = Vector2(480, 0)
			b.name = str(v.key)
			_list.add_child(b)

	## Play one message (public for tests): the reels turn, the line moves, the words show, it's marked heard.
	func play(key: String) -> void:
		for v in _C.voicemails(save):
			if v.key == key:
				_sel = v
		if _sel.is_empty():
			return
		_C.mark_heard(save, key)
		_from.text = "From %s, after evening %d%s:" % [_sel.name, int(_sel.evening), "" if int(_sel.leave) == int(save.get("leaves", 1)) else " of an earlier shore leave"]
		_msg.text = str(_sel.text)
		_play_left = clampf(str(_sel.text).length() * 0.05, 2.0, 8.0)
		_fill_list()
		queue_redraw()

	func _close() -> void:
		closed.emit()
		queue_free()

	func _unhandled_input(e: InputEvent) -> void:
		if e.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			_close()

	func _process(delta: float) -> void:
		if reduced:
			_play_left = maxf(0.0, _play_left - delta)
			return
		_t += delta
		_play_left = maxf(0.0, _play_left - delta)
		queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(0, 0, 1280, 720), Color(0.07, 0.04, 0.12, 0.82))
		draw_rect(Rect2(SHEET.position + Vector2(6, 8), SHEET.size), Color(0, 0, 0, 0.3))
		draw_rect(SHEET, Color("#f3e6cc"))
		draw_rect(SHEET, Color("#c9b48d"), false, 2.0)
		draw_line(Vector2(620, SHEET.position.y + 24), Vector2(620, SHEET.end.y - 24), Color("#e2cfa9"), 2.0)
		# the answering machine: a tape window with two reels, the message light
		var m := MACHINE
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("#e8d9bd")
		sb.set_corner_radius_all(22)
		sb.border_color = Color("#a88f64")
		sb.set_border_width_all(2)
		draw_style_box(sb, m)
		var win := Rect2(m.position + Vector2(40, 30), Vector2(260, 90))
		draw_rect(win, Color("#3a2c40"))
		var spin: float = _t * 3.0 if _play_left > 0.0 else 0.0
		for c in [win.position + Vector2(70, 45), win.position + Vector2(190, 45)]:
			draw_circle(c, 32, Color("#f5e9d4"))
			draw_circle(c, 10, Color("#a88f64"))
			for k in 3:
				draw_line(c, c + Vector2.from_angle(spin + k * TAU / 3.0) * 26, Color("#a88f64"), 4.0, true)
		draw_line(win.position + Vector2(70, 77), win.position + Vector2(190, 77), Color("#6a4f35"), 3.0)
		var waiting: bool = _C.unheard(save) > 0
		var on := waiting and (reduced or fmod(_t, 1.2) < 0.7)
		draw_circle(m.position + Vector2(370, 56), 10, Color("#e0503a") if on else Color("#8a7a5a"))
		draw_string(f_body, m.position + Vector2(330, 96), "NEW" if waiting else "MESSAGES", HORIZONTAL_ALIGNMENT_CENTER, 80, 12, Color("#6a4f35"))
		draw_string(f_title, m.position + Vector2(40, 142), "THE CONTRARY · CABIN LINE", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#6a4f35"))
		# the voice of the message playing
		var band := Rect2(m.position.x, 290, m.size.x, 84)
		var col: Color = _C.person_color(str(_sel.get("id", ""))) if not _sel.is_empty() else Color("#c9b48d")
		if _play_left > 0.0:
			_C.draw_voice(self, band, col.darkened(0.15), 1.0, 0.0 if reduced else _t)
		else:
			draw_line(Vector2(band.position.x, band.position.y + 42), Vector2(band.end.x, band.position.y + 42), Color(col, 0.5), 2.0, true)
