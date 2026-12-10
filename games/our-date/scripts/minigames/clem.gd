extends Control
## CLEM - "Last Orders": pouring the crew's orders with Clem at the galley counter.
## Hold Space or the mouse to pour; let go when the drink reaches the chalk line. Over the rim is a spill.
## Clem calls each order and scores every pour on her chalkboard. Three nights take turns (play counter, local only).
## The spy wink: each night one order is an old back-rooms code (CODED). Clem's call owns up to it, and once it's served
## a little crossed-out sun appears beside it on the board. The masks are off: the code only ever means the drink now.

signal finished(score: int)

var reduced := false
var who_name := "Clem"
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
const C_SLATE := Color("#2f3a34")
const C_CHALK := Color("#eef0e6")
const C_ALE := Color("#d9922e")
const C_FOAM := Color("#fff4dc")
const C_WOOD := Color("#6b4128")

const CFG_PATH := "user://our_date_games.cfg"   # local only: play counter per game
const GLASS_POS := Vector2(470, 520)             # bottom centre of the glass
const GLASS_W := 130.0
const GLASS_H := 230.0
const WIN_PERFECT := 0.035                       # how close to the line, as a share of the glass
const WIN_GOOD := 0.09
const SPILL_AT := 1.04
const SLIDE := 0.9                               # seconds the served glass slides away

# Three nights. Each order: [who, what, target fill 0..1, Clem's call]. CODED[n] = the order that is an old code.
const CODED := [3, 6, 4]
const VARIANTS := [
	{"name": "A Quiet Night", "sub": "pour the crew's drinks with %s at the galley counter", "speed": 0.30,
	 "intro": "Six orders. Hold to pour, let go on the chalk line. Spill on my counter and you're on the board.",
	 "orders": [
		["Wilhelm", "a half of barley", 0.5, "Wilhelm says 'just a small one'. He means it. Half, to the line."],
		["Mara", "a full pint", 0.88, "Mara wants it full. Mara always wants it full."],
		["Charlotte", "a short lemonade", 0.4, "Charlotte. Lemonade. She'll say it's for a friend. It isn't."],
		["Martin", "three-quarters, no ice", 0.75, "No ice. ...In the back rooms that meant 'the stairs are watched'. Today it means Martin doesn't like ice. I checked."],
		["Laura", "a coffee, black", 0.66, "Laura wants coffee. Bad coffee. Her favourite kind."],
		["{name}", "one for you", 0.8, "And one for you. On the house. Minus the tax."]]},
	{"name": "The Rush", "sub": "the whole crew at once, and %s keeping score", "speed": 0.44,
	 "intro": "Everybody's in! Quick pours, eight of them. Don't look at the queue. Never look at the queue.",
	 "orders": [
		["Zephir", "a tall one", 0.9, "Zephir. Tall glass. He'll tell you it's for the view."],
		["Aria", "barley tea, half", 0.5, "Aria wants half and she'll say thank you three times."],
		["Matilda", "one finger, neat", 0.22, "Matilda: one finger. Not two. She'll know."],
		["Wilhelm", "chamomile, a small one", 0.45, "Wilhelm again. He's making tea for someone else. It's always for someone else."],
		["Mara", "a full pint", 0.88, "Mara. Full. She's watching. Pour like she's watching."],
		["Charlotte", "a lemonade", 0.6, "Charlotte. Lemonade. Still 'for a friend'."],
		["Laura", "coffee, stirred twice", 0.7, "Stirred twice. That was code for 'all clear', once. Laura knows. Laura's frowning. Laura just likes it stirred."],
		["{name}", "one for you", 0.8, "Last one's yours. You've earned it. I'll have half."]]},
	{"name": "Crew Specials", "sub": "everyone wants it their own way, and %s knows every way", "speed": 0.34,
	 "intro": "Specials night. Everyone's got their own line. I know all of them. Now you will too.",
	 "orders": [
		["Martin", "exactly three-quarters", 0.75, "Martin. Three-quarters. He says he's not counting. He's counting."],
		["Matilda", "one finger", 0.2, "Matilda. One finger, back to the wall, eye on the door."],
		["Wilhelm", "to the brim", 0.96, "Wilhelm wants it to the brim. Steady. He'd be so sorry if you spilt it."],
		["Aria", "half and a bit", 0.58, "Aria: half and a bit. The bit matters. She'll explain the bit."],
		["Captain Nero", "a small one, for the band", 0.35, "'For the band.' That used to mean 'report at closing'. Now it means the Captain's on duty and wants a small one. Small, then."],
		["{name}", "the house special", 0.7, "And the house special. For you. It's barley. It's always barley."]]},
]

const PERFECT_LINES := [
	"Right on the line! One mark. Two, actually. Show-off.",
	"Look at that. The back rooms would've hired you on the spot.",
	"Perfect pour. I'm writing it down. In chalk. Permanently.",
	"That's a pour. That's a proper pour. Don't let it go to your head.",
]
const GOOD_LINES := [
	"Near enough. I'd serve it. The cellist wouldn't.",
	"A touch off. Nobody'll notice. I noticed.",
	"That'll do. One mark. A small one.",
]
const LOW_LINES := [
	"That's a sip. That's a rumour of a drink.",
	"Short pour! They'll think we're rationing.",
	"Bit light. I'll top it up with a joke.",
]
const HIGH_LINES := [
	"Bit over. They'll have to drink it with their nose.",
	"Generous! Too generous. I'm docking you a mark for kindness.",
]
const SPILL_LINES := [
	"Spill! On my counter! ...Ha! You're on the board for that one.",
	"Oh, that's everywhere. That's a mark for the floor, not for you.",
	"Over the rim! Don't worry. The cloth's seen worse. The cloth's seen Mara.",
]
const STREAK_LINES := [
	"Three in a row! Are you sure you've never worked a bar?",
	"Look at you. If you ever get tired of the stars, there's a stool two flights down in Sonnet with your name on it.",
]

var state := "title"            # title, play, results
var variant := 0
var orders: Array = []
var speed := 0.3
var cur := 0                    # which order is on the counter
var level := 0.0                # fill of the current glass, 0..1 (1 = rim)
var holding := false
var cool := 0.0                 # served glass sliding away; input waits
var marks: Array[int] = []      # per served order: 0 miss, 1 good, 2 perfect
var points := 0
var streak := 0
var best_streak := 0
var mood := "neutral"
var mood_timer := 0.0
var line_timer := 0.0
var popups: Array = []          # [pos, text, color, age]
var hearts: Array = []          # [pos, vel, age, size]
var slide_level := 0.0          # the served glass, drawn sliding away
var slide_t := 0.0
var sway := 0.0
var done_emitted := false

var bg: TextureRect
var figure: TextureRect
var stage: Control
var bubble: PanelContainer
var bubble_label: Label
var title_panel: PanelContainer
var results_panel: PanelContainer
var enough_btn: Button
var hint_label: Label
var mood_tex := {}


func _f(f: Font) -> Font:
	return f if f != null else ThemeDB.fallback_font


func _box(col: Color, radius: int, border: Color = Color(0, 0, 0, 0), bw: int = 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(radius)
	if bw > 0:
		sb.border_color = border
		sb.set_border_width_all(bw)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	return sb


func _label(text: String, font: Font, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", _f(font))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _button(text: String, primary: bool) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", _f(font_body))
	b.add_theme_font_size_override("font_size", 22 if primary else 18)
	var base: Color = C_ROSE if primary else C_PLUM
	b.add_theme_stylebox_override("normal", _box(base, 14, C_GOLD, 2))
	b.add_theme_stylebox_override("hover", _box(base.lightened(0.12), 14, C_GOLD, 2))
	b.add_theme_stylebox_override("pressed", _box(base.darkened(0.15), 14, C_GOLD, 2))
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(k, C_PAPER)
	return b


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	for m in ["neutral", "bright", "dozing", "flustered"]:
		var p := "res://assets/figures/clem_%s.png" % m
		if ResourceLoader.exists(p):
			mood_tex[m] = load(p)
	_pick_variant()

	bg = TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists("res://assets/bg/galley.jpg"):
		bg.texture = load("res://assets/bg/galley.jpg")
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(C_NIGHT, 0.55)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	figure = TextureRect.new()
	figure.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	figure.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	figure.mouse_filter = Control.MOUSE_FILTER_IGNORE
	figure.size = Vector2(257, 560)
	figure.position = Vector2(900, 160)
	add_child(figure)
	_set_mood("neutral", 0.0)

	stage = Control.new()
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.draw.connect(_draw_stage)
	add_child(stage)

	var head := _label("Last Orders: %s" % VARIANTS[variant]["name"], font_title, 34, C_GOLD)
	head.position = Vector2(40, 24)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_child(head)
	var sub := _label(VARIANTS[variant]["sub"] % who_name, font_hand, 20, C_SOFT)
	sub.position = Vector2(42, 70)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_child(sub)

	hint_label = _label("Hold Space or the mouse to pour. Let go on the chalk line.", font_body, 17, Color(C_SOFT, 0.85))
	hint_label.position = Vector2(GLASS_POS.x - 330, 650)
	hint_label.size = Vector2(660, 30)
	hint_label.visible = false
	add_child(hint_label)

	bubble = PanelContainer.new()
	bubble.add_theme_stylebox_override("panel", _box(C_PAPER, 16, C_ROSE, 2))
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.position = Vector2(760, 80)
	bubble.custom_minimum_size = Vector2(380, 0)
	bubble_label = _label("", font_hand, 22, C_INK)
	bubble_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bubble_label.custom_minimum_size = Vector2(336, 0)
	bubble.add_child(bubble_label)
	bubble.visible = false
	add_child(bubble)

	enough_btn = _button("That's enough", false)
	enough_btn.position = Vector2(1080, 24)
	enough_btn.size = Vector2(170, 44)
	enough_btn.pressed.connect(_end_early)
	add_child(enough_btn)

	_build_title()


func _pick_variant() -> void:
	var cfg := ConfigFile.new()
	var plays := 0
	if cfg.load(CFG_PATH) == OK:
		plays = int(cfg.get_value("clem", "plays", 0))
	variant = posmod(plays, VARIANTS.size())
	orders = (VARIANTS[variant]["orders"] as Array).duplicate(true)
	speed = float(VARIANTS[variant]["speed"])


func _bump_plays() -> void:
	var cfg := ConfigFile.new()
	cfg.load(CFG_PATH)
	cfg.set_value("clem", "plays", int(cfg.get_value("clem", "plays", 0)) + 1)
	cfg.save(CFG_PATH)


func _build_title() -> void:
	title_panel = PanelContainer.new()
	var sb := _box(Color(C_PLUM, 0.95), 22, C_GOLD, 2)
	sb.content_margin_left = 40
	sb.content_margin_right = 40
	sb.content_margin_top = 30
	sb.content_margin_bottom = 30
	title_panel.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	title_panel.add_child(v)
	v.add_child(_label("Last Orders", font_title, 52, C_GOLD))
	v.add_child(_label("Tonight: %s, %d orders" % [VARIANTS[variant]["name"], orders.size()], font_hand, 28, C_SOFT))
	v.add_child(_label("Hold Space or the mouse to pour. Let go when it reaches the chalk line.\nOver the rim is a spill. One order tonight is an old code. Watch for it.", font_body, 20, C_PAPER))
	v.add_child(_label("(A different night at the counter each time you play.)", font_body, 15, Color(C_SOFT, 0.8)))
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	var start := _button("Start", true)
	start.custom_minimum_size = Vector2(180, 52)
	start.pressed.connect(_start)
	hb.add_child(start)
	v.add_child(hb)
	add_child(title_panel)
	title_panel.reset_size()
	title_panel.position = Vector2(GLASS_POS.x - title_panel.size.x / 2.0, 360 - title_panel.size.y / 2.0)


func _start() -> void:
	if state != "title":
		return
	state = "play"
	title_panel.queue_free()
	hint_label.visible = true
	cur = 0
	level = 0.0
	_say(VARIANTS[variant]["intro"], 3.4)
	_bump_plays()
	get_tree().create_timer(3.4).timeout.connect(_intro_done)


func _intro_done() -> void:
	if state == "play" and cur == 0 and level == 0.0 and not holding:
		_call_order()


func _call_order() -> void:
	if cur < orders.size():
		_say(String(orders[cur][3]), 3.0)


func _say(text: String, dur: float = 3.2) -> void:
	bubble_label.text = text
	bubble.visible = true
	bubble.reset_size()
	line_timer = dur


func _set_mood(m: String, hold: float) -> void:
	mood = m
	mood_timer = hold
	if mood_tex.has(m):
		figure.texture = mood_tex[m]
	elif mood_tex.has("neutral"):
		figure.texture = mood_tex["neutral"]


func _who(i: int) -> String:
	return String(orders[i][0]).replace("{name}", "You")


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press()
		else:
			_release()
		accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and not event.echo and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER):
		if event.pressed:
			if state == "title":
				_start()
			else:
				_press()
		else:
			_release()
		get_viewport().set_input_as_handled()


func _press() -> void:
	if state != "play" or cool > 0.0 or cur >= orders.size():
		return
	holding = true


func _release() -> void:
	if not holding:
		return
	holding = false
	if state == "play" and level > 0.0:
		_serve()


## Judge the glass on the counter and slide the next one in. Tests call this directly after setting `level`.
func _serve() -> void:
	if state != "play" or cur >= orders.size():
		return
	holding = false
	var target: float = float(orders[cur][2])
	var d := level - target
	var grade := 0
	var spilled := level >= SPILL_AT
	if not spilled:
		if absf(d) <= WIN_PERFECT:
			grade = 2
		elif absf(d) <= WIN_GOOD:
			grade = 1
	marks.append(grade)
	points += grade
	var pos := GLASS_POS + Vector2(190, -GLASS_H * 0.55)
	match grade:
		2:
			streak += 1
			best_streak = maxi(best_streak, streak)
			popups.append([pos, "On the line!", C_GOLD, 0.0])
			_burst(8)
			_set_mood("bright", 1.6)
			if streak == 3 or streak == 6:
				_say(STREAK_LINES[(streak / 3 - 1) % STREAK_LINES.size()], 2.8)
			else:
				_say(PERFECT_LINES[(marks.size() - 1) % PERFECT_LINES.size()], 2.4)
		1:
			streak = 0
			popups.append([pos, "Near enough", C_SOFT, 0.0])
			_set_mood("neutral", 1.0)
			_say(GOOD_LINES[(marks.size() - 1) % GOOD_LINES.size()], 2.4)
		_:
			streak = 0
			if spilled:
				popups.append([pos, "Spill!", C_ROSE, 0.0])
				_set_mood("flustered", 1.6)
				_say(SPILL_LINES[(marks.size() - 1) % SPILL_LINES.size()], 2.6)
			else:
				popups.append([pos, "Short" if d < 0.0 else "Over", C_ROSE, 0.0])
				_set_mood("flustered" if d > 0.0 else "neutral", 1.2)
				var pool: Array = LOW_LINES if d < 0.0 else HIGH_LINES
				_say(pool[(marks.size() - 1) % pool.size()], 2.4)
	slide_level = minf(level, 1.0)
	slide_t = SLIDE
	cool = SLIDE
	level = 0.0
	cur += 1
	if cur >= orders.size():
		get_tree().create_timer(1.1).timeout.connect(_show_results)


func _burst(n: int) -> void:
	if reduced:
		return
	for k in n:
		var a := randf_range(-PI * 0.9, -PI * 0.1)
		var o := GLASS_POS + Vector2(0, -GLASS_H)
		hearts.append([o, Vector2(cos(a), sin(a)) * randf_range(60, 140) + Vector2(0, -40), 0.0, randf_range(9, 15)])


func _process(delta: float) -> void:
	sway += delta
	if state == "play":
		if cool > 0.0:
			cool -= delta
			if cool <= 0.0 and cur < orders.size():
				_call_order()
		if holding and cur < orders.size():
			# the pour speeds up a little as the glass fills, like a tap opened all the way
			level += speed * delta * (0.8 + level * 0.6)
			if level >= SPILL_AT:
				_serve()
	if slide_t > 0.0:
		slide_t = maxf(0.0, slide_t - delta)
	if mood_timer > 0.0:
		mood_timer -= delta
		if mood_timer <= 0.0 and state != "results":
			_set_mood("bright" if streak >= 3 else "neutral", 0.0)
	if line_timer > 0.0:
		line_timer -= delta
		if line_timer <= 0.0 and state != "results":
			bubble.visible = false
	for p in popups:
		p[3] += delta
	popups = popups.filter(func(p): return p[3] < 0.9)
	for h in hearts:
		h[2] += delta
		h[0] += h[1] * delta
		h[1] *= 0.96
		h[1].y -= 30.0 * delta
	hearts = hearts.filter(func(h): return h[2] < 1.2)
	var off := 0.0 if reduced else sin(sway * 1.6) * 3.0
	figure.position = Vector2(900 + off, 160)
	stage.queue_redraw()


func _draw_heart(c: Vector2, s: float, col: Color) -> void:
	stage.draw_circle(c + Vector2(-s * 0.5, -s * 0.2), s * 0.55, col)
	stage.draw_circle(c + Vector2(s * 0.5, -s * 0.2), s * 0.55, col)
	stage.draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 1.02, 0.0), c + Vector2(s * 1.02, 0.0), c + Vector2(0, s * 1.15)]), col)


## A pint glass, slightly flared, filled to `fill` (0..1 of its height), with a chalk target line.
func _draw_glass(base: Vector2, fill: float, target: float, alpha: float, show_line: bool) -> void:
	var bw := GLASS_W * 0.78
	var tw := GLASS_W
	var p0 := base + Vector2(-bw / 2.0, 0)
	var p1 := base + Vector2(bw / 2.0, 0)
	var p2 := base + Vector2(tw / 2.0, -GLASS_H)
	var p3 := base + Vector2(-tw / 2.0, -GLASS_H)
	stage.draw_colored_polygon(PackedVector2Array([p0, p1, p2, p3]), Color(C_PAPER, 0.10 * alpha))
	var f := clampf(fill, 0.0, 1.0)
	if f > 0.0:
		var y := -GLASS_H * f
		var wl := lerpf(bw, tw, f)
		var q2 := base + Vector2(wl / 2.0, y)
		var q3 := base + Vector2(-wl / 2.0, y)
		stage.draw_colored_polygon(PackedVector2Array([p0, p1, q2, q3]), Color(C_ALE, 0.92 * alpha))
		var fh := minf(14.0, GLASS_H * f)
		var fw := lerpf(bw, tw, maxf(0.0, f - fh / GLASS_H))
		stage.draw_colored_polygon(PackedVector2Array([base + Vector2(-fw / 2.0, y + fh), base + Vector2(fw / 2.0, y + fh), q2, q3]), Color(C_FOAM, 0.95 * alpha))
		if not reduced:
			for k in 5:
				var bx := sin(sway * 2.0 + k * 1.7) * wl * 0.3
				var by := fposmod(sway * 40.0 + k * 37.0, GLASS_H * f * 0.8 + 1.0)
				stage.draw_circle(base + Vector2(bx, -by - 6.0), 2.0, Color(C_FOAM, 0.5 * alpha))
	stage.draw_polyline(PackedVector2Array([p3, p0, p1, p2]), Color(C_PAPER, 0.85 * alpha), 3.0, true)
	stage.draw_line(p3 + Vector2(10, 12), p0 + Vector2(10, -12), Color(C_PAPER, 0.35 * alpha), 4.0, true)
	if show_line:
		var ty := -GLASS_H * target
		var wt := lerpf(bw, tw, target)
		var a := base + Vector2(-wt / 2.0 - 16.0, ty)
		var b := base + Vector2(wt / 2.0 + 16.0, ty)
		var x := a.x
		while x < b.x:
			stage.draw_line(Vector2(x, a.y), Vector2(minf(x + 10.0, b.x), a.y), Color(C_CHALK, 0.95 * alpha), 3.0)
			x += 16.0
		stage.draw_string(_f(font_hand), b + Vector2(8, 7), "line", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(C_CHALK, alpha))


func _draw_stage() -> void:
	if state == "title":
		return
	var fb := _f(font_body)
	var fh := _f(font_hand)
	# the counter
	stage.draw_rect(Rect2(150, GLASS_POS.y, 700, 26), C_WOOD.lightened(0.15))
	stage.draw_rect(Rect2(150, GLASS_POS.y + 26, 700, 70), C_WOOD.darkened(0.25))
	stage.draw_line(Vector2(150, GLASS_POS.y), Vector2(850, GLASS_POS.y), C_GOLD.darkened(0.2), 2.0)
	# the tap
	var tap := GLASS_POS + Vector2(0, -GLASS_H - 30)
	stage.draw_rect(Rect2(tap + Vector2(-60, -40), Vector2(120, 16)), C_GOLD.darkened(0.3))
	stage.draw_rect(Rect2(tap + Vector2(-9, -26), Vector2(18, 26)), C_GOLD.darkened(0.1))
	stage.draw_rect(Rect2(tap + Vector2(-4, -80), Vector2(8, 44)), C_WOOD)
	stage.draw_circle(tap + Vector2(0, -84), 9, C_ROSE.darkened(0.2))
	if holding and state == "play" and cur < orders.size():
		var top := GLASS_POS.y - GLASS_H * clampf(level, 0.0, 1.0)
		var wob := 0.0 if reduced else sin(sway * 30.0) * 1.2
		stage.draw_line(tap + Vector2(wob, 0), Vector2(GLASS_POS.x + wob, top), Color(C_ALE, 0.95), 7.0, true)
	# the glass being poured, and the last one sliding off down the counter
	if state == "play" and cur < orders.size() and cool <= 0.0:
		_draw_glass(GLASS_POS, level, float(orders[cur][2]), 1.0, true)
		var label := "%s: %s" % [_who(cur), String(orders[cur][1])]
		var w := fh.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
		stage.draw_string(fh, Vector2(GLASS_POS.x - w / 2.0, GLASS_POS.y + 64), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, C_PAPER)
	if slide_t > 0.0:
		var k := 1.0 - slide_t / SLIDE
		var e := k * k
		_draw_glass(GLASS_POS + Vector2(e * 380.0, 0), slide_level, 0.0, 1.0 - k, false)
	# Clem's chalkboard: one row of marks per order, the night's tally
	var board := Rect2(40, 150, 210, 250)
	stage.draw_rect(board.grow(8), C_WOOD)
	stage.draw_rect(board, C_SLATE)
	stage.draw_string(fh, board.position + Vector2(14, 30), "Tonight", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, C_CHALK)
	for i in orders.size():
		var y := board.position.y + 56 + i * 24.0
		if y > board.end.y - 8:
			break
		var col := Color(C_CHALK, 0.95 if i < marks.size() else 0.4)
		stage.draw_string(fh, Vector2(board.position.x + 14, y + 6), _who(i), HORIZONTAL_ALIGNMENT_LEFT, 110, 19, col)
		if i < marks.size():
			if marks[i] == 0:
				stage.draw_line(Vector2(board.position.x + 140, y - 4), Vector2(board.position.x + 156, y + 6), C_CHALK, 2.0)
				stage.draw_line(Vector2(board.position.x + 156, y - 4), Vector2(board.position.x + 140, y + 6), C_CHALK, 2.0)
			for m in marks[i]:
				var mx := board.position.x + 140 + m * 12.0
				stage.draw_line(Vector2(mx, y - 6), Vector2(mx + 3, y + 8), C_CHALK, 2.5)
			if variant < CODED.size() and i == int(CODED[variant]):
				_crossed_sun(Vector2(board.position.x + 190, y))
		elif i == cur and state == "play":
			stage.draw_string(fh, Vector2(board.position.x + 140, y + 6), "<", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, C_GOLD)
	if state == "play" and streak >= 2:
		stage.draw_string(fb, Vector2(GLASS_POS.x + 120, GLASS_POS.y - GLASS_H), "On the line x%d" % streak, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, C_GOLD if streak >= 3 else C_SOFT)
	for p in popups:
		var age: float = p[3]
		var pp: Vector2 = p[0] + Vector2(0, -age * 40.0)
		var c2: Color = p[2]
		c2.a = clampf(1.0 - age / 0.9, 0.0, 1.0)
		var txt: String = p[1]
		var tw := fb.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
		stage.draw_string(fb, pp + Vector2(-tw / 2.0, 0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, c2)
	for h in hearts:
		var ha: float = h[2]
		_draw_heart(h[0], h[3], Color(C_ROSE, clampf(1.0 - ha / 1.2, 0.0, 1.0)))


func _score() -> int:
	if marks.is_empty():
		return 0
	var ratio := float(points) / float(2 * orders.size())
	var s := 0
	if ratio >= 0.75:
		s = 3
	elif ratio >= 0.5:
		s = 2
	elif ratio >= 0.2:
		s = 1
	# leaving early can't be "a full board" yet
	if marks.size() < 3:
		s = mini(s, 1)
	return s


func _end_early() -> void:
	if state == "results":
		return
	_show_results()


func _show_results() -> void:
	if state == "results":
		return
	state = "results"
	holding = false
	if is_instance_valid(title_panel):
		title_panel.queue_free()
	enough_btn.visible = false
	hint_label.visible = false
	bubble.visible = false
	var s := _score()
	var perfect := marks.count(2)
	var good := marks.count(1)
	var flawless := marks.size() == orders.size() and perfect == orders.size()
	var words := ["Quiet night", "Steady hands", "Good pours", "A full board"]
	var closers := [
		"You're on the board for the spills. That still counts. Everything counts on the board.",
		"Not bad. Laura would say 'adequate'. From Laura, that's a medal.",
		"Good pours. I'd let you behind my bar. My actual bar, one day, the one with the little sign. That's big.",
		"A full board! Look at it. And you read my old code without a key. I'm not worried. I'm a bit worried.",
	]
	_set_mood("bright" if s >= 2 else "neutral", 0.0)
	results_panel = PanelContainer.new()
	var sb := _box(Color(C_PAPER, 0.97), 22, C_GOLD, 3)
	sb.content_margin_left = 40
	sb.content_margin_right = 40
	sb.content_margin_top = 28
	sb.content_margin_bottom = 28
	results_panel.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	results_panel.add_child(v)
	v.add_child(_label("Not a drop out" if flawless else words[s], font_title, 46, C_GOLD if flawless else C_ROSE))
	v.add_child(_label(VARIANTS[variant]["name"], font_hand, 22, C_PLUM))
	v.add_child(_label("On the line %d   -   near enough %d   -   of %d orders   -   best run %d" % [perfect, good, orders.size(), best_streak], font_body, 18, C_INK))
	var said: String = closers[s]
	if flawless:
		said = "Every one on the line. Not a drop out. ...Right. You're getting a box. Nobody gets a box."
		_burst(24)
	var closer := _label("%s: \"%s\"" % [who_name, said], font_hand, 24, C_PLUM)
	closer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	closer.custom_minimum_size = Vector2(520, 0)
	v.add_child(closer)
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	var done := _button("Done", true)
	done.custom_minimum_size = Vector2(160, 50)
	done.pressed.connect(_finish.bind(s))
	hb.add_child(done)
	v.add_child(hb)
	add_child(results_panel)
	results_panel.reset_size()
	results_panel.position = Vector2(GLASS_POS.x - results_panel.size.x / 2.0, 370 - results_panel.size.y / 2.0)


func _finish(s: int) -> void:
	if done_emitted:
		return
	done_emitted = true
	finished.emit(s)
	queue_free()


## The old Constellation sun, chalked small and crossed out: the coded order, owned up to.
func _crossed_sun(c: Vector2) -> void:
	stage.draw_arc(c, 5.0, 0, TAU, 14, C_CHALK, 1.5, true)
	for k in 8:
		var a := k * TAU / 8.0
		stage.draw_line(c + Vector2(cos(a), sin(a)) * 7.0, c + Vector2(cos(a), sin(a)) * 10.0, Color(C_CHALK, 0.8), 1.2)
	stage.draw_line(c + Vector2(-11, 9), c + Vector2(11, -9), C_ROSE, 2.0)
