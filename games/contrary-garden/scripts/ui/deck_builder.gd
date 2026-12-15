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
const TYPE_COL := {"pit": Color("#ff7a4d"), "doom": Color("#7fd08a"), "grim": Color("#9b8cff"), "epic": Color("#ffd36b")}
const BANDS := ["doom", "pit", "epic", "grim"]
const MIN_CARDS := 16
const MAX_CARDS := 20
const MAX_COPIES := 2
const MAX_BORROW := 3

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
	# Nero 13:30: battles use the banner species at full strength, so the starter keeps them for everyone
	return B.archetype_deck(b, B.SWAP.keys())

static func band_of(id: String) -> String:
	for b in BANDS:
		if id in B.DUEL_DECKS.get(b, []):
			return b
	return ""

## Every card of a starter deck is yours from the start (banner species too, Nero 13:30). New cards
## that come later from 5-star pulls need the species in save.unlocked.
static func owns(save: Dictionary, id: String) -> bool:
	if band_of(id) != "":
		return true
	var cd: Dictionary = B.card(id)
	var sp := str(cd.get("species", id.substr(4) if id.begins_with("sow_") else ""))
	return sp != "" and (sp in save.get("unlocked", []) or bool(save.get("greenhouse", false)))

static func pool(b: String) -> Array:
	var out: Array = []
	for id in B.DUEL_DECKS.get(b, []):
		if not id in out:
			out.append(id)
	return out

static func borrowed(b: String, d: Array) -> int:
	var n := 0
	for id in d:
		if not id in B.DUEL_DECKS.get(b, []):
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

func _content_h() -> float:
	return 330.0 + ceilf(_list().size() / 4.0) * 250.0 + 140.0

func _draw() -> void:
	btns.clear()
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
		msg = "Not owned yet: pull it or take it at the Merch Stand."
		return
	var n := deck.count(id)
	var home: bool = id in B.DUEL_DECKS.get(band, [])
	if n >= MAX_COPIES:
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
		press_scroll = scroll
		moved = false
		return
	press_y = -1.0
	if moved:
		return
	var hit := ""
	for i in range(btns.size() - 1, -1, -1):
		if btns[i][0].has_point(pos):
			hit = btns[i][1]
			break
	if hit.begins_with("band:"):
		_load(hit.substr(5))
	elif hit.begins_with("tab:"):
		tab = hit.substr(4)
		scroll = 0.0
	elif hit.begins_with("card:"):
		if pos.y > 318.0 and pos.y < size.y - 98.0:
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

func _scroll_by(d: float) -> void:
	scroll = clampf(scroll + d, 0.0, maxf(0.0, _content_h() - size.y))
	queue_redraw()
