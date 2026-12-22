extends Control
## Banner screen for the Jam Jars free gacha, with the pull ceremony. Built in code; each jar passes a look.
##
## Use:
##   var panel = preload("res://addons/jj_kit/jj_gacha_panel.gd").new()
##   panel.setup(gacha, settings, {"font": body, "title_font": metal}, {"mulch": "Mulch", "lumens": "Lumens"}, theme)
##   add_child(panel); panel.closed.connect(panel.queue_free)
## theme comes from jj_gacha_theme.gd (optional; without it the screen draws a plain look in code).
##
## Layout (1280x720): left rail (banners, wallet, Back), centre stage (banner scene with the title on its
## sign, strapline, pull buttons, slim odds row), right "The Fence" (collection cards on rails, Take buttons).
## The pull ceremony: Rummage, Toss, Stake, Unfurl, Legend showcase, Results. Every card shows its TRUE
## rarity from the moment it appears (no fake-outs). Skip always works. Reduced motion: fades only.

signal closed

const G := preload("res://addons/jj_kit/jj_gacha.gd")
const RAIL_W := 240.0
const FENCE_W := 380.0
const CARD := Vector2(100, 150)

var gacha
var settings
var style := {}
var names := {}
var look := {}
var current := ""

var _tabs: BoxContainer
var _wallet: VBoxContainer
var _stage: Control
var _banner_rect: TextureRect
var _title: Label
var _band: VBoxContainer
var _fence: GridContainer
var _overlay: Control
var _run := 0           # ceremony generation; Skip bumps it so old steps stop
var _last := {}         # last pull, for Again
var _cards: Array = []  # ceremony cards
var _results: Array = []
var _legend_pending := false
var _hold := false      # keeps the Fence and wallet still until the reveal is over (no spoilers)
var portrait := false   # phone held upright: rail on top, stage in the middle, the Fence below
var _rail: PanelContainer
var _lv: BoxContainer
var _rail_title: Label
var _fence_panel: PanelContainer
var _back_btn: Button
var _screen: Control = null   # a jar's own stand screen (look.screen), drawn instead of rail/stage/fence
const PT_RAIL_H := 136.0
const PT_FENCE_TOP := 0.66

## The stage's left edge (the rail sits left of it in landscape, above it in portrait).
func _sl() -> float:
	return 0.0 if portrait or _screen != null else RAIL_W

## Turn the phone layout on or off (the host calls this when the screen turns).
func set_portrait(on: bool) -> void:
	portrait = on
	if _stage == null:
		return
	if on:
		_stage.offset_left = 0; _stage.offset_right = 0
		_stage.anchor_bottom = PT_FENCE_TOP; _stage.offset_top = PT_RAIL_H; _stage.offset_bottom = 0
		_rail.anchor_right = 1.0; _rail.anchor_bottom = 0.0
		_rail.offset_right = 0; _rail.offset_bottom = PT_RAIL_H
		_fence_panel.anchor_left = 0.0; _fence_panel.anchor_top = PT_FENCE_TOP
		_fence_panel.offset_left = 0
		_fence.columns = 6
	else:
		_stage.offset_left = RAIL_W; _stage.offset_right = -FENCE_W
		_stage.anchor_bottom = 1.0; _stage.offset_top = 0; _stage.offset_bottom = 0
		_rail.anchor_right = 0.0; _rail.anchor_bottom = 1.0
		_rail.offset_right = RAIL_W; _rail.offset_bottom = 0
		_fence_panel.anchor_left = 1.0; _fence_panel.anchor_top = 0.0
		_fence_panel.offset_left = -FENCE_W
		_fence.columns = 3
	_lv.vertical = not on
	_tabs.vertical = not on
	_rail_title.visible = not on
	_back_btn.custom_minimum_size.x = 96.0 if on else 0.0
	_wallet.custom_minimum_size.x = 176.0 if on else 0.0
	if _screen != null:
		_stage.anchor_top = 0.0; _stage.anchor_bottom = 1.0
		_stage.offset_left = 0; _stage.offset_right = 0; _stage.offset_top = 0; _stage.offset_bottom = 0


func setup(g, s = null, st: Dictionary = {}, currency_names: Dictionary = {}, theme: Dictionary = {}) -> void:
	gacha = g
	settings = s
	look = theme
	var c: Dictionary = look.get("colors", {})
	style = {"ink": c.get("ink", Color("#1d1024")), "bone": c.get("bone", Color("#efe3d3")), "velvet": c.get("velvet", Color("#1c0d24")),
		"blood": c.get("blood", Color("#c2243b")), "spectre": c.get("spectre", Color("#f1d6ff")), "gold": c.get("gold", Color("#ff9a3c")),
		"font": null, "title_font": null, "accent_font": null}
	var f: Dictionary = look.get("fonts", {})
	style.title_font = f.get("title", null); style.font = f.get("body", null); style.accent_font = f.get("accent", null)
	style.merge(st, true)
	if style.accent_font == null:
		style.accent_font = style.title_font
	names = currency_names
	if gacha.banner_order.size() > 0:
		current = gacha.banner_order[0]


# --- Small builders ---------------------------------------------------------

func _fs(base: int) -> int:
	return settings.font_size(base) if settings != null else base


func _reduced() -> bool:
	return settings != null and settings.get_value("reduce_motion")


func _rcol(r: String) -> Color:
	return look.get("colors", {}).get("rarity", {}).get(r, G.RARITIES[r].color)


func _cname(c: String) -> String:
	return names.get(c, c.capitalize())


func _label(t: String, size := 16, kind := "body", col = null) -> Label:
	var l := Label.new()
	l.text = t
	var f = {"title": style.title_font, "accent": style.accent_font}.get(kind, style.font)
	if f != null:
		l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", _fs(size))
	l.add_theme_color_override("font_color", col if col != null else style.bone)
	return l


func _button(t: String, cb: Callable, primary := false, size := 16) -> Button:
	var b := Button.new()
	b.text = t
	var boxes: Dictionary = look.get("button_primary" if primary else "button", {})
	var f = style.title_font if primary else style.accent_font
	if f != null:
		b.add_theme_font_override("font", f)
	b.add_theme_font_size_override("font_size", _fs(size + (4 if primary else 0)))
	if boxes.get("normal") != null:
		for s in ["normal", "hover", "pressed", "disabled"]:
			b.add_theme_stylebox_override(s, boxes[s])
		b.add_theme_stylebox_override("focus", boxes.hover)
		b.add_theme_color_override("font_color", style.bone if primary else style.ink)
		b.add_theme_color_override("font_hover_color", style.bone if primary else style.ink)
		b.add_theme_color_override("font_pressed_color", style.spectre)
		b.add_theme_color_override("font_focus_color", style.bone if primary else style.ink)
		b.add_theme_color_override("font_disabled_color", Color(style.ink, 0.45))
		if primary:
			b.add_theme_color_override("font_outline_color", style.ink)
			b.add_theme_constant_override("outline_size", 4)
	b.pressed.connect(cb)
	return b


func _panel(kind: String) -> PanelContainer:
	var p := PanelContainer.new()
	var sb = look.get("panel_" + kind)
	if sb == null:
		sb = StyleBoxFlat.new()
		sb.bg_color = style.velvet.lightened(0.05) if kind == "dark" else style.bone
		sb.border_color = style.ink
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(6)
		sb.set_content_margin_all(14)
	p.add_theme_stylebox_override("panel", sb)
	return p


func _sigil(r: String, px := 22) -> Control:
	var tex = look.get("sigils", {}).get(r)
	if tex != null:
		var t := TextureRect.new()
		t.texture = tex
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.custom_minimum_size = Vector2(px, px)
		return t
	return _label(G.RARITIES[r].shape, px - 4, "body", _rcol(r))


func _clear(n: Node) -> void:
	for c in n.get_children():
		c.queue_free()


func _fill(tex: Texture2D) -> TextureRect:
	var t := TextureRect.new()
	t.texture = tex
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_SCALE
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t


## A card: the rarity art (or a plain coloured card) with the item name on the pennant.
func _card(r: String, name_txt: String, known: bool, sz: Vector2 = CARD, item_id: String = "") -> Control:
	var root := Control.new()
	root.custom_minimum_size = sz
	root.size = sz
	# Contrary Garden 15 Dec: a finished mini card (tools/gacha_thumbs.py) replaces the pennant
	var th: Texture2D = _item_thumb(item_id) if known else null
	if th != null:
		var tr0 := TextureRect.new()
		tr0.texture = th
		tr0.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr0.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr0.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		tr0.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(tr0)
		if name_txt != "":
			var nl0 := _label(name_txt, maxi(10, int(sz.y * 0.07)), "title", style.bone)
			nl0.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			nl0.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			nl0.add_theme_constant_override("outline_size", 6)
			nl0.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.05))
			nl0.position = Vector2(sz.x * 0.12, sz.y * 0.74)
			nl0.size = Vector2(sz.x * 0.8, sz.y * 0.22)
			nl0.mouse_filter = Control.MOUSE_FILTER_IGNORE
			root.add_child(nl0)
		return root
	var art: Texture2D = _item_art(item_id) if known else null
	var tex = look.get("cards" if known else "cards_unknown", {}).get(r)
	if tex != null:
		root.add_child(_fill(tex))
	else:
		var p := Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = _rcol(r) if known else style.velvet.lightened(0.08)
		sb.border_color = style.ink if known else _rcol(r)
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(8)
		p.add_theme_stylebox_override("panel", sb)
		p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(p)
		var sh := _label(G.RARITIES[r].shape if known else "?", int(sz.y * 0.16), "body", style.ink if known else _rcol(r))
		sh.position = Vector2(0, sz.y * 0.1)
		sh.size = Vector2(sz.x, sz.y * 0.22)
		sh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		root.add_child(sh)
	if art != null:
		# an item with its own picture (a jar's "art" key on the pool item), drawn on the card
		var tr := TextureRect.new()
		tr.texture = art
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		tr.position = Vector2(sz.x * 0.12, sz.y * 0.06)
		tr.size = Vector2(sz.x * 0.76, sz.y * 0.4)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(tr)
	if known and name_txt != "":
		var dark := r == "epic"
		var nl := _label(name_txt, maxi(10, int(sz.y * 0.075)), "title", style.bone if dark else style.ink)
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		nl.position = Vector2(sz.x * 0.17, sz.y * (0.5 if art != null else 0.37))
		nl.size = Vector2(sz.x * 0.66, sz.y * 0.3)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(nl)
	return root


var _thumb_cache := {}
## A finished mini card for an item: look.thumbs = folder (res://.../thumbs); <id>.png, or coin_<n>.png
## for coin items. null when the folder or the file is missing.
func _item_thumb(item_id: String) -> Texture2D:
	var dir := str(look.get("thumbs", "res://assets/merch/thumbs"))
	if item_id == "" or gacha == null or dir == "":
		return null
	if not _thumb_cache.has(item_id):
		var it: Dictionary = gacha.item(item_id)
		var p := "%s/%s.png" % [dir, ("coin_%d" % int(it.coins)) if int(it.get("coins", 0)) > 0 else item_id]
		_thumb_cache[item_id] = load(p) if ResourceLoader.exists(p) else null
	return _thumb_cache[item_id]


var _art_cache := {}
## An item's own picture: the pool item's "art" path (res://...), loaded once; null when it has none.
func _item_art(item_id: String) -> Texture2D:
	if item_id == "" or gacha == null:
		return null
	if not _art_cache.has(item_id):
		var path := str(gacha.item(item_id).get("art", ""))
		_art_cache[item_id] = load(path) if path != "" and ResourceLoader.exists(path) else null
	return _art_cache[item_id]


## The face-down card for the ceremony, with its TRUE rarity ribbon and sigil already showing.
func _card_back(r: String, sz: Vector2) -> Control:
	var root := Control.new()
	root.custom_minimum_size = sz
	root.size = sz
	var tex = look.get("card_back")
	if tex != null:
		root.add_child(_fill(tex))
	else:
		var p := ColorRect.new()
		p.color = style.velvet.lightened(0.1)
		p.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(p)
	var rib := ColorRect.new()
	rib.color = _rcol(r)
	rib.position = Vector2(sz.x * 0.08, sz.y * 0.81)
	rib.size = Vector2(sz.x * 0.84, sz.y * 0.11)
	rib.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(rib)
	var sg := _sigil(r, int(sz.y * 0.1))
	sg.position = Vector2(sz.x * 0.1, sz.y * 0.815)
	sg.size = Vector2(sz.y * 0.1, sz.y * 0.1)
	sg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(sg)
	var wl := _label(G.RARITIES[r].word.to_upper(), maxi(9, int(sz.y * 0.065)), "accent", style.ink if r != "epic" else style.bone)
	wl.position = Vector2(sz.x * 0.1 + sz.y * 0.12, sz.y * 0.815)
	wl.size = Vector2(sz.x * 0.6, sz.y * 0.1)
	wl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(wl)
	return root


func _new_tag(at: Vector2) -> ColorRect:
	var bg := ColorRect.new()
	bg.color = style.blood
	bg.size = Vector2(46, 22)
	bg.position = at
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tag := _label("NEW", 14, "title", style.bone)
	tag.position = Vector2(5, -1)
	bg.add_child(tag)
	return bg


# --- Layout -----------------------------------------------------------------

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = style.velvet
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Centre stage: banner scene over the top 60%, the band below it.
	_stage = Control.new()
	_stage.anchor_right = 1.0; _stage.anchor_bottom = 1.0
	_stage.offset_left = RAIL_W; _stage.offset_right = -FENCE_W
	_stage.clip_contents = true
	add_child(_stage)
	if look.get("banner") == null:
		var sky := ColorRect.new()
		sky.color = Color("#e9dcf2")
		sky.anchor_right = 1.0; sky.anchor_bottom = 0.6
		_stage.add_child(sky)
	_banner_rect = TextureRect.new()
	_banner_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_banner_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_banner_rect.anchor_right = 1.0; _banner_rect.anchor_bottom = 0.6
	_stage.add_child(_banner_rect)
	_title = _label("", 30, "title", style.ink)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.clip_text = true
	_stage.add_child(_title)
	_band = VBoxContainer.new()
	_band.anchor_top = 0.6; _band.anchor_right = 1.0; _band.anchor_bottom = 1.0
	_band.offset_left = 16; _band.offset_right = -16; _band.offset_top = 10; _band.offset_bottom = -10
	_band.add_theme_constant_override("separation", 8)
	_band.alignment = BoxContainer.ALIGNMENT_CENTER
	_stage.add_child(_band)
	_stage.resized.connect(_place_title)

	# Left rail.
	var rail := _panel("dark")
	_rail = rail
	rail.anchor_bottom = 1.0
	rail.offset_right = RAIL_W
	add_child(rail)
	var lv := BoxContainer.new()
	lv.vertical = true
	lv.add_theme_constant_override("separation", 10)
	rail.add_child(lv)
	_lv = lv
	_rail_title = _label("Banners", 26, "title", style.spectre)
	lv.add_child(_rail_title)
	_tabs = BoxContainer.new()
	_tabs.vertical = true
	_tabs.add_theme_constant_override("separation", 6)
	lv.add_child(_tabs)
	var gap := Control.new(); gap.custom_minimum_size.y = 10
	lv.add_child(gap)
	_wallet = VBoxContainer.new()
	_wallet.add_theme_constant_override("separation", 6)
	lv.add_child(_wallet)
	var sp := Control.new(); sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lv.add_child(sp)
	_back_btn = _button("Back", func(): closed.emit())
	lv.add_child(_back_btn)

	# Right: The Fence.
	var fence := _panel("paper")
	_fence_panel = fence
	fence.anchor_left = 1.0; fence.anchor_right = 1.0; fence.anchor_bottom = 1.0
	fence.offset_left = -FENCE_W
	add_child(fence)
	var fv := VBoxContainer.new()
	fence.add_child(fv)
	fv.add_child(_label("The Fence", 28, "title", style.ink))
	var fs := ScrollContainer.new()
	fs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	fs.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	fv.add_child(fs)
	_fence = GridContainer.new()
	_fence.columns = 3
	_fence.add_theme_constant_override("h_separation", 8)
	_fence.add_theme_constant_override("v_separation", 12)
	_fence.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fs.add_child(_fence)

	# A jar may bring its own stand screen (look.screen: a Control script with setup(panel) and
	# refresh()). The kit keeps the ceremony, results and odds overlays and all the rules.
	var scr = look.get("screen")
	if scr != null:
		_screen = scr.new()
		_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(_screen)
		_screen.setup(self)
		for n in [_rail, _fence_panel, _banner_rect, _title, _band]:
			n.visible = false
	gacha.changed.connect(_refresh)
	set_portrait(portrait)
	_select(current)


## Puts the banner title on the sign plank of the banner art (theme "sign", in 0..1 of the texture).
func _place_title() -> void:
	var tex = _banner_rect.texture
	var area := Vector2(_stage.size.x, _stage.size.y * 0.6)
	if tex == null:
		_title.position = Vector2(0, area.y * 0.35)
		_title.size = Vector2(area.x, 60)
	else:
		var ts: Vector2 = tex.get_size()
		var k := maxf(area.x / ts.x, area.y / ts.y)
		var off := (area - ts * k) * 0.5
		var r: Rect2 = look.get("sign", Rect2(0.4, 0.15, 0.3, 0.11))
		_title.position = off + Vector2(r.position.x * ts.x, r.position.y * ts.y) * k
		_title.size = Vector2(r.size.x * ts.x, r.size.y * ts.y) * k
	var f: Font = style.title_font if style.title_font != null else ThemeDB.fallback_font
	var s := _fs(34)
	while s > 12 and f.get_string_size(_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x > _title.size.x - 18:
		s -= 1
	s = mini(s, int(_title.size.y * 0.85))
	_title.add_theme_font_size_override("font_size", s)


func _select(banner_id: String) -> void:
	current = banner_id
	if gacha.take_ended_gag(banner_id):
		_show_gag()
	_refresh()


func _refresh() -> void:
	if _screen != null:
		if not _hold:
			_screen.refresh()
		return
	if _tabs == null or current == "" or _hold:
		return
	var b: Dictionary = gacha.banners[current]
	_banner_rect.texture = b.get("art", look.get("banner"))
	_title.text = String(b.title).to_upper()
	_place_title()
	_build_tabs()
	_build_wallet()
	_build_band()
	_build_fence()


func _build_tabs() -> void:
	_clear(_tabs)
	for id in gacha.banner_order:
		var b: Dictionary = gacha.banners[id]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.add_child(_card("legend" if id == current else "common", "", id == current, Vector2(30, 45)))
		var bt := _button(String(b.title) + ("  ✓" if gacha.complete(id) else ""), _select.bind(id), false, 13)
		bt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bt.clip_text = true
		row.add_child(bt)
		if portrait:
			row.custom_minimum_size.x = 200
		_tabs.add_child(row)


func _icon(kind: String) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(28, 28)
	var ink: Color = style.ink
	var glow: Color = style.gold
	var glass: Color = style.spectre
	c.draw.connect(func():
		if kind == "lumens":
			c.draw_circle(Vector2(14, 17), 11.0, Color(glow, 0.25))
			c.draw_rect(Rect2(6, 7, 16, 19), Color(glass, 0.35))
			c.draw_circle(Vector2(14, 17), 5.0, Color("#fff3b0"))
			c.draw_rect(Rect2(6, 7, 16, 19), ink, false, 2.0)
			c.draw_rect(Rect2(5, 3, 18, 5), ink)
		else:
			var sack := PackedVector2Array([Vector2(8, 10), Vector2(20, 10), Vector2(25, 26), Vector2(3, 26)])
			c.draw_colored_polygon(sack, Color("#8a5a44"))
			sack.append(Vector2(8, 10))
			c.draw_polyline(sack, ink, 2.0)
			c.draw_line(Vector2(9, 7), Vector2(19, 7), ink, 3.0)
			c.draw_circle(Vector2(10, 20), 1.6, Color("#5d8c4f"))
			c.draw_circle(Vector2(17, 22), 1.6, Color("#5d8c4f")))
	return c


func _build_wallet() -> void:
	_clear(_wallet)
	var seen := {}
	for id in gacha.banner_order:
		for c in gacha.currencies(id):
			if seen.has(c):
				continue
			seen[c] = true
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			row.add_child(_icon(c))
			row.add_child(_label(_cname(c), 16, "accent", style.spectre))
			var n := _label(str(gacha.balance(c)), 24, "title", style.bone)
			n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			row.add_child(n)
			_wallet.add_child(row)
	var notes: Array = []
	if gacha.wallet != null:
		notes.append("Lumens come only from your Artache wallet. This jar never hands them out.")
	if gacha.greenhouse:
		notes.append("Greenhouse open: everything is unlocked.")
	for t in notes:
		var l := _label(t, 12, "body", Color(style.spectre, 0.8))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_wallet.add_child(l)


func _build_band() -> void:
	_clear(_band)
	var b: Dictionary = gacha.banners[current]
	var strap := RichTextLabel.new()
	strap.bbcode_enabled = true
	strap.fit_content = true
	strap.scroll_active = false
	if style.accent_font != null:
		strap.add_theme_font_override("normal_font", style.accent_font)
	strap.add_theme_font_size_override("normal_font_size", _fs(17))
	strap.add_theme_color_override("default_color", style.bone)
	var extra := ""
	if gacha.highlight_state(current) == "highlighted":
		extra = "\nHighlighted now: %s (a shared spotlight, not a deadline)" % str(b.highlight.get("label", ""))
	# Nero 15 Dec 00:45: the "...if we were evil" gag was an old studio idea, dropped
	strap.text = "[center]This banner never leaves.%s[/center]" % extra
	_band.add_child(strap)
	var note := _label("Taking is always cheaper than pulling. Pulling is for the ceremony.", 15, "accent", Color(style.spectre, 0.85))
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_band.add_child(note)
	if not gacha.pulls_enabled:
		var off := _label("Pulling is switched off here. Everything can still be taken from the Fence.", 15, "body", style.bone)
		off.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_band.add_child(off)
	else:
		var cur: Array = gacha.currencies(current)
		for i in cur.size():
			var c: String = cur[i]
			var row := HBoxContainer.new()
			row.alignment = BoxContainer.ALIGNMENT_CENTER
			row.add_theme_constant_override("separation", 10)
			for n in [1, 10]:
				var price: int = gacha.pull_price(current, c, n)
				var label := ("PULL x%d  (%d %s)" % [n, price, _cname(c)]) if i == 0 else ("x%d for %d %s" % [n, price, _cname(c)])
				var btn := _button(label, _do_pull.bind(c, n), i == 0, 14 if i == 0 else 13)
				btn.custom_minimum_size = Vector2(190 if i == 0 else 150, 50 if i == 0 else 38)
				btn.disabled = not gacha.can_afford(c, price)
				row.add_child(btn)
			_band.add_child(row)
	# Slim odds row, always visible, plus the full sheet.
	var odds := HBoxContainer.new()
	odds.alignment = BoxContainer.ALIGNMENT_CENTER
	odds.add_theme_constant_override("separation", 12)
	for r in gacha.odds_table(current):
		var cell := HBoxContainer.new()
		cell.add_theme_constant_override("separation", 4)
		cell.add_child(_sigil(r.rarity, 22))
		cell.add_child(_label("%.2f%%" % r.percent, 15, "body", style.bone))
		odds.add_child(cell)
	var ob := _button("Odds", _show_odds, false, 12)
	ob.custom_minimum_size = Vector2(70, 32)
	odds.add_child(ob)
	_band.add_child(odds)


func _build_fence() -> void:
	_clear(_fence)
	var pool: Array = gacha.banners[current].pool.duplicate()
	pool.sort_custom(func(a, b): return G.RARITIES[a.rarity].order > G.RARITIES[b.rarity].order)
	for it in pool:
		var cell := VBoxContainer.new()
		cell.add_theme_constant_override("separation", 3)
		var rail := ColorRect.new()
		rail.color = Color("#8a5a44")
		rail.custom_minimum_size = Vector2(CARD.x, 5)
		cell.add_child(rail)
		var owned: bool = gacha.owns(it.id)
		var card := _card(it.rarity, it.name, owned, CARD, it.id)
		card.tooltip_text = "%s · %s%s" % [it.name if owned else "Not yours yet", G.RARITIES[it.rarity].word, ("\n" + it.blurb) if owned and it.has("blurb") else ""]
		cell.add_child(card)
		if gacha.owned.has(it.id):
			var o: Dictionary = gacha.owned[it.id]
			var sl := _label(gacha.seal(it.id) + (" ×%d" % o.count if o.count > 1 else ""), 13, "accent", style.ink)
			sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cell.add_child(sl)
		elif owned:
			var gl := _label("Greenhouse", 13, "accent", Color(style.ink, 0.6))
			gl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cell.add_child(gl)
		else:
			var tk := _label("Take it for", 12, "accent", style.ink)
			tk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cell.add_child(tk)
			for c in gacha.currencies(current):
				var price: int = gacha.take_price(it.id, c)
				var tb := _button("%d %s" % [price, _cname(c)], _do_take.bind(it.id, c), false, 12)
				tb.tooltip_text = "Take it directly, no chance involved"
				tb.custom_minimum_size = Vector2(CARD.x, 30)
				tb.clip_text = true
				tb.disabled = not gacha.can_afford(c, price)
				cell.add_child(tb)
		_fence.add_child(cell)


# --- Actions and overlays ---------------------------------------------------

func _do_pull(currency: String, n: int) -> void:
	_hold = true
	var res: Array = gacha.pull(current, currency, n)
	_hold = res.size() > 0
	if res.size() > 0:
		_last = {"currency": currency, "n": n}
		_ceremony(res)


func _do_take(item_id: String, currency: String) -> void:
	_hold = true
	var ok: bool = gacha.take(item_id, currency)
	_hold = ok
	if ok:
		_last = {}
		var it: Dictionary = gacha.item(item_id)
		_ceremony([{"id": item_id, "name": it.name, "rarity": it.rarity, "new": true}], true)


func _overlay_base(dim := 0.88) -> ColorRect:
	_close_overlay(false)
	var o := ColorRect.new()
	o.color = Color(style.velvet, dim)
	o.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	o.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(o)
	_overlay = o
	return o


func _close_overlay(release := true) -> void:
	_run += 1
	if _overlay != null:
		_overlay.queue_free()
		_overlay = null
	if _stage != null:
		_stage.position.x = _sl()
	if _hold and release:
		_hold = false
		_refresh()


func _centered_box(parent: Control) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	parent.add_child(box)
	return box


func _center(c: Control) -> CenterContainer:
	var cc := CenterContainer.new()
	cc.add_child(c)
	return cc


func _show_odds() -> void:
	var o := _overlay_base(0.7)
	var box := _centered_box(o)
	var p := _panel("dark")
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	v.add_child(_label("Odds, every pull", 26, "title", style.spectre))
	for r in gacha.odds_table(current):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		row.add_child(_sigil(r.rarity, 30))
		var w := _label("%s  %.2f%%" % [r.word, r.percent], 20, "accent", style.bone)
		w.custom_minimum_size.x = 170
		row.add_child(w)
		row.add_child(_label("%d item%s, %.2f%% each" % [r.items, "" if r.items == 1 else "s", r.each_percent], 16, "body", Color(style.bone, 0.85)))
		v.add_child(row)
	var pity: Dictionary = gacha.pity(current)
	for r in pity:
		var left: int = gacha.pity_left(current, r)
		var lw := "%s or better: at least one in every %d pulls on this banner. %s" % [G.RARITIES[r].word, int(pity[r]),
			("Next one within %d." % left) if gacha.pity_live(current, r) else "You own them all."]
		v.add_child(_label(lw, 16, "body", Color(style.bone, 0.9)))
	v.add_child(_label(("Guarantees never expire and never reset. " if not pity.is_empty() else "") + "No spark, no rate-ups. Ten pulls cost exactly ten times one.", 14, "body", Color(style.spectre, 0.85)))
	v.add_child(_center(_button("Close", _close_overlay)))
	box.add_child(_center(p))


# --- The ceremony (Contrary Garden calls it the Merch Toss) -----------------

func _wait(sec: float, run: int) -> bool:
	await get_tree().create_timer(sec).timeout
	return run == _run and is_inside_tree()


func _play(key: String) -> void:
	var s = look.get("sounds", {}).get(key)
	if s == null:
		return
	var p := AudioStreamPlayer.new()
	p.stream = s
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)


func _slots(n: int, area: Rect2, cs: Vector2) -> Array:
	var cols := mini(n, 5)
	var rows := int(ceil(n / 5.0))
	var gap := 18.0
	var w := cols * cs.x + (cols - 1) * gap
	var h := rows * cs.y + (rows - 1) * gap
	var o := area.position + (area.size - Vector2(w, h)) * 0.5
	var out: Array = []
	for i in n:
		out.append(o + Vector2((i % 5) * (cs.x + gap), int(i / 5) * (cs.y + gap)))
	return out


func _ceremony(results: Array, taken := false) -> void:
	_results = results
	_cards.clear()
	_legend_pending = false
	for r in results:
		if r.rarity == "legend" and r.new and not taken:
			_legend_pending = true
	# A jar may bring its own ceremony (look.ceremony = a Control script with setup(panel, results,
	# taken) and a `done` signal). It owns its own legend moment and Skip; reduced motion and
	# direct takes keep the kit's calm version.
	var custom = look.get("ceremony")
	if custom != null and not _reduced() and not taken:
		_legend_pending = false
		var co := _overlay_base(0.0)
		var crun := _run
		var cer: Control = custom.new()
		cer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		co.add_child(cer)
		cer.setup(self, results, taken)
		cer.done.connect(func(): _finish(crun))
		return
	var o := _overlay_base(0.0)
	var run := _run
	var skip := _button("Skip", _skip, false, 14)
	skip.position = Vector2(_sl() + _stage.size.x - 110, _stage.position.y + 14)
	skip.size = Vector2(96, 40)
	o.add_child(skip)
	var n := results.size()
	var cs := Vector2(116, 174) if n > 1 else Vector2(170, 255)
	var area := Rect2(Vector2(_sl(), _stage.position.y + 60), Vector2(_stage.size.x, _stage.size.y - 90))
	var slots := _slots(n, area, cs)
	var from := Vector2(_sl() + _stage.size.x * 0.5, _stage.position.y + _stage.size.y * 0.4) - cs * 0.5
	var calm := _reduced() or taken

	# 1. Rummage: the stall shakes, a puff of smoke, a grumble.
	if not calm:
		var lines: Array = look.get("lines", {}).get("rummage", ["Mine. Mine. ...Fine."])
		var said := _label(lines[gacha.pulls_total % lines.size()], 24, "accent", style.bone)
		said.position = Vector2(_sl() + 20, _stage.position.y + _stage.size.y * 0.6 + 10)
		said.size = Vector2(_stage.size.x - 40, 34)
		said.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		o.add_child(said)
		var tw := create_tween()
		for i in 8:
			tw.tween_property(_stage, "position:x", _sl() + (5.0 if i % 2 == 0 else -5.0), 0.08)
		tw.tween_property(_stage, "position:x", _sl(), 0.08)
		for i in 6:
			var puff := ColorRect.new()
			puff.color = Color(style.bone, 0.5)
			puff.size = Vector2(24, 24)
			puff.position = from + cs * 0.5 + Vector2(randf_range(-70, 70), randf_range(0, 40))
			puff.mouse_filter = Control.MOUSE_FILTER_IGNORE
			o.add_child(puff)
			var pt := create_tween().set_parallel()
			pt.tween_property(puff, "position:y", puff.position.y - 60, 0.8)
			pt.tween_property(puff, "modulate:a", 0.0, 0.8)
		if not await _wait(0.8, run):
			return
		said.queue_free()

	# 2. Toss and 3. Stake. The ribbon shows the true rarity from the first frame.
	create_tween().tween_property(o, "color:a", 0.86, 0.2 if calm else 0.4)
	_play("toss")
	for i in n:
		var c := _card_back(results[i].rarity, cs)
		c.mouse_filter = Control.MOUSE_FILTER_STOP
		c.gui_input.connect(_card_input.bind(i))
		o.add_child(c)
		_cards.append(c)
		var to: Vector2 = slots[i]
		if calm:
			c.position = to
			c.modulate.a = 0.0
			create_tween().tween_property(c, "modulate:a", 1.0, 0.25)
		else:
			c.position = from
			c.pivot_offset = cs * 0.5
			var apex: Vector2 = (from + to) * 0.5 + Vector2(0, -240)
			var tw := create_tween().set_parallel()
			var cw := weakref(c)   # a weak ref: the card can be freed by Skip or Back mid-flight
			tw.tween_method(func(t: float):
				var cc = cw.get_ref()
				if cc != null: cc.position = from.lerp(apex, t).lerp(apex.lerp(to, t), t), 0.0, 1.0, 0.6 + 0.02 * i).set_ease(Tween.EASE_OUT)
			tw.tween_property(c, "scale", Vector2.ONE, 0.6).from(Vector2(0.4, 0.4))
			tw.tween_property(c, "rotation", 0.0, 0.6).from(randf_range(-2.5, 2.5))
	if not await _wait(0.3 if calm else 0.62 + 0.02 * n, run):
		return
	if not calm:
		for i in _cards.size():
			var c: Control = _cards[i]
			c.position = slots[i]
			var st := create_tween()
			st.tween_property(c, "position:y", slots[i].y + 8, 0.07)
			st.tween_property(c, "position:y", slots[i].y, 0.1)
		if not await _wait(0.45, run):
			return

	# 4. Unfurl, 120 ms apart (or tap one).
	for i in n:
		_unfurl(i)
		if not await _wait(0.06 if calm else 0.12, run):
			return
	if not await _wait(0.8, run):
		return
	_finish(run)


func _card_input(e: InputEvent, i: int) -> void:
	if e is InputEventMouseButton and e.pressed:
		_unfurl(i)


func _open_card(i: int) -> Control:
	var old: Control = _cards[i]
	var r: Dictionary = _results[i]
	var c := _card(r.rarity, r.name, true, old.size, r.id)
	c.position = old.position
	c.set_meta("open", true)
	if r.new:
		c.add_child(_new_tag(Vector2(c.size.x - 50, -8)))
	old.get_parent().add_child(c)
	old.queue_free()
	_cards[i] = c
	return c


func _unfurl(i: int) -> void:
	if i >= _cards.size() or not is_instance_valid(_cards[i]) or _cards[i].has_meta("open"):
		return
	var r: Dictionary = _results[i]
	var c := _open_card(i)
	_play(r.rarity)
	if _reduced():
		c.modulate.a = 0.0
		create_tween().tween_property(c, "modulate:a", 1.0, 0.2)
		return
	c.pivot_offset = c.size * 0.5
	create_tween().tween_property(c, "scale:x", 1.0, 0.14).from(0.0)
	if r.rarity == "epic" or r.rarity == "legend":
		var ring := ColorRect.new()
		ring.color = Color(_rcol(r.rarity), 0.5)
		ring.size = c.size + Vector2(18, 18)
		ring.position = c.position - Vector2(9, 9)
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.get_parent().add_child(ring)
		c.get_parent().move_child(ring, c.get_index())
		create_tween().tween_property(ring, "modulate:a", 0.0, 0.7)
	if r.rarity == "legend":
		_flame_columns()


## Legend: two ember columns at the screen edges and a shake. No screen flash.
func _flame_columns() -> void:
	if _overlay == null or _reduced():
		return
	for side in [0, 1]:
		var grad := Gradient.new()
		grad.colors = PackedColorArray([Color(style.blood, 0.9), Color(style.gold, 0.7), Color(style.gold, 0.0)])
		grad.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
		var gt := GradientTexture2D.new()
		gt.gradient = grad
		gt.fill_from = Vector2(0, 1) if side == 0 else Vector2(1, 1)
		gt.fill_to = Vector2(1, 0.75) if side == 0 else Vector2(0, 0.75)
		var col := TextureRect.new()
		col.texture = gt
		col.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		col.stretch_mode = TextureRect.STRETCH_SCALE
		col.size = Vector2(90, _stage.size.y)
		col.position = Vector2(_sl() if side == 0 else _sl() + _stage.size.x - 90, _stage.position.y)
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.modulate.a = 0.0
		_overlay.add_child(col)
		var tw := create_tween()
		tw.tween_property(col, "modulate:a", 1.0, 0.15)
		tw.tween_property(col, "modulate:a", 0.55, 0.25)
		tw.tween_property(col, "modulate:a", 0.9, 0.25)
		tw.tween_property(col, "modulate:a", 0.0, 0.6)
	var o := _overlay
	var sh := create_tween()
	for i in 6:
		sh.tween_property(o, "position", Vector2(randf_range(-8, 8), randf_range(-8, 8)), 0.04)
	sh.tween_property(o, "position", Vector2.ZERO, 0.04)


func _skip() -> void:
	_run += 1
	if _overlay != null:
		_overlay.position = Vector2.ZERO
	_stage.position.x = _sl()
	for i in _cards.size():
		if is_instance_valid(_cards[i]) and not _cards[i].has_meta("open"):
			_open_card(i)
	_finish(_run)


## 5. Legend showcase (only for a Legend new to you; Skip stops here once), then 6. Results.
func _finish(run: int) -> void:
	if run != _run or _overlay == null:
		return
	if _legend_pending:
		_legend_pending = false
		_showcase()
		return
	_show_results()


func _showcase() -> void:
	var r: Dictionary = {}
	for x in _results:
		if x.rarity == "legend" and x.new:
			r = x
	var o := _overlay_base(0.92)
	var box := _centered_box(o)
	var card := _card("legend", r.name, true, Vector2(200, 300), r.id)
	box.add_child(_center(card))
	var line := _label(look.get("lines", {}).get("legend", "I didn't hoard it. It hoarded me."), 26, "accent", style.gold)
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(line)
	box.add_child(_center(_button("Continue", _show_results, true)))
	if not _reduced():
		card.pivot_offset = Vector2(100, 150)
		create_tween().tween_property(card, "scale", Vector2.ONE, 0.35).from(Vector2(0.6, 0.6)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_flame_columns()


func _show_results() -> void:
	var o := _overlay_base(0.9)
	_hold = false
	_refresh()
	var box := _centered_box(o)
	var head := _label("The haul" if _results.size() > 1 else "Yours", 32, "title", style.spectre)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(head)
	var grid := GridContainer.new()
	grid.columns = mini(_results.size(), 5)
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 22)
	for r in _results:
		var c := _card(r.rarity, r.name, true, Vector2(110, 165), r.id)
		if r.new:
			c.add_child(_new_tag(Vector2(62, -8)))
		else:
			var again := _label("again", 12, "accent", Color(style.bone, 0.8))
			again.position = Vector2(0, 166)
			again.size = Vector2(110, 16)
			again.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			c.add_child(again)
		grid.add_child(c)
	box.add_child(_center(grid))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 12)
	var done := _button("Done", _close_overlay, false, 16)
	done.custom_minimum_size = Vector2(120, 44)
	row.add_child(done)
	if not _last.is_empty():
		var price: int = gacha.pull_price(current, _last.currency, _last.n)
		var ag := _button("Again (%d %s)" % [price, _cname(_last.currency)], func(): _do_pull(_last.currency, _last.n), true, 14)
		ag.custom_minimum_size = Vector2(180, 48)
		ag.disabled = not gacha.can_afford(_last.currency, price)
		row.add_child(ag)
	box.add_child(row)
	done.grab_focus()


func _show_gag() -> void:
	var o := _overlay_base(0.9)
	var box := _centered_box(o)
	var a := _label("Banner has ended.", 40, "title", style.bone)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(a)
	# Nero 15 Dec 00:45: no "...if we were evil" line; the banner simply stays open
	var b := _label("It stays open for good.", 26, "accent", style.gold)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(b)
	box.add_child(_center(_button("Open it", _close_overlay, true)))
	if not _reduced():
		b.modulate.a = 0.0
		var bw := weakref(b)
		create_tween().tween_interval(1.0).finished.connect(func():
			var bb = bw.get_ref()
			if bb != null: bb.modulate.a = 1.0)
