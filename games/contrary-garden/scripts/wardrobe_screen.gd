extends Control
## Grimgor's Back-Room Wardrobe: pick what each species wears. Looks only: a skin never changes a
## number, and only your own plants wear one. Skins come from the Merch Stand's second banner
## (printed odds, no pity, "Take directly" works) or all at once with the greenhouse open.
## Hover any skin to try it on, owned or not; only owned skins can be worn.

const D := preload("res://scripts/data.gd")
const WardT := preload("res://scripts/skins.gd")

const INK := Color("#1d1024")
const BONE := Color("#efe3d3")
const EMBER := Color("#ff9a3c")
const MINT := Color("#bfe3c8")
const LILAC := Color("#c9a6dc")
const RARITY_COL := {"common": Color("#bfe3c8"), "rare": Color("#c9a6dc"), "epic": Color("#a77be8"), "legend": Color("#ff9a3c")}

var m
var species := ""
var hover_sp := -1
var hover_sk := -1
var msg := ""

func setup(main) -> void:
	m = main
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

func open() -> void:
	visible = true
	var sp := _species()
	if species == "" or not species in sp:
		species = sp[0] if not sp.is_empty() else "daisy"
	msg = ""
	queue_redraw()

func close() -> void:
	visible = false
	m.skin_preview = ""
	if m.screen == "play":
		m._refresh()

func _species() -> Array:
	return m._unlocked().filter(func(s): return D.SPECIES.has(s))

## None first, then the eleven.
func _skins() -> Array:
	var out: Array = [{"id": "", "name": "No skin", "rarity": "", "species": "", "blurb": "As the Gods of Death made it."}]
	out.append_array(WardT.BANNER.pool)
	for it in load("res://scripts/featured.gd").all_items():   # v0.14.4: featured outfits
		if it.get("skin", false):
			out.append(it)
	# story mode outfits (Nero 15:04: one place to set every skin)
	var SS = load("res://scripts/story/story_skins.gd")
	if SS != null:
		for id in SS.names():
			var d: Dictionary = SS.item(id)
			if not d.is_empty():
				out.append(d)
	# only what this species can wear (Nero 13:34: no long bland lists)
	return out.filter(func(it): return str(it.get("id", "")) == "" or str(it.get("species", "")) in ["", species])

## v0.10.5: portrait on phones (main.portrait): species chips on top, the plant, then the skins.
func _pt() -> bool:
	return m != null and m.portrait

func _stand() -> Vector2:
	return Vector2(360, 628) if _pt() else Vector2(510, 560)

func _sp_rect(i: int) -> Rect2:
	if _pt():
		return Rect2(24 + (i % 4) * 170, 200 + (i / 4) * 62, 162, 54)
	return Rect2(36 + (i % 2) * 150, 140 + (i / 2) * 64, 142, 56)

func _sk_rect(i: int) -> Rect2:
	if _pt():
		return Rect2(24 + (i % 2) * 340, 738 + (i / 2) * 74, 332, 68)
	return Rect2(720 + (i % 2) * 272, 132 + (i / 2) * 84, 262, 76)

func _back_rect() -> Rect2:
	if _pt():
		return Rect2(456, 1196, 240, 60)
	return Rect2(1080, 652, 150, 46)

func _merch_rect() -> Rect2:
	if _pt():
		return Rect2(24, 1196, 420, 60)
	return Rect2(800, 652, 260, 46)

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		var hs := -1
		var hk := -1
		for i in _species().size():
			if _sp_rect(i).has_point(e.position):
				hs = i
		var sk := _skins()
		for i in sk.size():
			if _sk_rect(i).has_point(e.position):
				hk = i
		if hs != hover_sp or hk != hover_sk:
			hover_sp = hs
			hover_sk = hk
			if hk == 0:
				m.skin_preview = "none"  # try on bare
			else:
				m.skin_preview = sk[hk].id if hk > 0 and WardT.fits(sk[hk].id, species) else ""
			queue_redraw()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if _back_rect().has_point(e.position):
			close()
			return
		if _merch_rect().has_point(e.position):
			close()
			if m.shed_root != null:
				m.shed_root.visible = false  # nothing stays live under the Merch Stand
			m._show_merch()
			return
		var sp := _species()
		for i in sp.size():
			if _sp_rect(i).has_point(e.position):
				species = sp[i]
				msg = ""
				m._sfx("chord")
				queue_redraw()
				return
		var sk := _skins()
		for i in sk.size():
			if _sk_rect(i).has_point(e.position):
				# a tap tries it on too (phones have no hover)
				hover_sk = i
				if i == 0:
					m.skin_preview = "none"
				else:
					m.skin_preview = sk[i].id if WardT.fits(sk[i].id, species) else ""
				_wear(sk[i].id)
				return
	accept_event()

func _unhandled_key_input(e: InputEvent) -> void:
	if not visible or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	get_viewport().set_input_as_handled()
	if e.keycode in [KEY_ESCAPE, KEY_W]:
		close()
	elif e.keycode in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
		var sp := _species()
		if sp.is_empty():
			return
		var i := sp.find(species)
		i = (i + (1 if e.keycode in [KEY_RIGHT, KEY_DOWN] else -1) + sp.size()) % sp.size()
		species = sp[i]
		queue_redraw()

func _wear(id: String) -> void:
	if id != "" and not WardT.fits(id, species):
		msg = "%s is for the %s only." % [WardT.item(id).name, D.SPECIES[WardT.item(id).species].common]
	elif id != "" and not m.gacha.owns(id):
		msg = "Not in your wardrobe yet. Grimgor keeps it at the Merch Stand, second banner."
	else:
		var skins: Dictionary = m.save.get("skins", {})
		skins[species] = id
		m.save["skins"] = skins
		m._write_save()
		msg = ("Your %s now wears %s." % [D.SPECIES[species].common, WardT.item(id).name]) if id != "" else "Skin off. The %s looks relieved, then disappointed." % D.SPECIES[species].common
		m._sfx("riff" if id != "" else "chord")
	queue_redraw()

func _process(_dt: float) -> void:
	if visible:
		queue_redraw()

func _draw() -> void:
	var pt := _pt()
	var ly := 186.0 if pt else 112.0
	for i in 20:
		var t := float(i) / 20
		draw_rect(Rect2(0, size.y * t, size.x, size.y / 20.0 + 1.0), Color("#2c1a3a").lerp(Color("#0d0712"), t))
	for i in int(size.x / 33.0) + 1:
		draw_colored_polygon(PackedVector2Array([Vector2(i * 33, ly), Vector2(i * 33 + 6, ly - 12), Vector2(i * 33 + 12, ly)]), Color("#160b1d"))
	draw_rect(Rect2(0, ly, size.x, 3), Color("#160b1d"))
	if pt:
		_text(Vector2(24, 52), "GRIMGOR'S", m.metal, 32, Color("#f1d6ff"))
		_text(Vector2(24, 96), "BACK-ROOM WARDROBE", m.metal, 44, Color("#f1d6ff"))
		_wrap(Vector2(24, 126), "Looks only: a skin never changes a number, and Neighbours' plants never wear yours. Tap a skin to try it on.", m.body, 15, Color(BONE, 0.85), 672)
	else:
		_text(Vector2(36, 66), "GRIMGOR'S BACK-ROOM WARDROBE", m.metal, 46, Color("#f1d6ff"))
		_text(Vector2(38, 94), "Looks only: a skin never changes a number, and Neighbours' plants never wear yours. Hover a skin to try it on.", m.body, 14, Color(BONE, 0.85))
	# species list
	var sp := _species()
	for i in sp.size():
		var r := _sp_rect(i)
		var on: bool = sp[i] == species
		draw_rect(r, Color(INK, 0.92))
		draw_rect(r, EMBER if on else (LILAC if hover_sp == i else Color(LILAC, 0.4)), false, 3.0 if on else 1.5)
		var worn: String = m.save.get("skins", {}).get(sp[i], "")
		_text(r.position + Vector2(10, 26), D.SPECIES[sp[i]].common.capitalize(), m.rocker, 17, Color("#f1d6ff") if on else BONE)
		_text(r.position + Vector2(10, 46), WardT.item(worn).name if worn != "" and m.gacha.owns(worn) else "-", m.body, 12, Color(MINT, 0.85))
	# the model, at its grandest
	var stand := _stand()
	draw_colored_polygon(_oval(stand + Vector2(0, 4), 150, 26), Color("#140b1a"))
	draw_colored_polygon(_oval(stand, 140, 22), Color("#3a2a44"))
	var c := {"type": "plant", "species": species, "form": "AF" if D.SPECIES[species].kind != "flower" else "BL", "graft": "", "scars": 2, "water": 1, "still": 3, "calm": 3}
	var keep = m.cv
	m.cv = self
	m._draw_plant(stand, c, 2.0 if pt else 2.5, 0.0 if m.reduce_motion else sin(m.t_total * 1.6) * 0.04)
	m.cv = keep
	_text(Vector2(stand.x, stand.y + 52), D.SPECIES[species].common.to_upper(), m.metal, 30, Color("#f1d6ff"), true)
	if m.skin_preview not in ["", "none"] and not m.gacha.owns(m.skin_preview):
		_text(Vector2(stand.x, stand.y + 80), "Trying on: %s (not yours yet)" % WardT.item(m.skin_preview).name, m.body, 14, Color(EMBER, 0.9), true)
	elif msg != "":
		_text(Vector2(stand.x, stand.y + 80), msg, m.body, 14, Color(MINT, 0.95), true)
	# skins
	var sk := _skins()
	var worn_now: String = m.save.get("skins", {}).get(species, "")
	for i in sk.size():
		var it: Dictionary = sk[i]
		var r := _sk_rect(i)
		var fits: bool = it.id == "" or WardT.fits(it.id, species)
		var owned: bool = it.id == "" or m.gacha.owns(it.id)
		var wearing: bool = it.id == worn_now or (it.id == "" and (worn_now == "" or not m.gacha.owns(worn_now)))
		var a := 1.0 if fits else 0.4
		draw_rect(r, Color(INK, 0.92 * a))
		var edge: Color = EMBER if wearing else (LILAC if hover_sk == i else Color(LILAC, 0.35))
		draw_rect(r, Color(edge, a), false, 3.0 if wearing else 1.5)
		if it.rarity != "":
			_sigil(r.position + Vector2(18, 22), it.rarity, a if owned else a * 0.45)
		_text(r.position + Vector2(36, 28), it.name, m.rocker, 17, Color(BONE if owned else Color("#8a7a92"), a))
		var tag := "WEARING" if wearing else ("" if owned else "not yet")
		if not fits:
			tag = D.SPECIES[it.species].common + " only"
		_text(r.end - Vector2(10, 52), tag, m.body, 11, Color(EMBER if wearing else LILAC, a), false, true)
		if pt:
			draw_multiline_string(m.body, r.position + Vector2(12, 48), it.blurb, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 22, 12, 1, Color(BONE, 0.7 * a))
		else:
			_wrap(r.position + Vector2(12, 46), it.blurb, m.body, 11, Color(BONE, 0.7 * a), r.size.x - 22)
	var mr := _merch_rect()
	draw_rect(mr, Color(INK, 0.9))
	draw_rect(mr, MINT, false, 2.0)
	_text(mr.get_center() + Vector2(0, 7), "Merch Stand (%d Mulch)" % m._mulch(), m.rocker, 17, MINT, true)
	var br := _back_rect()
	draw_rect(br, Color(INK, 0.9))
	draw_rect(br, LILAC, false, 2.0)
	_text(br.get_center() + Vector2(0, 7), "Back" if pt else "Back (Esc)", m.rocker, 18, BONE, true)

func _sigil(p: Vector2, rarity: String, a: float) -> void:
	var col: Color = Color(RARITY_COL.get(rarity, BONE), a)
	match rarity:
		"common":
			draw_circle(p, 7, col)
		"rare":
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -9), p + Vector2(8, 0), p + Vector2(0, 9), p + Vector2(-8, 0)]), col)
		"epic":
			draw_colored_polygon(PackedVector2Array([p + Vector2(0, -9), p + Vector2(9, 7), p + Vector2(-9, 7)]), col)
		_:
			var pts := PackedVector2Array()
			for k in 10:
				var r := 9.0 if k % 2 == 0 else 4.0
				pts.append(p + Vector2.from_angle(-PI / 2 + k * TAU / 10) * r)
			draw_colored_polygon(pts, col)

func _oval(c: Vector2, rx: float, ry: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in 24:
		var a := float(i) / 24 * TAU
		out.append(c + Vector2(cos(a) * rx, sin(a) * ry))
	return out

func _text(pos: Vector2, s: String, font: Font, fs: int, col: Color, center := false, right := false) -> void:
	if center:
		draw_string(font, Vector2(pos.x - 2000, pos.y), s, HORIZONTAL_ALIGNMENT_CENTER, 4000, fs, col)
	elif right:
		draw_string(font, Vector2(pos.x - 400, pos.y), s, HORIZONTAL_ALIGNMENT_RIGHT, 400, fs, col)
	else:
		draw_string(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _wrap(pos: Vector2, s: String, font: Font, fs: int, col: Color, width: float) -> void:
	draw_multiline_string(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, width, fs, 2, col)
