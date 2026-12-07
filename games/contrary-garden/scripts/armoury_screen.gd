extends Control
## The Armoury screen: Madam Kettlebrand's stall (look thread art, lore thread lines).
## Rules live in armoury.gd and garden.gd; Mulch is the Merch Stand purse in main.gd.

const D := preload("res://scripts/data.gd")
const GardenT := preload("res://scripts/garden.gd")
const ArmT := preload("res://scripts/armoury.gd")
const AL := preload("res://scripts/armoury_lines.gd")

const INK := Color("#1d1024")
const BONE := Color("#efe3d3")
const BLOOD := Color("#c2243b")
const MINT := Color("#bfe3c8")
const CRATE := Vector2(150, 112)

var m
var mode := "plants"          # plants, flowers, sell
var line := ""
var k := 0
var hover := -1
var stamp_t := 0.0
var shake := 0.0
var tabs: HBoxContainer
var sell_box: ScrollContainer
var sell_list: VBoxContainer
var tex := {}

func setup(main) -> void:
	m = main
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	for n in ["backdrop", "crate", "crate_closed", "price_tag", "quartermaster_bust"]:
		tex[n] = load("res://assets/armoury/armoury_%s.png" % n)
	tabs = HBoxContainer.new()
	tabs.position = Vector2(40, 98)
	tabs.add_theme_constant_override("separation", 8)
	add_child(tabs)
	for t in [["plants", "Plant ammunition"], ["flowers", "Flower ammunition"], ["sell", "Requisition hardware"]]:
		var b = m._button(tabs, t[1], 17)
		b.pressed.connect(func(): mode = t[0]; hover = -1; _layout())
	var back = m._button(tabs, "Back to the front", 17)
	back.pressed.connect(func(): visible = false; m._refresh())
	sell_box = ScrollContainer.new()
	sell_box.position = Vector2(60, 196)
	sell_box.size = Vector2(560, 380)
	sell_box.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(sell_box)
	sell_list = VBoxContainer.new()
	sell_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sell_list.add_theme_constant_override("separation", 4)
	sell_box.add_child(sell_list)

func open() -> void:
	k += 1
	line = AL.GREET[(m.g.day + k) % AL.GREET.size()]
	mode = "plants"
	hover = -1
	visible = true
	_layout()

## v0.9.2: Esc (or K again) closes the Armoury.
func _unhandled_key_input(e: InputEvent) -> void:
	if not visible or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	if e.keycode in [KEY_ESCAPE, KEY_K]:
		visible = false
		m._refresh()
		get_viewport().set_input_as_handled()

func _layout() -> void:
	sell_box.visible = mode == "sell"
	for ch in sell_list.get_children():
		ch.queue_free()
	if mode == "sell":
		var any := false
		for y in D.SIZE:
			for x in D.SIZE:
				var p := Vector2i(x, y)
				var c: Dictionary = m.g.at(p)
				var price := ArmT.sale_price(c)
				if price <= 0:
					continue
				any = true
				var b = m._button(sell_list, "%s   row %d, col %d   +%d notes" % [GardenT.form_name(c), y + 1, x + 1, price], 15)
				b.add_theme_font_override("font", m.rocker)
				b.disabled = m.g.gestures_today >= GardenT.MAX_GESTURES
				b.tooltip_text = "Uses one of today's gestures. The collector digs it out like Uproot: the diagonals lose their stillness."
				b.pressed.connect(_sell.bind(p))
		if not any:
			var l = m._label(sell_list, "No hardware at the front yet. Seedlings and flowers don't pass for weapons.", m.body, 15, BONE)
			l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	queue_redraw()

func _stock() -> Array:
	var out: Array = []
	for sp in D.SPECIES_ORDER:
		if D.is_flower(sp) == (mode == "flowers"):
			out.append(sp)
	return out

func _crate_rect(i: int, n: int) -> Rect2:
	var gap := 14.0
	var w := n * CRATE.x + (n - 1) * gap
	var x0 := 470.0 - w / 2.0 + 10.0
	return Rect2(Vector2(x0 + i * (CRATE.x + gap), 568 - CRATE.y + 18), CRATE)

func _gui_input(e: InputEvent) -> void:
	if mode == "sell":
		return
	var st := _stock()
	if e is InputEventMouseMotion:
		var h := -1
		for i in st.size():
			if _crate_rect(i, st.size()).has_point(e.position):
				h = i
		if h != hover:
			hover = h
			if h >= 0:
				var idle: Array = AL.IDLE
				line = idle[(k + h) % idle.size()]
			queue_redraw()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and hover >= 0 and hover < st.size():
		_buy(st[hover])

func _buy(sp: String) -> void:
	var price := ArmT.seed_price(sp, m.g.unlocked)
	var contraband: bool = not sp in m.g.unlocked
	if not m.g.buy_seed(sp, price):
		line = AL.BROKE[(m.g.day + k) % AL.BROKE.size()]
	else:
		m.history.clear()
		var pool: Array = AL.CONTRABAND if contraband else AL.BUY
		line = pool[(m.g.day + k) % pool.size()]
		m._sfx("chord")
		stamp_t = 0.7
		shake = 2.0
	k += 1
	m._refresh()
	queue_redraw()

func _sell(p: Vector2i) -> void:
	var c: Dictionary = m.g.at(p)
	var lines: Array = AL.SELL.get(c.get("species", ""), AL.GREET)
	var price: int = m.g.sell(p, ArmT.sale_price(c))
	if price <= 0:
		return
	m.history.clear()  # a deal is a deal: no undo across a sale
	line = lines[(m.g.day + k) % lines.size()]
	k += 1
	stamp_t = 0.9
	shake = 2.0
	m._sfx("slam")
	var center: Vector2 = m.PLOT + Vector2(p) * m.CELL + Vector2(m.CELL, m.CELL) / 2
	m._burst(center, "spark", 16, m.C_EMBER)
	for q in m.g.ripple_squares("uproot", p):
		m.bang[q] = 0.35
	_layout()
	m._refresh()

func _process(dt: float) -> void:
	if not visible:
		return
	stamp_t = maxf(0.0, stamp_t - dt)
	shake = maxf(0.0, shake - dt * 20.0)
	queue_redraw()

func _text(pos: Vector2, s: String, font: Font, fs: int, col: Color, center := false) -> void:
	var x := pos.x - (font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 2.0 if center else 0.0)
	draw_string(font, Vector2(x, pos.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _draw() -> void:
	var off := Vector2(randf_range(-shake, shake), randf_range(-shake, shake)) if shake > 0 and not m.reduce_motion else Vector2.ZERO
	draw_set_transform(off)
	draw_texture_rect(tex.backdrop, Rect2(Vector2.ZERO, Vector2(1280, 720)), false)
	# the Quartermistress, behind the counter's right end
	var bust_r := Rect2(Vector2(965, 300), Vector2(280, 280))
	var bob := sin(m.t_total * 1.3) * 2.0 if not m.reduce_motion else 0.0
	draw_texture_rect(tex.quartermaster_bust, Rect2(bust_r.position + Vector2(0, bob), bust_r.size), false)
	if fmod(m.t_total, 4.0) < 0.18 and not m.reduce_motion:   # a glint on the glasses
		var gp := bust_r.position + Vector2(bust_r.size.x * 0.37, bust_r.size.y * 0.33 + bob)
		draw_line(gp + Vector2(-7, 0), gp + Vector2(7, 0), Color.WHITE, 2.0)
		draw_line(gp + Vector2(0, -7), gp + Vector2(0, 7), Color.WHITE, 2.0)
	# name plaque and purse
	draw_rect(Rect2(40, 26, 520, 66), Color(INK, 0.86))
	_text(Vector2(56, 70), "THE ARMOURY", m.metal, 40, Color("#f1d6ff"))
	_text(Vector2(330, 54), "Requisition notes: %d" % m.g.notes, m.rocker, 18, MINT)
	_text(Vector2(330, 78), "gestures left today: %d" % (GardenT.MAX_GESTURES - m.g.gestures_today), m.body, 13, BONE)
	# her line, in a speech box beside her
	var box := Rect2(Vector2(640, 196), Vector2(330, 120))
	draw_rect(box, Color(INK, 0.88))
	draw_rect(box, Color("#c9a6dc"), false, 2.0)
	draw_colored_polygon(PackedVector2Array([box.end - Vector2(0, 40), box.end + Vector2(30, -10), box.end - Vector2(0, 14)]), Color(INK, 0.88))
	draw_string(m.rocker, box.position + Vector2(12, 22), "%s, %s" % [AL.DEALER.name, AL.DEALER.title], HORIZONTAL_ALIGNMENT_LEFT, box.size.x - 24, 13, Color("#ffb38a"))
	draw_multiline_string(m.body, box.position + Vector2(12, 44), "\"%s\"" % line, HORIZONTAL_ALIGNMENT_LEFT, box.size.x - 24, 13, 5, BONE)
	if mode == "sell":
		draw_rect(Rect2(48, 160, 584, 400), Color(INK, 0.78))
		_text(Vector2(60, 184), "Hardware for requisition (a sale uses one gesture)", m.rocker, 16, Color("#f1d6ff"))
	else:
		var st := _stock()
		for i in st.size():
			var sp: String = st[i]
			var r := _crate_rect(i, st.size())
			var contraband: bool = not sp in m.g.unlocked
			if i == hover:
				r = Rect2(r.position - Vector2(0, 8), r.size)
			draw_texture_rect(tex.crate_closed if contraband else tex.crate, r, false)
			var ty: String = D.SPECIES[sp].type
			draw_circle(r.position + Vector2(20, 24), 11, D.TYPES[ty].tint)
			draw_arc(r.position + Vector2(20, 24), 11, 0, TAU, 16, INK, 2.0)
			_text(r.position + Vector2(20, 30), D.TYPES[ty].sigil, m.metal, 15, INK, true)
			var nm: String = D.SPECIES[sp].common.capitalize()
			draw_rect(Rect2(r.position + Vector2(10, r.size.y - 26), Vector2(r.size.x - 20, 20)), Color(BONE, 0.9))
			_text(r.position + Vector2(r.size.x / 2, r.size.y - 11), nm, m.rocker, 14, INK, true)
			# price tag hanging off the crate
			var tr := Rect2(r.position + Vector2(r.size.x - 64, -30), Vector2(72, 38))
			draw_texture_rect(tex.price_tag, tr, false)
			_text(tr.position + Vector2(44, 26), str(ArmT.seed_price(sp, m.g.unlocked)), m.metal, 20, INK, true)
			if contraband:
				_text(r.position + Vector2(r.size.x / 2, r.size.y + 18), "contraband", m.body, 12, BLOOD, true)
			_text(r.position + Vector2(r.size.x / 2, r.size.y + (32 if contraband else 18)), "in bag: %d" % m.g.seeds.get(sp, 0), m.body, 11, Color(INK, 0.8), true)
		draw_rect(Rect2(48, 160, 590, 26), Color(BONE, 0.88))
		_text(Vector2(60, 178), "Sell hardware for requisition notes, then click a crate: one seed. Buying uses no gesture.", m.body, 14, INK)
	if stamp_t > 0:
		var a := minf(1.0, stamp_t * 3.0)
		var word := "REQUISITIONED" if mode == "sell" else "AMMUNITION"
		draw_set_transform(Vector2(340, 380) + off, -0.2, Vector2.ONE * (1.0 + stamp_t * 0.4))
		var w: float = m.metal.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, 56).x
		draw_rect(Rect2(-w / 2 - 14, -50, w + 28, 64), Color(BLOOD, a), false, 5.0)
		draw_string(m.metal, Vector2(-w / 2, 0), word, HORIZONTAL_ALIGNMENT_LEFT, -1, 56, Color(BLOOD, a))
	draw_set_transform(Vector2.ZERO)
