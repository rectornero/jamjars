extends Control
## Contrary Puzzled: screens, input and save. Rules live in rules.gd, drawing in board_view.gd.

const R := preload("res://scripts/rules.gd")
const LV := preload("res://scripts/levels.gd")
const ST := preload("res://scripts/story.gd")
const PX := preload("res://scripts/pix.gd")
const SV := preload("res://scripts/solver.gd")
const BN := preload("res://scripts/banners.gd")
const BoardView := preload("res://scripts/board_view.gd")
const G := preload("res://addons/jj_kit/jj_gacha.gd")
const W := preload("res://addons/jj_kit/jj_lumens_stub.gd")
const S := preload("res://addons/jj_kit/jj_settings.gd")

const SAVE_PATH := "user://puzzled.save"
## Other Skulled Ones are Hornwall's sprite in other plate, cape and horn sets.
const CAST := {"hornwall": [], "wellbreaker": ["ember", "grey", "notched"], "grimgor": ["slag", "grey", "notched"],
	"vex": ["mint", "void", "default"], "vorga": ["void", "nocrumbs", "gilded"]}
const INK := Color("#1d1024")
const BONE := Color("#f3e8f7")
const LAV := Color("#e9dcf2")
const PEACH := Color("#f7e3d7")
const BLOOD := Color("#c2243b")
const VELVET := Color("#2a1836")

var font_px: Font = preload("res://assets/fonts/PixelifySans.ttf")
var font_metal: Font = preload("res://assets/fonts/MetalMania-Regular.ttf")

var save := {"cleared": {}, "par": {}, "seen_opening": false, "open_road": false, "look": {"plate": "default", "cape": "default", "horns": "default"}, "gacha": {}, "nerve_log": [], "rooms_v": 22}
var settings
var gacha
var screen := ""
var room_i := 0
var board
var undo: Array = []
var view: Control
var root: Control
var bark: Label
var hud: Label
var _dialog: Array = []
var _dialog_done: Callable
var _sfx := {}
var _bark_i := 0
var _idle_t := 0.0
var _run_panics := 0
var _run_undos := 0
var _gacha_panel: Node
var _notes: Control
var _reword_t := 0.0
## The kit panel was made for Contrary Garden; these swap its garden words for this jar's.
const REWORD := {"The Fence": "The Rail", "Greenhouse open: everything is unlocked.": "Wardrobe open: every look is unlocked.", "Greenhouse": "Open"}
var _hint_busy := false
var _shot_mode := false
var _music: AudioStreamPlayer
var _ghost := ""        # moves left for the ghost walk; empty = not walking
var _ghost_t := 0.0
var _title_hero: TextureRect


func _ready() -> void:
	theme = Theme.new()
	theme.default_font = font_px
	theme.default_font_size = 20
	settings = S.new()
	settings.path = "user://jj_settings.cfg"
	settings.load_settings()
	settings.changed.connect(_apply_settings)
	_load()
	gacha = G.new(int(save.get("seed", 0)) if save.has("seed") else 0)
	if not save.has("seed"):
		save["seed"] = randi()
		gacha = G.new(int(save.seed))
	gacha.wallet = W.open("contrary-puzzled")
	for b in BN.banners():
		gacha.add_banner(b)
	gacha.from_dict(save.get("gacha", {}))
	for n in ["step", "nope", "panic", "push", "jar", "lamp", "crawl", "win", "frozen", "click"]:
		var p := AudioStreamPlayer.new()
		p.stream = load("res://assets/sfx/%s.wav" % n)
		add_child(p)
		_sfx[n] = p
	_music = AudioStreamPlayer.new()
	_music.stream = load("res://assets/sfx/music_road.wav")
	add_child(_music)
	_music.finished.connect(_music.play)
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	_apply_settings()
	if "--shot" in OS.get_cmdline_user_args():
		_shot_mode = true
		return
	show_title()


## Road loop for the first rooms and menus; the altar dirge from The Chase (room 14) to the Bone Altar.
const LATE_ROAD := 13
var _track := "music_road"

func _set_track(t: String) -> void:
	if t == _track or _music == null:
		return
	_track = t
	var was := _music.playing
	_music.stream = load("res://assets/sfx/%s.wav" % t)
	if was:
		_music.play()


func _apply_settings() -> void:
	theme.default_font_size = settings.font_size(20)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.0001, float(settings.get_value("master_volume")))))
	if _music:
		var mv: float = settings.get_value("music_volume")
		_music.volume_db = linear_to_db(maxf(0.0001, mv * 0.6))
		if mv <= 0.01:
			_music.stop()
		elif not _music.playing and not _shot_mode:
			_music.play()
	if view != null:
		view.reduce_motion = settings.get_value("reduce_motion")
		view.high_contrast = settings.get_value("high_contrast")


func _play(n: String) -> void:
	if _sfx.has(n):
		_sfx[n].play()


# ---------------- save ----------------

func _load() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if d is Dictionary:
		save.merge(d, true)
	# v0.6 put four rooms before the Bone Altar (was room 17, now 21): move old saves along.
	if d is Dictionary and int(d.get("rooms_v", 18)) < 22:
		for key in ["cleared", "par"]:
			var m: Dictionary = save[key]
			if m.has("17"):
				m["21"] = m["17"]
				m.erase("17")
		save["rooms_v"] = 22


func _save() -> void:
	save["gacha"] = gacha.to_dict()
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(save))


# ---------------- UI helpers ----------------

var fade_enabled := true
var _fade: ColorRect
var _fade_tw: Tween

func _clear() -> void:
	for c in root.get_children():
		c.queue_free()
	# a short dip to dark between screens (off with Reduce motion)
	if fade_enabled and not settings.get_value("reduce_motion"):
		if _fade == null:
			_fade = ColorRect.new()
			_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
			_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_fade.z_index = 100
			add_child(_fade)
		move_child(_fade, get_child_count() - 1)
		_fade.color = Color(0.07, 0.03, 0.1, 0.6)
		if _fade_tw:
			_fade_tw.kill()
		_fade_tw = create_tween()
		_fade_tw.tween_property(_fade, "color:a", 0.0, 0.22)
	view = null
	bark = null
	hud = null


func _bg(col: Color = LAV) -> void:
	var bg := ColorRect.new()
	bg.color = col
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)


func _label(parent: Node, text: String, size := 20, col := INK, metal := false, wrap := true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", settings.font_size(size))
	l.add_theme_color_override("font_color", col)
	if metal:
		l.add_theme_font_override("font", font_metal)
	if wrap and (parent is VBoxContainer or parent is PanelContainer):
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l


func _box(col: Color, border: Color, bw := 4) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_content_margin_all(12)
	sb.anti_aliasing = false
	return sb


func _button(parent: Node, text: String, cb: Callable, primary := false, size := 22) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override("font_size", settings.font_size(size))
	var base := BLOOD if primary else Color("#5a4466")
	b.add_theme_stylebox_override("normal", _box(base, INK))
	b.add_theme_stylebox_override("hover", _box(base.lightened(0.15), INK))
	b.add_theme_stylebox_override("pressed", _box(base.darkened(0.2), INK))
	b.add_theme_stylebox_override("focus", _box(Color(0, 0, 0, 0), Color("#ffd86b"), 3))
	b.add_theme_stylebox_override("disabled", _box(Color("#8f8496"), INK))
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, BONE)
	b.pressed.connect(func(): _play("click"); cb.call())
	parent.add_child(b)
	return b


func _panel(parent: Node, rect: Rect2, col := VELVET) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _box(col, INK, 6))
	p.position = rect.position
	p.size = rect.size
	parent.add_child(p)
	return p


func _hero_pic(parent: Node, scale_px: int, scared := false) -> TextureRect:
	var t := TextureRect.new()
	t.texture = PX.hero(scared, save.look.plate, save.look.cape, save.look.horns)
	t.custom_minimum_size = Vector2(16, 16) * scale_px
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	parent.add_child(t)
	return t


func _nerve() -> int:
	return gacha.balance("nerve")


# ---------------- title ----------------

func show_title() -> void:
	_set_track("music_road")
	screen = "title"
	_clear()
	_bg(Color("#e9dcf2"))
	var deco := Control.new()
	deco.set_anchors_preset(Control.PRESET_FULL_RECT)
	deco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	deco.draw.connect(_title_deco.bind(deco))
	root.add_child(deco)
	var col := VBoxContainer.new()
	col.position = Vector2(80, 60)
	col.size = Vector2(620, 600)
	col.add_theme_constant_override("separation", 10)
	root.add_child(col)
	_label(col, "A JAM JAR FROM ARTACHE", 18, Color("#5a4466"))
	var t := _label(col, "Contrary Puzzled", 76, INK, true)
	t.add_theme_color_override("font_outline_color", PEACH)
	t.add_theme_constant_override("outline_size", 10)
	_label(col, "Hornwall is the bravest Skulled One alive. He is terrified of very small things.", 22, Color("#3b2a48"))
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 14)
	col.add_child(sp)
	var cleared: int = save.cleared.size()
	_button(col, "Walk the Road" if cleared == 0 else "Continue the Road (%d/%d)" % [cleared, LV.ROOMS.size()], show_road, true, 28).custom_minimum_size = Vector2(420, 58)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	col.add_child(row)
	_button(row, "Wardrobe", show_wardrobe)
	_button(row, "Brave Face (gacha)", show_gacha)
	_button(row, "Bad Dreams", show_dreams)
	_button(row, "Settings", show_settings)
	_button(row, "Credits", show_credits)
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 10)
	col.add_child(row2)
	_button(row2, "Open the road: " + ("ON" if save.open_road else "off"), func(): save.open_road = not save.open_road; _save(); show_title())
	_button(row2, "Open the wardrobe: " + ("ON" if gacha.greenhouse else "off"), func(): gacha.unlock_all(not gacha.greenhouse); _save(); show_title())
	_label(col, "Nerve: %d   (earned by finishing rooms; spend it at the Brave Face stall or in the Wardrobe)" % _nerve(), 16, Color("#5a4466"))
	_label(col, "Arrows or WASD move · Space waits · Z undo · R restart · H hint · G ghost · Esc back", 16, Color("#5a4466"))
	var hero := _hero_pic(root, 22, false)
	hero.position = Vector2(880, 150)
	_title_hero = hero


func _title_deco(c: Control) -> void:
	# a giant hero needs a tiny crumb on the title screen
	var px := 8.0
	c.draw_rect(Rect2(700, 560, 580, 160), Color("#e2d2ee"))
	for i in 12:
		c.draw_rect(Rect2(700 + i * 48, 560, 2, 160), Color("#d3c0e3"))
	c.draw_texture_rect(PX.tex(PX.SMALL.crumb), Rect2(1130, 520, 16 * px, 16 * px), false)
	c.draw_string(font_px, Vector2(1140, 560), "(crumb)", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color("#5a4466"))


# ---------------- road ----------------

func _unlocked(i: int) -> bool:
	return save.open_road or i == 0 or save.cleared.has(str(i - 1)) or save.cleared.has(str(i))


func show_road() -> void:
	_set_track("music_road")
	if not save.seen_opening:
		save.seen_opening = true
		_save()
		_talk(ST.OPENING, show_road)
		return
	screen = "road"
	_clear()
	_bg(Color("#e9dcf2"))
	_label(root, "The Road to the Bone Altar", 40, INK, true).position = Vector2(60, 26)
	_label(root, "Nerve %d" % _nerve(), 22, BLOOD).position = Vector2(1080, 40)
	var n: int = LV.ROOMS.size()
	var per_row := int(ceil(n / 2.0))
	var pts: Array = []
	for i in n:
		var row := i / per_row
		var k := i % per_row
		var x := 110.0 + k * (1060.0 / maxf(1, per_row - 1))
		if row == 1:
			x = 1170.0 - k * (1060.0 / maxf(1, per_row - 1))
		pts.append(Vector2(x, 250.0 + row * 250.0 + 0.0))
	var here := 0
	for i in n:
		if _unlocked(i):
			here = i
	var deco := Control.new()
	deco.set_anchors_preset(Control.PRESET_FULL_RECT)
	deco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(deco)
	deco.draw.connect(func():
		for i in range(n - 1):
			var a2: Vector2 = pts[i]
			var b2: Vector2 = pts[i + 1]
			if i == per_row - 1:
				deco.draw_line(a2, a2 + Vector2(70, 0), Color("#c9bcd6"), 16)
				deco.draw_line(a2 + Vector2(70, 0), b2 + Vector2(70, 0), Color("#c9bcd6"), 16)
				deco.draw_line(b2 + Vector2(70, 0), b2, Color("#c9bcd6"), 16)
			else:
				deco.draw_line(a2, b2, Color("#c9bcd6"), 16)
		for i in n:
			var c: Color = Color("#bfe3c8") if save.cleared.has(str(i)) else (Color("#c2243b") if _unlocked(i) else Color("#8f8496"))
			deco.draw_rect(Rect2(pts[i] - Vector2(12, 12), Vector2(24, 24)), Color("#1d1024"))
			deco.draw_rect(Rect2(pts[i] - Vector2(8, 8), Vector2(16, 16)), c)
		var hero_t: Texture2D = PX.hero(false, save.look.plate, save.look.cape, save.look.horns)
		if here == n - 1:
			deco.draw_texture_rect(hero_t, Rect2(pts[n - 1] + Vector2(-104, -32), Vector2(64, 64)), false)
		else:
			deco.draw_texture_rect(hero_t, Rect2(pts[here] + (Vector2(-32, 18) if (here % per_row) % 2 == 1 else Vector2(-32, -84)), Vector2(64, 64)), false)
			deco.draw_texture_rect(PX.tex(PX.EXIT), Rect2(pts[n - 1] + Vector2(-104, -32), Vector2(64, 64)), false)
		pass)
	for i in n:
		var room: Dictionary = LV.ROOMS[i]
		var k := str(i)
		var mark := ""
		if save.cleared.has(k):
			mark = "\nbest %d" % int(save.cleared[k]) + ("  PAR" if save.par.has(k) else "")
		var label := "%d. %s%s" % [i + 1, room.name, mark] if _unlocked(i) else "%d. ???" % (i + 1)
		var b := _button(root, label, start_room.bind(i, true), i == here and not save.cleared.has(k), 13 if n > 22 else 14)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var bw := 140.0 if n > 26 else 150.0
		b.custom_minimum_size = Vector2(bw, 66 if n > 22 else 0)
		b.size = Vector2(bw, 54)
		b.position = pts[i] + Vector2(-bw / 2.0, (-96.0 if n > 22 else -84.0) if (i % per_row) % 2 == 1 else 22.0)
		b.disabled = not _unlocked(i)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var bot := HBoxContainer.new()
	bot.position = Vector2(60, 640)
	bot.add_theme_constant_override("separation", 10)
	root.add_child(bot)
	_button(bot, "Back", show_title)
	_button(bot, "Wardrobe", show_wardrobe)
	_button(bot, "Field Notes", show_notes)
	_label(bot, "   best = your fewest moves   PAR = at or under par   Open the road on the title unlocks every room.", 16, Color("#5a4466"), false, false)


# ---------------- dialogue ----------------

func _talk(lines: Array, done: Callable) -> void:
	if save.get("skip_story", false):
		# rule cards still show: they are how the game teaches
		lines = lines.filter(func(ln): return ln[0] == "rule")
		if lines.is_empty():
			done.call()
			return
	screen = "talk"
	_dialog = lines.duplicate()
	_dialog_done = done
	_clear()
	_bg(Color("#2a1836"))
	_next_line()


func _next_line() -> void:
	for c in root.get_children():
		if c.name == "Line":
			c.queue_free()
	if _dialog.is_empty():
		_dialog_done.call()
		return
	var ln: Array = _dialog.pop_front()
	var box := Control.new()
	box.name = "Line"
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(box)
	if CAST.has(ln[0]):
		var c: Array = CAST[ln[0]]
		var t := TextureRect.new()
		t.texture = PX.cast(ln[0], c[0], c[1], c[2]) if ln[0] != "hornwall" else PX.hero(true, save.look.plate, save.look.cape, save.look.horns)
		t.custom_minimum_size = Vector2(16, 16) * 20
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		t.position = Vector2(140 if ln[0] == "hornwall" else 820, 140)
		t.size = t.custom_minimum_size
		t.flip_h = ln[0] != "hornwall"
		box.add_child(t)
	var p := _panel(box, Rect2(120, 470, 1040, 190), Color("#1c0d24"))
	var v := VBoxContainer.new()
	p.add_child(v)
	var who: String = ST.NAMES.get(ln[0], "")
	if ln[0] == "rule":
		who = "How it works"
		p.add_theme_stylebox_override("panel", _box(Color("#3b2a48"), Color("#bfe3c8"), 6))
	if who != "":
		_label(v, who, 26, Color("#ffd86b"), true)
	_label(v, ln[1], 26, BONE)
	_label(v, "click, Space or Enter", 14, Color("#8f8496"))
	var skip := _button(box, "Skip", func(): _dialog.clear(); _next_line(), false, 16)
	skip.position = Vector2(1140, 20)


# ---------------- play ----------------

func start_room(i: int, with_intro := false) -> void:
	room_i = i
	_ghost = ""
	_idle_t = 0.0
	_run_panics = 0
	_run_undos = 0
	_set_track("music_altar" if i >= LATE_ROAD and i != DREAM and not _rd(i).get("home", false) else "music_road")
	var nm: String = _rd(i).name
	if with_intro and ST.INTROS.has(nm):
		var lines: Array = ST.INTROS[nm].duplicate()
		if ST.RULES.has(nm):
			lines.append(["rule", ST.RULES[nm]])
		_talk(lines, start_room.bind(i, false))
		return
	screen = "play"
	_clear()
	_bg(Color("#3b2a48"))
	board = R.from_rows(_rd(i).rows)
	undo.clear()
	var top := _panel(root, Rect2(0, 0, 1280, 64), Color("#1c0d24"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	top.add_child(row)
	_label(row, _room_title(i), 24, Color("#ffd86b"), true)
	hud = _label(row, "", 17, BONE)
	hud.clip_text = true
	hud.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hud.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_button(row, "Undo (Z)", do_undo, false, 13)
	_button(row, "Restart (R)", restart, false, 13)
	_button(row, "Wait (Spc)", func(): act(Vector2i.ZERO), false, 13)
	_button(row, "Hint (H)", hint, false, 13)
	_button(row, "Ghost (G)", ghost_walk, false, 13)
	_button(row, "Zones", func(): view.show_fear = not view.show_fear, false, 13)
	_button(row, "Notes (N)", show_notes, false, 13)
	_button(row, "Road (Esc)" if i != DREAM else "Dreams (Esc)", show_road if i != DREAM else func(): show_dreams(_dream.code), false, 13)
	view = BoardView.new()
	view.position = Vector2(16, 72)
	view.size = Vector2(1248, 560)
	view.look = save.look
	view.show_fear = save.get("fear_default", true)
	view.reduce_motion = settings.get_value("reduce_motion")
	view.high_contrast = settings.get_value("high_contrast")
	root.add_child(view)
	view.set_board(board)
	view.cell_clicked.connect(_on_cell)
	var bp := _panel(root, Rect2(16, 640, 1248, 68), Color("#1c0d24"))
	bark = _label(bp, "", 22, PEACH)
	bark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if board.dark:
		_say("Reach the gate. Shaded squares are dark: no lamp within 2. Wellbreaker won't stand there.")
	else:
		_say("Reach the gate. Red hatching = too close to something small. He won't stand there.")
	_update_hud()


func _say(t: String) -> void:
	if bark:
		bark.text = t


func _update_hud() -> void:
	if hud == null:
		return
	var par: int = _rd(room_i).get("par", 0)
	var best := ""
	if save.cleared.has(str(room_i)):
		best = "   Best %d" % int(save.cleared[str(room_i)])
	hud.text = "  Moves %d  Par %d%s" % [board.moves, par, best]


func act(dir: Vector2i, from_ghost := false) -> void:
	if screen != "play" or board == null:
		return
	_idle_t = 0.0
	if _ghost != "" and not from_ghost:
		_ghost = ""
		_say("Ghost stopped. Your turn.")
		return
	if board.state != "play":
		return
	var snap: Dictionary = board.snapshot()
	view.before_step()
	var r: Dictionary = board.step(dir)
	if not r.ok:
		for e in r.events:
			match e.type:
				"refuse":
					var kind: String = e.why[0].kind if not e.why.is_empty() else "crumb"
					var lines: Array = ST.DARK if board.dark else ST.REFUSE.get(kind, ["Nope."])
					_say(lines[_bark_i % lines.size()])
					_bark_i += 1
					_sfx.nope.pitch_scale = 0.9 + float(_bark_i % 3) * 0.08
					_play("nope")
				"untouchable":
					_say(ST.UNTOUCHABLE[_bark_i % ST.UNTOUCHABLE.size()])
					_bark_i += 1
					_play("nope")
		view.after_step(r.events)
		return
	undo.append(snap)
	view.after_step(r.events)
	var said := false
	var sounds := {}
	for e in r.events:
		match e.type:
			"move": sounds["step"] = true
			"push": sounds["push"] = true
			"lamp":
				sounds["lamp"] = true
				_say("Lamp on. Come on, moth. Come to the nice lamp." if e.lit else "Lamp off. Oh no. Oh no, I'm the shiniest thing here.")
				said = true
			"jarred":
				sounds["jar"] = true
				_say("Jarred. Sealed. A beautiful, beautiful jar.")
				said = true
			"cover":
				_say("Out of sight, out of mind.")
				said = true
			"crawl":
				sounds["crawl"] = true
				_sfx.crawl.pitch_scale = {"ant": 1.0, "ladybug": 0.7, "moth": 1.5}.get(e.kind, 1.0)
			"panic":
				sounds["panic"] = true
				if not from_ghost:
					_run_panics += 1
					save["panics"] = int(save.get("panics", 0)) + 1
				_say(ST.PANIC[_bark_i % ST.PANIC.size()])
				_bark_i += 1
				said = true
			"frozen":
				sounds["frozen"] = true
				_say(ST.FROZEN)
				said = true
	for s in sounds:
		_play(s)
	if not said and r.events.size() > 0 and r.events[0].type == "wait":
		_say("Champions wait.")
	_update_hud()
	if board.state == "won" and from_ghost:
		_play("win")
		return
	if board.state == "won":
		_play("win")
		get_tree().create_timer(0.5 if not settings.get_value("reduce_motion") else 0.05).timeout.connect(_room_won.bind(room_i, board))


func _on_cell(c: Vector2i) -> void:
	## Mouse and touch: click Hornwall to wait, anywhere else to step one square that way.
	if board == null or board.state != "play":
		return
	var d: Vector2i = c - board.hero
	if d == Vector2i.ZERO:
		act(Vector2i.ZERO)
	elif absi(d.x) >= absi(d.y):
		act(Vector2i(signi(d.x), 0))
	else:
		act(Vector2i(0, signi(d.y)))


func do_undo() -> void:
	if screen != "play" or undo.is_empty():
		return
	_run_undos += 1
	_ghost = ""
	board.restore(undo.pop_back())
	view.set_board(board)
	_say("Undone. Nobody saw that.")
	_update_hud()


func restart() -> void:
	if screen != "play":
		return
	_ghost = ""
	board = R.from_rows(_rd(room_i).rows)
	undo.clear()
	view.set_board(board)
	_say("From the top. Deep breaths. Big ones.")
	_update_hud()


func hint() -> void:
	if screen != "play" or board.state != "play" or _hint_busy:
		return
	_hint_busy = true
	var s: Dictionary = SV.solve(board, 60000)
	_hint_busy = false
	if not s.ok:
		_say("Even the solver is scared of this one. Try Undo or Restart.")
		return
	var first: String = s.path.substr(0, 1)
	var names := {"U": "up", "D": "down", "L": "left", "R": "right", ".": "wait a turn"}
	_say("Hint: %s. (%d moves from here)" % [names[first], s.path.length()])
	act(SV.ACTS[first])


func ghost_walk() -> void:
	## The solver walks the whole room from the start. Never pays Nerve. Any key stops it.
	if screen != "play":
		return
	if _ghost != "":
		_ghost = ""
		_say("Ghost stopped. Your turn.")
		return
	board = R.from_rows(_rd(room_i).rows)
	undo.clear()
	view.set_board(board)
	var s: Dictionary = SV.solve(board)
	if not s.ok:
		return
	_ghost = s.path
	_ghost_t = 0.0
	_say("Hornwall's ghost walks it in %d moves. Watch the small things. Any key stops it." % s.path.length())
	_update_hud()


func _process(delta: float) -> void:
	if screen == "dreaming" and not _dreaming.is_empty():
		_dream_tick()
	if screen == "gacha" and is_instance_valid(_gacha_panel):
		_reword_t -= delta
		if _reword_t <= 0.0:
			_reword_t = 0.2
			_reword(_gacha_panel)
	if screen == "title" and is_instance_valid(_title_hero):
		# move the mouse near the crumb and watch the champion
		var near := get_global_mouse_position().distance_to(Vector2(1194, 588)) < 170
		_title_hero.texture = PX.hero(near, save.look.plate, save.look.cape, save.look.horns)
		var jit: float = 0.0 if not near or settings.get_value("reduce_motion") else round(sin(Time.get_ticks_msec() * 0.04)) * 6.0
		_title_hero.position = Vector2(880 + jit + (30.0 if near else 0.0), 150)
	if screen == "play" and _ghost == "" and board != null and board.state == "play":
		# flavour only: one line after a long think, never a timer that changes anything
		_idle_t += delta
		if _idle_t > 15.0 and _idle_t - delta <= 15.0:
			_say(ST.IDLE[_bark_i % ST.IDLE.size()])
			_bark_i += 1
	if _ghost == "" or screen != "play":
		return
	_ghost_t += delta
	if _ghost_t < (0.28 if not settings.get_value("reduce_motion") else 0.12):
		return
	_ghost_t = 0.0
	var ch := _ghost.substr(0, 1)
	_ghost = _ghost.substr(1)
	act(SV.ACTS[ch], true)
	if _ghost == "" and board.state == "won":
		_say("The ghost made it. It doesn't count, ghosts can't carry a Tithe. Your turn: R to start.")


func _reword(n: Node) -> void:
	if n is Label or n is Button:
		var t: String = n.text
		if REWORD.has(t):
			n.text = REWORD[t]
	for c in n.get_children():
		_reword(c)


func _room_won(idx := -1, which = null) -> void:
	if idx >= 0 and (screen != "play" or idx != room_i or which != board):
		return
	if board.state != "won":
		return
	var k := str(room_i)
	var par: int = _rd(room_i).get("par", 0)
	var gain := 0
	var why: Array = []
	if room_i == DREAM:
		gain += 1
		why.append("woke up +1")
		var dk: String = _dream.code
		var dbest: int = int(save.get("dreams", {}).get(dk, 9999))
		if not save.has("dreams"):
			save["dreams"] = {}
		save.dreams[dk] = mini(dbest, board.moves)
	elif not save.cleared.has(k):
		gain += 4
		why.append("first time through +4")
	else:
		gain += 1
		why.append("walked it again +1")
	if room_i != DREAM and board.moves <= par and not save.par.has(k):
		gain += 3
		save.par[k] = true
		why.append("at par +3")
	if room_i != DREAM:
		var best: int = int(save.cleared.get(k, 9999))
		save.cleared[k] = mini(best, board.moves)
	gacha.add_resource("nerve", gain)
	_save()
	screen = "result"
	_clear()
	_bg(Color("#2a1836"))
	var p := _panel(root, Rect2(240, 90, 800, 520), Color("#1c0d24"))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	var stamp := "BRAVE ENOUGH" if board.moves > par else "FEARLESSLY CAREFUL"
	var st := _label(v, stamp, 54, Color("#ffd86b"), true)
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label(v, "%s   ·   %d moves (par %d)" % [_room_title(room_i), board.moves, par], 24, BONE).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var calm := "Tactical retreats: %d   ·   Undos: %d" % [_run_panics, _run_undos]
	if _run_panics == 0 and _run_undos == 0:
		calm = "No retreats, no undos. Unsettlingly calm."
	_label(v, calm, 18, Color("#c9a6dc")).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var h := _hero_pic(v, 8)
	h.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_label(v, "Hornwall: \"%s\"" % ST.OUTROS.get(_rd(room_i).name, "Brave enough."), 22, PEACH).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label(v, "+%d Nerve: %s" % [gain, ", ".join(why)], 22, Color("#bfe3c8")).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var card := "Contrary Puzzled · %s · %d moves (par %d) · %s" % [_room_title(room_i), board.moves, par, stamp]
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	if room_i == DREAM:
		_button(row, "Another dream", show_dreams, true, 24)
	elif _rd(room_i).name == "The Bone Altar":
		_button(row, "The Altar", func(): _talk(ST.ENDING, show_ending), true, 24)
	elif _rd(room_i).name == "Wellbreaker's Doorstep":
		_button(row, "Home", func(): _talk(ST.HOMECOMING, show_ending), true, 24)
	elif room_i + 1 < LV.ROOMS.size():
		_button(row, "Next room", start_room.bind(room_i + 1, true), true, 24)
	else:
		_button(row, "Dawn", func(): _talk(ST.DAWN, show_ending), true, 24)
	_button(row, "Again", start_room.bind(room_i, false))
	_button(row, "Road" if room_i != DREAM else "Title", show_road if room_i != DREAM else show_title)
	_button(row, "Copy result", func(): DisplayServer.clipboard_set(card); _say(""))


## Bad Dreams: endless rooms from a seed code (scripts/roomgen.gd). Same code, same room, anywhere.
const DREAM := 999
const RG := preload("res://scripts/roomgen.gd")
var _dream := {}
var _dreaming := {}

func _rd(i: int) -> Dictionary:
	return _dream if i == DREAM else LV.ROOMS[i]


func _room_title(i: int) -> String:
	if i == DREAM:
		return "Bad Dream %s" % _dream.code
	return "%d. %s" % [i + 1, LV.ROOMS[i].name]


func show_dreams(code := "") -> void:
	screen = "dreams"
	_clear()
	_bg(Color("#2a1836"))
	_label(root, "Bad Dreams", 48, Color("#ffd86b"), true).position = Vector2(60, 30)
	var v := VBoxContainer.new()
	v.position = Vector2(60, 120)
	v.custom_minimum_size = Vector2(760, 0)
	v.add_theme_constant_override("separation", 12)
	root.add_child(v)
	_label(v, "Hornwall dreams of rooms that don't exist, full of things that do. Every dream comes from a five-letter code: the same code makes the same room on any computer, so you can send one to a friend. Each dream is solved before he has it, so it can always be done.", 20, BONE)
	_label(v, "No records to keep, no streaks, no clock. Waking up pays 1 Nerve.", 16, Color("#c9a6dc"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	var ed := LineEdit.new()
	ed.max_length = 8
	ed.placeholder_text = "CODE"
	ed.custom_minimum_size = Vector2(200, 50)
	ed.add_theme_font_size_override("font_size", settings.font_size(26))
	ed.add_theme_font_override("font", font_px)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	ed.text = code if code != "" else RG.random_code(rng)
	row.add_child(ed)
	_button(row, "Dream it", func(): _start_dream(ed.text), true, 22)
	_button(row, "New code", func(): ed.text = RG.random_code(rng), false, 22)
	ed.text_submitted.connect(func(t): _start_dream(t))
	if save.has("dreams") and not save.dreams.is_empty():
		var keys: Array = save.dreams.keys()
		keys.sort()
		var past := []
		for k2 in keys.slice(maxi(0, keys.size() - 8)):
			past.append("%s (%d)" % [k2, int(save.dreams[k2])])
		_label(v, "Dreams you woke from: " + ", ".join(past), 16, BONE)
	var bot := HBoxContainer.new()
	bot.position = Vector2(60, 640)
	root.add_child(bot)
	_button(bot, "Back", show_title)


func _start_dream(code: String) -> void:
	code = code.strip_edges().to_upper()
	if code == "":
		return
	_play("click")
	screen = "dreaming"
	_clear()
	_bg(Color("#1c0d24"))
	var l := _label(root, "Hornwall is dreaming of %s..." % code, 30, Color("#c9a6dc"), true)
	l.position = Vector2(60, 300)
	_dreaming = {"code": code, "seed": RG.code_to_seed(code), "t": 0, "best": {}, "label": l}


func _dream_tick() -> void:
	# one candidate room per frame, so the window keeps drawing on the web build
	var d := _dreaming
	var c: Dictionary = RG.candidate(d.seed, d.t)
	d.t += 1
	if not c.is_empty() and (d.best.is_empty() or c.score > d.best.score):
		d.best = c
	if is_instance_valid(d.label):
		d.label.text = "Hornwall is dreaming of %s%s" % [d.code, ".".repeat(1 + d.t % 3)]
	var enough: bool = d.t >= 40 or (not d.best.is_empty() and d.best.score >= 40 and d.t >= 12)
	if not enough:
		return
	_dreaming = {}
	if d.best.is_empty():
		show_dreams()
		_say_dream_fail(d.code)
		return
	_dream = d.best.duplicate()
	_dream["code"] = d.code
	start_room(DREAM, false)
	_say("A dream. %s. It's only a dream. The crumbs are still real." % _dream.name)


func _say_dream_fail(code: String) -> void:
	_label(root, "%s was a dreamless sleep. Try another code." % code, 20, PEACH).position = Vector2(60, 560)


func _altar_idx() -> int:
	for i in LV.ROOMS.size():
		if LV.ROOMS[i].name == "The Bone Altar":
			return i
	return LV.ROOMS.size() - 1


func show_ending() -> void:
	screen = "ending"
	_set_track("music_altar")
	_clear()
	_bg(Color("#2a1836"))
	var p := _panel(root, Rect2(200, 60, 880, 600), Color("#1c0d24"))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	var t := _label(v, "THE TITHE IS GIVEN", 54, Color("#ffd86b"), true)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var h := _hero_pic(v, 10)
	h.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var total := 0
	for k in save.cleared:
		total += int(save.cleared[k])
	var pars: int = save.par.size()
	var altar := _altar_idx()
	var road_pars := 0
	for k in save.par:
		if int(k) <= altar:
			road_pars += 1
	var home_left := -1
	for i in range(altar + 1, LV.ROOMS.size()):
		if not save.cleared.has(str(i)):
			home_left = i
			break
	var lines := [
		"Rooms walked: %d of %d" % [save.cleared.size(), LV.ROOMS.size()],
		"Steps taken (best runs): %d" % total,
		"Rooms at par: %d" % pars,
		"Small things touched: 0. Not one. Ever.",
		"Tactical retreats, all told: %d" % int(save.get("panics", 0)),
		"Mother Vorga's verdict: BRAVEST OF THE MARROW COUNTRY" if road_pars == altar + 1 else "Mother Vorga's verdict: BRAVE ENOUGH (every par on the road earns the full title)",
		"Home safe, cape found. Nobody saw anybody be scared." if home_left < 0 else ("Home safe. Wellbreaker doesn't know a thing. (Somebody left a cape on the road...)" if LV.ROOMS[home_left].get("night", false) else "The way home is still full of small things."),
	]
	for ln in lines:
		_label(v, ln, 22, BONE).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	if home_left >= 0 and LV.ROOMS[home_left].get("night", false):
		_button(row, "Wellbreaker's Night (3 rooms)", start_room.bind(home_left, true), true)
	elif home_left >= 0:
		_button(row, "The way home", start_room.bind(home_left, true), true)
	_button(row, "Title", show_title, home_left < 0)
	_button(row, "Road", show_road)
	_button(row, "Copy result", func(): DisplayServer.clipboard_set("Contrary Puzzled · Tithe given · %d rooms · %d steps · %d at par · 0 small things touched" % [save.cleared.size(), total, pars]))


# ---------------- wardrobe and gacha ----------------

func show_wardrobe() -> void:
	screen = "wardrobe"
	_clear()
	_bg(Color("#e9dcf2"))
	_label(root, "Wardrobe", 48, INK, true).position = Vector2(60, 24)
	_label(root, "Looks only. Nothing here changes a rule.", 18, Color("#5a4466")).position = Vector2(64, 96)
	var hero := _hero_pic(root, 20)
	hero.position = Vector2(860, 150)
	var col := VBoxContainer.new()
	col.position = Vector2(60, 140)
	col.size = Vector2(760, 480)
	col.add_theme_constant_override("separation", 8)
	root.add_child(col)
	var slots := {"plate": PX.PLATES, "cape": PX.CAPES, "horns": PX.HORNS}
	var pool: Dictionary = {}
	for it in BN.banners()[0].pool:
		pool[it.id] = it
	for slot in ["plate", "cape", "horns"]:
		_label(col, slot.capitalize(), 24, INK, true)
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 8)
		flow.add_theme_constant_override("v_separation", 8)
		col.add_child(flow)
		for variant in slots[slot]:
			var id: String = slot + "_" + variant
			var owned: bool = variant == "default" or gacha.owns(id)
			if not pool.has(id) and variant != "default":
				continue
			var nm: String = "Standard issue" if variant == "default" else pool[id].name
			var on: bool = save.look[slot] == variant
			var b := _button(flow, ("[worn] " if on else "") + (nm if owned else "? " + _rarity_word(pool[id].rarity)), _equip.bind(slot, variant), on, 16)
			b.disabled = not owned
			if owned and variant != "default":
				b.tooltip_text = pool[id].blurb + "  (" + gacha.seal(id) + ")"
	var bot := HBoxContainer.new()
	bot.position = Vector2(60, 650)
	bot.add_theme_constant_override("separation", 10)
	root.add_child(bot)
	_button(bot, "Back", show_title)
	_button(bot, "Brave Face stall (Nerve %d)" % _nerve(), show_gacha, true)


func _rarity_word(r: String) -> String:
	return {"common": "o Common", "rare": "<> Rare", "epic": "/\\ Epic", "legend": "* Legend"}.get(r, r)


func _equip(slot: String, variant: String) -> void:
	save.look[slot] = variant
	_save()
	show_wardrobe()


func show_gacha() -> void:
	screen = "gacha"
	_clear()
	_bg(Color("#1c0d24"))
	var themed = preload("res://addons/jj_kit/jj_gacha_theme.gd").from_folder("res://assets/ui", {
		"banner": "wardrobe_banner",
		"sign": Rect2(0.30, 0.08, 0.40, 0.14),
		"fonts": {"title": font_metal, "body": font_px, "accent": font_px},
		"colors": {"rarity": {"common": Color("#bfe3c8"), "rare": Color("#c9a6dc"), "epic": Color("#7b3fe4"), "legend": Color("#ff9a3c")}},
		"lines": {"rummage": ["Something brave. Something brave. Not that, it has a button.", "Big capes only. Nothing with crumbs in the folds."], "legend": "It's perfect. Not a single crumb. I checked twice."},
		"sounds": {"common": _sfx.click.stream, "rare": _sfx.lamp.stream, "epic": _sfx.jar.stream, "legend": _sfx.win.stream},
	})
	var panel = preload("res://addons/jj_kit/jj_gacha_panel.gd").new()
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	panel.setup(gacha, settings, {"font": font_px}, {"nerve": "Nerve", "lumens": "Lumens"}, themed)
	root.add_child(panel)
	panel.closed.connect(func(): _save(); show_wardrobe())
	_gacha_panel = panel
	_reword_t = 0.0


# ---------------- settings and credits ----------------

func show_settings() -> void:
	screen = "settings"
	_clear()
	_bg(Color("#e9dcf2"))
	_label(root, "Settings", 48, INK, true).position = Vector2(60, 24)
	var col := VBoxContainer.new()
	col.position = Vector2(60, 100)
	col.custom_minimum_size = Vector2(760, 0)
	col.add_theme_constant_override("separation", 7)
	root.add_child(col)
	var ts: float = settings.get_value("text_scale")
	_button(col, "Text size: %d%%" % int(ts * 100), func(): settings.set_value("text_scale", {1.0: 1.25, 1.25: 1.5}.get(ts, 1.0)); show_settings())
	_button(col, "Reduce motion: " + ("on" if settings.get_value("reduce_motion") else "off"), func(): settings.set_value("reduce_motion", not settings.get_value("reduce_motion")); show_settings())
	_button(col, "High contrast: " + ("on" if settings.get_value("high_contrast") else "off"), func(): settings.set_value("high_contrast", not settings.get_value("high_contrast")); show_settings())
	var mv: float = settings.get_value("master_volume")
	_button(col, "Volume: %d%%" % int(round(mv * 100)), func(): settings.set_value("master_volume", fmod(snappedf(mv + 0.2, 0.2), 1.2)); show_settings())
	var muv: float = settings.get_value("music_volume")
	_button(col, "Music: %d%%" % int(round(muv * 100)), func(): settings.set_value("music_volume", fmod(snappedf(muv + 0.2, 0.2), 1.2)); show_settings())
	_button(col, "Story scenes: " + ("skipped (rule cards stay)" if save.get("skip_story", false) else "on"), func(): save["skip_story"] = not save.get("skip_story", false); _save(); show_settings())
	_button(col, "Fear zones at start: " + ("on" if save.get("fear_default", true) else "off"), func(): save["fear_default"] = not save.get("fear_default", true); _save(); show_settings())
	_label(col, "Odds are always shown on every banner. That one isn't a setting.", 18, Color("#5a4466"))
	_label(col, "No timers anywhere. Undo is free. Hint (H) shows the next step of a real solution.", 18, Color("#5a4466"))
	_button(col, "Back", show_title)


func show_credits() -> void:
	screen = "credits"
	_clear()
	_bg(Color("#2a1836"))
	var p := _panel(root, Rect2(160, 60, 960, 600), Color("#1c0d24"))
	var v := VBoxContainer.new()
	p.add_child(v)
	_label(v, "Credits", 40, Color("#ffd86b"), true)
	for line in [
		"Contrary Puzzled, a Jam Jar by Artache. Directed by Nero. Built with Claude.",
		"Pixel art drawn in code (scripts/pix.gd). Sounds synthesised in code (tools/make_sfx.py). No AI images, no third-party art.",
		"The Skulled Ones and the Marrow Country: Artache studio lore (LORE.md).",
		"Fonts: Pixelify Sans (SIL OFL 1.1), Metal Mania (SIL OFL 1.1).",
		"Engine: Godot 4.5.1 (MIT). Gacha, Lumens stub and settings: the Jam Jars kit.",
		"Gacha cards and panels: the Jam Jars kit theme, made for Contrary Garden.",
		"No money, ever. Odds printed. Take any item directly. Open the wardrobe (title) unlocks every look.",
	]:
		_label(v, line, 20, BONE)
	_button(v, "Back", show_title)


# ---------------- field notes ----------------

## Hornwall's Field Notes: every rule card met so far, on one page, over the room or the road.
func show_notes() -> void:
	if is_instance_valid(_notes):
		_notes.queue_free()
	_play("click")
	var o := Control.new()
	o.set_anchors_preset(Control.PRESET_FULL_RECT)
	o.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(o)
	_notes = o
	var dim := ColorRect.new()
	dim.color = Color(0.07, 0.03, 0.1, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	o.add_child(dim)
	var p := _panel(o, Rect2(150, 40, 980, 640), Color("#f3e9f7"))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	_label(v, "Hornwall's Field Notes", 34, INK, true)
	_label(v, "Written in very small handwriting, which he hates.", 15, Color("#5a4466"))
	var entries := [
		["The Crumb", [PX.SMALL.crumb, PX.SMALL.button], "STILL SMALL THINGS: crumbs, buttons, pebbles, thimbles never move. Hornwall won't stand on any square next to one, diagonals included (hatched red)."],
		["Out of Sight", [PX.CRATE], ST.RULES["Out of Sight"]],
		["Ant Lane", [PX.SMALL.ant], ST.RULES["Ant Lane"]],
		["Ant Lane", [PX.HERO_SCARED], "PANIC: if a small thing ends up next to him, he backs away the way he came until he is safe. If there is nowhere to go he freezes: undo (Z) or restart (R)."],
		["Jam Jar", [PX.SMALL.ladybug, PX.JAR], ST.RULES["Jam Jar"]],
		["Moth to Flame", [PX.SMALL.moth, PX.LAMP_ON], ST.RULES["Moth to Flame"]],
		["Lights Out", [PX.LAMP_ON], ST.RULES["Lights Out"]],
	]
	var shown := 0
	for en in entries:
		var idx := -1
		for i in LV.ROOMS.size():
			if LV.ROOMS[i].name == en[0]:
				idx = i
		if idx < 0 or not _unlocked(idx):
			continue
		shown += 1
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		v.add_child(row)
		for rows in en[1]:
			var t := TextureRect.new()
			t.texture = PX.tex(rows)
			t.custom_minimum_size = Vector2(44, 44)
			t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			row.add_child(t)
		var l := _label(row, en[2], 17, INK)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.custom_minimum_size = Vector2(800 - 54 * en[1].size(), 0)
	if shown == 0:
		_label(v, "Nothing yet. Walk the road.", 18, INK)
	_button(v, "Close (N)", func(): o.queue_free(); _notes = null, true, 18)


# ---------------- input ----------------

func _unhandled_input(e: InputEvent) -> void:
	if is_instance_valid(_notes):
		if e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_ESCAPE, KEY_N, KEY_ENTER, KEY_SPACE]:
			_notes.queue_free()
			_notes = null
			get_viewport().set_input_as_handled()
		return
	if screen == "talk":
		if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or \
				(e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]):
			_play("click")
			_next_line()
			get_viewport().set_input_as_handled()
		elif e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
			_dialog.clear()
			_next_line()
		return
	if not (e is InputEventKey and e.pressed):
		return
	var k: int = e.keycode
	if screen == "play":
		var d := Vector2i(-99, 0)
		match k:
			KEY_UP, KEY_W: d = Vector2i(0, -1)
			KEY_DOWN, KEY_S: d = Vector2i(0, 1)
			KEY_LEFT, KEY_A: d = Vector2i(-1, 0)
			KEY_RIGHT, KEY_D: d = Vector2i(1, 0)
			KEY_SPACE, KEY_PERIOD: d = Vector2i.ZERO
			KEY_Z, KEY_BACKSPACE: do_undo()
			KEY_R: restart()
			KEY_H: hint()
			KEY_G: ghost_walk()
			KEY_N: show_notes()
			KEY_ESCAPE: show_dreams(_dream.code) if room_i == DREAM else show_road()
		if d.x != -99:
			if e.echo and not settings.get_value("hold_to_repeat"):
				return
			act(d)
		get_viewport().set_input_as_handled()
	elif k == KEY_ESCAPE and screen in ["road", "wardrobe", "settings", "credits", "ending", "dreams"]:
		show_title()
