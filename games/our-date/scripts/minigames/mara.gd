extends Control
## MARA - "Gerald's Rhythm": finding the sandbag's swing with Mara on the training deck, after lights-out.
## Gerald swings on his chain. On a HIT beat, press Space or the mouse as he arrives at your gloves.
## On a STILL beat, let him swing past and keep your hands quiet; Mara counts the breath with you.
## Never punishing: presses far from the moment just whiff (you can try again), a missed hit is only Gerald
## swinging on, and every beat still counts towards the evening. Three sessions take turns (play counter, local only).
## QA: _start(), then per beat _strike_at(seconds off the sweet spot) for "hit" or _keep_still(taps) for "still",
## then _show_results() and _finish(_score()).

signal finished(score: int)

var reduced := false
var who_name := "Mara"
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
const C_GREEN := Color("#6f9a5c")
const C_STRIP := Color("#7fe0c0")
const C_CANVAS := Color("#b89466")
const C_SEAM := Color("#6e5434")
const C_WRAP := Color("#ece4d0")
const C_STEEL := Color("#8f97a3")
const C_DECK := Color("#1b2330")

const CFG_PATH := "user://our_date_games.cfg"   # local only: play counter per game
const PIVOT := Vector2(470, 124)                 # where Gerald's chain hangs from the beam
const CHAIN := 196.0                             # chain length to the top of the bag
const BAG := Vector2(100, 220)                   # Gerald's size
const SWING := 0.42                              # radians either side of straight down
const WIN_PERFECT := 0.09                        # seconds either side of the sweet spot
const WIN_GOOD := 0.2
const WHIFF := 0.4                               # presses further off than this don't count yet
const FLOOR_Y := 600.0
const INTRO := 3.6

# Three sessions. Each beat: [kind ("hit" or "still"), Mara's call]
const VARIANTS := [
	{"name": "Warm-Up", "sub": "find Gerald's swing with %s, after lights-out", "period": 1.8,
	 "intro": "Gerald swings, you meet him. Press as he gets to your gloves. When I say 'still', let him go by.",
	 "beats": [
		["hit", "One! Meet him at the gloves."],
		["hit", "Two! Don't chase him. He comes to you."],
		["hit", "Three! Lovely. Again."],
		["still", "Still. Hands down. Let him go."],
		["hit", "Hit! That one's for the dock crane."],
		["hit", "Hit! For the oranges."],
		["still", "Still. Breathe out. Gerald's breathing too."],
		["hit", "Last one! Make it a good one!"]]},
	{"name": "Wraps On", "sub": "a quicker round, and %s calling it", "period": 1.45,
	 "intro": "Quicker tonight. Wraps on, chin down. Listen for my call. Hit, hit, still.",
	 "beats": [
		["hit", "Hit!"],
		["hit", "Again!"],
		["still", "Still."],
		["hit", "Hit!"],
		["still", "Still. Don't twitch."],
		["hit", "Big one!"],
		["hit", "Hit!"],
		["still", "Still..."],
		["hit", "Hit!"],
		["hit", "Finish him! Kindly!"]]},
	{"name": "Twenty-One", "sub": "mostly still, the hard way, with %s counting", "period": 2.0,
	 "intro": "The hard one. Mostly still, a couple of hits to keep him honest. I'll count the minutes. You watch Gerald.",
	 "beats": [
		["still", "Still. Minute one."],
		["still", "Still. Minute five. I'm skipping ahead."],
		["hit", "Hit! Just to say hello."],
		["still", "Still. Minute ten."],
		["still", "Fifteen. Don't look at me. I'm fine."],
		["hit", "Hit! Gently! He's sleepy."],
		["still", "Still. Twenty."],
		["still", "Twenty-one. ...That one's yours."]]},
]

const PERFECT_LINES := [
	"Right on him! Gerald felt that. Gerald loved that.",
	"Clean! Nadir would underline that. Twice.",
	"That's a proper hit. Ow. For Gerald. He's fine.",
	"Ha! You're a natural. A natural something.",
]
const GOOD_LINES := [
	"Near enough. Gerald's not fussy.",
	"Bit off. He forgives you. He forgives everybody.",
	"That'll do! Feet a bit wider next time.",
]
const MISS_LINES := [
	"Missed him! He doesn't mind. He's got all night.",
	"Whoosh. That's fine. That's a dance now.",
	"He swung on. They always swing on. Next one.",
]
const STILL_LINES := [
	"Still. Lovely. I counted. Were you counting too?",
	"That's it. Let him go by. Breathe.",
	"Ooh. That was a good still. I felt that one.",
]
const FIDGET_LINES := [
	"Hands down! ...Ha. Now you know what it's like being me.",
	"A twitch! Allowed. I twitch every four seconds.",
	"Nearly still. Nearly still counts.",
]
const WHIFF_LINES := [
	"Not yet! Wait for him. He always comes back.",
	"Early! He's still on his way. Patience. Says me.",
]
const STREAK_LINES := [
	"Three in a row! You and Gerald have a thing now.",
	"Six! Okay. You're on the wall. Next to the medals.",
]

var state := "title"            # title, play, results
var variant := 0
var beats: Array = []
var period := 1.8
var cur := 0                    # which beat is up
var beat_t := 0.0               # time into the current swing (0 = far side, period/2 = at your gloves)
var intro := 0.0
var waiting := false            # current beat judged; the next one starts when the swing comes round
var taps := 0                   # presses during a still beat
var marks: Array[int] = []      # per beat: 0 swung on / fidgeted, 1 near enough / nearly still, 2 on him / still
var points := 0
var streak := 0
var best_streak := 0
var punch := 0.0                # glove thrust, seconds left
var thump := 0.0                # bag wobble after a hit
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
		var p := "res://assets/figures/mara_%s.png" % m
		if ResourceLoader.exists(p):
			mood_tex[m] = load(p)
	_pick_variant()

	bg = TextureRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if ResourceLoader.exists("res://assets/art/banner_mara.jpg"):
		bg.texture = load("res://assets/art/banner_mara.jpg")
	elif ResourceLoader.exists("res://assets/bg/dock.jpg"):
		bg.texture = load("res://assets/bg/dock.jpg")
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
	figure.position = Vector2(930, 160)
	add_child(figure)
	_set_mood("neutral", 0.0)

	stage = Control.new()
	stage.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.draw.connect(_draw_stage)
	add_child(stage)

	var head := _label("Gerald's Rhythm: %s" % VARIANTS[variant]["name"], font_title, 34, C_GOLD)
	head.position = Vector2(40, 24)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_child(head)
	var sub := _label(VARIANTS[variant]["sub"] % who_name, font_hand, 20, C_SOFT)
	sub.position = Vector2(42, 70)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	add_child(sub)

	hint_label = _label("HIT: press Space or the mouse as Gerald reaches your gloves.   STILL: let him swing by.", font_body, 17, Color(C_SOFT, 0.85))
	hint_label.position = Vector2(PIVOT.x - 380, 668)
	hint_label.size = Vector2(760, 30)
	hint_label.visible = false
	add_child(hint_label)

	bubble = PanelContainer.new()
	bubble.add_theme_stylebox_override("panel", _box(C_PAPER, 16, C_GREEN, 2))
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.position = Vector2(780, 80)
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
		plays = int(cfg.get_value("mara", "plays", 0))
	variant = posmod(plays, VARIANTS.size())
	beats = (VARIANTS[variant]["beats"] as Array).duplicate(true)
	period = float(VARIANTS[variant]["period"])


func _bump_plays() -> void:
	var cfg := ConfigFile.new()
	cfg.load(CFG_PATH)
	cfg.set_value("mara", "plays", int(cfg.get_value("mara", "plays", 0)) + 1)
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
	v.add_child(_label("Gerald's Rhythm", font_title, 52, C_GOLD))
	v.add_child(_label("Tonight: %s, %d swings" % [VARIANTS[variant]["name"], beats.size()], font_hand, 28, C_SOFT))
	v.add_child(_label("HIT: press Space or the mouse as Gerald arrives at your gloves.\nSTILL: keep your hands quiet and let him swing past.", font_body, 20, C_PAPER))
	v.add_child(_label("(Nothing to lose here. A different round each time you play.)", font_body, 15, Color(C_SOFT, 0.8)))
	var hb := HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	var start := _button("Start", true)
	start.custom_minimum_size = Vector2(180, 52)
	start.pressed.connect(_start)
	hb.add_child(start)
	v.add_child(hb)
	add_child(title_panel)
	title_panel.reset_size()
	title_panel.position = Vector2(PIVOT.x - title_panel.size.x / 2.0, 360 - title_panel.size.y / 2.0)


func _start() -> void:
	if state != "title":
		return
	state = "play"
	title_panel.queue_free()
	hint_label.visible = true
	cur = 0
	beat_t = 0.0
	waiting = false
	taps = 0
	intro = INTRO
	_say(VARIANTS[variant]["intro"], INTRO)
	_bump_plays()


func _begin_beat() -> void:
	waiting = false
	taps = 0
	if cur < beats.size():
		_say(String(beats[cur][1]), period * 0.95)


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
	if state != "play" or intro > 0.0 or waiting or cur >= beats.size():
		return
	if String(beats[cur][0]) == "hit":
		var err := beat_t - period * 0.5
		if absf(err) > WHIFF:
			# too early or late to count: a little air punch, and you can still catch him
			punch = 0.16
			if line_timer <= 0.0 or err < 0.0:
				_say(WHIFF_LINES[cur % WHIFF_LINES.size()], 1.4)
			return
		_strike_at(err)
	else:
		taps += 1
		punch = 0.12
		if taps == 1:
			_set_mood("flustered", 0.8)
			_say(FIDGET_LINES[cur % FIDGET_LINES.size()], 1.4)


## Judge a hit beat, `err` seconds from the moment Gerald reaches your gloves. Tests call this directly.
func _strike_at(err: float) -> void:
	if state != "play" or cur >= beats.size():
		return
	var grade := 0
	if absf(err) <= WIN_PERFECT:
		grade = 2
	elif absf(err) <= WIN_GOOD:
		grade = 1
	var pos := _contact() + Vector2(40, -150)
	match grade:
		2:
			streak += 1
			best_streak = maxi(best_streak, streak)
			popups.append([pos, "On him!", C_GOLD, 0.0])
			_burst(8)
			_set_mood("bright", 1.4)
			if streak == 3 or streak == 6:
				_say(STREAK_LINES[(streak / 3 - 1) % STREAK_LINES.size()], 1.6)
			else:
				_say(PERFECT_LINES[marks.size() % PERFECT_LINES.size()], 1.5)
		1:
			streak = 0
			popups.append([pos, "Near enough", C_SOFT, 0.0])
			_set_mood("neutral", 1.0)
			_say(GOOD_LINES[marks.size() % GOOD_LINES.size()], 1.5)
		_:
			streak = 0
			popups.append([pos, "Swung on", C_SOFT, 0.0])
			_set_mood("neutral", 1.0)
			_say(MISS_LINES[marks.size() % MISS_LINES.size()], 1.5)
	if grade > 0:
		punch = 0.18
		thump = 0.5
	_record(grade)


## Judge a still beat by how many times you pressed during it. Tests call this directly.
func _keep_still(n_taps: int) -> void:
	if state != "play" or cur >= beats.size():
		return
	var grade := 2 if n_taps <= 0 else (1 if n_taps == 1 else 0)
	var pos := Vector2(PIVOT.x, FLOOR_Y - 120)
	if grade == 2:
		streak += 1
		best_streak = maxi(best_streak, streak)
		popups.append([pos, "Still", C_STRIP, 0.0])
		_set_mood("dozing" if VARIANTS[variant]["name"] == "Twenty-One" else "bright", 1.2)
		if streak == 3 or streak == 6:
			_say(STREAK_LINES[(streak / 3 - 1) % STREAK_LINES.size()], 1.6)
		else:
			_say(STILL_LINES[marks.size() % STILL_LINES.size()], 1.5)
	else:
		streak = 0
		popups.append([pos, "Nearly still" if grade == 1 else "Fidget", C_SOFT, 0.0])
		_set_mood("neutral", 0.8)
	_record(grade)


func _record(grade: int) -> void:
	marks.append(grade)
	points += grade
	cur += 1
	waiting = true
	if cur >= beats.size():
		get_tree().create_timer(1.2).timeout.connect(_show_results)


func _burst(n: int) -> void:
	if reduced:
		return
	for k in n:
		var a := randf_range(-PI * 0.9, -PI * 0.1)
		var o := _contact()
		hearts.append([o, Vector2(cos(a), sin(a)) * randf_range(60, 140) + Vector2(0, -40), 0.0, randf_range(9, 15)])


func _process(delta: float) -> void:
	sway += delta
	if state == "play":
		if intro > 0.0:
			intro -= delta
			beat_t = fposmod(beat_t + delta, period)
			if intro <= 0.0:
				beat_t = 0.0
				_begin_beat()
		elif cur < beats.size() or waiting:
			beat_t += delta
			if cur < beats.size() and not waiting and String(beats[cur][0]) == "hit" and beat_t > period * 0.5 + WIN_GOOD:
				_strike_at(99.0)   # he swung past; no harm done
			if beat_t >= period:
				beat_t -= period
				if cur < beats.size() and not waiting and String(beats[cur][0]) == "still":
					_keep_still(taps)
				if cur < beats.size():
					_begin_beat()
				else:
					waiting = false
	elif state == "results" or state == "title":
		beat_t = fposmod(beat_t + delta * 0.6, period)
	punch = maxf(0.0, punch - delta)
	thump = maxf(0.0, thump - delta)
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
	figure.position = Vector2(930 + off, 160)
	stage.queue_redraw()


## Gerald's angle now: far side at the start of a swing, at your gloves halfway through.
func _angle() -> float:
	var amp := SWING
	if state == "results" or state == "title":
		amp = SWING * 0.35
	if reduced and state != "play":
		return 0.0
	var a := -amp * cos(TAU * beat_t / period)
	if thump > 0.0 and not reduced:
		a += sin(thump * 40.0) * 0.03 * thump
	return a


## Where the bag's side meets your gloves at the top of the swing.
func _contact() -> Vector2:
	var top := PIVOT + Vector2(sin(SWING), cos(SWING)) * CHAIN
	var mid := top + Vector2(sin(SWING), cos(SWING)) * BAG.y * 0.5
	return mid + Vector2(BAG.x * 0.5 + 6.0, 0)


func _draw_heart(c: Vector2, s: float, col: Color) -> void:
	stage.draw_circle(c + Vector2(-s * 0.5, -s * 0.2), s * 0.55, col)
	stage.draw_circle(c + Vector2(s * 0.5, -s * 0.2), s * 0.55, col)
	stage.draw_colored_polygon(PackedVector2Array([c + Vector2(-s * 1.02, 0.0), c + Vector2(s * 1.02, 0.0), c + Vector2(0, s * 1.15)]), col)


func _draw_gerald(a: float) -> void:
	var dir := Vector2(sin(a), cos(a))
	var top := PIVOT + dir * CHAIN
	# chain: links along the line from the beam
	var n := 14
	for i in n:
		var p := PIVOT.lerp(top, (float(i) + 0.5) / float(n))
		if i % 2 == 0:
			stage.draw_circle(p, 5.0, Color(C_STEEL, 0.95))
			stage.draw_circle(p, 2.6, C_DECK)
		else:
			stage.draw_line(p - dir * 6.0, p + dir * 6.0, C_STEEL, 3.0, true)
	# the bag, drawn in its own frame (local y runs down the bag)
	stage.draw_set_transform(top, -a, Vector2.ONE)
	var w := BAG.x
	var h := BAG.y
	stage.draw_rect(Rect2(-w * 0.32, -6, w * 0.64, 12), C_SEAM)                         # top cap
	var body := Rect2(-w / 2.0, 6, w, h - 6)
	stage.draw_rect(body, C_CANVAS)
	stage.draw_circle(Vector2(-w / 2.0 + 14, h - 14), 14, C_CANVAS)
	stage.draw_circle(Vector2(w / 2.0 - 14, h - 14), 14, C_CANVAS)
	stage.draw_rect(Rect2(-w / 2.0 + 14, h - 28, w - 28, 28), C_CANVAS)
	stage.draw_rect(Rect2(-w / 2.0, 6, 14, h - 20), Color(0, 0, 0, 0.12))              # soft shading
	stage.draw_rect(Rect2(w / 2.0 - 10, 6, 10, h - 20), Color(1, 1, 1, 0.08))
	for y in [40.0, 120.0, 190.0]:
		var x := -w / 2.0 + 6
		while x < w / 2.0 - 6:
			stage.draw_line(Vector2(x, y), Vector2(x + 6, y), Color(C_SEAM, 0.9), 2.0)
			x += 11.0
	# a patch with a stitched face: Gerald has never once hit back
	var pc := Vector2(4, 82)
	stage.draw_rect(Rect2(pc - Vector2(26, 22), Vector2(52, 44)), Color("#a3825a"))
	stage.draw_rect(Rect2(pc - Vector2(26, 22), Vector2(52, 44)), C_SEAM, false, 1.5)
	if state == "play" and cur < beats.size() and String(beats[cur][0]) == "still":
		stage.draw_arc(pc + Vector2(-10, -4), 5, 0.2, PI - 0.2, 6, C_SEAM, 2.0)     # eyes closed: still
		stage.draw_arc(pc + Vector2(10, -4), 5, 0.2, PI - 0.2, 6, C_SEAM, 2.0)
	else:
		stage.draw_circle(pc + Vector2(-10, -5), 3.0, C_SEAM)                          # eyes open: ready
		stage.draw_circle(pc + Vector2(10, -5), 3.0, C_SEAM)
	stage.draw_arc(pc + Vector2(0, 4), 9, 0.3, PI - 0.3, 8, C_SEAM, 2.0)
	stage.draw_string(_f(font_hand), Vector2(-w / 2.0 + 14, h - 30), "GERALD", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(C_SEAM, 0.9))
	stage.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_gloves() -> void:
	var c := _contact()
	var reach := 0.0
	if punch > 0.0 and not reduced:
		reach = sin(punch / 0.18 * PI) * 22.0
	for k in 2:
		var p := c + Vector2(44.0 - reach + k * 18.0, -26.0 + k * 52.0)
		stage.draw_circle(p, 24.0, C_WRAP)
		stage.draw_circle(p, 24.0, Color(C_INK, 0.5), false, 2.0)
		for j in 3:
			var y := p.y - 12.0 + j * 10.0
			stage.draw_line(Vector2(p.x - 18, y), Vector2(p.x + 18, y + 4), Color(C_INK, 0.25), 2.0)
		stage.draw_rect(Rect2(p + Vector2(14, -12), Vector2(36, 24)), C_WRAP)


func _draw_stage() -> void:
	if state == "title":
		return
	var fb := _f(font_body)
	var fh := _f(font_hand)
	# the beam and the deck, with its night floor strips
	stage.draw_rect(Rect2(PIVOT.x - 150, PIVOT.y - 18, 300, 16), Color("#3b4352"))
	stage.draw_rect(Rect2(PIVOT.x - 8, PIVOT.y - 6, 16, 10), C_STEEL)
	stage.draw_rect(Rect2(130, FLOOR_Y, 760, 6), Color(C_DECK, 0.9))
	var glow := 0.55 + (0.0 if reduced else 0.15 * sin(sway * 1.3))
	for k in 3:
		var y := FLOOR_Y + 14.0 + k * 9.0
		stage.draw_line(Vector2(150 + k * 30, y), Vector2(870 - k * 30, y), Color(C_STRIP, glow * (0.8 - k * 0.2)), 2.0)
	# the target: a soft ring where Gerald meets your gloves; it warms as he comes in
	var c := _contact()
	if state == "play" and intro <= 0.0 and cur < beats.size() and not waiting:
		var kind := String(beats[cur][0])
		var near := clampf(1.0 - absf(beat_t - period * 0.5) / (period * 0.5), 0.0, 1.0)
		if kind == "hit":
			stage.draw_arc(c, 30.0 + 26.0 * (1.0 - near), 0, TAU, 40, Color(C_GOLD, 0.25 + 0.7 * near), 4.0, true)
			stage.draw_circle(c, 7.0, Color(C_GOLD, 0.35 + 0.6 * near))
		else:
			# a breath ring under Gerald: in, then out, over one swing
			var br := 34.0 + 30.0 * sin(PI * beat_t / period)
			var bc := Vector2(PIVOT.x, FLOOR_Y - 60)
			stage.draw_arc(bc, br, 0, TAU, 48, Color(C_STRIP, 0.75), 3.0, true)
			stage.draw_string(fh, bc + Vector2(-26, 8), "still", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(C_STRIP, 0.95))
	# Gerald, then your gloves
	var sa := _angle()
	var st := PIVOT + Vector2(sin(sa), cos(sa)) * (CHAIN + BAG.y * 0.5)
	stage.draw_colored_polygon(PackedVector2Array([Vector2(st.x - 50, FLOOR_Y + 2), Vector2(st.x + 50, FLOOR_Y + 2), Vector2(st.x + 36, FLOOR_Y + 10), Vector2(st.x - 36, FLOOR_Y + 10)]), Color(0, 0, 0, 0.3))
	_draw_gerald(sa)
	_draw_gloves()
	# the round card on the wall: one row per beat, a fist or a circle, then her marks
	var card := Rect2(40, 140, 220, 290)
	stage.draw_rect(card.grow(6), Color("#3b4352"))
	stage.draw_rect(card, C_PAPER)
	stage.draw_string(fh, card.position + Vector2(14, 30), "Tonight's round", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, C_INK)
	for i in beats.size():
		var y := card.position.y + 54 + i * 23.0
		if y > card.end.y - 6:
			break
		var done := i < marks.size()
		var col := Color(C_INK, 0.95 if done else 0.4)
		var kind := String(beats[i][0])
		stage.draw_string(fh, Vector2(card.position.x + 14, y + 6), "hit" if kind == "hit" else "still", HORIZONTAL_ALIGNMENT_LEFT, 80, 19, col)
		if done:
			if marks[i] == 0:
				stage.draw_arc(Vector2(card.position.x + 148, y), 6, 0, TAU, 12, Color(C_INK, 0.5), 1.5)
			for m in marks[i]:
				var mx := card.position.x + 130 + m * 16.0
				_draw_heart(Vector2(mx, y - 2), 5.0, C_GREEN)
		elif i == cur and state == "play":
			stage.draw_string(fh, Vector2(card.position.x + 130, y + 6), "<", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, C_ROSE)
	if state == "play" and streak >= 2:
		stage.draw_string(fb, Vector2(c.x + 80, c.y - 120), "In rhythm x%d" % streak, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, C_GOLD if streak >= 3 else C_SOFT)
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
	var ratio := float(points) / float(2 * beats.size())
	var s := 0
	if ratio >= 0.75:
		s = 3
	elif ratio >= 0.5:
		s = 2
	elif ratio >= 0.2:
		s = 1
	# stopping early can't be "on the wall" yet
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
	if is_instance_valid(title_panel):
		title_panel.queue_free()
	enough_btn.visible = false
	hint_label.visible = false
	bubble.visible = false
	var s := _score()
	var full := marks.count(2)
	var near := marks.count(1)
	var flawless := marks.size() == beats.size() and full == beats.size()
	var words := ["Gerald swung on", "Warmed up", "Good rhythm", "On the wall"]
	var closers := [
		"You and Gerald are still getting to know each other. That's how it started with me too.",
		"Not bad! Nadir would say 'adequate'. From Nadir, that's a hug.",
		"Good rhythm. Gerald liked you. I can tell. He's not moving.",
		"On the wall! Next to my medals! Above the pie ribbon, even!",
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
	v.add_child(_label("Every one" if flawless else words[s], font_title, 46, C_GOLD if flawless else C_ROSE))
	v.add_child(_label(VARIANTS[variant]["name"], font_hand, 22, C_PLUM))
	v.add_child(_label("Spot on %d   -   near enough %d   -   of %d swings   -   best run %d" % [full, near, beats.size(), best_streak], font_body, 18, C_INK))
	var said: String = closers[s]
	if flawless:
		said = "Every hit, every still. ...I need to sit down. With you. Twenty-one minutes. Starting now."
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
	results_panel.position = Vector2(PIVOT.x - results_panel.size.x / 2.0, 370 - results_panel.size.y / 2.0)


func _finish(s: int) -> void:
	if done_emitted:
		return
	done_emitted = true
	finished.emit(s)
	queue_free()
