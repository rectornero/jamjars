extends Control
## MARTIN — "Sure Things". Card night on the shore, no money ever.
## A 16-card deck (1-8 twice). Guess whether the next card is Higher or Lower
## (ties count as right). 10 guesses. Martin keeps the count for you.

signal finished(score: int)

var reduced := false
var who_name := "Martin"
var font_title: Font
var font_body: Font
var font_hand: Font

const C_NIGHT := Color("#22152f")
const C_PLUM := Color("#3a2450")
const C_PAPER := Color("#f5e9d4")
const C_INK := Color("#2b1d2e")
const C_ROSE := Color("#e46b8a")
const C_GOLD := Color("#e8b45a")
const C_SOFT := Color("#cdb8de")

const GUESSES := 10

const L_STAKES := "Stakes: loser makes breakfast. I don't bet on anything I can't eat."
const L_RIGHT := ["There it is. You counted. I watched you count.",
	"Good. That's not luck, that's arithmetic with nice eyes."]
const L_AGAINST_RIGHT := ["Forty percent. You're doing the forty percent again.",
	"That shouldn't have worked. Don't look at me like that."]
const L_CALLED := ["Mm. Called it.",
	"My father would've bought you a drink for that. Then taken your coat."]
const L_UNLUCKY := "Right call, wrong card. Sure things lose too. Rarely."
const L_END_HIGH := "You count like you grew up behind a table. I'll make the eggs."
const L_END_MID := "Close. I'll make the coffee, you make the rest. Fair odds."
const L_END_LOW := "You're making breakfast. I'll sit close and count the toast."

var rng := RandomNumberGenerator.new()
var deck: Array[int] = []
var pos := 0            # index of the face-up card
var guesses := 0
var right := 0
var busy := false
var phase := "title"    # title, play, results
var emitted := false

var fig: TextureRect
var tex_cache := {}
var cur_card: CardView
var next_card: CardView
var tally: TallyView
var btn_hi: Button
var btn_lo: Button
var btn_enough: Button
var btn_start: Button
var btn_done: Button
var line_label: Label
var progress_label: Label
var title_panel: Control
var results_panel: Control
var results_text: Label
var results_line: Label


class CardView extends Control:
	var value := 1
	var face_up := true
	var font: Font
	var accent := Color("#e46b8a")

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(16)
		sb.border_color = Color("#2b1d2e")
		sb.set_border_width_all(3)
		sb.shadow_color = Color(0, 0, 0, 0.35)
		sb.shadow_size = 8
		if face_up:
			sb.bg_color = Color("#f5e9d4")
			draw_style_box(sb, r)
			var ink := Color("#2b1d2e")
			var s := str(value)
			var big := 110
			var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, big).x
			draw_string(font, Vector2((size.x - w) * 0.5, size.y * 0.5 + big * 0.35), s, HORIZONTAL_ALIGNMENT_LEFT, -1, big, ink)
			draw_string(font, Vector2(14, 36), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, ink)
			_star(Vector2(size.x - 26, 26), 11.0, accent)
			_star(Vector2(26, size.y - 26), 11.0, accent)
			draw_string(font, Vector2(size.x - 14 - font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x, size.y - 14), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, ink)
		else:
			sb.bg_color = Color("#3a2450")
			sb.border_color = Color("#e8b45a")
			draw_style_box(sb, r)
			var inner := r.grow(-14)
			var sb2 := StyleBoxFlat.new()
			sb2.set_corner_radius_all(10)
			sb2.draw_center = false
			sb2.border_color = Color("#cdb8de")
			sb2.set_border_width_all(2)
			draw_style_box(sb2, inner)
			_star(size * 0.5, 30.0, Color("#e8b45a"))
			_star(size * 0.5 + Vector2(0, -60), 10.0, Color("#cdb8de"))
			_star(size * 0.5 + Vector2(0, 60), 10.0, Color("#cdb8de"))

	func _star(c: Vector2, rad: float, col: Color) -> void:
		var pts := PackedVector2Array()
		for i in 10:
			var a := -PI / 2.0 + i * PI / 5.0
			var rr := rad if i % 2 == 0 else rad * 0.45
			pts.append(c + Vector2(cos(a), sin(a)) * rr)
		draw_colored_polygon(pts, col)


class TallyView extends Control:
	var seen: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0]
	var current := 0
	var font: Font

	func _draw() -> void:
		var colw := size.x / 8.0
		for v in range(1, 9):
			var x := colw * (v - 1) + colw * 0.5
			var s := str(v)
			var col := Color("#e8b45a") if v == current else Color("#f5e9d4")
			var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
			draw_string(font, Vector2(x - w * 0.5, 24), s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, col)
			for k in 2:
				var c := Vector2(x, 50 + k * 30)
				if k < seen[v]:
					draw_line(c + Vector2(-9, -9), c + Vector2(9, 9), Color("#e46b8a"), 4.0)
					draw_line(c + Vector2(-9, 9), c + Vector2(9, -9), Color("#e46b8a"), 4.0)
				else:
					draw_arc(c, 9.0, 0.0, TAU, 20, Color("#cdb8de"), 2.0)


func _ready() -> void:
	rng.randomize()
	if font_title == null:
		font_title = ThemeDB.fallback_font
	if font_body == null:
		font_body = ThemeDB.fallback_font
	if font_hand == null:
		font_hand = font_body
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_deck()
	_build_ui()
	_show_title()


func _build_deck() -> void:
	deck.clear()
	for v in range(1, 9):
		deck.append(v)
		deck.append(v)
	for i in range(deck.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t := deck[i]
		deck[i] = deck[j]
		deck[j] = t


func _box(col: Color, radius: int = 18, border: Color = Color(0, 0, 0, 0), bw: int = 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(radius)
	if bw > 0:
		sb.border_color = border
		sb.set_border_width_all(bw)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb


func _panel(r: Rect2, col: Color, border: Color = C_GOLD, bw: int = 2) -> Panel:
	var p := Panel.new()
	p.position = r.position
	p.size = r.size
	p.add_theme_stylebox_override("panel", _box(col, 20, border, bw))
	add_child(p)
	return p


func _label(parent: Control, text: String, r: Rect2, f: Font, fs: int, col: Color, align: int = HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(r.size.x, 0)
	l.position = r.position
	l.size = r.size
	l.text = text
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func _button(parent: Control, text: String, r: Rect2, primary: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.position = r.position
	b.size = r.size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", font_body)
	b.add_theme_font_size_override("font_size", 22)
	var base := C_ROSE if primary else C_PLUM
	var fg := C_PAPER
	b.add_theme_stylebox_override("normal", _box(base, 14, C_GOLD, 2))
	b.add_theme_stylebox_override("hover", _box(base.lightened(0.15), 14, C_GOLD, 3))
	b.add_theme_stylebox_override("pressed", _box(base.darkened(0.2), 14, C_GOLD, 3))
	b.add_theme_stylebox_override("disabled", _box(base.darkened(0.45), 14, C_SOFT.darkened(0.4), 2))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_color_override("font_disabled_color", C_SOFT.darkened(0.2))
	parent.add_child(b)
	return b


func _build_ui() -> void:
	var bg := TextureRect.new()
	if ResourceLoader.exists("res://assets/bg/beach_night.jpg"):
		bg.texture = load("res://assets/bg/beach_night.jpg")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var dim := ColorRect.new()
	dim.color = Color(C_NIGHT, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)

	fig = TextureRect.new()
	fig.position = Vector2(30, 160)
	fig.size = Vector2(257, 560)
	fig.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fig.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fig)
	_set_mood("neutral")

	# header
	var head := _panel(Rect2(320, 20, 620, 84), Color(C_PLUM, 0.92))
	_label(head, "Sure Things", Rect2(20, 6, 300, 44), font_title, 32, C_GOLD)
	_label(head, "Loser makes breakfast. No money, ever.", Rect2(20, 46, 400, 30), font_body, 17, C_SOFT)
	progress_label = _label(head, "", Rect2(330, 10, 270, 64), font_body, 20, C_PAPER, HORIZONTAL_ALIGNMENT_RIGHT)

	# cards
	var table := _panel(Rect2(340, 124, 580, 360), Color(C_NIGHT, 0.75), C_SOFT, 2)
	table.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cur_card = CardView.new()
	cur_card.font = font_title
	cur_card.position = Vector2(400, 146)
	cur_card.size = Vector2(170, 236)
	cur_card.pivot_offset = cur_card.size * 0.5
	cur_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cur_card)
	next_card = CardView.new()
	next_card.font = font_title
	next_card.face_up = false
	next_card.position = Vector2(690, 146)
	next_card.size = Vector2(170, 236)
	next_card.pivot_offset = next_card.size * 0.5
	next_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(next_card)
	_label(self, "next?", Rect2(575, 240, 110, 40), font_hand, 24, C_SOFT, HORIZONTAL_ALIGNMENT_CENTER)

	btn_hi = _button(self, "Higher  (Up)", Rect2(380, 404, 230, 58), true)
	btn_lo = _button(self, "Lower  (Down)", Rect2(650, 404, 230, 58), true)
	btn_hi.pressed.connect(_guess.bind(true))
	btn_lo.pressed.connect(_guess.bind(false))

	# tally
	var tp := _panel(Rect2(964, 124, 290, 222), Color(C_PLUM, 0.92))
	_label(tp, "Martin's count", Rect2(10, 6, 270, 34), font_hand, 22, C_GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	tally = TallyView.new()
	tally.font = font_body
	tally.position = Vector2(12, 46)
	tally.size = Vector2(266, 120)
	tally.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tp.add_child(tally)
	_label(tp, "x = seen   o = still out there", Rect2(10, 150, 270, 28), font_body, 15, C_SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	_label(tp, "Ties count as right.", Rect2(10, 178, 270, 28), font_body, 15, C_SOFT, HORIZONTAL_ALIGNMENT_CENTER)

	# speech bubble
	var bub := _panel(Rect2(320, 500, 640, 190), Color(C_PAPER, 0.96), C_ROSE, 3)
	_label(bub, who_name, Rect2(22, 10, 300, 30), font_title, 22, C_ROSE)
	line_label = _label(bub, "", Rect2(22, 44, 596, 130), font_hand, 26, C_INK)
	line_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	btn_enough = _button(self, "That's enough", Rect2(1050, 30, 200, 50), false)
	btn_enough.pressed.connect(_on_enough)

	# title card
	title_panel = _overlay()
	var tc := _panel_in(title_panel, Rect2(300, 150, 680, 400))
	_label(tc, "Sure Things", Rect2(20, 20, 640, 60), font_title, 46, C_GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	_label(tc, "Card night on the shore with %s." % who_name, Rect2(20, 84, 640, 34), font_hand, 24, C_SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	_label(tc, "A card is face up. Guess if the next one is Higher or Lower (Up / Down keys work too). Ties count as right. Ten guesses. Watch his count.", Rect2(40, 126, 600, 100), font_body, 20, C_PAPER, HORIZONTAL_ALIGNMENT_CENTER)
	_label(tc, "Loser makes breakfast.", Rect2(20, 230, 640, 40), font_title, 26, C_ROSE, HORIZONTAL_ALIGNMENT_CENTER)
	btn_start = _button(tc, "Start", Rect2(240, 300, 200, 60), true)
	btn_start.pressed.connect(_start)

	# results
	results_panel = _overlay()
	results_panel.visible = false
	var rc := _panel_in(results_panel, Rect2(300, 140, 680, 420))
	_label(rc, "Cards down", Rect2(20, 20, 640, 56), font_title, 42, C_GOLD, HORIZONTAL_ALIGNMENT_CENTER)
	results_text = _label(rc, "", Rect2(40, 86, 600, 110), font_body, 24, C_PAPER, HORIZONTAL_ALIGNMENT_CENTER)
	results_line = _label(rc, "", Rect2(40, 200, 600, 100), font_hand, 26, C_SOFT, HORIZONTAL_ALIGNMENT_CENTER)
	btn_done = _button(rc, "Done", Rect2(240, 324, 200, 60), true)
	btn_done.pressed.connect(_done)

	move_child(btn_enough, get_child_count() - 1)


func _overlay() -> Control:
	var o := ColorRect.new()
	o.color = Color(C_NIGHT, 0.7)
	o.set_anchors_preset(Control.PRESET_FULL_RECT)
	o.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(o)
	return o


func _panel_in(parent: Control, r: Rect2) -> Panel:
	var p := Panel.new()
	p.position = r.position
	p.size = r.size
	p.add_theme_stylebox_override("panel", _box(C_PLUM, 24, C_GOLD, 3))
	parent.add_child(p)
	return p


func _set_mood(m: String) -> void:
	var path := "res://assets/figures/martin_%s.png" % m
	if not tex_cache.has(path):
		if ResourceLoader.exists(path):
			tex_cache[path] = load(path)
		else:
			tex_cache[path] = null
	var t: Texture2D = tex_cache[path]
	fig.texture = t


func _say(s: String) -> void:
	line_label.text = s


func _show_title() -> void:
	phase = "title"
	cur_card.value = deck[0]
	_refresh()
	_say(L_STAKES)
	_set_buttons(false)


func _start() -> void:
	if phase != "title":
		return
	phase = "play"
	title_panel.visible = false
	_set_buttons(true)
	_say(L_STAKES + " Your card's a %d. Higher or lower?" % deck[pos])
	_maybe_hint()


func _set_buttons(on: bool) -> void:
	btn_hi.disabled = not on
	btn_lo.disabled = not on


func _seen_counts() -> Array[int]:
	var c: Array[int] = [0, 0, 0, 0, 0, 0, 0, 0, 0]
	for i in range(0, pos + 1):
		c[deck[i]] += 1
	return c


## Returns [count_higher_or_equal, count_lower_or_equal, unseen_total] among unseen cards.
func _odds() -> Array[int]:
	var c := _seen_counts()
	var cur := deck[pos]
	var hi := 0
	var lo := 0
	var tot := 0
	for v in range(1, 9):
		var left := 2 - c[v]
		tot += left
		if v >= cur:
			hi += left
		if v <= cur:
			lo += left
	return [hi, lo, tot]


func _refresh() -> void:
	cur_card.value = deck[pos]
	cur_card.face_up = true
	cur_card.queue_redraw()
	next_card.face_up = false
	next_card.queue_redraw()
	tally.seen = _seen_counts()
	tally.current = deck[pos]
	tally.queue_redraw()
	progress_label.text = "Guess %d of %d\nRight: %d" % [min(guesses + 1, GUESSES), GUESSES, right]


func _maybe_hint() -> void:
	var c := _seen_counts()
	var cur := deck[pos]
	var o := _odds()
	if cur == 8 and c[8] == 2:
		_say("Sure thing: there are only two 8s and we've seen both. Go low.")
	elif cur == 1 and c[1] == 2:
		_say("Sure thing: both 1s are gone. Nothing's lower. Go high.")
	elif o[0] == o[2]:
		_say("Sure thing: every card left is a %d or better. Count the marks." % cur)
	elif o[1] == o[2]:
		_say("Sure thing: nothing above a %d left out there. I'd go low." % cur)
	elif guesses > 0 and guesses % 3 == 0:
		_say("%d of the %d left are this high or higher. I'm only saying." % [o[0], o[2]])


func _guess(higher: bool) -> void:
	if phase != "play" or busy or pos + 1 >= deck.size():
		return
	busy = true
	_set_buttons(false)
	var o := _odds()
	var cur := deck[pos]
	var nxt := deck[pos + 1]
	var ok := (higher and nxt >= cur) or ((not higher) and nxt <= cur)
	var mine := o[0] if higher else o[1]
	var theirs := o[1] if higher else o[0]
	var against := mine < theirs
	guesses += 1
	if ok:
		right += 1
	next_card.value = nxt
	if reduced:
		next_card.face_up = true
		next_card.queue_redraw()
		_react(ok, against)
		var tw := create_tween()
		tw.tween_interval(0.9)
		tw.tween_callback(_advance)
	else:
		var tw := create_tween()
		tw.tween_property(next_card, "scale:x", 0.0, 0.14)
		tw.tween_callback(func() -> void:
			next_card.face_up = true
			next_card.queue_redraw())
		tw.tween_property(next_card, "scale:x", 1.0, 0.14)
		tw.tween_callback(_react.bind(ok, against))
		tw.tween_interval(0.7)
		tw.tween_property(next_card, "position:x", cur_card.position.x, 0.2).set_trans(Tween.TRANS_SINE)
		tw.tween_callback(_advance)


func _react(ok: bool, against: bool) -> void:
	var pick := rng.randi_range(0, 1)
	if ok and not against:
		_set_mood("bright")
		_say(L_RIGHT[pick])
	elif ok and against:
		_set_mood("flustered")
		_say(L_AGAINST_RIGHT[pick])
	elif against:
		_set_mood("dozing")
		_say(L_CALLED[pick])
	else:
		_set_mood("neutral")
		_say(L_UNLUCKY)
	progress_label.text = "%s\n%d of %d so far" % ["Right!" if ok else "Not this time", right, guesses]


func _advance() -> void:
	next_card.position.x = 690
	pos += 1
	busy = false
	if phase != "play":
		return
	if guesses >= GUESSES or pos + 1 >= deck.size():
		_show_results()
		return
	_refresh()
	_set_buttons(true)
	_maybe_hint()


func _on_enough() -> void:
	if phase == "results":
		_done()
	else:
		_show_results()


func _score() -> int:
	if right >= 8:
		return 3
	if right >= 6:
		return 2
	if right >= 4:
		return 1
	return 0


func _show_results() -> void:
	if phase == "results":
		return
	phase = "results"
	title_panel.visible = false
	_set_buttons(false)
	results_panel.visible = true
	var breakfast := ""
	var line := ""
	if right >= 7:
		breakfast = "%s makes breakfast." % who_name
		line = L_END_HIGH
		_set_mood("bright")
	elif right >= 5:
		breakfast = "Breakfast is a split. Coffee's on him."
		line = L_END_MID
		_set_mood("neutral")
	else:
		breakfast = "You make breakfast. He'll help."
		line = L_END_LOW
		_set_mood("dozing")
	results_text.text = "Right guesses: %d of %d\n%s" % [right, guesses, breakfast]
	results_line.text = "\"%s\"" % line
	_say(line)


func _done() -> void:
	if emitted:
		return
	emitted = true
	finished.emit(_score())
	queue_free()


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	var k: Key = (event as InputEventKey).keycode
	if phase == "title" and (k == KEY_ENTER or k == KEY_SPACE or k == KEY_KP_ENTER):
		_start()
		get_viewport().set_input_as_handled()
	elif phase == "play" and k == KEY_UP:
		_guess(true)
		get_viewport().set_input_as_handled()
	elif phase == "play" and k == KEY_DOWN:
		_guess(false)
		get_viewport().set_input_as_handled()
	elif phase == "results" and (k == KEY_ENTER or k == KEY_SPACE or k == KEY_KP_ENTER):
		_done()
		get_viewport().set_input_as_handled()
