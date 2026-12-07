extends Control
## The Shed's minigame hub (minigames-spec v3, Nero 14:53: "6 simple minigames, and you play them
## with the plants you currently have available in your garden"). Pick a game, then one living
## plant from the plot. The game gets a COPY of the plant, so nothing in the run ever changes.
## The host (this hub) pays Mulch by grade and frees the game node. No caps, streaks or timers.

const D := preload("res://scripts/data.gd")
const GardenT := preload("res://scripts/garden.gd")

const INK := Color("#1d1024")
const BONE := Color("#efe3d3")
const EMBER := Color("#ff9a3c")
const MINT := Color("#bfe3c8")
const LILAC := Color("#c9a6dc")
const BLOOD := Color("#c2243b")

## The six, in build order. The last three come from the minigames thread; until their scripts
## exist they show as "coming" (spec: "the jam ships with 3 and lists the rest as coming").
const GAMES := [
	{"id": "thorn_duel", "name": "Thorn Duel", "play": "Block Grimgor's old scarecrow high or low. Dead on time is a counter.", "keys": "Up / Down", "flowers": false},
	{"id": "rehearsal", "name": "Rehearsal", "play": "Sing your plant's Shout-Off song solo for the crowd.", "keys": "Space (hold the long notes)", "flowers": true},
	{"id": "headbang", "name": "Headbang", "play": "Hit every beat while the tempo climbs. Miss and the neck gives up.", "keys": "Space", "flowers": false},
	{"id": "thorn_toss", "name": "Thorn Toss", "play": "Fling thorns at the tin cans Grimgor lines up on the fence.", "keys": "Mouse", "flowers": false},
	{"id": "crowd_surf", "name": "Crowd Surf", "play": "Pot and all, surf a crowd of Skulled Ones. Mind the gaps.", "keys": "Space", "flowers": false},
	{"id": "glass_scream", "name": "Glass Scream", "play": "Hold the scream, release in the sweet zone, shatter Vex's quince jars.", "keys": "Hold Space", "flowers": false},
]
const STYLE := {"pit": "fast", "epic": "galloping", "grim": "tricky", "doom": "slow and heavy"}

var m
var step := "games"           # games, plants
var game := {}
var hover := -1
var plants: Array = []        # copies, never the plot's own dictionaries
var game_node: Control
var last := {}                # the last result, shown on the plant step
var last_t := 0.0

func setup(main) -> void:
	m = main
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

func open() -> void:
	visible = true
	step = "games"
	last = {}
	queue_redraw()

func close() -> void:
	visible = false
	if m.screen == "play":
		m._refresh()

static func available(id: String) -> bool:
	return ResourceLoader.exists("res://scripts/minigames/%s.gd" % id)

## Living plants in the current plot, grandest first. Between runs: last year's survivors; with no
## garden at all, a seedling of every unlocked species, so the Shed is never empty.
func _plants_for(g_: Dictionary) -> Array:
	var out: Array = []
	if m.g != null:
		for c in m.g.cells:
			if c.type == "plant":
				out.append(c.duplicate(true))
	if out.is_empty():
		for sp in m._unlocked():
			out.append({"type": "plant", "species": sp, "form": "S", "graft": "", "scars": 0, "water": 1, "still": 0, "calm": 0})
	if not g_.flowers:
		out = out.filter(func(c): return D.SPECIES[c.species].kind != "flower")
	out.sort_custom(func(a, b): return GardenT.stage(a) * 10 + a.get("scars", 0) > GardenT.stage(b) * 10 + b.get("scars", 0))
	return out.slice(0, 24)

static func lives_of(c: Dictionary) -> int:
	return 3 if c.form == "W" else GardenT.stage(c) + 1

static func window_ms(c: Dictionary) -> int:
	return roundi((0.10 + 0.015 * mini(c.get("scars", 0), 2)) * 1000.0)

func _card_rect(i: int) -> Rect2:
	if step == "games":
		return Rect2(70 + (i % 3) * 390, 150 + (i / 3) * 236, 360, 212)
	return Rect2(60 + (i % 8) * 146, 196 + (i / 8) * 168, 136, 158)

func _back_rect() -> Rect2:
	return Rect2(1080, 640, 150, 46)

func _count() -> int:
	return GAMES.size() if step == "games" else plants.size()

func _gui_input(e: InputEvent) -> void:
	if game_node != null:
		return
	if e is InputEventMouseMotion:
		var h := -1
		for i in _count():
			if _card_rect(i).has_point(e.position):
				h = i
		if h != hover:
			hover = h
			queue_redraw()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if _back_rect().has_point(e.position):
			_back()
			return
		for i in _count():
			if _card_rect(i).has_point(e.position):
				_choose(i)
				return

func _unhandled_key_input(e: InputEvent) -> void:
	if not visible or game_node != null or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	get_viewport().set_input_as_handled()
	if e.keycode == KEY_ESCAPE:
		_back()
	elif e.keycode >= KEY_1 and e.keycode <= KEY_9:
		var i: int = e.keycode - KEY_1
		if i < _count():
			_choose(i)

func _back() -> void:
	m._sfx("chord")
	if step == "plants":
		step = "games"
		hover = -1
		queue_redraw()
	else:
		close()

func _choose(i: int) -> void:
	if step == "games":
		var gm: Dictionary = GAMES[i]
		if not available(gm.id):
			m._toast("%s is still on the workbench. Coming soon." % gm.name)
			return
		game = gm
		plants = _plants_for(gm)
		step = "plants"
		hover = -1
		last = {}
		m._sfx("chord")
		queue_redraw()
	else:
		_launch(plants[i])

func _launch(c: Dictionary) -> void:
	var node = load("res://scripts/minigames/%s.gd" % game.id).new()
	game_node = node
	add_child(node)
	node.setup(m, c.duplicate(true))
	node.finished.connect(_on_finished)
	m._sfx("riff")

func _on_finished(res: Dictionary) -> void:
	var pay: int = int(res.get("mulch", 0))
	if pay > 0 and m.gacha != null:
		m.gacha.add_resource("mulch", pay)
		m._toast("+%d Mulch from %s. Mulch now %d." % [pay, game.name, m._mulch()])
	if game_node != null:
		game_node.queue_free()
		game_node = null
	last = res
	last_t = 0.0
	queue_redraw()

func _process(dt: float) -> void:
	if visible and game_node == null:
		last_t += dt
		queue_redraw()

# ================================================================= drawing

func _text(pos: Vector2, s: String, font: Font, fs: int, col: Color, center := false, width := -1.0) -> void:
	if center:
		draw_string(font, Vector2(pos.x - 2000, pos.y), s, HORIZONTAL_ALIGNMENT_CENTER, 4000, fs, col)
	else:
		draw_string(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, width, fs, col)

func _wrap(pos: Vector2, s: String, font: Font, fs: int, col: Color, width: float) -> void:
	draw_multiline_string(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, width, fs, -1, col)

func _plant(at: Vector2, c: Dictionary, sc: float) -> void:
	var keep_cv = m.cv
	m.cv = self
	m.rage = 0.0
	m.sprite_anim = ""
	m._draw_plant(at, c, sc, sin(m.t_total * 2.1 + at.x) * 0.06)
	m.cv = keep_cv

func _draw() -> void:
	if game_node != null:
		return
	for i in 20:
		var t := float(i) / 20
		draw_rect(Rect2(0, 720 * t, 1280, 37), Color("#3a2347").lerp(Color("#0f0814"), t))
	# shed planks and a thorn line under the title
	for i in 9:
		draw_rect(Rect2(i * 146, 0, 3, 720), Color(0, 0, 0, 0.18))
	for i in 40:
		draw_colored_polygon(PackedVector2Array([Vector2(i * 33, 112), Vector2(i * 33 + 6, 100), Vector2(i * 33 + 12, 112)]), Color("#160b1d"))
	draw_rect(Rect2(0, 112, 1280, 3), Color("#160b1d"))
	if step == "games":
		_text(Vector2(40, 70), "THE SHED", m.metal, 54, Color("#f1d6ff"))
		_text(Vector2(330, 62), "Six quick games with a plant from your plot. They pay Mulch for the Merch Stand and never touch your garden.", m.body, 15, Color(BONE, 0.85))
		_text(Vector2(330, 86), "No caps, no streaks, no timers. Play once, play never, play all night.", m.body, 13, Color(MINT, 0.8))
		for i in GAMES.size():
			_draw_game_card(i)
	else:
		_text(Vector2(40, 70), game.name.to_upper(), m.metal, 50, Color("#f1d6ff"))
		_text(Vector2(40, 142), "Pick a fighter from your plot. It goes for a moment and comes back exactly as it was: no stillness lost, no Fury spent, no water used.", m.body, 14, Color(BONE, 0.85))
		_text(Vector2(40, 168), "Type sets the style, stage sets lives, scars widen the timing window, wild forms add a twist.%s" % ("" if game.flowers else " Flowers only rehearse."), m.body, 13, Color(MINT, 0.8))
		for i in plants.size():
			_draw_plant_card(i)
		if not last.is_empty():
			_draw_last()
	var br := _back_rect()
	draw_rect(br, Color(INK, 0.9))
	draw_rect(br, LILAC, false, 2.0)
	_text(Vector2(br.position.x + br.size.x / 2, br.position.y + 31), "Back (Esc)", m.rocker, 18, BONE, true)
	_text(Vector2(40, 676), "Mulch: %d" % m._mulch(), m.rocker, 22, MINT)

func _draw_game_card(i: int) -> void:
	var gm: Dictionary = GAMES[i]
	var r := _card_rect(i)
	var ok := available(gm.id)
	var hot := hover == i and ok
	draw_rect(r, Color(INK, 0.92 if ok else 0.6))
	draw_rect(r, (EMBER if hot else LILAC) if ok else Color(LILAC, 0.35), false, 3.0 if hot else 2.0)
	# thorn corners
	for cx in [r.position.x, r.end.x]:
		for cy in [r.position.y, r.end.y]:
			draw_circle(Vector2(cx, cy), 5, Color("#efe3d3") if ok else Color("#6b5a74"))
	_text(r.position + Vector2(18, 44), "%d" % (i + 1), m.metal, 34, Color(EMBER, 0.9 if ok else 0.35))
	_text(r.position + Vector2(58, 44), gm.name.to_upper(), m.metal, 32, Color("#f1d6ff") if ok else Color("#8a7a92"))
	_wrap(r.position + Vector2(20, 84), gm.play, m.body, 15, Color(BONE, 0.9 if ok else 0.45), r.size.x - 40)
	_text(r.position + Vector2(20, 160), "Keys: %s" % gm.keys, m.body, 13, Color(MINT, 0.85 if ok else 0.35))
	if gm.flowers:
		_text(r.position + Vector2(20, 184), "Flowers welcome", m.body, 13, Color(LILAC, 0.85 if ok else 0.35))
	if not ok:
		var c := r.get_center() + Vector2(60, 40)
		draw_set_transform(c, deg_to_rad(-12))
		draw_rect(Rect2(-80, -22, 160, 44), Color(BLOOD, 0.85), false, 3.0)
		_text(Vector2(0, 11), "COMING", m.metal, 30, Color(BLOOD, 0.9), true)
		draw_set_transform(Vector2.ZERO)

func _draw_plant_card(i: int) -> void:
	var c: Dictionary = plants[i]
	var r := _card_rect(i)
	var hot := hover == i
	var ty: String = D.SPECIES[c.species].type
	draw_rect(r, Color(INK, 0.9))
	draw_rect(Rect2(r.position, Vector2(r.size.x, 4)), D.TYPES[ty].tint)
	draw_rect(r, EMBER if hot else Color(LILAC, 0.7), false, 3.0 if hot else 1.5)
	if i < 9:
		_text(r.position + Vector2(8, 22), "%d" % (i + 1), m.rocker, 16, Color(BONE, 0.6))
	_plant(r.position + Vector2(r.size.x / 2, 104), c, 0.95 if hot else 0.85)
	var nm := GardenT.form_name(c)
	_text(r.position + Vector2(r.size.x / 2, 122), nm if nm.length() <= 18 else nm.left(17) + "…", m.body, 12, BONE, true)
	_text(r.position + Vector2(r.size.x / 2, 138), "%s · %s" % [D.TYPES[ty].name, STYLE[ty]], m.body, 11, D.TYPES[ty].tint.lightened(0.3), true)
	var knobs := "%d %s · %d ms" % [lives_of(c), "life" if lives_of(c) == 1 else "lives", window_ms(c)]
	if c.form == "W":
		knobs += " · twist"
	_text(r.position + Vector2(r.size.x / 2, 153), knobs, m.body, 11, Color(MINT, 0.85), true)

func _draw_last() -> void:
	if last.get("grade_name", "") == "LEFT":
		return
	var a := clampf(last_t * 4.0, 0.0, 1.0)
	var r := Rect2(560, 630, 500, 64)
	draw_rect(r, Color(INK, 0.94 * a))
	draw_rect(r, Color(EMBER, a), false, 2.0)
	_text(Vector2(580, 672), "%s" % last.get("grade_name", ""), m.metal, 34, Color(EMBER if last.get("grade", -1) >= 1 else BONE, a))
	_text(Vector2(800, 670), "+%d Mulch · pick a plant to go again" % int(last.get("mulch", 0)), m.body, 14, Color(MINT, a))
