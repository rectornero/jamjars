extends Control
## The Showcase (Nero 14 Dec 23:52, card A "cut it to a showcase"): no tending. Every plant you can
## put in a duel deck stands on its own plinth, grouped by band, dressed by its wins: a duel won with
## a plant sown dresses its card (Final 2 wins, Titan 5, Colossus 10, God 20, as BattleScreen.LOOK_WINS).
## Tap a plant to see its look and what the next one needs; the Wardrobe and the Merch Stand are one
## tap away. The Quiet Plot code stays (hidden), and Settings still opens on its iron panel.

const B := preload("res://scripts/battle/battle_rules.gd")
const BS := preload("res://scripts/battle/battle_screen.gd")
const D := preload("res://scripts/data.gd")
const Forge := preload("res://scripts/ui/forge.gd")

const INK := Color("#140c18")
const BONE := Color("#efe3d3")
const GOLD := Color("#f1cd72")
const LILAC := Color("#c9a6dc")
const TYPE_COL := D.BAND_COL
const TIER_NAME := ["", "", "FINAL", "TITAN", "COLOSSUS", "GOD"]
const BANDS := ["doom", "pit", "epic", "grim"]
## 15 Dec polish: the Showcase is a card binder in the battle card's frame v2 look (gold frame from
## Final, Titan/Colossus art, God CG), not plinths with the old cartoon models. false = plinths.
static var CARD_TILES := true
static var FORGED := true
var ROW_H: float:
	get:
		if CARD_TILES:
			return (_tile_w() + 10.0) * 668.0 / 452.0 + 34.0
		return 212.0
## UI/UX pass 21 Dec: on a landscape window the binder spreads out (a band in one row) instead of a
## 720-unit phone column with four cards a row.
func _cw() -> float:
	return minf(size.x, 720.0) if size.x <= 900.0 else minf(size.x - 80.0, 1500.0)
func _cols() -> int:
	return 4 if size.x <= 900.0 else clampi(int((_cw() - 32.0) / 172.0), 4, 8)
func _tile_w() -> float:
	return (_cw() - 32.0) / _cols() - 10.0

var m
var tex := {}
var btns: Array = []
var sel := ""
var scroll := 0.0
var press_y := -1.0
var press_scroll := 0.0
var moved := false
var t := 0.0

func setup(main) -> void:
	m = main
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

func open() -> void:
	visible = true
	sel = ""
	scroll = 0.0
	queue_redraw()

func close() -> void:
	visible = false
	m._show_title()

func _tex(rel: String) -> Texture2D:
	if not tex.has(rel):
		var p := "res://assets/" + rel
		tex[rel] = load(p) if ResourceLoader.exists(p) else null
	return tex[rel]

## band -> species you can sow in that band's duel deck (and own)
func bands() -> Dictionary:
	var out := {}
	for band in BANDS:
		var sps: Array = []
		for id in B.DUEL_DECKS.get(band, []):
			var cd: Dictionary = B.card(str(id))
			# Nero 23:54 "collecting: yes": plants you don't own yet stand as dark silhouettes
			if cd.has("species") and not str(cd.species) in sps:
				sps.append(str(cd.species))
		out[band] = sps
	return out

func _owned(sp: String) -> bool:
	return not B.SWAP.has(sp) or sp in m.save.get("unlocked", []) or m.save.get("greenhouse", false)

func wins(sp: String) -> int:
	return int(m.save.get("card_wins", {}).get(sp, 0))

## The look a plant wears: its wins, or the best Quiet Plot tier from before the plot was cut.
func tier(sp: String) -> int:
	var tt: int = BS.look_tier(wins(sp))
	var q: Dictionary = m.save.get("quiet", {})
	for k in q.get("seen", {}):
		var bits := str(k).split(":")
		if bits.size() == 2 and bits[0] == sp and bits[1].begins_with("L") and bits[1].substr(1).is_valid_int():
			tt = maxi(tt, int(bits[1].substr(1)))
	if q.get("stats", {}).get("finals", {}).has(sp):
		tt = maxi(tt, 2)
	for k in BS.DEV_GTIER:
		if k == sp:
			tt = int(BS.DEV_GTIER[k])
	return tt

func _figure(sp: String, tt: int) -> Texture2D:
	var s2: String = BS.SP_STAND_IN.get(sp, sp) if _tex("models/%s_BF.png" % sp) == null and _tex("models/flowers_%s_BL.png" % sp) == null else sp
	if tt >= 3:
		var g := _tex("quiet/tiers/%s_t%d.png" % [sp, tt])
		if g != null:
			return g
	if B.is_flower(s2):
		return _tex("models/flowers_%s_BL.png" % s2)
	var f := _tex("models/%s_BF.png" % s2)
	return f if f != null else _tex("models/%s_B.png" % s2)

func _process(dt: float) -> void:
	if visible:
		t += dt
		queue_redraw()

func _t(p: Vector2, s: String, f: Font, fs: int, col: Color, center := true) -> void:
	var w: float = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var x := p.x - w / 2.0 if center else p.x
	draw_string_outline(f, Vector2(x, p.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.8))
	draw_string(f, Vector2(x, p.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _fit(s: String, f: Font, fs: int, w: float) -> int:
	while fs > 10 and f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w:
		fs -= 1
	return fs

func _panel(r: Rect2, col: Color, a := 0.92, rad := 14) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.04, 0.08, a)
	sb.border_color = col
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(rad)
	draw_style_box(sb, r)

func _content_h() -> float:
	var h := 190.0
	var bb := bands()
	for band in BANDS:
		h += 56.0 + ceilf(bb[band].size() / float(_cols())) * ROW_H
	return h + 120.0

func _draw() -> void:
	btns.clear()
	var W := size.x
	var H := size.y
	draw_rect(Rect2(Vector2.ZERO, size), INK)
	var bg := _tex("battle/field/field_back.jpg")
	if bg != null:
		var bs := bg.get_size()
		var k: float = maxf(W / bs.x, H / bs.y)
		draw_texture_rect(bg, Rect2((size - bs * k) / 2.0, bs * k), false, Color(0.42, 0.36, 0.46))
	var cw := _cw()
	var nc := _cols()
	var x0 := (W - cw) / 2.0
	var y := 150.0 - scroll
	var bb := bands()
	for band in BANDS:
		var col: Color = TYPE_COL[band]
		_t(Vector2(x0 + 24, y + 34), str(B.ARCHETYPES[band].name).to_upper() + " BAND", m.metal, 28, col, false)
		y += 56.0
		var sps: Array = bb[band]
		for i in sps.size():
			var r := Rect2(x0 + 16 + (i % nc) * (cw - 32) / nc, y + (i / nc) * ROW_H, (cw - 32) / nc - 10, ROW_H - 12.0)
			if CARD_TILES:
				_card_tile(r, str(sps[i]), col)
			else:
				_plinth(r, str(sps[i]), col)
		y += ceilf(sps.size() / float(nc)) * ROW_H
	# header on top of the scrolled plinths
	draw_rect(Rect2(0, 0, W, 132), Color(INK, 0.94))
	_t(Vector2(W / 2.0, 58), "SHOWCASE", m.metal, 46, GOLD)
	var own := 0
	var all_sp := {}
	for band in BANDS:
		for sp in bb[band]:
			all_sp[sp] = true
	for sp in all_sp:
		if _owned(sp):
			own += 1
	_t(Vector2(W / 2.0, 96), "%d / %d plants  ·  win duels with a plant to dress its card" % [own, all_sp.size()], m.body, 19, Color(BONE, 0.85))
	draw_line(Vector2(0, 132), Vector2(W, 132), Color(GOLD, 0.5), 2.0)
	# bottom bar
	var by := H - 86.0
	draw_rect(Rect2(0, by - 10, W, 96), Color(INK, 0.94))
	var bk := Rect2(x0 + cw - 220, by, 200, 64)
	var ms := Rect2(x0 + 20, by, 300, 64)
	if FORGED:
		# UI/UX pass 21 Dec: forged buttons (were flat outlined boxes)
		Forge.button(self, bk, "BACK", m.metal, Color("#4a3a52"), 28)
		Forge.button(self, ms, "MERCH STAND", m.metal, Color("#8f1d24"), 28, true)
	else:
		_panel(bk, LILAC)
		_t(bk.get_center() + Vector2(0, 9), "BACK", m.rocker, 26, BONE)
		_panel(ms, GOLD)
		_t(ms.get_center() + Vector2(0, 9), "MERCH STAND", m.rocker, 26, GOLD)
	btns.append([bk, "back"])
	btns.append([ms, "merch"])
	if sel != "":
		_detail(sel)

## One collected card: its art in the frame v2 window, the band crest in the top socket, name and wins under it.
func _card_tile(r: Rect2, sp: String, col: Color) -> void:
	var cw := r.size.x
	var ch := cw * 668.0 / 452.0
	var cr := Rect2(r.position.x, r.position.y, cw, ch)
	var own := _owned(sp)
	var tt := tier(sp) if own else 0
	if tt >= 5:
		var gl := StyleBoxFlat.new()
		gl.bg_color = Color(0, 0, 0, 0)
		gl.set_corner_radius_all(10)
		gl.shadow_color = Color(GOLD, 0.35 + 0.25 * sin(t * 3.0))
		gl.shadow_size = 12
		draw_style_box(gl, cr.grow(-4))
	var win := Rect2(cr.position + Vector2(cw * 76.0 / 452.0, ch * 58.0 / 668.0), Vector2(cw * 349.0 / 452.0, ch * 580.0 / 668.0))
	draw_rect(win, Color(0.08, 0.05, 0.09))
	var art: Texture2D = null
	if tt >= 5:
		art = _tex("quiet/tiers/%s_t5_cg.png" % sp)
		if art == null:
			art = _tex("quiet/tiers/%s_t5_cg.jpg" % sp)
	if art == null:
		art = _tex("merch/cards/%s.jpg" % sp)
	if art != null:
		var ts := art.get_size()
		var want := win.size.x / win.size.y
		var src := Rect2(Vector2.ZERO, ts)
		if ts.x / ts.y > want:
			src = Rect2((ts.x - ts.y * want) / 2.0, 0, ts.y * want, ts.y)
		else:
			src = Rect2(0, 0, ts.x, ts.x / want)
		var tint := Color(1, 1, 1)
		if not own:
			tint = Color(0.06, 0.04, 0.08)
		elif tt >= 3 and tt < 5:
			tint = Color(0.45, 0.4, 0.5)
		draw_texture_rect_region(art, win, src, tint)
	if own and tt >= 3 and tt < 5:
		var cut := _tex("quiet/tiers/%s_t%d.png" % [sp, tt])
		if cut != null:
			var cs := cut.get_size()
			var k := minf(win.size.x / cs.x, win.size.y / cs.y) * 1.05
			var d := cs * k
			draw_texture_rect(cut, Rect2(Vector2(win.get_center().x - d.x / 2.0, win.end.y - d.y), d), false)
	var fr := _tex("battle/cards_ui/%s.png" % ("frame_v2_gold" if tt >= 2 else "frame_v2"))
	if fr != null:
		draw_texture_rect(fr, cr, false, Color(1, 1, 1) if own else Color(0.55, 0.5, 0.6))
	var sc := cr.position + Vector2(cw * 245.0 / 452.0, ch * 36.0 / 668.0)
	var sr := cw * 23.0 / 452.0
	draw_circle(sc, sr, Color(0.05, 0.03, 0.05))
	var ty := str(D.SPECIES[sp].type) if D.SPECIES.has(sp) else ""
	var crest := _tex("battle/cards_ui/badge_%s.png" % ty) if ty != "" else null
	if crest != null and own:
		draw_texture_rect(crest, Rect2(sc - Vector2(sr, sr), Vector2(sr, sr) * 2.0), false)
	if not own:
		_t(Vector2(win.get_center().x, win.get_center().y + 12), "?", m.metal, 44, Color(BONE, 0.35))
	var nm: String = str(D.SPECIES[sp].common).to_upper() if D.SPECIES.has(sp) else sp.to_upper()
	var on := tt >= 2
	var ly := cr.end.y + 18.0
	if not own:
		_t(Vector2(r.get_center().x, ly), "???", m.rocker, 16, Color(BONE, 0.5))
		_t(Vector2(r.get_center().x, ly + 20), "MERCH STAND", m.body, 13, Color(GOLD, 0.6))
		btns.append([r, "sp:" + sp])
		return
	_t(Vector2(r.get_center().x, ly), nm, m.rocker, _fit(nm, m.rocker, 16, r.size.x - 6), GOLD if on else BONE)
	var w := wins(sp)
	var nxt := ""
	for i in range(2, BS.LOOK_WINS.size()):
		if tt < i:
			nxt = "%d / %d WINS" % [w, BS.LOOK_WINS[i]]
			break
	var lbl: String = TIER_NAME[tt] if tt >= 2 else nxt
	if tt >= 2 and tt < 5:
		lbl = TIER_NAME[tt] + "  " + nxt
	_t(Vector2(r.get_center().x, ly + 20), lbl, m.body, _fit(lbl, m.body, 13, r.size.x - 6), GOLD if on else Color(BONE, 0.7))
	btns.append([r, "sp:" + sp])

func _plinth(r: Rect2, sp: String, col: Color) -> void:
	if not _owned(sp):
		_panel(r, Color(col, 0.3), 0.7)
		var fl := _figure(sp, 0)
		var base0 := Rect2(r.position.x + 14, r.end.y - 70, r.size.x - 28, 14)
		draw_rect(base0, Color(0.1, 0.08, 0.12, 0.9))
		if fl != null:
			var fs0 := fl.get_size()
			var k0: float = minf((r.size.x - 8) / fs0.x, (r.size.y - 70) / fs0.y) * 1.25
			var d0 := fs0 * k0
			draw_texture_rect(fl, Rect2(Vector2(r.get_center().x - d0.x / 2.0, base0.position.y + 6 - d0.y), d0), false, Color(0.05, 0.03, 0.07, 0.92))
		_t(Vector2(r.get_center().x, r.end.y - 36), "???", m.rocker, 18, Color(BONE, 0.5))
		_t(Vector2(r.get_center().x, r.end.y - 12), "MERCH STAND", m.body, 13, Color(GOLD, 0.6))
		btns.append([r, "sp:" + sp])
		return
	var tt := tier(sp)
	var on := tt >= 2
	_panel(r, Color(GOLD, 0.9) if on else Color(col, 0.55), 0.82)
	if tt >= 5:
		var gl := StyleBoxFlat.new()
		gl.bg_color = Color(0, 0, 0, 0)
		gl.set_corner_radius_all(14)
		gl.shadow_color = Color(GOLD, 0.35 + 0.25 * sin(t * 3.0))
		gl.shadow_size = 14
		draw_style_box(gl, r)
	# plinth top
	var base := Rect2(r.position.x + 14, r.end.y - 70, r.size.x - 28, 14)
	draw_rect(base, Color(col.darkened(0.5), 0.9))
	draw_rect(Rect2(base.position.x - 6, base.end.y, base.size.x + 12, 8), Color(col.darkened(0.7), 0.9))
	var f := _figure(sp, tt)
	if f != null:
		var fs := f.get_size()
		var k: float = minf((r.size.x - 8) / fs.x, (r.size.y - 70) / fs.y) * (1.0 if tt >= 3 else 1.25)
		var dsz := fs * k
		var bob := sin(t * 2.0 + float(sp.hash() % 7)) * 2.0
		draw_texture_rect(f, Rect2(Vector2(r.get_center().x - dsz.x / 2.0, base.position.y + 6 - dsz.y + bob), dsz), false)
	var nm: String = str(D.SPECIES[sp].common).to_upper() if D.SPECIES.has(sp) else sp.to_upper()
	_t(Vector2(r.get_center().x, r.end.y - 36), nm, m.rocker, _fit(nm, m.rocker, 17, r.size.x - 10), GOLD if on else BONE)
	var w := wins(sp)
	var nxt := ""
	for i in range(2, BS.LOOK_WINS.size()):
		if tt < i:
			nxt = "%d / %d WINS" % [w, BS.LOOK_WINS[i]]
			break
	var lbl: String = TIER_NAME[tt] if tt >= 2 else nxt
	if tt >= 2 and tt < 5:
		lbl = TIER_NAME[tt] + "  " + nxt
	_t(Vector2(r.get_center().x, r.end.y - 12), lbl, m.body, _fit(lbl, m.body, 14, r.size.x - 8), GOLD if on else Color(BONE, 0.7))
	btns.append([r, "sp:" + sp])

func _detail(sp: String) -> void:
	var W := size.x
	draw_rect(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.72))
	if not _owned(sp):
		var pr0 := Rect2((W - minf(W - 40, 560.0)) / 2.0, size.y * 0.32, minf(W - 40, 560.0), 260)
		_panel(pr0, LILAC, 0.97, 18)
		_t(Vector2(pr0.get_center().x, pr0.position.y + 70), "NOT IN YOUR COLLECTION", m.metal, 30, GOLD)
		_t(Vector2(pr0.get_center().x, pr0.position.y + 118), "A new card from the Merch Stand banners.", m.body, 19, BONE)
		var cr0 := Rect2(pr0.get_center().x - 110, pr0.end.y - 86, 220, 62)
		_panel(cr0, GOLD)
		_t(cr0.get_center() + Vector2(0, 8), "CLOSE", m.rocker, 24, GOLD)
		btns.append([cr0, "close"])
		btns.append([Rect2(Vector2.ZERO, size), "close_bg"])
		return
	var pw := minf(W - 40, 640.0)
	var pr := Rect2((W - pw) / 2.0, 170, pw, size.y - 300)
	var tt := tier(sp)
	_panel(pr, GOLD if tt >= 2 else LILAC, 0.97, 18)
	var art: Texture2D = null
	if tt >= 5:
		art = _tex("quiet/tiers/%s_t5_cg.png" % sp)
		if art == null:
			art = _tex("quiet/tiers/%s_t5_cg.jpg" % sp)
	if art == null and tt >= 3:
		art = _tex("quiet/tiers/%s_t%d.png" % [sp, tt])
	if art == null:
		art = _tex("merch/cards/%s.jpg" % sp)
	if art == null:
		art = _figure(sp, tt)
	var ar := Rect2(pr.position + Vector2(30, 30), Vector2(pr.size.x - 60, pr.size.y - 260))
	if art != null:
		var s2 := art.get_size()
		var k: float = minf(ar.size.x / s2.x, ar.size.y / s2.y)
		var dsz := s2 * k
		draw_texture_rect(art, Rect2(ar.get_center() - dsz / 2.0, dsz), false)
	var nm: String = str(D.SPECIES[sp].common).to_upper() if D.SPECIES.has(sp) else sp.to_upper()
	var ty := ar.end.y + 52
	_t(Vector2(pr.get_center().x, ty), nm, m.metal, 40, GOLD)
	var w := wins(sp)
	var line: String = "No look yet" if tt < 2 else "Card look: " + TIER_NAME[tt].capitalize()
	_t(Vector2(pr.get_center().x, ty + 40), line, m.rocker, 22, BONE)
	var nxt := "Every look is unlocked."
	for i in range(2, BS.LOOK_WINS.size()):
		if tt < i:
			nxt = "%d more duel wins with it sown for %s" % [maxi(1, BS.LOOK_WINS[i] - w), TIER_NAME[i].capitalize()]
			break
	_t(Vector2(pr.get_center().x, ty + 74), nxt, m.body, 19, Color(BONE, 0.8))
	var wr := Rect2(pr.position.x + 30, pr.end.y - 90, (pr.size.x - 80) / 2.0, 62)
	var cr := Rect2(wr.end.x + 20, wr.position.y, wr.size.x, 62)
	_panel(wr, LILAC)
	_t(wr.get_center() + Vector2(0, 8), "WARDROBE", m.rocker, 24, BONE)
	_panel(cr, GOLD)
	_t(cr.get_center() + Vector2(0, 8), "CLOSE", m.rocker, 24, GOLD)
	btns.append([wr, "ward"])
	btns.append([cr, "close"])
	btns.append([Rect2(Vector2.ZERO, size), "close_bg"])

func _gui_input(e: InputEvent) -> void:
	var pos := Vector2.ZERO
	var down := false
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_WHEEL_DOWN and e.pressed:
			_scroll_by(80.0)
			return
		if e.button_index == MOUSE_BUTTON_WHEEL_UP and e.pressed:
			_scroll_by(-80.0)
			return
		if e.button_index != MOUSE_BUTTON_LEFT:
			return
		pos = e.position
		down = e.pressed
	elif e is InputEventScreenTouch:
		pos = e.position
		down = e.pressed
	elif (e is InputEventMouseMotion or e is InputEventScreenDrag) and press_y >= 0.0 and sel == "":
		var dy: float = e.position.y - press_y
		if absf(dy) > 12.0:
			moved = true
		scroll = clampf(press_scroll - dy, 0.0, maxf(0.0, _content_h() - size.y))
		queue_redraw()
		return
	else:
		return
	accept_event()
	if down:
		press_y = pos.y
		press_scroll = scroll
		moved = false
		return
	press_y = -1.0
	if moved:
		return
	var hit := ""
	# the detail panel's buttons sit on top: last added wins
	for i in range(btns.size() - 1, -1, -1):
		if btns[i][0].has_point(pos):
			hit = btns[i][1]
			break
	if sel != "":
		if hit == "ward":
			var ward_sp := sel
			sel = ""
			if m.has_method("show_wardrobe_for"):
				m.show_wardrobe_for(ward_sp)
		elif hit in ["close", "close_bg"]:
			sel = ""
		queue_redraw()
		return
	if hit == "back":
		close()
	elif hit == "merch":
		visible = false
		m._show_merch()
	elif hit.begins_with("sp:"):
		sel = hit.substr(3)
		m._sfx("chord")
	queue_redraw()

func _scroll_by(d: float) -> void:
	scroll = clampf(scroll + d, 0.0, maxf(0.0, _content_h() - size.y))
	queue_redraw()
