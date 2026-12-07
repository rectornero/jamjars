extends Control
## DELIA - "Over, Under, Breathe": plaiting with Delia at the galley table before the ship wakes.
## Each fold, a strand of dough sweeps across from its side. Press Space or click to lay it down on the flour mark.
## Late or early just makes the plait lopsided ("lopsided, loved"); a strand nobody lays down lays itself down.
## Between folds Delia says "breathe", and the game breathes too. Three bakes take turns (play counter, local only).

signal finished(score: int)

var reduced := false
var who_name := "Delia"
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
const C_DOUGH := Color("#ecd3a2")
const C_CRUST := Color("#c98a42")
const C_GLAZE := Color("#e0a54e")
const C_FLOUR := Color("#f7f1e4")
const C_TABLE := Color("#8a6444")
const C_CARD := Color("#f3e6c8")

const CFG_PATH := "user://our_date_games.cfg"   # local only: play counter per game
const PLAIT_X := 470.0                           # centre line of the plait
const PLAIT_TOP := 196.0                         # first crossing
const REACH := 130.0                             # how far a strand sweeps either side of the centre
const WIN_PERFECT := 0.05                        # how close to the flour mark, as a share of the sweep
const WIN_GOOD := 0.13
const BREATHE := 1.1                             # seconds of "breathe" between folds; input waits

# Three bakes. Each fold: [label on the card, where the flour mark sits along the sweep 0..1, Delia's call]
const VARIANTS := [
	{"name": "The Festival Plait", "sub": "three strands, eight folds, %s's hands over yours", "speed": 0.42,
	 "intro": "Three strands. Over, under, breathe. Press when the strand reaches the flour. Don't rush. The bread can tell.",
	 "orders": [
		["over", 0.5, "Over. Left strand to the middle. Gently."],
		["under", 0.5, "Under. Right one, now. Lay it down, don't throw it."],
		["over", 0.5, "Over. You're doing it. Don't look so surprised."],
		["under", 0.5, "Under. Rosa would say 'breathe' here. So: breathe."],
		["over", 0.48, "Over. Nearly halfway. The middle's where it gets fat."],
		["under", 0.52, "Under. Lovely. Keep your hands soft."],
		["over", 0.5, "Over. Two to go."],
		["under", 0.5, "Last one. Under, and tuck. ...And breathe."]]},
	{"name": "Rolls for the Crew", "sub": "a knot for everyone at breakfast, and %s counting them out", "speed": 0.56,
	 "intro": "Breakfast rolls! A knot each. Everyone likes theirs a bit different. I know all of them.",
	 "orders": [
		["Wilhelm", 0.45, "Wilhelm's. A small one. He'll say he's not hungry. He's hungry."],
		["Mara", 0.62, "Mara's. A big loose knot. She'll eat it in two bites anyway."],
		["Charlotte", 0.4, "Charlotte's. Tight. She'll say she doesn't want one and then eat it in secret."],
		["Martin", 0.5, "Martin's. Exactly in the middle. He'll check."],
		["Aria", 0.55, "Aria's. Neat as a form. She'll thank the roll."],
		["Matilda", 0.42, "Matilda's. Small and tight, travels well. She'll keep half for later."],
		["Clem", 0.58, "Clem's. She'll eat half of yours too. Innkeeper's tax, she calls it."],
		["{name}", 0.5, "And yours. With a star in it. ...Don't tell the others."]]},
	{"name": "Rosa's Lamp Night Loaf", "sub": "the big plait, ten folds, the way %s learned it", "speed": 0.48,
	 "intro": "Rosa's Lamp Night loaf. The big one. Ten folds. It's long, so it wanders. Follow the flour.",
	 "orders": [
		["over", 0.5, "Over. Start in the middle. Always the middle."],
		["under", 0.46, "Under. It's pulling left. Let it."],
		["over", 0.42, "Over. Further left. That's where the dough wants to go."],
		["under", 0.5, "Under. Back to the middle."],
		["over", 0.56, "Over. Now it leans right. Rosa's always leaned right."],
		["under", 0.6, "Under. Further. Trust the flour."],
		["over", 0.52, "Over. Back again."],
		["under", 0.45, "Under. Nearly. You're breathing. I can hear you breathing."],
		["over", 0.5, "Over. Straight down the middle."],
		["under", 0.5, "Last fold. Under, tuck, and press a star in. ...There."]]},
]

const PERFECT_LINES := [
	"Right on the flour. Look at that. Tight hands, soft crumb.",
	"Perfect fold. Rosa would have made a noise. A good noise.",
	"That's a baker's fold. Don't let it go to your head. Let it go a little bit to your head.",
	"On the mark. I'm going to stop correcting you. I'm not. But I'll think about it.",
]
const GOOD_LINES := [
	"Near enough. It'll rise into place. Bread forgives.",
	"A touch off. Nobody will ever know. I'll know. I don't mind.",
	"That'll do. That's a family resemblance.",
]
const EARLY_LINES := [
	"Early! You let go too soon. It's a short fold. Short folds are lovely too.",
	"Bit quick. You're holding your breath. The bread can tell.",
]
const LATE_LINES := [
	"Bit late. That strand went for a little walk. Lopsided. Loved.",
	"Long fold! It'll bulge there. Rosa's always bulged there.",
]
const SELF_LINES := [
	"It laid itself down. That happens. Dough's patient. I'm patient. Next one.",
	"Missed it! That's all right. That's a lopsided bit. Every good plait has one.",
	"There it goes on its own. Fine. It knows the way. Next one's yours.",
]
const STREAK_LINES := [
	"Three in a row! Are you sure you've never worked in a bakery?",
	"Six on the flour! If you ever get tired of the stars, there's a table at the Half-Batch with room at it.",
]

var state := "title"            # title, play, results
var variant := 0
var folds: Array = []
var speed := 0.45
var cur := 0                    # which fold is being made
var beat := 0.0                 # how far the strand has swept, 0..1 (1 = the far side)
var active := false             # a strand is sweeping and can be laid down
var cool := 0.0                 # "breathe" between folds; input waits
var marks: Array[int] = []      # per fold: 0 lopsided, 1 near enough, 2 on the flour
var offs: Array[float] = []     # per fold: where it landed relative to the mark, for drawing the lopsided bits
var points := 0
var streak := 0
var best_streak := 0
var mood := "neutral"
var mood_timer := 0.0
var line_timer := 0.0
var popups: Array = []          # [pos, text, color, age]
var hearts: Array = []          # [pos, vel, age, size]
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
		var p := "res://assets/figures/delia_%s.png" % m
		if ResourceLoader.exists(p):
			mood_tex[m] = load(p)
	_pick_variant()

	bg = TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists("res://assets/bg/galley.jpg"):
		bg.texture = load("res://assets/bg/galley.jpg")
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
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
	stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.draw.connect(_draw_stage)
	add_child(stage)

	var head := _label("Over, Under, Breathe: %s" % VARIANTS[variant]["name"], font_title, 34, C_GOLD)
	head.position = Vector2(40, 24)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_child(head)
	var sub := _label(VARIANTS[variant]["sub"] % who_name, font_hand, 20, C_SOFT)
	sub.position = Vector2(42, 70)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_child(sub)

	hint_label = _label("Press Space or click when the strand reaches the flour mark.", font_body, 17, Color(C_SOFT, 0.85))
	hint_label.position = Vector2(PLAIT_X - 330, 660)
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
		plays = int(cfg.get_value("delia", "plays", 0))
	variant = posmod(plays, VARIANTS.size())
	folds = (VARIANTS[variant]["orders"] as Array).duplicate(true)
	speed = float(VARIANTS[variant]["speed"])


func _bump_plays() -> void:
	var cfg := ConfigFile.new()
	cfg.load(CFG_PATH)
	cfg.set_value("delia", "plays", int(cfg.get_value("delia", "plays", 0)) + 1)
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
	v.add_child(_label("Over, Under, Breathe", font_title, 52, C_GOLD))
	v.add_child(_label("Today: %s, %d folds" % [VARIANTS[variant]["name"], folds.size()], font_hand, 28, C_SOFT))
	v.add_child(_label("A strand sweeps across. Press Space or click to lay it on the flour mark.\nEarly or late just makes it lopsided. Lopsided is loved.", font_body, 20, C_PAPER))
	v.add_child(_label("(A different bake each time you play.)", font_body, 15, Color(C_SOFT, 0.8)))
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	var start := _button("Start", true)
	start.custom_minimum_size = Vector2(180, 52)
	start.pressed.connect(_start)
	hb.add_child(start)
	v.add_child(hb)
	add_child(title_panel)
	title_panel.reset_size()
	title_panel.position = Vector2(PLAIT_X - title_panel.size.x / 2.0, 360 - title_panel.size.y / 2.0)


func _start() -> void:
	if state != "title":
		return
	state = "play"
	title_panel.queue_free()
	hint_label.visible = true
	cur = 0
	beat = 0.0
	active = false
	_say(VARIANTS[variant]["intro"], 3.4)
	_bump_plays()
	get_tree().create_timer(3.4).timeout.connect(_intro_done)


func _intro_done() -> void:
	if state == "play" and cur == 0 and marks.is_empty() and not active:
		_next_fold()


func _next_fold() -> void:
	if state != "play" or cur >= folds.size():
		return
	beat = 0.0
	active = true
	_say(String(folds[cur][2]), 3.0)


func _say(text: String, dur: float = 3.2) -> void:
	bubble_label.text = text.replace("{name}", "you")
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


func _label_of(i: int) -> String:
	return String(folds[i][0]).replace("{name}", "You")


## Strands come alternately from the left and the right.
func _side(i: int) -> float:
	return -1.0 if i % 2 == 0 else 1.0


func _fold_y(i: int) -> float:
	var step := minf(34.0, 330.0 / maxf(1.0, float(folds.size())))
	return PLAIT_TOP + i * step


## Screen x of a strand end at sweep position u (0 = its own side, 1 = the far side).
func _sweep_x(i: int, u: float) -> float:
	return PLAIT_X + _side(i) * REACH * (1.0 - 2.0 * u)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_press()
		accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER):
		if state == "title":
			_start()
		else:
			_press()
		get_viewport().set_input_as_handled()


func _press() -> void:
	if state != "play" or not active or cool > 0.0 or cur >= folds.size():
		return
	_fold()


## Lay the current strand down at `beat` and judge it. Tests call this directly after setting `beat`.
func _fold() -> void:
	if state != "play" or cur >= folds.size():
		return
	active = false
	var target: float = float(folds[cur][1])
	var d := beat - target
	var grade := 0
	if absf(d) <= WIN_PERFECT:
		grade = 2
	elif absf(d) <= WIN_GOOD:
		grade = 1
	marks.append(grade)
	offs.append(clampf(d, -0.5, 0.5))
	points += grade
	var pos := Vector2(PLAIT_X + 190, _fold_y(cur))
	var n := marks.size() - 1
	match grade:
		2:
			streak += 1
			best_streak = maxi(best_streak, streak)
			popups.append([pos, "On the flour!", C_GOLD, 0.0])
			_burst(8)
			_set_mood("bright", 1.6)
			if streak == 3 or streak == 6:
				_say(STREAK_LINES[(streak / 3 - 1) % STREAK_LINES.size()], 2.8)
			else:
				_say(PERFECT_LINES[n % PERFECT_LINES.size()], 2.4)
		1:
			streak = 0
			popups.append([pos, "Near enough", C_SOFT, 0.0])
			_set_mood("neutral", 1.0)
			_say(GOOD_LINES[n % GOOD_LINES.size()], 2.4)
		_:
			streak = 0
			if beat >= 1.0:
				popups.append([pos, "It found its own way", C_SOFT, 0.0])
				_set_mood("neutral", 1.2)
				_say(SELF_LINES[n % SELF_LINES.size()], 2.6)
			else:
				popups.append([pos, "Lopsided, loved", C_ROSE, 0.0])
				_set_mood("flustered" if d > 0.0 else "neutral", 1.2)
				var pool: Array = EARLY_LINES if d < 0.0 else LATE_LINES
				_say(pool[n % pool.size()], 2.4)
	cool = BREATHE
	cur += 1
	if cur >= folds.size():
		get_tree().create_timer(1.2).timeout.connect(_show_results)


func _burst(n: int) -> void:
	if reduced:
		return
	for k in n:
		var a := randf_range(-PI * 0.9, -PI * 0.1)
		var o := Vector2(PLAIT_X, _fold_y(maxi(0, cur)))
		hearts.append([o, Vector2(cos(a), sin(a)) * randf_range(60, 140) + Vector2(0, -40), 0.0, randf_range(9, 15)])


func _process(delta: float) -> void:
	sway += delta
	if state == "play":
		if cool > 0.0:
			cool -= delta
			if cool <= 0.0 and cur < folds.size():
				_next_fold()
		elif active and cur < folds.size():
			# the strand sweeps a little slower through the middle, the way hands slow down where it matters
			beat += speed * delta * (0.75 + 0.5 * absf(beat - 0.5) * 2.0)
			if beat >= 1.0:
				beat = 1.0
				_fold()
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


func _ellipse(c: Vector2, rx: float, ry: float, ang: float, col: Color) -> void:
	var p := PackedVector2Array()
	for j in 20:
		var a := TAU * j / 20.0
		p.append(c + Vector2(cos(a) * rx, sin(a) * ry).rotated(ang))
	stage.draw_colored_polygon(p, col)


func _star(c: Vector2, rad: float, col: Color) -> void:
	var p := PackedVector2Array()
	for j in 10:
		var a := -PI * 0.5 + PI * j / 5.0
		var rr := rad if j % 2 == 0 else rad * 0.45
		p.append(c + Vector2(cos(a), sin(a)) * rr)
	stage.draw_colored_polygon(p, col)


## A rope of dough from `a` to `b`, slightly bowed, with a floury highlight.
func _strand(a: Vector2, b: Vector2, bow: float, alpha: float) -> void:
	var p := PackedVector2Array()
	for j in 13:
		var u := j / 12.0
		p.append(a.lerp(b, u) + Vector2(0, -sin(u * PI) * bow))
	stage.draw_polyline(p, Color(C_CRUST.darkened(0.1), 0.9 * alpha), 17.0, true)
	stage.draw_polyline(p, Color(C_DOUGH, alpha), 13.0, true)
	var q := PackedVector2Array()
	for v in p:
		q.append(v + Vector2(0, -3))
	stage.draw_polyline(q, Color(C_FLOUR, 0.45 * alpha), 3.0, true)
	stage.draw_circle(b, 7.5, Color(C_DOUGH, alpha))


func _draw_stage() -> void:
	if state == "title":
		return
	var fb := _f(font_body)
	var fh := _f(font_hand)
	# Rosa's table: floured edge to edge
	var table := Rect2(PLAIT_X - 300, 150, 600, 470)
	stage.draw_rect(table.grow(6), C_TABLE.darkened(0.3))
	stage.draw_rect(table, C_TABLE)
	for j in 7:
		var gy := table.position.y + 30 + j * 66.0
		stage.draw_line(Vector2(table.position.x, gy), Vector2(table.end.x, gy), Color(0, 0, 0, 0.1), 2.0)
	for j in 14:
		var fp := Vector2(table.position.x + 40 + fposmod(j * 157.0, 520.0), table.position.y + 30 + fposmod(j * 97.0, 400.0))
		_ellipse(fp, 34, 10, 0.2 * float(j % 3), Color(C_FLOUR, 0.12))
	# the three strands waiting at the top
	var crown := Vector2(PLAIT_X, PLAIT_TOP - 40)
	for s: float in [-1.0, 0.0, 1.0]:
		_strand(crown + Vector2(s * 26.0, -10), crown + Vector2(s * 9.0, 22), 0.0, 1.0)
	# the plait so far: one crossing per fold, lopsided where it landed off the mark
	for i in marks.size():
		var y := _fold_y(i)
		var lop := offs[i] * 40.0 * -_side(i)
		var lean := 0.6 * -_side(i)
		var glaze := marks[i] == 2
		_ellipse(Vector2(PLAIT_X + lop, y), 29.0 + absf(offs[i]) * 14.0, 17.0, lean, C_CRUST.darkened(0.08))
		_ellipse(Vector2(PLAIT_X + lop, y - 1), 26.0 + absf(offs[i]) * 14.0, 14.0, lean, C_GLAZE if glaze else C_DOUGH)
		_ellipse(Vector2(PLAIT_X + lop - 5, y - 5), 11.0, 3.5, lean, Color(C_FLOUR, 0.5))
	# the strand being folded, and the flour mark it's aiming for
	if state == "play" and cur < folds.size():
		var y := _fold_y(cur)
		var target: float = float(folds[cur][1])
		var tx := _sweep_x(cur, target)
		var ring := 18.0 + (0.0 if reduced else sin(sway * 3.0) * 1.5)
		_ellipse(Vector2(tx, y), 26, 13, 0.0, Color(C_FLOUR, 0.35))
		stage.draw_arc(Vector2(tx, y), ring, 0, TAU, 28, Color(C_FLOUR, 0.95), 2.0, true)
		stage.draw_string(fh, Vector2(tx + 24, y + 7), "here", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(C_FLOUR, 0.9))
		if active and cool <= 0.0:
			var root := Vector2(PLAIT_X + _side(cur) * 30.0, y - 30.0)
			var tip := Vector2(_sweep_x(cur, beat), y)
			_strand(root, tip, 16.0 * (1.0 - absf(beat - 0.5) * 2.0) + 6.0, 1.0)
		var lw := fh.get_string_size(_label_of(cur), HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
		stage.draw_string(fh, Vector2(PLAIT_X - lw / 2.0, 640), _label_of(cur), HORIZONTAL_ALIGNMENT_LEFT, -1, 26, C_PAPER)
	# between folds, the table breathes
	if state == "play" and cool > 0.0:
		var k := cool / BREATHE
		var grow := 0.0 if reduced else sin((1.0 - k) * PI) * 26.0
		var c := Vector2(PLAIT_X, _fold_y(maxi(0, cur - 1)))
		stage.draw_arc(c, 60.0 + grow, 0, TAU, 40, Color(C_FLOUR, 0.25 * k), 3.0, true)
		var bw := fh.get_string_size("breathe", HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
		stage.draw_string(fh, Vector2(PLAIT_X - bw / 2.0 - 150, c.y + 10), "breathe", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, Color(C_FLOUR, 0.9 * k))
	# Rosa's recipe card: one line per fold, a star on the flour, a dot near enough, a little wave for lopsided
	var card := Rect2(30, 150, 200, 300)
	stage.draw_rect(card.grow(3), C_CRUST.darkened(0.3))
	stage.draw_rect(card, C_CARD)
	stage.draw_string(fh, card.position + Vector2(14, 30), "Today", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, C_INK)
	stage.draw_line(card.position + Vector2(12, 38), card.position + Vector2(card.size.x - 12, 38), Color(C_ROSE, 0.6), 1.5)
	var step := minf(24.0, (card.size.y - 60.0) / maxf(1.0, float(folds.size())))
	for i in folds.size():
		var y := card.position.y + 60 + i * step
		var col := Color(C_INK, 0.95 if i < marks.size() else 0.4)
		stage.draw_string(fh, Vector2(card.position.x + 14, y + 6), _label_of(i), HORIZONTAL_ALIGNMENT_LEFT, 110, 19, col)
		var mx := card.position.x + 150
		if i < marks.size():
			match marks[i]:
				2:
					_star(Vector2(mx, y), 8.0, C_CRUST)
				1:
					stage.draw_circle(Vector2(mx, y), 4.0, C_CRUST)
				_:
					var w := PackedVector2Array()
					for j in 7:
						w.append(Vector2(mx - 10 + j * 3.3, y + sin(j * 1.4) * 3.0))
					stage.draw_polyline(w, C_ROSE.darkened(0.15), 2.0, true)
		elif i == cur and state == "play":
			stage.draw_string(fh, Vector2(mx - 6, y + 6), "<", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, C_ROSE)
	if state == "play" and streak >= 2:
		stage.draw_string(fb, Vector2(PLAIT_X + 150, 180), "On the flour x%d" % streak, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, C_GOLD if streak >= 3 else C_SOFT)
	for p in popups:
		var age: float = p[3]
		var pp: Vector2 = p[0] + Vector2(0, -age * 40.0)
		var c2: Color = p[2]
		c2.a = clampf(1.0 - age / 0.9, 0.0, 1.0)
		var txt: String = p[1]
		var tw := fb.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 28).x
		stage.draw_string(fb, pp + Vector2(-tw / 2.0, 0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, c2)
	for h in hearts:
		var ha: float = h[2]
		_draw_heart(h[0], h[3], Color(C_ROSE, clampf(1.0 - ha / 1.2, 0.0, 1.0)))


func _score() -> int:
	if marks.is_empty():
		return 0
	var ratio := float(points) / float(2 * folds.size())
	var s := 0
	if ratio >= 0.75:
		s = 3
	elif ratio >= 0.5:
		s = 2
	elif ratio >= 0.2:
		s = 1
	# stopping early can't be a whole plait yet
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
	active = false
	if is_instance_valid(title_panel):
		title_panel.queue_free()
	enough_btn.visible = false
	hint_label.visible = false
	bubble.visible = false
	var s := _score()
	var perfect := marks.count(2)
	var good := marks.count(1)
	var flawless := marks.size() == folds.size() and perfect == folds.size()
	var words := ["Lopsided, loved", "Family resemblance", "A proper plait", "Rosa's own"]
	var closers := [
		"Lopsided. Loved. It'll be the first one eaten, you watch. It always is.",
		"A family resemblance! That's what Rosa said about my first ones. She ate them anyway.",
		"A proper plait. I'd put that on the counter at home. Front of the counter. Where people see.",
		"Look at it. That's Rosa's plait. That's her plait, from your hands. ...Give me a minute. It's the flour.",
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
	v.add_child(_label("Not a strand out" if flawless else words[s], font_title, 46, C_GOLD if flawless else C_ROSE))
	v.add_child(_label(VARIANTS[variant]["name"], font_hand, 22, C_PLUM))
	v.add_child(_label("On the flour %d   -   near enough %d   -   of %d folds   -   best run %d" % [perfect, good, folds.size(), best_streak], font_body, 18, C_INK))
	var said: String = closers[s]
	if flawless:
		said = "Every fold on the flour. Not a strand out. ...Rosa would have put that one in the window. I'm putting it in the window."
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
	results_panel.position = Vector2(PLAIT_X - results_panel.size.x / 2.0, 370 - results_panel.size.y / 2.0)


func _finish(s: int) -> void:
	if done_emitted:
		return
	done_emitted = true
	finished.emit(s)
	queue_free()
