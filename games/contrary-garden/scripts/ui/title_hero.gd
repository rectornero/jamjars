extends Control
## The title screen, redone 10 Dec (Nero 10:46: "it's not 1990!"). Full-bleed painted art,
## a forged logo, three doors (Story, Duels, Merch Stand; Nero 23:21) and a dock of medallions
## for the rest. It sits on top of the old title, which stays underneath for dev use.
##
## STYLE picks what fills the screen behind the buttons:
##   "hero"    : one painted key art (assets/title/title_portrait|landscape.png when the art desk
##               delivers it; the painterly God CGs until then), slow push-in, drifting embers
##   "gallery" : the painterly God CGs crossfading every 7 s, with the plant's name
##   "band"    : your own plants standing in a row on a night stage, spotlit (personal)

static var STYLE := "hero"

const D := preload("res://scripts/data.gd")
const BONE := Color("#efe3d3")
const INK := Color("#120b16")
const GOLD := Color("#ffd36a")
const EMBER := Color("#ff9a3c")
const BLOOD := Color("#c2243b")
const GALLERY := ["daisy", "nightshade", "moss", "amp_lily", "hush_tulip", "ballad_iris", "requiem_orchid", "riot_poppy", "rose", "thistle", "fern"]

var m
var t := 0.0
var btns: Array = []
var embers: Array = []
var _tex := {}
var press := ""

func setup(main) -> void:
	m = main
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	for i in 40:
		embers.append([randf(), randf(), randf_range(0.3, 1.0), randf() * TAU])

func _process(dt: float) -> void:
	if not is_visible_in_tree():
		return
	t += dt
	queue_redraw()

func _img(p: String) -> Texture2D:
	if not _tex.has(p):
		_tex[p] = load(p) if ResourceLoader.exists(p) else null
	return _tex[p]

func _cg(sp: String) -> Texture2D:
	for e in ["jpg", "png"]:
		var tx := _img("res://assets/quiet/tiers/%s_t5_cg.%s" % [sp, e])
		if tx != null:
			return tx
	return null

func _pt() -> bool:
	return size.y > size.x

## Draw tex to cover r, with a zoom (1 = cover exactly) and a focus point (0..1 in the texture).
func _cover(tex: Texture2D, r: Rect2, zoom := 1.0, focus := Vector2(0.5, 0.5), a := 1.0) -> void:
	var ts := tex.get_size()
	var k := maxf(r.size.x / ts.x, r.size.y / ts.y) * zoom
	var src := r.size / k
	var pos := (ts * focus - src * 0.5).clamp(Vector2.ZERO, ts - src)
	draw_texture_rect_region(tex, r, Rect2(pos, src), Color(1, 1, 1, a))

func _draw() -> void:
	btns.clear()
	var W := size.x
	var H := size.y
	var full := Rect2(Vector2.ZERO, size)
	draw_rect(full, Color("#07040a"))
	var push := 1.0 if m.reduce_motion else 1.0 + 0.04 * sin(t * 0.12)
	match STYLE:
		"gallery":
			var cyc := t / 7.0
			var i := int(cyc) % GALLERY.size()
			var fade := clampf((cyc - floorf(cyc) - 0.85) / 0.15, 0.0, 1.0)
			var a := _cg(GALLERY[i])
			var b := _cg(GALLERY[(i + 1) % GALLERY.size()])
			var zk := 1.0 + 0.06 * (cyc - floorf(cyc))
			if a != null:
				_cover(a, full, zk, Vector2(0.5, 0.45))
			if b != null and fade > 0.0:
				_cover(b, full, 1.0, Vector2(0.5, 0.45), fade)
			var nm: String = str(D.SPECIES[GALLERY[i]].get("common", GALLERY[i])).capitalize() if D.SPECIES.has(GALLERY[i]) else GALLERY[i]
			_caption("%s, God of Destruction" % nm, Vector2(W * 0.5, H * (0.6 if _pt() else 0.9)), 1.0 - fade)
		"band":
			_band_stage(full)
		_:
			var key := _img("res://assets/title/title_portrait.png" if _pt() else "res://assets/title/title_landscape.png")
			if key == null:
				key = _cg("daisy")
			if key != null:
				_cover(key, full, push, Vector2(0.62, 0.42))
	_grade(full)
	_embers()
	_logo()
	_doors()
	_dock()

## Night grade: dark at the top for the logo, darker at the bottom for the buttons, a vignette.
func _grade(r: Rect2) -> void:
	var H := r.size.y
	var n := 24
	for i in n:
		var y0 := H * i / n
		var y1 := H * (i + 1) / n
		var c0 := _shade(float(i) / n)
		var c1 := _shade(float(i + 1) / n)
		draw_polygon(PackedVector2Array([Vector2(0, y0), Vector2(r.size.x, y0), Vector2(r.size.x, y1), Vector2(0, y1)]), PackedColorArray([c0, c0, c1, c1]))
	for i in 10:
		var g := float(i) / 10
		draw_rect(Rect2(Vector2.ZERO, r.size).grow(-g * 40.0), Color(0, 0, 0, 0.05), false, 40.0 / 10.0 + 1.0)

func _shade(k: float) -> Color:
	var top := clampf(1.0 - k / 0.28, 0.0, 1.0)
	var bot := clampf((k - 0.5) / 0.5, 0.0, 1.0)
	return Color(0.03, 0.01, 0.04, 0.62 * top + 0.9 * bot * bot)

func _embers() -> void:
	if m.reduce_motion:
		return
	for e in embers:
		var y: float = fmod(e[1] - t * 0.03 * e[2] + 1.0, 1.0)
		var x: float = e[0] + sin(t * 0.7 + e[3]) * 0.02
		var p := Vector2(x * size.x, y * size.y)
		var a: float = (0.25 + 0.5 * e[2]) * (0.5 + 0.5 * sin(t * 2.0 + e[3]))
		draw_circle(p, 2.2 * e[2] + 0.6, Color(EMBER, a * 0.5))
		draw_circle(p, 1.0 * e[2] + 0.4, Color(GOLD, a))

func _caption(s: String, at: Vector2, a: float) -> void:
	var fs := 22
	var w: float = m.rocker.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var r := Rect2(at.x - w / 2 - 18, at.y - 26, w + 36, 38)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.55 * a)
	sb.set_corner_radius_all(19)
	draw_style_box(sb, r)
	draw_string(m.rocker, Vector2(r.position.x + 18, at.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(BONE, a))

## Your plants on a night stage (the "band" style): the best known form of each, spotlit.
func _band_stage(r: Rect2) -> void:
	var W := r.size.x
	var H := r.size.y
	var bg := _img("res://assets/merch/stall_backdrop.jpg")
	if bg != null:
		_cover(bg, r, 1.05, Vector2(0.5, 0.4), 0.55)
	var floor_y := H * (0.62 if _pt() else 0.78)
	draw_rect(Rect2(0, floor_y, W, H - floor_y), Color("#140c12"))
	draw_rect(Rect2(0, floor_y, W, 6), Color("#3a2a30"))
	var order := ["daisy", "thistle", "rose", "fern", "nightshade", "moss"]
	var n := order.size()
	var keep = m.cv
	m.cv = self
	for i in n:
		var x := W * (0.1 + 0.8 * i / float(n - 1))
		var cone := PackedVector2Array([Vector2(x - 10, 0), Vector2(x + 10, 0), Vector2(x + 70, floor_y + 10), Vector2(x - 70, floor_y + 10)])
		draw_colored_polygon(cone, Color(1, 0.92, 0.75, 0.06 + 0.03 * sin(t * 1.3 + i)))
		draw_set_transform(Vector2.ZERO)
		var pc := {"type": "plant", "species": order[i], "form": "AF", "graft": "", "scars": 1, "water": 2, "still": 0}
		m._draw_plant(Vector2(x, floor_y + 4), pc, 1.5 if _pt() else 1.3, 0.0 if m.reduce_motion else sin(t * 2.1 + i * 1.3) * 0.08)
	m.cv = keep

func _logo() -> void:
	var pt := _pt()
	var logo := _img("res://assets/title/logo.png")
	var cx := size.x * 0.5 if pt else size.x * 0.26
	var top := 70.0 if pt else 40.0
	if logo != null:
		var lw := size.x * (0.9 if pt else 0.42)
		var lh := lw * logo.get_size().y / logo.get_size().x
		draw_texture_rect(logo, Rect2(cx - lw / 2, top, lw, lh), false)
		top += lh
	else:
		var fs := 96 if pt else 78
		for i in 2:
			var s: String = ["CONTRARY", "GARDEN"][i]
			var w: float = m.metal.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var p := Vector2(cx - w / 2, top + fs * (0.9 + i * 0.92))
			draw_string_outline(m.metal, p + Vector2(0, 6), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 14, Color(0, 0, 0, 0.6))
			draw_string_outline(m.metal, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 8, Color("#2a0c12"))
			draw_string(m.metal, p + Vector2(0, 3), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, BLOOD.darkened(0.3))
			draw_string(m.metal, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, BONE)
		top += fs * 2.0
	var tagt := _img("res://assets/title/tagline.png")
	if tagt != null:
		var tw0 := size.x * (0.62 if pt else 0.28)
		var th0 := tw0 * tagt.get_size().y / tagt.get_size().x
		draw_texture_rect(tagt, Rect2(cx - tw0 / 2, top - th0 * 0.05, tw0, th0), false)
		return
	var tag := "MY GRASS LOOKS DARKER"
	var tfs := 24 if pt else 20
	var tw: float = m.rocker.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, tfs).x
	var tr := Rect2(cx - tw / 2 - 26, top + 10, tw + 52, tfs + 18)
	draw_colored_polygon(PackedVector2Array([tr.position, Vector2(tr.end.x, tr.position.y), Vector2(tr.end.x - 12, tr.get_center().y), tr.end, Vector2(tr.position.x, tr.end.y), Vector2(tr.position.x + 12, tr.get_center().y)]), Color(BLOOD.darkened(0.25), 0.95))
	draw_line(tr.position + Vector2(14, 3), Vector2(tr.end.x - 14, tr.position.y + 3), Color(1, 1, 1, 0.2), 1.0)
	draw_string(m.rocker, Vector2(cx - tw / 2, tr.end.y - 11), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, tfs, BONE)

## The two doors: big forged plates with a hot edge.
func _doors() -> void:
	var pt := _pt()
	var W := size.x
	var H := size.y
	var bw := W - 96.0 if pt else W * 0.36
	var x := (W - bw) / 2 if pt else 64.0
	# Nero 23:21: "Story should be main option, and card runs should become duels right below. Gacha
	# should be a main option too, not a side, and the garden is tbd" (the garden waits in the dock).
	var y := H * 0.57 if pt else H * 0.465
	var h1 := 108.0 if pt else 86.0
	var h2 := 84.0 if pt else 68.0
	var gap := 16.0 if pt else 12.0
	_door(Rect2(x, y, bw, h1), "STORY", "The Skulled Ones, one garden at a time.", "story", true)
	_door(Rect2(x, y + h1 + gap, bw, h2), "DUELS", "Pick a band, plant cards, beat a rival garden.", "cards", false)
	_door(Rect2(x, y + h1 + h2 + gap * 2, bw, h2), "MERCH STAND", "Pull outfits, seeds and new species. Never paid.", "merch", false)

func _door(r: Rect2, label: String, sub: String, act: String, hot: bool) -> void:
	var down := press == act
	if down:
		r = r.grow(-3)
	var glow := 0.5 + 0.5 * sin(t * 2.4)
	if hot:
		for i in 4:
			var sb0 := StyleBoxFlat.new()
			sb0.bg_color = Color(EMBER, 0.05 + 0.04 * glow)
			sb0.set_corner_radius_all(18 + i * 4)
			draw_style_box(sb0, r.grow(4 + i * 5))
	var sb := StyleBoxFlat.new()
	sb.set_corner_radius_all(14)
	sb.shadow_color = Color(0, 0, 0, 0.6)
	sb.shadow_size = 14
	sb.shadow_offset = Vector2(0, 6)
	sb.bg_color = Color("#2a1a1e") if not hot else Color("#5a1f1a")
	sb.border_color = Color(GOLD, 0.9) if hot else Color("#8a7a80", 0.9)
	sb.set_border_width_all(2)
	draw_style_box(sb, r)
	# a lit metal face: lighter at the top
	var face := StyleBoxFlat.new()
	face.set_corner_radius_all(11)
	face.bg_color = Color(1, 0.85, 0.6, 0.16) if hot else Color(1, 1, 1, 0.07)
	draw_style_box(face, Rect2(r.position + Vector2(4, 4), Vector2(r.size.x - 8, r.size.y * 0.46)))
	for c in [Vector2(r.position.x + 18, r.get_center().y), Vector2(r.end.x - 18, r.get_center().y)]:
		draw_circle(c + Vector2(1, 1.5), 5, Color(0, 0, 0, 0.5))
		draw_circle(c, 5, Color(GOLD.darkened(0.3) if hot else Color("#8a7a80")))
		draw_circle(c - Vector2(1.5, 1.5), 2, Color(1, 1, 1, 0.6))
	var fs := int(r.size.y * (0.34 if hot else 0.36))
	var font: Font = m.metal
	var w: float = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var ly := r.position.y + r.size.y * (0.52 if sub != "" else 0.62)
	draw_string_outline(font, Vector2(r.get_center().x - w / 2, ly), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, 0.7))
	draw_string(font, Vector2(r.get_center().x - w / 2, ly), label, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, GOLD if hot else BONE)
	if sub != "":
		var sfs := 17 if _pt() else 15
		var sw: float = m.body.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, sfs).x
		draw_string(m.body, Vector2(r.get_center().x - sw / 2, r.end.y - r.size.y * 0.16), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, sfs, Color(BONE, 0.75))
	btns.append([r, act])

func _dock() -> void:
	var pt := _pt()
	# Nero 23:52: the Quiet Plot is cut to the Showcase (plot code kept; dev "Classic year" brings it back)
	var items := [["showcase", "Showcase", "res://assets/quiet/ui/icon_sow.png"], ["quiet", "Quiet Plot", "res://assets/quiet/ui/icon_sow.png"], ["shed", "Shed", "res://assets/quiet/ui/icon_shed.png"],
		["perfect", "Perfect Plant", "res://assets/quiet/ui/icon_sow.png"], ["settings", "Settings", "res://assets/quiet/ui/icon_settings.png"]]
	# Nero 18:55 (QA 1.0): the Shed minigames and Perfect Plant are hidden, not deleted. The dev
	# "Classic year: shown" switch brings their doors back for testing.
	if not m.save.get("dev_classic", false):
		items = items.filter(func(it): return not it[0] in ["shed", "perfect", "quiet"])
	var rad := 42.0 if pt else 34.0
	var y := size.y - (110.0 if pt else 70.0)
	var span := (size.x - 120.0) if pt else size.x * 0.36
	var x0 := 60.0 if pt else 64.0
	for i in items.size():
		var c := Vector2(x0 + span * (i + 0.5) / items.size(), y)
		var tex := _img(items[i][2])
		draw_circle(c + Vector2(0, 5), rad * 1.02, Color(0, 0, 0, 0.5))
		if tex != null:
			draw_texture_rect(tex, Rect2(c - Vector2(rad, rad) * 1.08, Vector2(rad, rad) * 2.16), false)
		else:
			draw_circle(c, rad, Color("#2a2228"))
			draw_arc(c, rad * 0.92, 0, TAU, 40, Color("#9a8a90"), 3.0)
			_shed_glyph(c, rad * 0.5)
		var fs := 17 if pt else 15
		var lw: float = m.rocker.get_string_size(items[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string_outline(m.rocker, Vector2(c.x - lw / 2, c.y + rad + 24), items[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.8))
		draw_string(m.rocker, Vector2(c.x - lw / 2, c.y + rad + 24), items[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, BONE)
		btns.append([Rect2(c - Vector2(rad, rad), Vector2(rad * 2, rad * 2 + 30)), items[i][0]])

## A little shed (until the art desk paints its medallion).
func _shed_glyph(c: Vector2, s: float) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(-s, -s * 0.1), c + Vector2(0, -s * 0.9), c + Vector2(s, -s * 0.1)]), BONE)
	draw_rect(Rect2(c + Vector2(-s * 0.75, -s * 0.1), Vector2(s * 1.5, s * 0.9)), BONE)
	draw_rect(Rect2(c + Vector2(-s * 0.22, s * 0.25), Vector2(s * 0.44, s * 0.55)), Color("#2a2228"))

func _gui_input(e: InputEvent) -> void:
	var pos := Vector2.ZERO
	var down := false
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		pos = e.position
		down = e.pressed
	elif e is InputEventScreenTouch:
		pos = e.position
		down = e.pressed
	else:
		return
	var hit := ""
	for b in btns:
		if b[0].has_point(pos):
			hit = b[1]
	if down:
		press = hit
		return
	var go := press
	press = ""
	if go == "" or go != hit:
		return
	accept_event()
	match go:
		"quiet":
			m.show_quiet()
		"showcase":
			m.show_showcase()
		"cards":
			m.show_cards()
		"story":
			m.show_story()
		"shed":
			m.show_shed()
		"merch":
			m._show_merch()
		"perfect":
			m._show_perfect()
		"settings":
			m.open_settings()
