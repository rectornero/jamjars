extends Control
## Deck builder (Nero 15 Dec 00:02 "remember the deck builder", 00:03 "allow lending three cards
## from other factions"). One deck per band, saved in save.decks[band]: 16 to 20 cards, at most 2
## copies of a card, at most 3 cards borrowed from the other bands. New cards from pulls join their
## band's pool once owned (unowned ones show locked). RESET brings back the band's starter deck.
## Starter and rival decks never borrow (Nero 19:31): only a deck you build can.

const B := preload("res://scripts/battle/battle_rules.gd")
const D := preload("res://scripts/data.gd")
const BS := preload("res://scripts/battle/battle_screen.gd")

const INK := Color("#140c18")
const BONE := Color("#efe3d3")
const GOLD := Color("#f1cd72")
const LILAC := Color("#c9a6dc")
const MINT := Color("#bfe3c8")
const TYPE_COL := D.BAND_COL
const BANDS := ["doom", "pit", "epic", "grim"]
const MIN_CARDS := 16
const MAX_CARDS := 20
const MAX_COPIES := 2
const MAX_BORROW := 3
## Nero 15 Dec 10:41 rarity by strength: Gold at most 2 copies in a deck, Thorn 1. The table
## (card id -> "silver" | "gold" | "thorn") is battle_rules' RARITY, from the balance thread.
const RARE_CAP := {"gold": 2, "thorn": 1}
const RARE_NAME := {"silver": "Silver", "gold": "Gold", "thorn": "Thorn"}
static var DEV_RARITY := {}   # tests and stills
static func rarity(id: String) -> String:
	return str(DEV_RARITY.get(id, B.RARITY.get(id, "")))
static func count_rare(d: Array, r: String) -> int:
	var n := 0
	for id in d:
		if rarity(str(id)) == r:
			n += 1
	return n

var m
var band := "doom"
var deck: Array = []
var tab := "band"          # "band" = this band's cards, "borrow" = the other bands'
var btns: Array = []
var tex := {}
var scroll := 0.0
var press_y := -1.0
var press_scroll := 0.0
var moved := false
var msg := ""
var on_close: Callable
## Nero 17 Dec 19:32 "card descriptions: you need to click, hover is better, almost unreadable text":
## hover a card (PC) or hold it (phone) and a big readable plate shows what it does; a tap still
## adds or removes it.
var hover_id := ""
var hover_r := Rect2()
var hold_t := -1.0
var held := false
var press_pos := Vector2.ZERO

func setup(main) -> void:
	m = main
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

func open(b: String) -> void:
	visible = true
	_load(b)
	queue_redraw()

func _load(b: String) -> void:
	band = b
	tab = "band"
	scroll = 0.0
	msg = ""
	deck = deck_for(m.save, band)

## The deck a player brings for band b: the saved one when valid, else the starter (with the usual
## stand-ins for banner plants you don't own yet).
static func deck_for(save: Dictionary, b: String) -> Array:
	var saved = save.get("decks", {}).get(b, null)
	if saved is Array and valid(save, b, saved) == "":
		return saved.duplicate()
	# 17 Dec (B-Sides moved to the gacha): a saved deck that only fails on cards you don't own yet keeps
	# the rest of your picks; the missing cards are swapped for starter cards. The save itself stays as
	# it was, so the full deck comes back once you pull those cards.
	if saved is Array:
		var fixed := _patched(save, b, saved)
		if not fixed.is_empty():
			return fixed
	# Nero 13:30: battles use the banner species at full strength, so the starter keeps them for everyone
	return B.archetype_deck(b, B.SWAP.keys())

static func _patched(save: Dictionary, b: String, saved: Array) -> Array:
	var d: Array = []
	for id in saved:
		if band_of(str(id)) != "" and owns(save, str(id)):
			d.append(id)
	if d.size() == saved.size():
		return []
	for id in B.archetype_deck(b, B.SWAP.keys()):
		if d.size() >= saved.size() and d.size() >= MIN_CARDS:
			break
		var t := d.duplicate()
		t.append(id)
		if t.count(id) <= MAX_COPIES and borrowed(b, t) <= MAX_BORROW and owns(save, str(id)):
			var rare_ok := true
			for r in RARE_CAP:
				if count_rare(t, r) > int(RARE_CAP[r]):
					rare_ok = false
			if rare_ok:
				d = t
	return d if valid(save, b, d) == "" else []

## Cards a band's pool keeps after the starter dropped them (15 Dec: Thorns replaced them in the starters);
## they stay yours and collectible as commons of that band.
const BSideT := preload("res://scripts/bsides_banner.gd")
const DeepT := preload("res://scripts/deep_cuts_banner.gd")
const KEEP_IN_POOL := {"epic": ["seed_burst"], "grim": ["uproot"]}
static func home_cards(b: String) -> Array:
	return B.DUEL_DECKS.get(b, []) + KEEP_IN_POOL.get(b, []) + (B.EXPANSION_CARDS.get(b, []) if B.EXPANSION else []) \
		+ (B.DC.CARDS.get(b, []) if B.DEEP_CUTS else [])

static func band_of(id: String) -> String:
	for b in BANDS:
		if id in home_cards(b):
			return b
	return ""

## Every card of a starter deck is yours from the start (banner species too, Nero 13:30). New cards
## that come later from 5-star pulls need the species in save.unlocked.
static func owns(save: Dictionary, id: String) -> bool:
	# Nero 17 Dec: B-Sides cards come from the gacha (main._sync_pulls mirrors them into save.bsides)
	if B.EXPANSION and BSideT.is_bside(id):
		return id in save.get("bsides", []) or bool(save.get("greenhouse", false))
	# DEEP CUTS: their own gacha banner (Nero 21 Dec 15:46; main._sync_pulls mirrors them into save.deepcuts)
	if B.DEEP_CUTS and DeepT.is_deep_cut(id):
		return id in save.get("deepcuts", []) or bool(save.get("greenhouse", false))
	if band_of(id) != "":
		return true
	var cd: Dictionary = B.card(id)
	var sp := str(cd.get("species", id.substr(4) if id.begins_with("sow_") else ""))
	return sp != "" and (sp in save.get("unlocked", []) or bool(save.get("greenhouse", false)))

static func pool(b: String) -> Array:
	var out: Array = []
	for id in home_cards(b):
		if not id in out:
			out.append(id)
	return out

static func borrowed(b: String, d: Array) -> int:
	var n := 0
	for id in d:
		if not id in home_cards(b):
			n += 1
	return n

## "" when the deck is fine, else why not.
static func valid(save: Dictionary, b: String, d: Array) -> String:
	if d.size() < MIN_CARDS:
		return "At least %d cards" % MIN_CARDS
	if d.size() > MAX_CARDS:
		return "At most %d cards" % MAX_CARDS
	for id in d:
		if d.count(id) > MAX_COPIES:
			return "At most %d of a card" % MAX_COPIES
		if band_of(str(id)) == "" or not owns(save, str(id)):
			return "A card you don't own"
	if borrowed(b, d) > MAX_BORROW:
		return "At most %d borrowed cards" % MAX_BORROW
	for r in RARE_CAP:
		if count_rare(d, r) > int(RARE_CAP[r]):
			return "At most %d %s card%s" % [RARE_CAP[r], RARE_NAME[r], "" if int(RARE_CAP[r]) == 1 else "s"]
	return ""

func _save_deck() -> void:
	var ds: Dictionary = m.save.get("decks", {})
	if deck == B.archetype_deck(band, B.SWAP.keys()):
		ds.erase(band)    # same as the starter: keep following the starter if it changes
	else:
		ds[band] = deck.duplicate()
	m.save["decks"] = ds
	m._write_save()

func _tex(rel: String) -> Texture2D:
	if not tex.has(rel):
		var p := "res://assets/" + rel
		tex[rel] = load(p) if ResourceLoader.exists(p) else null
	return tex[rel]

func _art(id: String) -> Texture2D:
	var cd: Dictionary = B.card(id)
	if cd.has("species"):
		var t := _tex("merch/cards/%s.jpg" % cd.species)
		if t == null:
			t = _tex("models/%s_BF.png" % cd.species)
		if t == null:
			t = _tex("models/flowers_%s_BL.png" % cd.species)
		return t
	var s := _tex("battle/cards/%s.jpg" % id)
	return s

func _t(p: Vector2, s: String, f: Font, fs: int, col: Color, center := true) -> void:
	var w: float = f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var x := p.x - w / 2.0 if center else p.x
	draw_string_outline(f, Vector2(x, p.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.85))
	draw_string(f, Vector2(x, p.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, col)

func _fit(s: String, f: Font, fs: int, w: float) -> int:
	while fs > 10 and f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w:
		fs -= 1
	return fs

func _panel(r: Rect2, col: Color, a := 0.92, rad := 12, fill := Color(0.07, 0.04, 0.08)) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(fill, a)
	sb.border_color = col
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(rad)
	draw_style_box(sb, r)

func _list() -> Array:
	if tab == "band":
		return pool(band)
	var out: Array = []
	for b in BANDS:
		if b != band:
			for id in pool(b):
				if not id in out and not id in pool(band):
					out.append(id)
	return out

## UI spec 5 (option A): sockets on top (back, band crests, count, borrow), frame-v2 mini cards in
## 3 columns with gem pips, and the deck as an overlapped fan along the bottom (tap to take one out).
## V2 false keeps the old panels.
static var V2 := true
const TOP := 150.0
const FAN_H := 190.0
## Nero 01:14: cards were too big to build a deck of more than 9: 4 columns on phone, 7-8 on PC
const CW := 150.0
const CH := 222.0

func _content_h() -> float:
	if V2:
		return TOP + ceilf(_list().size() / (4.0 if size.x < 900.0 else 5.0)) * (CH + 30.0) + FAN_H + 40.0
	return 330.0 + ceilf(_list().size() / 4.0) * 250.0 + 140.0

func _draw() -> void:
	btns.clear()
	if V2:
		_draw_v2()
		_draw_hover()
		return
	var W := size.x
	var H := size.y
	draw_rect(Rect2(Vector2.ZERO, size), INK)
	var cw := minf(W, 720.0)
	var x0 := (W - cw) / 2.0
	var col: Color = TYPE_COL[band]
	# card grid (scrolls under the header)
	var lst := _list()
	var y0 := 330.0 - scroll
	var tw := (cw - 32 - 30) / 4.0
	for i in lst.size():
		var r := Rect2(x0 + 16 + (i % 4) * (tw + 10), y0 + (i / 4) * 250.0, tw, 236)
		if r.end.y < 300 or r.position.y > H - 100:
			continue
		_tile(r, str(lst[i]))
	# header
	draw_rect(Rect2(0, 0, W, 318), Color(INK, 0.97))
	_t(Vector2(W / 2.0, 52), "DECK BUILDER", m.metal, 40, GOLD)
	for i in BANDS.size():
		var b: String = BANDS[i]
		var r := Rect2(x0 + 16 + i * (cw - 32) / 4.0, 72, (cw - 32) / 4.0 - 8, 52)
		var on := b == band
		_panel(r, TYPE_COL[b], 0.95 if on else 0.6, 10, TYPE_COL[b].darkened(0.55) if on else Color(0.07, 0.04, 0.08))
		var nm: String = str(B.ARCHETYPES[b].name).to_upper()
		_t(r.get_center() + Vector2(0, 8), nm, m.rocker, _fit(nm, m.rocker, 20, r.size.x - 8), BONE if on else Color(BONE, 0.7))
		btns.append([r, "band:" + b])
	var bw := borrowed(band, deck)
	var why := valid(m.save, band, deck)
	var line := "%d / %d cards   ·   borrowed %d / %d" % [deck.size(), MAX_CARDS, bw, MAX_BORROW]
	_t(Vector2(W / 2.0, 160), line, m.rocker, 24, (MINT if why == "" else Color("#ff9a8a")))
	_t(Vector2(W / 2.0, 190), why if why != "" else ("Saved. You play this deck in Duels." if m.save.get("decks", {}).has(band) else "Starter deck. Tap cards to add or take copies."), m.body, 17, Color(BONE, 0.8))
	if msg != "":
		_t(Vector2(W / 2.0, 214), msg, m.body, 16, GOLD)
	for i in 2:
		var r := Rect2(x0 + 16 + i * (cw - 32) / 2.0, 232, (cw - 32) / 2.0 - 8, 56)
		var key: String = ["band", "borrow"][i]
		var on := tab == key
		_panel(r, col if i == 0 else LILAC, 0.95 if on else 0.55, 10, col.darkened(0.6) if on else Color(0.07, 0.04, 0.08))
		var lab: String = ["%s CARDS" % str(B.ARCHETYPES[band].name).to_upper(), "BORROW (UP TO %d)" % MAX_BORROW][i]
		_t(r.get_center() + Vector2(0, 8), lab, m.rocker, _fit(lab, m.rocker, 20, r.size.x - 10), BONE)
		btns.append([r, "tab:" + key])
	draw_line(Vector2(0, 318), Vector2(W, 318), Color(col, 0.6), 2.0)
	# bottom bar
	var by := H - 86.0
	draw_rect(Rect2(0, by - 12, W, 98), Color(INK, 0.97))
	var rr := Rect2(x0 + 20, by, 200, 64)
	var dr := Rect2(x0 + cw - 240, by, 220, 64)
	_panel(rr, LILAC)
	_t(rr.get_center() + Vector2(0, 9), "RESET", m.rocker, 24, BONE)
	_panel(dr, GOLD if why == "" else Color(0.5, 0.45, 0.5))
	_t(dr.get_center() + Vector2(0, 9), "DONE", m.rocker, 26, GOLD if why == "" else Color(BONE, 0.5))
	btns.append([rr, "reset"])
	btns.append([dr, "done"])

func _socket(c: Vector2, d: float, glow := false) -> void:
	var r := d / 2.0
	if glow:
		for i in 4:
			draw_circle(c, r + 10.0 - i * 2.5, Color(GOLD, 0.08 + i * 0.05))
	draw_circle(c + Vector2(0, 3), r * 0.98, Color(0, 0, 0, 0.55))
	for i in 6:
		draw_circle(c, r * 0.64 * (1.0 - i * 0.13), Color("#140b12").lerp(Color("#3a2b38"), i / 5.0))
	var ring := _tex("battle/ui/socket_ring.png")
	if ring != null:
		draw_texture_rect(ring, Rect2(c - Vector2(r, r), Vector2(d, d)), false)
	else:
		draw_arc(c, r * 0.82, 0, TAU, 32, Color("#9c8a96"), r * 0.3)

func _gild(p: Vector2, s2: String, f: Font, fs: int) -> void:
	var o := p - Vector2(4000, 0)
	draw_string_outline(f, o + Vector2(1, 2), s2, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, maxi(3, fs / 6), Color(0.05, 0.02, 0.02, 0.85))
	draw_string_outline(f, o, s2, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, maxi(2, fs / 9), Color("#2a1608"))
	draw_string(f, o + Vector2(0, 1.2), s2, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, Color("#7a4f1a"))
	draw_string(f, o, s2, HORIZONTAL_ALIGNMENT_CENTER, 8000, fs, GOLD)

func _channel(c: Vector2, txt: String, fs: int) -> void:
	var hw: float = m.rocker.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var ch := Rect2(c.x - hw / 2.0 - 12.0, c.y - fs * 0.62, hw + 24.0, fs * 1.24)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.04, 0.06, 0.96)
	sb.set_corner_radius_all(6)
	draw_style_box(sb, ch)
	draw_line(Vector2(ch.position.x + 4, ch.end.y), Vector2(ch.end.x - 4, ch.end.y), Color(1, 1, 1, 0.3), 1.0)
	_gild(Vector2(c.x, c.y + fs * 0.36), txt, m.rocker, fs)

func _gem_back(c: Vector2, rr: float, a: float) -> void:
	draw_circle(c, rr * 1.06, Color(0.05, 0.02, 0.04, 0.97 * a))
	draw_arc(c, rr * 1.06, 0, TAU, 32, Color("#e8c15e", a), maxf(2.0, rr * 0.09))

## A frame-v2 mini card: art window, frame, band crest in the top socket, cost/attack/health in the spine.
func _mini(r: Rect2, id: String, a: float) -> void:
	var cd: Dictionary = B.card(id)
	var u := r.size.x / 226.0
	var own := owns(m.save, id)
	var mod := Color(1, 1, 1, a)
	var ar := Rect2(r.position + Vector2(38, 29) * u, Vector2(175, 291) * u)
	draw_rect(ar, Color(0.05, 0.03, 0.06, a))
	var art := _art(id)
	if art != null:
		var ts := art.get_size()
		var sc := maxf(ar.size.x / ts.x, ar.size.y / ts.y)
		draw_texture_rect_region(art, ar, Rect2((ts - ar.size / sc) / 2.0, ar.size / sc), mod if own else Color(0.08, 0.06, 0.1, a))
	var fr := _tex("battle/cards_ui/frame_v2_%s.png" % rarity(id)) if rarity(id) != "" else null
	if fr == null:
		fr = _tex("battle/cards_ui/frame_v2.png")
	if fr != null:
		draw_texture_rect(fr, r, false, mod)
	var hb := band_of(id)
	var bt := _tex("battle/cards_ui/badge_%s.png" % hb) if hb != "" else null
	var gsk := r.position + Vector2(122.75, 18.0) * u
	draw_circle(gsk, 12.0 * u, Color(0.05, 0.03, 0.05, a))
	if bt != null:
		var sz := 12.0 * u * 1.95
		draw_texture_rect(bt, Rect2(gsk - Vector2(sz, sz) / 2.0, Vector2(sz, sz)), false, mod)
	# Nero 07:52 "they don't stick out enough": the battle cards' SPINE_STYLE "out" = gems and banner
	# breaking past the left edge, on black enamel with a gold rim
	var sp_out := str(load("res://scripts/battle/battle_screen.gd").SPINE_STYLE) == "out"
	var gx := r.position.x + (4.0 if sp_out else 20.5) * u
	var sr := (31.0 if sp_out else 26.0) * u     # Nero 06:47 bigger number slots
	var sy3: Array = [58.0, 214.0, 282.0] if sp_out else [65.5, 217.0, 276.0]
	var ct := _tex("battle/cards_ui/badge_cost.png")
	var cc := Vector2(gx, r.position.y + float(sy3[0]) * u)
	if sp_out:
		_gem_back(cc, sr, a)
	if ct != null:
		draw_texture_rect(ct, Rect2(cc - Vector2(sr, sr) * (1.15 if sp_out else 1.25), Vector2(sr, sr) * (2.3 if sp_out else 2.5)), false, mod)
	_gild(cc + Vector2(0, 11.0 * u), str(cd.get("cost", 0)), m.metal, int(36 * u))
	if cd.has("species") and B.UNIT.has(str(cd.species)) and not B.is_flower(str(cd.species)):
		var un: Dictionary = B.UNIT[cd.species]
		for k2 in 2:
			var kind: String = ["atk", "hp"][k2]
			var c := Vector2(gx, r.position.y + float(sy3[1 + k2]) * u)
			var st := _tex("battle/cards_ui/stat_%s.png" % kind)
			if sp_out:
				_gem_back(c, sr, a)
			if st != null:
				draw_texture_rect(st, Rect2(c - Vector2(sr, sr) * (1.15 if sp_out else 1.25), Vector2(sr, sr) * (2.3 if sp_out else 2.5)), false, mod)
			var sv := str(int(un.atk if k2 == 0 else un.hp))
			_gild(c + Vector2(0, (10.0 if sv.length() < 2 else 8.0) * u), sv, m.metal, int((33.0 if sv.length() < 2 else 27.0) * u))
	else:
		# spells and flowers: domed pewter caps fill the empty sockets (as on the battle cards)
		for yy in ([217.0, 276.0] if not cd.has("species") else [276.0]):
			var c2 := Vector2(gx, r.position.y + yy * u)
			var rad := (26.0 - 3.0) * u
			draw_circle(c2, rad, Color("#22161d", a))
			for i in 8:
				var t := i / 8.0
				draw_circle(c2 - Vector2(rad, rad) * 0.18 * t, rad * (1.0 - t) * 0.92, Color("#5d5459").lerp(Color("#d2c3cb"), t) * Color(1, 1, 1, a))
			draw_circle(c2 - Vector2(rad, rad) * 0.38, rad * 0.16, Color(1, 1, 1, 0.55 * a))
	# the name up the spine, gilded
	var nm: String = str(cd.get("name", id)).replace("Sow ", "").to_upper() if own else "???"
	# Nero 06:47 bigger names: tall letters, squeezed along the spine (down to 55%) before they shrink
	var spine := r.position + Vector2(20.5, 141.0) * u
	var room := 98.0 * u
	var fs := int(maxf(12.0, 27.0 * u))
	if sp_out:
		spine = r.position + Vector2(4.0, (float(sy3[0]) + float(sy3[1])) / 2.0) * u
		room = (float(sy3[1]) - float(sy3[0]) - 2.0 * 31.0 - 8.0) * u
		fs = int(maxf(12.0, 33.0 * u))
	if m.rocker.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x * 0.55 > room:
		fs = _fit(nm, m.rocker, fs, room / 0.55)
	var cx := minf(1.0, room / maxf(1.0, m.rocker.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x))
	draw_set_transform_matrix(Transform2D(-PI / 2.0, Vector2(cx, 1.0), 0.0, spine))   # scale along the text (draw_set_transform scales screen axes)
	var hw: float = m.rocker.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.04, 0.06, 0.94 * a)
	sb.set_corner_radius_all(4)
	if sp_out:
		sb.border_color = Color("#e8c15e", a)
		sb.set_border_width_all(2)
	draw_style_box(sb, Rect2(-hw / 2.0 - 6.0, -fs * 0.62, hw + 12.0, fs * 1.24))
	_gild(Vector2(0, fs * 0.36), nm, m.rocker, fs)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_v2() -> void:
	var W := size.x
	var H := size.y
	draw_rect(Rect2(Vector2.ZERO, size), INK)
	# UI/UX pass 21 Dec: the night garden behind the binder (was flat black), dim so the cards lead
	var bg := _tex("battle/field/field_back.jpg")
	if bg != null:
		var bs := bg.get_size()
		var bk: float = maxf(W / bs.x, H / bs.y)
		draw_texture_rect(bg, Rect2((size - bs * bk) / 2.0, bs * bk), false, Color(0.3, 0.26, 0.34))
	var cw := minf(W, 720.0)
	var x0 := (W - cw) / 2.0
	var wide := W >= 900.0
	# the spine's gems stick out past a card's left edge: keep a margin so the first column isn't cut
	cw = (W - LIST_W - 24.0 - 26.0) if wide else cw
	x0 = 26.0 if wide else (W - cw) / 2.0
	var cols := 4 if not wide else clampi(int((cw - 20.0) / (CW + 20.0)), 5, 8)
	var gap := (cw - cols * CW) / (cols + 1)
	var lst := _list()
	var y0 := TOP + 10.0 - scroll
	var fan_top := H - FAN_H if not wide else H - 10.0
	for i in lst.size():
		var r := Rect2(x0 + gap + (i % cols) * (CW + gap), y0 + (i / cols) * (CH + 30.0), CW, CH)
		if r.end.y < TOP - 40.0 or r.position.y > fan_top:
			continue
		var id := str(lst[i])
		var n := deck.count(id)
		_mini(r, id, 1.0 if n > 0 else 0.45)
		for k2 in MAX_COPIES:
			var pc := Vector2(r.get_center().x + (k2 - 0.5) * 22.0, r.end.y + 12.0)
			draw_circle(pc, 8.0, Color(0.05, 0.03, 0.05))
			draw_circle(pc, 6.0, Color("#3fd06a") if k2 < n else Color("#3a2b38"))
			if k2 < n:
				draw_circle(pc - Vector2(2, 2), 2.0, Color(1, 1, 1, 0.6))
		if band_of(id) != band and band_of(id) != "":
			# borrowed: a small chain link mark on the top-right corner
			var lc := r.position + Vector2(CW - 22, 22)
			draw_circle(lc, 13, Color(0.05, 0.03, 0.05, 0.9))
			draw_arc(lc - Vector2(4, 0), 6, 0, TAU, 14, Color("#d2c3cb"), 2.5)
			draw_arc(lc + Vector2(4, 0), 6, 0, TAU, 14, Color("#d2c3cb"), 2.5)
		btns.append([r, "card:" + id])
	# top: back, band crests, count, borrow; the deck's name in a gilded channel
	draw_rect(Rect2(0, 0, W, TOP - 8.0), Color(INK, 0.97))
	draw_polygon(PackedVector2Array([Vector2(0, TOP - 8.0), Vector2(W, TOP - 8.0), Vector2(W, TOP + 14.0), Vector2(0, TOP + 14.0)]),
		PackedColorArray([Color(INK, 0.97), Color(INK, 0.97), Color(INK, 0.0), Color(INK, 0.0)]))
	var bc := Vector2(x0 + 48, 50)
	_socket(bc, 74.0)
	var pts := PackedVector2Array([bc + Vector2(-14, 0), bc + Vector2(-1, -12), bc + Vector2(-1, -5), bc + Vector2(14, -5), bc + Vector2(14, 5), bc + Vector2(-1, 5), bc + Vector2(-1, 12)])
	draw_colored_polygon(pts, Color("#f0c95a"))
	btns.append([Rect2(bc - Vector2(40, 40), Vector2(80, 80)), "back"])
	for i in BANDS.size():
		var b: String = BANDS[i]
		var c := Vector2(x0 + 172 + i * 84, 52)
		_socket(c, 66.0, b == band)
		var bt := _tex("battle/cards_ui/badge_%s.png" % b)
		if bt != null:
			draw_texture_rect(bt, Rect2(c - Vector2(21, 21), Vector2(42, 42)), false, Color(1, 1, 1) if b == band else Color(0.7, 0.7, 0.7))
		btns.append([Rect2(c - Vector2(36, 36), Vector2(72, 72)), "band:" + b])
	var why := valid(m.save, band, deck)
	var rx := W if wide else x0 + cw
	var cc := Vector2(rx - 132, 50)
	_socket(cc, 84.0)
	_gild(cc + Vector2(0, 6), str(deck.size()), m.rocker, 30)
	_t(cc + Vector2(0, 24), "of %d" % MAX_CARDS, m.body, 13, MINT if why == "" else Color("#ff9a8a"))
	var bwc := Vector2(rx - 46, 54)
	_socket(bwc, 66.0, tab == "borrow")
	_gild(bwc + Vector2(0, 4), str(borrowed(band, deck)), m.rocker, 24)
	_t(bwc + Vector2(0, 20), "of %d" % MAX_BORROW, m.body, 11, BONE)
	_t(bwc + Vector2(0, 50), "borrow", m.body, 13, GOLD if tab == "borrow" else Color(BONE, 0.7))
	btns.append([Rect2(bwc - Vector2(36, 36), Vector2(72, 84)), "tab:" + ("band" if tab == "borrow" else "borrow")])
	var title := ("%s DECK" % str(B.ARCHETYPES[band].name).to_upper()) if tab == "band" else "BORROW · UP TO %d" % MAX_BORROW
	_channel(Vector2(W / 2.0, 114), title, 26)
	var line := msg if msg != "" else (why if why != "" else "")
	if line != "":
		_t(Vector2(W / 2.0, 146), line, m.body, 15, GOLD if msg != "" else Color("#ff9a8a"))
	if wide:
		_draw_deck_list(Rect2(W - LIST_W - 8.0, TOP, LIST_W, H - TOP - 110.0))
		var dn2 := Rect2(W - LIST_W + 60.0, H - 96.0, 200, 80)
		_tag(dn2, "DONE", why == "")
		btns.append([dn2, "done"])
		var rs2 := Rect2(x0 + 12, 94, 150, 42)
		_tag(rs2, "RESET", true, 17)
		btns.append([rs2, "reset"])
		return
	# bottom: a pewter rail, then the deck as an overlapped fan (tap a card to take one copy out)
	draw_rect(Rect2(0, fan_top - 14.0, W, FAN_H + 14.0), Color(INK, 0.96))
	var rr := Rect2(x0 + 16, fan_top - 10.0, cw - 32, 12)
	draw_rect(rr, Color("#9c8a96"))
	draw_rect(Rect2(rr.position, Vector2(rr.size.x, 4)), Color("#d2c3cb"))
	draw_rect(Rect2(rr.position + Vector2(0, 8), Vector2(rr.size.x, 4)), Color("#5d5459"))
	draw_rect(rr, Color("#22161d"), false, 2.0)
	var sorted := deck.duplicate()
	sorted.sort_custom(func(p, q): return int(B.card(p).get("cost", 0)) < int(B.card(q).get("cost", 0)) or (int(B.card(p).get("cost", 0)) == int(B.card(q).get("cost", 0)) and str(p) < str(q)))
	var fh := FAN_H - 26.0
	var fw := fh * 226.0 / 334.0
	var dn := Rect2(x0 + cw - 150, fan_top + 50, 134, 70)
	var avail := dn.position.x - 12.0 - (x0 + 16) - fw
	var step := minf(fw + 4.0, avail / maxf(1.0, sorted.size() - 1))
	for i in sorted.size():
		var r := Rect2(x0 + 16 + i * step, fan_top + 8.0, fw, fh)
		_mini(r, str(sorted[i]), 1.0)
		btns.append([Rect2(r.position, Vector2(step if i < sorted.size() - 1 else fw, fh)), "out:" + str(sorted[i])])
	# DONE and RESET as small iron tags
	_tag(dn, "DONE", why == "")
	btns.append([dn, "done"])
	var rs := Rect2(x0 + 12, 94, 150, 42)
	_tag(rs, "RESET", true, 17)
	btns.append([rs, "reset"])

const LIST_W := 400.0
## PC deck list (Nero 01:14 "looks bland: use backgrounds from the cards; numbers unpolished"): one row per
## card, its art as a strip behind, darkened on the left for the words; a real cost drop with a gilded
## number, the name gilded, and "x2" in a small gilded channel. Tap a row to take one copy out.
func _draw_deck_list(area: Rect2) -> void:
	var ids: Array = []
	for id in deck:
		if not id in ids:
			ids.append(id)
	ids.sort_custom(func(p, q): return int(B.card(p).get("cost", 0)) < int(B.card(q).get("cost", 0)) or (int(B.card(p).get("cost", 0)) == int(B.card(q).get("cost", 0)) and str(p) < str(q)))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.03, 0.06, 0.95)
	sb.border_color = Color("#5d5459")
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	draw_style_box(sb, area.grow(6))
	var rh := minf(52.0, (area.size.y - 8.0) / maxf(1.0, ids.size()) - 4.0)
	for i in ids.size():
		var id := str(ids[i])
		var r := Rect2(area.position.x + 4.0, area.position.y + 4.0 + i * (rh + 4.0), area.size.x - 8.0, rh)
		var art := _art(id)
		if art != null:
			var ts := art.get_size()
			var sc := r.size.x / ts.x
			var sh := r.size.y / sc
			draw_texture_rect_region(art, r, Rect2(0, ts.y * 0.36 - sh / 2.0, ts.x, sh))
		else:
			draw_rect(r, Color(TYPE_COL.get(band_of(id), LILAC).darkened(0.6)))
		var dk := Color(0.03, 0.01, 0.04, 0.92)
		var cl := Color(0.03, 0.01, 0.04, 0.15)
		var mx := r.position.x + r.size.x * 0.72
		draw_polygon(PackedVector2Array([r.position, Vector2(mx, r.position.y), Vector2(mx, r.end.y), Vector2(r.position.x, r.end.y)]), PackedColorArray([dk, Color(dk, 0.55), Color(dk, 0.55), dk]))
		draw_polygon(PackedVector2Array([Vector2(mx, r.position.y), Vector2(r.end.x, r.position.y), r.end, Vector2(mx, r.end.y)]), PackedColorArray([Color(dk, 0.55), cl, cl, Color(dk, 0.55)]))
		draw_rect(r, Color("#22161d"), false, 2.0)
		draw_line(r.position + Vector2(2, 1), Vector2(r.end.x - 2, r.position.y + 1), Color(1, 1, 1, 0.18), 1.0)
		var cd: Dictionary = B.card(id)
		var cc := Vector2(r.position.x + 26, r.get_center().y)
		var ct := _tex("battle/cards_ui/badge_cost.png")
		var dr := rh * 0.42
		if ct != null:
			draw_texture_rect(ct, Rect2(cc - Vector2(dr, dr) * 1.25, Vector2(dr, dr) * 2.5), false)
		_gild(cc + Vector2(0, dr * 0.42), str(cd.get("cost", 0)), m.metal, int(dr * 1.15))
		var nm: String = str(cd.get("name", id)).replace("Sow ", "").to_upper()
		var fs := _fit(nm, m.rocker, int(minf(24.0, rh * 0.5)), r.size.x - 140.0)
		draw_string_outline(m.rocker, Vector2(r.position.x + 54, r.get_center().y + fs * 0.36), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0, 0, 0, 0.85))
		_gild(Vector2(r.position.x + 54 + m.rocker.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / 2.0, r.get_center().y + fs * 0.36), nm, m.rocker, fs)
		var n := deck.count(id)
		if n > 1:
			var xr := Rect2(r.end.x - 52, r.get_center().y - 14, 42, 28)
			var csb := StyleBoxFlat.new()
			csb.bg_color = Color(0.07, 0.04, 0.06, 0.96)
			csb.set_corner_radius_all(5)
			draw_style_box(csb, xr)
			_gild(xr.get_center() + Vector2(0, 7), "x%d" % n, m.rocker, 20)
		if band_of(id) != band and band_of(id) != "":
			var lc := Vector2(r.end.x - 74, r.get_center().y)
			draw_arc(lc - Vector2(4, 0), 6, 0, TAU, 14, Color("#d2c3cb"), 2.5)
			draw_arc(lc + Vector2(4, 0), 6, 0, TAU, 14, Color("#d2c3cb"), 2.5)
		btns.append([r, "out:" + id])

func _tag(r: Rect2, txt: String, ok: bool, fs := 22) -> void:
	var t := _tex("battle/cards_ui/tag_iron.png")
	if t != null:
		var sb := StyleBoxTexture.new()
		sb.texture = t
		sb.texture_margin_left = 112
		sb.texture_margin_right = 90
		sb.texture_margin_top = 46
		sb.texture_margin_bottom = 44
		# scale the slices down with a transform: draw at 2.2x size, then shrink
		var k2 := 0.45
		draw_set_transform(r.position, 0.0, Vector2(k2, k2))
		draw_style_box(sb, Rect2(Vector2.ZERO, r.size / k2))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		_panel(r, GOLD, 0.95, 10)
	_t(r.get_center() + Vector2(8, fs * 0.36), txt, m.rocker, fs, Color(0.04, 0.02, 0.03) if ok else Color(0.3, 0.25, 0.28))

func _tile(r: Rect2, id: String) -> void:
	var cd: Dictionary = B.card(id)
	var own := owns(m.save, id)
	var n := deck.count(id)
	var hb := band_of(id)
	var col: Color = TYPE_COL.get(hb, LILAC)
	_panel(r, GOLD if n > 0 else Color(col, 0.6), 0.9, 12)
	var ar := Rect2(r.position + Vector2(6, 6), Vector2(r.size.x - 12, r.size.y - 76))
	var a := _art(id)
	if a != null:
		var ts := a.get_size()
		var want := ar.size.x / ar.size.y
		var src := Rect2(Vector2.ZERO, ts)
		if ts.x / ts.y > want:
			src = Rect2((ts.x - ts.y * want) / 2.0, 0, ts.y * want, ts.y)
		else:
			src = Rect2(0, 0, ts.x, ts.x / want)
		draw_texture_rect_region(a, ar, src, Color(1, 1, 1) if own else Color(0.08, 0.06, 0.1))
	else:
		draw_rect(ar, Color(col.darkened(0.6), 0.9))
	# cost drop
	var gc := r.position + Vector2(24, 26)
	draw_circle(gc, 17, Color("#1c3f7a"))
	draw_arc(gc, 17, 0, TAU, 24, Color("#9cc3ff"), 2.0)
	_t(gc + Vector2(0, 8), str(cd.get("cost", 0)), m.metal, 22, BONE)
	var nm: String = str(cd.get("name", id)).replace("Sow ", "").to_upper()
	_t(Vector2(r.get_center().x, r.end.y - 46), nm if own else "???", m.rocker, _fit(nm, m.rocker, 17, r.size.x - 8), BONE)
	var sub := ""
	if not own:
		sub = "MERCH STAND"
	elif cd.has("species") and B.UNIT.has(str(cd.species)):
		var u: Dictionary = B.UNIT[cd.species]
		sub = "BUFFS" if B.is_flower(str(cd.species)) else "%d ATK  %d HP" % [int(u.atk), int(u.hp)]
	else:
		sub = str(BS.SHORT.get(id, "SPELL")).to_upper()
	_t(Vector2(r.get_center().x, r.end.y - 26), sub, m.body, _fit(sub, m.body, 13, r.size.x - 8), Color(BONE, 0.75))
	# copies: two pips
	for k in MAX_COPIES:
		var pc := Vector2(r.get_center().x + (k - 0.5) * 26, r.end.y - 10)
		draw_circle(pc, 7, GOLD if k < n else Color(0.2, 0.16, 0.22))
		draw_arc(pc, 7, 0, TAU, 16, Color(GOLD, 0.7), 1.5)
	if n > 0:
		var cb := Rect2(r.end.x - 46, r.position.y + 8, 38, 30)
		_panel(cb, GOLD, 0.95, 8, Color(0.25, 0.16, 0.05))
		_t(cb.get_center() + Vector2(0, 8), "x%d" % n, m.rocker, 18, GOLD)
	btns.append([r, "card:" + id])

func _tap_card(id: String) -> void:
	if not owns(m.save, id):
		msg = "Not owned yet: pull it on the B-Sides banner or take it at the Merch Table." if BSideT.is_bside(id) else ("Not owned yet: pull it on the Deep Cuts banner or take it at the Merch Table." if DeepT.is_deep_cut(id) else "Not owned yet: pull it or take it at the Merch Stand.")
		return
	var n := deck.count(id)
	var home: bool = id in home_cards(band)
	var rr := rarity(id)
	var cap_full := RARE_CAP.has(rr) and count_rare(deck, rr) >= int(RARE_CAP[rr])
	if n >= MAX_COPIES or (n > 0 and cap_full):
		while deck.has(id):
			deck.erase(id)
		msg = ""
	elif cap_full:
		msg = "A deck holds %d %s card%s at most." % [RARE_CAP[rr], RARE_NAME[rr], "" if int(RARE_CAP[rr]) == 1 else "s"]
		return
	elif false:
		while deck.has(id):
			deck.erase(id)
		msg = ""
	elif deck.size() >= MAX_CARDS:
		if n > 0:
			while deck.has(id):
				deck.erase(id)
		else:
			msg = "The deck is full (%d). Take a card out first." % MAX_CARDS
			return
	elif not home and borrowed(band, deck) >= MAX_BORROW:
		if n > 0:
			while deck.has(id):
				deck.erase(id)
		else:
			msg = "You can borrow %d cards at most." % MAX_BORROW
			return
	else:
		deck.append(id)
		msg = ""
	if valid(m.save, band, deck) == "":
		_save_deck()
	if m.has_method("_sfx"):
		m._sfx("q_tap")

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
	elif e is InputEventMouseMotion and press_y < 0.0:
		var hid := ""
		var hr := Rect2()
		for i in range(btns.size() - 1, -1, -1):
			var bn: String = btns[i][1]
			if btns[i][0].has_point(e.position) and (bn.begins_with("card:") or bn.begins_with("out:")):
				hid = bn.substr(bn.find(":") + 1)
				hr = btns[i][0]
				break
		if hid != hover_id:
			hover_id = hid
			hover_r = hr
			queue_redraw()
		return
	elif (e is InputEventMouseMotion or e is InputEventScreenDrag) and press_y >= 0.0:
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
		press_pos = pos
		press_scroll = scroll
		moved = false
		held = false
		hold_t = 0.0 if e is InputEventScreenTouch or DisplayServer.is_touchscreen_available() else -1.0
		return
	press_y = -1.0
	hold_t = -1.0
	if held:
		held = false
		hover_id = ""
		queue_redraw()
		return
	if moved:
		return
	var hit := ""
	for i in range(btns.size() - 1, -1, -1):
		if btns[i][0].has_point(pos):
			hit = btns[i][1]
			break
	if hit == "back":
		visible = false
		if on_close.is_valid():
			on_close.call()
	elif hit.begins_with("out:"):
		deck.erase(hit.substr(4))
		msg = ""
		if valid(m.save, band, deck) == "":
			_save_deck()
	elif hit.begins_with("band:"):
		_load(hit.substr(5))
	elif hit.begins_with("tab:"):
		tab = hit.substr(4)
		scroll = 0.0
	elif hit.begins_with("card:"):
		if (V2 and pos.y > TOP and (pos.y < size.y - FAN_H - 14.0 or size.x >= 900.0)) or (not V2 and pos.y > 318.0 and pos.y < size.y - 98.0):
			_tap_card(hit.substr(5))
	elif hit == "reset":
		var ds: Dictionary = m.save.get("decks", {})
		ds.erase(band)
		m.save["decks"] = ds
		m._write_save()
		deck = deck_for(m.save, band)
		msg = "Back to the starter deck."
	elif hit == "done":
		if valid(m.save, band, deck) == "":
			_save_deck()
			visible = false
			if on_close.is_valid():
				on_close.call()
		else:
			msg = valid(m.save, band, deck)
	queue_redraw()

func _process(dt: float) -> void:
	if hold_t >= 0.0 and press_y >= 0.0 and not moved:
		hold_t += dt
		if hold_t > 0.42 and not held:
			for i in range(btns.size() - 1, -1, -1):
				var bn: String = btns[i][1]
				if btns[i][0].has_point(press_pos) and (bn.begins_with("card:") or bn.begins_with("out:")):
					held = true
					hover_id = bn.substr(bn.find(":") + 1)
					hover_r = btns[i][0]
					queue_redraw()
					break

## the plate: name, band / rarity / cost / attack / health, then what the card does at 21 px
func _draw_hover() -> void:
	if hover_id == "" or not visible:
		return
	var cd: Dictionary = B.card(hover_id)
	if cd.is_empty():
		return
	var own := owns(m.save, hover_id)
	var W := size.x
	var wide := W >= 900.0
	var w := 460.0 if wide else W - 40.0
	var fs := 21
	var txt: String = str(cd.get("text", ""))
	const TWIN := " Sow it on its twin to merge it up a stage."
	if txt.ends_with(TWIN) and txt.find(" Ultimate ") > 0:
		txt = txt.substr(0, txt.length() - TWIN.length())
		txt = txt.insert(txt.find(" Ultimate "), TWIN)
	var ult := txt.find(" Ultimate ")
	if ult > 0:
		txt = txt.substr(0, ult) + "\n\n" + txt.substr(ult + 1)
	if not own:
		txt += "\n\nNot owned yet: pull it at the Merch Stand."
	var bits: Array = []
	var hb := band_of(hover_id)
	if hb != "":
		bits.append(D.BAND_NAME.get(hb, hb))
	var rr := rarity(hover_id)
	bits.append(RARE_NAME.get(rr, "Common"))
	bits.append("%d water" % int(cd.get("cost", 0)))
	if cd.has("species") and B.UNIT.has(str(cd.species)) and not B.is_flower(str(cd.species)):
		var un: Dictionary = B.UNIT[cd.species]
		bits.append("%d attack" % int(un.atk))
		bits.append("%d health" % int(un.hp))
	var sub := "  ·  ".join(bits)
	var bh: float = m.body.get_multiline_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, w - 44.0, fs).y
	var h := 112.0 + bh
	var r: Rect2
	if wide:
		var x := hover_r.end.x + 16.0
		if x + w > W - 10.0:
			x = hover_r.position.x - 16.0 - w
		r = Rect2(x, clampf(hover_r.position.y, TOP, size.y - h - 12.0), w, h)
	else:
		r = Rect2(20.0, size.y - h - 24.0, w, h)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.02, 0.04, 0.97)
	sb.border_color = Color("#e8c15e")
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(6)
	sb.shadow_color = Color(0, 0, 0, 0.6)
	sb.shadow_size = 12
	draw_style_box(sb, r)
	draw_rect(r.grow(-7), Color("#e8c15e", 0.35), false, 1.0)
	var nm: String = str(cd.get("name", hover_id)).replace("Sow ", "").to_upper()
	_gild(Vector2(r.get_center().x, r.position.y + 46.0), nm, m.metal, _fit(nm, m.metal, 34, w - 40.0))
	var col: Color = TYPE_COL.get(hb, BONE)
	_t(Vector2(r.get_center().x, r.position.y + 78.0), sub, m.rocker, 19, col, true)
	draw_multiline_string(m.body, Vector2(r.position.x + 22.0, r.position.y + 100.0 + fs), txt, HORIZONTAL_ALIGNMENT_LEFT, w - 44.0, fs, -1, BONE)

func _scroll_by(d: float) -> void:
	scroll = clampf(scroll + d, 0.0, maxf(0.0, _content_h() - size.y))
	queue_redraw()
