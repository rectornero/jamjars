extends Control
## One thing you can choose on the evening page, drawn as an object from that person's life:
## chalk on Clem's board, a tag on Delia's dock garden, a scorched page in Charlotte's spell room,
## a strip of wrap tape on Mara's training deck. Mouse, keyboard and number keys all work.
## Owner: the warm UI thread.

signal pressed
signal hover_changed(on: bool)

var kind := ""                 # go, help, rest, mini, night, wear, back, list
var key := ""                  # place id or outfit id
var title := ""
var over := ""                 # small word above the title ("HELP", "REST", ...)
var note := ""                 # small word after it ("favourite")
var card_a := ""               # what the card says while this is under the pointer
var card_b := ""
var voice := false             # card_a is the person speaking
var style := "chalk"           # chalk, tag, page, tape, burned, cloth, index, brass, chip, plain, spot
var tag_at := Vector2.INF      # spot: where its name tag sits (local), else under it
var quiet := false             # spot: its words are already written in the picture (no ring, no tag)
var pal: Dictionary = {}       # paper, ink, accent, dim, light
var f_main: Font
var f_small: Font
var size_main := 22
var size_small := 12
var tilt := 0.0
var blocked := false           # still focusable: choosing it only tells you why not
var lit := 0.0                 # 0..1 warm glow (the night, when it is open)
var boxed := false
var num := 0
var show_num := false
var string_to := Vector2.INF   # tags: where the string is tied, in this control's coordinates
var drift := Callable()        # optional: returns a Vector2 offset each frame (things that swing)
var contrast := false
var reduced := false
var thumb: Texture2D = null    # postcard: the place's painting (null: a sealed envelope, her plan)
var f_hand: Font = null        # postcard: the handwritten caption
var yours := false             # postcard: your sort of place (from your guest card), a pink pen star in its corner

var _h := 0.0
var _on := false
var _down := false
var _shake := 0.0
var _home := Vector2.INF
var _seed := 0


func _init() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func _ready() -> void:
	_seed = hash(kind + key + title) % 1000
	mouse_entered.connect(func(): _set_on(true))
	mouse_exited.connect(func():
		_down = false
		_set_on(has_focus()))
	focus_entered.connect(func(): _set_on(true))
	focus_exited.connect(func(): _set_on(false))


func c(k: String, fallback := "#ffffff") -> Color:
	return Color(String(pal.get(k, fallback)))


func _set_on(v: bool) -> void:
	if v == _on:
		return
	_on = v
	hover_changed.emit(v)


func is_on() -> bool:
	return _on


## Choose it (also what the number keys call).
func choose() -> void:
	if blocked:
		_shake = 1.0
	pressed.emit()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed:
			_down = true
		elif _down:
			_down = false
			if Rect2(Vector2.ZERO, size).has_point(e.position):
				choose()
		accept_event()
	elif e.is_action_pressed("ui_accept"):
		choose()
		accept_event()


func _process(delta: float) -> void:
	var target := 1.0 if _on else 0.0
	_h = target if reduced else lerpf(_h, target, clampf(delta * 9.0, 0.0, 1.0))
	_shake = maxf(0.0, _shake - delta * 2.6)
	if drift.is_valid():
		if _home == Vector2.INF:
			_home = position
		position = _home + (drift.call() as Vector2)
	queue_redraw()


## The smallest box the title fits in at its own size (the note is extra: it turns into a dot when there
## is no room for the word). The hub grows a slot to this when a name is long or the text is larger.
func wanted() -> Vector2:
	if style in ["spot", "postcard", "line"]:   # a thing in the picture / a postcard: as big as its slot
		return size
	var pad: float = {"chalk": 8.0, "tag": 24.0, "page": 12.0, "tape": 14.0, "burned": 14.0, "cloth": 14.0, "index": 14.0, "brass": 30.0,
		"chip": 12.0, "plain": 6.0}.get(style, 10.0)
	if style == "chalk" and boxed:
		pad = 14.0
	var w := f_main.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, size_main).x
	if over != "":
		w = maxf(w, f_small.get_string_size(over, HORIZONTAL_ALIGNMENT_LEFT, -1, size_small).x)
	var hh := f_main.get_height(size_main) + ((size_small + 3.0) if over != "" else 0.0)
	return Vector2(w + pad * 2.0 + 6.0, hh + 8.0)


func _fit(f: Font, s: String, want: int, room_w: float, least := 11) -> int:
	var sz := want
	while sz > least and f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > room_w:
		sz -= 1
	return sz


func _draw() -> void:
	var hs := size * 0.5
	var wob := 0.0 if reduced else sin(_shake * 22.0) * 0.035 * _shake
	draw_set_transform(hs, tilt + wob, Vector2.ONE)
	match style:
		"tag": _tag(hs)
		"page": _page(hs)
		"tape": _tape(hs)
		"burned": _burned(hs)
		"cloth": _cloth(hs)
		"index": _index(hs)
		"brass": _brass(hs)
		"chip": _chip(hs)
		"plain": _plain(hs)
		"spot": _spot(hs)
		"postcard": _postcard(hs)
		"line": _line_opt(hs)
		_: _chalk(hs)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Small word, title and note, left-aligned inside a box of half-size `hs` around the origin.
func _words(hs: Vector2, ink: Color, pad := 12.0, centre := false) -> void:
	var a := 0.5 if blocked else 1.0
	var w := hs.x * 2.0 - pad * 2.0
	var x := -hs.x + pad
	var has_over := over != ""
	var sz := _fit(f_main, title, size_main, w - (18.0 if show_num and num > 0 else 0.0))
	var room_h := hs.y * 2.0 + 6.0 - ((size_small + 3.0) if has_over else 0.0)
	while sz > 11 and f_main.get_height(sz) > room_h:
		sz -= 1
	var asc := f_main.get_ascent(sz)
	var body_h := f_main.get_height(sz) + ((size_small + 3.0) if has_over else 0.0)
	var y := -body_h * 0.5
	if has_over:
		draw_string(f_small, Vector2(x, y + f_small.get_ascent(size_small)), over, HORIZONTAL_ALIGNMENT_CENTER if centre else HORIZONTAL_ALIGNMENT_LEFT, w, size_small, Color(ink, 0.72 * a))
		y += size_small + 3.0
	draw_string(f_main, Vector2(x, y + asc), title, HORIZONTAL_ALIGNMENT_CENTER if centre else HORIZONTAL_ALIGNMENT_LEFT, w, sz, Color(ink, a))
	if note != "":
		var tw := f_main.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
		var nw := f_small.get_string_size(note, HORIZONTAL_ALIGNMENT_LEFT, -1, size_small).x
		if not centre and tw + 10.0 + nw <= w + 1.0:
			draw_string(f_small, Vector2(x + tw + 10.0, y + asc), note, HORIZONTAL_ALIGNMENT_LEFT, -1, size_small, Color(c("note", c("accent", "#e0a03a").to_html()), a))
		elif not centre:      # no room for the word: a small mark in the corner says the same
			draw_circle(Vector2(hs.x - pad - 2.0, -hs.y + pad * 0.5 + 6.0), 4.0, Color(c("note", c("accent", "#e0a03a").to_html()), a))
	if show_num and num > 0 and num <= 9:
		draw_string(f_small, Vector2(hs.x - pad - 8.0, -hs.y + size_small + 4.0), str(num), HORIZONTAL_ALIGNMENT_LEFT, -1, size_small, Color(ink, 0.55))


## Q5 (13 Dec, recommended A): every place is a painted postcard pinned on her board; her favourite has a heart.
func _postcard(hs: Vector2) -> void:
	var a := 0.55 if blocked else 1.0
	var lift := Vector2(0, -4.0 * _h)
	var r := Rect2(-hs + lift, hs * 2.0)
	draw_rect(Rect2(r.position + Vector2(3, 4 + 3.0 * _h), r.size), Color(0, 0, 0, 0.32))
	draw_rect(r, Color(Color("#fbf6ec"), a))
	var pad := 5.0
	var cap_h := clampf(r.size.y * 0.26, 18.0, 26.0)
	var f: Font = f_hand if f_hand else f_main
	var cap_w := r.size.x - pad * 2.0 - 16.0
	var cap_lines: Array = [title]
	var sz := _fit(f, title, int(cap_h * 0.86), cap_w, 11)
	if sz < 17 and title.contains(" "):   # a long name goes on two lines instead of shrinking past reading
		var mid := title.length() / 2
		var cut := title.rfind(" ", mid)
		var cut2 := title.find(" ", mid)
		if cut < 0 or (cut2 >= 0 and cut2 - mid < mid - cut):
			cut = cut2
		cap_lines = [title.substr(0, cut), title.substr(cut + 1)]
		sz = mini(_fit(f, cap_lines[0], int(cap_h * 0.86), cap_w, 11), _fit(f, cap_lines[1], int(cap_h * 0.86), cap_w, 11))
		cap_h = minf(f.get_height(sz) * 2.0 + 2.0, r.size.y * 0.5)
	var img := Rect2(r.position + Vector2(pad, pad), Vector2(r.size.x - pad * 2.0, r.size.y - pad * 2.0 - cap_h))
	if thumb:
		var ts := thumb.get_size()
		var want := img.size.x / img.size.y
		var src := Rect2(Vector2.ZERO, ts)
		if ts.x / ts.y > want:
			src.size.x = ts.y * want; src.position.x = (ts.x - src.size.x) * 0.5
		else:
			src.size.y = ts.x / want; src.position.y = (ts.y - src.size.y) * 0.45
		draw_texture_rect_region(thumb, img, src, Color(1, 1, 1, a))
	else:   # her plan: a sealed envelope, no peeking
		draw_rect(img, Color(Color("#f3d9c6"), a))
		var m := img.get_center()
		draw_line(img.position, m + Vector2(0, 4), Color("#c98a7a"), 2.0, true)
		draw_line(Vector2(img.end.x, img.position.y), m + Vector2(0, 4), Color("#c98a7a"), 2.0, true)
		draw_circle(m + Vector2(0, 6), 8.0, Color("#d0587a"))
	var lh := f.get_height(sz)
	for li in cap_lines.size():
		var yb := r.end.y - pad - 3.0 - (cap_lines.size() - 1 - li) * lh
		draw_string(f, Vector2(r.position.x + pad + 2.0, yb), String(cap_lines[li]), HORIZONTAL_ALIGNMENT_LEFT, cap_w, sz, Color(Color("#3a2a44"), a))
	if note == "favourite":
		draw_string(f, Vector2(r.end.x - pad - 15.0, r.end.y - pad - 3.0), "♥", HORIZONTAL_ALIGNMENT_LEFT, -1, int(minf(cap_h, 26.0) * 0.8), Color("#d0587a"))
	elif note != "":
		draw_circle(Vector2(r.end.x - pad - 7.0, r.end.y - cap_h * 0.5 - pad + 1.0), 4.0, Color("#d0587a"))
	if yours:   # drawn in pink pen over the picture's top-left corner, like a note somebody added
		_pen_star(r.position + Vector2(pad + 13.0, pad + 13.0), 10.0, a)
	draw_circle(Vector2(0, r.position.y + 3.0), 4.5, Color("#d0587a"))   # the pin
	draw_circle(Vector2(-1, r.position.y + 2.0), 1.6, Color(1, 1, 1, 0.7))
	if _h > 0.02:
		draw_rect(r.grow(2.0), Color(Color("#e8b45a"), 0.9 * _h), false, 2.5)
	_focus_ring(hs, Color("#e8b45a"))


## Q5 C: one place written on her note; a pen circle fills and the line is underlined under the pointer.
func _line_opt(hs: Vector2) -> void:
	var a := 0.55 if blocked else 1.0
	var ink := Color(Color("#3a2a44"), a)
	var pen := Color("#d0587a")
	var f: Font = f_hand if f_hand else f_main
	var sz := _fit(f, title, size_main, hs.x * 2.0 - (52.0 if kind == "go" else 0.0), 14)
	var base := f.get_ascent(sz) * 0.5 - 2.0
	if kind == "go":
		draw_arc(Vector2(-hs.x + 9.0, 0.0), 6.5, 0.3, TAU + 0.1, 18, Color(pen, a), 1.6, true)
		if _h > 0.05:
			draw_circle(Vector2(-hs.x + 9.0, 0.0), 4.5 * _h, Color(pen, a))
		draw_string(f, Vector2(-hs.x + 24.0, base), title, HORIZONTAL_ALIGNMENT_LEFT, hs.x * 2.0 - 52.0, sz, ink)
		var tw := f.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x
		if note == "favourite":
			draw_string(f, Vector2(-hs.x + 32.0 + tw, base), "♥", HORIZONTAL_ALIGNMENT_LEFT, -1, sz, pen)
		elif note != "":
			draw_string(f, Vector2(-hs.x + 32.0 + tw, base), "(" + note + ")", HORIZONTAL_ALIGNMENT_LEFT, -1, int(sz * 0.7), Color(pen, a))
		if _h > 0.02:
			draw_line(Vector2(-hs.x + 22.0, base + 6.0), Vector2(-hs.x + 22.0 + (tw + 6.0) * _h, base + 5.0), Color(pen, 0.9), 2.0, true)
	else:   # the swipe arrows of B
		draw_string(f, Vector2(-hs.x, base), title, HORIZONTAL_ALIGNMENT_CENTER, hs.x * 2.0, sz, Color(Color("#fbf3e4"), 0.75 + 0.25 * _h))
	_focus_ring(hs, pen)


func _focus_ring(hs: Vector2, colr: Color) -> void:
	if has_focus() or (contrast and _on):
		draw_rect(Rect2(-hs - Vector2(3, 3), hs * 2.0 + Vector2(6, 6)), colr, false, 2.0)


func _chalk(hs: Vector2) -> void:
	var chalk := c("ink", "#ece6da")
	if boxed:
		if lit > 0.01:
			draw_rect(Rect2(-hs, hs * 2.0), Color(c("light", "#e8a54b"), 0.10 + 0.14 * lit))
		var k := Color(chalk, 0.5 + 0.4 * maxf(_h, lit))
		draw_line(Vector2(-hs.x - 4, -hs.y), Vector2(hs.x + 3, -hs.y + 1), k, 2.0, true)
		draw_line(Vector2(hs.x, -hs.y - 3), Vector2(hs.x - 1, hs.y + 4), k, 2.0, true)
		draw_line(Vector2(hs.x + 4, hs.y), Vector2(-hs.x - 2, hs.y - 1), k, 2.0, true)
		draw_line(Vector2(-hs.x, hs.y + 3), Vector2(-hs.x + 1, -hs.y - 4), k, 2.0, true)
	_words(hs, chalk, 14.0 if boxed else 8.0)
	if _h > 0.02:   # a chalk underline that grows from the left
		var w := (hs.x * 2.0 - 16.0) * _h
		draw_line(Vector2(-hs.x + 8, hs.y - 4), Vector2(-hs.x + 8 + w, hs.y - 5), Color(c("accent", "#e8a54b"), 0.9), 2.0, true)
	_focus_ring(hs, Color(chalk, 0.8))


func _tag(hs: Vector2) -> void:
	var paper := c("paper", "#c9a878")
	if blocked:
		paper = paper.darkened(0.25)
	var lift := Vector2(0, -3.0 * _h)
	if string_to != Vector2.INF:
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_line(string_to, size * 0.5 + Vector2(-hs.x + 14, 0).rotated(tilt) + lift, Color(c("dim", "#8a7a66"), 0.9), 1.5, true)
		draw_set_transform(size * 0.5, tilt, Vector2.ONE)
	var pts := PackedVector2Array([Vector2(-hs.x + 16, -hs.y), Vector2(hs.x, -hs.y), Vector2(hs.x, hs.y), Vector2(-hs.x + 16, hs.y), Vector2(-hs.x, 0)])
	var sh := PackedVector2Array()
	var up := PackedVector2Array()
	for p in pts:
		sh.append(p + Vector2(2, 3 + 4.0 * _h))
		up.append(p + lift)
	draw_colored_polygon(sh, Color(0, 0, 0, 0.35))
	draw_colored_polygon(up, paper.lerp(c("light", "#f0934a"), 0.22 * lit))
	draw_circle(Vector2(-hs.x + 14, 0) + lift, 3.5, c("shadow", "#151923"))
	up.append(up[0])
	draw_polyline(up, Color(c("ink", "#3a2a20"), 0.35 + 0.5 * _h), 1.5, true)
	draw_set_transform(size * 0.5 + lift, tilt, Vector2.ONE)
	_words(Vector2(hs.x - 12, hs.y), c("ink", "#3a2a20"), 12.0)
	draw_set_transform(size * 0.5, tilt, Vector2.ONE)
	_focus_ring(hs, c("light", "#f0934a"))


func _page(hs: Vector2) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed + 7
	var paper := c("paper", "#e9dfc8")
	if blocked:
		paper = paper.darkened(0.22)
	var pts := PackedVector2Array()
	var burnt := PackedVector2Array()
	var n := 9
	for i in n + 1:       # top edge, left to right
		var f := float(i) / n
		var j := rng.randf_range(-2.0, 2.0)
		pts.append(Vector2(lerpf(-hs.x, hs.x, f), -hs.y + j))
	for i in n + 1:       # bottom edge, right to left, bitten by fire
		var f2 := float(i) / n
		var bite := rng.randf_range(0.0, 7.0) * (1.0 if i % 3 != 0 else 2.0)
		pts.append(Vector2(lerpf(hs.x, -hs.x, f2), hs.y - bite))
	for p in pts:
		burnt.append(p * Vector2(1.02, 1.0) + Vector2(0, 2.5))
	var lift := Vector2(0, -3.0 * _h)
	draw_set_transform(size * 0.5 + Vector2(3, 5 + 3.0 * _h), tilt, Vector2.ONE)
	draw_colored_polygon(pts, Color(0, 0, 0, 0.4))
	draw_set_transform(size * 0.5 + lift, tilt, Vector2.ONE)
	draw_colored_polygon(burnt, c("burn", "#3b2418"))
	draw_colored_polygon(pts, paper.lerp(c("light", "#ff9a4a"), 0.18 * lit))
	if _h > 0.02 or lit > 0.02:     # an ember runs along the burnt edge
		var e := maxf(_h, lit * 0.7)
		for i in n:
			draw_line(burnt[n + 1 + i], burnt[n + 2 + i], Color(c("accent", "#ff8a3a"), 0.85 * e), 2.0, true)
	_words(Vector2(hs.x, hs.y - 2), c("ink", "#2a2018"), 12.0)
	draw_set_transform(size * 0.5, tilt, Vector2.ONE)
	_focus_ring(hs, c("accent", "#ff8a3a"))


func _tape(hs: Vector2) -> void:
	var cloth := c("paper", "#e8e2d2")
	if blocked:
		cloth = cloth.darkened(0.3)
	var pts := PackedVector2Array()
	var teeth := 4
	pts.append(Vector2(-hs.x + 5, -hs.y))
	pts.append(Vector2(hs.x - 5, -hs.y))
	for i in teeth * 2 + 1:      # right end, torn
		pts.append(Vector2(hs.x - (5.0 if i % 2 == 0 else 0.0), lerpf(-hs.y, hs.y, float(i) / (teeth * 2))))
	pts.append(Vector2(-hs.x + 5, hs.y))
	for i in teeth * 2 + 1:      # left end, torn
		pts.append(Vector2(-hs.x + (5.0 if i % 2 == 0 else 0.0), lerpf(hs.y, -hs.y, float(i) / (teeth * 2))))
	var lift := Vector2(0, -2.0 * _h)
	draw_set_transform(size * 0.5 + Vector2(2, 3 + 3.0 * _h), tilt, Vector2.ONE)
	draw_colored_polygon(pts, Color(0, 0, 0, 0.38))
	draw_set_transform(size * 0.5 + lift, tilt, Vector2.ONE)
	draw_colored_polygon(pts, cloth.lerp(c("light", "#e8b45a"), 0.25 * lit))
	for i in 5:                  # the weave
		var yy := lerpf(-hs.y + 4, hs.y - 4, float(i) / 4.0)
		draw_line(Vector2(-hs.x + 8, yy), Vector2(hs.x - 8, yy), Color(0, 0, 0, 0.05), 1.0)
	_words(hs, c("ink", "#1f2925"), 14.0)
	if _h > 0.02:                # a marker stroke under it
		draw_line(Vector2(-hs.x + 12, hs.y - 5), Vector2(-hs.x + 12 + (hs.x * 2.0 - 24.0) * _h, hs.y - 5), Color(c("accent", "#6f9a5c"), 0.95), 3.0, true)
	draw_set_transform(size * 0.5, tilt, Vector2.ONE)
	_focus_ring(hs, c("light", "#e8b45a"))


## Wilhelm: a label burned into an offcut of oak. Straight edges, a joiner's inset line, an ember underline.
func _burned(hs: Vector2) -> void:
	var wood := c("paper", "#b48d62")
	if blocked:
		wood = wood.darkened(0.3)
	wood = wood.lerp(c("light", "#e09a3e"), 0.18 * lit)
	var lift := Vector2(0, -2.0 * _h)
	draw_set_transform(size * 0.5 + Vector2(3, 4 + 2.0 * _h), tilt, Vector2.ONE)
	draw_rect(Rect2(-hs, hs * 2.0), Color(0, 0, 0, 0.4))
	draw_set_transform(size * 0.5 + lift, tilt, Vector2.ONE)
	draw_rect(Rect2(-hs, hs * 2.0), wood)
	var rng := RandomNumberGenerator.new()
	rng.seed = _seed + 3
	for i in 4:      # the grain
		var yy := lerpf(-hs.y + 5, hs.y - 5, (i + 0.5) / 4.0) + rng.randf_range(-2.0, 2.0)
		draw_line(Vector2(-hs.x + 3, yy), Vector2(hs.x - 3, yy + rng.randf_range(-2.0, 2.0)), Color(0, 0, 0, 0.07), 1.0, true)
	draw_rect(Rect2(-hs + Vector2(4, 4), hs * 2.0 - Vector2(8, 8)), Color(c("ink", "#2a1a10"), 0.22), false, 1.0)
	draw_rect(Rect2(-hs, hs * 2.0), Color(0, 0, 0, 0.35), false, 1.0)
	if boxed and lit > 0.02:
		draw_rect(Rect2(-hs - Vector2(2, 2), hs * 2.0 + Vector2(4, 4)), Color(c("light", "#e09a3e"), 0.7 * lit), false, 2.0)
	_words(hs, c("ink", "#2a1a10"), 14.0)
	if _h > 0.02:    # the iron's line, still glowing
		draw_line(Vector2(-hs.x + 14, hs.y - 7), Vector2(-hs.x + 14 + (hs.x * 2.0 - 28.0) * _h, hs.y - 7), Color(c("accent", "#e09a3e"), 0.95), 2.0, true)
	draw_set_transform(size * 0.5, tilt, Vector2.ONE)
	_focus_ring(hs, c("light", "#e09a3e"))


## Martin: a square of altar linen with a stitched edge. The night's cloth carries a red ribbon.
func _cloth(hs: Vector2) -> void:
	var linen := c("paper", "#e8e1d0")
	if blocked:
		linen = linen.darkened(0.28)
	linen = linen.lerp(c("light", "#d9a441"), 0.16 * lit)
	var lift := Vector2(0, -2.0 * _h)
	draw_set_transform(size * 0.5 + Vector2(2, 4 + 2.0 * _h), tilt, Vector2.ONE)
	draw_rect(Rect2(-hs, hs * 2.0), Color(0, 0, 0, 0.38))
	draw_set_transform(size * 0.5 + lift, tilt, Vector2.ONE)
	var sag := PackedVector2Array()
	for i in 9:     # the bottom hem hangs a little
		var f := float(i) / 8.0
		sag.append(Vector2(lerpf(hs.x, -hs.x, f), hs.y + sin(f * PI) * 2.0))
	var shape := PackedVector2Array([-hs, Vector2(hs.x, -hs.y)])
	shape.append_array(sag)
	draw_colored_polygon(shape, linen)
	var st := c("accent", "#d9a441") if _h > 0.5 or lit > 0.5 else Color(c("ink", "#3a3530"), 0.45)
	var r := Rect2(-hs + Vector2(5, 5), hs * 2.0 - Vector2(10, 10))
	for e in [[r.position, Vector2(r.end.x, r.position.y)], [Vector2(r.end.x, r.position.y), r.end], [r.end, Vector2(r.position.x, r.end.y)], [Vector2(r.position.x, r.end.y), r.position]]:
		draw_dashed_line(e[0], e[1], st, 1.2, 4.0, false)
	if boxed:      # the one red ribbon in the room
		draw_colored_polygon(PackedVector2Array([Vector2(hs.x - 22, -hs.y), Vector2(hs.x - 10, -hs.y), Vector2(hs.x - 10, -hs.y + 22), Vector2(hs.x - 16, -hs.y + 16), Vector2(hs.x - 22, -hs.y + 22)]),
			c("ribbon", "#7a1f2b").lerp(c("light", "#d9a441"), 0.2 * lit))
	_words(Vector2(hs.x - (12.0 if boxed else 0.0), hs.y), c("ink", "#3a3530"), 14.0)
	draw_set_transform(size * 0.5, tilt, Vector2.ONE)
	_focus_ring(hs, c("accent", "#d9a441"))


## Matilda: an index card with a tab, ruled; the tab takes her tea colour when you point at it.
func _index(hs: Vector2) -> void:
	var paper := c("paper", "#f1ede4")
	if blocked:
		paper = paper.darkened(0.25)
	paper = paper.lerp(c("light", "#e8a860"), 0.16 * lit)
	var lift := Vector2(0, -2.0 * _h)
	var tab := Rect2(Vector2(-hs.x + 8, -hs.y - 8), Vector2(minf(64.0, hs.x * 0.6), 9))
	draw_set_transform(size * 0.5 + Vector2(2, 3 + 2.0 * _h), tilt, Vector2.ONE)
	draw_rect(Rect2(-hs, hs * 2.0), Color(0, 0, 0, 0.35))
	draw_set_transform(size * 0.5 + lift, tilt, Vector2.ONE)
	draw_rect(tab, c("accent", "#c97b4a").lerp(paper, 0.55 * (1.0 - maxf(_h, lit))))
	draw_rect(Rect2(-hs, hs * 2.0), paper)
	draw_line(Vector2(-hs.x, -hs.y + 7), Vector2(hs.x, -hs.y + 7), Color(c("pin", "#b33a3a"), 0.45), 1.0)
	for i in 2:
		var yy := -hs.y + 7 + (hs.y * 2.0 - 7) * (i + 1) / 3.0
		draw_line(Vector2(-hs.x + 2, yy), Vector2(hs.x - 2, yy), Color(0.3, 0.45, 0.65, 0.12), 1.0)
	if boxed and lit > 0.02:
		draw_rect(Rect2(-hs - Vector2(2, 2), hs * 2.0 + Vector2(4, 4)), Color(c("light", "#e8a860"), 0.8 * lit), false, 2.0)
	_words(Vector2(hs.x, hs.y - 1), c("ink", "#22252a"), 14.0)
	draw_set_transform(size * 0.5, tilt, Vector2.ONE)
	_focus_ring(hs, c("accent", "#c97b4a"))


## Aria: velvet with a thin brass rule, and a brass dot that fills when you point at it.
func _brass(hs: Vector2) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(c("velvet", "#2e1a2b").lerp(c("light", "#e8b07a"), 0.12 * lit), 0.93 if not blocked else 0.75)
	sb.set_corner_radius_all(4)
	sb.border_color = Color(c("brass", "#c49a52"), 0.55 + 0.45 * maxf(_h, lit))
	sb.set_border_width_all(2 if (contrast or has_focus() or (boxed and lit > 0.5)) else 1)
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 4
	sb.anti_aliasing = true
	var lift := Vector2(0, -1.5 * _h)
	draw_style_box(sb, Rect2(-hs + lift, hs * 2.0))
	var dot := Vector2(-hs.x + 16, lift.y)
	draw_arc(dot, 5.0, 0, TAU, 18, c("brass", "#c49a52"), 1.5, true)
	if _h > 0.02 or lit > 0.02:
		draw_circle(dot, 5.0 * maxf(_h, lit * 0.8), c("accent", "#d9757e") if lit > 0.5 else c("brass", "#c49a52"))
	draw_set_transform(size * 0.5 + lift + Vector2(14, 0), tilt, Vector2.ONE)
	_words(Vector2(hs.x - 14, hs.y), c("ink", "#f3e9d8"), 6.0)
	draw_set_transform(size * 0.5, tilt, Vector2.ONE)
	_focus_ring(hs, c("brass", "#c49a52"))


## A thing in the painted place (the screen is the place): nothing drawn on it at rest but a small
## soft mark, so it can be found; pointed at, its edge glows and its name hangs on a small tag.
func _spot(hs: Vector2) -> void:
	var glow := c("light", "#f0c27a")
	var ink := c("card_ink", "#f3e9d8")
	var a := 0.5 if blocked else 1.0
	var e := maxf(_h, lit * 0.6)
	if e > 0.02:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(glow, 0.07 * e)
		sb.set_corner_radius_all(10)
		sb.border_color = Color(glow, 0.85 * e * a)
		sb.set_border_width_all(2)
		sb.shadow_color = Color(glow, 0.35 * e)
		sb.shadow_size = int(10.0 * e)
		sb.anti_aliasing = true
		draw_style_box(sb, Rect2(-hs, hs * 2.0))
	if quiet:
		if show_num and num > 0 and num <= 9:
			draw_string(f_small, Vector2(hs.x - 14.0, -hs.y + size_small + 4.0), str(num), HORIZONTAL_ALIGNMENT_LEFT, -1, size_small, Color(ink, 0.9))
		if has_focus() or (contrast and _on):
			draw_rect(Rect2(-hs - Vector2(3, 3), hs * 2.0 + Vector2(6, 6)), Color(glow, 0.9), false, 2.0)
		return
	# the mark: a small ring at its top, breathing slowly
	var m := Vector2(0, -hs.y + 10.0)
	var br := 0.0 if reduced else 0.5 + 0.5 * sin(Time.get_ticks_msec() / 700.0 + _seed)
	draw_circle(m, 9.5, Color(0, 0, 0, 0.45 * (1.0 - _h)))
	draw_arc(m, 6.5 + br * 2.0, 0, TAU, 24, Color(glow, (0.7 + 0.3 * br) * a * (1.0 - 0.6 * _h)), 2.5, true)
	if lit > 0.3:
		draw_circle(m, 3.0, Color(c("accent", "#d9757e"), 0.9))
	if show_num and num > 0 and num <= 9:
		draw_string(f_small, m + Vector2(-4, 5), str(num), HORIZONTAL_ALIGNMENT_LEFT, -1, size_small, Color(ink, 0.9))
	# the name tag, while pointed at (or always when the keys are in use)
	if _h > 0.02 or show_num or has_focus():
		var tsz := f_main.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, size_main)
		var osz := Vector2.ZERO if over == "" else f_small.get_string_size(over, HORIZONTAL_ALIGNMENT_LEFT, -1, size_small)
		var w := maxf(tsz.x, osz.x) + 24.0
		var hh := f_main.get_height(size_main) + (size_small + 2.0 if over != "" else 0.0) + 10.0
		var at := (tag_at - hs) if tag_at != Vector2.INF else Vector2(0, hs.y + 6.0 + hh * 0.5)
		var r := Rect2(at - Vector2(w, hh) * 0.5, Vector2(w, hh))
		var gx := position.x + hs.x + r.position.x     # keep the tag on screen
		if gx < 6.0:
			r.position.x += 6.0 - gx
		elif gx + w > 1274.0:
			r.position.x -= gx + w - 1274.0
		var vis := maxf(_h, 0.85 if (show_num or has_focus()) else 0.0)
		var sb2 := StyleBoxFlat.new()
		sb2.bg_color = Color(c("card", "#1c1019"), 0.9 * vis)
		sb2.set_corner_radius_all(int(hh * 0.5))
		sb2.border_color = Color(glow, 0.6 * vis)
		sb2.set_border_width_all(1)
		sb2.anti_aliasing = true
		draw_style_box(sb2, r)
		var y := r.position.y + 5.0
		if over != "":
			draw_string(f_small, Vector2(r.position.x, y + f_small.get_ascent(size_small)), over, HORIZONTAL_ALIGNMENT_CENTER, w, size_small, Color(ink, 0.65 * vis * a))
			y += size_small + 2.0
		draw_string(f_main, Vector2(r.position.x, y + f_main.get_ascent(size_main)), title, HORIZONTAL_ALIGNMENT_CENTER, w, size_main, Color(ink, vis * a))
		if note != "":
			draw_string(f_small, Vector2(r.position.x, r.end.y + size_small + 2.0), note, HORIZONTAL_ALIGNMENT_CENTER, w, size_small, Color(c("note", "#e8c58a"), vis * a))
	if has_focus() or (contrast and _on):
		draw_rect(Rect2(-hs - Vector2(3, 3), hs * 2.0 + Vector2(6, 6)), Color(glow, 0.9), false, 2.0)


func _chip(hs: Vector2) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(c("shadow", "#0e0c0f"), 0.62 + 0.2 * _h)
	sb.set_corner_radius_all(int(hs.y))
	sb.border_color = Color(c("light", "#e8a54b"), 0.35 + 0.6 * maxf(_h, lit))
	sb.set_border_width_all(2 if (contrast or has_focus()) else 1)
	sb.anti_aliasing = true
	draw_style_box(sb, Rect2(-hs, hs * 2.0))
	_words(hs, c("chip_ink", "#efe6d6"), 12.0, true)


func _plain(hs: Vector2) -> void:
	_words(hs, c("chip_ink", "#efe6d6"), 6.0)
	var w := (hs.x * 2.0 - 12.0) * maxf(_h, 0.0)
	if w > 1.0:
		draw_line(Vector2(-hs.x + 6, hs.y - 5), Vector2(-hs.x + 6 + w, hs.y - 5), Color(c("light", "#e8a54b"), 0.9), 1.5, true)
	_focus_ring(hs, Color(c("chip_ink", "#efe6d6"), 0.8))


## A five-point star in pink pen on a cream dot, a little uneven, for your sort of place on her board.
func _pen_star(c: Vector2, rad: float, a: float) -> void:
	draw_circle(c, rad + 4.0, Color(Color("#fbf6ec"), 0.92 * a))
	var pts := PackedVector2Array()
	for i in 11:
		var ang := -PI / 2.0 + i * PI / 5.0 + 0.08
		var rr := rad if i % 2 == 0 else rad * 0.45
		pts.append(c + Vector2(cos(ang), sin(ang)) * rr * (1.0 + 0.06 * sin(i * 2.3)))
	draw_polyline(pts, Color(Color("#d0587a"), a), 2.2, true)
