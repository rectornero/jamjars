extends Control
## CHARLOTTE - "Small On Purpose": keeping a small flame steady with Charlotte in the spell room.
## Hold Space or the mouse to feed the flame; let go when its tip reaches the soot line. It grows faster
## the bigger it gets (Ember or nothing), and past the top it flares: an "Ember", a singed page, a laugh.
## Charlotte calls each wick and scores it in her jar. Three nights take turns (play counter, local only).
## Never punishing: a flare only costs that wick's marks, and every result has a kind word.

signal finished(score: int)

var reduced := false
var who_name := "Charlotte"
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
const C_SOOT := Color("#3b3030")
const C_AMBER := Color("#f2a65a")
const C_LAMP := Color("#ffd9a0")
const C_EMBER := Color("#e0563a")
const C_WAX := Color("#efe3c8")
const C_WOOD := Color("#5a3826")

const CFG_PATH := "user://our_date_games.cfg"   # local only: play counter per game
const WICK_POS := Vector2(470, 440)              # the wick, where the flame sits
const FLAME_H := 250.0                           # a flame at level 1.0 is this tall
const WIN_PERFECT := 0.035                       # how close to the soot line, as a share of FLAME_H
const WIN_GOOD := 0.09
const FLARE_AT := 1.04
const SETTLE := 0.9                              # seconds the lit wick drifts away; input waits

# Three nights. Each wick: [whose, what, target height 0..1, Charlotte's call, holder: candle / lantern / dish]
const VARIANTS := [
	{"name": "Birthday Candles", "sub": "light the crew's birthday candles with %s, small", "speed": 0.30,
	 "intro": "Six candles. Hold to feed it, let go on the soot line. Children do this at parties. We are going to be better than children.",
	 "wicks": [
		["Mara", "one candle on a very big cake", 0.3, "Mara's cake. One candle. If it's big she'll try to punch it out.", "candle"],
		["Aria", "a candle she'll thank three times", 0.4, "Aria's. Small and polite. She'll thank the candle. Then us.", "candle"],
		["Wilhelm", "the tiniest one", 0.22, "Wilhelm wants the tiniest one. He's worried it'll be frightened.", "candle"],
		["Laura", "exactly as tall as the last", 0.4, "Laura says the same height as Aria's. She has a ruler. She will use the ruler.", "candle"],
		["Martin", "a sure thing", 0.5, "Martin's. Half. He's bet on me. Somebody has to.", "candle"],
		["{name}", "one for you", 0.35, "And one for you. Make a wish. Not out loud. I'll know anyway.", "candle"]]},
	{"name": "Lantern Night", "sub": "the canal lanterns, one at a time, and %s not sneezing", "speed": 0.42,
	 "intro": "Lantern Night! Eight lanterns. Paper. Very flammable paper. Don't look at the paper. Never look at the paper.",
	 "wicks": [
		["The square", "a big round lantern", 0.62, "The big one over the square. It can take a bit more. A bit.", "lantern"],
		["The bridge", "a small one", 0.35, "The little one on the bridge. Small. The children are watching.", "lantern"],
		["Clem", "a lantern for The Long Sit", 0.5, "Clem's. Half. She'll score it on her board. I refuse to lose to a board.", "lantern"],
		["Matilda", "one by the exit", 0.3, "Matilda wants one by the exit. Of course she does. Low.", "lantern"],
		["A boat", "a paper boat candle", 0.25, "A boat. A tiny boat. Last time a boat of mine caught fire in the middle of the canal. Not this time.", "dish"],
		["Zephir", "the one he'd rewind", 0.55, "Zephir's. He says if it goes wrong he'll rewind it. He won't. Don't let it go wrong.", "lantern"],
		["Delia", "a lantern for the bakery", 0.45, "Delia's, over the buns. Medium-small. Don't singe the buns.", "lantern"],
		["{name}", "the last lantern", 0.4, "Last one's ours. I mean yours. I mean, light it. Shush.", "lantern"]]},
	{"name": "The Spell Room", "sub": "page twelve, the control spell, and %s keeping count", "speed": 0.36,
	 "intro": "Practice night. Page twelve. Six wicks, all different. I know how big each one wants to be. Now you will too.",
	 "wicks": [
		["Page twelve", "the first-year flame", 0.3, "Page twelve. The first-year flame. Small. I've failed this one four hundred times. Not tonight.", "candle"],
		["The kettle", "low, under the kettle", 0.45, "Under the kettle. Low and steady. The barley gets sulky if it boils.", "dish"],
		["The teacup flame", "teacup-sized, the pretty one", 0.38, "The teacup flame. Friedrich's one. I can't do pretty. Can you do pretty?", "dish"],
		["The reading lamp", "enough to read by", 0.55, "Your reading lamp. Enough to read by. You're reading me the page after.", "candle"],
		["The jar shelf", "a tiny one by the jar", 0.2, "By the jar. Tiny. The jar has been through enough.", "candle"],
		["{name}", "one for the shelf, to keep", 0.35, "And one for the shelf. This one stays lit all night. No pressure. Lots of pressure.", "candle"]]},
]

const PERFECT_LINES := [
	"On the line! Small! On purpose! Write it down!",
	"Look at that. My teacher would've fainted. Then written a slip.",
	"Perfect. That's a perfect small flame. I'm not crying. Smoke in my eye.",
	"That's it. That's the one. Don't let it go to your head. Let it go to mine.",
]
const GOOD_LINES := [
	"Near enough. I'd teach with that. Nobody would notice.",
	"A touch off. Still small. Small counts.",
	"That'll do. One slip in the jar. A nice one.",
]
const LOW_LINES := [
	"That's a spark. That's the idea of a flame.",
	"Bit shy. It'll grow up. They always grow up.",
	"Tiny! Too tiny. I didn't know there was too tiny. There's too tiny.",
]
const HIGH_LINES := [
	"Bit big. That's a medium. Apparently I don't do medium either.",
	"Generous. Too generous. That's a me-sized flame. You've caught it off me.",
]
const FLARE_LINES := [
	"EMBER! ...It's fine. Nothing's on fire. The page is on fire. The page is always on fire.",
	"Oh, that's an Ember. I know an Ember when I see one. Bucket's right there. We don't need the bucket.",
	"Flare! Ha! Now you know what every morning of my life was like. Again?",
]
const STREAK_LINES := [
	"Three in a row! Are you sure you didn't go to the academy?",
	"Look at you. If you ever get tired of the stars, I'm going to need an assistant. With a page.",
]

var state := "title"            # title, play, results
var variant := 0
var wicks: Array = []
var speed := 0.3
var cur := 0                    # which wick is in front of you
var level := 0.0                # height of the current flame, 0..1 (1 = the top of the card)
var holding := false
var cool := 0.0                 # the lit wick drifting away; input waits
var marks: Array[int] = []      # per wick: 0 miss, 1 good, 2 perfect
var flared: Array[bool] = []
var points := 0
var streak := 0
var best_streak := 0
var mood := "neutral"
var mood_timer := 0.0
var line_timer := 0.0
var popups: Array = []          # [pos, text, color, age]
var hearts: Array = []          # [pos, vel, age, size]
var embers: Array = []          # [pos, vel, age]
var settle_level := 0.0         # the lit flame, drawn drifting away and settling
var settle_t := 0.0
var settle_kind := "candle"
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
		var p := "res://assets/figures/charlotte_%s.png" % m
		if ResourceLoader.exists(p):
			mood_tex[m] = load(p)
	_pick_variant()

	bg = TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for p in ["res://assets/art/banner_charlotte.jpg", "res://assets/bg/hall.jpg"]:
		if ResourceLoader.exists(p):
			bg.texture = load(p)
			break
	add_child(bg)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(C_NIGHT, 0.58)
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

	var head := _label("Small On Purpose: %s" % VARIANTS[variant]["name"], font_title, 34, C_GOLD)
	head.position = Vector2(40, 24)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_child(head)
	var sub := _label(VARIANTS[variant]["sub"] % who_name, font_hand, 20, C_SOFT)
	sub.position = Vector2(42, 70)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_child(sub)

	hint_label = _label("Hold Space or the mouse to feed the flame. Let go on the soot line.", font_body, 17, Color(C_SOFT, 0.85))
	hint_label.position = Vector2(WICK_POS.x - 330, 662)
	hint_label.size = Vector2(660, 30)
	hint_label.visible = false
	add_child(hint_label)

	bubble = PanelContainer.new()
	bubble.add_theme_stylebox_override("panel", _box(C_PAPER, 16, C_AMBER, 2))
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
		plays = int(cfg.get_value("charlotte", "plays", 0))
	variant = posmod(plays, VARIANTS.size())
	wicks = (VARIANTS[variant]["wicks"] as Array).duplicate(true)
	speed = float(VARIANTS[variant]["speed"])


func _bump_plays() -> void:
	var cfg := ConfigFile.new()
	cfg.load(CFG_PATH)
	cfg.set_value("charlotte", "plays", int(cfg.get_value("charlotte", "plays", 0)) + 1)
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
	v.add_child(_label("Small On Purpose", font_title, 52, C_GOLD))
	v.add_child(_label("Tonight: %s, %d wicks" % [VARIANTS[variant]["name"], wicks.size()], font_hand, 28, C_SOFT))
	v.add_child(_label("Hold Space or the mouse to feed the flame. Let go when its tip reaches the soot line.\nIt grows faster the bigger it gets. Too far, and it flares.", font_body, 20, C_PAPER))
	v.add_child(_label("(A different night in the spell room each time you play.)", font_body, 15, Color(C_SOFT, 0.8)))
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	var start := _button("Start", true)
	start.custom_minimum_size = Vector2(180, 52)
	start.pressed.connect(_start)
	hb.add_child(start)
	v.add_child(hb)
	add_child(title_panel)
	title_panel.reset_size()
	title_panel.position = Vector2(WICK_POS.x - title_panel.size.x / 2.0, 360 - title_panel.size.y / 2.0)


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
		_call_wick()


func _call_wick() -> void:
	if cur < wicks.size():
		_say(String(wicks[cur][3]), 3.0)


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
	return String(wicks[i][0]).replace("{name}", "You")


func _kind(i: int) -> String:
	var w: Array = wicks[i]
	return String(w[4]) if w.size() > 4 else "candle"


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
	if state != "play" or cool > 0.0 or cur >= wicks.size():
		return
	holding = true


func _release() -> void:
	if not holding:
		return
	holding = false
	if state == "play" and level > 0.0:
		_light()


## Judge the flame in front of you and bring the next wick in. Tests call this directly after setting `level`.
func _light() -> void:
	if state != "play" or cur >= wicks.size():
		return
	holding = false
	var target: float = float(wicks[cur][2])
	var d := level - target
	var grade := 0
	var flare := level >= FLARE_AT
	if not flare:
		if absf(d) <= WIN_PERFECT:
			grade = 2
		elif absf(d) <= WIN_GOOD:
			grade = 1
	marks.append(grade)
	flared.append(flare)
	points += grade
	var pos := WICK_POS + Vector2(190, -FLAME_H * 0.55)
	match grade:
		2:
			streak += 1
			best_streak = maxi(best_streak, streak)
			popups.append([pos, "Small!", C_GOLD, 0.0])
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
			if flare:
				popups.append([pos, "Ember!", C_EMBER, 0.0])
				_flare_burst()
				_set_mood("flustered", 1.6)
				_say(FLARE_LINES[(marks.size() - 1) % FLARE_LINES.size()], 2.8)
			else:
				popups.append([pos, "Too small" if d < 0.0 else "Too big", C_ROSE, 0.0])
				_set_mood("flustered" if d > 0.0 else "neutral", 1.2)
				var pool: Array = LOW_LINES if d < 0.0 else HIGH_LINES
				_say(pool[(marks.size() - 1) % pool.size()], 2.4)
	settle_level = minf(level, 1.0)
	settle_kind = _kind(cur)
	settle_t = SETTLE
	cool = SETTLE
	level = 0.0
	cur += 1
	if cur >= wicks.size():
		get_tree().create_timer(1.1).timeout.connect(_show_results)


func _burst(n: int) -> void:
	if reduced:
		return
	for k in n:
		var a := randf_range(-PI * 0.9, -PI * 0.1)
		var o := WICK_POS + Vector2(0, -FLAME_H * 0.5)
		hearts.append([o, Vector2(cos(a), sin(a)) * randf_range(60, 140) + Vector2(0, -40), 0.0, randf_range(9, 15)])


## A flare: a puff of sparks, never anything worse.
func _flare_burst() -> void:
	if reduced:
		return
	for k in 26:
		var a := randf_range(-PI * 0.95, -PI * 0.05)
		embers.append([WICK_POS + Vector2(0, -FLAME_H * 0.6), Vector2(cos(a), sin(a)) * randf_range(90, 240), 0.0])


func _process(delta: float) -> void:
	sway += delta
	if state == "play":
		if cool > 0.0:
			cool -= delta
			if cool <= 0.0 and cur < wicks.size():
				_call_wick()
		if holding and cur < wicks.size():
			# Ember or nothing: the flame feeds itself, faster the bigger it gets
			level += speed * delta * (0.7 + level * 0.9)
			if level >= FLARE_AT:
				_light()
	if settle_t > 0.0:
		settle_t = maxf(0.0, settle_t - delta)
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
	for e in embers:
		e[2] += delta
		e[0] += e[1] * delta
		e[1] *= 0.94
		e[1].y += 60.0 * delta
	embers = embers.filter(func(e): return e[2] < 1.0)
	var off := 0.0 if reduced else sin(sway * 1.6) * 3.0
	figure.position = Vector2(900 + off, 160)
	stage.queue_redraw()


func _draw_heart(c: Vector2, s: float, col: Color) -> void:
	stage.draw_circle(c + Vector2(-s * 0.5, -s * 0.2), s * 0.55, col)
	stage.draw_circle(c + Vector2(s * 0.5, -s * 0.2), s * 0.55, col)
	stage.draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 1.02, 0.0), c + Vector2(s * 1.02, 0.0), c + Vector2(0, s * 1.15)]), col)


## A flame of height `h` (pixels) standing on `base`: soft glow, amber body, pale core.
func _draw_flame(base: Vector2, h: float, alpha: float) -> void:
	if h < 2.0:
		return
	var wob := 0.0 if reduced else sin(sway * 9.0) * 0.06 + sin(sway * 23.0) * 0.03
	var hh := h * (1.0 + wob)
	var w := clampf(h * 0.26, 4.0, 52.0)
	for g in 4:
		stage.draw_circle(base + Vector2(0, -hh * 0.35), (w * 0.9 + g * w * 0.6), Color(C_LAMP, 0.08 * alpha * (1.0 - g * 0.2)))
	var lean := 0.0 if reduced else sin(sway * 2.3) * w * 0.12
	var p := PackedVector2Array([base + Vector2(lean, -hh), base + Vector2(w * 0.9, -hh * 0.38), base + Vector2(w * 0.75, -hh * 0.08),
		base + Vector2(0, hh * 0.04), base + Vector2(-w * 0.75, -hh * 0.08), base + Vector2(-w * 0.9, -hh * 0.38)])
	var body := C_AMBER.lerp(C_EMBER, clampf((h / FLAME_H - 0.6) * 1.6, 0.0, 1.0))
	stage.draw_colored_polygon(p, Color(body, alpha))
	var q := PackedVector2Array()
	for v in p:
		q.append(base + (v - base) * 0.55 + Vector2(0, -hh * 0.02))
	stage.draw_colored_polygon(q, Color(C_LAMP, alpha))


## What the flame stands on: a candle, a paper lantern (drawn round the flame), or a little brass dish.
func _draw_holder(base: Vector2, kind: String, alpha: float, behind: bool) -> void:
	match kind:
		"lantern":
			if behind:
				stage.draw_line(base + Vector2(0, -FLAME_H - 40), base + Vector2(0, -FLAME_H * 0.95 - 6), Color(C_PAPER, 0.4 * alpha), 2.0)
				stage.draw_rect(Rect2(base + Vector2(-44, 6), Vector2(88, 14)), Color(C_WOOD, alpha))
			else:
				var r := Rect2(base + Vector2(-70, -FLAME_H * 0.95), Vector2(140, FLAME_H * 0.95 + 6))
				stage.draw_rect(r, Color(C_ROSE.lerp(C_AMBER, 0.5), 0.16 * alpha))
				for k in 5:
					var y := r.position.y + r.size.y * (k + 0.5) / 5.0
					stage.draw_line(Vector2(r.position.x, y), Vector2(r.end.x, y), Color(C_PAPER, 0.18 * alpha), 1.5)
				stage.draw_rect(r, Color(C_PAPER, 0.5 * alpha), false, 2.0)
		"dish":
			if behind:
				return
			stage.draw_colored_polygon(PackedVector2Array([base + Vector2(-46, 2), base + Vector2(46, 2), base + Vector2(32, 20), base + Vector2(-32, 20)]), Color(C_GOLD.darkened(0.25), alpha))
			stage.draw_line(base + Vector2(-48, 2), base + Vector2(48, 2), Color(C_GOLD, alpha), 3.0)
		_:
			if behind:
				return
			var cr := Rect2(base + Vector2(-20, 4), Vector2(40, 110))
			stage.draw_rect(cr, Color(C_WAX, alpha))
			stage.draw_rect(Rect2(cr.position, Vector2(10, cr.size.y)), Color(1, 1, 1, 0.18 * alpha))
			stage.draw_circle(cr.position + Vector2(30, 8), 5, Color(C_WAX.darkened(0.05), alpha))
			stage.draw_line(base + Vector2(0, 6), base + Vector2(0, -4), Color(C_SOOT, alpha), 3.0)
			stage.draw_rect(Rect2(base + Vector2(-48, 114), Vector2(96, 10)), Color(C_GOLD.darkened(0.3), alpha))


## The measuring card behind the wick, with the soot line Charlotte drew for this one.
func _draw_card(base: Vector2, target: float) -> void:
	var card := Rect2(base + Vector2(-120, -FLAME_H - 24), Vector2(240, FLAME_H + 30))
	stage.draw_rect(card, Color(C_PAPER, 0.10))
	stage.draw_rect(card, Color(C_PAPER, 0.25), false, 1.5)
	# singed corners: Charlotte's cards always are
	stage.draw_circle(card.position, 14, Color(C_SOOT, 0.35))
	stage.draw_circle(Vector2(card.end.x, card.position.y), 10, Color(C_SOOT, 0.3))
	var ty := base.y - FLAME_H * target
	var a := Vector2(card.position.x + 18, ty)
	var b := Vector2(card.end.x - 18, ty)
	var x := a.x
	while x < b.x:
		stage.draw_line(Vector2(x, ty), Vector2(minf(x + 10.0, b.x), ty), Color(C_SOOT.lightened(0.55), 0.95), 3.0)
		x += 16.0
	stage.draw_string(_f(font_hand), b + Vector2(10, 7), "small", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, C_PAPER)


func _draw_stage() -> void:
	if state == "title":
		return
	var fb := _f(font_body)
	var fh := _f(font_hand)
	# the desk, with a few scorched pages on it
	stage.draw_rect(Rect2(150, WICK_POS.y + 120, 700, 22), C_WOOD.lightened(0.15))
	stage.draw_rect(Rect2(150, WICK_POS.y + 142, 700, 60), C_WOOD.darkened(0.25))
	for k in 4:
		var px := 190.0 + k * 170.0
		var pr := Rect2(px, WICK_POS.y + 108, 70, 16)
		stage.draw_rect(pr, Color(C_PAPER, 0.85))
		stage.draw_circle(pr.position + Vector2(64, 4), 7, Color(C_SOOT, 0.7))
	# the flame being fed, and the last one settling away to the side
	if state == "play" and cur < wicks.size() and cool <= 0.0:
		var kind := _kind(cur)
		_draw_card(WICK_POS, float(wicks[cur][2]))
		_draw_holder(WICK_POS, kind, 1.0, true)
		_draw_flame(WICK_POS, FLAME_H * clampf(level, 0.0, 1.05), 1.0)
		_draw_holder(WICK_POS, kind, 1.0, false)
		if holding:
			# her hand's warmth, drawn as a faint ring around the wick
			stage.draw_arc(WICK_POS, 30.0 + sin(sway * 8.0) * (0.0 if reduced else 3.0), 0, TAU, 32, Color(C_AMBER, 0.5), 2.0, true)
		var label := "%s: %s" % [_who(cur), String(wicks[cur][1])]
		var w := fh.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
		stage.draw_string(fh, Vector2(WICK_POS.x - w / 2.0, WICK_POS.y + 172), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, C_PAPER)
	if settle_t > 0.0:
		var k := 1.0 - settle_t / SETTLE
		var e := k * k
		var sb := WICK_POS + Vector2(e * 360.0, 0)
		_draw_holder(sb, settle_kind, 1.0 - k, true)
		_draw_flame(sb, FLAME_H * settle_level * (1.0 - k * 0.4), 1.0 - k)
		_draw_holder(sb, settle_kind, 1.0 - k, false)
	# Charlotte's jar: one row per wick, small flames for good ones, a scorch for a flare
	var jar := Rect2(40, 150, 210, 250)
	stage.draw_rect(jar.grow(8), Color(C_PAPER, 0.25))
	stage.draw_rect(jar, Color(C_NIGHT, 0.75))
	stage.draw_rect(Rect2(jar.position + Vector2(30, -18), Vector2(150, 14)), Color(C_GOLD.darkened(0.3), 0.9))
	stage.draw_string(fh, jar.position + Vector2(14, 30), "Charlotte, misc.", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, C_PAPER)
	for i in wicks.size():
		var y := jar.position.y + 56 + i * 24.0
		if y > jar.end.y - 8:
			break
		var col := Color(C_PAPER, 0.95 if i < marks.size() else 0.4)
		stage.draw_string(fh, Vector2(jar.position.x + 14, y + 6), _who(i), HORIZONTAL_ALIGNMENT_LEFT, 110, 19, col)
		if i < marks.size():
			if marks[i] == 0:
				var sc := Vector2(jar.position.x + 150, y)
				stage.draw_circle(sc, 7, Color(C_SOOT.lightened(0.2), 0.9) if flared[i] else Color(C_SOFT, 0.35))
			for m in marks[i]:
				var mx := jar.position.x + 144 + m * 16.0
				stage.draw_colored_polygon(PackedVector2Array([Vector2(mx, y - 9), Vector2(mx + 5, y + 1), Vector2(mx, y + 6), Vector2(mx - 5, y + 1)]), C_AMBER)
		elif i == cur and state == "play":
			stage.draw_string(fh, Vector2(jar.position.x + 140, y + 6), "<", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, C_GOLD)
	if state == "play" and streak >= 2:
		stage.draw_string(fb, Vector2(WICK_POS.x + 130, WICK_POS.y - FLAME_H), "Small x%d" % streak, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, C_GOLD if streak >= 3 else C_SOFT)
	for p in popups:
		var age: float = p[3]
		var pp: Vector2 = p[0] + Vector2(0, -age * 40.0)
		var c2: Color = p[2]
		c2.a = clampf(1.0 - age / 0.9, 0.0, 1.0)
		var txt: String = p[1]
		var tw := fb.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x
		stage.draw_string(fb, pp + Vector2(-tw / 2.0, 0), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 30, c2)
	for e in embers:
		var ea: float = e[2]
		stage.draw_circle(e[0], 3.0, Color(C_AMBER.lerp(C_EMBER, ea), clampf(1.0 - ea, 0.0, 1.0)))
	for h in hearts:
		var ha: float = h[2]
		_draw_heart(h[0], h[3], Color(C_ROSE, clampf(1.0 - ha / 1.2, 0.0, 1.0)))


func _score() -> int:
	if marks.is_empty():
		return 0
	var ratio := float(points) / float(2 * wicks.size())
	var s := 0
	if ratio >= 0.75:
		s = 3
	elif ratio >= 0.5:
		s = 2
	elif ratio >= 0.2:
		s = 1
	# leaving early can't be "a full shelf" yet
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
	var flawless := marks.size() == wicks.size() and perfect == wicks.size()
	var words := ["A few sparks", "Steady hands", "Small and steady", "A full shelf"]
	var closers := [
		"Some of them flared. That still counts. That's how I learned. That's how everybody learns, they just don't say.",
		"Not bad. My teacher would've written 'promising'. From her, that's a medal.",
		"Small and steady. I'd let you light the lanterns in the Hall. I'd let you light MY lanterns. That's big.",
		"A full shelf! Every one small! Look at them. I'm putting this whole night in the jar.",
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
	v.add_child(_label("Small. On purpose." if flawless else words[s], font_title, 46, C_GOLD if flawless else C_ROSE))
	v.add_child(_label(VARIANTS[variant]["name"], font_hand, 22, C_PLUM))
	v.add_child(_label("On the line %d   -   near enough %d   -   of %d wicks   -   best run %d" % [perfect, good, wicks.size(), best_streak], font_body, 18, C_INK))
	var said: String = closers[s]
	if flawless:
		said = "Every single one on the line. Small. On purpose. ...I'm not crying. It's smoke. There's no smoke. Shut up."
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
	results_panel.position = Vector2(WICK_POS.x - results_panel.size.x / 2.0, 370 - results_panel.size.y / 2.0)


func _finish(s: int) -> void:
	if done_emitted:
		return
	done_emitted = true
	finished.emit(s)
	queue_free()
