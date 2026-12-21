extends Control
## The Ship's Log front spread as things pinned in the book instead of long lists (Q5 follow-up, 21 Dec 2026;
## Nero: "I don't like long bland lists on the UI"). Same treatment as Q5's postcards on her board.
##   Left page:  keepsakes from the Capsule as luggage tags (unfound ones are blank tags with their rarity),
##               shore leave endings as five wax seals (tap one: its name or its hint), the evenings count.
##   Right page: one painted postcard per date (her together place, hearts, evenings, a stamp once an
##               ending is found). Tap a postcard and it turns over:
##                 mode "A": her evenings written on the back in her hand, one line each (tap: replay),
##                 mode "B": her evenings as small photos of her places (tap: replay).
##               Either way the right half of the back holds her fifteen endings as stamps.
## main.gd builds ctx (see _shelf) and keeps Back, the log pages row and "Start a new shore leave".
##
##   var b := LogBoard.new(); b.setup(ctx); root.add_child(b); b.replay.connect(...)
## ctx = {
##   "fonts": {"title", "body", "hand"}, "scale": text scale (1.0..1.5), "reduced": bool,
##   "keepsakes": [{"name", "shape", "word", "rarity", "own", "blurb"}],
##   "leave": [{"name", "found", "hint"}], "leave_hint": String,
##   "dates": [{"id", "name", "color", "hearts", "step", "total", "ending", "thumb", "places": [paths],
##              "chapters": [{"k", "title"}], "slots": int, "endings": [{"name", "found"}], "milestones": String}],
##   "found", "found_max", "evenings", "leave_no", "player", "ask" (new shore leave asked once: what it resets),
## }

signal replay(id: String, k: int)
signal turned(id: String)   # a postcard turned over ("" when it is turned back)

## "A" her evenings written on the back (recommended), "B" her evenings as photos. tests/log_board_shots.gd.
static var mode := "A"

const INK := Color("#2b1d2e")
const PLUM := Color("#3a2450")
const ROSE := Color("#d0587a")
const CARD := Color("#fbf6ec")
const RULE := Color("#c9b48d")
const LEFT := Rect2(56, 74, 560, 566)     # inside the left page, above the log pages row
const RIGHT := Rect2(672, 74, 566, 566)

var ctx: Dictionary = {}
var f_title: Font
var f_body: Font
var f_hand: Font
var sc := 1.0
var reduced := false

var _cards: Array = []          # the postcards on the board
var _board: Array = []          # everything that hides while a postcard is turned over
var _back: Control = null       # the turned-over postcard
var _open_id := ""
var _seal_cap: Label
var _stamp_cap: Label
var _thumbs: Dictionary = {}


## A button drawn by the board: flat, focusable, lifts a little under the pointer or the keys.
class Pin extends Button:
	var paint: Callable
	var tilt := 0.0
	func _init() -> void:
		flat = true
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for st in ["normal", "hover", "pressed", "focus", "disabled", "hover_pressed"]:
			add_theme_stylebox_override(st, StyleBoxEmpty.new())
		for sig in [mouse_entered, mouse_exited, focus_entered, focus_exited]:
			sig.connect(queue_redraw)
	func lit() -> bool:
		return is_hovered() or has_focus()
	func _draw() -> void:
		draw_set_transform(size * 0.5, tilt, Vector2.ONE)
		paint.call(self, size * 0.5)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A plain drawn layer (headings, paper) that never takes the pointer.
class Sheet extends Control:
	var paint: Callable
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		paint.call(self)


func setup(p_ctx: Dictionary) -> void:
	ctx = p_ctx
	var fo: Dictionary = ctx.get("fonts", {})
	f_title = fo.get("title", ThemeDB.fallback_font)
	f_body = fo.get("body", ThemeDB.fallback_font)
	f_hand = fo.get("hand", f_body)
	sc = float(ctx.get("scale", 1.0))
	reduced = bool(ctx.get("reduced", false))
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_left()
	_build_right()


func fs(n: float) -> int:
	return int(round(n * sc))


## The largest size up to `want` at which `s` fits in `w`.
func fit(f: Font, s: String, want: int, w: float, least := 10) -> int:
	var z := want
	while z > least and f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x > w:
		z -= 1
	return z


func _label(t: String, f: Font, size: int, col: Color, at: Vector2, w: float) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.position = at
	l.size = Vector2(w, 0)
	l.custom_minimum_size = Vector2(w, 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _pin(r: Rect2, paint: Callable, tip := "", tilt := 0.0) -> Pin:
	var p := Pin.new()
	p.position = r.position
	p.size = r.size
	p.paint = paint
	p.tilt = tilt
	p.tooltip_text = tip
	add_child(p)
	return p


func _thumb(path: String) -> Texture2D:
	if path == "":
		return null
	if not _thumbs.has(path):
		_thumbs[path] = load(path) if ResourceLoader.exists(path) else null
	return _thumbs[path]


## Draws `tex` covering `r` (cropped to fit, a little above centre), faded by `a`.
func _cover(c: CanvasItem, tex: Texture2D, r: Rect2, a := 1.0, tint := Color.WHITE) -> void:
	if tex == null:
		c.draw_rect(r, Color(Color("#e9dcc6"), a))
		return
	var ts := tex.get_size()
	var want := r.size.x / r.size.y
	var src := Rect2(Vector2.ZERO, ts)
	if ts.x / ts.y > want:
		src.size.x = ts.y * want
		src.position.x = (ts.x - src.size.x) * 0.5
	else:
		src.size.y = ts.x / want
		src.position.y = (ts.y - src.size.y) * 0.4
	c.draw_texture_rect_region(tex, r, src, Color(tint, a))


# --- Left page: keepsakes and shore leave endings ------------------------------------------------

func _build_left() -> void:
	var ks: Array = ctx.get("keepsakes", [])
	var own := 0
	for it in ks:
		own += 1 if bool(it.own) else 0
	add_child(_label("Keepsakes", f_title, fs(24), PLUM, LEFT.position + Vector2(4, 2), 300))
	var sub := _label("%d of %d found in the Capsule. Shelf decoration only." % [own, ks.size()], f_hand, fs(18), Color(INK, 0.7), LEFT.position + Vector2(4, 36), LEFT.size.x - 8)
	sub.autowrap_mode = TextServer.AUTOWRAP_OFF
	sub.add_theme_font_size_override("font_size", fit(f_hand, sub.text, fs(18), LEFT.size.x - 8))
	add_child(sub)
	var cols := 4
	var gap := 10.0
	var tw := (LEFT.size.x - gap * (cols - 1)) / cols
	var th := 72.0
	var top := LEFT.position.y + 66.0
	for i in ks.size():
		var it: Dictionary = ks[i]
		var r := Rect2(LEFT.position.x + (i % cols) * (tw + gap), top + (i / cols) * (th + gap), tw, th)
		var tilt: float = [-0.03, 0.02, 0.035, -0.015, 0.01, -0.035][i % 6]
		var tip := (String(it.name) + (": " + String(it.blurb) if String(it.get("blurb", "")) != "" else "")) if bool(it.own) else "Not found yet (%s)." % it.word
		var p := _pin(r, _paint_tag.bind(it), tip, tilt)
		p.name = "Tag%d" % i
		_board.append(p)
	var rows := int(ceil(ks.size() / float(cols)))
	var y := top + rows * (th + gap) + 10.0
	# shore leave endings: five wax seals
	var lv: Array = ctx.get("leave", [])
	var nf := 0
	for e in lv:
		nf += 1 if bool(e.found) else 0
	add_child(_label("Shore leave endings", f_title, fs(20), PLUM, Vector2(LEFT.position.x + 4, y), 360))
	var cnt := _label("%d of %d" % [nf, lv.size()], f_hand, fs(20), ROSE.darkened(0.15), Vector2(LEFT.end.x - 120, y + 2), 116)
	cnt.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	add_child(cnt)
	y += 38.0
	var sw := LEFT.size.x / maxf(1.0, lv.size())
	var seal_h := 82.0 + f_hand.get_height(fs(16)) * 1.7
	for i in lv.size():
		var e: Dictionary = lv[i]
		var r := Rect2(LEFT.position.x + i * sw, y, sw, seal_h)
		var tip := String(e.name) if bool(e.found) else String(e.hint)
		var p := _pin(r, _paint_seal.bind(e), tip)
		p.name = "Seal%d" % i
		p.mouse_entered.connect(_seal_say.bind(e))
		p.focus_entered.connect(_seal_say.bind(e))
		p.pressed.connect(_seal_say.bind(e))
		_board.append(p)
	y += 84.0 + f_hand.get_height(fs(16)) * 1.7
	_seal_cap = _label(String(ctx.get("leave_hint", "")), f_hand, fs(17), Color(INK, 0.75), Vector2(LEFT.position.x + 4, y), LEFT.size.x - 8)
	_seal_cap.name = "SealCaption"
	_seal_cap.autowrap_mode = TextServer.AUTOWRAP_OFF
	if String(ctx.get("ask", "")) != "":   # "Start a new shore leave" was pressed once: say what it resets
		_seal_cap.text = String(ctx.ask)
		_seal_cap.add_theme_color_override("font_color", ROSE.darkened(0.2))
		_seal_cap.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART   # two lines fit above the log pages
	else:
		_seal_cap.add_theme_font_size_override("font_size", fit(f_hand, _seal_cap.text, fs(17), LEFT.size.x - 8))
	add_child(_seal_cap)
	# the shore leave so far, in pen at the right end of the Memories heading
	var ev := _label("Shore leave no. %d  ·  %d evenings together" % [int(ctx.get("leave_no", 1)), int(ctx.get("evenings", 0))], f_hand, fs(19), Color(INK, 0.8), Vector2(RIGHT.position.x + 200, RIGHT.position.y + 8), RIGHT.size.x - 214)
	ev.name = "EveningsLine"
	ev.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ev.autowrap_mode = TextServer.AUTOWRAP_OFF
	ev.add_theme_font_size_override("font_size", fit(f_hand, ev.text, fs(19), RIGHT.size.x - 214))
	add_child(ev)
	_board.append(ev)


func _seal_say(e: Dictionary) -> void:
	if _seal_cap and String(ctx.get("ask", "")) == "":
		_seal_cap.text = ("♥ %s" % e.name) if bool(e.found) else ("Not found yet. %s" % e.hint)
		_seal_cap.add_theme_font_size_override("font_size", fit(f_hand, _seal_cap.text, fs(17), LEFT.size.x - 8))


func _rar_col(rarity: String) -> Color:
	return {"common": Color("#8a9a7e"), "rare": Color("#5f86b8"), "epic": Color("#9a6cb8"), "legend": Color("#d0903a")}.get(rarity, Color("#8a7a6a"))


## A luggage tag: notched left end, a string hole, the name in pen; a blank tag until it is found.
func _paint_tag(c: Pin, hs: Vector2, it: Dictionary) -> void:
	var lift := Vector2(0, -3.0) if c.lit() else Vector2.ZERO
	var r := Rect2(-hs + Vector2(2, 2) + lift, hs * 2.0 - Vector2(4, 6))
	var n := 16.0
	var poly := PackedVector2Array([r.position + Vector2(n, 0), Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x + n, r.end.y), Vector2(r.position.x, r.end.y - n), Vector2(r.position.x, r.position.y + n)])
	var own := bool(it.own)
	var rc := _rar_col(String(it.rarity))
	var shadow := PackedVector2Array()
	for v in poly:
		shadow.append(v + Vector2(2, 4))
	c.draw_colored_polygon(shadow, Color(0, 0, 0, 0.22 if own else 0.08))
	c.draw_colored_polygon(poly, CARD if own else Color(CARD, 0.5))
	var edge := poly.duplicate()
	edge.append(poly[0])
	c.draw_polyline(edge, Color(rc, 0.9 if own else 0.6), 1.6 if own else 1.2, true)
	var hole := r.position + Vector2(n * 0.9, r.size.y * 0.5)
	c.draw_circle(hole, 4.5, Color(rc, 0.85 if own else 0.4))
	c.draw_circle(hole, 2.4, Color("#f3e6cc"))
	c.draw_line(hole - Vector2(4, 0), hole - Vector2(n + 8, 6), Color("#b07a52", 0.8 if own else 0.35), 1.4, true)
	var x := r.position.x + n * 1.7 + 4.0
	var w := r.end.x - x - 6.0
	if own:
		var nm := String(it.name)
		w -= 12.0   # the rarity mark in the corner
		var z := fit(f_hand, nm, fs(19), w, 12)
		var lines: Array = [nm]
		if z < fs(16) and nm.contains(" "):
			var cut := nm.rfind(" ", nm.length() / 2 + 3)
			if cut <= 0:
				cut = nm.find(" ")
			lines = [nm.substr(0, cut), nm.substr(cut + 1)]
			z = mini(fit(f_hand, lines[0], fs(17), w, 11), fit(f_hand, lines[1], fs(17), w, 11))
		var lh := f_hand.get_height(z) * 0.86
		var y0 := r.get_center().y - lh * lines.size() * 0.5 + f_hand.get_ascent(z) * 0.92
		for i in lines.size():
			c.draw_string(f_hand, Vector2(x, y0 + i * lh), String(lines[i]), HORIZONTAL_ALIGNMENT_LEFT, w, z, INK)
		c.draw_string(f_body, Vector2(r.end.x - 18.0, r.position.y + 15.0), String(it.shape), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(rc.darkened(0.15), 0.95))
	else:
		c.draw_string(f_hand, Vector2(x, r.position.y + r.size.y * 0.5 + 4.0), "?", HORIZONTAL_ALIGNMENT_LEFT, w, fs(26), Color(INK, 0.38))
		c.draw_string(f_body, Vector2(x, r.end.y - 7.0), "%s %s" % [it.shape, it.word], HORIZONTAL_ALIGNMENT_LEFT, w, fs(11), Color(rc.darkened(0.15), 0.8))
	if c.lit():
		c.draw_polyline(edge, Color("#e8b45a"), 2.5, true)


## A wax seal (found: rose wax with a heart and its name under it) or a dashed ring with a question mark.
func _paint_seal(c: Pin, hs: Vector2, e: Dictionary) -> void:
	var ctr := Vector2(0, -hs.y + 34.0)
	var rad := 27.0
	var found := bool(e.found)
	if found:
		var pts := PackedVector2Array()
		for i in 18:
			var a := TAU * i / 18.0
			pts.append(ctr + Vector2(cos(a), sin(a)) * (rad + (3.0 if i % 2 == 0 else 0.0)))
		var sh := PackedVector2Array()
		for v in pts:
			sh.append(v + Vector2(2, 3))
		c.draw_colored_polygon(sh, Color(0, 0, 0, 0.25))
		c.draw_colored_polygon(pts, Color("#b8405e"))
		c.draw_arc(ctr, rad - 6.0, 0, TAU, 32, Color("#e07a94"), 2.0, true)
		c.draw_string(f_body, ctr + Vector2(-rad, 8.0), "♥", HORIZONTAL_ALIGNMENT_CENTER, rad * 2.0, fs(22), Color("#fbe3ea"))
	else:
		for i in 16:
			var a0 := TAU * i / 16.0
			c.draw_arc(ctr, rad, a0, a0 + TAU / 32.0, 4, Color(INK, 0.35), 1.6, true)
		c.draw_string(f_hand, ctr + Vector2(-rad, 9.0), "?", HORIZONTAL_ALIGNMENT_CENTER, rad * 2.0, fs(26), Color(INK, 0.35))
	if c.lit():
		c.draw_arc(ctr, rad + 6.0, 0, TAU, 40, Color("#e8b45a"), 2.5, true)
	var nm := String(e.name) if found else "?"
	var w := hs.x * 2.0 - 6.0
	var z := fs(16)
	var words := nm.split(" ")
	var lines: Array = [nm]
	if f_hand.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x > w and words.size() > 1:
		var half := int(ceil(words.size() / 2.0))
		lines = [" ".join(words.slice(0, half)), " ".join(words.slice(half))]
	for i in lines.size():
		var lz := fit(f_hand, String(lines[i]), z, w, 11)
		c.draw_string(f_hand, Vector2(-hs.x + 3.0, ctr.y + rad + 22.0 + i * f_hand.get_height(lz) * 0.85), String(lines[i]), HORIZONTAL_ALIGNMENT_CENTER, w, lz, Color(INK, 0.9 if found else 0.4))


# --- Right page: a postcard per date -------------------------------------------------------------

func _build_right() -> void:
	var dates: Array = ctx.get("dates", [])
	var head := _label("Memories", f_title, fs(24), PLUM, RIGHT.position + Vector2(10, 2), 300)
	add_child(head)
	_board.append(head)
	var hint := _label("Tap a postcard to turn it over.", f_hand, fs(18), Color(INK, 0.7), RIGHT.position + Vector2(10, 36), RIGHT.size.x - 20)
	hint.name = "BoardHint"
	add_child(hint)
	_board.append(hint)
	var n := dates.size()
	var cols := 3 if n > 4 else maxi(1, n)
	var rows := int(ceil(n / float(maxi(1, cols))))
	var gap := 16.0
	var cw := 172.0
	var ch := 164.0
	var top := RIGHT.position.y + 74.0
	for i in n:
		var row := i / cols
		var in_row := mini(cols, n - row * cols)
		var w := in_row * cw + (in_row - 1) * gap
		var x0 := RIGHT.get_center().x - w * 0.5
		var r := Rect2(x0 + (i % cols) * (cw + gap), top + row * (ch + gap), cw, ch)
		var d: Dictionary = dates[i]
		var tilt: float = [-0.03, 0.025, -0.015, 0.035, -0.025][i % 5]
		var p := _pin(r, _paint_postcard.bind(d), "%s: turn the postcard over" % d.name, tilt)
		p.name = "Postcard_%s" % d.id
		p.pressed.connect(_turn.bind(String(d.id)))
		_cards.append(p)
		_board.append(p)
	var y := top + rows * (ch + gap) + 6.0
	var ef := _label("Endings found: %d of %d" % [int(ctx.get("found", 0)), int(ctx.get("found_max", 0))], f_title, fs(18), PLUM, Vector2(RIGHT.position.x + 10, y), RIGHT.size.x - 20)
	ef.name = "EndingsFound"
	add_child(ef)
	_board.append(ef)
	var eh := _label("Hearts, your answer on the last night and your way with them (sweet, daring or teasing) change the ending.", f_hand, fs(17), Color(INK, 0.7), Vector2(RIGHT.position.x + 10, y + 30.0), RIGHT.size.x - 20)
	eh.name = "EndingsHint"
	add_child(eh)
	_board.append(eh)


## Her together place as a pinned postcard: name and hearts in pen, how far you've come, a stamp once an
## ending is found.
func _paint_postcard(c: Pin, hs: Vector2, d: Dictionary) -> void:
	var lift := Vector2(0, -4.0) if c.lit() else Vector2.ZERO
	var r := Rect2(-hs + lift, hs * 2.0)
	c.draw_rect(Rect2(r.position + Vector2(3, 5), r.size), Color(0, 0, 0, 0.3))
	c.draw_rect(r, CARD)
	var pad := 6.0
	var img := Rect2(r.position + Vector2(pad, pad), Vector2(r.size.x - pad * 2.0, (r.size.x - pad * 2.0) * 0.56))
	var met := int(d.step) > 0 or int(d.hearts) > 0
	_cover(c, _thumb(String(d.thumb)), img, 1.0 if met else 0.55)
	var col := Color(String(d.color))
	c.draw_rect(Rect2(img.position.x, img.end.y, img.size.x, 3.0), col)
	var cap := img.end.y + 4.0
	var hz := mini(fs(19), 26)
	var ht := "♥ %d" % int(d.hearts)
	var hw := f_hand.get_string_size(ht, HORIZONTAL_ALIGNMENT_LEFT, -1, hz).x
	var nm := String(d.name)
	var z := fit(f_hand, nm, mini(fs(24), 30), img.size.x - hw - 10.0, 14)
	var nb := cap + f_hand.get_ascent(z) * 0.95
	c.draw_string(f_hand, Vector2(r.position.x + pad + 2.0, nb), nm, HORIZONTAL_ALIGNMENT_LEFT, img.size.x - hw - 8.0, z, INK)
	c.draw_string(f_hand, Vector2(r.end.x - pad - hw - 2.0, nb), ht, HORIZONTAL_ALIGNMENT_LEFT, -1, hz, ROSE)
	var line := ("%d of %d evenings" % [mini(int(d.step), int(d.total)), int(d.total)]) if met else "not asked out yet"
	var ez := fit(f_hand, line, mini(fs(16), 21), img.size.x - 4.0, 11)
	c.draw_string(f_hand, Vector2(r.position.x + pad + 2.0, maxf(r.end.y - pad - 1.0, nb + f_hand.get_descent(z) + f_hand.get_ascent(ez) - 2.0)), line, HORIZONTAL_ALIGNMENT_LEFT, img.size.x - 4.0, ez, Color(INK, 0.7))
	var nf := 0
	for e in d.endings:
		nf += 1 if bool(e.found) else 0
	if nf > 0:   # a round postmark on the corner of the picture
		var pm := Vector2(img.end.x - 20.0, img.position.y + 20.0)
		c.draw_circle(pm, 16.0, Color(CARD, 0.85))
		c.draw_arc(pm, 15.0, 0, TAU, 28, ROSE, 1.8, true)
		c.draw_arc(pm, 11.0, 0, TAU, 24, Color(ROSE, 0.6), 1.0, true)
		c.draw_string(f_body, pm + Vector2(-15.0, 5.0), "♥%d" % nf if nf > 1 else "♥", HORIZONTAL_ALIGNMENT_CENTER, 30.0, fs(13), ROSE)
	c.draw_circle(Vector2(0, r.position.y + 3.0), 4.5, ROSE)   # the pin
	c.draw_circle(Vector2(-1, r.position.y + 2.0), 1.6, Color(1, 1, 1, 0.7))
	if c.lit():
		c.draw_rect(r.grow(2.0), Color("#e8b45a"), false, 2.5)


## Turns her postcard over: the board steps aside and the back fills the right page.
func _turn(id: String) -> void:
	if _back:
		_back.queue_free()
		_back = null
	var d: Dictionary = {}
	for dd in ctx.get("dates", []):
		if String(dd.id) == id:
			d = dd
	if d.is_empty():
		return
	_open_id = id
	for b in _board:
		if not (b in _cards) and b is CanvasItem and b.position.x < RIGHT.position.x - 10.0:
			continue   # the left page stays
		b.visible = false
	_back = Control.new()
	_back.name = "PostcardBack"
	_back.position = RIGHT.position + Vector2(4, 16)
	_back.size = Vector2(RIGHT.size.x - 8, RIGHT.size.y - 20)
	_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_back.pivot_offset = _back.size * 0.5
	add_child(_back)
	var paper := Sheet.new()
	paper.size = _back.size
	paper.paint = _paint_back.bind(d)
	_back.add_child(paper)
	var first: Control = _fill_back(d)
	var tb := Pin.new()
	tb.name = "TurnBack"
	tb.position = Vector2(_back.size.x - 176, _back.size.y - 50)
	tb.size = Vector2(160, 36)
	tb.tooltip_text = "Pin it back on the board (Esc)"
	tb.paint = _paint_pen.bind("↺ turn it back")
	tb.pressed.connect(_turn_back)
	_back.add_child(tb)
	turned.emit(id)
	if not reduced:
		_back.scale = Vector2(0.04, 1.0)
		create_tween().tween_property(_back, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	(first if first else tb).grab_focus()


func _turn_back() -> void:
	if _back == null:
		return
	_back.queue_free()
	_back = null
	for b in _board:
		b.visible = true
	for p in _cards:
		if p.name == "Postcard_%s" % _open_id:
			p.grab_focus()
	_open_id = ""
	turned.emit("")


func is_turned() -> bool:
	return _back != null


func _unhandled_input(e: InputEvent) -> void:
	if _back and e is InputEventKey and e.pressed and not e.echo and e.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_turn_back()


## The back of the card: paper, a dividing line, a stamp box, her heading.
func _paint_back(c: Control, d: Dictionary) -> void:
	var r := Rect2(Vector2.ZERO, c.size)
	c.draw_rect(Rect2(r.position + Vector2(4, 6), r.size), Color(0, 0, 0, 0.3))
	c.draw_rect(r, CARD)
	c.draw_rect(r.grow(-6.0), Color(RULE, 0.5), false, 1.0)
	var col := Color(String(d.color))
	var split := r.size.x * 0.56 if mode == "A" else r.size.x
	if mode == "A":
		c.draw_line(Vector2(split, 22), Vector2(split, r.end.y - 64), Color(RULE, 0.9), 1.5)
	var z := fs(28)
	c.draw_string(f_hand, Vector2(22, 18 + f_hand.get_ascent(z)), "Evenings with %s" % d.name, HORIZONTAL_ALIGNMENT_LEFT, split - 40.0, z, col.darkened(0.35))
	c.draw_line(Vector2(22, 58), Vector2(split - 22.0, 58), Color(col, 0.6), 2.0, true)


## Fills the back with her evenings (lines or photos) and her endings (stamps). Returns the first button.
func _fill_back(d: Dictionary) -> Control:
	var first: Control = null
	var col := Color(String(d.color))
	var chs: Array = d.chapters
	var slots := maxi(int(d.slots), chs.size())
	var stamps_at: Rect2
	if mode == "A":
		var split := _back.size.x * 0.56
		var lh := minf(36.0, (_back.size.y - 80.0 - 70.0) / maxf(1.0, slots))
		for i in slots:
			var r := Rect2(18, 66 + i * lh, split - 36.0, lh)
			if i < chs.size():
				var ch: Dictionary = chs[i]
				var p := Pin.new()
				p.position = r.position
				p.size = r.size
				p.name = "Evening%d" % i
				p.tooltip_text = "Replay: %s" % ch.title
				p.paint = _paint_line.bind(i + 1, String(ch.title), col)
				p.pressed.connect(func(): replay.emit(String(d.id), int(ch.k)))
				_back.add_child(p)
				if first == null:
					first = p
			else:
				var s := Sheet.new()
				s.position = r.position
				s.size = r.size
				s.paint = _paint_blank_line.bind(i + 1)
				_back.add_child(s)
		stamps_at = Rect2(split + 16.0, 20.0, _back.size.x - split - 34.0, 300.0)
	else:
		var cols := 6
		var gap := 10.0
		var pw := (_back.size.x - 40.0 - gap * (cols - 1)) / cols
		var ph := pw * 0.98
		var places: Array = d.get("places", [])
		for i in slots:
			var r := Rect2(20 + (i % cols) * (pw + gap), 70 + (i / cols) * (ph + gap), pw, ph)
			var tilt: float = [-0.04, 0.03, -0.02, 0.045, -0.03, 0.02][i % 6]
			if i < chs.size():
				var ch: Dictionary = chs[i]
				var tex: Texture2D = _thumb(String(places[i % places.size()])) if not places.is_empty() else null
				var p := Pin.new()
				p.position = r.position
				p.size = r.size
				p.tilt = tilt
				p.name = "Evening%d" % i
				p.tooltip_text = "Replay: %s" % ch.title
				p.paint = _paint_photo.bind(i + 1, String(ch.title), tex)
				p.pressed.connect(func(): replay.emit(String(d.id), int(ch.k)))
				_back.add_child(p)
				if first == null:
					first = p
			else:
				var s := Sheet.new()
				s.position = r.position
				s.size = r.size
				s.paint = _paint_blank_photo.bind(tilt)
				_back.add_child(s)
		var rows := int(ceil(slots / float(cols)))
		var y := 70.0 + rows * (ph + gap) + 6.0
		stamps_at = Rect2(20.0, y, _back.size.x - 40.0, _back.size.y - y - 60.0)
	_fill_stamps(d, stamps_at, col)
	var ms := String(d.get("milestones", ""))
	if ms != "":
		var ml := _label(ms.replace("Milestones · ", "Milestones: "), f_hand, fs(15), Color(INK, 0.75), Vector2(20, _back.size.y - 52.0), _back.size.x - 210.0)
		ml.name = "Milestones"
		_back.add_child(ml)
	return first


## Her fifteen endings as postage stamps: found ones in her colour with a heart, the rest perforated outlines.
func _fill_stamps(d: Dictionary, area: Rect2, col: Color) -> void:
	var ends: Array = d.endings
	var nf := 0
	for e in ends:
		nf += 1 if bool(e.found) else 0
	var hz := fs(22) if mode == "A" else fs(20)
	var head := _label("Endings  %d of %d" % [nf, ends.size()], f_hand, hz, col.darkened(0.35), area.position, area.size.x)
	head.autowrap_mode = TextServer.AUTOWRAP_OFF
	_back.add_child(head)
	var cols := 5 if mode == "A" else 15
	var gap := 6.0 if mode == "A" else 4.0
	var sw := minf(44.0, (area.size.x - gap * (cols - 1)) / cols)
	var sh := sw * 1.18
	var top := area.position.y + hz + 16.0
	for i in ends.size():
		var e: Dictionary = ends[i]
		var r := Rect2(area.position.x + (i % cols) * (sw + gap), top + (i / cols) * (sh + gap), sw, sh)
		var p := Pin.new()
		p.position = r.position
		p.size = r.size
		p.name = "Stamp%d" % i
		p.tooltip_text = String(e.name) if bool(e.found) else "Not found yet"
		p.paint = _paint_stamp.bind(bool(e.found), col)
		p.mouse_entered.connect(_stamp_say.bind(e))
		p.focus_entered.connect(_stamp_say.bind(e))
		p.pressed.connect(_stamp_say.bind(e))
		_back.add_child(p)
	var rows := int(ceil(ends.size() / float(cols)))
	var cy := top + rows * (sh + gap) + 6.0
	_stamp_cap = _label("Tap a stamp to read it.", f_hand, fs(18), Color(INK, 0.75), Vector2(area.position.x, cy), area.size.x)
	_stamp_cap.name = "StampCaption"
	_back.add_child(_stamp_cap)


func _stamp_say(e: Dictionary) -> void:
	if _stamp_cap and is_instance_valid(_stamp_cap):
		_stamp_cap.text = ("♥ " + String(e.name)) if bool(e.found) else "Not found yet."


func _paint_stamp(c: Pin, hs: Vector2, found: bool, col: Color) -> void:
	var r := Rect2(-hs, hs * 2.0)
	var a := 1.0 if found else 0.35
	if found:
		c.draw_rect(Rect2(r.position + Vector2(1, 2), r.size), Color(0, 0, 0, 0.18))
	c.draw_rect(r, Color(CARD, 1.0 if found else 0.0))
	var step := 6.0
	var x := r.position.x + 3.0
	while x < r.end.x - 1.0:   # perforated edges
		c.draw_circle(Vector2(x, r.position.y), 1.6, Color("#f3e6cc"))
		c.draw_circle(Vector2(x, r.end.y), 1.6, Color("#f3e6cc"))
		x += step
	var inner := r.grow(-4.0)
	if found:
		c.draw_rect(inner, col.lightened(0.15))
		c.draw_string(f_body, Vector2(inner.position.x, inner.get_center().y + 7.0), "♥", HORIZONTAL_ALIGNMENT_CENTER, inner.size.x, fs(18), Color("#fff6f0"))
	else:
		c.draw_rect(inner, Color(INK, a * 0.6), false, 1.0)
		c.draw_string(f_hand, Vector2(inner.position.x, inner.get_center().y + 7.0), "?", HORIZONTAL_ALIGNMENT_CENTER, inner.size.x, fs(20), Color(INK, a))
	if c.lit():
		c.draw_rect(r.grow(2.0), Color("#e8b45a"), false, 2.0)


## One evening written on the back: its number, its title in her hand, a small play mark under the pointer.
func _paint_line(c: Pin, hs: Vector2, n: int, title: String, col: Color) -> void:
	var w := hs.x * 2.0
	var base := hs.y * 0.45
	c.draw_line(Vector2(-hs.x, hs.y - 2.0), Vector2(hs.x, hs.y - 2.0), Color(RULE, 0.6), 1.0)
	var nz := fs(16)
	c.draw_string(f_hand, Vector2(-hs.x + 2.0, base), "%d." % n, HORIZONTAL_ALIGNMENT_LEFT, 26.0, nz, Color(col.darkened(0.3), 0.9))
	var z := fit(f_hand, title, fs(21), w - 62.0, 12)
	c.draw_string(f_hand, Vector2(-hs.x + 30.0, base), title, HORIZONTAL_ALIGNMENT_LEFT, w - 62.0, z, INK)
	var pc := Vector2(hs.x - 14.0, -1.0)
	if c.lit():
		var tw := f_hand.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x
		c.draw_line(Vector2(-hs.x + 30.0, base + 4.0), Vector2(-hs.x + 30.0 + minf(tw, w - 62.0), base + 3.0), Color(ROSE, 0.9), 2.0, true)
		c.draw_circle(pc, 10.0, ROSE)
		c.draw_colored_polygon(PackedVector2Array([pc + Vector2(-3, -5), pc + Vector2(5, 0), pc + Vector2(-3, 5)]), Color("#fff6f0"))
	else:
		c.draw_arc(pc, 9.0, 0, TAU, 20, Color(ROSE, 0.55), 1.4, true)
		c.draw_colored_polygon(PackedVector2Array([pc + Vector2(-2.5, -4), pc + Vector2(4, 0), pc + Vector2(-2.5, 4)]), Color(ROSE, 0.55))


func _paint_blank_line(c: Control, n: int) -> void:
	var y := c.size.y - 2.0
	c.draw_line(Vector2(0, y), Vector2(c.size.x, y), Color(RULE, 0.6), 1.0)
	c.draw_string(f_hand, Vector2(2.0, c.size.y * 0.5 + c.size.y * 0.45), "%d." % n, HORIZONTAL_ALIGNMENT_LEFT, 26.0, fs(16), Color(INK, 0.25))
	c.draw_string(f_hand, Vector2(30.0, c.size.y * 0.5 + c.size.y * 0.45), "· · ·", HORIZONTAL_ALIGNMENT_LEFT, -1, fs(18), Color(INK, 0.22))


## One evening as a small photo of one of her places, its title under it.
func _paint_photo(c: Pin, hs: Vector2, n: int, title: String, tex: Texture2D) -> void:
	var lift := Vector2(0, -3.0) if c.lit() else Vector2.ZERO
	var r := Rect2(-hs + lift, hs * 2.0)
	c.draw_rect(Rect2(r.position + Vector2(2, 4), r.size), Color(0, 0, 0, 0.25))
	c.draw_rect(r, Color("#fffdf7"))
	var img := Rect2(r.position + Vector2(4, 4), Vector2(r.size.x - 8.0, r.size.y * 0.56))
	_cover(c, tex, img)
	var cap := img.end.y + 2.0
	var w := r.size.x - 8.0
	var z := fs(15)
	var lines: Array = [title]
	if f_hand.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x > w and title.contains(" "):
		var cut := title.rfind(" ", title.length() / 2 + 2)
		if cut <= 0:
			cut = title.find(" ")
		lines = [title.substr(0, cut), title.substr(cut + 1)]
	for i in lines.size():
		var lz := fit(f_hand, String(lines[i]), z, w, 10)
		c.draw_string(f_hand, Vector2(r.position.x + 4.0, cap + f_hand.get_ascent(lz) + i * f_hand.get_height(lz) * 0.82), String(lines[i]), HORIZONTAL_ALIGNMENT_CENTER, w, lz, INK)
	c.draw_string(f_body, Vector2(img.position.x + 4.0, img.position.y + 14.0), str(n), HORIZONTAL_ALIGNMENT_LEFT, -1, fs(11), Color("#fff6f0"))
	if c.lit():
		c.draw_rect(r.grow(2.0), Color("#e8b45a"), false, 2.5)


func _paint_blank_photo(c: Control, tilt: float) -> void:
	c.draw_set_transform(c.size * 0.5, tilt, Vector2.ONE)
	var r := Rect2(-c.size * 0.5, c.size)
	c.draw_rect(r, Color(CARD, 0.35))
	c.draw_rect(r, Color(INK, 0.18), false, 1.0)
	c.draw_string(f_hand, Vector2(r.position.x, r.position.y + r.size.y * 0.42), "· · ·", HORIZONTAL_ALIGNMENT_CENTER, r.size.x, fs(18), Color(INK, 0.25))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A pink-pen word (the turn-back control), underlined under the pointer.
func _paint_pen(c: Pin, hs: Vector2, t: String) -> void:
	var z := fit(f_hand, t, fs(22), hs.x * 2.0, 14)
	var tw := f_hand.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x
	var x := hs.x - tw
	c.draw_string(f_hand, Vector2(x, f_hand.get_ascent(z) * 0.45), t, HORIZONTAL_ALIGNMENT_LEFT, -1, z, ROSE)
	if c.lit():
		c.draw_line(Vector2(x, 10.0), Vector2(hs.x, 9.0), ROSE, 2.0, true)
