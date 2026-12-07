extends Control
## Contrary Cat: the screen. House drawn in code, the cat, Ines, panels, title/day/result screens, the Parcel.

const D := preload("res://scripts/data.gd")
const House := preload("res://scripts/house.gd")
const Parcel := preload("res://scripts/parcel.gd")
const G := preload("res://addons/jj_kit/jj_gacha.gd")
const Wallet := preload("res://addons/jj_kit/jj_lumens_stub.gd")
const Settings := preload("res://addons/jj_kit/jj_settings.gd")
const Bot := preload("res://scripts/bot.gd")

const TILE := 42
const ORIGIN := Vector2(16, 70)
const PANEL_X := 952.0
const SAVE_PATH := "user://contrary_cat.save"
const SAVE_VERSION := 2   # bump when the save's shape changes; older saves keep cosmetics and settings, start the week fresh

const C_INK := Color("#1d1024")
const C_SOFT := Color("#5a4466")
const C_LAV := Color("#e9dcf2")
const C_PEACH := Color("#f7e3d7")
const C_MINT := Color("#bfe3c8")
const C_BLOOD := Color("#c2243b")
const C_EMBER := Color("#ff9a3c")
const C_VOID := Color("#7b3fe4")
const C_LILAC := Color("#c9a6dc")
const C_PAPER := Color("#fbf6ee")
const C_EYE := Color("#ffd65a")

const ROOM_FLOOR := {
	"kitchen": [Color("#e9f4ec"), Color("#d9ecdf")],
	"living": [Color("#f6e2d4"), Color("#efd5c4")],
	"bedroom": [Color("#ece0f4"), Color("#e2d3ee")],
	"study": [Color("#e4f1ea"), Color("#d7e9de")],
	"hall": [Color("#f4ece0"), Color("#ebe0d0")],
}

var house = House.new()
var settings = Settings.new()
var gacha
var save := {"equip": {"collar": "", "box": "", "crown": ""}, "proper_cat": false, "weeks": 0, "best": 0, "tips": {}}
var tip_text := ""
var tip_life := 0.0
var undo_stack: Array = []

var title_font: Font
var body_font: Font
var metal_font: Font
var plant_tex: Texture2D

var cat_draw := Vector2.ZERO
var ines_draw := Vector2.ZERO
var ines_queue: Array = []
var vacuum_hum: AudioStreamPlayer
var closet_preview: Control
var ghost_stash := {}
var cat_face := 1.0
var t := 0.0
var fx: Array = []   # {kind, pos, text, life, max, col}
var walk_queue: Array = []
var walk_timer := 0.0
var ghost := false
var ghost_timer := 0.0
var hover := Vector2i(-1, -1)
var shake := 0.0
var hop := 0.0          # 1 -> 0 after each step: a little hop
var carry := 0.0        # > 0 while Ines carries you to the bed
var fade := 0.0         # day-start fade from dark
var trail: Array = []   # last paw prints
var music_day: AudioStreamPlayer
var music_night: AudioStreamPlayer

var ui: Control        # HUD layer (bottom buttons)
var overlay: Control   # screens
var hud_buttons := {}
var audio := {}
var in_game := false


func _ready() -> void:
	settings.load_settings()
	title_font = load("res://assets/fonts/NewRocker-Regular.ttf")
	body_font = load("res://assets/fonts/Inter.ttf")
	metal_font = load("res://assets/fonts/MetalMania-Regular.ttf")
	plant_tex = load("res://assets/decor/spiky_plant.png")
	for n in ["meow", "mrrp", "no", "purr", "step", "crack", "slam", "chord", "riff", "crowd", "scratch", "creak"]:
		var p := AudioStreamPlayer.new()
		p.stream = load("res://assets/audio/%s.wav" % n)
		p.volume_db = -10.0 if n == "purr" else -4.0
		add_child(p)
		audio[n] = p
	music_day = _music("music_day")
	music_night = _music("music_night")
	vacuum_hum = _music("vacuum")
	_apply_volume()
	gacha = G.new(int(Time.get_unix_time_from_system()) & 0xffff)
	gacha.wallet = Wallet.open("contrary-cat")
	gacha.add_banner(Parcel.BANNER.duplicate(true))
	_load()
	gacha.changed.connect(_write_save)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui = Control.new()
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui)
	overlay = Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	_build_hud()
	_snap_draw()
	show_title()


func _music(n: String) -> AudioStreamPlayer:
	var st: AudioStreamWAV = load("res://assets/audio/%s.wav" % n)
	if st == null:
		return null
	st.loop_mode = AudioStreamWAV.LOOP_FORWARD
	st.loop_begin = 0
	st.loop_end = int(st.get_length() * st.mix_rate)
	var p := AudioStreamPlayer.new()
	p.stream = st
	p.volume_db = -60.0
	add_child(p)
	p.play()
	return p


func _apply_volume() -> void:
	var v: float = settings.get_value("master_volume")
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(v, 0.001)))


## Day music fades into night music at 18:00; quieter in menus.
func _update_music(dt: float) -> void:
	if music_day == null or music_night == null:
		return
	var mv: float = settings.get_value("music_volume")
	var night: bool = in_game and house.evening()
	var base := -16.0 if in_game else -12.0
	var tgt_day := base if not night else -60.0
	var tgt_night := base if night else -60.0
	if mv <= 0.01:
		tgt_day = -80.0; tgt_night = -80.0
	else:
		tgt_day += linear_to_db(mv); tgt_night += linear_to_db(mv)
	music_day.volume_db = move_toward(music_day.volume_db, tgt_day, dt * 20.0)
	music_night.volume_db = move_toward(music_night.volume_db, tgt_night, dt * 20.0)
	# the vacuum roars louder the closer you are
	if vacuum_hum:
		var on: bool = in_game and house.stop_id() == "vacuum" and house.s.arrived and house.s.mode == "routine"
		var tgt := -60.0
		if on:
			tgt = -8.0 - 1.6 * float(house.man(house.s.cat, house.s.ines))
		vacuum_hum.volume_db = move_toward(vacuum_hum.volume_db, tgt, dt * 40.0)


func _play(n: String) -> void:
	if audio.has(n):
		audio[n].play()


# ================================================================= save

func _load() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var d = str_to_var(f.get_as_text())
	if typeof(d) != TYPE_DICTIONARY:
		return
	for k in d.get("save", {}):
		save[k] = d.save[k]
	if d.has("gacha"):
		gacha.from_dict(d.gacha)
	# the house is only restored from a save of this shape; an old or partial one starts the week fresh
	var h = d.get("house")
	if int(d.get("version", 0)) == SAVE_VERSION and typeof(h) == TYPE_DICTIONARY and typeof(h.get("week")) == TYPE_DICTIONARY \
			and typeof(h.get("s")) == TYPE_DICTIONARY and h.s.has("turn") and h.s.has("cat") and h.s.has("ines") and h.week.has("day"):
		house.week = h.week
		house.s = h.s


func _write_save() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	f.store_string(var_to_str({"version": SAVE_VERSION, "save": save, "gacha": gacha.to_dict(), "house": house.to_dict()}))


# ================================================================= HUD

func _mk_button(parent: Control, text: String, cb: Callable, pos: Vector2, size: Vector2, primary := false) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", body_font)
	b.add_theme_font_size_override("font_size", settings.font_size(15))
	for st in ["normal", "hover", "pressed", "disabled"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = (C_INK if primary else C_PAPER)
		if st == "hover":
			sb.bg_color = C_VOID if primary else C_MINT
		elif st == "pressed":
			sb.bg_color = C_BLOOD if primary else C_LILAC
		elif st == "disabled":
			sb.bg_color = Color(0.85, 0.82, 0.86)
		sb.border_color = C_INK
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(10)
		sb.content_margin_left = 8; sb.content_margin_right = 8
		b.add_theme_stylebox_override(st, sb)
	var fc := C_PAPER if primary else C_INK
	b.add_theme_color_override("font_color", fc)
	b.add_theme_color_override("font_hover_color", C_PAPER if primary else C_INK)
	b.add_theme_color_override("font_pressed_color", C_PAPER)
	b.add_theme_color_override("font_disabled_color", C_SOFT)
	b.pressed.connect(cb)
	if primary:
		b.set_meta("primary", true)
	parent.add_child(b)
	return b


## Enter on any card presses its main (dark) button.
func _first_primary(n: Node) -> Button:
	for ch in n.get_children():
		if ch is Button and ch.has_meta("primary") and ch.is_visible_in_tree() and not ch.disabled:
			return ch
		var f := _first_primary(ch)
		if f:
			return f
	return null


func _build_hud() -> void:
	var y := 632.0
	var x := 16.0
	var defs := [
		["loaf", "Loaf  [Space]", func(): _do("loaf")],
		["swat", "Swat  [X]", func(): _do("swat")],
		["meow", "Meow  [M]", func(): _do("meow")],
		["undo", "Undo  [Z]", _undo],
		["menu", "Menu  [Esc]", show_title],
	]
	for d in defs:
		var w := 150.0
		hud_buttons[d[0]] = _mk_button(ui, d[1], d[2], Vector2(x, y), Vector2(w, 40), d[0] == "swat" or d[0] == "meow")
		x += w + 10
	ui.visible = false


func _refresh_hud() -> void:
	if not in_game:
		return
	hud_buttons.swat.disabled = house.swat_targets().is_empty()
	hud_buttons.undo.disabled = undo_stack.is_empty() or save.proper_cat
	hud_buttons.undo.text = "Undo  [Z]" if not save.proper_cat else "No undo (Proper Cat)"


# ================================================================= input and turns

func _do(action: String, dir := Vector2i.ZERO) -> bool:
	if not in_game or house.s.over or overlay.get_child_count() > 0:
		return false
	var snap: Dictionary = house.snapshot()
	var before: Vector2i = house.s.cat
	var ok: bool = house.act(action, dir)
	if not ok:
		var why := "Nothing in reach to swat." if action == "swat" else ("The bedroom door is shut." if action == "move" and House.ch(house.s.cat + dir) == "d" else ("Ines is in the way." if action == "move" and house.s.cat + dir == house.s.ines else "Can't go there."))
		_float(house.s.cat, why, C_SOFT, 0.9, 13)
		return false
	undo_stack.append(snap)
	if house.s.turn % 4 == 0:
		_write_save()   # mid-day progress survives a crash or a closed window
	if undo_stack.size() > 60:
		undo_stack.pop_front()
	if dir.x != 0:
		cat_face = signf(dir.x)
	if action == "move" and house.s.cat == before + dir:
		_play("step")
		hop = 1.0
		trail.append({"p": _center(before), "t": t, "f": cat_face})
		if trail.size() > 6:
			trail.pop_front()
	_handle_events()
	_refresh_hud()
	queue_redraw()
	if house.s.over:
		walk_queue.clear()
		_write_save()
		get_tree().create_timer(0.9).timeout.connect(func():
			if in_game and house.s.over and overlay.get_child_count() == 0:
				show_day_result())
	return true


func _tip(key: String) -> void:
	if not save.has("tips"):
		save["tips"] = {}
	if save.tips.get(key, false) or ghost:
		return
	save.tips[key] = true
	tip_text = D.TIPS_ONCE[key]
	tip_life = 7.0


func _handle_events() -> void:
	for st in house.ines_steps:
		ines_queue.append(_center(st))
	if ines_queue.size() > 12:
		ines_queue = ines_queue.slice(ines_queue.size() - 12)
	var was_evening: bool = house.s.turn - 1 >= D.EVENING
	if house.evening() and not was_evening:
		_tip("evening")
	if house.s.mode == "chase":
		_tip("chase")
	for e in house.events:
		match e.type:
			"meow":
				_tip("meow")
				_play("meow")
				_float(e.at, "Mrrrow.", C_INK)
			"crash":
				_paw(e.at)
				_tip("noise")
				_play("crack")
				_burst(e.at, C_EMBER)
				_shake(6)
				_float(e.at, "CRASH", C_BLOOD)
			"nudge":
				_paw(e.at)
				_play("scratch" if e.at == D.BEDROOM_DOOR else "mrrp")
				_float(e.at, "nudge", C_SOFT)
			"no":
				_play("no")
				_float(e.at, "NO!", C_BLOOD, 1.4, 26)
				walk_queue.clear()
			"scoop":
				ines_queue.clear()
				_tip("scoop")
				if not settings.get_value("reduce_motion"):
					carry = 0.7
				trail.clear()
				_play("slam")
				_float(e.at, "Scooped.", C_VOID, 1.6, 22)
				walk_queue.clear()
				_shake(4)
			"done":
				_play("chord")
				_burst(e.at, C_MINT)
				_float(e.at, "WANT: done", C_VOID, 1.8, 22)
				if e.get("defiant", false):
					fx.append({"kind": "text", "pos": _center(e.at) + Vector2(0, 30), "text": "(slow blink)", "life": 2.2, "max": 2.2, "col": C_EMBER, "size": 15})
				walk_queue.clear()
			"progress":
				_play("purr")
				_float(e.at, "purr", C_SOFT, 0.9, 13)
			"door":
				_play("creak")


func _undo() -> void:
	if save.proper_cat or undo_stack.is_empty() or overlay.get_child_count() > 0 or house.s.over:
		return
	house.restore(undo_stack.pop_back())
	walk_queue.clear()
	_snap_draw()
	_refresh_hud()
	queue_redraw()


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed:
		if overlay.get_child_count() > 0:
			if e.keycode == KEY_ESCAPE and in_game:
				_close_overlay()
			elif e.keycode == KEY_ESCAPE and not in_game and not ghost:
				show_title()
			elif e.keycode == KEY_F1 and not in_game and not ghost:
				show_help()
			elif (e.keycode == KEY_ENTER or e.keycode == KEY_KP_ENTER) and not e.echo:
				var b := _first_primary(overlay)
				if b:
					b.pressed.emit()
			return
		if ghost:
			if e.keycode == KEY_ESCAPE:
				ghost = false
				show_title()
			return
		if not in_game:
			return
		var dir := Vector2i.ZERO
		match e.keycode:
			KEY_LEFT, KEY_A: dir = Vector2i.LEFT
			KEY_RIGHT, KEY_D: dir = Vector2i.RIGHT
			KEY_UP, KEY_W: dir = Vector2i.UP
			KEY_DOWN, KEY_S: dir = Vector2i.DOWN
			KEY_SPACE, KEY_PERIOD: _do("loaf")
			KEY_X, KEY_E: _do("swat")
			KEY_M: _do("meow")
			KEY_Z, KEY_BACKSPACE: _undo()
			KEY_ESCAPE: show_title()
			KEY_F1, KEY_H: show_help()
		if dir != Vector2i.ZERO and (not e.echo or settings.get_value("hold_to_repeat")):
			walk_queue.clear()
			_do("move", dir)
	elif e is InputEventMouseMotion:
		var p := _tile_at(e.position)
		if p != hover:
			hover = p
			queue_redraw()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and in_game and not ghost:
		if overlay.get_child_count() > 0:
			return
		var p := _tile_at(e.position)
		if p.x < 0:
			return
		var cat: Vector2i = house.s.cat
		if p == cat:
			_do("loaf")
			return
		if House.man(p, cat) <= 1 and not house.cat_can(p):
			_do("swat")
			return
		var path := _cat_path(cat, p)
		if path.is_empty():
			if House.man(p, cat) <= 1:
				_do("swat")
			return
		walk_queue = path
		walk_timer = 0.0


func _tile_at(pos: Vector2) -> Vector2i:
	var q := (pos - ORIGIN) / TILE
	var p := Vector2i(floori(q.x), floori(q.y))
	if p.x < 0 or p.y < 0 or p.x >= D.W or p.y >= D.H:
		return Vector2i(-1, -1)
	return p


func _cat_path(from: Vector2i, to: Vector2i) -> Array:
	var prev := {from: from}
	var q: Array = [from]
	while not q.is_empty():
		var p: Vector2i = q.pop_front()
		if p == to:
			var out: Array = []
			var c := p
			while c != from:
				out.push_front(c)
				c = prev[c]
			return out
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n: Vector2i = p + d
			if prev.has(n) or not house.cat_can(n):
				continue
			prev[n] = p
			q.append(n)
	return []


func _process(dt: float) -> void:
	t += dt
	_update_music(dt)
	hop = maxf(0.0, hop - dt * 7.0)
	fade = maxf(0.0, fade - dt * 1.4)
	tip_life = maxf(0.0, tip_life - dt)
	var k := minf(1.0, dt * (30.0 if settings.get_value("reduce_motion") else 14.0))
	if carry > 0.0:
		carry = maxf(0.0, carry - dt)
		ines_draw = ines_draw.lerp(_center(house.s.ines), minf(1.0, dt * 4.0))
		cat_draw = ines_draw + Vector2(10, -16)
	else:
		cat_draw = cat_draw.lerp(_center(house.s.cat), k)
		# Ines walks along the tiles she crossed (no cutting through walls)
		var goal := _center(house.s.ines)
		while not ines_queue.is_empty() and ines_draw.distance_to(ines_queue[0]) < 3.0:
			ines_queue.pop_front()
		if not ines_queue.is_empty():
			goal = ines_queue[0]
			ines_draw = ines_draw.move_toward(goal, dt * TILE * (40.0 if settings.get_value("reduce_motion") else 16.0))
		else:
			ines_draw = ines_draw.lerp(goal, k * 0.8)
	shake = maxf(0.0, shake - dt * 30.0)
	for f in fx:
		f.life -= dt
	fx = fx.filter(func(f): return f.life > 0)
	if walk_queue.size() > 0 and in_game:
		walk_timer -= dt
		if walk_timer <= 0:
			walk_timer = 0.13
			var nx: Vector2i = walk_queue.pop_front()
			if House.man(nx, house.s.cat) != 1 or not _do("move", nx - house.s.cat):
				walk_queue.clear()
	if ghost and in_game:
		ghost_timer -= dt
		if ghost_timer <= 0 and overlay.get_child_count() == 0:
			ghost_timer = 0.22
			if house.s.over:
				if not house.next_day():
					house.new_week()
				_snap_draw()
			else:
				var c: Array = Bot.choose(house)
				var before: Vector2i = house.s.cat
				if not house.act(c[0], c[1] if c.size() > 1 else Vector2i.ZERO):
					house.act("loaf")
				if house.s.cat.x != before.x:
					cat_face = signf(house.s.cat.x - before.x)
				_handle_events()
	queue_redraw()


func _snap_draw() -> void:
	ines_queue.clear()
	cat_draw = _center(house.s.cat)
	ines_draw = _center(house.s.ines)


func _center(p: Vector2i) -> Vector2:
	return ORIGIN + Vector2(p) * TILE + Vector2(TILE, TILE) * 0.5


func _float(at: Vector2i, text: String, col: Color, life := 1.2, size := 16) -> void:
	fx.append({"kind": "text", "pos": _center(at) + Vector2(0, -26), "text": text, "life": life, "max": life, "col": col, "size": size})


func _burst(at: Vector2i, col: Color) -> void:
	if settings.get_value("reduce_motion"):
		return
	for i in 12:
		var a := TAU * i / 12.0
		fx.append({"kind": "spark", "pos": _center(at), "vel": Vector2(cos(a), sin(a)) * randf_range(40, 110), "life": 0.6, "max": 0.6, "col": col})


func _paw(at: Vector2i) -> void:
	# a quick swipe from the cat to what it swatted
	fx.append({"kind": "paw", "from": _center(house.s.cat), "to": _center(at), "life": 0.32, "max": 0.32})


func _shake(n: float) -> void:
	if not settings.get_value("reduce_motion"):
		shake = n


# ================================================================= drawing

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), C_LAV.lerp(C_PEACH, 0.35))
	if not in_game:
		_draw_title_bg()
		return
	var off := Vector2(randf_range(-shake, shake), randf_range(-shake, shake)) if shake > 0 else Vector2.ZERO
	draw_set_transform(off)
	_draw_house()
	_draw_marks()
	_draw_ines()
	_draw_trail()
	_draw_cat(cat_draw + Vector2(0, -sin(hop * PI) * 7.0), house.s.cat)
	_draw_dark()
	_draw_bubble()
	_draw_fx()
	draw_set_transform(Vector2.ZERO)
	if fade > 0.0:
		draw_rect(Rect2(ORIGIN, Vector2(D.W, D.H) * TILE), Color(0.11, 0.05, 0.14, fade * 0.9))
	if tip_life > 0.0 and tip_text != "":
		var a := minf(1.0, tip_life)
		var fs := settings.font_size(14)
		var w := minf(900.0, body_font.get_string_size(tip_text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 32)
		var r := Rect2(Vector2(ORIGIN.x + (D.W * TILE - w) * 0.5, ORIGIN.y + D.H * TILE - 52), Vector2(w, fs + 18))
		draw_rect(r, Color(C_VOID, 0.92 * a))
		draw_string(body_font, r.position + Vector2(16, fs + 5), tip_text, HORIZONTAL_ALIGNMENT_LEFT, w - 24, fs, Color(C_PAPER, a))
	_draw_top()
	_draw_panel()
	_draw_log()
	_draw_tip()


func _r(p: Vector2i) -> Rect2:
	return Rect2(ORIGIN + Vector2(p) * TILE, Vector2(TILE, TILE))


func _txt(pos: Vector2, text: String, size: int, col: Color, font: Font = null, width := -1.0, align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(font if font else body_font, pos, text, align, width, settings.font_size(size), col)


func _wrap(pos: Vector2, text: String, size: int, col: Color, width: float, font: Font = null) -> float:
	var f: Font = font if font else body_font
	var fs := settings.font_size(size)
	draw_multiline_string(f, pos, text, HORIZONTAL_ALIGNMENT_LEFT, width, fs, -1, col)
	var lines := f.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, width, fs).y
	return lines


func _draw_house() -> void:
	var s: Dictionary = house.s
	var ink := C_INK
	# floors
	for y in D.H:
		for x in D.W:
			var p := Vector2i(x, y)
			var c := House.ch(p)
			var r := _r(p)
			if c == "#":
				continue
			var room := House.room_of(p)
			var cols: Array = ROOM_FLOOR.get(room, [Color("#efe3d3"), Color("#e6d8c6")])
			match room:
				"living", "study":
					# wooden planks
					draw_rect(r, cols[0])
					draw_line(r.position + Vector2(0, 14), r.position + Vector2(TILE, 14), cols[1].darkened(0.04), 1)
					draw_line(r.position + Vector2(0, 28), r.position + Vector2(TILE, 28), cols[1].darkened(0.04), 1)
					var jx := float((x * 17 + y * 7) % TILE)
					draw_line(r.position + Vector2(jx, 0), r.position + Vector2(jx, 14), cols[1].darkened(0.06), 1)
				"bedroom":
					draw_rect(r, cols[0])
					for i in 3:
						draw_circle(r.position + Vector2(8 + ((x + i * 5) % 4) * 9, 8 + i * 12), 1.2, cols[1].darkened(0.05))
				_:
					draw_rect(r, cols[(x + y) % 2])
	# walls: a wall with floor below it shows its face (wallpaper of the room below, baseboard, a frame now and then)
	for y in D.H:
		for x in D.W:
			var p := Vector2i(x, y)
			if House.ch(p) != "#":
				continue
			var r := _r(p)
			var below := p + Vector2i.DOWN
			var room := House.room_of(below)
			if House.ch(below) != "#" and room != "" and House.ch(below) != "=" and House.ch(below) != "d":
				var paper: Color = {"kitchen": Color("#cfe7d8"), "living": Color("#f1cdb9"), "bedroom": Color("#d9c6ea"), "study": Color("#cde3d6"), "hall": Color("#ead9c0")}[room]
				draw_rect(r, paper)
				for i in 3:
					draw_line(r.position + Vector2(7 + i * 14, 0), r.position + Vector2(7 + i * 14, TILE - 8), paper.darkened(0.06), 3)
				draw_rect(Rect2(r.position, Vector2(TILE, 5)), Color("#3a2a44"))
				draw_rect(Rect2(r.position + Vector2(0, TILE - 8), Vector2(TILE, 8)), Color("#fbf6ee"))
				draw_line(r.position + Vector2(0, TILE - 8), r.position + Vector2(TILE, TILE - 8), ink, 1)
				var hsh := (x * 31 + y * 17) % 7
				if hsh == 0 and House.ch(below) == ".":
					var fr := Rect2(r.position + Vector2(10, 9), Vector2(22, 18))
					draw_rect(fr, Color("#fff8e6"))
					draw_rect(fr, Color("#8a5a44"), false, 2)
					draw_circle(fr.get_center() + Vector2(0, 2), 4, [C_MINT, C_LILAC, C_EMBER][(x + y) % 3])
				elif hsh == 3 and House.ch(below) == ".":
					draw_circle(r.position + Vector2(21, 18), 7, Color("#fff8e6"))
					draw_circle(r.position + Vector2(21, 18), 7, ink, false, 1.5)
					draw_line(r.position + Vector2(21, 18), r.position + Vector2(21, 13), ink, 1.5)
					draw_line(r.position + Vector2(21, 18), r.position + Vector2(24, 18), ink, 1.5)
			else:
				draw_rect(r, Color("#3a2a44"))
				draw_rect(Rect2(r.position + Vector2(0, TILE - 6), Vector2(TILE, 6)), ink)
	# the TV on the living-room wall: flickers while she watches
	var tv := Rect2(ORIGIN + Vector2(12 * TILE + 8, 6), Vector2(TILE * 2 - 16, TILE - 18))
	draw_rect(tv.grow(3), Color("#3a2a44"))
	var on_tv: bool = house.stop_id() == "tv" and house.s.arrived
	draw_rect(tv, Color(0.55 + 0.2 * sin(t * 9.0), 0.75, 1.0) if on_tv else Color("#4a4560"))
	if on_tv:
		for i in 3:
			draw_line(tv.position + Vector2(4, 5 + i * 6), tv.position + Vector2(tv.size.x - 4 - fmod(t * 30.0 + i * 13.0, 30.0), 5 + i * 6), Color(1, 1, 1, 0.5), 2)
	else:
		draw_line(tv.position + Vector2(6, 4), tv.position + Vector2(16, 4), Color(1, 1, 1, 0.25), 2)
	_draw_sunbeam()
	# Ines's sight: her room, lit, in peach (shadows excluded)
	var ir := House.room_of(s.ines)
	if ir != "" and house.lit(ir):
		var rr: Rect2i = D.ROOMS[ir]
		for y in range(rr.position.y, rr.end.y):
			for x in range(rr.position.x, rr.end.x):
				var p := Vector2i(x, y)
				if House.ch(p) != "#" and not house.shadow(p):
					draw_rect(_r(p), Color(1.0, 0.62, 0.35, 0.10 + 0.03 * sin(t * 3.0)))
	# furniture
	for y in D.H:
		for x in D.W:
			_draw_tile(Vector2i(x, y))
	# room names
	for room in D.ROOMS:
		var rr: Rect2i = D.ROOMS[room]
		var nm: String = D.ROOM_NAMES[room].to_upper()
		var w := body_font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, settings.font_size(10)).x
		var pos := ORIGIN + Vector2(rr.end.x, rr.position.y) * TILE + Vector2(-w - 14, -TILE + 10)
		draw_rect(Rect2(pos, Vector2(w + 10, 15)), Color(C_PAPER, 0.92))
		draw_rect(Rect2(pos, Vector2(w + 10, 15)), Color(C_INK, 0.6), false, 1)
		_txt(pos + Vector2(5, 11), nm, 10, C_SOFT)


func _draw_tile(p: Vector2i) -> void:
	var s: Dictionary = house.s
	var c := House.ch(p)
	var r := _r(p)
	var g := r.grow(-3)
	var ink := C_INK
	match c:
		"u":
			draw_rect(r, Color(0.11, 0.05, 0.14, 0.42))
			for i in 4:
				draw_line(r.position + Vector2(i * 11, TILE), r.position + Vector2(i * 11 + 10, 0), Color(0, 0, 0, 0.12), 2)
		"C", "k":
			draw_rect(r, Color("#d8d0e6"))
			draw_rect(Rect2(r.position, Vector2(TILE, 6)), Color("#b6a8c8"))
			draw_rect(r, ink, false, 2)
			if c == "k":
				draw_circle(r.get_center(), 12, Color("#c9e8f5"))
				draw_circle(r.get_center(), 12, ink, false, 2)
				draw_line(r.get_center() + Vector2(0, -16), r.get_center() + Vector2(0, -4), ink, 4)
				if s.opened.get("tap", false) or not house.has_twist("tap", "tap_off"):
					var dy := fmod(t * 40.0, 10.0)
					draw_circle(r.get_center() + Vector2(0, -2 + dy), 2.5, Color("#5fa8d3"))
		"F":
			draw_rect(g, Color("#f8f8fb"))
			draw_rect(g, ink, false, 2)
			draw_line(g.position + Vector2(g.size.x - 8, 8), g.position + Vector2(g.size.x - 8, 24), ink, 3)
			_txt(g.position + Vector2(4, 32), "rules", 9, C_BLOOD)
		"T":
			_draw_table(p, r)
		"S":
			_draw_sofa(p, r)
		"W":
			draw_rect(g, Color("#cfe8f7"))
			draw_rect(g, ink, false, 2)
			if house.cond_ok("sun"):
				var a := 0.42 + 0.1 * sin(t * 2.0)
				draw_rect(r.grow(-1), Color(1.0, 0.86, 0.4, a))
				draw_line(g.position + Vector2(6, 30), g.position + Vector2(30, 6), Color(1, 1, 1, 0.6), 3)
		"L":
			draw_rect(g, Color("#d9a97e"))
			draw_rect(g, ink, false, 2)
			var warm: bool = house.cond_ok("laptop")
			var lid: bool = house.has_twist("laptop", "lid") and not s.opened.get("laptop", false)
			var lr := Rect2(g.position + Vector2(5, 8), Vector2(g.size.x - 10, g.size.y - 14))
			draw_rect(lr, Color("#3d3550") if lid else (Color("#9fe0ff") if warm else Color("#6a6a80")))
			draw_rect(lr, ink, false, 2)
			if warm and not lid:
				draw_rect(lr.grow(3), Color(1.0, 0.55, 0.3, 0.25 + 0.1 * sin(t * 4)), false, 3)
		"c":
			# her desk chair, seen from above: seat, back, five little wheels
			var cc := r.get_center() + Vector2(0, 3)
			for i in 5:
				var a := TAU * i / 5.0 + 0.3
				draw_line(cc, cc + Vector2(cos(a), sin(a)) * 16, Color("#3a2a44"), 3)
				draw_circle(cc + Vector2(cos(a), sin(a)) * 16, 2.5, ink)
			var warm_c: bool = int(s.get("chair_warm_until", -1)) > int(s.turn)
			if warm_c:
				draw_circle(cc, 17, Color(1.0, 0.55, 0.3, 0.22 + 0.08 * sin(t * 4)))
			draw_circle(cc, 12, Color("#8a5a44"))
			draw_circle(cc, 12, ink, false, 2)
			draw_rect(Rect2(cc + Vector2(-13, -17), Vector2(26, 7)), Color("#6e4636"))
			draw_rect(Rect2(cc + Vector2(-13, -17), Vector2(26, 7)), ink, false, 2)
		"B", "P":
			_draw_bed(p, r)
		"X":
			if s.basket:
				var lid: bool = house.has_twist("laundry", "lid") and not s.opened.get("laundry", false)
				draw_rect(g, Color("#e6c99a"))
				for i in 4:
					draw_line(g.position + Vector2(0, 6 + i * 9), g.position + Vector2(g.size.x, 6 + i * 9), Color("#b8945f"), 2)
				if lid:
					draw_rect(Rect2(g.position - Vector2(2, 2), Vector2(g.size.x + 4, 10)), Color("#b8945f"))
				else:
					draw_circle(g.get_center() + Vector2(-6, -4), 8, Color("#ffffff"))
					draw_circle(g.get_center() + Vector2(6, -2), 8, Color("#bfe3c8"))
				draw_rect(g, ink, false, 2)
		"b":
			_draw_box(r)
		"K":
			draw_circle(r.get_center(), 18, Color("#ffc6d9"))
			draw_circle(r.get_center(), 11, Color("#ffe3ec"))
			draw_circle(r.get_center(), 18, ink, false, 2)
			draw_rect(Rect2(r.position + Vector2(28, 2), Vector2(12, 8)), C_PAPER)
			_txt(r.position + Vector2(28, 9), "$", 8, C_BLOOD)
		"E":
			draw_circle(r.get_center() + Vector2(0, 4), 12, Color("#7fb4e0"))
			draw_circle(r.get_center() + Vector2(0, 4), 12, ink, false, 2)
			draw_circle(r.get_center() + Vector2(0, 4), 6, Color("#a7643c"))
		"o":
			var room := House.room_of(p)
			var broken: bool = s.lamps_broken.get(room, false)
			var on := house.evening() and house.lit(room)
			if broken:
				draw_line(r.get_center() + Vector2(-14, 10), r.get_center() + Vector2(14, 14), ink, 4)
				draw_circle(r.get_center() + Vector2(10, 10), 8, Color("#f1e3a0"))
			else:
				if on:
					draw_circle(r.get_center(), 26, Color(1, 0.9, 0.5, 0.25))
				draw_circle(r.get_center(), 12, Color("#fff1b8") if on else Color("#f1e3c8"))
				draw_circle(r.get_center(), 12, ink, false, 2)
		"H":
			draw_rect(g, Color("#8a5a44"))
			var cols := [C_BLOOD, C_MINT, C_VOID, C_EMBER, C_LILAC]
			for i in 5:
				draw_rect(Rect2(g.position + Vector2(3 + i * 7, 5), Vector2(5, g.size.y - 10)), cols[(i + p.x) % 5])
			draw_rect(g, ink, false, 2)
		"R":
			var rg := r.grow_individual(0, -5, 0, -5)
			draw_rect(rg, Color("#f2c9a6"))
			draw_rect(rg.grow(-4), Color("#d9906a"), false, 2)
			var dc := rg.get_center()
			draw_colored_polygon(PackedVector2Array([dc + Vector2(0, -8), dc + Vector2(9, 0), dc + Vector2(0, 8), dc + Vector2(-9, 0)]), Color("#e7a57f"))
			draw_circle(dc, 2.5, C_PAPER)
			draw_line(rg.position, rg.position + Vector2(rg.size.x, 0), ink, 1.5)
			draw_line(rg.end - Vector2(rg.size.x, 0), rg.end, ink, 1.5)
			for side in [-1, 1]:
				var q := p + Vector2i(side, 0)
				if House.ch(q) != "R":
					var ex := rg.position.x if side < 0 else rg.end.x
					draw_line(Vector2(ex, rg.position.y), Vector2(ex, rg.end.y), ink, 1.5)
					for i in 5:
						var fy := rg.position.y + 3 + i * (rg.size.y - 6) / 4.0
						draw_line(Vector2(ex, fy), Vector2(ex + side * 5, fy), Color("#d9906a"), 1.5)
		"Z":
			draw_rect(g, Color("#8a5a44"))
			draw_rect(g, ink, false, 2)
			draw_circle(g.position + Vector2(8, g.size.y * 0.5), 3, C_EYE)
		"d":
			if house.door_closed():
				draw_rect(r.grow_individual(0, -12, 0, -12), Color("#8a5a44"))
				draw_rect(r.grow_individual(0, -12, 0, -12), ink, false, 2)
		"p":
			if s.plant_down:
				draw_set_transform(r.get_center() + Vector2(0, 8), PI * 0.5, Vector2.ONE)
				draw_texture_rect(plant_tex, Rect2(Vector2(-30, -30), Vector2(60, 60)), false)
				draw_set_transform(Vector2.ZERO)
			else:
				draw_texture_rect(plant_tex, Rect2(r.position + Vector2(-10, -22), Vector2(62, 62)), false)
	# the cup on the counter
	if p == D.CUP_TILE and s.cup:
		if s.cup_down:
			draw_circle(_center(p + Vector2i.DOWN) + Vector2(-8, 6), 5, C_PAPER)
			draw_circle(_center(p + Vector2i.DOWN) + Vector2(6, 10), 4, C_PAPER)
			draw_line(_center(p + Vector2i.DOWN) + Vector2(-12, 14), _center(p + Vector2i.DOWN) + Vector2(14, 4), Color("#7a4a2a"), 3)
		else:
			var edge: float = 6.0 * float(s.swats.get("cup", 0))
			var cp := r.get_center() + Vector2(edge, 6 + edge * 0.6)
			draw_rect(Rect2(cp - Vector2(7, 9), Vector2(14, 16)), C_PAPER)
			draw_rect(Rect2(cp - Vector2(7, 9), Vector2(14, 16)), C_INK, false, 2)
			draw_arc(cp + Vector2(8, 0), 4, -PI / 2, PI / 2, 8, C_INK, 2)
			draw_line(cp + Vector2(-2, -12), cp + Vector2(1, -18), Color(1, 1, 1, 0.7), 2)


func _draw_box(r: Rect2) -> void:
	var it := Parcel.item(save.equip.get("box", ""))
	var col := Color("#d6ac78") if it.is_empty() else Color(it.color)
	var g := r.grow(-4)
	draw_rect(g, col)
	draw_rect(g, C_INK, false, 2)
	draw_line(g.position, g.position + Vector2(-6, -8), C_INK, 2)
	draw_line(g.position + Vector2(g.size.x, 0), g.position + Vector2(g.size.x + 6, -8), C_INK, 2)
	if it.get("id", "") == "box_crate":
		_txt(g.position + Vector2(2, 22), "MERCH", 8, C_PAPER)


func _draw_sofa(p: Vector2i, r: Rect2) -> void:
	# one long sofa across its tiles: back, seat cushions, armrests at the ends
	var left := House.ch(p + Vector2i.LEFT) != "S"
	var right := House.ch(p + Vector2i.RIGHT) != "S"
	var body := r.grow_individual(0, -2, 0, -4)
	draw_rect(body, Color("#b79bd0"))
	draw_rect(Rect2(body.position, Vector2(body.size.x, 12)), Color("#9a7cb8"))
	var cush := Rect2(body.position + Vector2(3, 14), Vector2(body.size.x - 6, body.size.y - 18))
	draw_rect(cush, Color("#c6addc"))
	draw_rect(cush, Color("#8f70ab"), false, 1.5)
	if left:
		draw_rect(Rect2(body.position, Vector2(8, body.size.y)), Color("#8f70ab"))
	if right:
		draw_rect(Rect2(body.end - Vector2(8, body.size.y), Vector2(8, body.size.y)), Color("#8f70ab"))
	draw_line(body.position, body.position + Vector2(body.size.x, 0), C_INK, 2)
	draw_line(body.end - Vector2(body.size.x, 0), body.end, C_INK, 2)
	if left:
		draw_line(body.position, body.position + Vector2(0, body.size.y), C_INK, 2)
	if right:
		draw_line(body.end - Vector2(0, body.size.y), body.end, C_INK, 2)


func _draw_table(p: Vector2i, r: Rect2) -> void:
	var left := House.ch(p + Vector2i.LEFT) != "T"
	var right := House.ch(p + Vector2i.RIGHT) != "T"
	var top := r.grow_individual(-3 if left else 0, -4, -3 if right else 0, -2)
	draw_rect(top, Color("#d9a97e"))
	for i in 3:
		draw_line(top.position + Vector2(0, 8 + i * 10), top.position + Vector2(top.size.x, 8 + i * 10), Color("#c08f66"), 1)
	draw_rect(Rect2(top.position + Vector2(0, 12), Vector2(top.size.x, 12)), Color("#fbf6ee", 0.85))
	draw_line(top.position, top.position + Vector2(top.size.x, 0), C_INK, 2)
	draw_line(top.end - Vector2(top.size.x, 0), top.end, C_INK, 2)
	if left:
		draw_line(top.position, top.position + Vector2(0, top.size.y), C_INK, 2)
		draw_circle(top.get_center() + Vector2(4, -2), 7, Color("#ffd1a8"))
		draw_circle(top.get_center() + Vector2(4, -2), 7, C_INK, false, 1.5)
		draw_circle(top.get_center() + Vector2(1, -4), 3, C_BLOOD)
		draw_circle(top.get_center() + Vector2(7, -1), 3, C_MINT.darkened(0.2))
	if right:
		draw_line(top.end - Vector2(0, top.size.y), top.end, C_INK, 2)


func _draw_bed(p: Vector2i, r: Rect2) -> void:
	# her bed: headboard on top, pillows (P) and the quilt (B)
	var is_bed := func(q: Vector2i) -> bool: return House.ch(q) in ["P", "B"]
	var left: bool = not is_bed.call(p + Vector2i.LEFT)
	var right: bool = not is_bed.call(p + Vector2i.RIGHT)
	var up: bool = not is_bed.call(p + Vector2i.UP)
	var down: bool = not is_bed.call(p + Vector2i.DOWN)
	var b := r.grow_individual(-3 if left else 0, -2 if up else 0, -3 if right else 0, -2 if down else 0)
	draw_rect(b, Color("#efe6f7"))
	if House.ch(p) == "B":
		var q := b.grow_individual(0, -6 if House.ch(p + Vector2i.UP) == "P" else 0, 0, 0)
		draw_rect(q, Color("#c9b5e6"))
		for i in 2:
			for j in 2:
				draw_rect(Rect2(q.position + Vector2(4 + i * 20, 4 + j * 18), Vector2(14, 12)), Color("#b9a1dc"))
		if House.ch(p + Vector2i.UP) == "P" or up:
			draw_rect(Rect2(q.position, Vector2(q.size.x, 7)), Color("#fbf6ee"))
			draw_line(q.position + Vector2(0, 7), q.position + Vector2(q.size.x, 7), Color("#a58fcb"), 1.5)
	else:
		var pr := Rect2(b.position + Vector2(4, 9), b.size - Vector2(8, 14))
		draw_rect(pr, C_PAPER)
		draw_rect(pr, C_INK, false, 2)
		draw_line(pr.position + Vector2(6, pr.size.y * 0.5), pr.end - Vector2(6, pr.size.y * 0.5), Color("#d9cfe4"), 1.5)
	if up:
		draw_rect(Rect2(b.position, Vector2(b.size.x, 6)), Color("#8a5a44"))
	if up:
		draw_line(b.position, b.position + Vector2(b.size.x, 0), C_INK, 2)
	if down:
		draw_line(b.end - Vector2(b.size.x, 0), b.end, C_INK, 2)
	if left:
		draw_line(b.position, b.position + Vector2(0, b.size.y), C_INK, 2)
	if right:
		draw_line(b.end - Vector2(0, b.size.y), b.end, C_INK, 2)


func _draw_sunbeam() -> void:
	# the good sunbeam: a warm shaft from the windows, sliding across the floor as the day goes
	if not house.cond_ok("sun"):
		return
	var s: Dictionary = house.s
	var end_t := D.BLINDS_END if house.has_twist("sun", "blinds") else D.SUN.y
	var f := clampf(float(int(s.turn) - D.SUN.x) / maxf(1.0, float(end_t - D.SUN.x)), 0.0, 1.0)
	var x0 := ORIGIN.x + 8 * TILE
	var x1 := ORIGIN.x + 11 * TILE
	var y0 := ORIGIN.y + 2 * TILE
	var y1 := ORIGIN.y + 4 * TILE - 6
	var slant := lerpf(TILE * 1.6, -TILE * 0.2, f)
	var a := 0.16 + 0.04 * sin(t * 1.5)
	draw_colored_polygon(PackedVector2Array([Vector2(x0, y0), Vector2(x1, y0), Vector2(x1 + slant, y1), Vector2(x0 + slant, y1)]), Color(1.0, 0.86, 0.42, a))
	for i in 4:
		var mx := x0 + 14 + i * 30 + slant * 0.5 + sin(t * 0.7 + i) * 6
		var my := y0 + 18 + fmod(t * 6.0 + i * 13.0, float(y1 - y0 - 24))
		draw_circle(Vector2(mx, my), 1.6, Color(1, 1, 1, 0.55))


func _draw_marks() -> void:
	var s: Dictionary = house.s
	# forbidden tiles: a tiny red "no" in the corner (the House Rules)
	for y in D.H:
		for x in D.W:
			var p := Vector2i(x, y)
			if house.forbidden(p):
				var c := _r(p).position + Vector2(TILE - 9, 9)
				draw_circle(c, 5, Color(C_BLOOD, 0.85))
				draw_line(c + Vector2(-3, 3), c + Vector2(3, -3), C_PAPER, 1.5)
	# want targets
	for w in s.wants:
		var st: String = house.want_state(w)
		if st == "done":
			continue
		var col := C_MINT.darkened(0.25) if st == "open" else (C_LILAC if st == "closed" else Color(0.6, 0.6, 0.65, 0.6))
		var pulse := 0.5 + 0.5 * sin(t * 4.0)
		for tl in _want_tiles(w):
			var rr := _r(tl).grow(-2 + pulse * 2 if st == "open" else -2)
			draw_rect(rr, col, false, 3)
			if st == "open" and D.WANTS[w].kind == "sit":
				var prog: int = s.progress.get(w, 0)
				var need: int = house.need(w)
				for i in need:
					draw_circle(_r(tl).position + Vector2(8 + i * 9, TILE - 7), 3.5, C_VOID if i < prog else Color(1, 1, 1, 0.8))
	# Ines's next steps
	var pv: Array = house.preview(6)
	for i in pv.size():
		var c := _center(pv[i])
		var a := 0.5 - i * 0.06
		draw_circle(c + Vector2(-5, 4), 4, Color(C_BLOOD if house.s.mode == "chase" else C_INK, a))
		draw_circle(c + Vector2(5, -4), 4, Color(C_BLOOD if house.s.mode == "chase" else C_INK, a))
	# hover
	if hover.x >= 0:
		draw_rect(_r(hover), Color(C_INK, 0.35), false, 2)


const TIPS := {
	"C": "Counter. House Rules: no cats.", "k": "The tap. Better than the bowl. Not allowed.", "F": "Fridge. The House Rules live here.",
	"T": "Table. Not allowed.", "u": "Shadow. A black cat here is invisible unless she's right next to you.",
	"S": "Sofa. Allowed, sadly.", "W": "Window sill. The good sunbeam lands here.", "L": "Laptop. Warm. Not allowed.",
	"c": "Her chair.", "P": "Her pillow. Not allowed.", "B": "Her bed. Allowed, for some reason.",
	"X": "Laundry corner. Not allowed once there's a basket.", "b": "The box. Better than any bed.",
	"K": "The nice bed she bought. Price tag still on. Where scoops end.", "E": "Your bowl. Boring.",
	"o": "Lamp. Swat it over and the room stays dark tonight (loud).", "H": "Bookshelf.", "R": "Rug.",
	"Z": "Front door. Meow here, then walk away when she comes.", "p": "The spiky houseplant from the neighbour with horns. Swattable.",
	"d": "Bedroom door. Shut? Swat to scratch it: she comes to open it.", "=": "Doorway.",
}


func _draw_tip() -> void:
	if hover.x < 0 or overlay.get_child_count() > 0:
		return
	var c := House.ch(hover)
	var tip: String = TIPS.get(c, "")
	if hover == D.CUP_TILE and house.s.cup and not house.s.cup_down:
		tip = "Her coffee cup. Swat it off (from next to it)."
	if tip == "":
		return
	var fs := settings.font_size(12)
	var w := body_font.get_string_size(tip, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 16
	var p := get_local_mouse_position() + Vector2(16, 18)
	p.x = minf(p.x, 1270 - w)
	draw_rect(Rect2(p, Vector2(w, fs + 12)), C_INK)
	draw_string(body_font, p + Vector2(8, fs + 3), tip, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, C_PAPER)


func _want_tiles(w: String) -> Array:
	var d: Dictionary = D.WANTS[w]
	match d.kind:
		"sit":
			return d.tiles
		"swat":
			return [D.CUP_TILE if d.target == "cup" else D.PLANT_TILE]
		"door":
			return [D.DOOR_TILE + Vector2i.LEFT]
		"shadow":
			var out: Array = []
			var r := House.room_of(house.s.ines)
			if r != "":
				var rr: Rect2i = D.ROOMS[r]
				for y in range(rr.position.y, rr.end.y):
					for x in range(rr.position.x, rr.end.x):
						if house.shadow(Vector2i(x, y)):
							out.append(Vector2i(x, y))
			return out
		"lap", "vacuum":
			return [house.s.ines]
		"doorway":
			var out: Array = []
			for p in house.preview(6):
				if House.ch(p) == "=" or House.ch(p) == "d":
					out.append(p)
			return out
	return []


func _draw_ines() -> void:
	var p := ines_draw
	var walking := not ines_queue.is_empty()
	var bob := -absf(sin(t * 18.0)) * 3.0 if walking else sin(t * 6.0) * 1.5
	draw_circle(p + Vector2(0, 14), 14, Color(0, 0, 0, 0.12))
	# slippers, stepping while she walks
	var stp := sin(t * 18.0) * 3.0 if walking else 0.0
	draw_circle(p + Vector2(-6, 17 + stp), 4, Color("#e7a57f"))
	draw_circle(p + Vector2(6, 17 - stp), 4, Color("#e7a57f"))
	# body: mint cardigan, peach top
	draw_rect(Rect2(p + Vector2(-12, -6 + bob), Vector2(24, 22)), Color("#9fd4b3"))
	draw_rect(Rect2(p + Vector2(-4, -6 + bob), Vector2(8, 22)), C_PEACH)
	draw_rect(Rect2(p + Vector2(-12, -6 + bob), Vector2(24, 22)), C_INK, false, 2)
	# head and hair bun
	draw_circle(p + Vector2(0, -16 + bob), 11, Color("#f2c9a8"))
	draw_arc(p + Vector2(0, -18 + bob), 11, PI, TAU, 12, Color("#4a2b3a"), 6)
	draw_circle(p + Vector2(0, -30 + bob), 6, Color("#4a2b3a"))
	draw_circle(p + Vector2(0, -16 + bob), 11, C_INK, false, 2)
	var eye_y := -16 + bob
	var chasing: bool = house.s.mode == "chase"
	if chasing:
		draw_line(p + Vector2(-7, eye_y - 4), p + Vector2(-2, eye_y - 2), C_INK, 2)
		draw_line(p + Vector2(7, eye_y - 4), p + Vector2(2, eye_y - 2), C_INK, 2)
		draw_circle(p + Vector2(-7, eye_y + 4), 2.5, Color(1, 0.4, 0.45, 0.6))
		draw_circle(p + Vector2(7, eye_y + 4), 2.5, Color(1, 0.4, 0.45, 0.6))
		draw_line(p + Vector2(-3, eye_y + 6), p + Vector2(3, eye_y + 6), C_INK, 1.5)
	elif house.s.mode == "answer" or (house.s.seen and not house.forbidden(house.s.cat)):
		draw_arc(p + Vector2(0, eye_y + 4), 3.5, 0.2, PI - 0.2, 8, C_INK, 1.5)
		draw_circle(p + Vector2(-7, eye_y + 4), 2.2, Color(1, 0.55, 0.6, 0.45))
		draw_circle(p + Vector2(7, eye_y + 4), 2.2, Color(1, 0.55, 0.6, 0.45))
	else:
		draw_line(p + Vector2(-2, eye_y + 6), p + Vector2(2, eye_y + 6), C_INK, 1.2)
	var asleep: bool = house.stop_id() == "bed" and house.s.arrived
	if asleep:
		draw_line(p + Vector2(-6, eye_y), p + Vector2(-2, eye_y), C_INK, 2)
		draw_line(p + Vector2(2, eye_y), p + Vector2(6, eye_y), C_INK, 2)
		_txt(p + Vector2(10, -30), "z z", 12, C_VOID)
	else:
		draw_circle(p + Vector2(-4, eye_y), 1.8, C_INK)
		draw_circle(p + Vector2(4, eye_y), 1.8, C_INK)
	if house.stop_id() == "vacuum" and house.s.arrived and house.s.mode == "routine":
		var vp := p + Vector2(16, 10)
		draw_rect(Rect2(vp, Vector2(16, 10)), Color("#9aa0b8"))
		draw_rect(Rect2(vp, Vector2(16, 10)), C_INK, false, 2)
		draw_line(p + Vector2(8, 0), vp + Vector2(4, 0), C_INK, 2)
		for i in 3:
			draw_arc(vp + Vector2(20, 5), 6.0 + i * 5 + fmod(t * 20.0, 5.0), -0.8, 0.8, 6, Color(C_INK, 0.4), 1.5)
	if house.s.seen and house.s.mode != "chase" and not asleep:
		_txt(p + Vector2(10, -28), "!", 18, C_EMBER, title_font)
	elif house.s.mode == "investigate":
		_txt(p + Vector2(10, -28), "?", 18, C_VOID, title_font)
	# what she's busy with (props)
	if house.s.mode == "routine" and house.s.arrived:
		var hp := p + Vector2(13, 6 + bob)
		match house.stop_id():
			"coffee":
				draw_rect(Rect2(hp - Vector2(4, 5), Vector2(9, 10)), C_PAPER)
				draw_rect(Rect2(hp - Vector2(4, 5), Vector2(9, 10)), C_INK, false, 1.5)
				draw_arc(hp + Vector2(6, 0), 3, -PI / 2, PI / 2, 6, C_INK, 1.5)
				for i in 2:
					draw_line(hp + Vector2(-1 + i * 4, -8 - fmod(t * 8.0 + i * 3.0, 6.0)), hp + Vector2(i * 4, -12 - fmod(t * 8.0 + i * 3.0, 6.0)), Color(C_SOFT, 0.5), 1.5)
			"read":
				var bp := p + Vector2(0, 8 + bob)
				draw_colored_polygon(PackedVector2Array([bp + Vector2(-12, -2), bp + Vector2(0, 2), bp + Vector2(12, -2), bp + Vector2(12, 8), bp + Vector2(0, 12), bp + Vector2(-12, 8)]), C_PAPER)
				draw_line(bp + Vector2(0, 2), bp + Vector2(0, 12), C_INK, 1.5)
				draw_polyline(PackedVector2Array([bp + Vector2(-12, -2), bp + Vector2(0, 2), bp + Vector2(12, -2), bp + Vector2(12, 8), bp + Vector2(0, 12), bp + Vector2(-12, 8), bp + Vector2(-12, -2)]), C_INK, 1.5)
			"tv":
				var fl := 0.18 + 0.12 * absf(sin(t * 7.0) * sin(t * 2.3))
				draw_circle(p + Vector2(0, -10), 20, Color(0.55, 0.75, 1.0, fl))
			"call", "work":
				if house.stop_id() == "call":
					draw_arc(p + Vector2(0, -18 + bob), 13, PI + 0.3, TAU - 0.3, 10, C_INK, 2.5)
					draw_line(p + Vector2(11, -12 + bob), p + Vector2(6, -6 + bob), C_INK, 2)
			"lunch":
				draw_rect(Rect2(hp - Vector2(6, 3), Vector2(12, 7)), Color("#e9c27a"))
				draw_line(hp + Vector2(-6, 0), hp + Vector2(6, 0), Color("#8fc98a"), 2)
				draw_rect(Rect2(hp - Vector2(6, 3), Vector2(12, 7)), C_INK, false, 1.2)
			"laundry":
				for i in 3:
					draw_rect(Rect2(hp + Vector2(-6, -i * 4), Vector2(12, 4)), [C_PAPER, C_MINT, C_LILAC][i])
					draw_rect(Rect2(hp + Vector2(-6, -i * 4), Vector2(12, 4)), C_INK, false, 1)


func _draw_cat(p: Vector2, tile: Vector2i, scale := 1.0, face := 0.0, ci: CanvasItem = null) -> void:
	if ci == null:
		ci = self
	var f := face if face != 0.0 else cat_face
	var shadowed := house.shadow(tile) if tile.x >= 0 else false
	var body := C_INK
	var sit := 0.0 if walk_queue.size() > 0 else 1.0
	var breathe := sin(t * 2.5) * 1.2 * scale
	ci.draw_set_transform(p, 0.0, Vector2(f * scale, scale))
	if not shadowed:
		ci.draw_circle(Vector2(0, 14), 14, Color(0, 0, 0, 0.12))
	# tail
	var sw := sin(t * 3.0) * 0.6
	var pts := PackedVector2Array()
	for i in 9:
		var k := i / 8.0
		pts.append(Vector2(-12 - k * 14, 8 - k * 18 + sin(k * 3.0 + sw) * 6))
	var puffed: bool = house.s.mode == "chase" and tile == house.s.cat
	var loafing := false
	if tile == house.s.cat:
		for w in house.s.progress:
			if int(house.s.progress[w]) > 0:
				loafing = true
	ci.draw_polyline(pts, body, 10.0 if puffed else 6.0, true)
	# body
	ci.draw_set_transform(p + Vector2(0, 0), 0.0, Vector2(f * scale, scale))
	if loafing:
		# the loaf: a smooth bread shape, no legs
		ci.draw_circle(Vector2(-6, 9), 11, body)
		ci.draw_circle(Vector2(5, 9), 11, body)
		ci.draw_rect(Rect2(Vector2(-12, 6), Vector2(22, 14)), body)
	else:
		ci.draw_circle(Vector2(-2, 6 - breathe * 0.3), 13 + sit, body)
		ci.draw_circle(Vector2(6, 9), 9, body)
	# collar
	var col_it := Parcel.item(save.equip.get("collar", ""))
	# head
	ci.draw_circle(Vector2(8, -8 + breathe * 0.2), 11, body)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(-1, -12), Vector2(1, -26), Vector2(8, -16)]), body)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(9, -16), Vector2(16, -26), Vector2(18, -10)]), body)
	ci.draw_colored_polygon(PackedVector2Array([Vector2(1, -15), Vector2(2, -22), Vector2(6, -16)]), Color("#6b3d6b"))
	if not col_it.is_empty():
		ci.draw_line(Vector2(1, 2), Vector2(16, 0), Color(col_it.color), 4)
		if col_it.id == "collar_bell" or col_it.id == "tag_not":
			ci.draw_circle(Vector2(10, 4), 3, C_EYE if col_it.id == "collar_bell" else C_PAPER)
		if col_it.id == "collar_spikes":
			for i in 3:
				ci.draw_colored_polygon(PackedVector2Array([Vector2(3 + i * 5, 1), Vector2(5 + i * 5, -4), Vector2(7 + i * 5, 1)]), C_LILAC)
	if not save.equip.get("crown", "").is_empty():
		ci.draw_colored_polygon(PackedVector2Array([Vector2(1, -20), Vector2(3, -30), Vector2(7, -24), Vector2(10, -32), Vector2(13, -24), Vector2(17, -30), Vector2(17, -20)]), C_PAPER)
		ci.draw_line(Vector2(3, -24), Vector2(15, -24), C_BLOOD, 1)
	# eyes: the only thing you see in the dark
	var blink := fmod(t + tile.x * 0.37, 4.0) < 0.12
	var eye_col := C_EYE
	if blink:
		ci.draw_line(Vector2(3, -9), Vector2(7, -9), eye_col, 2)
		ci.draw_line(Vector2(11, -9), Vector2(15, -9), eye_col, 2)
	else:
		ci.draw_circle(Vector2(5, -9), 3.2, eye_col)
		ci.draw_circle(Vector2(13, -9), 3.2, eye_col)
		ci.draw_line(Vector2(5, -11), Vector2(5, -7), C_INK, 1.4)
		ci.draw_line(Vector2(13, -11), Vector2(13, -7), C_INK, 1.4)
	ci.draw_set_transform(Vector2.ZERO)
	if shadowed:
		ci.draw_string(body_font, p + Vector2(-20, 30), "hidden", HORIZONTAL_ALIGNMENT_LEFT, -1, settings.font_size(10), C_PAPER)


func _draw_trail() -> void:
	for tr in trail:
		var age: float = t - tr.t
		if age > 3.0:
			continue
		var a := 0.35 * (1.0 - age / 3.0)
		var c: Vector2 = tr.p + Vector2(0, 10)
		draw_circle(c, 3.2, Color(C_INK, a))
		for i in 3:
			draw_circle(c + Vector2(-4 + i * 4, -5), 1.5, Color(C_INK, a))


func _draw_dark() -> void:
	if not house.evening():
		return
	for room in D.ROOMS:
		if house.lit(room):
			continue
		var rr: Rect2i = D.ROOMS[room]
		draw_rect(Rect2(ORIGIN + Vector2(rr.position) * TILE, Vector2(rr.size) * TILE), Color(0.11, 0.05, 0.14, 0.55))
	# cat eyes glow through the dark
	if not house.lit(House.room_of(house.s.cat)):
		var f := cat_face
		draw_circle(cat_draw + Vector2(5 * f, -9), 3.5, C_EYE)
		draw_circle(cat_draw + Vector2(13 * f, -9), 3.5, C_EYE)


func _draw_bubble() -> void:
	var text: String = house.s.bubble
	if text == "":
		return
	var fs := settings.font_size(13)
	var w := minf(260.0, body_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 20)
	var h := body_font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, w - 16, fs).y + 12
	var p := ines_draw + Vector2(-w * 0.5, -48 - h)
	p.x = clampf(p.x, ORIGIN.x, ORIGIN.x + D.W * TILE - w)
	p.y = maxf(p.y, ORIGIN.y - 10)
	var r := Rect2(p, Vector2(w, h))
	var col := C_PAPER if house.s.mode != "chase" else Color("#ffe1e4")
	draw_rect(r, col)
	draw_rect(r, C_INK, false, 2)
	draw_colored_polygon(PackedVector2Array([Vector2(ines_draw.x - 6, r.end.y), Vector2(ines_draw.x + 6, r.end.y), Vector2(ines_draw.x, r.end.y + 9)]), C_INK)
	draw_multiline_string(body_font, p + Vector2(8, 4 + fs), text, HORIZONTAL_ALIGNMENT_LEFT, w - 16, fs, -1, C_INK)


func _draw_fx() -> void:
	for f in fx:
		var a: float = clampf(f.life / f.max, 0.0, 1.0)
		if f.kind == "text":
			var rise: float = (1.0 - a) * 30.0
			var fs: int = settings.font_size(f.size)
			var w := title_font.get_string_size(f.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var pos: Vector2 = f.pos + Vector2(-w * 0.5, -rise)
			draw_string_outline(title_font, pos, f.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(C_PAPER, a))
			draw_string(title_font, pos, f.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(f.col, a))
		elif f.kind == "paw":
			var ext := sin((1.0 - a) * PI)
			var from: Vector2 = f.from + Vector2(0, -4)
			var tip: Vector2 = from.lerp(f.to, 0.2 + 0.6 * ext)
			draw_line(from, tip, C_INK, 7)
			draw_circle(tip, 6, C_INK)
			var dir: Vector2 = (f.to - f.from).normalized()
			var side := Vector2(-dir.y, dir.x)
			for i in 3:
				draw_circle(tip + dir * 4 + side * (i - 1) * 3.5, 1.6, Color("#f29bb7"))
		else:
			f.pos += f.vel * get_process_delta_time()
			draw_circle(f.pos, 3.0 * a + 1, Color(f.col, a))


func _draw_top() -> void:
	draw_rect(Rect2(0, 0, size.x, 60), C_INK)
	# laid out by measured widths, so large text never overlaps
	var wof := func(txt: String, sz: int, f: Font) -> float: return f.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, settings.font_size(sz)).x
	var x := 18.0
	_txt(Vector2(x, 40), "Contrary Cat", 28, C_PAPER, title_font)
	x += float(wof.call("Contrary Cat", 28, title_font)) + 28
	var s: Dictionary = house.s
	_txt(Vector2(x, 38), _day_label(), 18, C_LILAC, title_font)
	x += float(wof.call(_day_label(), 18, title_font)) + 28
	var clock := House.clock(s.turn)
	var phase := "evening: dark rooms hide you" if house.evening() else ("sunbeam hours" if s.turn >= D.SUN.x and s.turn <= D.SUN.y else "daytime")
	var smug := "Smug: %d" % gacha.balance("smug")
	var sx: float = size.x - 20 - float(wof.call(smug, 16, title_font))
	if ghost:
		sx -= float(wof.call("LAZY DAY (bot)  Esc", 13, body_font)) + 16
		_txt(Vector2(size.x - 20 - wof.call("LAZY DAY (bot)  Esc", 13, body_font), 38), "LAZY DAY (bot)  Esc", 13, C_EMBER)
	var info := "%s  ·  turn %d/%d  ·  %s" % [clock, s.turn, D.DAY_TURNS, phase]
	if x + float(wof.call(info, 15, body_font)) > sx - 16:
		info = "%s  ·  %d/%d" % [clock, s.turn, D.DAY_TURNS]
	_txt(Vector2(x, 38), info, 15, C_PAPER)
	_txt(Vector2(sx, 38), smug, 16, C_EYE, title_font)


func _day_label() -> String:
	var d: int = house.week.day
	return "Week %d · Day %d of %d" % [d / D.WEEK_LEN + 1, d % D.WEEK_LEN + 1, D.WEEK_LEN]


func _draw_panel() -> void:
	var s: Dictionary = house.s
	var x := PANEL_X
	var w := 312.0
	draw_rect(Rect2(x, 70, w, 546), C_PAPER)
	draw_rect(Rect2(x, 70, w, 546), C_INK, false, 2)
	var y := 96.0
	_txt(Vector2(x + 14, y), "TODAY YOU WANT", 15, C_VOID, title_font)
	y += 10
	for wid in s.wants:
		var d: Dictionary = D.WANTS[wid]
		var st: String = house.want_state(wid)
		var mark := "✓" if st == "done" else ("…" if st == "wait" else ("✗" if house.rude(wid) else "•"))
		var col := C_SOFT if st == "done" else C_INK
		var mcol := C_MINT.darkened(0.3) if st == "done" else (C_BLOOD if house.rude(wid) else C_VOID)
		_txt(Vector2(x + 14, y + 18), mark, 16, mcol, title_font)
		var name: String = d.name
		var h := _wrap(Vector2(x + 34, y + 18), name, 14, col, w - 48)
		y += h + 2
		var sub := ""
		match st:
			"done":
				sub = "Done" + ("  ·  she watched" if s.defiant.get(wid, false) else "")
			"wait":
				sub = "Not yet: " + d.blurb
			"closed":
				sub = "Swat it open first (loud)."
			_:
				sub = d.blurb
				if d.kind == "sit":
					sub = "%d/%d turns  ·  %s" % [s.progress.get(wid, 0), house.need(wid), d.blurb]
		var tw: Array = house.twists(wid)
		if not tw.is_empty() and st != "done":
			sub += "  The house learned: " + D.TWIST_TEXT[tw[-1]]
		y += _wrap(Vector2(x + 34, y + 12), sub, 11, C_SOFT, w - 48) + 8
	y += 6
	draw_line(Vector2(x + 12, y), Vector2(x + w - 12, y), Color(C_INK, 0.3), 1)
	y += 22
	_txt(Vector2(x + 14, y), "INES", 15, C_VOID, title_font)
	y += 4
	y += _wrap(Vector2(x + 14, y + 16), house.ines_doing() + ".", 13, C_INK, w - 28) + 2
	var nxt: String = house.next_stop_text()
	if nxt != "" and s.mode == "routine":
		y += _wrap(Vector2(x + 14, y + 14), nxt + ".", 11, C_SOFT, w - 28)
	var tips := []
	if s.turn < s.meow_ignore_until:
		tips.append("Ignores meows for %d more turns." % (s.meow_ignore_until - s.turn))
	if house.sees():
		tips.append("She can see you.")
	if not tips.is_empty():
		y += _wrap(Vector2(x + 14, y + 16), " ".join(tips), 12, C_BLOOD, w - 28)
	y += 18
	draw_line(Vector2(x + 12, y), Vector2(x + w - 12, y), Color(C_INK, 0.3), 1)
	y += 22
	_txt(Vector2(x + 14, y), "HOUSE RULES (on the fridge)", 13, C_BLOOD, title_font)
	y += 4
	var rules := ["No cats on the counter or table.", "Not on the laptop. Not on my pillow.", "Not in the clean laundry."]
	for rl in rules:
		y += _wrap(Vector2(x + 14, y + 14), "· " + rl, 11, C_SOFT, w - 28)
	y += 6
	_wrap(Vector2(x + 14, y + 14), "She scoops you only if she SEES you breaking one. Shadows (hatched) and dark rooms hide a black cat.", 11, C_INK, w - 28)


func _draw_log() -> void:
	var lg: Array = house.s.log
	var y := 650.0
	for i in range(maxi(0, lg.size() - 3), lg.size()):
		var line: String = lg[i]
		var fs := settings.font_size(12)
		while line.length() > 8 and body_font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > 445:
			line = line.substr(0, line.length() - 4) + "…"
		_txt(Vector2(820, y), line, 12, C_INK if i == lg.size() - 1 else C_SOFT)
		y += 20
	_txt(Vector2(16, 700), "Move: arrows/WASD or click a tile  ·  Click a want target to walk there  ·  Enter: next on a card  ·  F1 help", 11, C_SOFT)


func _draw_title_bg() -> void:
	# a big cat in a box, sitting on the House Rules
	var c := Vector2(940, 430)
	for i in 6:
		draw_circle(Vector2(940, 300), 330 - i * 40, Color(1, 1, 1, 0.05))
	draw_set_transform(c + Vector2(0, -30), 0.0, Vector2(5.0, 5.0))
	var sw := sin(t * 2.0) * 0.5
	var pts := PackedVector2Array()
	for i in 9:
		var k := i / 8.0
		pts.append(Vector2(14 + k * 12, 4 - k * 20 + sin(k * 3.0 + sw) * 4))
	draw_polyline(pts, C_INK, 4.0, true)
	draw_circle(Vector2(0, 6), 14, C_INK)
	draw_circle(Vector2(0, -8), 11, C_INK)
	draw_colored_polygon(PackedVector2Array([Vector2(-9, -12), Vector2(-8, -26), Vector2(-1, -16)]), C_INK)
	draw_colored_polygon(PackedVector2Array([Vector2(1, -16), Vector2(8, -26), Vector2(10, -10)]), C_INK)
	draw_colored_polygon(PackedVector2Array([Vector2(-7, -15), Vector2(-7, -22), Vector2(-3, -16)]), Color("#6b3d6b"))
	draw_colored_polygon(PackedVector2Array([Vector2(3, -16), Vector2(7, -22), Vector2(8, -14)]), Color("#6b3d6b"))
	var blink := fmod(t, 5.0) < 0.15
	if blink:
		draw_line(Vector2(-6, -9), Vector2(-2, -9), C_EYE, 1.2)
		draw_line(Vector2(2, -9), Vector2(6, -9), C_EYE, 1.2)
	else:
		draw_circle(Vector2(-4, -9), 2.6, C_EYE)
		draw_circle(Vector2(4, -9), 2.6, C_EYE)
		draw_line(Vector2(-4, -11), Vector2(-4, -7), C_INK, 0.8)
		draw_line(Vector2(4, -11), Vector2(4, -7), C_INK, 0.8)
	var col_it := Parcel.item(save.equip.get("collar", ""))
	if not col_it.is_empty():
		draw_line(Vector2(-7, 2), Vector2(7, 2), Color(col_it.color), 2)
	if not save.equip.get("crown", "").is_empty():
		draw_colored_polygon(PackedVector2Array([Vector2(-8, -18), Vector2(-7, -27), Vector2(-3, -22), Vector2(0, -29), Vector2(3, -22), Vector2(7, -27), Vector2(8, -18)]), C_PAPER)
		draw_line(Vector2(-6, -21), Vector2(6, -21), C_BLOOD, 0.8)
	draw_set_transform(Vector2.ZERO)
	# box front over the cat (the box you wear, if any)
	var bx := Rect2(c + Vector2(-150, 0), Vector2(300, 170))
	var box_it := Parcel.item(save.equip.get("box", ""))
	draw_rect(bx, Color("#d6ac78") if box_it.is_empty() else Color(box_it.color))
	draw_rect(bx, C_INK, false, 4)
	draw_colored_polygon(PackedVector2Array([bx.position, bx.position + Vector2(-40, -36), bx.position + Vector2(30, -36), bx.position + Vector2(60, 0)]), Color("#c4955f"))
	draw_colored_polygon(PackedVector2Array([bx.position + Vector2(300, 0), bx.position + Vector2(340, -36), bx.position + Vector2(270, -36), bx.position + Vector2(240, 0)]), Color("#c4955f"))
	draw_rect(Rect2(bx.position + Vector2(130, 0), Vector2(40, 170)), Color("#efe0be"))
	var note := Rect2(c + Vector2(-110, 60), Vector2(180, 74))
	draw_rect(note, Color("#fff8c9"))
	draw_rect(note, C_INK, false, 2)
	draw_string(body_font, note.position + Vector2(10, 24), "HOUSE RULES", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, C_BLOOD)
	draw_line(note.position + Vector2(6, 18), note.position + Vector2(170, 30), C_BLOOD, 3)
	draw_string(body_font, note.position + Vector2(10, 50), "1. No cats on the table.", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, C_SOFT)
	draw_string(body_font, note.position + Vector2(10, 66), "(she sat on them)", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, C_VOID)
	draw_string(title_font, Vector2(820, 690), "Do whatever you want.", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, C_SOFT)


# ================================================================= screens

func _clear_overlay() -> void:
	for c in overlay.get_children():
		c.queue_free()
		overlay.remove_child(c)


func _close_overlay() -> void:
	_clear_overlay()
	ui.visible = in_game
	_refresh_hud()


func _card(w := 720.0, h := 520.0, dim := true) -> PanelContainer:
	_clear_overlay()
	if dim:
		var bg := ColorRect.new()
		bg.color = Color(0.11, 0.05, 0.14, 0.72)
		bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		bg.mouse_filter = Control.MOUSE_FILTER_STOP
		overlay.add_child(bg)
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = C_PAPER
	sb.border_color = C_INK
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 28; sb.content_margin_right = 28
	sb.content_margin_top = 20; sb.content_margin_bottom = 20
	if settings.get_value("high_contrast"):
		sb.bg_color = Color.WHITE
		sb.set_border_width_all(5)
	p.add_theme_stylebox_override("panel", sb)
	p.size = Vector2(w, h)
	p.position = (Vector2(1280, 720) - p.size) * 0.5
	overlay.add_child(p)
	_fit(p, w)
	return p


## Shrink the card to its content once the labels have wrapped, and centre it.
func _fit(p: PanelContainer, w: float) -> void:
	p.modulate.a = 0.0
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_instance_valid(p):
		return
	var hh := minf(700.0, p.get_combined_minimum_size().y)
	p.size = Vector2(w, hh)
	p.position = (Vector2(1280, 720) - p.size) * 0.5
	p.modulate.a = 1.0


func _label(parent: Control, text: String, size := 16, col := C_INK, font: Font = null, center := false) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_override("font", font if font else body_font)
	l.add_theme_font_size_override("font_size", settings.font_size(size))
	l.add_theme_color_override("font_color", col)
	if center:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(l)
	return l


func _vbox(parent: Control, sep := 10) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	parent.add_child(v)
	return v


func _row(parent: Control) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	parent.add_child(h)
	return h


func _btn(parent: Control, text: String, cb: Callable, primary := false, w := 200.0) -> Button:
	var b := _mk_button(parent, text, cb, Vector2.ZERO, Vector2(w, 44), primary)
	b.custom_minimum_size = Vector2(w, 44)
	return b


func show_title() -> void:
	if ghost and not ghost_stash.is_empty():
		house.week = ghost_stash.week
		house.s = ghost_stash.s
		ghost_stash = {}
	elif in_game:
		_write_save()   # leaving mid-day keeps the day (Continue picks up on this turn)
	in_game = false
	ghost = false
	walk_queue.clear()
	ui.visible = false
	_clear_overlay()
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(root)
	var v := VBoxContainer.new()
	v.position = Vector2(90, 70)
	v.size = Vector2(560, 600)
	v.add_theme_constant_override("separation", 10)
	root.add_child(v)
	_label(v, "Contrary Cat", 64, C_INK, title_font)
	_label(v, "Her name for you is Pumpkin. You disagree.", 20, C_VOID)
	_label(v, "A black cat, one house, two weeks. Ines has rules. You have Wants. The house learns, and so do you.", 15, C_SOFT)
	var sp := Control.new(); sp.custom_minimum_size = Vector2(0, 8); v.add_child(sp)
	var playing: bool = house.s.turn > 0 or house.week.day > 0
	if playing and not house.game_over():
		_btn(v, "Continue day %d" % (house.week.day + 1), _continue, true, 300)
	_btn(v, "New game", _confirm_new, not playing, 300)
	var tg := CheckButton.new()
	tg.text = "Proper Cat (no undo)"
	tg.button_pressed = save.proper_cat
	tg.add_theme_font_override("font", body_font)
	tg.add_theme_color_override("font_color", C_INK)
	tg.toggled.connect(func(on): save.proper_cat = on; _write_save())
	v.add_child(tg)
	_btn(v, "The Mystery Parcel (free gacha)", _show_parcel, false, 300)
	_btn(v, "Closet", show_closet, false, 300)
	_btn(v, "Watch a Lazy Day (the bot plays)", _start_ghost, false, 300)
	var r := _row(v)
	r.alignment = BoxContainer.ALIGNMENT_BEGIN
	_btn(r, "Settings", show_settings, false, 140)
	_btn(r, "How to play", show_help, false, 140)
	_btn(r, "Credits", show_credits, false, 140)
	_label(v, "A Jam Jars game by Artache. Prototype, 7 December 2026.", 11, C_SOFT)
	queue_redraw()


## Starting over wipes the two weeks in progress, so ask first (Smug and the Closet stay).
func _confirm_new() -> void:
	var in_progress: bool = (house.week.day > 0 or house.s.turn > 0) and not house.game_over()
	if not in_progress:
		_new_week()
		return
	var p := _card(560, 220)
	var v := _vbox(p, 12)
	_label(v, "Start over?", 26, C_INK, title_font, true)
	_label(v, "You lose your two weeks so far (you are on day %d), and the house forgets what it learned. Your Smug and the Closet stay." % (house.week.day + 1), 14, C_SOFT, null, true)
	var row := _row(v)
	_btn(row, "Keep playing", show_title, true, 200)
	_btn(row, "Start over", _new_week, false, 200)


func _new_week() -> void:
	house.new_week()
	undo_stack.clear()
	_write_save()
	in_game = true
	_snap_draw()
	show_day_intro()


func _continue() -> void:
	in_game = true
	_snap_draw()
	if house.s.over:
		show_day_result()
	elif house.s.turn == 0:
		show_day_intro()
	else:
		_close_overlay()


func _start_ghost() -> void:
	ghost_stash = house.to_dict()   # the Lazy Day plays on a copy; your own week comes back after
	house.new_week()
	ghost = true
	in_game = true
	_snap_draw()
	_close_overlay()
	ui.visible = false


func show_day_intro() -> void:
	ui.visible = false
	var p := _card(760, 560)
	var v := _vbox(p, 10)
	_label(v, _day_label(), 34, C_INK, title_font, true)
	if house.week.day == D.WEEK_LEN:
		_label(v, "Week 2: She's onto you. New Wants, a vacuum, and everything the house learned last week still stands.", 14, C_BLOOD, null, true)
	var note := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#fff8c9")
	sb.border_color = Color("#d8c26a")
	sb.set_border_width_all(2)
	sb.content_margin_left = 16; sb.content_margin_right = 16; sb.content_margin_top = 10; sb.content_margin_bottom = 10
	note.add_theme_stylebox_override("panel", sb)
	v.add_child(note)
	_label(note, "On the fridge: \"%s\"" % D.NOTES[house.week.day], 15, C_INK)
	_label(v, "Today you want:", 18, C_VOID, title_font)
	for w in house.s.wants:
		var d: Dictionary = D.WANTS[w]
		var line: String = ("✗ " if house.rude(w) else "• ") + d.name + "  —  " + d.blurb
		_label(v, line, 14, C_INK)
		var tw: Array = house.twists(w)
		if not tw.is_empty():
			_label(v, "     The house learned: " + D.TWIST_TEXT[tw[-1]], 12, C_BLOOD)
	_label(v, "✗ = against the House Rules: more Smug, but if she sees you, she comes to scoop you.", 12, C_SOFT)
	if house.week.day >= 4:
		_label(v, "Four Wants, one cat, one day. Not every day fits all four: pick the ones worth the trouble.", 12, C_SOFT)
	var tt := []
	for i in house.s.stops.size():
		tt.append("%s %s" % [House.clock(D.STOP_TIMES[i]), D.STOPS[house.s.stops[i]].say.to_lower()])
	_label(v, "Her day:  " + "  ·  ".join(tt), 12, C_VOID)
	var r := _row(v)
	_btn(r, "Start the day", _start_the_day, true, 240)
	_btn(r, "How to play", show_help, false, 160)


func _start_the_day() -> void:
	fade = 1.0
	_close_overlay()
	_tip("start")
	for w in house.s.wants:
		if not house.twists(w).is_empty():
			_tip("twist")


func show_day_result() -> void:
	if house.week.results.is_empty():
		return
	ui.visible = false
	var r: Dictionary = house.week.results[-1]
	# pay once: the card can be shown again (Esc, Continue), the Smug can't
	if not ghost and not r.get("paid", false):
		gacha.add_resource("smug", r.smug)
		r["paid"] = true
	_write_save()
	var p := _card(720, 520)
	var v := _vbox(p, 8)
	_label(v, "Day %d is over" % ((int(r.day) - 1) % D.WEEK_LEN + 1), 22, C_SOFT, title_font, true)
	_label(v, r.stamp, 44, C_BLOOD if r.done >= 4 else C_VOID, metal_font, true)
	_label(v, "Wants done: %d of %d   ·   scooped %d time%s" % [r.done, r.of, r.scoops, "" if r.scoops == 1 else "s"], 16, C_INK, null, true)
	for l in r.lines:
		_label(v, "· " + l, 13, C_INK)
	_label(v, "+%d Smug for the Mystery Parcel (from today's Wants; never from waiting)." % r.smug, 14, C_VOID)
	var card := "Contrary Cat, day %d: %s. %d/%d Wants, scooped %d. Smug +%d." % [r.day, r.stamp, r.done, r.of, r.scoops, r.smug]
	var row := _row(v)
	if house.week_over():
		_btn(row, "Week %d verdict" % (house.chapter() + 1), show_week_end, true, 240)
	else:
		_btn(row, "Next day", func(): house.next_day(); undo_stack.clear(); _snap_draw(); _write_save(); show_day_intro(), true, 200)
		if not save.proper_cat:
			_btn(row, "Replay this day", _replay_day, false, 180)
	_btn(row, "Copy result card", func(): DisplayServer.clipboard_set(card), false, 180)


func _replay_day() -> void:
	# take back the day's result and Smug, then restart the same day
	var r: Dictionary = house.week.results.pop_back()
	house.week.smug -= r.smug
	for w in house.s.done:
		house.week.level[w] = maxi(0, int(house.week.level.get(w, 1)) - 1)
	gacha.resources["smug"] = maxi(0, gacha.balance("smug") - r.smug)
	house.start_day()
	undo_stack.clear()
	_snap_draw()
	_write_save()
	show_day_intro()


func _draw_week_days(c: Control) -> void:
	# the week at a glance: one paw a day, a toe for each Want done
	var first: int = house.chapter() * D.WEEK_LEN + 1
	var by_day := {}
	for r in house.week.results:
		by_day[int(r.day)] = r
	var w := 92.0
	var x0 := (c.size.x - w * D.WEEK_LEN) * 0.5
	for i in D.WEEK_LEN:
		var d := first + i
		var cx := x0 + w * i + w * 0.5
		var r: Dictionary = by_day.get(d, {})
		var done: int = int(r.get("done", 0))
		var of: int = int(r.get("of", 4))
		var played := not r.is_empty()
		var col := C_INK if played else Color(C_SOFT, 0.35)
		c.draw_circle(Vector2(cx, 21), 9, col)
		for k in of:
			var a := -PI * 0.85 + k * (PI * 0.7 / maxf(1.0, of - 1))
			var tp := Vector2(cx, 21) + Vector2(cos(a), sin(a)) * 14
			c.draw_circle(tp, 4.2, C_EMBER if k < done else Color(col, 0.25 if played else 0.2))
			c.draw_arc(tp, 4.2, 0, TAU, 10, col, 1)
		c.draw_string(body_font, Vector2(cx + 14, 33), "D%d" % (d - first + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, settings.font_size(11), C_SOFT)


func show_week_end() -> void:
	ui.visible = false
	var wt: Dictionary = house.week_total()
	var last: Dictionary = house.week.results[-1] if not house.week.results.is_empty() else {}
	if not last.get("week_counted", false):
		save.weeks = int(save.weeks) + 1
		last["week_counted"] = true
	save.best = maxi(int(save.best), int(wt.done))
	_write_save()
	var p := _card(760, 540)
	var v := _vbox(p, 12)
	_label(v, "Week %d is over" % wt.week, 22, C_SOFT, title_font, true)
	_label(v, wt.verdict, 48, C_BLOOD, metal_font, true)
	var art := Control.new()
	art.custom_minimum_size = Vector2(700, 190)
	art.draw.connect(_draw_end_art.bind(art, wt.key))
	v.add_child(art)
	_label(v, "%d of %d Wants  ·  %d Smug earned" % [wt.done, wt.of, wt.smug], 18, C_INK, null, true)
	var days := Control.new()
	days.custom_minimum_size = Vector2(700, 38)
	days.draw.connect(_draw_week_days.bind(days))
	v.add_child(days)
	_label(v, "Ines's last note: \"%s\"" % wt.note, 15, C_VOID)
	var row := _row(v)
	if not house.game_over():
		_btn(row, "On to week 2", func(): house.next_day(); undo_stack.clear(); _snap_draw(); _write_save(); show_day_intro(), true, 220)
	_btn(row, "Start over" if not house.game_over() else "Start a new game", _confirm_new, house.game_over(), 220)
	_btn(row, "The Mystery Parcel", _show_parcel, false, 220)
	_btn(row, "Title", show_title, false, 140)


## The end-of-week picture: Ines on the sofa, the cat where it wants to be, the House Rules on the floor.
func _draw_end_art(c: Control, key: String) -> void:
	var w := 700.0
	c.draw_rect(Rect2(0, 0, w, 190), Color("#f6e2d4"))
	c.draw_rect(Rect2(0, 0, w, 60), Color("#f1cdb9"))
	for i in 14:
		c.draw_line(Vector2(25 + i * 50, 0), Vector2(25 + i * 50, 60), Color("#ecc3ad"), 6)
	c.draw_rect(Rect2(0, 60, w, 6), C_PAPER)
	# window with a moon
	c.draw_rect(Rect2(500, 10, 120, 44), Color("#3b2a5a"))
	c.draw_circle(Vector2(590, 28), 10, Color("#fff1b8"))
	c.draw_rect(Rect2(500, 10, 120, 44), C_INK, false, 3)
	# sofa
	c.draw_rect(Rect2(160, 70, 340, 60), Color("#9a7cb8"))
	c.draw_rect(Rect2(150, 110, 360, 50), Color("#b79bd0"))
	c.draw_rect(Rect2(150, 110, 360, 50), C_INK, false, 3)
	# Ines, sitting
	var ip := Vector2(300, 100)
	c.draw_rect(Rect2(ip + Vector2(-24, 0), Vector2(48, 44)), Color("#9fd4b3"))
	c.draw_rect(Rect2(ip + Vector2(-8, 0), Vector2(16, 44)), C_PEACH)
	c.draw_circle(ip + Vector2(0, -18), 20, Color("#f2c9a8"))
	c.draw_arc(ip + Vector2(0, -22), 20, PI, TAU, 16, Color("#4a2b3a"), 10)
	c.draw_circle(ip + Vector2(0, -44), 10, Color("#4a2b3a"))
	c.draw_arc(ip + Vector2(-7, -18), 3, PI + 0.3, TAU - 0.3, 6, C_INK, 2)
	c.draw_arc(ip + Vector2(7, -18), 3, PI + 0.3, TAU - 0.3, 6, C_INK, 2)
	c.draw_arc(ip + Vector2(0, -8), 6, 0.3, PI - 0.3, 8, C_INK, 2)
	# the cat: on her lap if the week went well, on the sofa's top otherwise (still contrary)
	var cp := ip + Vector2(0, 22) if key != "low" else Vector2(440, 64)
	c.draw_circle(cp + Vector2(-10, 4), 16, C_INK)
	c.draw_circle(cp + Vector2(10, 4), 16, C_INK)
	c.draw_circle(cp + Vector2(16, -12), 13, C_INK)
	c.draw_colored_polygon(PackedVector2Array([cp + Vector2(6, -18), cp + Vector2(8, -34), cp + Vector2(16, -22)]), C_INK)
	c.draw_colored_polygon(PackedVector2Array([cp + Vector2(18, -22), cp + Vector2(26, -34), cp + Vector2(28, -14)]), C_INK)
	c.draw_line(cp + Vector2(10, -13), cp + Vector2(15, -13), C_EYE, 2)
	c.draw_line(cp + Vector2(19, -13), cp + Vector2(24, -13), C_EYE, 2)
	c.draw_polyline(PackedVector2Array([cp + Vector2(-24, 6), cp + Vector2(-38, -6), cp + Vector2(-34, -20)]), C_INK, 6, true)
	# the House Rules, crumpled on the floor
	var rp := Vector2(560, 150)
	c.draw_colored_polygon(PackedVector2Array([rp, rp + Vector2(70, -8), rp + Vector2(76, 26), rp + Vector2(4, 32)]), Color("#fff8c9"))
	c.draw_line(rp + Vector2(10, 10), rp + Vector2(64, 4), C_BLOOD, 2)
	c.draw_line(rp + Vector2(10, 18), rp + Vector2(60, 13), C_SOFT, 1)
	c.draw_line(rp + Vector2(4, 30), rp + Vector2(76, -6), C_BLOOD, 3)
	c.draw_rect(Rect2(0, 0, w, 190), C_INK, false, 3)
	# a little box in the corner, of course
	c.draw_rect(Rect2(40, 130, 70, 46), Color("#d6ac78"))
	c.draw_rect(Rect2(40, 130, 70, 46), C_INK, false, 2)


func show_help() -> void:
	var back := show_day_intro if in_game and house.s.turn == 0 else (show_title if not in_game else _close_overlay)
	var p := _card(820, 600)
	var v := _vbox(p, 8)
	_label(v, "How to be a contrary cat", 28, C_INK, title_font, true)
	# the rules scroll when the text is large (150% text no longer pushes the card off the screen)
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.custom_minimum_size = Vector2(760, 450)
	v.add_child(sc)
	var lines_box := VBoxContainer.new()
	lines_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lines_box.add_theme_constant_override("separation", 6)
	sc.add_child(lines_box)
	for line in [
		"Every day you have four Wants. Do them, whatever Ines thinks. A day is %d turns, 08:00 to midnight; nothing happens unless you act." % D.DAY_TURNS,
		"Move with arrows/WASD or click a tile. Space loafs a turn. X swats something next to you (cups, the plant, lamps, lids, a shut door). M meows.",
		"Ines walks her rounds (footprints show her next steps). She sees the whole room she's in, unless you're in a hatched shadow. Next to her, she always sees you.",
		"If she sees you on something forbidden (red dot), she says NO and tiptoes over. Get down and she lets it go. If she reaches you, you're scooped into the bed she bought.",
		"Swatting is loud: she comes to look. Meowing makes her come to you (then she ignores meows for a while). Use both to move her around the house.",
		"She keeps a timetable (on the day card and her panel). Every time you pull her away she runs later, and late stops get cut short. Plan around her day, not against it.",
		"From 18:00 rooms are dark unless she's in them with the lamp on. Knock a lamp over and her room stays dark too. A black cat in the dark is two yellow eyes.",
		"The house learns: every Want you do, she counters next time (blinds, lids, a shut door, the cup moved back).",
		"Week 2 adds the vacuum, her warm chair, her lap, doorways and watching her from the shadows. What the house learned in week 1 stays.",
		"Smug comes from finished days. Spend it in the Mystery Parcel for collars and boxes. Looks only, odds printed, no money, ever.",
	]:
		_label(lines_box, "· " + line, 14, C_INK)
	_btn(v, "Got it", back, true, 200)


func show_credits() -> void:
	var p := _card(760, 520)
	var v := _vbox(p, 8)
	_label(v, "Credits", 30, C_INK, title_font, true)
	for line in [
		"Contrary Cat: a Jam Jars prototype by Artache, made with Claude for Nero, 7 December 2026.",
		"Code, house, cat and Ines drawn in code. Sounds synthesised in code (no samples).",
		"Spiky houseplant: a painted Contrary Garden thistle (Artache, GPT Images on the studio's own account).",
		"Gacha cards, sigils and panels: the Jam Jars kit (drawn in code by Artache).",
		"Fonts: New Rocker, Metal Mania, Inter (SIL Open Font License 1.1).",
		"Engine: Godot 4.5.1 (MIT).",
	]:
		_label(v, "· " + line, 14, C_INK)
	_btn(v, "Back", show_title, true, 200)


func show_settings() -> void:
	var p := _card(640, 480)
	var v := _vbox(p, 10)
	_label(v, "Settings", 30, C_INK, title_font, true)
	var opts := OptionButton.new()
	for sc in [1.0, 1.25, 1.5]:
		opts.add_item("Text size %d%%" % int(sc * 100))
	opts.selected = [1.0, 1.25, 1.5].find(settings.get_value("text_scale"))
	opts.item_selected.connect(func(i): settings.set_value("text_scale", [1.0, 1.25, 1.5][i]); show_settings())
	v.add_child(opts)
	for key in [["reduce_motion", "Reduce motion (no shakes or sparks)"], ["high_contrast", "High contrast panels"], ["hold_to_repeat", "Hold a key to keep walking"]]:
		var cb := CheckButton.new()
		cb.text = key[1]
		cb.button_pressed = settings.get_value(key[0])
		cb.add_theme_color_override("font_color", C_INK)
		cb.toggled.connect(func(on): settings.set_value(key[0], on))
		v.add_child(cb)
	var vol := HSlider.new()
	vol.min_value = 0.0; vol.max_value = 1.0; vol.step = 0.05
	vol.value = settings.get_value("master_volume")
	vol.custom_minimum_size = Vector2(300, 24)
	vol.value_changed.connect(func(x): settings.set_value("master_volume", x); _apply_volume())
	_label(v, "Volume", 14, C_INK)
	v.add_child(vol)
	var mus := HSlider.new()
	mus.min_value = 0.0; mus.max_value = 1.0; mus.step = 0.05
	mus.value = settings.get_value("music_volume")
	mus.custom_minimum_size = Vector2(300, 24)
	mus.value_changed.connect(func(x): settings.set_value("music_volume", x))
	_label(v, "Music", 14, C_INK)
	v.add_child(mus)
	_label(v, "Odds are always printed in the Parcel. That one isn't a setting.", 12, C_SOFT)
	_btn(v, "Back", show_title if not in_game else _close_overlay, true, 200)


func show_closet() -> void:
	var p := _card(820, 580)
	var v := _vbox(p, 8)
	_label(v, "Closet", 30, C_INK, title_font, true)
	_label(v, "What you got from the Parcel. Looks only. Click to wear, click again to take it off.", 13, C_SOFT, null, true)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	v.add_child(row)
	var pv := Control.new()
	pv.custom_minimum_size = Vector2(220, 300)
	pv.draw.connect(func():
		pv.draw_rect(Rect2(Vector2.ZERO, pv.size), Color(C_LAV, 0.8))
		pv.draw_rect(Rect2(Vector2(0, pv.size.y - 70), Vector2(pv.size.x, 70)), Color("#ead9c0"))
		var it := Parcel.item(save.equip.get("box", ""))
		var col := Color("#d6ac78") if it.is_empty() else Color(it.color)
		var br := Rect2(Vector2(40, pv.size.y - 110), Vector2(140, 76))
		pv.draw_rect(Rect2(br.position - Vector2(0, 14), Vector2(br.size.x, 14)), col.darkened(0.35))
		_draw_cat(Vector2(110, pv.size.y - 150), Vector2i(-1, -1), 3.0, 1.0, pv)
		pv.draw_rect(br, col)
		pv.draw_rect(br, C_INK, false, 3)
		pv.draw_colored_polygon(PackedVector2Array([br.position, br.position + Vector2(-16, -22), br.position + Vector2(18, -22), br.position + Vector2(30, 0)]), col.lightened(0.1))
		pv.draw_colored_polygon(PackedVector2Array([br.position + Vector2(br.size.x, 0), br.position + Vector2(br.size.x + 16, -22), br.position + Vector2(br.size.x - 18, -22), br.position + Vector2(br.size.x - 30, 0)]), col.lightened(0.1))
		if it.get("id", "") == "box_crate":
			pv.draw_string(title_font, br.position + Vector2(30, 50), "MERCH", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, C_PAPER)
		pv.draw_string(body_font, Vector2(12, 24), "Pumpkin, as worn", HORIZONTAL_ALIGNMENT_LEFT, -1, settings.font_size(13), C_SOFT))
	row.add_child(pv)
	closet_preview = pv
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	row.add_child(grid)
	var any := false
	for it in Parcel.BANNER.pool:
		if not gacha.owns(it.id):
			continue
		any = true
		var slot: String = it.kind
		var worn: bool = save.equip.get(slot, "") == it.id
		var b := _btn(grid, ("✓ " if worn else "") + it.name, _toggle_equip.bind(slot, it.id), worn, 240)
		b.tooltip_text = "%s (%s). %s" % [it.name, it.rarity, it.blurb]
	if not any:
		_label(v, "Nothing yet. Finish a day for Smug, then open the Mystery Parcel.", 14, C_INK, null, true)
	_btn(v, "Back", show_title, true, 200)


func _show_parcel() -> void:
	_clear_overlay()
	var snd := func(n: String): return load("res://assets/audio/%s.wav" % n)
	var th = load("res://addons/jj_kit/jj_gacha_theme.gd").from_folder("res://assets/ui", {
		"banner": "parcel_banner",
		"fonts": {"title": title_font, "accent": title_font},
		"colors": {"rarity": {"common": Color("#bfe3c8"), "rare": Color("#c9a6dc"), "epic": Color("#7b3fe4"), "legend": Color("#ff9a3c")}},
		"lines": {"rummage": [
			"You climb into the parcel. Something is in your box. You push it out.",
			"Ines: \"That's for you!\" You: (sits on the packing slip)",
			"Rustle. Rustle. Crinkle. You have never been happier.",
			"The tape loses. It always loses."],
			"legend": "She made a crown out of her own rules. You wear it like it was always yours."},
		"sounds": {"common": snd.call("mrrp"), "rare": snd.call("chord"), "epic": snd.call("riff"), "legend": snd.call("crowd"), "toss": snd.call("purr")},
	})
	var st = Settings.new()
	st.load_settings()
	var p = load("res://addons/jj_kit/jj_gacha_panel.gd").new()
	p.setup(gacha, st, {"font": body_font, "title_font": title_font, "ink": C_INK}, {"smug": "Smug", "lumens": "Lumens"}, th)
	overlay.add_child(p)
	p.closed.connect(_parcel_closed)


func _parcel_closed() -> void:
	_write_save()
	show_title()


func _toggle_equip(slot: String, id: String) -> void:
	save.equip[slot] = "" if save.equip.get(slot, "") == id else id
	_write_save()
	show_closet()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and in_game and not ghost:
		_write_save()
