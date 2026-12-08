extends Control
## Glimpses (Nero-approved): on the date picker you sometimes catch one of the eight doing their own thing around
## Halcyon Springs (Mara writing to Nadir on the pier, Wilhelm's lopsided sandcastle, Delia hanging shell chimes on the dock...).
## A small code-drawn vignette card with two choices:
##   join in      a short scene (4-8 lines), closeness +4 through N.nudge. It does NOT use up the evening.
##   leave them   a kind line; they noticed, and smile about it at the next breakfast (breakfast_line).
## 6 a date, 48 in all (words in glimpses_data.gd). 1-2 a day from the second day, deterministic (save.seed,
## shore leave, evening count; no clock, no randomness), never two of the same person on one day. They come round in
## a fixed order per save; one you answer is skipped until all 48 have been, one you ignore comes round again.
##
## API (wiring: DECISIONS.md "v1.5 closeness"):
##   Glimpses.today(save) -> Array of {id, key, title}       today's glimpses not yet answered
##   Glimpses.make_strip(save, open: Callable, text_scale) -> Control   the chips for the date picker; open(g) on press
##   Glimpses.make(save, g, opts) -> Control                  full-screen card; signals finished(joined: bool)
##   Glimpses.resolve(save, g, joined)                        what make() does on a choice (tests use it)
##   Glimpses.breakfast_line(save) -> Array                   [[who, text], ...] for the next breakfast, or []
## Save key "glimpses": {seen, cursor, day, picks, done, pending, bf_day, bf_lines, joined, left}.

signal finished(joined: bool)

const D := preload("res://scripts/data.gd")
const N := preload("res://scripts/needs.gd")
const GD := preload("res://scripts/features/glimpses_data.gd")

const KEY := "glimpses"
const JOIN_CLOSENESS := 4
const STRIDE := 7           # coprime with 48 and not a multiple of 8 (see order())
const FROM_EVENING := 1     # the first day has breakfast and the guest card already; glimpses start on day two

const C_INK := Color("#2b1d2e")
const C_PLUM := Color("#3a2450")
const C_PAPER := Color("#f5e9d4")
const C_ROSE := Color("#e46b8a")
const C_GOLD := Color("#e8b45a")
const C_NIGHT := Color("#22152f")

var save: Dictionary = {}
var g: Dictionary = {}
var text_scale := 1.0
var reduced := false

var f_title: Font = preload("res://assets/fonts/Cinzel.ttf")
var f_body: Font = preload("res://assets/fonts/Nunito.ttf")
var f_hand: Font = preload("res://assets/fonts/Caveat.ttf")

var _data: Dictionary = {}
var _queue: Array = []
var _list: VBoxContainer
var _scroll: ScrollContainer
var _btns: HBoxContainer
var _art: Control
var _answered := false
var _joined := false
var _done := false


# --- Pure logic -------------------------------------------------------------------

static func day_key(save: Dictionary) -> String:
	return "%d:%d" % [int(save.get("leaves", 1)), int(save.get("evenings", 0))]


static func state(save: Dictionary) -> Dictionary:
	if not save.has(KEY) or not (save[KEY] is Dictionary):
		save[KEY] = {}
	var st: Dictionary = save[KEY]
	for k in ["seen", "picks", "done", "pending", "bf_lines"]:
		if not (st.get(k) is Array):
			st[k] = []
	for k in ["day", "bf_day"]:
		if not st.has(k):
			st[k] = ""
	return st


## Every glimpse id:key, interleaved (everyone's first, then everyone's second...) so neighbours are different people.
static func all_keys() -> Array:
	var out: Array = []
	var most := 0
	for id in D.ORDER:
		most = max(most, (GD.GLIMPSES.get(id, []) as Array).size())
	for i in most:
		for id in D.ORDER:
			var list: Array = GD.GLIMPSES.get(id, [])
			if i < list.size():
				out.append("%s:%s" % [id, list[i].key])
	return out


static func find(id: String, key: String) -> Dictionary:
	for e in GD.GLIMPSES.get(id, []):
		if e.key == key:
			return e
	return {}


static func _ref(k: String) -> Dictionary:
	var p := k.split(":")
	var e: Dictionary = find(p[0], p[1]) if p.size() == 2 else {}
	return {} if e.is_empty() else {"id": p[0], "key": p[1], "title": String(e.title)}


static func _hash(save: Dictionary) -> int:
	return absi(("%d/%s/glimpse" % [int(save.get("seed", 1)), day_key(save)]).hash())


## How many glimpses a day: 1 or 2.
static func count_for_day(save: Dictionary) -> int:
	return 1 + ((_hash(save) >> 3) % 2)


## The order glimpses come round in for this save: all 48, started at a place set by the seed, stepping by 7 so two
## neighbours are never the same person. A cursor walks it; answered ones are skipped until the round is over.
static func order(save: Dictionary) -> Array:
	var all := all_keys()
	var out: Array = []
	var off := absi(int(save.get("seed", 1))) % all.size()
	for i in all.size():
		out.append(all[(off + i * STRIDE) % all.size()])
	return out


static func _walk(ord: Array, st: Dictionary, n: int) -> Array:
	var out: Array = []
	var ids: Array = []
	var cur := int(st.get("cursor", 0))
	for i in ord.size():
		var pos := (cur + i) % ord.size()
		var k: String = ord[pos]
		var id := k.get_slice(":", 0)
		if (st.seen as Array).has(k) or ids.has(id):
			continue
		ids.append(id)
		out.append(k)
		st["cursor"] = (pos + 1) % ord.size()
		if out.size() >= n:
			break
	return out


static func _pick(save: Dictionary, st: Dictionary) -> Array:
	var ord := order(save)
	var n := count_for_day(save)
	var out := _walk(ord, st, n)
	if out.is_empty():
		st.seen = []   # every glimpse has been answered: the round starts again
		out = _walk(ord, st, n)
	return out


## Today's glimpses not answered yet: [{id, key, title}]. Picks are fixed for the day the first time this is asked.
static func today(save: Dictionary) -> Array:
	if int(save.get("evenings", 0)) < FROM_EVENING:
		return []
	var st := state(save)
	var dk := day_key(save)
	if st.day != dk:
		st.day = dk
		st.picks = _pick(save, st)
		st.done = []
	var out: Array = []
	for k in st.picks:
		if (st.done as Array).has(k):
			continue
		var r := _ref(String(k))
		if not r.is_empty():
			out.append(r)
	return out


## Answer a glimpse. joined: closeness +4, nothing else spent. Left: they smile about it at the next breakfast.
static func resolve(save: Dictionary, gl: Dictionary, joined: bool) -> void:
	var st := state(save)
	var k := "%s:%s" % [String(gl.get("id", "")), String(gl.get("key", ""))]
	if not (st.done as Array).has(k):
		st.done.append(k)
	if not (st.seen as Array).has(k):
		st.seen.append(k)
	if joined:
		N.nudge(save, String(gl.id), "closeness", JOIN_CLOSENESS)
		st["joined"] = int(st.get("joined", 0)) + 1
	else:
		st.pending.append({"id": String(gl.id), "key": String(gl.key), "day": day_key(save)})
		st["left"] = int(st.get("left", 0)) + 1


static func pname(save: Dictionary) -> String:
	var n := String(save.get("name", ""))
	return n if n != "" else "Stargazer"


static func fill(save: Dictionary, t: String, id := "") -> String:
	var who := String(D.CAST[id].name) if D.CAST.has(id) else ""
	return t.replace("{you}", pname(save)).replace("{who}", who)


## Lines for the next breakfast: one person you left to it on an earlier day catches your eye and smiles.
## Call it once when the breakfast is made (it marks the smile as said); asked again the same day it gives the same lines.
static func breakfast_line(save: Dictionary) -> Array:
	var st := state(save)
	var dk := day_key(save)
	if st.bf_day == dk:
		return (st.bf_lines as Array).duplicate(true)
	var lines: Array = []
	for i in (st.pending as Array).size():
		var p: Dictionary = st.pending[i]
		if String(p.get("day", "")) == dk:
			continue   # left today: they smile tomorrow
		var e := find(String(p.id), String(p.key))
		st.pending.remove_at(i)
		if e.is_empty():
			break
		var intro: String = GD.SMILE_INTRO[absi(String(p.key).hash()) % GD.SMILE_INTRO.size()]
		lines = [["n", fill(save, intro, String(p.id))], [String(p.id), fill(save, String(e.smile), String(p.id))]]
		break
	st.bf_day = dk
	st.bf_lines = lines.duplicate(true)
	return lines


# --- The chips on the date picker ----------------------------------------------------

## A row of small vignette chips, one per glimpse today. open(g) is called with {id, key, title}.
## Empty (and invisible) when there's nothing to see today.
static func make_strip(save: Dictionary, open: Callable, ts := 1.0) -> Control:
	var h := HBoxContainer.new()
	h.name = "Glimpses"
	h.add_theme_constant_override("separation", 8)
	var list := today(save)
	h.visible = not list.is_empty()
	for gl in list:
		h.add_child(make_chip(gl, open, ts))
	return h


static func make_chip(gl: Dictionary, open: Callable, ts := 1.0) -> Button:
	var id := String(gl.id)
	var col := Color(String(D.CAST[id].color)) if D.CAST.has(id) else C_ROSE
	var b := Button.new()
	b.name = "Glimpse_%s_%s" % [id, String(gl.key)]
	var who := String(D.CAST[id].name) if D.CAST.has(id) else id
	b.text = who   # compact: the bottom bar is shared with the pocket line and the Postcards count
	b.tooltip_text = "You spot %s. Have a look (it doesn't use up the evening)." % String(gl.title)
	var fnt: Font = load("res://assets/fonts/Caveat.ttf")
	b.add_theme_font_override("font", fnt)
	b.add_theme_font_size_override("font_size", roundi(19 * ts))
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = C_PAPER.lightened(0.3) if st in ["hover", "focus"] else C_PAPER
		sb.border_color = C_GOLD if st != "normal" else col
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(14)
		sb.content_margin_left = 30; sb.content_margin_right = 12
		sb.content_margin_top = 2; sb.content_margin_bottom = 2
		b.add_theme_stylebox_override(st, sb)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, C_INK)
	var dot := ChipDot.new()
	dot.col = col
	dot.position = Vector2(6, 6)
	dot.size = Vector2(20, 20)
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(dot)
	b.pressed.connect(func(): open.call(gl))
	return b


# --- The card -----------------------------------------------------------------------

static func make(save: Dictionary, gl: Dictionary, opts := {}) -> Control:
	var c: Control = load("res://scripts/features/glimpses.gd").new()
	c.save = save
	c.g = gl
	c.text_scale = float(opts.get("text_scale", 1.0))
	c.reduced = bool(opts.get("reduced", false))
	c.name = "Glimpse"
	return c


func _fs(n: int) -> int:
	return int(round(n * text_scale))


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_data = find(String(g.get("id", "")), String(g.get("key", "")))
	var id := String(g.get("id", ""))
	var col := Color(String(D.CAST[id].color)) if D.CAST.has(id) else C_ROSE
	var dim := ColorRect.new()
	dim.color = Color(C_NIGHT, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var card := Panel.new()
	card.name = "Card"
	card.position = Vector2(250, 40)
	card.size = Vector2(780, 640)
	var sb := StyleBoxFlat.new()
	sb.bg_color = C_PAPER
	sb.border_color = col.darkened(0.2)
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(12)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 10
	card.add_theme_stylebox_override("panel", sb)
	if not reduced:
		card.pivot_offset = card.size / 2.0
		card.rotation_degrees = -0.8
	add_child(card)
	var head := _label(String(_data.get("title", g.get("title", ""))), 24, f_title, C_PLUM)
	head.name = "Title"
	head.position = Vector2(28, 16)
	head.size = Vector2(724, 34)
	head.autowrap_mode = TextServer.AUTOWRAP_OFF
	head.clip_text = true
	card.add_child(head)
	_art = Vignette.new()
	_art.name = "Vignette"
	_art.scene = String(_data.get("scene", "beach"))
	_art.prop = String(_data.get("prop", ""))
	_art.col = col
	_art.reduced = reduced
	_art.position = Vector2(28, 58)
	_art.size = Vector2(724, 220)
	card.add_child(_art)
	_scroll = ScrollContainer.new()
	_scroll.position = Vector2(28, 290)
	_scroll.size = Vector2(724, 270)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	card.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.custom_minimum_size = Vector2(704, 0)
	_list.add_theme_constant_override("separation", 8)
	_scroll.add_child(_list)
	_btns = HBoxContainer.new()
	_btns.name = "Buttons"
	_btns.position = Vector2(28, 574)
	_btns.size = Vector2(724, 50)
	_btns.add_theme_constant_override("separation", 12)
	card.add_child(_btns)
	if _data.is_empty():
		_add_line(["n", "Nobody's about after all. The gulls have the resort to themselves."])
		_answered = true
	else:
		_add_line(["n", String(_data.see)])
	_buttons()


func _label(t: String, size: int, font: Font, c: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", _fs(size))
	l.add_theme_color_override("font_color", c)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _button(t: String, cb: Callable, primary := false, nm := "") -> Button:
	var b := Button.new()
	b.text = t
	if nm != "":
		b.name = nm
	b.add_theme_font_override("font", f_title if primary else f_body)
	b.add_theme_font_size_override("font_size", _fs(16 if primary else 15))
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		var base := C_ROSE if primary else C_PAPER.lightened(0.4)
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


func _who_name(who: String) -> String:
	if who == "y":
		return pname(save)
	return String(D.CAST[who].name) if D.CAST.has(who) else ""


func _add_line(l: Array) -> void:
	var rt := RichTextLabel.new()
	rt.bbcode_enabled = true
	rt.fit_content = true
	rt.scroll_active = false
	rt.custom_minimum_size = Vector2(700, 0)
	rt.add_theme_font_override("normal_font", f_hand)
	rt.add_theme_font_override("bold_font", f_title)
	rt.add_theme_font_override("italics_font", f_body)
	rt.add_theme_font_size_override("normal_font_size", _fs(22))
	rt.add_theme_font_size_override("bold_font_size", _fs(15))
	rt.add_theme_font_size_override("italics_font_size", _fs(16))
	rt.add_theme_color_override("default_color", C_INK)
	var who := String(l[0])
	var txt := fill(save, String(l[1]), String(g.get("id", ""))).replace("[", "[lb]")
	if who == "n":
		rt.text = "[i][color=#5a4a5e]%s[/color][/i]" % txt
	else:
		var c := C_PLUM if who == "y" else (Color(String(D.CAST[who].color)) if D.CAST.has(who) else C_INK)
		rt.text = "[b][color=#%s]%s[/color][/b]   %s" % [c.darkened(0.3).to_html(false), _who_name(who).to_upper(), txt]
	_list.add_child(rt)
	if is_inside_tree():
		_scroll_down.call_deferred()


func _scroll_down() -> void:
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if is_instance_valid(_scroll):
		_scroll.scroll_vertical = int(_scroll.get_v_scroll_bar().max_value)


func _buttons() -> void:
	for c in _btns.get_children():
		_btns.remove_child(c)
		c.queue_free()
	if _done:
		return
	var first: Button
	if not _answered:
		var id := String(g.get("id", ""))
		first = _button(String(_data.join), _join, true, "Join")
		_btns.add_child(first)
		_btns.add_child(_button(GD.LEAVE % (String(D.CAST[id].name) if D.CAST.has(id) else "them"), _leave, false, "Leave"))
	elif not _queue.is_empty():
		first = _button(GD.NEXT, _next, true, "Next")
		_btns.add_child(first)
	else:
		first = _button(GD.BACK, _finish, true, "Done")
		_btns.add_child(first)
	if first and is_inside_tree():
		var fb := first   # a quick second step can take this button off before the deferred call runs
		(func(): if is_instance_valid(fb) and fb.is_inside_tree(): fb.grab_focus()).call_deferred()


func _join() -> void:
	if _answered:
		return
	_answered = true
	_joined = true
	resolve(save, g, true)
	_add_line(["y", String(_data.join)])
	_queue = (_data.steps as Array).duplicate(true)
	_next()


func _leave() -> void:
	if _answered:
		return
	_answered = true
	_joined = false
	resolve(save, g, false)
	_add_line(["n", String(_data.left)])
	_buttons()


## Next line of the joined scene. Public so tests can drive it.
func _next() -> void:
	if not _queue.is_empty():
		_add_line(_queue.pop_front())
		if _art:
			_art.queue_redraw()
	if _queue.is_empty() and _joined:
		_add_line(["n", "(Closeness with %s +%d. The evening is still yours.)" % [_who_name(String(g.id)), JOIN_CLOSENESS]])
	_buttons()


func _finish() -> void:
	if _done:
		return
	_done = true
	_buttons()
	finished.emit(_joined)
	queue_free()


func _unhandled_input(e: InputEvent) -> void:
	if _done or not is_visible_in_tree():
		return
	if e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if not _answered:
			_finish()   # closed without answering: nothing is recorded and the chip stays for today
		elif _queue.is_empty():
			_finish()


# --- Drawing --------------------------------------------------------------------------

## The little mark on a picker chip: an open eye ("you spot them") in their colour.
class ChipDot extends Control:
	var col := Color.WHITE

	func _draw() -> void:
		var c := size / 2.0
		var pts := PackedVector2Array()
		for k in 16:
			var a := TAU * k / 16.0
			pts.append(c + Vector2(cos(a) * 10.0, sin(a) * 5.5))
		draw_colored_polygon(pts, Color("#fffaf0"))
		draw_polyline(pts + PackedVector2Array([pts[0]]), col.darkened(0.3), 1.5, true)
		draw_circle(c, 4.2, col)
		draw_circle(c, 1.8, Color("#2b1d2e"))


## The vignette: a resort backdrop, a faceless figure in their colour seen from a little way off, and the thing
## they're busy with. All drawn in code; the art desk can replace it later.
class Vignette extends Control:
	var scene := "beach"
	var prop := ""
	var col := Color.WHITE
	var reduced := false
	var _t := 0.0

	func _process(delta: float) -> void:
		if not reduced:
			_t += delta
			queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		_backdrop(w, h)
		var base := Vector2(w * 0.40, h * 0.86)
		_figure(base, h * 0.56)
		_prop(Vector2(w * 0.62, h * 0.80), h * 0.2)
		draw_rect(Rect2(Vector2.ZERO, size), Color("#2b1d2e"), false, 3.0)

	func _sky(w: float, h: float, top: Color, bottom: Color, to := 0.6) -> void:
		for i in 12:
			var y := h * to * i / 12.0
			draw_rect(Rect2(0, y, w, h * to / 12.0 + 1), top.lerp(bottom, i / 11.0))

	func _sea(w: float, y0: float, y1: float) -> void:
		draw_rect(Rect2(0, y0, w, y1 - y0), Color("#3f8aa6"))
		for i in 5:
			var y := y0 + (y1 - y0) * (i + 0.5) / 5.0
			var x := fmod(i * 97.0 + _t * 12.0, w)
			draw_line(Vector2(x, y), Vector2(x + 40, y), Color(1, 1, 1, 0.35), 2.0)

	func _ellipse(c: Vector2, r: Vector2, colr: Color) -> void:
		var pts := PackedVector2Array()
		for k in 28:
			var a := TAU * k / 28.0
			pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
		draw_colored_polygon(pts, colr)

	func _steam(at: Vector2, hh: float, ph := 0) -> void:
		var pts := PackedVector2Array()
		for k in 7:
			var t := k / 6.0
			pts.append(at + Vector2(sin(t * 6.0 + _t * 1.6 + ph) * 4.0, -t * hh))
		draw_polyline(pts, Color(1, 1, 1, 0.7), 2.0, true)

	func _backdrop(w: float, h: float) -> void:
		match scene:
			"pier":
				_sky(w, h, Color("#f6c89a"), Color("#fbe6c9"), 0.5)
				_sea(w, h * 0.5, h)
				draw_rect(Rect2(0, h * 0.7, w, h * 0.3), Color("#a8794f"))
				for x in range(0, int(w), 36):
					draw_line(Vector2(x, h * 0.7), Vector2(x, h), Color("#7d5534"), 2.0)
				for x in [w * 0.08, w * 0.92]:
					draw_rect(Rect2(x - 5, h * 0.52, 10, h * 0.2), Color("#6b4528"))
			"beach":
				_sky(w, h, Color("#8fc9e0"), Color("#d8eef2"), 0.45)
				_sea(w, h * 0.45, h * 0.62)
				draw_rect(Rect2(0, h * 0.62, w, h * 0.38), Color("#ecd3a0"))
				draw_line(Vector2(0, h * 0.62), Vector2(w, h * 0.62), Color(1, 1, 1, 0.8), 3.0)
				draw_circle(Vector2(w * 0.86, h * 0.14), h * 0.07, Color("#fff4c2"))
			"rocks":
				_sky(w, h, Color("#9cc6d8"), Color("#e2eef0"), 0.45)
				_sea(w, h * 0.45, h * 0.66)
				draw_rect(Rect2(0, h * 0.66, w, h * 0.34), Color("#d9c49a"))
				for r in [[0.12, 0.72, 70.0], [0.84, 0.7, 90.0], [0.95, 0.86, 60.0], [0.05, 0.9, 50.0]]:
					_ellipse(Vector2(w * r[0], h * r[1]), Vector2(r[2], r[2] * 0.45), Color("#4a4652"))
				_ellipse(Vector2(w * 0.74, h * 0.9), Vector2(56, 12), Color("#7fc4cc"))
			"dunes":
				_sky(w, h, Color("#f2b98e"), Color("#fde3c4"), 0.55)
				var pts := PackedVector2Array([Vector2(0, h), Vector2(0, h * 0.6), Vector2(w * 0.3, h * 0.5), Vector2(w * 0.6, h * 0.62), Vector2(w, h * 0.52), Vector2(w, h)])
				draw_colored_polygon(pts, Color("#e5c287"))
				for i in 9:
					var x := w * (0.05 + i * 0.11)
					var y := h * (0.58 + (i % 3) * 0.03)
					draw_line(Vector2(x, y), Vector2(x - 6 + sin(_t + i) * 2.0, y - 18), Color("#7f9a52"), 2.0)
					draw_line(Vector2(x + 4, y), Vector2(x + 9, y - 14), Color("#7f9a52"), 2.0)
			"garden":
				_sky(w, h, Color("#f0a878"), Color("#f9dcbc"), 0.6)
				draw_colored_polygon(PackedVector2Array([Vector2(0, h), Vector2(0, h * 0.55), Vector2(w * 0.5, h * 0.42), Vector2(w, h * 0.58), Vector2(w, h)]), Color("#6f9a5c"))
				for x in [w * 0.08, w * 0.2, w * 0.86, w * 0.95]:
					draw_colored_polygon(PackedVector2Array([Vector2(x, h * 0.18), Vector2(x - 26, h * 0.6), Vector2(x + 26, h * 0.6)]), Color("#3c5e3e"))
				draw_colored_polygon(PackedVector2Array([Vector2(w * 0.45, h), Vector2(w * 0.55, h * 0.5), Vector2(w * 0.6, h * 0.5), Vector2(w * 0.7, h)]), Color("#c9ae86"))
			"terrace":
				_sky(w, h, Color("#8fc9e0"), Color("#e8f2ee"), 0.42)
				_sea(w, h * 0.42, h * 0.55)
				draw_rect(Rect2(0, h * 0.55, w, h * 0.45), Color("#e9d7b5"))
				for x in range(0, int(w), 40):
					draw_line(Vector2(x, h * 0.55), Vector2(x - 30, h), Color("#d4bd95"), 1.5)
				draw_rect(Rect2(0, h * 0.5, w, 8), Color("#f4ecdc"))
				for x in range(10, int(w), 30):
					draw_rect(Rect2(x, h * 0.5, 8, h * 0.1), Color("#f4ecdc"))
			"springs":
				_sky(w, h, Color("#6c5a8e"), Color("#e9a98a"), 0.55)
				draw_colored_polygon(PackedVector2Array([Vector2(0, h * 0.6), Vector2(w * 0.25, h * 0.38), Vector2(w * 0.5, h * 0.55), Vector2(w * 0.8, h * 0.35), Vector2(w, h * 0.5), Vector2(w, h), Vector2(0, h)]), Color("#4f6b55"))
				_ellipse(Vector2(w * 0.5, h * 0.88), Vector2(w * 0.48, h * 0.16), Color("#9a8f86"))
				_ellipse(Vector2(w * 0.5, h * 0.88), Vector2(w * 0.44, h * 0.12), Color("#8fd0d4"))
				for k in 6:
					_steam(Vector2(w * (0.15 + k * 0.14), h * 0.84), 40.0, k)
			"kitchen":
				draw_rect(Rect2(0, 0, w, h), Color("#efe4cf"))
				for x in range(0, int(w), 24):
					draw_line(Vector2(x, 0), Vector2(x, h * 0.62), Color("#dccdb1"), 1.0)
				for y in range(0, int(h * 0.62), 24):
					draw_line(Vector2(0, y), Vector2(w, y), Color("#dccdb1"), 1.0)
				draw_rect(Rect2(w * 0.72, h * 0.08, w * 0.2, h * 0.32), Color("#9fd3df"))
				draw_rect(Rect2(w * 0.72, h * 0.08, w * 0.2, h * 0.32), Color("#8a5a3c"), false, 4.0)
				draw_rect(Rect2(0, h * 0.62, w, h * 0.38), Color("#8a5a3c"))
				draw_rect(Rect2(0, h * 0.62, w, 10), Color("#b98b63"))
				for x in [w * 0.1, w * 0.18, w * 0.26]:
					draw_line(Vector2(x, 0), Vector2(x, h * 0.16), Color("#555"), 1.5)
					draw_circle(Vector2(x, h * 0.2), 12, Color("#5d5d66"))
			"bar":
				_sky(w, h, Color("#e57a5a"), Color("#f7c58a"), 0.6)
				_sea(w, h * 0.45, h * 0.6)
				draw_rect(Rect2(0, h * 0.6, w, h * 0.4), Color("#6b4528"))
				draw_rect(Rect2(0, h * 0.6, w, 12), Color("#9a6a42"))
				for i in 9:
					var x := w * (0.06 + i * 0.11)
					draw_line(Vector2(x, h * 0.04), Vector2(x + w * 0.11, h * 0.08), Color("#3a2a1e"), 1.0)
					draw_circle(Vector2(x, h * 0.05 + (i % 2) * 3.0), 5, Color("#ffd98a"))
			_:
				_sky(w, h, Color("#8fc9e0"), Color("#d8eef2"), 1.0)

	## A faceless figure in their colour, from a little way off.
	func _figure(base: Vector2, hh: float) -> void:
		var body := col.darkened(0.15)
		var head_r := hh * 0.13
		var sh := base + Vector2(0, -hh * 0.72)
		_ellipse(base + Vector2(0, 2), Vector2(hh * 0.22, hh * 0.04), Color(0, 0, 0, 0.18))
		var pts := PackedVector2Array([base + Vector2(-hh * 0.16, 0), sh + Vector2(-hh * 0.18, hh * 0.06),
			sh + Vector2(-hh * 0.1, -hh * 0.02), sh + Vector2(hh * 0.1, -hh * 0.02), sh + Vector2(hh * 0.18, hh * 0.06),
			base + Vector2(hh * 0.16, 0)])
		draw_colored_polygon(pts, body)
		draw_line(sh + Vector2(hh * 0.16, hh * 0.08), sh + Vector2(hh * 0.34, hh * 0.32 + sin(_t * 2.0) * 2.0), body, hh * 0.07)
		draw_line(sh + Vector2(-hh * 0.16, hh * 0.08), sh + Vector2(-hh * 0.22, hh * 0.4), body, hh * 0.07)
		draw_circle(sh + Vector2(0, -head_r * 1.1), head_r, col.lightened(0.15))
		draw_arc(sh + Vector2(0, -head_r * 1.1), head_r, PI, TAU, 16, col.darkened(0.45), head_r * 0.5)

	func _prop(p: Vector2, s: float) -> void:
		var ink := Color("#2b1d2e")
		var paper := Color("#fffaf0")
		var wood := Color("#8a5a3c")
		match prop:
			"towel":
				for i in 4:
					draw_rect(Rect2(p.x - s * 0.6, p.y - s * 0.25 * (i + 1), s * 1.2, s * 0.22), [Color("#ffffff"), Color("#e46b8a"), Color("#ffffff"), Color("#9fd3df")][i])
			"gulls":
				for i in 4:
					var c := p + Vector2(-s + i * s * 0.6, -s * 0.5 + (i % 2) * 4.0)
					_ellipse(c, Vector2(s * 0.2, s * 0.12), Color.WHITE)
					draw_circle(c + Vector2(s * 0.16, -s * 0.12), s * 0.08, Color.WHITE)
					draw_line(c + Vector2(s * 0.22, -s * 0.12), c + Vector2(s * 0.3, -s * 0.1), Color("#e8b45a"), 2.0)
			"paper", "letter":
				draw_rect(Rect2(p.x - s * 0.5, p.y - s * 0.7, s, s * 0.7), paper)
				for i in 4:
					draw_line(Vector2(p.x - s * 0.38, p.y - s * 0.56 + i * s * 0.14), Vector2(p.x + s * 0.34, p.y - s * 0.56 + i * s * 0.14), Color(ink, 0.6), 1.5)
				draw_line(Vector2(p.x + s * 0.3, p.y - s * 0.9), Vector2(p.x + s * 0.6, p.y - s * 0.3), ink, 3.0)
			"lounger", "chairs":
				for i in (2 if prop == "chairs" else 1):
					var q := p + Vector2(i * s * 0.9, 0)
					draw_line(q + Vector2(-s * 0.6, 0), q + Vector2(s * 0.2, -s * 0.3), wood, 4.0)
					draw_line(q + Vector2(s * 0.2, -s * 0.3), q + Vector2(s * 0.5, -s * 0.9), wood, 4.0)
					draw_line(q + Vector2(-s * 0.55, -s * 0.05), q + Vector2(s * 0.45, -s * 0.85), Color("#e46b8a"), 6.0)
			"kite":
				var k := p + Vector2(s * 0.4, -s * 2.6 + sin(_t) * 4.0)
				draw_colored_polygon(PackedVector2Array([k + Vector2(0, -s * 0.5), k + Vector2(s * 0.35, 0), k + Vector2(0, s * 0.6), k + Vector2(-s * 0.35, 0)]), Color("#e46b8a"))
				draw_line(k + Vector2(0, s * 0.6), p + Vector2(-s * 0.5, -s * 0.6), Color(ink, 0.6), 1.0)
			"cup", "glasses":
				for i in 3:
					var q := p + Vector2(-s * 0.6 + i * s * 0.6, 0)
					draw_rect(Rect2(q.x - s * 0.15, q.y - s * 0.5, s * 0.3, s * 0.5), Color("#f7e48a", 0.85))
					draw_rect(Rect2(q.x - s * 0.15, q.y - s * 0.5, s * 0.3, s * 0.5), Color(ink, 0.5), false, 1.5)
			"stones", "pebbles", "tokens":
				var c2 := Color("#d8a54a") if prop == "tokens" else Color("#7d7a82")
				for i in 7:
					_ellipse(p + Vector2(-s * 0.9 + i * s * 0.3, -s * 0.1 - (i % 2) * 4.0), Vector2(s * 0.13, s * 0.08), c2)
			"book":
				draw_colored_polygon(PackedVector2Array([p + Vector2(-s * 0.6, -s * 0.2), p + Vector2(0, -s * 0.05), p + Vector2(0, -s * 0.6), p + Vector2(-s * 0.6, -s * 0.75)]), paper)
				draw_colored_polygon(PackedVector2Array([p + Vector2(s * 0.6, -s * 0.2), p + Vector2(0, -s * 0.05), p + Vector2(0, -s * 0.6), p + Vector2(s * 0.6, -s * 0.75)]), paper.darkened(0.06))
				draw_line(p + Vector2(0, -s * 0.05), p + Vector2(0, -s * 0.6), Color("#e46b8a"), 3.0)
			"hat":
				_ellipse(p + Vector2(0, -s * 0.1), Vector2(s * 0.6, s * 0.14), Color("#e9cf8e"))
				draw_circle(p + Vector2(0, -s * 0.25), s * 0.28, Color("#e9cf8e"))
				draw_rect(Rect2(p.x - s * 0.28, p.y - s * 0.24, s * 0.56, s * 0.08), Color("#e46b8a"))
			"castle":
				var sand := Color("#d9b377")
				draw_rect(Rect2(p.x - s * 0.8, p.y - s * 0.5, s * 1.6, s * 0.5), sand)
				for i in 3:
					draw_rect(Rect2(p.x - s * 0.7 + i * s * 0.55 + i * 3.0, p.y - s * (1.0 + i * 0.1), s * 0.35, s * (0.5 + i * 0.1)), sand.darkened(0.05 * i))
				draw_line(p + Vector2(s * 0.5, -s * 1.3), p + Vector2(s * 0.5, -s * 1.7), ink, 2.0)
				draw_colored_polygon(PackedVector2Array([p + Vector2(s * 0.5, -s * 1.7), p + Vector2(s * 0.8, -s * 1.6), p + Vector2(s * 0.5, -s * 1.5)]), Color("#f3b0c0"))
				draw_line(p + Vector2(s * 0.9, 0), p + Vector2(s * 1.1, -s * 0.8), Color("#c0c0c8"), 3.0)
			"teapot":
				draw_circle(p + Vector2(0, -s * 0.35), s * 0.35, Color("#7fb49a"))
				draw_line(p + Vector2(s * 0.3, -s * 0.4), p + Vector2(s * 0.65, -s * 0.65), Color("#7fb49a"), 5.0)
				draw_arc(p + Vector2(-s * 0.38, -s * 0.35), s * 0.18, PI * 0.5, PI * 1.5, 10, Color("#7fb49a"), 4.0)
				_steam(p + Vector2(s * 0.65, -s * 0.7), 24.0)
			"boat":
				draw_colored_polygon(PackedVector2Array([p + Vector2(-s * 1.1, -s * 0.5), p + Vector2(s * 1.1, -s * 0.5), p + Vector2(s * 0.8, 0), p + Vector2(-s * 0.8, 0)]), wood)
				draw_line(p + Vector2(-s * 1.1, -s * 0.5), p + Vector2(s * 1.1, -s * 0.5), wood.lightened(0.3), 3.0)
			"bags":
				for i in 3:
					draw_rect(Rect2(p.x - s * 0.8 + i * s * 0.55, p.y - s * (0.5 + i * 0.15), s * 0.45, s * (0.5 + i * 0.15)), [Color("#c0584a"), Color("#6b4b7a"), Color("#b5803e")][i])
			"rod":
				draw_line(p + Vector2(-s * 0.6, 0), p + Vector2(s * 1.2, -s * 1.8), wood, 3.0)
				draw_line(p + Vector2(s * 1.2, -s * 1.8), p + Vector2(s * 1.3, s * 0.2 + sin(_t) * 3.0), Color(ink, 0.5), 1.0)
			"spanner":
				draw_line(p + Vector2(-s * 0.6, 0), p + Vector2(s * 0.5, -s * 0.6), Color("#9aa0a8"), 6.0)
				draw_circle(p + Vector2(s * 0.55, -s * 0.65), s * 0.16, Color("#9aa0a8"))
				for i in 3:
					draw_circle(p + Vector2(-s * 0.9, -s * 0.2 - i * 10.0), 2.5, Color("#9fd3df"))
			"cards":
				for i in 4:
					var q := p + Vector2(-s * 0.6 + i * s * 0.32, -s * 0.1)
					draw_rect(Rect2(q.x, q.y - s * 0.6, s * 0.4, s * 0.58), paper)
					draw_rect(Rect2(q.x, q.y - s * 0.6, s * 0.4, s * 0.58), Color(ink, 0.6), false, 1.5)
					draw_circle(q + Vector2(s * 0.2, -s * 0.3), s * 0.06, Color("#c23a5a") if i % 2 == 0 else ink)
			"candles", "lanterns":
				for i in 5:
					var q := p + Vector2(-s + i * s * 0.5, -s * (0.1 + 0.15 * i if prop == "lanterns" else 0.1))
					draw_rect(Rect2(q.x - 4, q.y - s * 0.3, 8, s * 0.3), paper if prop == "candles" else Color("#e8b45a"))
					draw_circle(q + Vector2(0, -s * 0.36), 4.0 + sin(_t * 5.0 + i) * 0.8, Color("#ffcf5a"))
			"ball":
				draw_circle(p + Vector2(0, -s * 1.2 + absf(sin(_t * 2.0)) * -10.0), s * 0.22, Color.WHITE)
				draw_line(p + Vector2(-s * 1.2, -s * 0.9), p + Vector2(s * 1.2, -s * 0.9), Color(ink, 0.6), 1.5)
			"shells":
				for i in 6:
					var q := p + Vector2(-s + i * s * 0.4, -s * 0.1 - (i % 2) * 5.0)
					draw_arc(q, s * 0.14, PI, TAU, 8, Color("#f3b0c0") if i % 2 == 0 else Color("#f1e6cf"), s * 0.12)
			"hammock":
				draw_line(p + Vector2(-s * 1.4, -s * 1.4), p + Vector2(-s * 1.4, 0), wood, 5.0)
				draw_line(p + Vector2(s * 1.4, -s * 1.4), p + Vector2(s * 1.4, 0), wood, 5.0)
				draw_arc(p + Vector2(0, -s * 1.6), s * 1.4, PI * 0.25, PI * 0.75, 14, Color("#e46b8a"), 6.0)
			"board":
				draw_rect(Rect2(p.x - s * 0.7, p.y - s * 1.1, s * 1.4, s * 0.9), Color("#2f3b33"))
				draw_rect(Rect2(p.x - s * 0.7, p.y - s * 1.1, s * 1.4, s * 0.9), wood, false, 4.0)
				for i in 5:
					draw_line(Vector2(p.x - s * 0.5 + i * 9.0, p.y - s * 0.9), Vector2(p.x - s * 0.5 + i * 9.0, p.y - s * 0.6), Color.WHITE, 2.0)
			"cloth":
				draw_rect(Rect2(p.x - s * 0.9, p.y - s * 0.4, s * 1.8, s * 0.1), wood)
				draw_rect(Rect2(p.x - s * 0.2, p.y - s * 0.55, s * 0.5, s * 0.16), Color("#9fd3df"))
			"parrot":
				draw_line(p + Vector2(0, 0), p + Vector2(0, -s * 0.9), wood, 4.0)
				_ellipse(p + Vector2(0, -s * 1.15), Vector2(s * 0.2, s * 0.3), Color("#4fae5a"))
				draw_circle(p + Vector2(s * 0.05, -s * 1.45), s * 0.14, Color("#e84a3a"))
				draw_line(p + Vector2(s * 0.16, -s * 1.45), p + Vector2(s * 0.28, -s * 1.38), Color("#e8b45a"), 3.0)
			"pastry", "bread", "buns":
				for i in (3 if prop == "buns" else 1):
					var q := p + Vector2(-s * 0.5 + i * s * 0.5, -s * 0.2)
					_ellipse(q, Vector2(s * 0.3, s * 0.18), Color("#d9a15a"))
					draw_arc(q, s * 0.18, PI * 1.1, PI * 1.9, 8, Color("#f1d29a"), 2.0)
				if prop == "buns":
					_steam(p + Vector2(0, -s * 0.4), 26.0)
			"waves":
				for i in 3:
					draw_arc(p + Vector2(-s + i * s * 0.8, -s * 0.1), s * 0.3, PI, TAU, 10, Color.WHITE, 3.0)
			"flame":
				draw_line(p + Vector2(-s * 0.6, 0), p + Vector2(s * 0.3, -s * 0.9), wood, 3.0)
				draw_circle(p + Vector2(s * 0.32, -s * 0.96), s * 0.12, paper)
				_ellipse(p + Vector2(s * 0.3, -s * 0.6 + sin(_t * 6.0) * 1.5), Vector2(s * 0.07, s * 0.16), Color("#ffb03a"))
			"toaster":
				draw_rect(Rect2(p.x - s * 0.5, p.y - s * 0.6, s, s * 0.6), Color("#c0c4cc"))
				draw_rect(Rect2(p.x - s * 0.3, p.y - s * 0.62, s * 0.2, 4), ink)
				draw_rect(Rect2(p.x + s * 0.1, p.y - s * 0.62, s * 0.2, 4), ink)
				draw_arc(p + Vector2(0, -s * 0.28), s * 0.14, 0.2, PI - 0.2, 8, ink, 2.0)
			"steam":
				for i in 4:
					_steam(p + Vector2(-s * 0.6 + i * s * 0.4, 0), 36.0, i)
			"washing":
				draw_line(p + Vector2(-s * 1.4, -s * 1.4), p + Vector2(s * 1.4, -s * 1.4), Color(ink, 0.6), 1.5)
				for i in 4:
					draw_rect(Rect2(p.x - s * 1.2 + i * s * 0.65, p.y - s * 1.4, s * 0.4, s * 0.5), [Color("#ffffff"), Color("#9fd3df"), Color("#e46b8a"), Color("#e2a72e")][i])
				_steam(p + Vector2(s * 0.75, -s * 0.9), 22.0)
			"sandbag":
				draw_line(p + Vector2(0, -s * 1.8), p + Vector2(0, -s * 1.3), Color(ink, 0.7), 2.0)
				var sw := sin(_t * 1.5) * 4.0
				draw_rect(Rect2(p.x - s * 0.3 + sw, p.y - s * 1.3, s * 0.6, s * 1.0), Color("#b59a6a"))
				draw_rect(Rect2(p.x - s * 0.34 + sw, p.y - s * 1.36, s * 0.68, s * 0.3), Color("#e46b8a"))
			"crab":
				_ellipse(p + Vector2(0, -s * 0.2), Vector2(s * 0.3, s * 0.18), Color("#e0603e"))
				draw_circle(p + Vector2(-s * 0.4, -s * 0.4), s * 0.1, Color("#e0603e"))
				draw_circle(p + Vector2(s * 0.4, -s * 0.4), s * 0.1, Color("#e0603e"))
				draw_circle(p + Vector2(-s * 0.08, -s * 0.38), 2.5, ink)
				draw_circle(p + Vector2(s * 0.08, -s * 0.38), 2.5, ink)
			"timer":
				draw_colored_polygon(PackedVector2Array([p + Vector2(-s * 0.2, -s * 0.8), p + Vector2(s * 0.2, -s * 0.8), p + Vector2(0, -s * 0.4)]), Color("#f1e6cf"))
				draw_colored_polygon(PackedVector2Array([p + Vector2(0, -s * 0.4), p + Vector2(s * 0.2, 0), p + Vector2(-s * 0.2, 0)]), Color("#e8c98a"))
				draw_line(p + Vector2(-s * 0.25, -s * 0.82), p + Vector2(s * 0.25, -s * 0.82), wood, 3.0)
				draw_line(p + Vector2(-s * 0.25, 0), p + Vector2(s * 0.25, 0), wood, 3.0)
			"dog":
				_ellipse(p + Vector2(0, -s * 0.4), Vector2(s * 0.45, s * 0.2), Color("#c8955a"))
				draw_circle(p + Vector2(s * 0.5, -s * 0.6), s * 0.18, Color("#c8955a"))
				for x in [-0.3, -0.1, 0.15, 0.35]:
					draw_line(p + Vector2(s * x, -s * 0.3), p + Vector2(s * x, 0), Color("#c8955a"), 3.0)
				draw_line(p + Vector2(-s * 0.45, -s * 0.45), p + Vector2(-s * 0.7, -s * 0.7 + sin(_t * 8.0) * 4.0), Color("#c8955a"), 3.0)
			"net":
				for i in 5:
					draw_line(p + Vector2(-s + i * s * 0.5, -s * 0.8), p + Vector2(-s * 0.8 + i * s * 0.4, 0), Color(ink, 0.5), 1.0)
					draw_line(p + Vector2(-s, -s * 0.8 + i * s * 0.2), p + Vector2(s, -s * 0.8 + i * s * 0.2), Color(ink, 0.5), 1.0)
				for i in 3:
					_ellipse(p + Vector2(-s * 0.4 + i * s * 0.4, -s * 0.3), Vector2(s * 0.14, s * 0.06), Color("#c9d6dc"))
			_:
				draw_string(ThemeDB.fallback_font, p + Vector2(-8, -8), "♥", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("#e46b8a"))
