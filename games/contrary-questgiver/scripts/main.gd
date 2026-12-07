extends Control
## Contrary Questgiver: Laura's Errand Desk. Every screen is drawn in code in ink and watercolour.

const I := preload("res://scripts/ink.gd")
const Dd := preload("res://scripts/doodle.gd")
const P := preload("res://scripts/puzzle.gd")
const D := preload("res://scripts/data.gd")
const IB := preload("res://scripts/ink_button.gd")
const G := preload("res://addons/jj_kit/jj_gacha.gd")
const W := preload("res://addons/jj_kit/jj_lumens_stub.gd")
const S := preload("res://addons/jj_kit/jj_settings.gd")
const SAVE_PATH := "user://questgiver_save.json"
const VERSION := "1.0.1"

class Sketch extends Control:
	var fn: Callable
	func _draw() -> void:
		if fn.is_valid():
			fn.call(self)

var settings
var gacha
var save := {}
var body_font: Font
var title_font: Font
var root: Control
var screen := ""
var sfx := {}
var music: AudioStreamPlayer
var _boil_t := 0.0

# The day at the Desk
var day := {}
var day_index := -1      # campaign day, or -1 for the free counter
var free_n := 4
var assign := {}         # request id -> adventurer id
var pencilled := {}      # request id -> true when Laura pencilled it in
var selected := ""       # adventurer id
var selected_req := ""
var revealed := {}       # adventurer id -> [fact]
var laura_text := ""
var laura_mood := "smile"
var _laura_rich: RichTextLabel
var _laura_sketch: Control
var _send_btn
var _taught := false
var _lost_panel: Node
var _book_page := 0
var _ledger_page := 0
var _ledger_picked := false
var _just := {}          # the pair matched a moment ago, for its little animation


func _ready() -> void:
	body_font = load("res://assets/fonts/PatrickHand-Regular.ttf")
	title_font = load("res://assets/fonts/GochiHand-Regular.ttf")
	settings = S.new()
	settings.path = "user://questgiver_settings.cfg"
	settings.load_settings()
	settings.changed.connect(_apply_settings)
	_load_save()
	gacha = G.new(int(save.get("seed", 4242)))
	gacha.wallet = W.open("contrary-questgiver")
	for b in D.banners():
		gacha.add_banner(b)
	gacha.from_dict(save.get("gacha", {}))
	gacha.pulls_enabled = bool(save.get("pulls_enabled", true))
	for k in ["pen", "page", "stamp", "chime", "pop"]:
		var p := "res://assets/sfx/%s.wav" % k
		if ResourceLoader.exists(p):
			var pl := AudioStreamPlayer.new()
			pl.stream = load(p)
			add_child(pl)
			sfx[k] = pl
	if ResourceLoader.exists("res://assets/music/desk_waltz.wav"):
		var st: AudioStreamWAV = load("res://assets/music/desk_waltz.wav")
		st.loop_mode = AudioStreamWAV.LOOP_FORWARD
		st.loop_begin = 0
		st.loop_end = int(st.get_length() * st.mix_rate)
		music = AudioStreamPlayer.new()
		music.stream = st
		add_child(music)
		music.play()
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	_apply_settings()
	get_window().title = "Contrary Questgiver"
	_show("title")


func _apply_settings() -> void:
	I.contrast = bool(settings.get_value("high_contrast"))
	var mv := float(settings.get_value("master_volume"))
	for k in sfx:
		sfx[k].volume_db = linear_to_db(maxf(0.001, mv))
	if music:
		music.volume_db = linear_to_db(maxf(0.001, mv * float(settings.get_value("music_volume")) * 0.7))
	get_tree().call_group("ink", "queue_redraw")


func _process(delta: float) -> void:
	if settings.get_value("reduce_motion"):
		return
	_boil_t += delta
	if _boil_t >= 0.24:
		_boil_t = 0.0
		I.boil = (I.boil + 1) % 3
		get_tree().call_group("ink", "queue_redraw")


func _play(k: String) -> void:
	if sfx.has(k):
		sfx[k].pitch_scale = randf_range(0.94, 1.06)
		sfx[k].play()


## A few soft pops at the adventurer's own pitch, like a voice behind the words.
func _voice(aid: String) -> void:
	if not sfx.has("pop"):
		return
	var base := 0.7 + float(absi(hash(aid)) % 70) / 100.0
	for k in 3:
		sfx.pop.pitch_scale = base * randf_range(0.95, 1.08)
		sfx.pop.play()
		await get_tree().create_timer(0.09).timeout


# --- Save -------------------------------------------------------------------------------------

func _load_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var t := FileAccess.get_file_as_string(SAVE_PATH)
		var v = JSON.parse_string(t)
		if v is Dictionary:
			save = v
	if not save.has("seed"):
		save["seed"] = randi() % 100000
	if not save.has("days"):
		save["days"] = {}


func _write_save() -> void:
	save["gacha"] = gacha.to_dict()
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(save))


# --- Builders ---------------------------------------------------------------------------------

func fs(base: int) -> int:
	return settings.font_size(base)


func _sketch(parent: Node, rc: Rect2, fn: Callable) -> Sketch:
	var s := Sketch.new()
	s.fn = fn
	s.position = rc.position
	s.size = rc.size
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.add_to_group("ink")
	parent.add_child(s)
	return s


func _btn(parent: Node, t: String, at: Vector2, cb: Callable, kind := "", size := 22, min_w := 0.0):
	var b = IB.new()
	b.setup(t, body_font, fs(size), kind)
	if min_w > 0:
		b.custom_minimum_size.x = min_w
	b.position = at
	b.size = b.custom_minimum_size
	b.pressed.connect(func(): _play("pop"); cb.call())
	b.add_to_group("ink")
	parent.add_child(b)
	return b


func _label(parent: Node, t: String, rc: Rect2, size := 20, title := false, col := Color(-1, 0, 0), align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = t
	l.position = rc.position
	l.size = rc.size
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = align
	l.add_theme_font_override("font", title_font if title else body_font)
	l.add_theme_font_size_override("font_size", fs(size))
	l.add_theme_color_override("font_color", I.ink() if col.r < 0 else col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	l.custom_minimum_size.x = rc.size.x
	l.size = rc.size
	return l


func _rich(parent: Node, bb: String, rc: Rect2, size := 17) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.text = bb
	r.position = rc.position
	r.size = rc.size
	r.scroll_active = true
	r.add_theme_font_override("normal_font", body_font)
	r.add_theme_font_override("italics_font", body_font)
	r.add_theme_font_size_override("normal_font_size", fs(size))
	r.add_theme_font_size_override("italics_font_size", fs(size))
	r.add_theme_color_override("default_color", I.ink())
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r


func _clear() -> void:
	for c in root.get_children():
		c.queue_free()
	_laura_rich = null


func _show(s: String) -> void:
	screen = s
	_clear()
	_play("page")
	match s:
		"title": _build_title()
		"ledger": _build_ledger()
		"desk": _build_desk()
		"evening": _build_evening()
		"lost": _build_lost()
		"settings": _build_settings()
		"credits": _build_credits()
		"farewell": _build_farewell()
		"morning": _build_morning()
		"road": _build_road()
		"book": _build_book()


func _paper_bg() -> void:
	_sketch(root, Rect2(0, 0, 1280, 720), func(ci): I.paper(ci, Rect2(0, 0, 1280, 720), 7))


# --- Title ------------------------------------------------------------------------------------

func _build_title() -> void:
	_paper_bg()
	var art_rc := Rect2(600, 50, 640, 400)
	var tex_path := "res://assets/ui/title_laura_sketch.png"
	if ResourceLoader.exists(tex_path):
		var tr := TextureRect.new()
		tr.texture = load(tex_path)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.position = art_rc.position
		tr.size = art_rc.size
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(tr)
	_sketch(root, Rect2(0, 0, 1280, 720), func(ci):
		I.rect(ci, art_rc, I.ink(), 2.0, 5, 6.0)
		I.tape(ci, art_rc.position + Vector2(40, 0), 90, -0.35, 1)
		I.tape(ci, art_rc.position + Vector2(art_rc.size.x - 40, art_rc.size.y), 90, -0.35, 2)
		# the word underline
		I.line(ci, Vector2(64, 176), Vector2(560, 168), I.CRIMSON, 3.0, 3, 2.0)
		Dd.laura(ci, Vector2(1150, 560), 0.85, 77, "grin"))
	_label(root, "Contrary", Rect2(60, 30, 520, 70), 52, true, I.INK_SOFT)
	_label(root, "Questgiver", Rect2(60, 74, 560, 110), 86, true)
	_label(root, "Laura's Errand Desk, Dimwick. Give every request the right adventurer.", Rect2(64, 186, 520, 60), 22)
	var y := 256.0
	var rows := [["Open the ledger", func(): _show("ledger"), "primary"],
		["Free counter", func(): _start_free(), ""],
		["Unclaimed Drawer", func(): _show("lost"), ""],
		["Watch Laura work", func(): _watch(), "quiet"],
		["Laura's Who's Who", func(): _show("book"), ""],
		["Settings", func(): _show("settings"), ""],
		["Credits", func(): _show("credits"), ""],
		["Close the Desk", func(): get_tree().quit(), "quiet"]]
	for r in rows:
		_btn(root, r[0], Vector2(70, y), r[1], r[2], 24, 280)
		y += 49
	# The shelf: everything from the Lost & Found box you own sits here (looks only).
	_shelf(Rect2(600, 470, 470, 120))
	_label(root, "No timers, no streaks, no money. Odds always on the label.", Rect2(600, 670, 640, 30), 16, false, I.INK_SOFT)
	_label(root, "v" + VERSION + " · a Jam Jar by Artache", Rect2(1060, 690, 210, 24), 14, false, I.INK_SOFT, HORIZONTAL_ALIGNMENT_RIGHT)


func _shelf(rc: Rect2) -> void:
	var owned: Array = []
	for it in D.banners()[0].pool:
		if gacha.owns(it.id):
			owned.append(it.id)
	var total: int = D.banners()[0].pool.size()
	_sketch(root, rc, func(ci):
		var plank := Rect2(0, rc.size.y - 26, rc.size.x, 16)
		I.wash_rect(ci, plank, Color("#b88a5e"), 61, 1.6)
		I.rect(ci, plank, I.ink(), 1.8, 62, 3)
		var x := 34.0
		for id in owned:
			Dd.trinket(ci, id, Vector2(x, rc.size.y - 48), 1.3, hash(id) % 100)
			x += 42.0
		if owned.is_empty():
			var c := I.INK_SOFT
			c.a = 0.7
			ci.draw_string(body_font, Vector2(12, rc.size.y - 40), "An empty shelf. The Unclaimed Drawer fills it.", HORIZONTAL_ALIGNMENT_LEFT, -1, fs(17), c))
	_label(root, "Laura's shelf: %d of %d keepsakes" % [owned.size(), total], Rect2(rc.position.x, rc.position.y + rc.size.y - 4, 400, 26), 16, false, I.INK_SOFT)


# --- Ledger (day select) ----------------------------------------------------------------------

func _build_ledger() -> void:
	_paper_bg()
	var page := Rect2(40, 20, 1200, 680)
	_sketch(root, Rect2(0, 0, 1280, 720), func(ci):
		I.wash_rect(ci, page, Color("#fbf7ee"), 81, 2.5)
		I.ruled(ci, Rect2(page.position + Vector2(0, 70), page.size - Vector2(0, 70)), 42, 70)
		I.rect(ci, page, I.ink(), 2.0, 82, 5)
		# stickers from Laura's tin decorate the margin (looks only)
		var k := 0
		for it in D.banners()[1].pool:
			if gacha.owns(it.id):
				Dd.trinket(ci, it.id, Vector2(76 if k % 2 == 0 else 1210, 130 + (k / 2) * 120 + (k % 2) * 50), 1.2, 700 + k)
				k += 1)
	_label(root, "Laura's Ledger", Rect2(120, 22, 600, 70), 52, true)
	_label(root, "Thank-you notes: %d" % gacha.balance("thanks"), Rect2(470, 40, 280, 30), 20, false, I.INK_SOFT)
	_btn(root, "Back", Vector2(1120, 34), func(): _show("title"), "quiet", 20)
	var best: Dictionary = save.days
	var next := 0
	while next < D.DAYS.size() and best.has(str(next)):
		next += 1
	var pages := ceili(D.DAYS.size() / 14.0)
	if next >= 14 and not _ledger_picked:
		_ledger_page = 1
	_ledger_page = clampi(_ledger_page, 0, pages - 1)
	if pages > 1:
		var tx := 760.0
		for pg in pages:
			var pp: int = pg
			var tb = _btn(root, ["First ledger", "Second ledger"][pg] if pg < 2 else "Ledger %d" % (pg + 1), Vector2(tx, 34), func(): _ledger_page = pp; _ledger_picked = true; _show("ledger"), "primary" if pg == _ledger_page else "chip", 18)
			tx += tb.size.x + 10
	for i in range(_ledger_page * 14, mini(_ledger_page * 14 + 14, D.DAYS.size())):
		var y := 96.0 + (i - _ledger_page * 14) * 38.0
		var n: int = D.DAYS[i][0]
		var kind := "primary" if i == next else "quiet"
		var idx := i
		_btn(root, "Day %d · %d requests" % [i + 1, n], Vector2(118, y - 2), func(): _start_day(idx), kind, 18, 210)
		var note: String = D.DAY_NOTES[i]
		_label(root, note, Rect2(346, y + 4, 700, 36), 16, false, I.INK_SOFT).clip_text = true
		if best.has(str(i)):
			var r: int = int(best[str(i)])
			var stamp := "★ kindly" if r >= n else "%d/%d" % [r, n]
			_label(root, stamp, Rect2(1060, y + 2, 140, 34), 20, true, I.CRIMSON if r >= n else I.INK_SOFT)
	_label(root, "Every day is open. The yellow one is next in Laura's order.", Rect2(118, 656, 560, 28), 15, false, I.INK_SOFT)
	var fl := _label(root, "Free counter, a fresh page of", Rect2(540, 652, 280, 30), 16, false, I.INK_SOFT, HORIZONTAL_ALIGNMENT_RIGHT)
	var fx := fl.position.x + fl.size.x + 10
	for k in [3, 4, 5]:
		var nn: int = k
		var fb = _btn(root, "%d requests" % nn, Vector2(fx, 648), func(): free_n = nn; _start_free(), "chip", 16)
		fx += fb.size.x + 8


# --- The Desk ---------------------------------------------------------------------------------

func _start_day(i: int) -> void:
	day_index = i
	day = P.campaign_day(i)
	_reset_day()
	laura_text = D.DAY_NOTES[i]
	if i == 0 and not _taught:
		laura_text += "\n[b]How it works:[/b] pick someone from the bench, then click the request they should take (or drag them onto it)."
	_show("morning")


func _start_free() -> void:
	day_index = -1
	var sd := int(save.get("free_seed", 1))
	save["free_seed"] = sd + 1
	_write_save()
	day = P.free_day(free_n, 50000 + sd * 31)
	_reset_day()
	laura_text = "Free counter. A fresh page, %d requests. Logged, of course." % free_n
	laura_text += "\n" + D.LAURA_IDLE[randi() % D.LAURA_IDLE.size()]
	_show("desk")


func _reset_day() -> void:
	assign = {}
	pencilled = {}
	selected = ""
	selected_req = ""
	revealed = {}
	laura_mood = "smile"


func _is_hidden(a: String, fact: String) -> bool:
	return (day.hidden.get(a, []) as Array).has(fact) and not (revealed.get(a, []) as Array).has(fact)


func _build_desk() -> void:
	_paper_bg()
	var n: int = day.reqs.size()
	var label := ("Day %d" % (day_index + 1)) if day_index >= 0 else "Free counter"
	_label(root, label + " · %d requests, %d adventurers" % [n, n], Rect2(24, 8, 600, 44), 30, true)
	_btn(root, "Ask Laura", Vector2(780, 10), _hint, "chip", 19)
	_btn(root, "Start over", Vector2(920, 10), func(): _reset_day(); laura_text = "Fresh page. Same people."; _show("desk"), "quiet", 19)
	_btn(root, "Ledger", Vector2(1060, 10), func(): _show("ledger"), "quiet", 19)
	_btn(root, "?", Vector2(1172, 10), _help, "quiet", 19)
	# The board
	var rows := (n + 1) / 2
	var ch := minf(214.0, (500.0 - (rows - 1) * 8.0) / rows)
	var board := Rect2(14, 60, 626, 538)
	_sketch(root, board, func(ci):
		var r := Rect2(Vector2.ZERO, board.size)
		I.wash_rect(ci, r, Color("#c9a27a"), 101, 1.5)
		I.hatch(ci, r.grow(-8), Color(0.45, 0.3, 0.2, 0.12), 9.0, 102)
		I.rect(ci, r, I.ink(), 2.4, 103, 5))
	_label(root, "The board", Rect2(30, 62, 200, 30), 20, true, I.INK_SOFT)
	if day_index == 2 and n == 3:  # "Mustard the cat came in and sat on the requests."
		var cat := _sketch(root, Rect2(500, 380, 130, 140), func(ci): Dd.cat(ci, Vector2(60, 74), 1.3, 777))
		cat.mouse_filter = Control.MOUSE_FILTER_PASS
		cat.tooltip_text = "Mustard. Logged, of course."
	elif day_index >= 7 and n == 5:  # a doodle from Laura's morning note in the free corner
		var di := day_index
		var prop := _sketch(root, Rect2(484, 440, 148, 150), func(ci): Dd.board_prop(ci, di, Vector2(74, 75), 1200 + di * 13, body_font))
		prop.mouse_filter = Control.MOUSE_FILTER_PASS
		prop.tooltip_text = D.DAY_NOTES[di]
	for i in n:
		var col := i % 2
		var row := i / 2
		var rc := Rect2(26 + col * 306, 92 + row * (ch + 8), 296, ch)
		if n % 2 == 1 and i == n - 1:
			rc.position.x = 26 + 153
		_note(day.reqs[i], rc, i)
	# The bench
	var bench := Rect2(650, 60, 616, 538)
	_sketch(root, bench, func(ci):
		var r := Rect2(Vector2.ZERO, bench.size)
		I.wash_rect(ci, r, Color("#e6d6b8"), 111, 1.3)
		I.rect(ci, r, I.ink(), 2.4, 112, 5))
	_label(root, "The bench", Rect2(666, 62, 200, 30), 20, true, I.INK_SOFT)
	for i in n:
		var col := i % 2
		var row := i / 2
		var rc := Rect2(660 + col * 304, 92 + row * (ch + 8), 296, ch)
		if n % 2 == 1 and i == n - 1:
			rc.position.x = 660 + 152
		_card(day.advs[i], rc, i)
	# Laura's strip
	var strip := Rect2(0, 602, 1280, 118)
	_laura_sketch = _sketch(root, strip, func(ci):
		var r := Rect2(Vector2(14, 4), Vector2(1252, 110))
		I.wash_rect(ci, r, Color("#f3e7cf"), 121, 1.5)
		I.rect(ci, r, I.ink(), 2.0, 122, 4)
		Dd.laura(ci, Vector2(76, 50), 0.68, 123, laura_mood)
		# speech bubble tail
		I.line(ci, Vector2(136, 44), Vector2(162, 34), I.ink(), 1.6, 124)
		I.line(ci, Vector2(136, 44), Vector2(162, 56), I.ink(), 1.6, 125))
	_laura_rich = _rich(root, laura_text, Rect2(172, 610, 840, 104), 19)
	var all_set := assign.size() == n
	_send_btn = _btn(root, "Send them off", Vector2(1030, 616), _send_off, "primary", 26, 220)
	_send_btn.disabled = not all_set
	_just = {}
	_log_book(false)
	_label(root, "%d of %d matched" % [assign.size(), n], Rect2(1030, 678, 220, 24), 16, false, I.INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER)


func _note(rid: String, rc: Rect2, i: int) -> void:
	var r := P.req(rid)
	var hold := Control.new()
	hold.position = rc.position
	hold.size = rc.size
	hold.rotation = deg_to_rad([-1.2, 0.9, 0.6, -0.8, 1.1][i % 5])
	hold.pivot_offset = rc.size / 2
	hold.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	root.add_child(hold)
	var a: String = assign.get(rid, "")
	var sel := selected_req == rid
	_sketch(hold, Rect2(Vector2.ZERO, rc.size), func(ci):
		var p := Rect2(Vector2(2, 2), rc.size - Vector2(4, 4))
		I.wash_rect(ci, p, Color("#fffaf0"), 200 + i, 3.0)
		if a != "":
			I.wash_rect(ci, p, I.SAGE, 210 + i, 0.6)
		I.rect(ci, p, I.ink(), 1.6, 220 + i, 3)
		if sel:
			I.rect(ci, p.grow(4), I.CRIMSON, 3.0, 230 + i, 6)
		I.pin(ci, Vector2(rc.size.x / 2, 1), [I.ROSE, I.SKY, I.BUTTER, I.PLUM, I.SAGE][i % 5], 240 + i)
		# needs and place
		var x := 18.0
		for k in r.needs:
			Dd.icon(ci, k, Vector2(x, rc.size.y - 18), 0.9, 250 + i)
			x += 26
		if r.get("avoid", "") != "":
			var at := Vector2(x, rc.size.y - 18)
			Dd.icon(ci, r.avoid, at, 0.9, 255 + i)
			I.line(ci, at + Vector2(-11, 11), at + Vector2(11, -11), I.CRIMSON, 2.4, 256 + i)
			x += 26
		var plc: String = r.place if r.place != "" else "none"
		Dd.icon(ci, plc, Vector2(x + 8, rc.size.y - 18), 0.9, 260 + i)
		# who goes slot
		var slot := Rect2(rc.size.x - 130, rc.size.y - 36, 122, 30)
		if a == "":
			var c := I.INK_SOFT
			c.a = 0.6
			for k in 8:
				var x0 := slot.position.x + k * 16
				ci.draw_line(Vector2(x0, slot.end.y), Vector2(x0 + 9, slot.end.y), c, 1.4)
		else:
			Dd.face(ci, slot.position + Vector2(14, 10), 0.36, P.adv(a).look, hash(a) % 500)
			if pencilled.has(rid):
				var c2 := I.INK_SOFT
				c2.a = 0.8
				I.line(ci, slot.position + Vector2(30, 30), slot.end + Vector2(0, 0), c2, 1.2, 270 + i))
	var tl := _label(hold, r.title, Rect2(12, 15, rc.size.x - 24, 44), 18, true)
	var two := title_font.get_string_size(r.title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs(18)).x > rc.size.x - 40
	var th := fs(18) * 1.3 * (2 if two else 1)
	tl.size.y = th
	_rich(hold, P.request_text(r) + "  [i]— %s[/i]" % r.giver, Rect2(12, 16 + th, rc.size.x - 20, rc.size.y - th - 50), 15)
	if a == "":
		_label(hold, "Who goes?", Rect2(rc.size.x - 128, rc.size.y - 34, 120, 24), 16, false, I.INK_SOFT, HORIZONTAL_ALIGNMENT_RIGHT)
	else:
		_label(hold, P.adv(a).name + ("?" if pencilled.has(rid) else ""), Rect2(rc.size.x - 100, rc.size.y - 34, 96, 24), 16, true).clip_text = true
	if a != "":
		var ck := _sketch(hold, Rect2(rc.size.x - 40, 4, 36, 36), Callable())
		ck.set_meta("t", 1.0)
		ck.fn = func(ci):
			var t: float = ck.get_meta("t")
			var pts := [Vector2(4, 18), Vector2(13, 28), Vector2(32, 4)]
			var out := PackedVector2Array([pts[0]])
			var seg := t * 2.0
			out.append(pts[0].lerp(pts[1], clampf(seg, 0, 1)))
			if seg > 1.0:
				out.append(pts[1].lerp(pts[2], clampf(seg - 1.0, 0, 1)))
			ci.draw_polyline(I.wobble(out, 990 + i, 0.6), Color("#4f7a48") if not pencilled.has(rid) else I.INK_SOFT, 3.2, true)
		if _just.get("r", "") == rid and not settings.get_value("reduce_motion"):
			ck.set_meta("t", 0.0)
			var tw := ck.create_tween()
			tw.tween_method(func(v): if is_instance_valid(ck): ck.set_meta("t", v); ck.queue_redraw(), 0.0, 1.0, 0.32)
			hold.scale = Vector2(1.05, 1.05)
			tw.parallel().tween_property(hold, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	hold.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: _click_req(rid))
	_hover(hold, I.SKY)
	hold.set_drag_forwarding(func(_p): return _drag_start({"req": rid}, ""),
		func(_p, d): return d is Dictionary and d.has("adv"),
		func(_p, d): _assign(rid, d.adv))
	hold.tooltip_text = "Needs: %s.%s Place: %s." % [", ".join(r.needs.map(func(k): return D.TALENTS[k][1])), (" Not: %s." % D.TALENTS[r.avoid][1]) if r.get("avoid", "") != "" else "", D.PLACES[r.place][1] if r.place != "" else "calm"]


func _card(aid: String, rc: Rect2, i: int) -> void:
	var a := P.adv(aid)
	var hold := Control.new()
	hold.position = rc.position
	hold.size = rc.size
	hold.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	root.add_child(hold)
	var busy := ""
	for r in assign:
		if assign[r] == aid:
			busy = r
	var sel := selected == aid
	var hidden_fear := _is_hidden(aid, "fear")
	_sketch(hold, Rect2(Vector2.ZERO, rc.size), func(ci):
		var p := Rect2(Vector2(2, 2), rc.size - Vector2(4, 4))
		I.wash_rect(ci, p, Color("#fffdf6"), 300 + i, 3.0)
		if busy != "":
			I.wash_rect(ci, p, I.SAGE, 310 + i, 0.5)
		I.rect(ci, p, I.ink(), 1.6, 320 + i, 3)
		if sel:
			I.rect(ci, p.grow(4), I.CRIMSON, 3.0, 330 + i, 6)
		Dd.face(ci, Vector2(56, 58), 0.8, a.look, hash(aid) % 500, "worried" if sel and busy == "" and false else "smile")
		# talents
		var x := 122.0
		for k in a.talents:
			var hid := _is_hidden(aid, k)
			Dd.icon(ci, k, Vector2(x, 82), 0.9, 340 + i, hid)
			x += 58
		Dd.icon(ci, a.fear, Vector2(122, rc.size.y - 22), 0.85, 350 + i, hidden_fear))
	_label(hold, a.name, Rect2(108, 6, rc.size.x - 112, 28), 21, true).clip_text = true
	if busy != "":
		_label(hold, "off to: " + P.req(busy).title, Rect2(108, 32, rc.size.x - 112, 24), 14, false, Color("#4f7a48")).clip_text = true
	else:
		_label(hold, a.role, Rect2(108, 32, rc.size.x - 112, 24), 14, false, I.INK_SOFT).clip_text = true
	var x := 108.0
	for k in a.talents:
		_label(hold, "?" if _is_hidden(aid, k) else D.TALENTS[k][1], Rect2(x, 94, 58, 20), 13, false, I.INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		x += 58
	if rc.size.y >= 190:
		var hl := _label(hold, "\"" + a.hello + "\"", Rect2(108, 120, rc.size.x - 118, rc.size.y - 158), 15, false, I.INK_SOFT)
		hl.clip_text = true
		hl.max_lines_visible = maxi(1, int((rc.size.y - 158) / (fs(15) * 1.35)))
		hl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_label(hold, "Scared of: " + ("?" if hidden_fear else D.PLACES[a.fear][1].to_lower()), Rect2(140, rc.size.y - 34, 150, 22), 15, false, I.CRIMSON if not hidden_fear else I.INK_SOFT)
	var left := 0
	for f in day.hidden.get(aid, []):
		if _is_hidden(aid, f):
			left += 1
	if left > 0:
		var b = _btn(hold, "Chat", Vector2(22, rc.size.y - 42), func(): _chat(aid), "chip", 16)
		b.tooltip_text = "Ask about the '?' on the card. Free, and kind."
	if _just.get("a", "") == aid and not settings.get_value("reduce_motion"):
		var y0 := hold.position.y
		hold.position.y -= 12
		var tw := hold.create_tween()
		tw.tween_property(hold, "position:y", y0, 0.35).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	hold.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT: _click_adv(aid))
	_hover(hold, I.BUTTER)
	hold.set_drag_forwarding(func(_p): return _drag_start({"adv": aid}, aid),
		func(_p, d): return d is Dictionary and d.has("req"),
		func(_p, d): _assign(d.req, aid))
	hold.tooltip_text = a.hello


## A soft wash under the pointer, so cards feel picked up.
func _hover(hold: Control, col: Color) -> void:
	var hl := _sketch(hold, Rect2(Vector2.ZERO, hold.size), func(ci):
		I.rect(ci, Rect2(Vector2(-2, -2), hold.size + Vector2(4, 4)), col.darkened(0.25), 3.0, 77, 5))
	hl.visible = false
	# bound to hl itself, so the connection dies with it (no lambda left holding a freed node)
	hold.mouse_entered.connect(hl.show)
	hold.mouse_exited.connect(hl.hide)


## Drag a card onto a request (or a request onto a card). The preview is a little doodle.
func _drag_start(data: Dictionary, aid: String):
	var pv := Sketch.new()
	pv.size = Vector2(120, 60)
	if aid != "":
		var look: Dictionary = P.adv(aid).look
		pv.fn = func(ci): Dd.face(ci, Vector2(30, 24), 0.45, look, 5, "grin")
	else:
		var title: String = P.req(data.req).title
		pv.fn = func(ci):
			I.wash_rect(ci, Rect2(0, 0, 160, 36), Color("#fffaf0"), 6, 3.0)
			I.rect(ci, Rect2(0, 0, 160, 36), I.ink(), 1.6, 7, 3)
			ci.draw_string(body_font, Vector2(8, 24), title, HORIZONTAL_ALIGNMENT_LEFT, 150, 15, I.ink())
	pv.modulate.a = 0.85
	root.set_drag_preview(pv)
	_play("pen")
	return data


func _say(t: String, mood := "smile") -> void:
	laura_text = t
	laura_mood = mood
	if _laura_rich:
		_laura_rich.text = t
	if _laura_sketch:
		_laura_sketch.queue_redraw()


func _click_adv(aid: String) -> void:
	_watching = false
	_play("pen")
	if selected_req != "":
		_assign(selected_req, aid)
		return
	selected = "" if selected == aid else aid
	if selected != "":
		_say("[b]%s[/b]: \"%s\"\nNow click the request %s should take." % [P.adv(aid).name, P.adv(aid).hello, P.adv(aid).name])
	_show_keep()


func _click_req(rid: String) -> void:
	_watching = false
	_play("pen")
	if selected != "":
		_assign(rid, selected)
		return
	if assign.has(rid):
		assign.erase(rid)
		pencilled.erase(rid)
		_say("Rubbed out. Pencil is forgiving.", "think")
		_show_keep()
		return
	selected_req = "" if selected_req == rid else rid
	if selected_req != "":
		_say("\"%s\". Who should go? Click someone on the bench." % P.req(rid).title, "think")
	_show_keep()


func _assign(rid: String, aid: String) -> void:
	for r in assign.keys():
		if assign[r] == aid:
			assign.erase(r)
			pencilled.erase(r)
	assign[rid] = aid
	pencilled.erase(rid)
	_just = {"r": rid, "a": aid}
	selected = ""
	selected_req = ""
	var a := P.adv(aid)
	var r := P.req(rid)
	var msg := "%s for \"%s\". Logged in pencil." % [a.name, r.title]
	if r.place != "" and r.place == a.fear and not _is_hidden(aid, "fear"):
		msg = "Hm. %s is scared of %s, and this one is %s. Are we sure?" % [a.name, D.PLACES[a.fear][1].to_lower(), D.PLACES[r.place][0]]
		_say(msg, "think")
	elif r.get("avoid", "") != "" and a.talents.has(r.avoid) and not _is_hidden(aid, r.avoid):
		_say("%s for \"%s\"? They crossed out \"%s\", and %s is exactly that." % [a.name, r.title, D.TALENTS[r.avoid][0], a.name], "think")
	else:
		var missing := []
		for k in r.needs:
			if not a.talents.has(k) and not _is_hidden(aid, k):
				missing.append(D.TALENTS[k][0])
		if missing.size() > 0:
			_say("%s for \"%s\"? It asks for someone %s. I don't see that on the card." % [a.name, r.title, " and ".join(missing)], "think")
		else:
			_say(msg + ("\nEvery underlined talent must be on their card, and nobody goes where they're scared." if not _taught else ""), "smile")
			_taught = true
	if assign.size() == day.reqs.size():
		_say(laura_text + "\nEveryone has a request. Send them off when you're happy.", laura_mood)
	_show_keep()


func _chat(aid: String) -> void:
	var a := P.adv(aid)
	for f in day.hidden.get(aid, []):
		if _is_hidden(aid, f):
			if not revealed.has(aid):
				revealed[aid] = []
			revealed[aid].append(f)
			_learn(aid, f)
			_write_save()
			var key: String = a.fear if f == "fear" else f
			var q := "Anything I should log, %s?" % a.name.split(" ")[0]
			if f == "fear":
				q = "Is there anywhere you'd rather not go?"
			_voice(aid)
			_say("[b]Laura[/b]: \"%s\"\n[b]%s[/b]: \"%s\"" % [q, a.name, a.chat[key]], "smile")
			break
	_show_keep()


func _hint() -> void:
	for rid in day.reqs:
		var right: String = day.solution[rid]
		if assign.get(rid, "") != right:
			for r in assign.keys():
				if assign[r] == right:
					assign.erase(r)
			assign[rid] = right
			pencilled[rid] = true
			_say("Pencilled in: %s for \"%s\". Pencil, so you can still change it." % [P.adv(right).name, P.req(rid).title], "grin")
			_show_keep()
			return
	_say("Every match on the board is already right. I checked twice. Logged.", "grin")


func _help() -> void:
	_say("Click someone on the bench, then the request they should take (or the other way round). A match is right when every [u]underlined talent[/u] is on their card, no [s]crossed-out[/s] one is, and the place isn't one they're scared of. [b]Chat[/b] reveals a '?'. [b]Ask Laura[/b] pencils one in. There's exactly one way to match everyone right.", "think")


## Rebuilds the desk but keeps Laura's words (no page sound).
func _show_keep() -> void:
	var t := laura_text
	var m := laura_mood
	_clear()
	laura_text = t
	laura_mood = m
	_build_desk()


## Laura plays a free counter day by herself: chats every '?', then matches everyone right.
## Uses the same moves as the player. Any click on the bench or board takes over.
var _watching := false


func _watch() -> void:
	free_n = 4
	_start_free()
	laura_text = "Watch me. I'll chat first, then match. Click anything to take over."
	_watching = true
	_show_keep()
	await get_tree().create_timer(1.6).timeout
	for aid in day.advs:
		for f in day.hidden.get(aid, []):
			if not _watching or screen != "desk":
				return
			_chat(aid)
			await get_tree().create_timer(1.8).timeout
	for rid in day.reqs:
		if not _watching or screen != "desk":
			return
		_assign(rid, day.solution[rid])
		await get_tree().create_timer(1.2).timeout
	if _watching and screen == "desk":
		_watching = false
		_send_off()


# --- Evening ----------------------------------------------------------------------------------

func _send_off() -> void:
	if settings.get_value("reduce_motion"):
		_show("evening")
	else:
		_show("road")


# --- The road (a short drawn interlude: everyone heads off to their errand) -------------------

func _build_road() -> void:
	_paper_bg()
	var reqs: Array = day.reqs.duplicate()
	var sent: Dictionary = assign.duplicate()
	var n: int = reqs.size()
	var sk := _sketch(root, Rect2(0, 0, 1280, 720), Callable())
	sk.set_meta("t", 0.0)
	sk.mouse_filter = Control.MOUSE_FILTER_STOP
	sk.fn = func(ci):
		var t: float = sk.get_meta("t")
		Dd.laura(ci, Vector2(130, 380), 1.0, 901, "grin")
		# Laura's desk
		I.wash_rect(ci, Rect2(40, 450, 200, 26), Color("#b88a5e"), 902, 1.6)
		I.rect(ci, Rect2(40, 450, 200, 26), I.ink(), 1.8, 903, 3)
		# a few Dimwick trees and roofs along the way
		var trees := [Vector2(560, 128), Vector2(780, 122), Vector2(330, 640), Vector2(520, 652), Vector2(880, 646), Vector2(1220, 640)]
		for j in trees.size():
			var tp: Vector2 = trees[j]
			I.line(ci, tp, tp + Vector2(0, 26), Color("#7a5a3e"), 3.0, 950 + j)
			I.wash_circle(ci, tp + Vector2(0, -6), 18, I.SAGE, 960 + j, 15, 1.6)
			I.circle(ci, tp + Vector2(0, -6), 18, I.ink(), 1.4, 970 + j, 15)
		for j in 2:
			var hp := Vector2(650 + j * 380, 632 - j * 4)
			var body := Rect2(hp, Vector2(46, 32))
			I.wash_rect(ci, body, I.BUTTER if j == 0 else I.ROSE, 980 + j, 1.4)
			I.rect(ci, body, I.ink(), 1.4, 982 + j, 2)
			I.line(ci, hp + Vector2(-6, 2), hp + Vector2(23, -20), I.ink(), 1.6, 984 + j)
			I.line(ci, hp + Vector2(23, -20), hp + Vector2(52, 2), I.ink(), 1.6, 986 + j)
		var lane_h := 440.0 / n
		for i in n:
			var rid: String = reqs[i]
			var aid: String = sent.get(rid, "")
			var y := 150.0 + lane_h * (i + 0.5)
			# the path, dashed
			var c := I.INK_SOFT
			c.a = 0.6
			for k in 22:
				var x0 := 270.0 + k * 38.0
				ci.draw_line(Vector2(x0, y + 24), Vector2(x0 + 20, y + 24 + sin(k * 1.7 + i) * 2.0), c, 1.6)
			# the signpost
			var sp := Vector2(1150, y)
			I.line(ci, sp + Vector2(0, -6), sp + Vector2(0, 30), I.ink(), 2.4, 910 + i)
			var board := Rect2(sp + Vector2(-26, -30), Vector2(52, 30))
			I.wash_rect(ci, board, Color("#e6d6b8"), 920 + i, 1.5)
			I.rect(ci, board, I.ink(), 1.6, 930 + i, 2)
			var r := P.req(rid)
			Dd.icon(ci, r.needs[0], board.get_center(), 0.8, 940 + i)
			ci.draw_string(body_font, Vector2(sp.x - 300, y - 36), r.title, HORIZONTAL_ALIGNMENT_RIGHT, 270, fs(15), I.INK_SOFT)
			# the walker
			if aid != "":
				var k := clampf((t - i * 0.12) / 0.75, 0.0, 1.0)
				k = k * k * (3.0 - 2.0 * k)
				var x := lerpf(290.0, 1075.0, k)
				var bob := absf(sin(t * 18.0 + i)) * -4.0 if k < 1.0 else 0.0
				Dd.face(ci, Vector2(x, y - 2 + bob), 0.42, P.adv(aid).look, hash(aid) % 500, "grin")
	_label(root, "Off they go.", Rect2(60, 30, 800, 70), 46, true)
	_label(root, "Laura waves until the last one turns the corner. Click to skip.", Rect2(64, 92, 900, 30), 18, false, I.INK_SOFT)
	var tw := sk.create_tween()
	tw.tween_method(func(v): if is_instance_valid(sk): sk.set_meta("t", v); sk.queue_redraw(), 0.0, 1.6, 2.6)
	tw.tween_interval(0.5)
	tw.tween_callback(func(): if screen == "road": _show("evening"))
	sk.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed and screen == "road": _show("evening"))


func _build_evening() -> void:
	_paper_bg()
	var n: int = day.reqs.size()
	var rights := 0
	for rid in day.reqs:
		if P.fits(P.adv(assign[rid]), P.req(rid)):
			rights += 1
	var notes := P.notes_for(rights, n)
	if not day.has("_paid"):
		day["_paid"] = true
		gacha.add_resource("thanks", notes)
		if day_index >= 0:
			var k := str(day_index)
			save.days[k] = maxi(int(save.days.get(k, -1)), rights)
		save["matches_right"] = int(save.get("matches_right", 0)) + rights
		_log_book(true)
		if not save.has("errands"):
			save["errands"] = {}
		for rid in day.reqs:
			var who: String = assign[rid]
			if P.fits(P.adv(who), P.req(rid)):
				save.errands[who] = int(save.errands.get(who, 0)) + 1
		if day_index == D.DAYS.size() - 1 and not gacha.owned.has("st_gold"):
			gacha.grant_earned("st_gold")  # a surprise thank-you; earned items keep their seal
		_write_save()
		_play("stamp")
	var label := ("Day %d" % (day_index + 1)) if day_index >= 0 else "Free counter"
	_label(root, "Evening at the Desk · " + label, Rect2(30, 8, 800, 50), 36, true)
	_label(root, "The letters come back.", Rect2(34 + title_font.get_string_size("Evening at the Desk · " + label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs(36)).x + 24, 8 + fs(36) * 0.55, 400, 28), 18, false, I.INK_SOFT)
	for i in n:
		var rid: String = day.reqs[i]
		var aid: String = assign[rid]
		var col := i % 3
		var row := i / 3
		var rc := Rect2(30 + col * 410, (150 if n == 3 else 90) + row * 250, 396, 236)
		if n == 4:
			rc = Rect2(30 + (i % 2) * 610, 90 + (i / 2) * 250, 596, 236)
		var pc := _postcard(aid, rid, rc, i)
		if not settings.get_value("reduce_motion"):
			pc.modulate.a = 0.0
			pc.position.y += 14
			var tw := pc.create_tween()
			tw.tween_interval(0.15 + i * 0.35)
			tw.tween_callback(func(): _play("page"))
			tw.tween_property(pc, "modulate:a", 1.0, 0.3)
			tw.parallel().tween_property(pc, "position:y", rc.position.y, 0.3).set_ease(Tween.EASE_OUT)
	var verdict := P.verdict(rights, n)
	var stamp := _sketch(root, Rect2(70, 600, 420, 100), func(ci):
		var r := Rect2(Vector2(6, 8), Vector2(400, 84))
		I.rect(ci, r, I.CRIMSON, 3.2, 401, 4)
		I.rect(ci, r.grow(-6), I.CRIMSON, 1.6, 402, 3))
	stamp.pivot_offset = Vector2(210, 50)
	stamp.rotation = deg_to_rad(-4)
	var vl := _label(stamp, verdict, Rect2(10, 16, 400, 76), int((34 if verdict.length() < 16 else 24) / float(settings.get_value("text_scale"))), true, I.CRIMSON, HORIZONTAL_ALIGNMENT_CENTER)
	vl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if not settings.get_value("reduce_motion"):
		stamp.scale = Vector2(1.6, 1.6)
		stamp.modulate.a = 0.0
		var tw := stamp.create_tween()
		tw.tween_property(stamp, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(stamp, "modulate:a", 1.0, 0.15)
	var big: bool = float(settings.get_value("text_scale")) > 1.1
	_label(root, ("%d of %d right · +%d thank-you notes" % [rights, n, notes]) + ("" if big else " (3 per right match, 1 per other, +3 when all are right)"), Rect2(510, 596, 760, 30), 17)
	var y := 640.0
	var x := 510.0
	if day_index >= 0 and day_index + 1 < D.DAYS.size():
		var nx := day_index + 1
		x += _btn(root, "Next day", Vector2(x, y), func(): _start_day(nx), "primary", 22).size.x + 14
	elif day_index == D.DAYS.size() - 1:
		x += _btn(root, "Laura's last page", Vector2(x, y), func(): _show("farewell"), "primary", 22).size.x + 14
	elif day_index < 0:
		x += _btn(root, "Another", Vector2(x, y), _start_free, "primary", 22).size.x + 14
	var again := day.duplicate(true)
	again.erase("_paid")
	var b1 = _btn(root, "Try again", Vector2(x, y), func(): day = again.duplicate(true); _reset_day(); laura_text = "Same day, fresh page."; _show("desk"), "", 20)
	x += b1.size.x + 14
	x += _btn(root, "Ledger", Vector2(x, y), func(): _show("ledger"), "quiet", 20).size.x + 14
	x += _btn(root, "Unclaimed Drawer", Vector2(x, y), func(): _show("lost"), "", 20).size.x + 14
	var card := "Contrary Questgiver · %s · %s %d/%d · +%d thank-you notes" % [label, verdict, rights, n, notes]
	var cb = _btn(root, "Copy card", Vector2(x, y), func(): DisplayServer.clipboard_set(card), "chip", 18)
	cb.tooltip_text = card
	# big text: squeeze the row so the last button stays on screen
	var right_edge: float = cb.position.x + cb.size.x
	if right_edge > 1266.0:
		var k := (1266.0 - 510.0) / (right_edge - 510.0)
		for b in [cb, b1] + root.get_children().filter(func(c): return c is IB and c.position.y == y and c != cb and c != b1):
			b.position.x = 510.0 + (b.position.x - 510.0) * k
			b.scale = Vector2(k, k)
	b1.tooltip_text = "Play this day again. Notes are paid for every finished day."


func _postcard(aid: String, rid: String, rc: Rect2, i: int) -> Control:
	var a := P.adv(aid)
	var r := P.req(rid)
	var g := P.grade(a, r)
	var hold := Control.new()
	hold.position = rc.position
	hold.size = rc.size
	hold.pivot_offset = rc.size / 2
	hold.rotation = deg_to_rad([0.8, -0.9, 0.5, -0.6, 1.0][i % 5])
	hold.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(hold)
	_sketch(hold, Rect2(Vector2.ZERO, rc.size), func(ci):
		var p := Rect2(Vector2(2, 2), rc.size - Vector2(4, 4))
		I.wash_rect(ci, p, Color("#fffaf0"), 500 + i, 3.0)
		I.wash_rect(ci, p, I.SAGE if g == "right" else I.ROSE, 510 + i, 0.4)
		I.rect(ci, p, I.ink(), 1.6, 520 + i, 3)
		I.tape(ci, Vector2(rc.size.x / 2, 2), 70, 0.08, 530 + i)
		Dd.face(ci, Vector2(54, 58), 0.6, a.look, hash(aid) % 500, "grin" if g == "right" else "worried")
		# stamp: heart for right, drop for scared, squiggle for missing
		var sc := Vector2(rc.size.x - 34, 34)
		I.circle(ci, sc, 22, I.CRIMSON if g == "right" else I.INK_SOFT, 2.0, 540 + i)
		if g == "right":
			Dd.icon(ci, "gentle", sc, 1.0, 541 + i)
		elif g == "fear":
			Dd.icon(ci, a.fear, sc, 0.9, 542 + i)
		else:
			Dd.icon(ci, g.get_slice(":", 1), sc, 0.9, 543 + i)
			I.line(ci, sc + Vector2(-14, 14), sc + Vector2(14, -14), I.CRIMSON, 2.0, 544 + i)
		)
	# what happened, drawn: a little snapshot clipped to its frame
	var kind := "right" if g == "right" else ("fear" if g == "fear" else g.get_slice(":", 0))
	var vc := Control.new()
	vc.position = Vector2(12, 114)
	vc.size = Vector2(84, 110)
	vc.clip_contents = true
	vc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hold.add_child(vc)
	_sketch(vc, Rect2(Vector2.ZERO, vc.size), func(ci):
		Dd.vignette(ci, Rect2(1, 1, 82, 108), r.place, kind, a.look, 560 + i * 7, r.needs[0] if kind != "missing" else g.get_slice(":", 1)))
	var two := title_font.get_string_size(r.title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs(18)).x > rc.size.x - 170
	var th := maxf(48.0, fs(18) * 1.3 * (2 if two else 1) + 8)
	_label(hold, r.title, Rect2(100, 10, rc.size.x - 160, th), 18, true)
	_label(hold, a.name + " went.", Rect2(100, 10 + th, rc.size.x - 150, 24), 16, false, I.INK_SOFT)
	_rich(hold, P.outcome(a, r, i) + (("  [i]— " + r.giver + "[/i]") if g == "right" else ""), Rect2(100, 14 + th + fs(16) * 1.2, rc.size.x - 112, rc.size.y - (22 + th + fs(16) * 1.2)), 15)
	return hold


func _stream(k: String):
	return sfx[k].stream if sfx.has(k) else null


# --- The Unclaimed Drawer (the kit's free parody gacha, reskinned in ink) -------------------------------

func _build_lost() -> void:
	var theme = preload("res://addons/jj_kit/jj_gacha_theme.gd").from_folder("res://assets/ui", {
		"banner": "lostfound_banner",
		"sign": Rect2(0.2, 0.08, 0.6, 0.16),
		"fonts": {"title": title_font, "body": body_font, "accent": title_font},
		"colors": {"ink": I.INK, "bone": I.PAPER, "velvet": Color("#6b5240"), "blood": I.CRIMSON, "spectre": I.PAPER, "gold": I.GOLD,
			"rarity": {"common": Color("#8fb58a"), "rare": Color("#6f9fcc"), "epic": Color("#a77fc4"), "legend": Color("#d9a441")}},
		"lines": {"rummage": ["Finders keepers? No. Finders display-ers.", "One mitten, one sock, one... is that a potato?", "Everything here is labelled. I labelled it."],
			"legend": "Old Gus swears it moved. I've logged that it didn't."},
		"sounds": {"common": _stream("pop"), "rare": _stream("chime"), "epic": _stream("chime"), "legend": _stream("stamp")},
	})
	var panel = preload("res://addons/jj_kit/jj_gacha_panel.gd").new()
	panel.setup(gacha, settings, {}, {"thanks": "Thank-you notes", "lumens": "Lumens"}, theme)
	root.add_child(panel)
	panel.closed.connect(func(): _write_save(); _show("title"))
	if not gacha.changed.is_connected(_write_save):
		gacha.changed.connect(_write_save)
	# The kit calls its take-it-directly rail "The Fence" (Contrary Garden's word); here it is Laura's list.
	_lost_panel = panel
	_rename_fence.call_deferred(panel)
	if not gacha.changed.is_connected(_on_gacha_changed):
		gacha.changed.connect(_on_gacha_changed)


func _on_gacha_changed() -> void:
	if is_instance_valid(_lost_panel):
		_rename_fence.call_deferred(_lost_panel)


func _rename_fence(n: Node) -> void:
	if not is_instance_valid(n):
		return
	for c in n.get_children():
		if c is Label or c is RichTextLabel or c is Button:
			if "Fence" in c.text:
				c.text = c.text.replace("The Fence", "Laura's List").replace("the Fence", "Laura's list")
		# primary buttons: ink lettering on butter paper reads better than the kit's outlined light text
		if c is Button and c.has_theme_constant_override("outline_size"):
			c.add_theme_constant_override("outline_size", 0)
			for k in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
				c.add_theme_color_override(k, I.INK)
		_rename_fence(c)


# --- Morning page (before each ledger day) -----------------------------------------------------

func _build_morning() -> void:
	_paper_bg()
	var page := Rect2(240, 60, 800, 560)
	var advs: Array = day.advs.duplicate()
	var n: int = advs.size()
	_sketch(root, Rect2(0, 0, 1280, 720), func(ci):
		I.wash_rect(ci, page, Color("#fbf7ee"), 851, 2.5)
		I.ruled(ci, Rect2(page.position + Vector2(0, 90), page.size - Vector2(0, 90)), 40, 70)
		I.rect(ci, page, I.ink(), 2.0, 852, 5)
		I.tape(ci, page.position + Vector2(60, 0), 100, -0.3, 853)
		I.tape(ci, page.position + Vector2(page.size.x - 60, 0), 100, 0.3, 854)
		Dd.laura(ci, Vector2(930, 520), 1.0, 855, "smile")
		# today's faces, waiting on the bench
		for k in n:
			var aid: String = advs[k]
			Dd.face(ci, Vector2(370 + k * 88, 384), 0.6, P.adv(aid).look, hash(aid) % 500, "smile")
		var plank := Rect2(326, 440, n * 88 + 8, 14)
		I.wash_rect(ci, plank, Color("#b88a5e"), 866, 1.6)
		I.rect(ci, plank, I.ink(), 1.6, 867, 3))
	_label(root, "Day %d" % (day_index + 1), Rect2(330, 76, 500, 80), 60, true)
	_label(root, D.DAY_NOTES[day_index], Rect2(330, 170, 540, 260), 32, true, I.INK)
	_label(root, "%d requests on the board, %d adventurers on the bench." % [n, n], Rect2(330, 468, 520, 30), 19, false, I.INK_SOFT)
	var b = _btn(root, "Open the Desk", Vector2(330, 540), func(): _show("desk"), "primary", 26)
	b.grab_focus()
	_btn(root, "Ledger", Vector2(560, 544), func(): _show("ledger"), "quiet", 20)


# --- Laura's last page ------------------------------------------------------------------------

func _build_farewell() -> void:
	_paper_bg()
	var page := Rect2(180, 30, 920, 660)
	_sketch(root, Rect2(0, 0, 1280, 720), func(ci):
		I.wash_rect(ci, page, Color("#fbf7ee"), 811, 2.5)
		I.ruled(ci, Rect2(page.position + Vector2(0, 80), page.size - Vector2(0, 80)), 34, 70)
		I.rect(ci, page, I.ink(), 2.0, 812, 5)
		Dd.laura(ci, Vector2(1040, 560), 1.2, 813, "grin")
		Dd.trinket(ci, "st_gold", Vector2(250, 110), 2.4, 814))
	var right := int(save.get("matches_right", 0))
	var kindly := 0
	for k in save.days:
		if int(save.days[k]) >= int(D.DAYS[int(k)][0]):
			kindly += 1
	_label(root, "The last page", Rect2(300, 50, 600, 70), 52, true)
	var t := """Dear whoever reads this ledger next,

The ship sails at first light. I've left very clear notes.

In %s days at this Desk we sent %d people to the right place, and %d days ended with every match kind. I counted. Of course I counted. But the column I liked best was the one I didn't plan: the people who came back to say thank you.

We got to know %d of Dimwick's regulars. Sir Bram still bakes for the queue. Ulla sings the Corri baby to sleep on Tuesdays. Old Gus's dragon is now, apparently, the size of a barn.

Here's my gold star. I've never given it to anyone. Logged, of course.""" % ["twenty-one" if D.DAYS.size() == 21 else str(D.DAYS.size()), right, kindly, (save.get("book", {}) as Dictionary).size()]
	_rich(root, t, Rect2(272, 140, 690, 430), 21)
	var sig := _label(root, "Laura", Rect2(272, 520, 300, 60), 40, true, I.ROSE.darkened(0.35))
	sig.rotation = deg_to_rad(-4)
	_btn(root, "Back to the ledger", Vector2(272, 630), func(): _show("ledger"), "", 22)
	_btn(root, "Title", Vector2(520, 630), func(): _show("title"), "quiet", 22)


# --- Settings and credits -------------------------------------------------------------------

func _build_settings() -> void:
	_paper_bg()
	_label(root, "Settings", Rect2(60, 20, 600, 70), 52, true)
	var y := 110.0
	var ts: float = settings.get_value("text_scale")
	var rows := [
		["Text size: %d%%" % int(ts * 100), func(): settings.set_value("text_scale", {1.0: 1.25, 1.25: 1.5, 1.5: 1.0}.get(ts, 1.0))],
		["Reduce motion: " + ("on" if settings.get_value("reduce_motion") else "off"), func(): settings.set_value("reduce_motion", not settings.get_value("reduce_motion"))],
		["High contrast: " + ("on" if settings.get_value("high_contrast") else "off"), func(): settings.set_value("high_contrast", not settings.get_value("high_contrast"))],
		["Volume: %d%%" % int(float(settings.get_value("master_volume")) * 100), func(): settings.set_value("master_volume", fmod(float(settings.get_value("master_volume")) + 0.2, 1.2) if float(settings.get_value("master_volume")) < 0.99 else 0.0)],
		["Music: %d%%" % int(float(settings.get_value("music_volume")) * 100), func(): settings.set_value("music_volume", fmod(float(settings.get_value("music_volume")) + 0.2, 1.2) if float(settings.get_value("music_volume")) < 0.99 else 0.0)],
		["Open the whole box: " + ("on" if gacha.greenhouse else "off"), func(): gacha.unlock_all(not gacha.greenhouse); _write_save()],
		["Pulling: " + ("on" if gacha.pulls_enabled else "off (Take still works)"), func(): gacha.pulls_enabled = not gacha.pulls_enabled; save["pulls_enabled"] = gacha.pulls_enabled; _write_save()],
	]
	for r in rows:
		var cb: Callable = r[1]
		_btn(root, r[0], Vector2(80, y), func(): cb.call(); _show("settings"), "", 24, 420)
		y += 64
	_label(root, "Odds are always shown on every banner. That one isn't a setting.", Rect2(80, y + 10, 900, 30), 18, false, I.INK_SOFT)
	_label(root, "Open the whole box shows every keepsake on the shelf at once; earned ones keep their seal.", Rect2(80, y + 40, 1000, 30), 18, false, I.INK_SOFT)
	_btn(root, "Back", Vector2(80, 640), func(): _show("title"), "quiet", 22)
	_sketch(root, Rect2(0, 0, 1280, 720), func(ci): Dd.laura(ci, Vector2(1040, 360), 1.6, 901, "smile"))


func _build_credits() -> void:
	_paper_bg()
	_label(root, "Credits", Rect2(60, 20, 600, 70), 52, true)
	var t := """[b]Contrary Questgiver[/b] · a Jam Jar by Artache, made in a day (7 Dec 2026). Direction: Nero. Built by Claude for Artache.

[b]Laura[/b] is from Contrary Quest: Starchasers (her v3 design, approved by Nero). Crew designs: Artache; original design lineage (C) Yutaro Tsuyuki. The title picture is a pencil-sketch treatment of the Starchasers banner splash of Laura (AI-assisted art owned by Nero).

Everything else, the interface included, is drawn in code as ink and watercolour. Sounds are synthesised in code. Music: "The Desk Waltz", a music-box waltz built on the Dawn horizon motif (Artache).

[b]Fonts[/b]: Patrick Hand (Patrick Wagesreiter) and Gochi Hand (Juan Pablo del Peral, Huerta Tipográfica), both SIL Open Font License 1.1.
[b]Engine[/b]: Godot Engine 4.5, MIT licence, (C) the Godot Engine contributors.

No timers, no streaks, no money on chance. The Unclaimed Drawer prints its odds and lets you take anything directly."""
	_rich(root, t, Rect2(80, 100, 1000, 520), 20)
	_btn(root, "Back", Vector2(80, 640), func(): _show("title"), "quiet", 22)


# --- Laura's Who's Who (the regulars you've met, and what you've learned about them) --------

## Notes what the player can see about today's adventurers. all_facts: the evening, when
## Laura logs everything (the letters tell the rest).
func _log_book(all_facts: bool) -> void:
	if day.is_empty():
		return
	var changed := false
	for aid in day.advs:
		for f in P.adv(aid).talents + ["fear"]:
			if all_facts or not _is_hidden(aid, f):
				changed = _learn(aid, f) or changed
	if changed and not all_facts:  # the evening writes the save itself
		_write_save()


func _learn(aid: String, f: String) -> bool:
	if not save.has("book"):
		save["book"] = {}
	var known: Array = save.book.get(aid, [])
	if known.has(f):
		return false
	known.append(f)
	save.book[aid] = known
	return true


func _build_book() -> void:
	_paper_bg()
	var book: Dictionary = save.get("book", {})
	var ids: Array = D.ADVENTURERS.map(func(x): return x.id)
	_label(root, "Laura's Who's Who", Rect2(40, 12, 700, 64), 46, true)
	_label(root, "Met %d of %d regulars. Laura writes down what you learn." % [book.size(), ids.size()], Rect2(44, 72, 1100, 30), 18, false, I.INK_SOFT)
	var cw := 200.0
	var chh := 172.0
	var pages := ceili(ids.size() / 18.0)
	_book_page = clampi(_book_page, 0, pages - 1)
	if pages > 1:
		_label(root, "Page %d of %d" % [_book_page + 1, pages], Rect2(560, 656, 160, 30), 18, false, I.INK_SOFT, HORIZONTAL_ALIGNMENT_CENTER)
		if _book_page > 0:
			_btn(root, "Previous page", Vector2(380, 650), func(): _book_page -= 1; _show("book"), "chip", 18)
		if _book_page < pages - 1:
			_btn(root, "Next page", Vector2(740, 650), func(): _book_page += 1; _show("book"), "chip", 18)
	var first := _book_page * 18
	for i in range(first, mini(first + 18, ids.size())):
		var aid: String = ids[i]
		var a := P.adv(aid)
		var slot := i - first
		var rc := Rect2(40 + (slot % 6) * (cw + 3), 108 + (slot / 6) * (chh + 4), cw, chh)
		var known: Array = book.get(aid, [])
		var met := book.has(aid)
		var hold := Control.new()
		hold.position = rc.position
		hold.size = rc.size
		root.add_child(hold)
		_sketch(hold, Rect2(Vector2.ZERO, rc.size), func(ci):
			var p := Rect2(Vector2(3, 3), rc.size - Vector2(6, 6))
			I.wash_rect(ci, p, Color("#fffdf6") if met else Color("#efe6d2"), 700 + i, 2.0)
			I.rect(ci, p, I.ink() if met else I.INK_SOFT, 1.5, 720 + i, 3)
			if met:
				Dd.face(ci, Vector2(44, 50), 0.62, a.look, hash(aid) % 500, "smile")
				var x := 26.0
				for k in a.talents:
					Dd.icon(ci, k, Vector2(x, 118), 0.72, 740 + i, not known.has(k))
					x += 44
				Dd.icon(ci, a.fear, Vector2(162, 118), 0.72, 760 + i, not known.has("fear"))
			else:
				var c := I.INK_SOFT
				c.a = 0.5
				I.circle(ci, Vector2(44, 46), 26, c, 1.4, 780 + i)
				ci.draw_string(title_font, Vector2(36, 58), "?", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, c))
		if met:
			var nl := _label(hold, a.name, Rect2(80, 10, cw - 86, 26), 17, true)
			nl.autowrap_mode = TextServer.AUTOWRAP_OFF
			nl.clip_text = true
			nl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			var role := _label(hold, a.role, Rect2(80, 38, cw - 86, 56), 12, false, I.INK_SOFT)
			role.max_lines_visible = 2
			role.clip_text = true
			var n := 0
			for k in a.talents:
				if known.has(k):
					n += 1
			var line: String = "%d/3 · fears " % n + (D.PLACES[a.fear][1].to_lower() if known.has("fear") else "?")
			_label(hold, line, Rect2(10, 140, cw - 70, 22), 12, false, I.CRIMSON if known.has("fear") else I.INK_SOFT).clip_text = true
			var done := int((save.get("errands", {}) as Dictionary).get(aid, 0))
			hold.tooltip_text = a.name + ": \"" + a.hello + "\"\nErrands done right: %d" % done
			if done > 0:
				var many := done > 3
				_sketch(hold, Rect2(cw - 58, 140, 54, 22), func(ci):
					for k in (1 if many else done):
						var c := Vector2(44 - k * 17, 11)
						var pts := PackedVector2Array()
						for j in 11:
							var t := -PI / 2 + TAU * j / 10.0
							pts.append(c + Vector2(cos(t), sin(t)) * (9.0 if j % 2 == 0 else 4.2))
						ci.draw_colored_polygon(pts, Color("#f2c75c"))
						ci.draw_polyline(I.wobble(pts, 990 + k, 0.3), I.ink(), 1.2, true))
				if many:
					_label(hold, "%d×" % done, Rect2(cw - 92, 141, 52, 22), 12, false, I.GOLD.darkened(0.35), HORIZONTAL_ALIGNMENT_RIGHT)
		else:
			_label(hold, "Not met yet", Rect2(80, 34, cw - 86, 24), 15, false, I.INK_SOFT)
	_btn(root, "Back", Vector2(44, 650), func(): _show("title"), "quiet", 22)


func _unhandled_key_input(e: InputEvent) -> void:
	if not e.is_pressed():
		return
	if (e as InputEventKey).keycode == KEY_ESCAPE and screen != "title" and screen != "lost":
		_show("title" if screen != "desk" else "ledger")
	if (e as InputEventKey).keycode == KEY_F1 and screen == "desk":
		_help()
