extends Control
const LetT := preload("res://scripts/ui/lettering.gd")  # fonts + metal lettering (type thread)
## The Shed's minigame hub (minigames-spec v3, Nero 14:53: "6 simple minigames, and you play them
## with the plants you currently have available in your garden"). Pick a game, then one living
## plant from the plot. The game gets a COPY of the plant, so nothing in the run ever changes.
## The host (this hub) pays Mulch by grade and frees the game node. No caps, streaks or timers.

const D := preload("res://scripts/data.gd")
const TradeT := preload("res://scripts/trade.gd")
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
var step := "games"           # games, plants, trade
var game := {}
var hover := -1
var plants: Array = []        # copies, never the plot's own dictionaries
var game_node: Control
var last := {}                # the last result, shown on the plant step
var last_t := 0.0
var code_edit: LineEdit
var given := ""               # the last code you made, shown big
var given_seed := ""
var trade_msg := ""
var trade_ok := false
var copied_t := 0.0

func setup(main) -> void:
	m = main
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	code_edit = LineEdit.new()
	code_edit.placeholder_text = "XXXX-XXXX"
	code_edit.max_length = 12
	code_edit.position = Vector2(700, 300)
	code_edit.size = Vector2(300, 52)
	code_edit.add_theme_font_override("font", m.rocker)
	code_edit.add_theme_font_size_override("font_size", 28)
	code_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
	code_edit.visible = false
	code_edit.text_submitted.connect(func(_t): _take())
	# v0.9.3: one Esc leaves the trade step even while the code box has the cursor
	code_edit.gui_input.connect(func(ev):
		if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode == KEY_ESCAPE:
			code_edit.release_focus()
			code_edit.accept_event()
			_back())
	add_child(code_edit)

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
	# v0.9: filter flowers first, so a plot of only flowers still falls back to seedlings
	if not g_.flowers:
		out = out.filter(func(c): return D.SPECIES[c.species].kind != "flower")
	if out.is_empty():
		for sp in m._unlocked():
			if g_.flowers or D.SPECIES[sp].kind != "flower":
				out.append({"type": "plant", "species": sp, "form": "S", "graft": "", "scars": 0, "water": 1, "still": 0, "calm": 0})
	out.sort_custom(func(a, b): return GardenT.stage(a) * 10 + a.get("scars", 0) > GardenT.stage(b) * 10 + b.get("scars", 0))
	return out.slice(0, 24)

static func lives_of(c: Dictionary) -> int:
	return 3 if c.form == "W" else GardenT.stage(c) + 1

static func window_ms(c: Dictionary) -> int:
	return roundi((0.10 + 0.015 * mini(c.get("scars", 0), 2)) * 1000.0)

## v0.10.5: the Shed lays itself out for the phone held upright (main.portrait).
func _pt() -> bool:
	return m != null and m.portrait

func _card_rect(i: int) -> Rect2:
	if _pt():
		if step == "games":
			return Rect2(24 + (i % 2) * 342, 196 + (i / 2) * 262, 330, 248)
		return Rect2(18 + (i % 5) * 138, 236 + (i / 5) * 166, 130, 158)
	if step == "games":
		return Rect2(70 + (i % 3) * 390, 150 + (i / 3) * 236, 360, 212)
	return Rect2(60 + (i % 8) * 146, 196 + (i / 8) * 168, 136, 158)

func _back_rect() -> Rect2:
	if _pt():
		return Rect2(366, 1090, 330, 60)
	return Rect2(1080, 640, 150, 46)

func _trade_rect() -> Rect2:
	if _pt():
		return Rect2(24, 1008, 672, 64)
	return Rect2(470, 632, 420, 56)

func _ward_rect() -> Rect2:
	if _pt():
		return Rect2(24, 1090, 330, 60)
	return Rect2(908, 640, 160, 46)

func _take_rect() -> Rect2:
	if _pt():
		return Rect2(466, 760, 214, 52)
	return Rect2(1010, 300, 170, 52)

func _copy_rect() -> Rect2:
	if _pt():
		return Rect2(520, 590, 150, 42)
	return Rect2(240, 538, 160, 42)

## Seed chips on the trade screen: [key, rect].
func _seed_chips() -> Array:
	var out: Array = []
	if not _can_trade():
		return out
	var keys: Array = m.g.seeds.keys().filter(func(k): return m.g.seeds[k] > 0)
	keys.sort()
	for i in mini(keys.size(), 16):
		if _pt():
			out.append([keys[i], Rect2(40 + (i % 4) * 162, 266 + (i / 4) * 48, 154, 40)])
		else:
			out.append([keys[i], Rect2(56 + (i % 4) * 133, 236 + (i / 4) * 48, 125, 40)])
	return out

func _can_trade() -> bool:
	return m.g != null and not m.g.over and not m.ghost

func _count() -> int:
	return GAMES.size() if step == "games" else (plants.size() if step == "plants" else 0)

func _gui_input(e: InputEvent) -> void:
	if game_node != null:
		if _pt():
			_frame_input(e)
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
		if step == "games" and _trade_rect().has_point(e.position):
			_open_trade()
			return
		if step == "games" and _ward_rect().has_point(e.position):
			m.show_wardrobe()
			return
		if step == "trade":
			_trade_click(e.position)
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
	elif e.keycode == KEY_0 and step == "games":
		_open_trade()
	elif e.keycode == KEY_W and step == "games":
		m.show_wardrobe()
	elif e.keycode >= KEY_1 and e.keycode <= KEY_9:
		var i: int = e.keycode - KEY_1
		if i < _count():
			_choose(i)

func _back() -> void:
	m._sfx("chord")
	if step in ["plants", "trade"]:
		step = "games"
		code_edit.visible = false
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
	pad_down = ""
	_fit_game()
	node.finished.connect(_on_finished)
	m._sfx("riff")

func _on_finished(res: Dictionary) -> void:
	if game_node == null:
		return    # already paid for this game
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
	copied_t = maxf(0.0, copied_t - dt)
	if visible and game_node != null:
		_fit_game()
		queue_redraw()
	if visible and game_node == null:
		code_edit.position = Vector2(40, 760) if _pt() else Vector2(700, 300)
		code_edit.size = Vector2(410, 52) if _pt() else Vector2(300, 52)
		last_t += dt
		queue_redraw()

# ================================================================= Neighbour trade

func _open_trade() -> void:
	step = "trade"
	hover = -1
	trade_msg = "" if _can_trade() else "Start a year first: seeds only travel while a garden is growing."
	trade_ok = false
	code_edit.visible = _can_trade()
	code_edit.position = Vector2(40, 760) if _pt() else Vector2(700, 300)
	code_edit.size = Vector2(410, 52) if _pt() else Vector2(300, 52)
	code_edit.text = ""
	m._sfx("chord")
	queue_redraw()

func _trade_click(at: Vector2) -> void:
	if _take_rect().has_point(at):
		_take()
		return
	if given != "" and _copy_rect().has_point(at):
		DisplayServer.clipboard_set(given)
		copied_t = 2.0
		return
	for ch in _seed_chips():
		if ch[1].has_point(at):
			_give(ch[0])
			return

func _give(sp: String) -> void:
	if not m.g.give_seed(sp):
		return
	m.history.clear()    # a gift can't be undone: the code may already be with your friend
	var mine: Array = m.save.get("trade_given", [])
	given = TradeT.encode(sp, randi())
	given_seed = sp
	mine.append(TradeT.normalise(given))
	m.save["trade_given"] = mine.slice(maxi(0, mine.size() - 500))
	m._write_save()
	m._sfx("riff")
	m._refresh()
	trade_msg = ""
	queue_redraw()

func _take() -> void:
	if not _can_trade():
		return
	var r := TradeT.decode(code_edit.text)
	trade_ok = false
	if not r.ok:
		trade_msg = r.why
	elif r.key in m.save.get("trade_given", []):
		trade_msg = "That's your own seed. Give the code to a friend."
	elif r.key in m.save.get("trade_used", []):
		trade_msg = "You've already taken the seed from that code."
	else:
		m.g.take_seed(r.seed)
		m.history.clear()  # v0.9: an undo must not eat a traded seed
		var used: Array = m.save.get("trade_used", [])
		used.append(r.key)
		m.save["trade_used"] = used.slice(maxi(0, used.size() - 500))
		m._write_save()
		trade_ok = true
		trade_msg = "A %s seed came over the fence. It's in your seed pouch now." % D.seed_label(r.seed)
		code_edit.text = ""
		m._sfx("riff")
		m._refresh()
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
		if _pt():
			_draw_frame()
		return
	var W := size.x
	var H := size.y
	var pt := _pt()
	var ly := 178.0 if pt else 112.0   # the thorn line under the title
	for i in 20:
		var t := float(i) / 20
		draw_rect(Rect2(0, H * t, W, H / 20.0 + 1.0), Color("#3a2347").lerp(Color("#0f0814"), t))
	# shed planks and a thorn line under the title
	for i in int(W / 146.0) + 1:
		draw_rect(Rect2(i * 146, 0, 3, H), Color(0, 0, 0, 0.18))
	for i in int(W / 33.0) + 1:
		draw_colored_polygon(PackedVector2Array([Vector2(i * 33, ly), Vector2(i * 33 + 6, ly - 12), Vector2(i * 33 + 12, ly)]), Color("#160b1d"))
	draw_rect(Rect2(0, ly, W, 3), Color("#160b1d"))
	if pt:
		_draw_pt()
		return
	if step == "games":
		_text(Vector2(40, 70), "THE SHED", m.metal, 54, Color("#f1d6ff"))
		_text(Vector2(330, 62), "Six quick games with a plant from your plot. They pay Mulch for the Merch Stand and never touch your garden.", m.body, 15, Color(BONE, 0.85))
		_text(Vector2(330, 86), "No caps, no streaks, no timers. Play once, play never, play all night.", m.body, 13, Color(MINT, 0.8))
		for i in GAMES.size():
			_draw_game_card(i)
		var tr := _trade_rect()
		draw_rect(tr, Color(INK, 0.92))
		draw_rect(tr, MINT, false, 2.0)
		_text(Vector2(tr.position.x + tr.size.x / 2, tr.position.y + 36), "0 · TRADE SEEDS OVER THE FENCE", m.rocker, 20, MINT, true)
		var wr := _ward_rect()
		draw_rect(wr, Color(INK, 0.92))
		draw_rect(wr, LILAC, false, 2.0)
		_text(Vector2(wr.position.x + wr.size.x / 2, wr.position.y + 30), "W · WARDROBE", m.rocker, 17, LILAC, true)
	elif step == "trade":
		_draw_trade()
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

## Portrait: the same pieces, stacked for a phone held upright.
func _draw_pt() -> void:
	if step == "games":
		_text(Vector2(24, 66), "THE SHED", m.metal, 50, Color("#f1d6ff"))
		_wrap(Vector2(24, 100), "Six quick games with a plant from your plot. They pay Mulch for the Merch Stand and never touch your garden.", m.body, 16, Color(BONE, 0.85), 672)
		_text(Vector2(24, 160), "No caps, no streaks, no timers.", m.body, 14, Color(MINT, 0.8))
		for i in GAMES.size():
			_draw_game_card(i)
		var tr := _trade_rect()
		draw_rect(tr, Color(INK, 0.92))
		draw_rect(tr, MINT, false, 2.0)
		_text(Vector2(tr.position.x + tr.size.x / 2, tr.position.y + 40), "TRADE SEEDS OVER THE FENCE", m.rocker, 22, MINT, true)
		var wr := _ward_rect()
		draw_rect(wr, Color(INK, 0.92))
		draw_rect(wr, LILAC, false, 2.0)
		_text(Vector2(wr.position.x + wr.size.x / 2, wr.position.y + 38), "WARDROBE", m.rocker, 20, LILAC, true)
	elif step == "trade":
		_draw_trade()
	else:
		_text(Vector2(24, 66), game.name.to_upper(), m.metal, 46, Color("#f1d6ff"))
		_wrap(Vector2(24, 100), "Pick a fighter from your plot. It comes back exactly as it was: no stillness lost, no Fury spent, no water used.", m.body, 15, Color(BONE, 0.85), 672)
		_wrap(Vector2(24, 196), "Type sets the style, stage sets lives, scars widen the timing window, wild forms add a twist.%s" % ("" if game.flowers else " Flowers only rehearse."), m.body, 13, Color(MINT, 0.8), 672)
		for i in plants.size():
			_draw_plant_card(i)
		if not last.is_empty():
			_draw_last()
	var br := _back_rect()
	draw_rect(br, Color(INK, 0.9))
	draw_rect(br, LILAC, false, 2.0)
	_text(Vector2(br.position.x + br.size.x / 2, br.position.y + 38), "Back", m.rocker, 20, BONE, true)
	_text(Vector2(24, 1130 if step == "plants" else 1196), "Mulch: %d" % m._mulch(), m.rocker, 24, MINT)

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
	_text(r.position + Vector2(58, 44), gm.name.to_upper(), m.metal, 28 if _pt() else 32, Color("#f1d6ff") if ok else Color("#8a7a92"))
	_wrap(r.position + Vector2(20, 84), gm.play, m.body, 15, Color(BONE, 0.9 if ok else 0.45), r.size.x - 40)
	var ky := r.size.y - 52.0
	if _pt():
		ky = r.size.y - 30.0
		if gm.flowers:
			_text(r.position + Vector2(20, ky), "Flowers welcome", m.body, 13, Color(LILAC, 0.85 if ok else 0.35))
	else:
		_text(r.position + Vector2(20, ky), "Keys: %s" % gm.keys, m.body, 13, Color(MINT, 0.85 if ok else 0.35))
	if gm.flowers and not _pt():
		_text(r.position + Vector2(20, ky + 24), "Flowers welcome", m.body, 13, Color(LILAC, 0.85 if ok else 0.35))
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
	if last.get("grade_name", "") == "LEFT" or last.get("quit", false):
		return
	var a := clampf(last_t * 4.0, 0.0, 1.0)
	var r := Rect2(24, 1170, 672, 64) if _pt() else Rect2(560, 630, 500, 64)
	draw_rect(r, Color(INK, 0.94 * a))
	draw_rect(r, Color(EMBER, a), false, 2.0)
	_text(r.position + Vector2(20, 42), "%s" % last.get("grade_name", ""), m.metal, 34, Color(EMBER if last.get("grade", -1) >= 1 else BONE, a))
	_text(r.position + Vector2(240, 40), "+%d Mulch · pick a plant to go again" % int(last.get("mulch", 0)), m.body, 14, Color(MINT, a))

func _draw_trade() -> void:
	if _pt():
		_draw_trade_pt()
		return
	_text(Vector2(40, 70), "OVER THE FENCE", m.metal, 50, Color("#f1d6ff"))
	_text(Vector2(40, 142), "Swap seeds with a friend on the same couch or across a chat. Give one and read out the code; type theirs to take one.", m.body, 14, Color(BONE, 0.85))
	_text(Vector2(40, 166), "No accounts, no internet. A gift is final, so it can't be undone. Each code works once in each garden.", m.body, 13, Color(MINT, 0.8))
	# give
	draw_rect(Rect2(40, 190, 560, 420), Color(INK, 0.85))
	draw_rect(Rect2(40, 190, 560, 420), LILAC, false, 2.0)
	_text(Vector2(60, 222), "GIVE: click a seed from your pouch", m.rocker, 18, BONE)
	var chips := _seed_chips()
	for ch in chips:
		var r: Rect2 = ch[1]
		var sp: String = ch[0]
		var host: String = sp.split("+")[0]
		draw_rect(r, Color("#2b1d33"))
		draw_rect(Rect2(r.position, Vector2(5, r.size.y)), D.TYPES[D.SPECIES[host].type].tint)
		draw_rect(r, Color(LILAC, 0.6), false, 1.5)
		_text(r.position + Vector2(12, 26), "%s ×%d" % [D.seed_label(sp), m.g.seeds[sp]], m.body, 13, BONE)
	if chips.is_empty() and _can_trade():
		_text(Vector2(60, 262), "Your pouch is empty. Evolutions drop seeds; the Armoury sells them.", m.body, 14, Color(BONE, 0.6))
	if given != "":
		draw_rect(Rect2(56, 438, 528, 156), Color("#160b1d"))
		draw_rect(Rect2(56, 438, 528, 156), EMBER, false, 2.0)
		_text(Vector2(76, 462), "Your %s seed's code (read it out, or copy it into a chat):" % D.seed_label(given_seed), m.body, 14, Color(BONE, 0.8))
		_text(Vector2(320, 514), given, m.body, 46, EMBER, true)
		var cr := _copy_rect()
		draw_rect(cr, Color(INK, 0.9))
		draw_rect(cr, MINT, false, 2.0)
		_text(cr.get_center() + Vector2(0, 7), "Copied!" if copied_t > 0.0 else "Copy", m.rocker, 18, MINT, true)
	# take
	draw_rect(Rect2(660, 190, 580, 420), Color(INK, 0.85))
	draw_rect(Rect2(660, 190, 580, 420), LILAC, false, 2.0)
	_text(Vector2(680, 222), "TAKE: type a friend's code", m.rocker, 18, BONE)
	if _can_trade():
		var tk := _take_rect()
		draw_rect(tk, Color(EMBER, 0.9))
		draw_rect(tk, BONE, false, 2.0)
		_text(tk.get_center() + Vector2(0, 8), "Take the seed", m.rocker, 20, INK, true)
	if trade_msg != "":
		_wrap(Vector2(680, 400), trade_msg, m.body, 16, MINT if trade_ok else Color("#ffb38a"), 540)

func _draw_trade_pt() -> void:
	_text(Vector2(24, 66), "OVER THE FENCE", m.metal, 46, Color("#f1d6ff"))
	_wrap(Vector2(24, 100), "Swap seeds with a friend. Give one and read out the code; type theirs to take one. No accounts, no internet. A gift is final.", m.body, 15, Color(BONE, 0.85), 672)
	var gp := Rect2(24, 200, 672, 450)
	draw_rect(gp, Color(INK, 0.85))
	draw_rect(gp, LILAC, false, 2.0)
	_text(Vector2(40, 236), "GIVE: tap a seed from your pouch", m.rocker, 18, BONE)
	var chips := _seed_chips()
	for ch in chips:
		var r: Rect2 = ch[1]
		var sp: String = ch[0]
		var host: String = sp.split("+")[0]
		draw_rect(r, Color("#2b1d33"))
		draw_rect(Rect2(r.position, Vector2(5, r.size.y)), D.TYPES[D.SPECIES[host].type].tint)
		draw_rect(r, Color(LILAC, 0.6), false, 1.5)
		_text(r.position + Vector2(12, 26), "%s ×%d" % [D.seed_label(sp), m.g.seeds[sp]], m.body, 13, BONE)
	if chips.is_empty() and _can_trade():
		_wrap(Vector2(40, 280), "Your pouch is empty. Evolutions drop seeds; the Armoury sells them.", m.body, 15, Color(BONE, 0.6), 620)
	if given != "":
		var gb := Rect2(40, 476, 640, 160)
		draw_rect(gb, Color("#160b1d"))
		draw_rect(gb, EMBER, false, 2.0)
		_wrap(gb.position + Vector2(16, 26), "Your %s seed's code (read it out, or copy it into a chat):" % D.seed_label(given_seed), m.body, 14, Color(BONE, 0.8), 600)
		_text(Vector2(250, 600), given, m.body, 42, EMBER, true)
		var cr := _copy_rect()
		draw_rect(cr, Color(INK, 0.9))
		draw_rect(cr, MINT, false, 2.0)
		_text(cr.get_center() + Vector2(0, 7), "Copied!" if copied_t > 0.0 else "Copy", m.rocker, 18, MINT, true)
	var tp := Rect2(24, 680, 672, 380)
	draw_rect(tp, Color(INK, 0.85))
	draw_rect(tp, LILAC, false, 2.0)
	_text(Vector2(40, 716), "TAKE: type a friend's code", m.rocker, 18, BONE)
	if _can_trade():
		var tk := _take_rect()
		draw_rect(tk, Color(EMBER, 0.9))
		draw_rect(tk, BONE, false, 2.0)
		_text(tk.get_center() + Vector2(0, 8), "Take the seed", m.rocker, 20, INK, true)
	if trade_msg != "":
		_wrap(Vector2(40, 860), trade_msg, m.body, 16, MINT if trade_ok else Color("#ffb38a"), 640)

# ================================================================= portrait frame for the minigames
## v0.10.5 (Nero: portrait for the entire game on mobile). The six games keep their 1280x720 stage,
## shown at the phone's full width in the middle of the screen; above it a big caption, under it a
## thumb pad that presses for you (two pads, HIGH and LOW, for Thorn Duel) and a Leave button.
## Tapping the stage itself still works, so Thorn Toss aims where you tap.
const STAGE_Y := 250.0
const STAGE_K := 720.0 / 1280.0
var pad_down := ""

func _fit_game() -> void:
	if game_node == null:
		return
	if _pt():
		if game_node.scale.x != STAGE_K:
			game_node.set_anchors_preset(Control.PRESET_TOP_LEFT)
			game_node.size = Vector2(1280, 720)
			game_node.scale = Vector2(STAGE_K, STAGE_K)
			game_node.position = Vector2(0, STAGE_Y)
	elif game_node.scale.x != 1.0:
		game_node.scale = Vector2.ONE
		game_node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _stage_rect() -> Rect2:
	return Rect2(0, STAGE_Y, 720, 720 * STAGE_K)

func _pads() -> Array:
	if game.get("id", "") == "thorn_duel":
		return [["high", Rect2(24, 700, 672, 206)], ["low", Rect2(24, 918, 672, 206)]]
	return [["press", Rect2(24, 700, 672, 424)]]

func _leave_rect() -> Rect2:
	return Rect2(24, 1150, 672, 80)

func _pad_word(id: String) -> String:
	match id:
		"high": return "BLOCK HIGH"
		"low": return "BLOCK LOW"
	match game.get("id", ""):
		"thorn_toss": return "THROW"
		"rehearsal": return "SING (hold the long notes)"
		"glass_scream": return "HOLD TO SCREAM"
		"headbang": return "BANG"
		"crowd_surf": return "JUMP"
	return "TAP"

func _frame_input(e: InputEvent) -> void:
	if not (e is InputEventMouseButton) or e.button_index != MOUSE_BUTTON_LEFT:
		return
	if e.pressed and _leave_rect().has_point(e.position):
		var k := InputEventKey.new()
		k.keycode = KEY_ESCAPE
		k.pressed = true
		game_node._unhandled_key_input(k)
		return
	var hit := ""
	for p in _pads():
		if p[1].has_point(e.position):
			hit = p[0]
	if e.pressed and hit == "":
		return
	if not e.pressed and pad_down == "":
		return
	var id := hit if e.pressed else pad_down
	pad_down = id if e.pressed else ""
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = e.pressed
	var at := Vector2(640, 400)
	if game.get("id", "") == "thorn_duel":
		at.y = float(game_node.LANE.high if id == "high" else game_node.LANE.low)
	elif "mouse" in game_node:
		at = game_node.mouse      # Thorn Toss throws where you last aimed
	ev.position = at
	game_node._gui_input(ev)

func _draw_frame() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("#0f0814"))
	for i in 10:
		var t := float(i) / 10
		draw_rect(Rect2(0, STAGE_Y * t, size.x, STAGE_Y / 10.0 + 1.0), Color("#3a2347").lerp(Color("#1a0f22"), t))
	_text(Vector2(24, 64), game.name.to_upper(), m.metal, 46, Color("#f1d6ff"))
	var nm := GardenT.form_name(game_node.plant) if "plant" in game_node else ""
	_text(Vector2(24, 100), nm, m.rocker, 20, EMBER)
	_wrap(Vector2(24, 136), game.play, m.body, 16, Color(BONE, 0.85), 672)
	var st: String = str(game_node.get("state"))
	if st in ["ready", "intro"]:
		_text(Vector2(24, 226), "Tap the pad to start.", m.rocker, 22, MINT)
	elif st in ["done", "end"]:
		var rr = game_node.get("result") if st == "done" else game_node.get("res")
		if rr is Dictionary and rr.has("grade_name"):
			_text(Vector2(24, 230), "%s  +%d Mulch · tap the pad" % [rr.grade_name, int(rr.get("mulch", 0))], m.metal, 28, EMBER if int(rr.get("grade", -1)) >= 1 else BONE)
	elif game.id == "thorn_toss":
		_text(Vector2(24, 226), "Tap the stage to aim and throw, or aim and use the pad.", m.body, 14, Color(MINT, 0.85))
	draw_rect(Rect2(0, STAGE_Y - 3, 720, 3), LILAC)
	draw_rect(Rect2(0, STAGE_Y + 720 * STAGE_K, 720, 3), LILAC)
	for p in _pads():
		var r: Rect2 = p[1]
		var on: bool = pad_down == p[0]
		draw_rect(r, Color(EMBER, 0.35) if on else Color(INK, 0.92))
		draw_rect(r, EMBER if on else LILAC, false, 3.0)
		for cx in [r.position.x, r.end.x]:
			for cy in [r.position.y, r.end.y]:
				draw_circle(Vector2(cx, cy), 5, BONE)
		_text(r.get_center() + Vector2(0, 14), _pad_word(p[0]), m.metal, 40, Color("#f1d6ff") if on else Color(BONE, 0.8), true)
	var lr := _leave_rect()
	draw_rect(lr, Color(INK, 0.9))
	draw_rect(lr, Color(LILAC, 0.7), false, 2.0)
	_text(lr.get_center() + Vector2(0, 8), "Leave · back to the Shed", m.rocker, 20, BONE, true)
