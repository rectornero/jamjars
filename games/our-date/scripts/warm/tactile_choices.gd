extends VBoxContainer
## Tactile choices: each option is a paper card under the lamp.
## tap = click it; hold = press and hold until the ring fills; drag = slide the heart closer.
## Gated options show a wax seal and their condition in handwriting.
## API: setup(fonts, reduced, font_scale), show_options(opts, on_pick, txt), clear(), kind_for(text).

signal warmth(level: float)
signal hover_option(o)

const C_NIGHT := Color("#22152f")
const C_PLUM := Color("#3a2450")
const C_PAPER := Color("#f5e9d4")
const C_INK := Color("#2b1d2e")
const C_ROSE := Color("#e46b8a")
const C_GOLD := Color("#e8b45a")
const C_SOFT := Color("#cdb8de")
const C_LAMP := Color("#ffd9a0")
const C_AMBER := Color("#f2a65a")
const C_BLUSH := Color("#ff8fa3")
const CARD_W := 600.0

var _fonts := {}
var _reduced := false
var _fs: Callable = func(x: int) -> int: return x
var _on_pick: Callable
var _txt: Callable = func(s: String) -> String: return s
var _cards: Array = []
var _picked := false
var _last_warm := 0.0


func setup(fonts: Dictionary, reduced: bool, font_scale: Callable) -> void:
	_fonts = fonts.duplicate()
	for k in {"body": "Nunito", "hand": "Caveat", "title": "Cinzel"}:
		if not (_fonts.get(k) is Font):
			var path := "res://assets/fonts/%s.ttf" % {"body": "Nunito", "hand": "Caveat", "title": "Cinzel"}[k]
			_fonts[k] = load(path) if ResourceLoader.exists(path) else ThemeDB.fallback_font
	_reduced = reduced
	if font_scale.is_valid():
		_fs = font_scale
	add_theme_constant_override("separation", 12)


func show_options(opts: Array, on_pick: Callable, txt: Callable) -> void:
	clear()
	if _fonts.is_empty():
		setup({}, _reduced, _fs)
	_on_pick = on_pick
	if txt.is_valid():
		_txt = txt
	_picked = false
	for i in opts.size():
		var c := _Card.new()
		c.configure(self, opts[i], i)
		add_child(c)
		_cards.append(c)


func clear() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	_cards.clear()
	if _last_warm > 0.0:
		_last_warm = 0.0
		warmth.emit(0.0)


static func kind_for(text: String) -> String:
	var t := " " + text.to_lower() + " "
	# what you say aloud ('...') doesn't decide the gesture, only what you do
	var said := RegEx.new()
	said.compile("\\s'.*'(?=[\\s.,!?])")
	t = said.sub(t, " ", true) + " "
	var hold := RegEx.new()
	hold.compile("\\b((his|her|your|their|my) hands?|hold(ing)?|hug(s|ging)?|kiss(es|ing)?|lean(s|ing)?|pull(s|ing)?|embrace|cuddle|rest your (head|chin)|take (his|her|their)|squeeze|lace your fingers|your arms?|wrap)\\b")
	if hold.search(t):
		return "hold"
	var drag := RegEx.new()
	drag.compile("\\b(closer|steps?|sit|shuffle|scoot|come here|up onto|budge up|move over|next to|beside (him|her|them))\\b")
	if drag.search(t):
		return "drag"
	return "tap"


func _process(_d: float) -> void:
	var w := 0.0
	for c in _cards:
		if is_instance_valid(c):
			w = maxf(w, c.p)
	if w > 0.0 or _last_warm > 0.0:
		_last_warm = w
		warmth.emit(w)


func _unhandled_input(ev: InputEvent) -> void:
	if not is_visible_in_tree() or _cards.is_empty() or _picked:
		return
	if ev is InputEventKey and not ev.echo:
		var k: int = ev.keycode
		var n := -1
		if k >= KEY_1 and k <= KEY_9:
			n = k - KEY_1
		elif k >= KEY_KP_1 and k <= KEY_KP_9:
			n = k - KEY_KP_1
		if n < 0 or n >= _cards.size():
			return
		var c = _cards[n]
		if ev.pressed:
			c.grab_focus()
			c.key_down()
		else:
			c.key_up()
		get_viewport().set_input_as_handled()


func _hovered(c) -> void:
	hover_option.emit(c.o)


func _card_done(c) -> void:
	if _picked:
		return
	_picked = true
	if _on_pick.is_valid():
		_on_pick.call(c.o)


# ---------------------------------------------------------------- one card
class _Card extends Control:
	signal pressed
	const L := 46.0       # left margin (number + rule)
	const RZ := 168.0     # right zone for hint + widget
	const PAD := 18.0
	const TRACK := 96.0

	var box
	var o: Array
	var idx := 0
	var kind := "tap"
	var text := ""
	var gate := ""
	var locked := false
	var unlocked := false
	var f_body: Font
	var f_hand: Font
	var s_body := 21
	var s_hand := 24
	var s_small := 19
	var reduced := false
	var hold_time := 1.1
	var text_h := 0.0

	var p := 0.0
	var holding := false
	var dragging := false
	var key_held := false
	var drag_x0 := 0.0
	var hovered := false
	var hover_t := 0.0
	var tilt := 0.0
	var done := false
	var pop_t := 0.0
	var pop_dur := 0.42
	var fired := false
	var clock := 0.0
	var _seed := 0
	var _xf := Transform2D.IDENTITY

	func configure(b, opt: Array, i: int) -> void:
		box = b
		o = opt
		idx = i
		reduced = b._reduced
		hold_time = 0.6 if reduced else 1.1
		pop_dur = 0.18 if reduced else 0.42
		f_body = b._fonts["body"]
		f_hand = b._fonts["hand"]
		s_body = int(b._fs.call(21))
		s_hand = int(b._fs.call(25))
		s_small = int(b._fs.call(19))
		text = str(b._txt.call(str(opt[0])))
		kind = b.kind_for(str(opt[0]))
		if opt.size() > 3 and opt[3] is Dictionary:
			var g: Dictionary = opt[3]
			if g.has("feel") and str(g.feel) in ["tap", "hold", "drag"]:
				kind = str(g.feel)  # the writer's own word wins over the guess
			if g.has("gate") or g.has("met"):
				gate = str(b._txt.call(str(g.get("gate", ""))))
				locked = not bool(g.get("met", false))
				unlocked = not locked
		pressed.connect(_pressed_now)
		_seed = hash(text) ^ (i * 7919)
		var rng := RandomNumberGenerator.new()
		rng.seed = _seed
		tilt = 0.0 if reduced else rng.randf_range(-1.0, 1.0)
		var tw := CARD_W - L - RZ
		text_h = f_body.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, tw, s_body).y
		var h := text_h + PAD * 2.0
		if locked:
			h += f_hand.get_height(s_small) + 2.0
		h = maxf(h, 84.0 if kind != "tap" or locked else 70.0)
		custom_minimum_size = Vector2(CARD_W, ceil(h))
		size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		focus_mode = Control.FOCUS_ALL
		mouse_default_cursor_shape = Control.CURSOR_ARROW if locked else Control.CURSOR_POINTING_HAND
		if locked:
			tooltip_text = "Not yet: " + gate
		mouse_entered.connect(_on_enter)
		mouse_exited.connect(_on_exit)
		focus_entered.connect(_on_focus)
		focus_exited.connect(key_up)

	## Same name as Button's signal, so tests and scripts can pick a card with emit_signal("pressed").
	func _pressed_now() -> void:
		if locked or done or box._picked:
			return
		done = true
		p = 1.0
		box._card_done(self)

	func _on_enter() -> void:
		hovered = true
		box._hovered(self)

	func _on_exit() -> void:
		hovered = false

	func _on_focus() -> void:
		box._hovered(self)

	# ---- input
	func key_down() -> void:
		if locked or done or box._picked:
			return
		if kind == "tap":
			_complete()
		else:
			key_held = true

	func key_up() -> void:
		key_held = false

	func _gui_input(ev: InputEvent) -> void:
		if locked or done:
			return
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
			if ev.pressed:
				if kind == "tap":
					_complete()
				elif kind == "hold":
					holding = true
				else:
					dragging = true
					drag_x0 = ev.position.x - p * TRACK
			else:
				holding = false
				dragging = false
			accept_event()
		elif ev is InputEventMouseMotion and dragging:
			p = clampf((ev.position.x - drag_x0) / TRACK, 0.0, 1.0)
			accept_event()
		elif ev is InputEventKey and not ev.echo and (ev.keycode == KEY_SPACE or ev.keycode == KEY_ENTER or ev.keycode == KEY_KP_ENTER):
			if ev.pressed:
				key_down()
			else:
				key_up()
			accept_event()

	func _complete() -> void:
		if done or box._picked:
			return
		done = true
		p = 1.0
		holding = false
		dragging = false
		key_held = false
		pop_t = 0.0

	func _process(delta: float) -> void:
		clock += delta
		var want := 1.0 if (hovered or has_focus()) and not locked else 0.0
		hover_t = move_toward(hover_t, want, delta * 6.0)
		if done:
			pop_t += delta
			if pop_t >= pop_dur and not fired:
				fired = true
				box._card_done(self)
			queue_redraw()
			return
		if kind == "hold":
			if holding or key_held:
				p += delta / hold_time
			else:
				p = move_toward(p, 0.0, delta * 2.2)
		elif kind == "drag":
			if key_held:
				p += delta / hold_time
			elif not dragging:
				p = lerpf(p, 0.0, 1.0 - exp(-12.0 * delta))
				if p < 0.003:
					p = 0.0
		if p >= 1.0:
			_complete()
		queue_redraw()

	# ---- drawing helpers
	static func heart_pts(c: Vector2, s: float) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i in 28:
			var t := TAU * i / 28.0
			var x := 16.0 * pow(sin(t), 3)
			var y := -(13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t))
			pts.append(c + Vector2(x, y + 2.0) * (s / 16.0))
		return pts

	static func ellipse(c: Vector2, rx: float, ry: float, rot := 0.0, n := 18) -> PackedVector2Array:
		var pts := PackedVector2Array()
		for i in n:
			var t := TAU * i / n
			pts.append(c + Vector2(cos(t) * rx, sin(t) * ry).rotated(rot))
		return pts

	func _jit(i: int) -> float:
		var rng := RandomNumberGenerator.new()
		rng.seed = _seed + i * 31
		return rng.randf_range(-1.6, 1.6)

	func _paper_poly(w: float, h: float) -> PackedVector2Array:
		return PackedVector2Array([
			Vector2(_jit(1), _jit(2)), Vector2(w * 0.5, _jit(3) * 0.6), Vector2(w + _jit(4), _jit(5)),
			Vector2(w + _jit(6) * 0.6, h * 0.5), Vector2(w + _jit(7), h + _jit(8)),
			Vector2(w * 0.5, h + _jit(9) * 0.6), Vector2(_jit(10), h + _jit(11)), Vector2(_jit(12) * 0.6, h * 0.5)])

	func _draw() -> void:
		var w := size.x
		var h := size.y
		var lift := 0.0 if locked else hover_t * 4.0 + p * 2.0
		var ang := tilt
		if not reduced and (holding or key_held or dragging) and not done:
			ang += sin(clock * 26.0) * 0.35 * p
		if not reduced and done:
			ang *= maxf(0.0, 1.0 - pop_t / pop_dur)
		var pivot := Vector2(w * 0.5, h * 0.5)
		var xf := Transform2D(deg_to_rad(ang), pivot + Vector2(0, -lift)) * Transform2D(0.0, -pivot)
		# shadow
		draw_set_transform_matrix(Transform2D(deg_to_rad(ang), pivot + Vector2(3, 5 + lift * 0.6)) * Transform2D(0.0, -pivot))
		var poly := _paper_poly(w, h)
		draw_colored_polygon(poly, Color(0.05, 0.02, 0.08, 0.32 + hover_t * 0.12))
		_xf = xf
		draw_set_transform_matrix(xf)
		# warm glow behind the card while held
		var heat := maxf(p, hover_t * 0.35)
		if heat > 0.01 and not locked:
			for g in 3:
				var e := 3.0 + g * 3.0
				var gp := PackedVector2Array()
				for v in poly:
					gp.append(v + (v - pivot).normalized() * e)
				draw_colored_polygon(gp, Color(C_AMBER.lerp(C_BLUSH, p), 0.10 * heat))
		# paper with lamp light from the upper left
		var paper := C_PAPER
		var lamp := C_PAPER.lerp(C_LAMP, 0.45 + 0.25 * hover_t)
		var shade := C_PAPER.darkened(0.06)
		if locked:
			paper = Color("#cfc2b8")
			lamp = Color("#d8c9b8")
			shade = Color("#b9aaa6")
		var cols := PackedColorArray([lamp, paper.lerp(lamp, 0.5), paper, paper, shade, paper, paper.lerp(lamp, 0.3), lamp.lerp(paper, 0.3)])
		draw_polygon(poly, cols)
		# edge
		var edge := C_AMBER if not locked else Color(0.45, 0.36, 0.42)
		var ea := 0.25 + 0.65 * hover_t if not locked else 0.35
		var closed := poly.duplicate()
		closed.append(poly[0])
		draw_polyline(closed, Color(edge, ea), 1.5 + hover_t, true)
		if p > 0.0 and not locked:
			draw_polyline(closed, Color(C_ROSE, 0.6 * p), 2.5, true)
		# margin: number + rule
		var ink := C_INK if not locked else Color(C_INK, 0.55)
		draw_line(Vector2(L - 8, 8), Vector2(L - 8, h - 8), Color(C_ROSE, 0.35 if not locked else 0.2), 1.5)
		draw_string(f_hand, Vector2(4, h * 0.5 + f_hand.get_ascent(s_hand) * 0.38), str(idx + 1), HORIZONTAL_ALIGNMENT_CENTER, L - 14, s_hand, Color(C_ROSE.darkened(0.15), 0.85 if not locked else 0.4))
		# body text
		var tw := w - L - RZ
		var ty := PAD + f_body.get_ascent(s_body)
		if not locked and text_h + PAD * 2.0 < h:
			ty += (h - text_h - PAD * 2.0) * 0.5
		draw_multiline_string(f_body, Vector2(L + 4, ty), text, HORIZONTAL_ALIGNMENT_LEFT, tw, s_body, -1, ink)
		# right zone
		var cx := w - 44.0
		var cy := h * 0.5
		if locked:
			draw_string(f_hand, Vector2(L + 4, PAD + text_h + f_hand.get_ascent(s_small) + 2.0), "not yet — " + gate, HORIZONTAL_ALIGNMENT_LEFT, tw + 40, s_small, Color("#7a3550", 0.95))
			_draw_seal(Vector2(cx, cy))
			_hint("sealed", cx - 38, cy, Color(C_INK, 0.45))
		elif kind == "hold":
			_draw_hold(Vector2(cx, cy))
			_hint("hold", cx - 40, cy, Color(C_ROSE.darkened(0.2), 0.9))
		elif kind == "drag":
			_draw_drag(w, h)
		else:
			_hint("choose", cx + 26, cy, Color(C_ROSE.darkened(0.2), 0.55 + 0.4 * hover_t))
		if unlocked:
			_draw_ribbon(w)
		if done:
			_draw_pop(_widget_center(w, h))
		draw_set_transform_matrix(Transform2D.IDENTITY)

	func _hint(s: String, right_x: float, cy: float, col: Color) -> void:
		var tw := 120.0
		draw_string(f_hand, Vector2(right_x - tw, cy + f_hand.get_ascent(s_hand) * 0.35), s, HORIZONTAL_ALIGNMENT_RIGHT, tw, s_hand, col)

	func _widget_center(w: float, h: float) -> Vector2:
		if kind == "drag":
			return Vector2(w - 40.0, h * 0.5 + 12.0)
		if kind == "tap":
			return Vector2(w - 60.0, h * 0.5)
		return Vector2(w - 44.0, h * 0.5)

	func _draw_hold(c: Vector2) -> void:
		var r := 27.0
		draw_circle(c, r + 2, Color(C_LAMP, 0.35))
		draw_arc(c, r, 0, TAU, 40, Color(C_ROSE, 0.22), 3.0, true)
		if p > 0.0:
			draw_arc(c, r, -PI * 0.5, -PI * 0.5 + TAU * p, 48, C_ROSE.lerp(C_AMBER, p * 0.6), 4.5, true)
		var gap := lerpf(7.0, -1.0, ease(p, 0.6))
		draw_set_transform_matrix(_xf * Transform2D(0.0, Vector2(1.3, 1.3), 0.0, c) * Transform2D(0.0, -c))
		_hand(c + Vector2(-gap - 7.5, 2.0), 1.0, Color("#f3c8a4"))
		_hand(c + Vector2(gap + 7.5, 2.0), -1.0, Color("#e2a983"))
		draw_set_transform_matrix(_xf)
		if p > 0.6:
			var a := (p - 0.6) / 0.4
			draw_colored_polygon(heart_pts(c + Vector2(0, -15 - 3 * a), 4.0 + 2.0 * a), Color(C_ROSE, a))

	func _hand(c: Vector2, side: float, col: Color) -> void:
		# a hand seen from the side, reaching toward the middle; side = +1 reaches right
		var outline := Color(C_INK.lerp(C_ROSE, 0.3), 0.7)
		var cuff := C_SOFT.darkened(0.25) if side > 0 else C_ROSE.darkened(0.1)
		var back := c + Vector2(-8.0 * side, 0)
		draw_rect(Rect2(back.x - (3.5 if side > 0 else 0.0), back.y - 4.5, 3.5, 9.0), cuff)
		var palm := ellipse(c, 7.5, 5.2, 0.0, 20)
		draw_colored_polygon(palm, col)
		var cl := palm.duplicate(); cl.append(palm[0])
		draw_polyline(cl, outline, 1.0, true)
		var th := ellipse(c + Vector2(1.0 * side, -4.6), 3.4, 1.9, -0.5 * side, 12)
		draw_colored_polygon(th, col)
		var tl := th.duplicate(); tl.append(th[0])
		draw_polyline(tl, outline, 1.0, true)
		for k in 2:
			var fy := c.y - 0.5 + k * 2.6
			draw_line(Vector2(c.x + 2.5 * side, fy), Vector2(c.x + 6.0 * side, fy), Color(outline, 0.45), 1.0, true)

	func _draw_drag(w: float, h: float) -> void:
		var x0 := w - 40.0 - TRACK
		var x1 := w - 40.0
		var y := h * 0.5 + 12.0
		_hint("drag closer", x1 + 8.0, h * 0.5 - 14.0, Color(C_ROSE.darkened(0.2), 0.9))
		var dx := x0
		while dx < x1 - 10.0:
			draw_line(Vector2(dx, y), Vector2(minf(dx + 5.0, x1 - 10.0), y), Color(C_INK, 0.3), 1.5, true)
			dx += 9.0
		if p > 0.0:
			draw_line(Vector2(x0, y), Vector2(lerpf(x0, x1, p), y), Color(C_ROSE, 0.55), 2.5, true)
		# the other heart waiting at the end
		var target := heart_pts(Vector2(x1, y), 9.0)
		draw_colored_polygon(target, Color(C_BLUSH, 0.18 + 0.4 * p))
		var tl := target.duplicate(); tl.append(target[0])
		draw_polyline(tl, Color(C_ROSE.darkened(0.2), 0.8), 1.5, true)
		# token
		var tx := lerpf(x0, x1 - 14.0 * (1.0 - p), p)
		draw_colored_polygon(heart_pts(Vector2(tx + 1.5, y + 2.5), 10.0), Color(C_INK, 0.25))
		draw_colored_polygon(heart_pts(Vector2(tx, y), 10.0), C_ROSE.lerp(C_AMBER, p * 0.4))
		draw_circle(Vector2(tx - 3.5, y - 3.0), 2.0, Color(1, 1, 1, 0.55))

	func _draw_seal(c: Vector2) -> void:
		var pts := PackedVector2Array()
		for i in 22:
			var t := TAU * i / 22.0
			var r := 20.0 + 2.2 * sin(t * 5.0 + _seed % 7) + (1.5 if i % 3 == 0 else 0.0)
			pts.append(c + Vector2(cos(t), sin(t)) * r)
		draw_colored_polygon(pts, Color("#8e2f45"))
		draw_circle(c, 14.0, Color("#a63a54"))
		draw_arc(c, 14.0, 0, TAU, 32, Color("#6e2034"), 1.5, true)
		draw_circle(c + Vector2(-5, -6), 3.0, Color(1, 0.8, 0.8, 0.25))
		# keyhole pressed into the wax
		draw_circle(c + Vector2(0, -3), 3.6, Color("#5a1828"))
		draw_colored_polygon(PackedVector2Array([c + Vector2(-2.2, -1), c + Vector2(2.2, -1), c + Vector2(3.2, 7), c + Vector2(-3.2, 7)]), Color("#5a1828"))

	func _draw_ribbon(w: float) -> void:
		var x := L - 2.0
		var y := -7.0
		var rw := 78.0
		var rh := 20.0
		var pts := PackedVector2Array([Vector2(x, y), Vector2(x + rw, y), Vector2(x + rw - 7, y + rh * 0.5), Vector2(x + rw, y + rh), Vector2(x, y + rh), Vector2(x + 7, y + rh * 0.5)])
		draw_colored_polygon(pts, C_GOLD)
		var cl := pts.duplicate(); cl.append(pts[0])
		draw_polyline(cl, C_GOLD.darkened(0.3), 1.2, true)
		draw_string(f_hand, Vector2(x + 8, y + rh * 0.5 + f_hand.get_ascent(s_small - 2) * 0.36), "unlocked", HORIZONTAL_ALIGNMENT_CENTER, rw - 16, s_small - 2, C_INK)

	func _draw_pop(c: Vector2) -> void:
		var t := clampf(pop_t / pop_dur, 0.0, 1.0)
		var s := 8.0 + 14.0 * ease(t, 0.4)
		draw_colored_polygon(heart_pts(c, s), Color(C_ROSE, 1.0 - t * 0.85))
		if not reduced:
			for i in 5:
				var a := -PI * 0.5 + (i - 2) * 0.55
				var d := 10.0 + 30.0 * t
				draw_colored_polygon(heart_pts(c + Vector2(cos(a), sin(a)) * d, 3.5), Color(C_BLUSH if i % 2 else C_GOLD, 1.0 - t))
