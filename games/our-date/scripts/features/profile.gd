extends Control
## Your guest card: a questionnaire at the start of a new game (after the name, before the first evening), drawn in
## code as the Halcyon Springs guest card pinned inside your Ship's Log. Seven short pages, 40 questions, every page
## can be left for later, and the whole card opens again from the shelf ("Guest card").
## Then the dates and the crew bring your answers up, each in their own voice (scripts/features/profile_data.gd).
##
## API (static; wiring in main.gd: DECISIONS.md, "v1.4 guest card and resort"):
##   Profile.due(save) -> bool                     the card hasn't been through once yet (new game)
##   Profile.make(save, opts) -> Control           full-rect screen, signal finished(). opts: text_scale, reduced,
##                                                 edit (bool: opened from the log), page (int), nudge (bool)
##   Profile.nudge_due(save) -> bool               once, from evening 3: pages were left "for later"
##   Profile.answer(save, key) -> String           the stored answer: an option id ("light") or the typed text
##   Profile.echo(save, key) -> String             readable form, after "you": "packed one bag, rolled, not folded"
##   Profile.p(save, form) -> String               pronouns: p(save, "they"/"them"/"their"/"theirs"/"themself"/"they're"),
##                                                 also "are", "were", "have", "s" for verbs; "They" gives "She"
##   Profile.fill(save, text) -> String            {name} {fav_food} {nickname} {place_missed} and {they} {Their}... tokens
##   Profile.lines(save, id, context) -> Array     at most one personal line, each once per shore leave.
##                                                 context: "date:N", "night:N", "gift", "ending" -> [["s", mood, text]]
##                                                          "breakfast" (id = crew id or "") -> [[who, text]]
##   Profile.set_answer(save, key, value)          for tests and other modules; validates option ids, cleans text
## Save key: "profile" = {a: {key: value}, pages: {page_id: "done"|"later"}, started, nudged, used: {leave, keys}}.
## No clock, no randomness: which line plays is picked from the evening count.

signal finished

## Q4 (13 Dec): a new game opens only PD.START (six questions), not the seven pages. Preview of the recommended
## option while Nero's card waits; false brings back the full card at the start.
static var q4_short := true

const PD := preload("res://scripts/features/profile_data.gd")
const PlaceData := preload("res://scripts/place/data.gd")
const LogBook := preload("res://scripts/log_book.gd")

const KEY := "profile"
const CONTEXTS := ["date", "night", "gift", "ending", "breakfast"]
const CREW := ["nero", "laura", "zephir", "lucene"]
const BREAKFAST_EVERY := 2      # a profile line at every other breakfast, so the table isn't all about you
const NUDGE_FROM := 3           # evenings before the desk asks once about the pages left for later

const C_INK := Color("#2b1d2e")
const C_PLUM := Color("#3a2450")
const C_PAPER := Color("#f5e9d4")
const C_CARD := Color("#fffaf0")
const C_ROSE := Color("#e46b8a")
const C_GOLD := Color("#e8b45a")
const C_SEA := Color("#4f93a8")
const C_RULE := Color("#c9b48d")

var save: Dictionary = {}
var page := 0
var editing := false
var nudge := false
var text_scale := 1.0
var reduced := false

var f_title: Font = preload("res://assets/fonts/Cinzel.ttf")
var f_body: Font = preload("res://assets/fonts/Nunito.ttf")
var f_hand: Font = preload("res://assets/fonts/Caveat.ttf")

var _card: Control
var _index: GridContainer
var _right: VBoxContainer
var _list: VBoxContainer
var _btns: HBoxContainer
var _progress: Label
var _done := false
var _short := false      # Q4: only the checking-in page (a new game, not from the log, not the nudge)


# --- Questions -------------------------------------------------------------------

## Every question key, page by page.
static func keys() -> Array:
	var out: Array = []
	for pg in PD.PAGES:
		out.append_array(pg.qs)
	return out


## {q, kind ("choice"|"text"), a: [[id, text, echo]], hint, max, fallback, private}. Borrowed ones come from the crew evenings.
static func question(key: String) -> Dictionary:
	var q: Dictionary = {}
	if PD.QUESTIONS.has(key):
		q = (PD.QUESTIONS[key] as Dictionary).duplicate()
	elif PD.FROM_PLACE.has(key) and PlaceData.QUESTIONS.has(key):
		q = {"q": PD.FROM_PLACE[key], "a": PlaceData.QUESTIONS[key].a}
	if q.is_empty():
		return q
	if not q.has("kind"):
		q["kind"] = "choice"
	return q


static func option(key: String, id: String) -> Array:
	var q := question(key)
	for o in q.get("a", []):
		if o[0] == id:
			return o
	return []


static func page_of(key: String) -> int:
	for i in PD.PAGES.size():
		if (PD.PAGES[i].qs as Array).has(key):
			return i
	return -1


# --- The save --------------------------------------------------------------------

static func _state(save: Dictionary) -> Dictionary:
	var st = save.get(KEY)
	if not (st is Dictionary):
		st = {}
		save[KEY] = st
	for k in ["a", "pages", "used"]:
		if not (st.get(k) is Dictionary):
			st[k] = {}
	if not st.has("started"):
		st["started"] = false
	return st


static func _answers(save: Dictionary) -> Dictionary:
	var st = save.get(KEY)
	if st is Dictionary and st.get("a") is Dictionary:
		return st.a
	return {}


static func answer(save: Dictionary, key: String) -> String:
	return str(_answers(save).get(key, ""))


static func echo(save: Dictionary, key: String) -> String:
	var v := answer(save, key)
	if v == "" or question(key).get("kind", "") == "text":
		return v
	var o := option(key, v)
	return str(o[2]) if o.size() > 2 else ""


## Cleaned typed text: one line, no markup or token braces, at most the question's length.
static func clean(key: String, text: String) -> String:
	var t := text.replace("\n", " ").replace("\t", " ").strip_edges()
	for ch in ["[", "]", "{", "}"]:
		t = t.replace(ch, "")
	while t.contains("  "):
		t = t.replace("  ", " ")
	return t.substr(0, int(question(key).get("max", 28)))


## Store an answer. "" clears it. A choice must be one of its option ids; returns false if it isn't.
static func set_answer(save: Dictionary, key: String, value: String) -> bool:
	var q := question(key)
	if q.is_empty():
		return false
	var a: Dictionary = _state(save).a
	var v := value
	if q.kind == "text":
		v = clean(key, value)
	elif v != "" and option(key, v).is_empty():
		return false
	if v == "":
		a.erase(key)
	else:
		a[key] = v
	return true


static func answered(save: Dictionary) -> int:
	var n := 0
	for k in keys():
		if answer(save, k) != "":
			n += 1
	return n


static func page_answered(save: Dictionary, i: int) -> int:
	var n := 0
	for k in PD.PAGES[i].qs:
		if answer(save, k) != "":
			n += 1
	return n


static func page_state(save: Dictionary, i: int) -> String:
	var st = save.get(KEY)
	if st is Dictionary and st.get("pages") is Dictionary:
		return str(st.pages.get(PD.PAGES[i].id, ""))
	return ""


static func set_page_state(save: Dictionary, i: int, st: String) -> void:
	_state(save).pages[PD.PAGES[i].id] = st


static func later_pages(save: Dictionary) -> Array:
	var out: Array = []
	for i in PD.PAGES.size():
		if page_state(save, i) == "later" and page_answered(save, i) < (PD.PAGES[i].qs as Array).size():
			out.append(i)
	return out


## True until the card has been through once (a new game, or an old save that never saw it).
static func due(save: Dictionary) -> bool:
	var st = save.get(KEY)
	return not (st is Dictionary and bool(st.get("started", false)))


## True once, from evening NUDGE_FROM, if pages were left for later.
static func nudge_due(save: Dictionary) -> bool:
	var st = save.get(KEY)
	if not (st is Dictionary) or not bool(st.get("started", false)) or bool(st.get("nudged", false)):
		return false
	return int(save.get("evenings", 0)) >= NUDGE_FROM and not later_pages(save).is_empty()


# --- Words -----------------------------------------------------------------------

static func pname(save: Dictionary) -> String:
	var n: String = str(save.get("name", ""))
	return n if n != "" else "Stargazer"


## Pronoun or verb form for how the player asked to be referred to (they/them by default).
## form: they, them, their, theirs, themself, they're, they've, are, were, have, s. A capital first letter is kept.
static func p(save: Dictionary, form: String) -> String:
	var set_id := answer(save, "pronouns")
	if not PD.PRONOUNS.has(set_id):
		set_id = "they"
	var table: Dictionary = PD.PRONOUNS[set_id]
	var k := form.to_lower()
	if not table.has(k):
		return form
	var w: String = table[k]
	if form.length() > 0 and form[0] != form[0].to_lower() and w != "":
		w = w[0].to_upper() + w.substr(1)
	return w


## Fill the profile tokens. Blank answers use the question's fallback ({nickname} falls back to your name).
static func fill(save: Dictionary, text: String) -> String:
	var t := text
	for k in ["fav_food", "nickname", "place_missed"]:
		var v := answer(save, k)
		if v == "":
			v = str(question(k).get("fallback", ""))
		if v == "" and k == "nickname":
			v = pname(save)
		t = t.replace("{%s}" % k, v)
	t = t.replace("{name}", pname(save))
	for form in PD.PRONOUNS.they.keys():
		t = t.replace("{%s}" % form, p(save, form))
		t = t.replace("{%s}" % (form[0].to_upper() + form.substr(1)), p(save, form[0].to_upper() + form.substr(1)))
	# a line that opens on a typed answer still opens on a capital
	if t.length() > 0 and t[0] != t[0].to_upper():
		t = t[0].to_upper() + t.substr(1)
	return t


static func _matches(save: Dictionary, e: Dictionary) -> bool:
	var v := answer(save, e.q)
	if v == "":
		return false
	return (e["is"] as Array).has(v) if e.has("is") else true


static func _used(save: Dictionary) -> Array:
	var st = save.get(KEY)
	if not (st is Dictionary) or not (st.get("used") is Dictionary):
		return []
	if int(st.used.get("leave", -1)) != int(save.get("leaves", 1)):
		return []   # a new shore leave: every line may play again
	return st.used.get("keys", [])


static func _mark_used(save: Dictionary, who: String, key: String) -> void:
	var u: Dictionary = _state(save).used
	var leave := int(save.get("leaves", 1))
	if int(u.get("leave", -1)) != leave:
		u["leave"] = leave
		u["keys"] = []
	(u["keys"] as Array).append(who + ":" + key)


## The lines that could play now, in data order. Pure.
static func ready_lines(save: Dictionary, id: String, context: String) -> Array:
	var parts := context.split(":")
	var at: String = parts[0]
	var n := int(parts[1]) if parts.size() > 1 else 0
	var out: Array = []
	if not CONTEXTS.has(at) or _answers(save).is_empty():
		return out
	var used := _used(save)
	if at == "breakfast":
		if int(save.get("evenings", 0)) % BREAKFAST_EVERY != 0:
			return out
		for e in PD.BREAKFAST:
			if (id == "" or e.who == id) and not used.has(e.who + ":" + e.key) and _matches(save, e):
				out.append(e)
		return out
	for e in PD.LINES.get(id, []):
		if e.at != at or used.has(id + ":" + e.key) or n < int(e.get("min", 0)):
			continue
		if _matches(save, e):
			out.append(e)
	return out


## At most one personal line for this person and moment, marked as played for this shore leave. [] when none fits.
static func lines(save: Dictionary, id: String, context: String) -> Array:
	var ready := ready_lines(save, id, context)
	if ready.is_empty():
		return []
	var e: Dictionary = ready[int(save.get("evenings", 0)) % ready.size()]
	var who: String = e.who if context.begins_with("breakfast") else id
	_mark_used(save, who, e.key)
	if context.begins_with("breakfast"):
		return [[who, fill(save, e.t)]]
	return [["s", str(e.get("mood", "neutral")), fill(save, e.t), {"remembered": true}]]   # Q4: the pen mark


# --- The screen ------------------------------------------------------------------

static func make(save: Dictionary, opts := {}) -> Control:
	var s: Control = load("res://scripts/features/profile.gd").new()
	s.save = save
	s.text_scale = float(opts.get("text_scale", 1.0))
	s.reduced = bool(opts.get("reduced", false))
	s.editing = bool(opts.get("edit", false))
	s.nudge = bool(opts.get("nudge", false))
	s._short = q4_short and not s.editing and not s.nudge
	var start := int(opts.get("page", -1))
	if start < 0 and s.nudge:
		var lp: Array = later_pages(save)
		start = lp[0] if not lp.is_empty() else 0
	s.page = clampi(start, 0, PD.PAGES.size() - 1)
	return s


func _fs(n: int) -> int:
	return int(round(n * text_scale))


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_state(save)
	_short = q4_short and not editing and not nudge
	var book := LogBook.new()
	book.font_hand = f_hand
	book.page_no = 1
	book.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	book.resized.connect(book.queue_redraw)
	add_child(book)
	_card = CardArt.new()
	_card.owner_card = self
	_card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_card)
	var head := _label("Ship's Log · your guest card" if editing else "Ship's Log · checking in at Halcyon Springs", 26, f_title, C_PAPER)
	head.add_theme_font_size_override("font_size", mini(_fs(26), 30))   # the heading stays above the book at any text size
	head.position = Vector2(30, 18)
	head.autowrap_mode = TextServer.AUTOWRAP_OFF
	add_child(head)
	_index = GridContainer.new()
	_index.columns = 2
	_index.position = Vector2(56, 404)
	_index.add_theme_constant_override("h_separation", 10)
	_index.add_theme_constant_override("v_separation", 6)
	add_child(_index)
	_right = VBoxContainer.new()
	_right.position = Vector2(676, 76)
	_right.size = Vector2(560, 520)
	_right.add_theme_constant_override("separation", 2)
	add_child(_right)
	_btns = HBoxContainer.new()
	_btns.position = Vector2(680, 604)
	_btns.add_theme_constant_override("separation", 10)
	add_child(_btns)
	var bottom := HBoxContainer.new()
	bottom.position = Vector2(30, 680)
	bottom.add_theme_constant_override("separation", 16)
	add_child(bottom)
	if editing:
		bottom.add_child(_button("Close the card", _finish))
	elif _short:
		bottom.add_child(_button("Skip for now", _finish.bind(false)))
	else:
		bottom.add_child(_button("Fill in the rest later", _all_later))
	_progress = _label("", 16, f_hand, C_PAPER)
	_progress.autowrap_mode = TextServer.AUTOWRAP_OFF
	bottom.add_child(_progress)
	_show_page(page)


## Sea and sky round the book, like breakfast on the terrace.
func _draw() -> void:
	for i in 24:
		draw_rect(Rect2(0, i * 30.0, 1280, 31), Color("#2c5670").lerp(C_SEA, i / 23.0))


func _label(t: String, size: int, font: Font, col: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", _fs(size))
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _box(bg: Color, border: Color, radius := 18, pad := 14, padv := 6) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.content_margin_left = pad; sb.content_margin_right = pad
	sb.content_margin_top = padv; sb.content_margin_bottom = padv
	return sb


func _button(t: String, cb: Callable, primary := false) -> Button:
	var b := Button.new()
	b.text = t
	b.add_theme_font_override("font", f_title if primary else f_body)
	b.add_theme_font_size_override("font_size", _fs(16 if primary else 15))
	var base := C_ROSE if primary else C_PAPER
	b.add_theme_stylebox_override("normal", _box(base, C_ROSE.darkened(0.25) if primary else C_ROSE, 20))
	b.add_theme_stylebox_override("hover", _box(base.lightened(0.12), C_GOLD, 20))
	b.add_theme_stylebox_override("focus", _box(base.lightened(0.12), C_GOLD, 20))
	b.add_theme_stylebox_override("pressed", _box(base.darkened(0.12), C_GOLD, 20))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, C_PAPER if primary else C_INK)
	b.pressed.connect(cb)
	return b


## An answer chip: paper when free, rose when it's yours.
func _style_chip(b: Button, on: bool) -> void:
	var bg := C_ROSE if on else C_CARD
	b.add_theme_stylebox_override("normal", _box(bg, C_ROSE.darkened(0.2) if on else C_RULE, 14, 10, 4))
	b.add_theme_stylebox_override("hover", _box(bg.lightened(0.1) if on else Color("#fbe9ee"), C_GOLD, 14, 10, 4))
	b.add_theme_stylebox_override("focus", _box(bg.lightened(0.1) if on else Color("#fbe9ee"), C_GOLD, 14, 10, 4))
	b.add_theme_stylebox_override("pressed", _box(bg.darkened(0.1), C_GOLD, 14, 10, 4))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, C_PAPER if on else C_INK)


func _show_page(i: int) -> void:
	page = clampi(i, 0, PD.PAGES.size() - 1)
	for c in _right.get_children():
		c.queue_free()
	var pg: Dictionary = PD.START if _short else PD.PAGES[page]
	var title := _label(pg.title if _short else "%d · %s" % [page + 1, pg.title], 22, f_title, C_PLUM)
	title.custom_minimum_size = Vector2(540, 0)
	_right.add_child(title)
	var intro := _label(("A few pages were left for later. The desk is still curious, but only if you are.  " if nudge and not editing else "") + pg.intro, 19, f_hand, Color(C_INK, 0.8))
	intro.custom_minimum_size = Vector2(540, 0)
	_right.add_child(intro)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(560, 0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_right.add_child(scroll)
	_list = VBoxContainer.new()
	_list.custom_minimum_size = Vector2(536, 0)
	_list.add_theme_constant_override("separation", 6)
	scroll.add_child(_list)
	for k in pg.qs:
		_add_question(k)
	_refresh()


func _add_question(key: String) -> void:
	var q := question(key)
	var ql := _label(q.q, 17, f_body, C_INK)
	ql.custom_minimum_size = Vector2(530, 0)
	_list.add_child(ql)
	if q.kind == "text":
		var le := LineEdit.new()
		le.name = "q_" + key
		le.placeholder_text = q.get("hint", "")
		le.max_length = int(q.get("max", 28))
		le.text = answer(save, key)
		le.custom_minimum_size = Vector2(420, 0)
		le.add_theme_font_override("font", f_hand)
		le.add_theme_font_size_override("font_size", _fs(21))
		le.add_theme_color_override("font_color", C_INK)
		le.add_theme_color_override("font_placeholder_color", Color(C_INK, 0.4))
		le.add_theme_stylebox_override("normal", _box(C_CARD, C_RULE, 8, 10, 2))
		le.add_theme_stylebox_override("focus", _box(C_CARD, C_ROSE, 8, 10, 2))
		le.text_changed.connect(func(t: String):
			set_answer(save, key, t)
			_refresh())
		_list.add_child(le)
		if q.get("private", false):
			_list.add_child(_label("Private: nobody aboard ever reads this one out.", 14, f_hand, Color(C_INK, 0.55)))
	else:
		var flow := HFlowContainer.new()
		flow.name = "q_" + key
		flow.custom_minimum_size = Vector2(530, 0)
		flow.add_theme_constant_override("h_separation", 6)
		flow.add_theme_constant_override("v_separation", 6)
		_list.add_child(flow)
		for o in q.a:
			var b := Button.new()
			b.name = str(o[0])
			b.text = str(o[1])
			b.add_theme_font_override("font", f_body)
			b.add_theme_font_size_override("font_size", _fs(14))
			_style_chip(b, answer(save, key) == o[0])
			b.pressed.connect(_pick.bind(key, str(o[0])))
			flow.add_child(b)
	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 4)
	_list.add_child(gap)


## Pick (or, clicking it again, un-pick) an answer. Public so tests can drive the screen.
func _pick(key: String, id: String) -> void:
	set_answer(save, key, "" if answer(save, key) == id else id)
	var flow := _list.find_child("q_" + key, false, false) if _list else null
	if flow:
		for b in flow.get_children():
			_style_chip(b, answer(save, key) == b.name)
	_refresh()


## Leaving a page: anything answered counts as filled in; nothing answered counts as "for later".
func _close_page(later := false) -> void:
	if _short:   # the checking-in page is not one of the seven: their states stay untouched (no nudge later)
		return
	var n := page_answered(save, page)
	var full := n >= (PD.PAGES[page].qs as Array).size()
	if full or (n > 0 and not later):
		set_page_state(save, page, "done")
	elif later or n == 0:
		set_page_state(save, page, "later")


func _next() -> void:
	_close_page()
	_advance()


func _later() -> void:
	_close_page(true)
	_advance(false)


func _back() -> void:
	_close_page()
	_show_page(page - 1)


func _goto(i: int) -> void:
	if i == page:
		return
	_close_page()
	_show_page(i)


func _advance(close := true) -> void:
	if page >= PD.PAGES.size() - 1:
		_finish(close)
	else:
		_show_page(page + 1)


func _all_later() -> void:
	_close_page(true)
	for i in PD.PAGES.size():
		if page_state(save, i) == "":
			set_page_state(save, i, "later")
	_finish(false)


func _finish(close := true) -> void:
	if _done:
		return
	if close:
		_close_page()
	_done = true
	var st := _state(save)
	st.started = true
	if nudge:
		st.nudged = true
	finished.emit()


func _refresh() -> void:
	if _done or _btns == null:
		return
	for c in _btns.get_children():
		c.queue_free()
	if _short:
		_btns.add_child(_button("Sign the card", _finish.bind(false), true))
		for c in _index.get_children():
			c.queue_free()
		var got := 0
		for k in PD.START.qs:
			got += 1 if answer(save, k) != "" else 0
		_progress.text = "%d of %d answered  ·  the rest of the card is in your Ship's Log" % [got, (PD.START.qs as Array).size()]
		_card.queue_redraw()
		return
	if page > 0:
		_btns.add_child(_button("‹ Back", _back))
	_btns.add_child(_button("Ask me later", _later))
	var last := page >= PD.PAGES.size() - 1
	var nb := _button(("Close the card" if editing else "Sign the card") if last else "Next page ›", _next, true)
	_btns.add_child(nb)
	for c in _index.get_children():
		c.queue_free()
	for i in PD.PAGES.size():
		var n := page_answered(save, i)
		var tot: int = (PD.PAGES[i].qs as Array).size()
		var st := page_state(save, i)
		var mark := "♥" if n >= tot else ("✓" if st == "done" else ("later" if st == "later" else ""))
		var b := _button("%d · %s  %s" % [i + 1, PD.PAGES[i].short, mark], _goto.bind(i))
		b.custom_minimum_size = Vector2(272, 0)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		b.tooltip_text = "%s: %d of %d answered" % [PD.PAGES[i].title, n, tot]
		if i == page:
			b.add_theme_stylebox_override("normal", _box(Color("#fbe9ee"), C_ROSE.darkened(0.2), 20))
		_index.add_child(b)
	_progress.text = "Page %d of %d  ·  %d of %d answered" % [page + 1, PD.PAGES.size(), answered(save), keys().size()]
	_card.queue_redraw()


# --- The card itself, drawn in code ----------------------------------------------

class CardArt extends Control:
	var owner_card
	var _t := 0.0

	const CARD := Rect2(56, 86, 562, 300)

	func _process(delta: float) -> void:
		if owner_card and not owner_card.reduced:
			_t += delta
			queue_redraw()

	func _draw() -> void:
		var o = owner_card
		if o == null:
			return
		var sv: Dictionary = o.save
		var fh: Font = o.f_hand
		var fb: Font = o.f_body
		var ft: Font = o.f_title
		var ink := Color("#2b1d2e")
		# shadow, card, teal band with the resort's name
		draw_rect(Rect2(CARD.position + Vector2(5, 6), CARD.size), Color(0, 0, 0, 0.14))
		draw_rect(CARD, Color("#fffaf0"))
		draw_rect(CARD, Color("#c9b48d"), false, 2.0)
		draw_rect(Rect2(CARD.position, Vector2(CARD.size.x, 44)), Color("#4f93a8"))
		draw_string(ft, CARD.position + Vector2(18, 30), "HALCYON SPRINGS  ·  GUEST CARD", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("#fffaf0"))
		var wave := PackedVector2Array()
		for k in 57:
			wave.append(CARD.position + Vector2(k * 10.0, 50 + sin(k * 0.9) * 3.0))
		draw_polyline(wave, Color("#4f93a8"), 2.0, true)
		# the photo: sea, sky, sun, two moons and a heart where your face will go
		var ph := Rect2(CARD.position + Vector2(18, 66), Vector2(132, 164))
		draw_rect(ph.grow(5), Color("#ffffff"))
		draw_rect(ph, Color("#f6d6a8"))
		draw_rect(Rect2(ph.position + Vector2(0, ph.size.y * 0.55), Vector2(ph.size.x, ph.size.y * 0.45)), Color("#6fb3c2"))
		draw_circle(ph.position + Vector2(98, 40), 16, Color("#f2a65a"))
		draw_circle(ph.position + Vector2(30, 26), 6, Color("#fffaf0"))
		draw_circle(ph.position + Vector2(44, 20), 4, Color("#fffaf0"))
		draw_string(fh, ph.position + Vector2(44, 132), "♥", HORIZONTAL_ALIGNMENT_LEFT, -1, 52, Color("#e46b8a"))
		draw_string(fh, ph.position + Vector2(0, ph.size.y + 26), "photo to follow", HORIZONTAL_ALIGNMENT_CENTER, ph.size.x, 17, Color(ink, 0.55))
		# the fields
		var pr: String = o.answer(sv, "pronouns")
		var pron := ("%s / %s" % [o.p(sv, "they"), o.p(sv, "them")]) if pr != "" else ""
		var rows := [
			["Guest", o.pname(sv)],
			["Refer to me as", pron],
			["Answers to", o.answer(sv, "nickname")],
			["Berth", "the Contrary, at the pier"],
			["Favourite food", o.answer(sv, "fav_food")],
			["Misses", o.answer(sv, "place_missed")],
		]
		var x := CARD.position.x + 176
		var y := CARD.position.y + 76
		for r in rows:
			draw_string(fb, Vector2(x, y), str(r[0]).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(ink, 0.55))
			draw_line(Vector2(x, y + 25), Vector2(CARD.end.x - 120, y + 25), Color("#c9b48d"), 1.0)
			var v: String = str(r[1])
			draw_string(fh, Vector2(x + 4, y + 21), v if v != "" else "· · ·", HORIZONTAL_ALIGNMENT_LEFT, CARD.end.x - x - 124, 22, ink if v != "" else Color(ink, 0.3))
			y += 38.0
		# the hot-spring stamp: rings, the pool, steam that sways, and how far along the card is
		var c := CARD.end - Vector2(70, 72)
		var full: bool = o.answered(sv) >= o.keys().size()
		var col := Color("#e46b8a") if full else Color("#4f93a8")
		draw_arc(c, 44, 0, TAU, 40, Color(col, 0.75), 3.0)
		draw_arc(c, 37, 0, TAU, 40, Color(col, 0.5), 1.5)
		draw_arc(c + Vector2(0, 10), 18, 0, PI, 16, col, 3.0)
		for k in 3:
			var pts := PackedVector2Array()
			for s in 7:
				var tt := s / 6.0
				pts.append(c + Vector2(-12 + k * 12 + sin(tt * 6.0 + _t * 1.5 + k) * 3.0, 4 - tt * 26))
			draw_polyline(pts, col, 2.0, true)
		draw_string(fb, c + Vector2(-44, 62), "WELCOME" if not full else "ALL FILLED IN", HORIZONTAL_ALIGNMENT_CENTER, 88, 11, col)
		# the page list header, under the card
		if o._short:   # Q4: what waits in the log, in pen under the card
			draw_string(fh, Vector2(CARD.position.x, CARD.end.y + 40), "Still on the card, for whenever you like:", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(ink, 0.7))
			var rest: Array = []
			for pg in o.PD.PAGES:
				rest.append(String(pg.short).to_lower() if rest.size() > 0 else String(pg.short))
			draw_string(fh, Vector2(CARD.position.x, CARD.end.y + 70), ", ".join(rest.slice(1)) + ".", HORIZONTAL_ALIGNMENT_LEFT, CARD.size.x, 20, Color(ink, 0.55))
			draw_string(fh, Vector2(CARD.position.x, CARD.end.y + 100), "Ship's Log  ›  Guest card", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color("#e46b8a"))
			return
		draw_string(fh, Vector2(CARD.position.x, CARD.end.y + 12), "The pages, %d of %d answered:" % [o.answered(sv), o.keys().size()], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color(ink, 0.7))
