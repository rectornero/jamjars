extends Control
## Shared screen for the Shed minigames (games 4 to 6; 1 to 3 may use it too).
## Host contract (agreed with the build thread, 7 Dec 14:55):
##   var mg = load("res://scripts/minigames/<id>.gd").new(); add_child(mg); mg.setup(main, plant)
##   mg.finished(result) -> the host adds result.mulch to the "mulch" resource, saves, frees mg.
## A minigame never touches the garden or the plot: it only reads the plant Dictionary.
##
## Each game overrides: game_id(), title(), how_to(), _start(), _step(dt), _ratio(),
## _draw_game(), and the input hooks _on_press(down) / _on_mouse(pos, button, down) / _on_aim(pos).
## The rules run without main (headless tests call begin(plant) and step(dt)); m is only
## used for fonts, sounds, buttons and plant drawing.

const K := preload("res://scripts/minigames/mini_kit.gd")
const D := preload("res://scripts/data.gd")
const GardenT := preload("res://scripts/garden.gd")
const FxT := preload("res://scripts/fx/mini_fx.gd")

# Pastel Metal, as stage.gd and the UI overhaul (ui-overhaul/mockups, 7 Dec)
const INK := Color("#1d1024")
const VELVET := Color("#1c0d24")      # Grave Velvet header
const CHIP := Color("#2d1838")
const CHIP_EDGE := Color("#4a2d5a")
const SPECTRE := Color("#f1d6ff")
const BLOOD := Color("#c2243b")
const EMBER := Color("#ff9a3c")
const LILAC := Color("#c9a6dc")
const MINT := Color("#bfe3c8")
const PEACH := Color("#ffc8a8")
const BONE := Color("#efe3d3")
const HEADER_H := 64.0
const BACK_RECT := Rect2(1204, 6, 56, 52)

signal finished(result: Dictionary)

var m                          # main.gd (fonts, sounds, plant drawing); null in tests
var plant: Dictionary = {}
var ty := "epic"
var wild := false
var lives := 1
var max_lives := 1
var win_bonus := 0.0           # seconds added to timing windows by scars
var state := "intro"           # intro, play, end
var st := 0.0                  # seconds in the current state
var t := 0.0                   # seconds of play
var duration := 20.0           # play time; 0 = the game ends itself
var score := 0
var res: Dictionary = {}
var fx := FxT.new()            # shared juice (scripts/fx/mini_fx.gd): cosmetic only
var streak := 0                # good hits in a row, for the glints at milestones
var score_seen := 0
var score_pop := 0.0           # 1 -> 0 after the score ticks up
var words: Array = []          # [text, pos, age, colour]
var shake := 0.0
var flash := 0.0
var hurt := 0.0                # lilac smoke tint after a lost life
var held := false              # the one button (Space / left mouse) is down
var mouse := Vector2(640, 400)
var sounds := {}               # this screen's own sound players
var left := false              # finished already emitted

# ------------------------------------------------------------------ to override

func game_id() -> String:
	return "minigame"

func title() -> String:
	return "MINIGAME"

## One line under the title: how to play with this plant's type.
func how_to() -> String:
	return ""

func _start() -> void:
	pass

func _step(_dt: float) -> void:
	pass

## 0..1 for grading (same thresholds as the Shout-Off).
func _ratio() -> float:
	return 0.0

func _draw_game() -> void:
	pass

func _on_press(_down: bool) -> void:
	pass

func _on_mouse(_pos: Vector2, _button: int, _down: bool) -> void:
	pass

func _on_aim(_pos: Vector2) -> void:
	pass

# ------------------------------------------------------------------ flow

func setup(main, p: Dictionary) -> void:
	m = main
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	fx.on = true
	begin(p)
	grab_focus.call_deferred()

## Reads the three knobs from the plant and resets the game. Safe without main.
func begin(p: Dictionary) -> void:
	plant = p
	ty = K.type_of(p)
	wild = K.is_wild(p)
	max_lives = K.lives(p)
	lives = max_lives
	win_bonus = K.scar_bonus(p)
	score = 0
	t = 0.0
	res = {}
	left = false
	held = false
	fx.clear()
	streak = 0
	score_seen = 0
	score_pop = 0.0
	words.clear()
	_start()
	_enter("intro")

func _enter(s: String) -> void:
	state = s
	st = 0.0

func play_now() -> void:
	if state == "intro":
		_enter("play")

## Ends the round and stamps the grade. Called by the timer, by lost lives, or by the game.
func end_round() -> void:
	if state == "end":
		return
	var gr := K.grade_from_ratio(_ratio())
	res = K.result(game_id(), gr, score)
	_enter("end")
	fx.calm = _reduced()
	fx.end_card(gr)               # confetti by grade; CRACKED gets one sad leaf
	if gr == 2:
		_sfx("crowd")
		_flash(0.5)
		_kick(10)
	elif gr == -1:
		_sfx("crack")
	else:
		_sfx("riff")

func _leave(quit: bool) -> void:
	if left:
		return
	left = true
	if quit or res.is_empty():
		res = K.result(game_id(), -1, score, true)
	emit_signal("finished", res)

## Rules tick, used by _process and by headless tests.
func step(dt: float) -> void:
	st += dt
	if state == "intro" and st > 2.6:
		_enter("play")
	elif state == "play":
		t += dt
		_step(dt)
		if duration > 0.0 and t >= duration:
			end_round()
	_tick_fx(dt)

func lose_life(at: Vector2) -> void:
	if state != "play":
		return
	lives -= 1
	hurt = 1.0
	_sfx("crack")
	streak = 0
	fx.miss(at)                   # grey puff, red flash at the screen edge
	_kick(6)
	if lives <= 0:
		end_round()

## Every hit: power chord, sparks and a ring in the plant's type colour (a few sparks in its
## petal colour too), shake 4, and glints when the streak reaches a milestone.
func hit_fx(at: Vector2, perfect := false) -> void:
	fx.hit(at, D.TYPES[ty].tint.lightened(0.3), perfect)
	fx.sparks(at, D.SPECIES[plant.species].petal, 4)
	streak += 1
	if streak in [3, 5, 8] or (streak >= 10 and streak % 5 == 0):
		fx.glints(at + Vector2(0, -56), EMBER.lightened(0.45), mini(3 + int(streak * 0.25), 7), 56.0)
	_kick(4)
	_sfx("chord" if perfect else "hit_" + ty)

func pop(text: String, at: Vector2, col := BONE) -> void:
	words.append([text, at, 0.0, col])

## Same verbs as the build thread's mg_base.gd, so the Shed hub and its tests drive both alike.
func start() -> void:
	play_now()

func _end() -> void:
	if state == "intro":
		play_now()
	end_round()

func _base_input(e: InputEvent) -> bool:
	if e is InputEventKey:
		_unhandled_key_input(e)
	else:
		_gui_input(e)
	return true

# ------------------------------------------------------------------ engine glue

func _process(dt: float) -> void:
	step(dt)
	queue_redraw()

func _tick_fx(dt: float) -> void:
	shake = maxf(0.0, shake - dt * 30.0)
	flash = maxf(0.0, flash - dt * 2.0)
	hurt = maxf(0.0, hurt - dt * 1.5)
	fx.calm = _reduced()
	fx.update(dt)
	if score != score_seen:
		score_pop = 1.0 if score > score_seen and not _reduced() else 0.0
		score_seen = score
	score_pop = maxf(0.0, score_pop - dt * 4.0)
	for w in words:
		w[2] += dt
	words = words.filter(func(w): return w[2] < 0.9)

func _reduced() -> bool:
	return m != null and m.reduce_motion

func _kick(a: float) -> void:
	if not _reduced():
		shake = maxf(shake, a)

func _flash(a: float) -> void:
	if not _reduced():
		flash = a

func _burst(at: Vector2, n: int, col: Color, smoke := false) -> void:
	if m == null:
		return
	if smoke:
		fx.puff(at, int(mini(n, 16) * 0.5), col)
	else:
		fx.sparks(at, col, mini(n, 14))

## Plays main's shared sound if it has one, else a player owned by this screen.
## (Never caches our own players in main.audio: they die with this screen.)
func _sfx(n: String) -> void:
	if m == null:
		return
	if m.audio.has(n) and is_instance_valid(m.audio[n]):
		m._sfx(n)
		return
	if not sounds.has(n):
		var path := "res://assets/audio/%s.wav" % n
		if not ResourceLoader.exists(path):
			return
		var p := AudioStreamPlayer.new()
		p.stream = load(path)
		p.volume_db = -6.0
		p.max_polyphony = 3
		add_child(p)
		sounds[n] = p
	sounds[n].play()

# ------------------------------------------------------------------ input

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		mouse = e.position
		if state == "play":
			_on_aim(e.position)
	elif e is InputEventMouseButton:
		mouse = e.position
		if e.pressed and e.button_index == MOUSE_BUTTON_LEFT and BACK_RECT.has_point(e.position):
			_leave(state != "end")
			accept_event()
			return
		match state:
			"intro":
				if e.pressed:
					play_now()
			"play":
				if e.button_index == MOUSE_BUTTON_LEFT:
					held = e.pressed
					_on_press(e.pressed)
				_on_mouse(e.position, e.button_index, e.pressed)
			"end":
				if e.pressed and st > 0.25:
					_leave(false)
		accept_event()

func _unhandled_key_input(e: InputEvent) -> void:
	if not (e is InputEventKey) or e.echo:
		return
	if e.keycode == KEY_ESCAPE and e.pressed:
		_leave(state != "end")
	elif e.keycode == KEY_SPACE or e.keycode == KEY_ENTER or e.keycode == KEY_UP or e.keycode == KEY_W:
		match state:
			"intro":
				if e.pressed:
					play_now()
			"play":
				held = e.pressed
				_on_press(e.pressed)
			"end":
				if e.pressed and st > 0.25:
					_leave(false)
	else:
		return
	get_viewport().set_input_as_handled()

# ------------------------------------------------------------------ drawing

func _draw() -> void:
	var off := Vector2(randf_range(-shake, shake), randf_range(-shake, shake)) if shake > 0 else Vector2.ZERO
	draw_set_transform(off)
	_draw_game()
	fx.draw(self, size)            # particles and the edge flash, under the words and the HUD
	for w in words:
		var u: float = w[2] / 0.9
		var sc := 1.0 if _reduced() else 1.0 + 0.5 * pow(maxf(0.0, 1.0 - w[2] / 0.16), 2.0)   # pops in, then drifts up
		draw_set_transform(off + w[1] + Vector2(0, -44.0 * (1.0 - (1.0 - u) * (1.0 - u))), 0.0, Vector2(sc, sc))
		text(Vector2.ZERO, w[0], m.metal, 26, Color(w[3], clampf((1.0 - u) * 2.2, 0, 1)), true)
	draw_set_transform(Vector2.ZERO)
	if hurt > 0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(LILAC, hurt * 0.18))
	if flash > 0:
		draw_rect(Rect2(Vector2.ZERO, size), Color(1, 0.85, 0.7, flash * 0.6))
	_draw_header()
	if state == "intro":
		_draw_intro()
	elif state == "end":
		_draw_end()

func text(pos: Vector2, s: String, font: Font, fs: int, col: Color, center := false, w := -1.0) -> void:
	var x: float = pos.x
	if center:
		x -= font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 2.0
	draw_string(font, Vector2(x, pos.y), s, HORIZONTAL_ALIGNMENT_LEFT, w, fs, col)

func outlined(pos: Vector2, s: String, font: Font, fs: int, col: Color, edge := INK, center := true) -> void:
	var x: float = pos.x
	if center:
		x -= font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 2.0
	draw_string_outline(font, Vector2(x, pos.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, edge)
	draw_string(font, Vector2(x, pos.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

var _chip_sb: StyleBoxFlat     # built once, not on every draw
var _panel_sb: StyleBoxFlat

func chip(r: Rect2) -> void:
	if _chip_sb == null:
		_chip_sb = StyleBoxFlat.new()
		_chip_sb.bg_color = CHIP
		_chip_sb.border_color = CHIP_EDGE
		_chip_sb.set_border_width_all(2)
		_chip_sb.set_corner_radius_all(10)
	draw_style_box(_chip_sb, r)

func panel(r: Rect2) -> void:
	if _panel_sb == null:
		_panel_sb = StyleBoxFlat.new()
		_panel_sb.bg_color = Color(VELVET, 0.96)
		_panel_sb.border_color = LILAC
		_panel_sb.set_border_width_all(3)
		_panel_sb.set_corner_radius_all(14)
		_panel_sb.shadow_color = Color(0, 0, 0, 0.5)
		_panel_sb.shadow_size = 12
	var sb := _panel_sb
	draw_style_box(sb, r)
	# thorns along the top and bottom edges
	var n := int(r.size.x / 34.0)
	for i in n:
		var x: float = r.position.x + 20.0 + i * (r.size.x - 40.0) / maxf(1.0, n - 1)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 6, r.position.y + 2), Vector2(x, r.position.y - 12), Vector2(x + 6, r.position.y + 2)]), LILAC)
		draw_colored_polygon(PackedVector2Array([Vector2(x - 6, r.end.y - 2), Vector2(x, r.end.y + 12), Vector2(x + 6, r.end.y - 2)]), LILAC)

func skull(at: Vector2, r: float, col: Color) -> void:
	draw_circle(at, r, col)
	draw_rect(Rect2(at.x - r * 0.55, at.y + r * 0.5, r * 1.1, r * 0.6), col)
	draw_colored_polygon(PackedVector2Array([at + Vector2(-r * 0.6, -r * 0.5), at + Vector2(-r * 1.5, -r * 1.6), at + Vector2(-r * 0.2, -r * 0.9)]), col)
	draw_colored_polygon(PackedVector2Array([at + Vector2(r * 0.6, -r * 0.5), at + Vector2(r * 1.5, -r * 1.6), at + Vector2(r * 0.2, -r * 0.9)]), col)
	draw_circle(at + Vector2(-r * 0.38, 0), r * 0.26, INK)
	draw_circle(at + Vector2(r * 0.38, 0), r * 0.26, INK)

## Draws the chosen plant through main's sprite code (its skin shows when skins land).
func draw_plant(at: Vector2, sc: float, anim := "", flip := false, rot := 0.0) -> void:
	if m == null:
		return
	var keep_cv = m.cv
	m.cv = self
	m.sprite_anim = anim
	draw_set_transform(at, rot, Vector2(-sc if flip else sc, sc))
	m._draw_plant(Vector2.ZERO, plant, 1.0, 0.0 if _reduced() else sin(m.t_total * 2.1) * 0.06)
	draw_set_transform(Vector2.ZERO)
	m.sprite_anim = ""
	m.cv = keep_cv

## A flower pot under the plant (Crowd Surf carries it, pot and all).
func draw_pot(at: Vector2, w: float) -> void:
	var h := w * 0.7
	draw_colored_polygon(PackedVector2Array([at + Vector2(-w / 2, 0), at + Vector2(w / 2, 0), at + Vector2(w * 0.36, h), at + Vector2(-w * 0.36, h)]), Color("#b86b4b"))
	draw_rect(Rect2(at + Vector2(-w * 0.56, -6), Vector2(w * 1.12, 12)), Color("#9a5038"))
	draw_polyline(PackedVector2Array([at + Vector2(-w / 2, 0), at + Vector2(-w * 0.36, h), at + Vector2(w * 0.36, h), at + Vector2(w / 2, 0)]), INK, 2.0)

func dusk(top := Color("#3a2347"), bottom := Color("#0f0814")) -> void:
	var bands := 20
	for i in bands:
		var k := float(i) / bands
		draw_rect(Rect2(0, size.y * k, size.x, size.y / bands + 1), top.lerp(bottom, k))

func _draw_header() -> void:
	draw_rect(Rect2(0, 0, size.x, HEADER_H), VELVET)
	for i in int(size.x / 26.0) + 1:
		var x := i * 26.0
		draw_colored_polygon(PackedVector2Array([Vector2(x, HEADER_H - 1), Vector2(x + 5, HEADER_H + 9), Vector2(x + 10, HEADER_H - 1)]), VELVET)
	text(Vector2(24, 34), title(), m.metal, 30, SPECTRE)
	text(Vector2(26, 54), "%s · %s%s" % [GardenT.form_name(plant), D.TYPES[ty].name, " · wild" if wild else ""], m.rocker, 14, EMBER)
	# HUD chips: lives, time, score
	var x := 640.0
	chip(Rect2(x, 12, 40 + max_lives * 34, 40))
	for i in max_lives:
		skull(Vector2(x + 34 + i * 34, 32), 9, BONE if i < lives else Color(CHIP_EDGE, 1))
	x += 56 + max_lives * 34
	if duration > 0.0:
		chip(Rect2(x, 12, 104, 40))
		var left := maxf(0.0, duration - t)
		text(Vector2(x + 52, 40), "%d s" % ceili(left), m.rocker, 17, BONE, true)
		x += 120
	chip(Rect2(x, 12, 150, 40))
	var sp := 1.0 + 0.22 * score_pop * score_pop       # the score pops when it ticks up
	draw_set_transform(Vector2(x + 75, 34), 0.0, Vector2(sp, sp))
	text(Vector2(0, 6), _score_text(), m.rocker, 17, BONE.lerp(EMBER, score_pop), true)
	draw_set_transform(Vector2.ZERO)
	# back to the Shed: a square icon chip, top right
	chip(BACK_RECT)
	var c := BACK_RECT.get_center() + Vector2(0, -6)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-13, 0), c + Vector2(0, -12), c + Vector2(13, 0)]), BONE)
	draw_rect(Rect2(c + Vector2(-9, 0), Vector2(18, 12)), BONE)
	draw_rect(Rect2(c + Vector2(-3, 4), Vector2(6, 8)), CHIP)
	text(BACK_RECT.get_center() + Vector2(0, 22), "Shed", m.rocker, 12, BONE, true)

func _score_text() -> String:
	return "Score %d" % score

func _draw_intro() -> void:
	var r := Rect2(340, 200, 600, 320)
	panel(r)
	outlined(Vector2(640, 270), title(), m.metal, 52, SPECTRE)
	text(Vector2(640, 314), K.form_title(plant), m.rocker, 20, EMBER, true)
	var how := how_to()
	how = how.substr(0, 1).to_upper() + how.substr(1)
	draw_multiline_string(m.body, Vector2(380, 366), how, HORIZONTAL_ALIGNMENT_LEFT, 520, 18, 2, BONE)
	text(Vector2(380, 424), "%d %s · timing +%d ms from scars%s" % [max_lives, "life" if max_lives == 1 else "lives", roundi(win_bonus * 1000.0), " · wild twist on" if wild else ""], m.body, 16, LILAC, false, 520)
	var blink := 1.0 if _reduced() else 0.6 + 0.4 * sin(st * 6.0)
	outlined(Vector2(640, 490), "Click or Space to start", m.metal, 26, Color(EMBER, blink))

func _draw_end() -> void:
	var r := Rect2(300, 190, 680, 340)
	panel(r)
	var gr: int = res.grade
	var stamp := "%s: %s" % [K.form_title(plant), res.grade_name]
	var fs := 40
	while m.metal.get_string_size(stamp, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > 620 and fs > 20:
		fs -= 2
	var col := EMBER if gr == 2 else (SPECTRE if gr == 1 else (MINT if gr == 0 else LILAC))
	var sc := 1.0 if _reduced() else 1.0 + 0.6 * pow(maxf(0.0, 1.0 - st / 0.4), 2.0)   # the stamp eases down
	draw_set_transform(Vector2(640, 290), -0.04, Vector2(sc, sc))
	text(Vector2(4, 4), stamp, m.metal, fs, BLOOD, true)   # Blood Oath drop shadow
	text(Vector2(0, 0), stamp, m.metal, fs, col, true)
	draw_set_transform(Vector2.ZERO)
	text(Vector2(640, 350), _end_line(), m.body, 20, BONE, true)
	var mp := 1.0 if _reduced() or st < 0.2 else 1.0 + 0.3 * pow(maxf(0.0, 1.0 - (st - 0.2) / 0.3), 2.0)   # the payout pops a beat later
	draw_set_transform(Vector2(640, 408), 0.0, Vector2(mp, mp))
	outlined(Vector2(0, 12), "+%d Mulch" % res.mulch, m.metal, 34, MINT)
	draw_set_transform(Vector2.ZERO)
	text(Vector2(640, 456), "for Grimgor's Back-Room Wardrobe at the Merch Stand", m.body, 16, LILAC, true)
	if st > 0.25:
		text(Vector2(640, 500), "Click or Space: back to the Shed", m.rocker, 18, EMBER, true)

func _end_line() -> String:
	return "Score %d" % score
