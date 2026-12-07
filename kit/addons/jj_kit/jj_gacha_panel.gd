extends Control
## Banner screen for the Jam Jars free gacha. Built in code so each jar only passes a style.
##
## Use:
##   var panel = preload("res://addons/jj_kit/jj_gacha_panel.gd").new()
##   panel.setup(gacha, settings, {"font": my_font, "title_font": my_metal_font, "accent": Color(...)},
##               {"mulch": "Mulch", "lumens": "Lumens"})
##   add_child(panel); panel.closed.connect(func(): panel.queue_free())
## The reveal never teases: each card shows its true rarity the moment it appears.

signal closed

const G := preload("res://addons/jj_kit/jj_gacha.gd")

var gacha
var settings
var style := {}
var names := {}
var current := ""

var _tabs: VBoxContainer
var _wallet: Label
var _face: VBoxContainer
var _collection: VBoxContainer
var _overlay: Control


func setup(g, s = null, st: Dictionary = {}, currency_names: Dictionary = {}) -> void:
	gacha = g
	settings = s
	style = {"ink": Color("#2b2233"), "paper": Color("#f6efe9"), "panel": Color("#efe4f4"), "accent": Color("#c9a6dc"),
		"font": null, "title_font": null}
	style.merge(st, true)
	names = currency_names
	if gacha.banner_order.size() > 0:
		current = gacha.banner_order[0]


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = style.paper
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var root := HBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 16; root.offset_top = 16; root.offset_right = -16; root.offset_bottom = -16
	root.add_theme_constant_override("separation", 16)
	add_child(root)

	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 230
	left.add_theme_constant_override("separation", 8)
	root.add_child(left)
	left.add_child(_label("Banners", 22, true))
	_tabs = VBoxContainer.new()
	left.add_child(_tabs)
	_wallet = _label("", 15)
	_wallet.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	left.add_child(_wallet)
	var sp := Control.new(); sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(sp)
	var back := _button("Back", func(): closed.emit())
	left.add_child(back)

	var mid_scroll := ScrollContainer.new()
	mid_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_scroll.size_flags_stretch_ratio = 1.4
	mid_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(mid_scroll)
	_face = VBoxContainer.new()
	_face.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_face.add_theme_constant_override("separation", 10)
	mid_scroll.add_child(_face)

	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root.add_child(right)
	right.add_child(_label("Collection", 22, true))
	var rs := ScrollContainer.new()
	rs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rs.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(rs)
	_collection = VBoxContainer.new()
	_collection.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rs.add_child(_collection)

	gacha.changed.connect(_refresh)
	_select(current)


func _cname(c: String) -> String:
	return names.get(c, c.capitalize())


func _fs(base: int) -> int:
	return settings.font_size(base) if settings != null else base


func _reduced() -> bool:
	return settings != null and settings.get_value("reduce_motion")


func _label(t: String, size: int = 16, title := false, col = null) -> Label:
	var l := Label.new()
	l.text = t
	var f = style.title_font if title and style.title_font != null else style.font
	if f != null:
		l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", _fs(size))
	l.add_theme_color_override("font_color", col if col != null else style.ink)
	return l


func _button(t: String, cb: Callable, size: int = 16) -> Button:
	var b := Button.new()
	b.text = t
	if style.font != null:
		b.add_theme_font_override("font", style.font)
	b.add_theme_font_size_override("font_size", _fs(size))
	b.pressed.connect(cb)
	return b


func _clear(n: Node) -> void:
	for c in n.get_children():
		c.queue_free()


func _select(banner_id: String) -> void:
	current = banner_id
	if gacha.take_ended_gag(banner_id):
		_show_gag()
	_refresh()


func _refresh() -> void:
	if _tabs == null:
		return
	_clear(_tabs)
	for id in gacha.banner_order:
		var b: Dictionary = gacha.banners[id]
		var t := _button(("▶ " if id == current else "") + b.title + ("  ✓" if gacha.complete(id) else ""), _select.bind(id), 15)
		t.alignment = HORIZONTAL_ALIGNMENT_LEFT
		_tabs.add_child(t)
	var lines: Array = []
	var seen := {}
	for id in gacha.banner_order:
		for c in gacha.currencies(id):
			if not seen.has(c):
				seen[c] = true
				lines.append("%s: %d" % [_cname(c), gacha.balance(c)])
	if gacha.wallet != null:
		lines.append("(Lumens come only from your Artache wallet. This jar never gives them out.)")
	if gacha.greenhouse:
		lines.append("Greenhouse open: everything is unlocked.")
	_wallet.text = "\n".join(lines)
	_build_face()
	_build_collection()


func _build_face() -> void:
	_clear(_face)
	if current == "":
		return
	var b: Dictionary = gacha.banners[current]
	_face.add_child(_label(b.title, 34, true))
	var gag := RichTextLabel.new()
	gag.bbcode_enabled = true
	gag.fit_content = true
	gag.scroll_active = false
	gag.add_theme_font_size_override("normal_font_size", _fs(16))
	gag.add_theme_color_override("default_color", style.ink)
	gag.text = "[s]LIMITED TIME ONLY[/s]  ...if we were evil. This banner never leaves."
	_face.add_child(gag)
	if b.has("tagline"):
		var tl := _label(b.tagline, 16)
		tl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_face.add_child(tl)
	var hs: String = gacha.highlight_state(current)
	if hs == "highlighted":
		_face.add_child(_label("Highlighted now: " + str(b.highlight.get("label", "")) + " (a shared spotlight, not a deadline)", 14))
	elif hs == "ended":
		_face.add_child(_label("Highlight over. Still open, forever.", 14))

	_face.add_child(_label("Odds, every pull, no exceptions", 18, true))
	for row in gacha.odds_table(current):
		var col: Color = G.RARITIES[row.rarity].color.darkened(0.45)
		_face.add_child(_label("%s %s  %.2f%%   (%d item%s, %.2f%% each)" % [row.shape, row.word, row.percent, row.items,
			"" if row.items == 1 else "s", row.each_percent], 16, false, col))
	_face.add_child(_label("No pity, no spark, no rate-ups. Ten pulls cost exactly ten times one.", 14))

	if not gacha.pulls_enabled:
		_face.add_child(_label("Pulling is switched off here. Everything can still be taken directly.", 16))
	for c in (gacha.currencies(current) if gacha.pulls_enabled else []):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.add_child(_label("%s: %d a pull" % [_cname(c), gacha.pull_price(current, c)], 16))
		for n in [1, 10]:
			var price: int = gacha.pull_price(current, c, n)
			var btn := _button("Pull x%d (%d)" % [n, price], _do_pull.bind(c, n))
			btn.disabled = not gacha.can_afford(c, price)
			row.add_child(btn)
		_face.add_child(row)
	var note := _label("Want one thing? Take it from the collection. Taking is always cheaper than pulling for it. Pulling is for the ceremony.", 14)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_face.add_child(note)


func _build_collection() -> void:
	_clear(_collection)
	if current == "":
		return
	var pool: Array = gacha.banners[current].pool.duplicate()
	pool.sort_custom(func(a, b): return G.RARITIES[a.rarity].order > G.RARITIES[b.rarity].order)
	for it in pool:
		var r: Dictionary = G.RARITIES[it.rarity]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var owned: bool = gacha.owns(it.id)
		var name_txt: String = "%s %s" % [r.shape, it.name if owned else "???"]
		row.add_child(_label(name_txt, 16, false, r.color.darkened(0.45) if owned else Color(style.ink, 0.5)))
		var info: String = r.word
		if gacha.owned.has(it.id):
			info += "  ·  " + gacha.seal(it.id) + (" ×%d" % gacha.owned[it.id].count if gacha.owned[it.id].count > 1 else "")
		elif owned:
			info += "  ·  unlocked"
		var il := _label(info, 13)
		il.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(il)
		if not owned:
			for c in gacha.currencies(current):
				var price: int = gacha.take_price(it.id, c)
				var tb := _button("Take (%d %s)" % [price, _cname(c)], _do_take.bind(it.id, c), 13)
				tb.disabled = not gacha.can_afford(c, price)
				row.add_child(tb)
		_collection.add_child(row)


func _do_pull(currency: String, n: int) -> void:
	var res: Array = gacha.pull(current, currency, n)
	if res.size() > 0:
		_show_reveal(res)


func _do_take(item_id: String, currency: String) -> void:
	if gacha.take(item_id, currency):
		_show_reveal([{"id": item_id, "name": gacha.item(item_id).name, "rarity": gacha.item(item_id).rarity, "new": true}])


func _overlay_base() -> VBoxContainer:
	if _overlay != null:
		_overlay.queue_free()
	_overlay = ColorRect.new()
	(_overlay as ColorRect).color = Color(style.ink, 0.88)
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_overlay)
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	_overlay.add_child(box)
	return box


func _close_overlay() -> void:
	if _overlay != null:
		_overlay.queue_free()
		_overlay = null


## The ceremony: cards arrive one by one, rarity visible from the first frame.
func _show_reveal(results: Array) -> void:
	var box := _overlay_base()
	var grid := GridContainer.new()
	grid.columns = mini(results.size(), 5)
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	var wrap := CenterContainer.new()
	wrap.add_child(grid)
	box.add_child(wrap)
	var cards: Array = []
	for r in results:
		var rr: Dictionary = G.RARITIES[r.rarity]
		var card := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = rr.color
		sb.set_corner_radius_all(10)
		sb.set_content_margin_all(12)
		sb.border_color = style.ink
		sb.set_border_width_all(3 if r.rarity == "legend" else 1)
		card.add_theme_stylebox_override("panel", sb)
		card.custom_minimum_size = Vector2(170, 120)
		var v := VBoxContainer.new()
		v.add_child(_label(rr.shape + " " + rr.word, 14))
		var nl := _label(r.name, 20, true)
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(nl)
		v.add_child(_label("New arrival!" if r.new else "Again (kept in the count)", 13))
		card.add_child(v)
		grid.add_child(card)
		cards.append(card)
	var done := _button("Done", _close_overlay, 18)
	var dc := CenterContainer.new()
	dc.add_child(done)
	box.add_child(dc)
	done.grab_focus()
	if _reduced():
		return
	for i in cards.size():
		cards[i].modulate.a = 0.0
		var tw := create_tween()
		tw.tween_interval(0.18 * i)
		tw.tween_property(cards[i], "modulate:a", 1.0, 0.2)


func _show_gag() -> void:
	var box := _overlay_base()
	var a := _label("Banner has ended.", 36, true, style.paper)
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(a)
	var b := _label("...if we were evil!", 30, true, style.accent)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(b)
	var ok := _button("Open it", _close_overlay, 18)
	var cc := CenterContainer.new()
	cc.add_child(ok)
	box.add_child(cc)
	if not _reduced():
		b.modulate.a = 0.0
		create_tween().tween_interval(1.0).finished.connect(func(): if is_instance_valid(b): b.modulate.a = 1.0)
