extends Control
## The Seed Packet Rip: Contrary Garden's pull ceremony at the Merch Stand (Nero 9 Dec 09:53,
## reworked 10 Dec: "ten pulls feel weird: ten packs would feel much better"; cards use the
## painterly plant art with a focus moment for 4★ and 5★, after Starchasers' deal-and-flip).
## Every pull is a packet. Light in the TRUE rarity colour leaks from each packet's crimp from the
## first frame (no fake-outs). Swipe across packets (or tap one, or Rip all) to tear them; each
## becomes a face-down card that flips. A 4★ or 5★ card then takes the stage: it lifts to the
## centre, tilts, the foil catches the light, it shouts; on a 5★ a God of Destruction leans in
## (they are kind metal fans). Results stay as a grid: tap any card to look closer.
## Skip always works. Reduce motion and direct takes keep the kit's calm ceremony instead.
## Plugged into the kit through look.ceremony (jj_gacha_panel._ceremony).

signal done

const STARS := {"common": 3, "rare": 4, "epic": 5, "legend": 5}
const RANK := {"common": 0, "rare": 1, "epic": 2, "legend": 3}
const PEACH := Color("#f4c7a1")
const LAV := Color("#c9a6dc")
const MINT := Color("#bfe3c8")
const INK := Color("#1a1320")
const BONE := Color("#efe3d3")
const EMBER := Color("#ff9a3c")
const GOLD := Color("#ffd36a")
const CARD_ASP := 1.5
static var FRAME := "ornate"
## 15 Dec: reveal cards wear the battle card's frame v2 (painted gold / shiny / alt variants),
## the band crest in the top socket and the plant's water / attack / health in the spine sockets
static var V2 := true
const BR := preload("res://scripts/battle/battle_rules.gd")
const SP_TYPE := {"daisy": "epic", "pitcher": "doom", "dandelion": "pit", "flytrap": "epic", "snowdrop": "grim",
	"cactus": "pit", "sunflower": "doom", "thistle": "pit", "rose": "epic", "moss": "grim",
	"nightshade": "grim", "hush_tulip": "epic", "ballad_iris": "epic", "fern": "pit"}
## Ten-card pack (Nero 14 Dec 10:50 + card A 11:12): a ten-pull is ONE pack. Tear it, then flick the
## cards off a face-down stack one by one, best last (4★/5★ keep their focus and full-screen moment);
## each flicked card flies to a row at the top, and the haul spreads into the grid at the end.
## false = the 10 Dec ten-packets grid.
## Pull look (14 Dec feel pass): "plain" (dark stall, tiny haul row), "spot" (a beam in the top card's
## own colour, haul in two big rows) or "crowd" (spot + the painted skeleton fans cheering by rarity).
static var PULL_LOOK := "crowd"
## How a packet opens (CG-055 patent check): "burst" = it swells and bursts into seeds and petals,
## no tear; "tear" = the old strip torn off the top.
static var OPEN_STYLE := "dig"   # Nero 15:52 "Then, don't use packs!": "dig" = cards buried in soil, swipe to dig them up
static var PACK_TEN := true   # "ornate" (riveted thorn-iron), "thin" (slim metal) or "full" (full-bleed)

const SEED_SHOUTS := [
	"I WAS BORN IN A PACKET. I WILL DIE IN BATTLE.",
	"WHO OPENED ME? ...THANK YOU. NOW KNEEL.",
	"SOIL. WATER. WAR.",
	"THREE OF US. ONE ARMY.",
	"I SMELL A GARDEN. I SMELL CONQUEST.",
	"PLANT ME OR FACE ME.",
]
const GRIMGOR := {
	"common": "\"Fine. Take it. I have nine more.\"",
	"rare": "\"That one was my favourite. Was.\"",
	"epic": "\"No. Not that one. ...Fine. FINE.\"",
}
## Single pulls are one of a kind (Nero 11:13, decided 11:39): each gets a personality trait and a
## variant: common (most), alternate colour (recoloured art and frame) or shiny (rainbow foil frame,
## and a shiny frame round the stars). Looks only: no stats, no paid chance, odds shown in the shop.
const VAR_ODDS := {"shiny": 0.03, "alt": 0.12}
const VAR_NAME := {"common": "COMMON", "alt": "ALTERNATE COLOUR", "shiny": "SHINY"}
## alternate colours: art tint (can brighten a channel) and the frame/lip colour that goes with it
const ALT_TINT := [Color(0.72, 0.9, 1.3), Color(1.25, 0.72, 0.98), Color(0.82, 1.22, 0.72), Color(1.28, 1.0, 0.6)]
const ALT_FRAME := [Color("#5fb8ff"), Color("#ff6fcf"), Color("#8dff6a"), Color("#ffc246")]
static var FORCE_VAR := ""   # tests: force a variant
const TRAITS := ["LOUD", "SHY", "GRUMPY", "DRAMATIC", "SLEEPY", "SHOW-OFF", "POLITE", "FERAL"]
const GOD_LINES := ["NICE PULL.", "\\m/  RESPECT.", "GOOD TASTE, LITTLE ONE.", "THAT ONE ROCKS."]

var panel
var results: Array = []
var multi := false
var cards: Array = []        # {r, rank, col, slot: Rect2, state, t, flip, art, cover, line, done_focus}
var best := "common"
var col := Color.WHITE       # the best colour (backdrop tint)

var phase := "deal"          # deal, ready, show
var age := 0.0
var pt := 0.0
var parts: Array = []
var strips: Array = []
var shake := 0.0
var flash := 0.0
var flash_col := Color.WHITE
var queue: Array = []        # card indexes waiting for their focus moment
var focus := -1              # card index on stage
var fk := 0.0                # 0..1 lift to the stage
var ft := 0.0                # time on stage
var f_back := false          # returning to the slot
var tilt := 0.0
var tilt_to := 0.0
var god := 0.0
var god_line := ""
var _drag := false
var _drag_pts: Array = []
var _ripall := false
var _ripall_t := 0.0
var _ft: Font
var _fa: Font
var _crack: AudioStream
var _ended := false
var _pk_tex: Texture2D
var _tear_f := 0.106
var _god_tex: Texture2D
var _god_eyes: Texture2D
var _tex_cache := {}
var _stall: Texture2D
var _sting: AudioStream
var trail: Array = []        # the finger's glowing swipe trail: [pos, life]
var moment := -1.0           # time into the 5★ full-screen moment, -1 when none
var _slammed := false
## 15 Dec: 4★ and 5★ pulls open with the ticket cut-in Nero approved for ultimates (scripts/fx/cut_in.gd).
static var TICKET_CUT := true
const CUT := preload("res://scripts/fx/cut_in.gd")
var cut_t := -1.0
var cut_prev := -1.0
var cut_i := -1
var cut_focus := false     # true: the cut-in was started by _start_focus, so it hands back to it
var pack := {}               # the ten-card pack: {state: sealed|torn, t}
var stack_i := 0             # next card to come off the stack
var mode := "stack"          # stack | fan | setlist (Nero 11:13: all three approved; Settings picks)
var _sp := Vector2.ZERO      # where a press on the stack began
const MOMENT_LEN := 4.8


func setup(p, res: Array, _taken := false) -> void:
	panel = p
	results = res
	multi = res.size() > 1
	var order := res.duplicate()
	order.sort_custom(func(a, b): return RANK[a.rarity] < RANK[b.rarity])
	best = order[-1].rarity
	col = panel._rcol(best)
	_ft = panel.style.get("title_font") if panel.style.get("title_font") != null else ThemeDB.fallback_font
	_fa = panel.style.get("accent_font") if panel.style.get("accent_font") != null else _ft
	_crack = load("res://assets/audio/crack.wav") if ResourceLoader.exists("res://assets/audio/crack.wav") else null
	_pk_tex = _tex("res://assets/merch/rip/seed_packet.png")
	_god_tex = _tex(preload("res://scripts/featured.gd").styled("res://assets/merch/rip/god_peek.png"))
	var _ge := preload("res://scripts/featured.gd").styled("res://assets/merch/rip/god_peek_eyes.png")
	# the glowing eyes sit on the painting's face: a drawn God without its own eyes layer goes without
	_god_eyes = _tex(_ge) if _ge.contains("_cel") or not preload("res://scripts/featured.gd").styled("res://assets/merch/rip/god_peek.png").contains("_cel") else null
	_stall = _tex(preload("res://scripts/featured.gd").styled("res://assets/merch/stall_backdrop.jpg"))
	_sting = load("res://assets/audio/legend_moment.wav") if ResourceLoader.exists("res://assets/audio/legend_moment.wav") else null
	for r in order:
		var c := {"r": r, "rank": RANK[r.rarity], "col": panel._rcol(r.rarity), "state": "fly", "t": 0.0, "flip": 0.0, "line": _line_for(r), "done_focus": false}
		var a := _art_for(r)
		c["art"] = a[0]
		c["cover"] = a[1]
		cards.append(c)
	if multi and PACK_TEN:
		mode = "stack"
		for ch in get_tree().root.get_children():
			if ch.has_method("_write_save") and "save" in ch:
				mode = str(ch.save.get("pack_mode", "stack"))
		if mode not in ["stack", "fan", "setlist"]:
			mode = "stack"
		phase = "pack"
		pack = {"state": "sealed", "t": 0.0}
		for c in cards:
			c.state = "stack"
	if not multi and not _taken and not cards.is_empty():
		_press(cards[0])
	mouse_filter = Control.MOUSE_FILTER_STOP
	var skip: Button = panel._button("Skip", _end, false, 14)
	skip.size = Vector2(96, 40)
	skip.name = "Skip"
	add_child(skip)
	if multi:
		var ra: Button = panel._button("Flip all" if PACK_TEN else "Rip all", _rip_all, true, 16)
		ra.size = Vector2(150, 52)
		ra.name = "RipAll"
		add_child(ra)
	god_line = GOD_LINES[randi() % GOD_LINES.size()]
	panel._play("toss")


func _main():
	for ch in get_tree().root.get_children():
		if ch.has_method("_write_save") and "save" in ch:
			return ch
	return null

func _press(c: Dictionary) -> void:
	var mm = _main()
	var n := 1
	if mm != null:
		n = int(mm.save.get("press_n", 0)) + 1
		mm.save["press_n"] = n
	var roll := randf()
	var vr := "shiny" if roll < VAR_ODDS.shiny else ("alt" if roll < VAR_ODDS.shiny + VAR_ODDS.alt else "common")
	if FORCE_VAR != "":
		vr = FORCE_VAR
	var pr := {"id": str(c.r.id), "n": n, "var": vr, "tint": randi() % ALT_TINT.size(), "trait": TRAITS[randi() % TRAITS.size()]}
	c["press"] = pr
	if mm != null:
		var lst: Array = mm.save.get("pressings", [])
		lst.append(pr)
		mm.save["pressings"] = lst
		mm._write_save()

## Shiny pulls keep a rainbow light sweeping over the card with the tilt.
func _draw_press(r: Rect2, c: Dictionary, a: float) -> void:
	var pr: Dictionary = c.press
	if str(pr.get("var", "")) != "shiny":
		return
	var sw := r.size.x * 0.22
	for k in 2:
		var x0 := r.position.x + fmod(age * 120.0 + tilt * 160.0 + k * r.size.x * 0.7, r.size.x + sw * 2.0) - sw
		var sk := r.size.y * 0.35
		var pts := PackedVector2Array([Vector2(x0, r.position.y), Vector2(x0 + sw, r.position.y), Vector2(x0 + sw - sk, r.end.y), Vector2(x0 - sk, r.end.y)])
		for i in pts.size():
			pts[i].x = clampf(pts[i].x, r.position.x + 6, r.end.x - 6)
		if pts[1].x - pts[0].x > 1.0 or pts[2].x - pts[3].x > 1.0:
			draw_colored_polygon(pts, Color(Color.from_hsv(fmod(age * 0.2 + k * 0.5, 1.0), 0.35, 1.0), 0.14 * a))

## A border that runs through the rainbow, cycling with time (shiny frames).
func _rainbow_rect(r: Rect2, w: float, a: float, ph: float) -> void:
	var n := 18
	var edges := [[r.position, Vector2(r.end.x, r.position.y)], [Vector2(r.end.x, r.position.y), r.end], [r.end, Vector2(r.position.x, r.end.y)], [Vector2(r.position.x, r.end.y), r.position]]
	var j := 0
	for e in edges:
		for i in n:
			var p0: Vector2 = e[0].lerp(e[1], float(i) / n)
			var p1: Vector2 = e[0].lerp(e[1], float(i + 1) / n)
			draw_line(p0, p1, Color(Color.from_hsv(fmod(ph + j / (4.0 * n), 1.0), 0.45, 1.0), a), w)
			j += 1

## Alternate colour and shiny frames, drawn over the card's own frame (card-local transform).
func _draw_variant(lr: Rect2, ar: Rect2, c: Dictionary, a: float, face: bool) -> void:
	if not face or not c.has("press"):
		return
	var pr: Dictionary = c.press
	var vr := str(pr.get("var", "common"))
	if vr == "common":
		return
	var w := maxf(2.0, lr.size.x * 0.022)
	# hug the painted frame's real edge (it has a clear margin)
	if FRAME == "ornate" and _frame_tex(false) != null:
		lr = lr.grow(-lr.size.x * 0.03)
	if vr == "alt":
		var fc: Color = ALT_FRAME[int(pr.get("tint", 0)) % ALT_FRAME.size()]
		draw_rect(lr.grow(-w * 0.5), Color(fc, 0.95 * a), false, w)
		draw_rect(lr.grow(-w * 1.6), Color(fc.darkened(0.5), 0.8 * a), false, maxf(1.0, w * 0.4))
		return
	# shiny: a rainbow foil frame, silver inside it, and twinkles on the corners
	_rainbow_rect(lr.grow(-w * 0.5), w * 1.4, 0.95 * a, age * 0.25)
	draw_rect(lr.grow(-w * 1.5), Color(0.9, 0.93, 1.0, 0.85 * a), false, maxf(1.0, w * 0.45))
	for q in [lr.position, Vector2(lr.end.x, lr.position.y), lr.end, Vector2(lr.position.x, lr.end.y)]:
		var tw := 0.5 + 0.5 * sin(age * 4.0 + q.x * 0.03 + q.y * 0.02)
		var gs := lr.size.x * 0.05 * (0.6 + 0.6 * tw)
		draw_line(q - Vector2(gs, 0), q + Vector2(gs, 0), Color(1, 1, 1, 0.9 * a), 2.0)
		draw_line(q - Vector2(0, gs), q + Vector2(0, gs), Color(1, 1, 1, 0.9 * a), 2.0)
	# the shiny frame round the stars
	var st: int = STARS[c.r.rarity]
	var sr := ar.size.x * 0.055
	var sf := Rect2(Vector2(ar.get_center().x - st * sr * 1.15 - sr * 0.5, ar.position.y + sr * 0.1), Vector2(st * sr * 2.3 + sr * 1.0, sr * 2.6))
	_rainbow_rect(sf, maxf(2.0, sr * 0.22), a, age * 0.4 + 0.5)
	draw_rect(sf.grow(-sr * 0.22), Color(1, 1, 1, 0.6 * a), false, 1.0)
	var tw2 := 0.5 + 0.5 * sin(age * 6.0)
	for q2 in [sf.position, sf.end]:
		var g2 := sr * 0.7 * (0.5 + tw2)
		draw_line(q2 - Vector2(g2, 0), q2 + Vector2(g2, 0), Color(1, 1, 1, 0.9 * a), 1.5)
		draw_line(q2 - Vector2(0, g2), q2 + Vector2(0, g2), Color(1, 1, 1, 0.9 * a), 1.5)

func _tex(path: String) -> Texture2D:
	if path == "" or not ResourceLoader.exists(path):
		return null
	if not _tex_cache.has(path):
		_tex_cache[path] = load(path)
	return _tex_cache[path]


## The card art: a featured full painting, else the species' painterly v3 card, else the item's own
## small art on a rarity backdrop. Returns [texture, cover?].
func _art_for(r: Dictionary) -> Array:
	var it: Dictionary = panel.gacha.item(r.id) if panel.gacha != null else {}
	var path := str(it.get("art", ""))
	if path.contains("/banners/") or path.ends_with("_full.jpg"):
		return [_tex(path), true]
	var sp := str(it.get("seeds", it.get("species", "")))
	if sp == "" and str(r.id).begins_with("seed_"):
		sp = str(r.id).substr(5)
	var cp := "res://assets/merch/cards/%s.jpg" % sp
	if sp != "" and ResourceLoader.exists(cp):
		return [_tex(cp), true]
	return [panel._item_art(r.id), false]


func _line_for(r: Dictionary) -> String:
	var it: Dictionary = panel.gacha.item(r.id) if panel.gacha != null else {}
	var own := str(it.get("shout", ""))
	if own != "":
		return own
	if str(r.id).begins_with("seed_") or it.has("seeds"):
		return SEED_SHOUTS[randi() % SEED_SHOUTS.size()]
	if r.rarity == "legend":
		return "\"%s\"" % panel.look.get("lines", {}).get("legend", "I didn't hoard it. It hoarded me.")
	return GRIMGOR.get(r.rarity, GRIMGOR.common)


func _short(n: String) -> String:
	var i := n.find("packet: ")
	if i >= 0:
		return n.substr(i + 8)
	return n.replace("Pennant: ", "")


# --- layout ---------------------------------------------------------------

func _grid_card() -> Vector2:
	var w := minf((size.x - 48.0 - 4 * 12.0) / 5.0, (size.y * 0.62 - 22.0) / 2.0 / CARD_ASP)
	return Vector2(w, w * CARD_ASP)


func _stage_rect() -> Rect2:
	var h := minf(size.y * 0.6, size.x * 0.74 * CARD_ASP)
	var w := h / CARD_ASP
	return Rect2(Vector2(size.x * 0.5 - w * 0.5, size.y * 0.47 - h * 0.5), Vector2(w, h))


func _stack_rect() -> Rect2:
	var h := minf(size.y * 0.48, size.x * 0.6 * CARD_ASP)
	var w := h / CARD_ASP
	return Rect2(Vector2(size.x * 0.5 - w * 0.5, size.y * 0.56 - h * 0.5), Vector2(w, h))

func _row_slot(i: int) -> Rect2:
	if PULL_LOOK != "plain":
		# two rows of five, big enough to read while the stack is still going
		var w2 := minf(size.x * 0.14, 104.0)
		var h2 := w2 * CARD_ASP
		var gx := 8.0
		var x0 := size.x * 0.5 - (5 * w2 + 4 * gx) * 0.5
		var top := _stack_rect().position.y - 2 * h2 - 34.0
		return Rect2(Vector2(x0 + (i % 5) * (w2 + gx), top + (i / 5) * (h2 + 8.0)), Vector2(w2, h2))
	var w := (size.x - 40.0 - 9 * 6.0) / 10.0
	return Rect2(Vector2(20.0 + i * (w + 6.0), size.y * 0.1), Vector2(w, w * CARD_ASP))

func _fan_slot(i: int) -> Rect2:
	var n := cards.size()
	var w := minf(size.x * 0.2, 150.0)
	var h := w * CARD_ASP
	var step := (size.x - 40.0 - w) / maxf(n - 1, 1)
	var off := float(i) - (n - 1) / 2.0
	return Rect2(Vector2(20.0 + i * step, size.y * 0.5 - h * 0.5 + off * off * 4.0), Vector2(w, h))

func _list_slot(i: int) -> Rect2:
	var rowh := minf((size.y * 0.72) / 10.0, 96.0)
	var h := rowh - 8.0
	return Rect2(Vector2(size.x * 0.16, size.y * 0.16 + i * rowh), Vector2(h / CARD_ASP, h))

func _slot(i: int) -> Rect2:
	if multi and PACK_TEN and i < cards.size():
		var c: Dictionary = cards[i]
		if mode == "fan" and phase in ["pack", "stack"]:
			return _fan_slot(i)
		if mode == "setlist" and phase in ["pack", "stack"]:
			return _list_slot(i)
		if mode == "setlist" and phase == "show":
			var k2 := 1.0 - pow(1.0 - clampf(pt / 0.45, 0.0, 1.0), 3.0)
			var a2 := _list_slot(i)
			var b2 := _grid_slot(i)
			return Rect2(a2.position.lerp(b2.position, k2), a2.size.lerp(b2.size, k2))
		if mode == "fan" and phase == "show":
			var k3 := 1.0 - pow(1.0 - clampf(pt / 0.45, 0.0, 1.0), 3.0)
			var a3 := _fan_slot(i)
			var b3 := _grid_slot(i)
			return Rect2(a3.position.lerp(b3.position, k3), a3.size.lerp(b3.size, k3))
		if c.get("top", false) or c.state == "stack":
			return _stack_rect()
		if phase in ["pack", "stack"]:
			return _row_slot(i)
		if phase == "show":
			var k := clampf(pt / 0.45, 0.0, 1.0)
			k = 1.0 - pow(1.0 - k, 3.0)
			var a := _row_slot(i)
			var b := _grid_slot(i)
			return Rect2(a.position.lerp(b.position, k), a.size.lerp(b.size, k))
	return _grid_slot(i)

func _grid_slot(i: int) -> Rect2:
	if not multi:
		return _stage_rect()
	var cs := _grid_card()
	var gap := Vector2(12, 22)
	var w := 5 * cs.x + 4 * gap.x
	var h := 2 * cs.y + gap.y
	var o := Vector2(size.x * 0.5 - w * 0.5, size.y * 0.47 - h * 0.5)
	return Rect2(o + Vector2((i % 5) * (cs.x + gap.x), int(i / 5) * (cs.y + gap.y)), cs)


func _place_buttons() -> void:
	var s = get_node_or_null("Skip")
	if s != null:
		s.position = Vector2(size.x - 110, 14)
	var ra = get_node_or_null("RipAll")
	if ra != null:
		if PACK_TEN:
			ra.position = Vector2(size.x * 0.5 - ra.size.x * 0.5, _stack_rect().end.y + 64.0)
			ra.visible = phase == "stack" and focus < 0 and moment < 0.0 and stack_i < cards.size() - 1 and not _ripall
			if mode == "fan":
				ra.position.y = _fan_slot(0).end.y + 120.0
			elif mode == "setlist":
				ra.position = Vector2(size.x * 0.5 - ra.size.x * 0.5, size.y * 0.95)
		else:
			ra.position = Vector2(size.x * 0.5 - ra.size.x * 0.5, _slot(9).end.y + 70.0)
			ra.visible = phase == "ready" and focus < 0 and _sealed() > 1


func _sealed() -> int:
	var n := 0
	for c in cards:
		if c.state in ["fly", "sealed"]:
			n += 1
	return n


# --- flow -----------------------------------------------------------------

func _process(dt: float) -> void:
	age += dt
	pt += dt
	if cut_t >= 0.0:
		_cut_tick(dt)
		return
	_place_buttons()
	for i in cards.size():
		var c: Dictionary = cards[i]
		c.t += dt
		match c.state:
			"fly":
				if c.t >= 0.35 + i * (0.06 if multi else 0.0):
					c.state = "sealed"
					c.t = 0.0
					shake = maxf(shake, 0.08)
					_dust(_slot(i))
			"sealed":
				if randf() < dt * (2.0 + 4.0 * c.rank):
					var r := _slot(i)
					_spark(Vector2(randf_range(r.position.x + 8, r.end.x - 8), r.position.y + r.size.y * 0.12), Vector2(randf_range(-30, 30), randf_range(-110, -40)), c.col, 0.6)
			"ripped":
				# the empty packet falls away and a face-down card waits, then flips
				if c.t >= 0.28 and TICKET_CUT and int(c.rank) >= 1 and cut_i != i:
					# 15 Dec: a 4★/5★ shows its ticket cut-in before the card turns over
					cut_i = i
					cut_t = 0.0
					cut_prev = -1.0
					cut_focus = false
					return
				if c.t >= 0.28:
					c.state = "flip"
					c.t = 0.0
			"flip":
				c.flip = minf(1.0, c.t / (0.26 if c.rank == 0 else 0.38))
				if c.flip >= 1.0:
					c.state = "open"
					c.t = 0.0
					_landed(i)
			"toss":
				if c.t >= 0.32:
					c.state = "open"
					c.t = 0.3
					_dust(_slot(i))
	if phase in ["pack", "stack"]:
		_pack_tick(dt)
	if phase == "deal" and cards.all(func(c): return c.state != "fly"):
		phase = "ready"
		pt = 0.0
	if _ripall and focus < 0:
		_ripall_t -= dt
		if _ripall_t <= 0.0:
			var nxt := _next_sealed()
			if nxt < 0:
				_ripall = false
			else:
				_rip(nxt)
				_ripall_t = 0.16 if nxt < cards.size() - 1 else 0.0
				if nxt == cards.size() - 2 and cards[-1].rank >= 1:
					_ripall_t = 0.55   # the best one waits a beat
	var tk: Array = []
	for q in trail:
		q[1] -= dt
		if q[1] > 0.0:
			tk.append(q)
	trail = tk
	if moment >= 0.0:
		moment += dt
		if moment >= 0.72 and not _slammed:
			_slammed = true
			shake = 0.3
			flash = 0.5
			flash_col = GOLD
		if randf() < dt * 60.0:
			_add("flame", Vector2(randf() * size.x, size.y + 10), Vector2(randf_range(-30, 30), randf_range(-420, -220)), EMBER.lerp(GOLD, randf()), randf_range(1.0, 1.8), randf_range(3, 7))
		if moment >= MOMENT_LEN:
			moment = -1.0
		shake = maxf(0.0, shake - dt)
		flash = maxf(0.0, flash - dt * 2.4)
		position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 12.0 * shake if shake > 0.0 else Vector2.ZERO
		_tick_parts(dt)
		queue_redraw()
		return
	# the stage
	if focus < 0 and not queue.is_empty():
		_start_focus(queue.pop_front())
	if focus >= 0:
		ft += dt
		fk = maxf(0.0, fk - dt / 0.35) if f_back else minf(1.0, fk + dt / 0.45)
		tilt = lerpf(tilt, tilt_to, minf(1.0, dt * 6.0))
		if not f_back:
			tilt_to = sin(age * 0.9) * 0.6 if not _drag else tilt_to
		var fc: Dictionary = cards[focus]
		if fc.rank >= 2:
			god = minf(1.0, god + dt * 1.3)
			if randf() < dt * 30.0 and not f_back:
				_pyro(fc.col)
		if f_back and fk <= 0.0:
			focus = -1
			god = 0.0
	if phase == "ready" and _sealed() == 0 and focus < 0 and queue.is_empty() and cards.all(func(c): return c.state == "open"):
		phase = "show"
		pt = 0.0
	shake = maxf(0.0, shake - dt)
	flash = maxf(0.0, flash - dt * 2.4)
	position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 12.0 * shake if shake > 0.0 else Vector2.ZERO
	var keep: Array = []
	for s in strips:
		s.v.y += 1500.0 * dt
		s.p += s.v * dt
		s.rot += s.rs * dt
		if s.p.y < size.y + 300:
			keep.append(s)
	strips = keep
	_tick_parts(dt)
	queue_redraw()


func _pack_tick(dt: float) -> void:
	pack.t += dt
	if phase == "pack" and pack.state == "sealed" and randf() < dt * 10.0:
		var r := _stack_rect()
		_spark(Vector2(randf_range(r.position.x + 10, r.end.x - 10), r.position.y + r.size.y * _pk_h(r) * _tear_f + 20), Vector2(randf_range(-40, 40), randf_range(-160, -60)), col, 0.7)
	if phase != "stack":
		return
	if stack_i >= cards.size():
		if focus < 0 and queue.is_empty() and moment < 0.0 and cards.all(func(c): return c.state == "open"):
			phase = "show"
			pt = 0.0
			_ripall = false
		return
	if mode != "stack":
		if focus < 0 and queue.is_empty() and moment < 0.0 and cards.all(func(c): return c.state == "open"):
			phase = "show"
			pt = 0.0
			_ripall = false
			stack_i = cards.size()
			return
		if _ripall and focus < 0 and queue.is_empty() and moment < 0.0:
			_ripall_t -= dt
			if _ripall_t <= 0.0:
				_flip_next()
				_ripall_t = 0.22
		return
	var c: Dictionary = cards[stack_i]
	if c.state == "stack" and pack.t > (0.3 if stack_i == 0 else 0.14):
		c.state = "flip"
		c.t = 0.0
		c.flip = 0.0
		c.top = true
		_flip_sfx(c)
	elif _ripall and c.state == "open" and focus < 0 and queue.is_empty() and moment < 0.0:
		_ripall_t -= dt
		if _ripall_t <= 0.0:
			_toss()
			_ripall_t = 0.18 if stack_i < cards.size() - 1 else 0.5

## Fan and setlist: turn over the next face-down card (the setlist goes in order, best last).
func _flip_next() -> void:
	for i in cards.size():
		if cards[i].state == "stack":
			_flip(i)
			return

func _flip(i: int) -> void:
	var c: Dictionary = cards[i]
	if c.state != "stack" or focus >= 0 or not queue.is_empty() or moment >= 0.0:
		return
	c.state = "flip"
	c.t = 0.0
	c.flip = 0.0
	_flip_sfx(c)

## Dig sounds (sound thread, assets/audio/lane/dig_*): the mound cracks open; a 4★/5★ card comes up
## out of the soil with its own sound. Commons keep the soft paper flip (Nero 15:34 "noisy").
var _dig_snd := {}
func _dig_sfx(n: String, db := -3.0) -> bool:
	if OPEN_STYLE != "dig":
		return false
	if not _dig_snd.has(n):
		var p := "res://assets/audio/lane/%s.wav" % n
		_dig_snd[n] = load(p) if ResourceLoader.exists(p) else null
	if _dig_snd[n] == null:
		return false
	var a := AudioStreamPlayer.new()
	a.stream = _dig_snd[n]
	a.volume_db = db
	add_child(a)
	a.play()
	a.finished.connect(a.queue_free)
	return true

## Sound pass (15 Dec, Nero 01:05 "We just need it to sound good"): tools/fight_sfx.py makes the Merch
## Stand set in assets/audio/fx (variants _0, _1...). The dig crunches; the best card in the haul sets
## how long and bright the rise is when the soil cracks (tease); each 4/5-star card has its own reveal,
## rising with rarity (one chord strike, never a tune); the full-screen 5-star moment has its own sting
## and dips the music and everything else for a beat. Commons keep the quiet paper flip (14 Dec "noisy").
## MIX = each sound's level in dB (the files are all the same loudness).
const MIX := {"gacha_dig": -6.0, "gacha_land": -11.0, "gacha_tease_rare": -6.0, "gacha_tease_epic": -3.0,
	"gacha_tease_legend": -1.0, "gacha_rare": -3.0, "gacha_epic": 0.0, "gacha_legend": 2.0,
	"sting_epic": 1.0, "sting_legend": 3.0}
const REV := ["", "gacha_rare", "gacha_epic", "gacha_legend"]
var _fx := {}
func _snd(n: String, db := 0.0, pv := 0.04) -> bool:
	if not _fx.has(n):
		var rz := AudioStreamRandomizer.new()
		for i in 6:
			var fp := "res://assets/audio/fx/%s_%d.wav" % [n, i]
			if not ResourceLoader.exists(fp):
				break
			rz.add_stream(-1, load(fp))
		if rz.streams_count == 0:
			_fx[n] = null
		else:
			rz.playback_mode = AudioStreamRandomizer.PLAYBACK_RANDOM_NO_REPEATS if rz.streams_count >= 2 else AudioStreamRandomizer.PLAYBACK_RANDOM
			var pl := AudioStreamPlayer.new()
			pl.stream = rz
			pl.max_polyphony = 4
			var big := n.begins_with("sting") or n == "gacha_legend"
			pl.bus = &"SFX" if big or AudioServer.get_bus_index(&"Duckable") < 0 else &"Duckable"
			add_child(pl)
			_fx[n] = pl
	var a = _fx[n]
	if a == null:
		return false
	a.volume_db = float(MIX.get(n, -6.0)) + db
	(a.stream as AudioStreamRandomizer).random_pitch = 1.0 + pv
	a.play()
	if n.begins_with("sting") or n == "gacha_legend":
		for ch in get_tree().root.get_children():
			if ch.has_method("duck"):
				ch.duck(-8.0, 1.2 if n == "sting_legend" else 0.8, 0.8)
	return true

func _flip_sfx(c: Dictionary) -> void:
	if int(c.rank) >= 1 and _snd(REV[int(c.rank)]):
		return
	if int(c.rank) >= 1 and _dig_sfx("dig_reveal_rare" if int(c.rank) >= 2 else "dig_reveal", -6.0):
		return
	panel._play("flip")

## Tear the ten-card pack open.
func _tear_pack() -> void:
	if phase != "pack" or pack.state != "sealed":
		return
	pack.state = "torn"
	pack.t = 0.0
	phase = "stack"
	var r := _stack_rect()
	var ph := r.size.y * _pk_h(r)
	var top := r.position.y + (r.size.y - ph) * 0.5
	if OPEN_STYLE == "tear":
		strips.append({"p": Vector2(r.position.x, top), "w": r.size.x, "h": ph * _tear_f, "v": Vector2(420.0, -760.0), "rot": 0.0, "rs": 6.0})
	shake = 0.3
	flash = 0.8
	flash_col = col
	if not _snd("gacha_dig") and not _dig_sfx("dig_crack") and _crack != null:
		var a := AudioStreamPlayer.new()
		a.stream = _crack
		add_child(a)
		a.play()
		a.finished.connect(a.queue_free)
	if RANK[best] < 1 or not _snd("gacha_tease_" + ("rare" if RANK[best] == 1 else ("epic" if RANK[best] == 2 else "legend")), 0.0, 0.0):
		panel._play(best)
	var m := Vector2(r.get_center().x, top + ph * _tear_f)
	if OPEN_STYLE != "tear":
		m = r.get_center() + (Vector2(0, r.size.y * 0.2) if OPEN_STYLE == "dig" else Vector2.ZERO)
	for j in 60:
		var ang := randf_range(-PI * 0.95, -PI * 0.05)
		var dirt2 := OPEN_STYLE == "dig" and j % 3 != 0
		_add("spark" if j % 3 == 0 else "petal", m, Vector2(cos(ang), sin(ang)) * randf_range(220, 700), Color(0.3, 0.2, 0.13).lerp(col, randf() * 0.15) if dirt2 else col.lerp(GOLD, randf() * 0.5), 1.2, randf_range(4, 11))
	if RANK[best] >= 2:
		for j in 4:
			_bolt(m, m + Vector2(randf_range(-size.x * 0.4, size.x * 0.4), randf_range(-size.y * 0.4, -size.y * 0.15)), col)

## Flick the top card to the haul row; the next one turns over.
func _toss() -> void:
	if stack_i >= cards.size():
		return
	var c: Dictionary = cards[stack_i]
	if c.state != "open" or focus >= 0 or not queue.is_empty():
		return
	c.from = _stack_rect()
	c.top = false
	c.state = "toss"
	c.t = 0.0
	stack_i += 1
	pack.t = 0.12
	panel._play("toss")

func _next_sealed() -> int:
	for i in cards.size():
		if cards[i].state == "sealed":
			return i
	return -1


func _rip_all() -> void:
	if phase == "stack":
		_ripall = true
		_ripall_t = 0.0
		return
	if phase != "ready":
		return
	_ripall = true
	_ripall_t = 0.0


func _rip(i: int) -> void:
	var c: Dictionary = cards[i]
	if c.state != "sealed":
		return
	c.state = "ripped"
	c.t = 0.0
	var r := _slot(i)
	var ty := r.position.y + r.size.y * _pk_h(r) * _tear_f
	var dir := 1.0 if randf() < 0.5 else -1.0
	if OPEN_STYLE == "tear":
		strips.append({"p": r.position, "w": r.size.x, "h": r.size.y * _pk_h(r) * _tear_f, "v": Vector2(dir * 380.0, -700.0), "rot": 0.0, "rs": dir * 7.0})
	else:
		for j in 26:
			var ang := randf() * TAU
			var dirt := OPEN_STYLE == "dig" and j % 3 != 0
			_add("spark" if j % 3 == 0 else "petal", r.get_center() + Vector2(0, r.size.y * 0.2), Vector2(cos(ang) * 0.8, -absf(sin(ang))) * randf_range(200, 560), Color(0.3, 0.2, 0.13).lerp(c.col, randf() * 0.15) if dirt else c.col.lerp(GOLD, randf() * 0.4), 1.0, randf_range(3, 9))
	shake = maxf(shake, (0.1 if multi else 0.25) + 0.06 * c.rank)
	flash = maxf(flash, 0.35 + 0.2 * c.rank if multi else 1.0)
	flash_col = c.col
	if not _snd("gacha_dig", -3.0 if multi else 0.0, 0.08) and not _dig_sfx("dig_crack") and _crack != null:
		var a := AudioStreamPlayer.new()
		a.stream = _crack
		a.volume_db = -4.0 if multi else 0.0
		add_child(a)
		a.play()
		a.finished.connect(a.queue_free)
	if int(c.rank) < 1 or not _snd(REV[int(c.rank)], -3.0 if multi else 0.0):
		panel._play(c.r.rarity)
	var m := Vector2(r.get_center().x, ty)
	var k := r.size.x / 300.0
	for j in int((18 + 18 * c.rank) * (0.6 if multi else 1.6)):
		var ang := randf_range(-PI * 0.95, -PI * 0.05)
		var v := Vector2(cos(ang), sin(ang)) * randf_range(200, 640) * clampf(k * 2.0, 0.6, 1.3)
		match c.r.rarity:
			"common": _add("leaf", m, v, MINT.lerp(Color("#7fc08f"), randf()), 1.2, randf_range(6, 12))
			"rare": _add("petal", m, v * 0.7, LAV.lerp(BONE, randf() * 0.4), 1.6, randf_range(7, 13))
			_: _add("spark", m, v * 1.2, c.col.lerp(GOLD, randf()), 1.0, 3)
	if c.rank >= 2:
		for j in 4:
			_bolt(m, m + Vector2(randf_range(-size.x * 0.4, size.x * 0.4), randf_range(-size.y * 0.4, -size.y * 0.15)), c.col)


func _landed(i: int) -> void:
	var c: Dictionary = cards[i]
	var r := _slot(i)
	for k in 8 + 8 * c.rank:
		var a := randf() * TAU
		_add("spark", r.get_center(), Vector2(cos(a), sin(a)) * randf_range(120, 360), c.col, 0.5, 2)
	if c.rank >= 1:
		_snd("gacha_land", 0.0, 0.1)
	if not multi or c.rank >= 1:
		queue.append(i)


func _start_focus(i: int) -> void:
	if TICKET_CUT and cut_i != i and int(cards[i].rank) >= 1:
		cut_i = i
		cut_t = 0.0
		cut_prev = -1.0
		cut_focus = true
		return
	focus = i
	fk = 0.0
	ft = 0.0
	f_back = false
	god = 0.0
	var c: Dictionary = cards[i]
	if c.rank >= 2:
		# the full-screen moment comes first: art, name, rarity, the shout, its song
		moment = 0.0
		_slammed = false
		parts.clear()
		if _snd("sting_legend" if c.r.rarity == "legend" else "sting_epic", 0.0, 0.0):
			pass
		elif _sting != null:
			var ap := AudioStreamPlayer.new()
			ap.stream = _sting
			add_child(ap)
			ap.play()
			ap.finished.connect(ap.queue_free)
		else:
			panel._play("legend")
		return
	if c.rank >= 1:
		# multi: the card already sang when it turned over, so its close-up stays quiet
		if multi or not _snd(REV[int(c.rank)]):
			if not multi:
				panel._play(c.r.rarity)
		flash = 0.6
		flash_col = c.col
		shake = 0.15 + 0.1 * c.rank


func _leave_focus() -> void:
	if focus < 0:
		return
	if not multi:
		# a single pull ends here
		_end()
		return
	cards[focus].done_focus = true
	f_back = true


func _end() -> void:
	if _ended:
		return
	_ended = true
	set_process(false)
	done.emit()


func _gui_input(e: InputEvent) -> void:
	var press: bool = e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT
	if moment >= 0.0:
		if press and e.pressed and moment > 0.5:
			moment = -1.0
		accept_event()
		return
	if focus >= 0:
		if press and e.pressed:
			_drag = true
		elif press and not e.pressed:
			_drag = false
			if ft > 0.5 and not f_back:
				_leave_focus()
		elif e is InputEventMouseMotion and _drag:
			tilt_to = clampf((e.position.x - size.x * 0.5) / (size.x * 0.4), -1.0, 1.0)
		accept_event()
		return
	if phase == "pack":
		if press and e.pressed:
			_drag = true
		elif press and not e.pressed:
			_drag = false
			if _stack_rect().has_point(e.position) and pack.t > 0.3:
				_tear_pack()
		elif e is InputEventMouseMotion and _drag:
			trail.append([e.position, 0.35])
			if _stack_rect().grow(20).has_point(e.position) and absf(e.relative.x) > 4.0 and pack.t > 0.3:
				_tear_pack()
		accept_event()
		return
	if phase == "stack":
		if press and e.pressed:
			_sp = e.position
			_ripall = false
		elif press and not e.pressed:
			if mode == "fan":
				for i in range(cards.size() - 1, -1, -1):
					if cards[i].state == "stack" and _fan_slot(i).grow(4).has_point(_sp):
						_flip(i)
						break
			elif mode == "setlist":
				_flip_next()
			elif _stack_rect().grow(40).has_point(_sp):
				_toss()
		accept_event()
		return
	if phase == "ready" or phase == "deal":
		if press and e.pressed:
			_drag = true
			_hit_rip(e.position)
		elif press and not e.pressed:
			_drag = false
		elif e is InputEventMouseMotion and _drag:
			_hit_rip(e.position)
			trail.append([e.position, 0.35])
		accept_event()
	elif phase == "show" and press and e.pressed:
		for i in cards.size():
			if _slot(i).has_point(e.position):
				queue.append(i)
				accept_event()
				return
		if pt > 0.4:
			_end()
		accept_event()


func _hit_rip(p: Vector2) -> void:
	for i in cards.size():
		if cards[i].state == "sealed" and _slot(i).grow(6).has_point(p):
			_rip(i)


# --- particles ------------------------------------------------------------

func _add(k: String, p: Vector2, v: Vector2, c: Color, life: float, s: float) -> void:
	parts.append({"k": k, "p": p, "v": v, "life": life, "max": life, "c": c, "s": s, "rot": randf() * TAU, "rs": randf_range(-6, 6)})


func _spark(p: Vector2, v: Vector2, c: Color, life: float) -> void:
	_add("spark", p, v, c, life, 2)


func _dust(r: Rect2) -> void:
	for i in 4 if multi else 12:
		var p := Vector2(randf_range(r.position.x, r.end.x), r.end.y)
		parts.append({"k": "dust", "p": p, "v": Vector2(randf_range(-120, 120), randf_range(-70, -20)), "life": 0.6, "max": 0.6, "c": Color(BONE, 0.3), "s": randf_range(6, 14), "rot": 0.0, "rs": 0.0})


func _bolt(a: Vector2, b: Vector2, c: Color) -> void:
	var pts := PackedVector2Array()
	for i in 9:
		var t := i / 8.0
		var q := a.lerp(b, t)
		if i > 0 and i < 8:
			q += Vector2(randf_range(-26, 26), randf_range(-16, 16))
		pts.append(q)
	parts.append({"k": "bolt", "pts": pts, "p": a, "v": Vector2.ZERO, "life": 0.35, "max": 0.35, "c": c.lerp(BONE, 0.4), "s": 4, "rot": 0.0, "rs": 0.0})


func _pyro(c: Color) -> void:
	for side in [0.06, 0.94]:
		var p := Vector2(size.x * side + randf_range(-30, 30), size.y + 10)
		_add("flame", p, Vector2(randf_range(-40, 40), randf_range(-900, -560)), EMBER.lerp(GOLD, randf()) if best == "legend" else c.lerp(EMBER, randf() * 0.6), randf_range(0.6, 1.0), randf_range(14, 26))


func _tick_parts(dt: float) -> void:
	var keep: Array = []
	for q in parts:
		q.life -= dt
		if q.life <= 0.0:
			continue
		var g := 0.0
		match q.k:
			"leaf": g = 520.0; q.v *= 1.0 - 1.2 * dt
			"petal": g = 160.0; q.v *= 1.0 - 2.0 * dt
			"spark": g = 380.0
			"dust": g = -20.0; q.v *= 1.0 - 3.0 * dt; q.s += dt * 30.0
			"flame": g = 200.0; q.s *= 1.0 - 0.9 * dt
		q.v.y += g * dt
		q.p += q.v * dt
		q.rot += q.rs * dt
		keep.append(q)
	parts = keep


# --- drawing --------------------------------------------------------------

func _draw() -> void:
	var dim := clampf(age / 0.3, 0.0, 1.0)
	var full := Rect2(-position, size)
	draw_rect(full, Color(INK, dim))
	if _stall != null:
		var bs := _stall.get_size()
		var kk := maxf(size.x / bs.x, size.y / bs.y) * 1.04
		draw_texture_rect(_stall, Rect2((size - bs * kk) * 0.5 + Vector2(sin(age * 0.2) * 6.0, 0), bs * kk), false, Color(0.55, 0.5, 0.6, 0.5 * dim))
		draw_polygon(PackedVector2Array([full.position, Vector2(full.end.x, full.position.y), full.end, Vector2(full.position.x, full.end.y)]),
			PackedColorArray([Color(INK, 0.55), Color(INK, 0.55), Color(INK, 0.9), Color(INK, 0.9)]))
	# a soft spotlight from above, tinted by the best pull (honest: it's the best one's colour)
	for i in 6:
		draw_circle(Vector2(size.x * 0.5, size.y * 0.42), size.x * (0.9 - i * 0.12), Color(col.darkened(0.5), 0.035 * dim))
	_draw_rays(Vector2(size.x * 0.5, size.y * 0.45), 0.5 if phase != "deal" else 0.2, col)
	if multi and PACK_TEN and phase in ["pack", "stack"] and PULL_LOOK != "plain" and mode == "stack":
		_draw_pull_stage()
	if multi and PACK_TEN and phase in ["pack", "stack"]:
		_draw_pack_phase()
	else:
		for i in cards.size():
			if i == focus:
				continue
			_draw_slot(i)
	for s in strips:
		_draw_strip(s)
	if focus >= 0:
		_draw_stage()
	_draw_trail()
	_draw_parts()
	_draw_texts()
	if moment >= 0.0 and focus >= 0:
		_draw_moment(cards[focus])
		_draw_parts()
	if flash > 0.0:
		draw_rect(full, Color(flash_col.lerp(Color.WHITE, 0.5), 0.5 * flash))
	if cut_t >= 0.0 and cut_i >= 0:
		_draw_cut(cards[cut_i])


## The top card stands in its own light: a beam from the rig in its rarity colour, a pool on the
## floor, dust in the beam; with "crowd" the painted skeleton fans below cheer harder the rarer it is.
func _draw_pull_stage() -> void:
	var sr := _stack_rect()
	var cc := col
	var rk := 0
	var fresh := 9.0
	if phase == "stack" and stack_i < cards.size():
		var tc: Dictionary = cards[stack_i]
		if tc.state in ["flip", "open"]:
			cc = tc.col
			rk = int(tc.rank)
			fresh = float(tc.t) if tc.state == "open" else 0.0
	var k := 0.55 + 0.25 * float(rk) + (0.35 * maxf(0.0, 1.0 - fresh / 0.6) if rk > 0 else 0.0)
	var top := Vector2(size.x * 0.5, -20.0)
	var fl := sr.end.y + 6.0
	for j in 5:
		var spread := sr.size.x * (0.42 + j * 0.13)
		draw_colored_polygon(PackedVector2Array([top + Vector2(-30 - j * 8, 0), top + Vector2(30 + j * 8, 0), Vector2(size.x * 0.5 + spread, fl), Vector2(size.x * 0.5 - spread, fl)]), Color(cc.lerp(BONE, 0.3), 0.06 * k))
	for j in 6:
		var rx := sr.size.x * (0.75 - j * 0.1)
		var ell := PackedVector2Array()
		for q in 24:
			var a := TAU * q / 24.0
			ell.append(Vector2(size.x * 0.5 + cos(a) * rx, fl + sin(a) * rx * 0.16))
		draw_colored_polygon(ell, Color(cc.lerp(BONE, 0.2), 0.09 * k))
	for j in 18:
		var ph := float(j) * 1.37
		var yy := fmod(age * (14.0 + j) + ph * 90.0, fl - 40.0) + 20.0
		var half := lerpf(30.0, sr.size.x * 0.6, yy / fl)
		var xx := size.x * 0.5 + sin(ph * 3.1 + age * 0.4) * half
		draw_circle(Vector2(xx, yy), 1.6 + fmod(ph, 1.5), Color(cc.lerp(BONE, 0.6), 0.18 + 0.1 * k))
	if PULL_LOOK != "crowd":
		return
	var pose := "idle"
	if rk >= 2:
		pose = "fly"
	elif rk >= 1:
		pose = "cheer"
	var base := size.y + 50.0
	for j in 7:
		var n := 1 + (j * 3) % 4
		var tx := _tex_cached("res://assets/battle/stage/fan%d_%s.png" % [n, pose])
		if tx == null:
			continue
		var sc := 0.78 + 0.08 * float((j * 5) % 3)
		var ts := tx.get_size() * sc
		var x := size.x * (j + 0.5) / 7.0 - ts.x * 0.5
		var bob := sin(age * (3.0 if pose == "idle" else 9.0) + j * 1.7) * (3.0 if pose == "idle" else 10.0)
		if pose == "fly":
			bob -= absf(sin(age * 6.0 + j)) * 26.0
		draw_texture_rect(tx, Rect2(Vector2(x, base - ts.y + bob + (j % 2) * 26.0), ts), false, Color(0.55 + 0.45 * k * 0.6, 0.5 + 0.4 * k * 0.6, 0.55 + 0.4 * k * 0.6, 0.95))


func _draw_trail() -> void:
	for i in range(1, trail.size()):
		var a: Array = trail[i - 1]
		var b: Array = trail[i]
		var k: float = b[1] / 0.35
		draw_line(a[0], b[0], Color(col.lerp(Color.WHITE, 0.6), 0.25 * k), 26.0 * k)
		draw_line(a[0], b[0], Color(1, 1, 1, 0.85 * k), 7.0 * k)
	if not trail.is_empty():
		draw_circle(trail[-1][0], 14.0, Color(1, 1, 1, 0.35))


## The 5★ moment (Nero 10:33: "a full-screen moment with the card name, the rarity, and a shout
## song"): a slash of light, the painting fills the screen and drifts, letterbox bars, the name
## slams in gold, the stars pop with the rarity, then the shout types itself out over the song.
func _draw_moment(c: Dictionary) -> void:
	var u := moment
	var full := Rect2(-position, size)
	var W := size.x
	var H := size.y
	draw_rect(full, Color(0, 0, 0, 1))
	var tex: Texture2D = c.art
	var ia := clampf((u - 0.22) / 0.3, 0.0, 1.0)
	if tex != null and ia > 0.0:
		var ts := tex.get_size()
		var z := 1.16 - 0.1 * clampf(u / MOMENT_LEN, 0.0, 1.0)
		var asp := W / H
		var reg := Rect2(Vector2.ZERO, ts)
		if ts.x / ts.y > asp:
			reg.size.x = ts.y * asp
		else:
			reg.size.y = ts.x / asp
		reg.size /= z
		reg.position = (ts - reg.size) * Vector2(0.5, 0.35) + Vector2(0, ts.y * 0.04 * clampf(u / MOMENT_LEN, 0.0, 1.0))
		reg.position = reg.position.clamp(Vector2.ZERO, ts - reg.size)
		draw_texture_rect_region(tex, full, reg, Color(1, 1, 1, ia))
	# grade: dark at the bottom for the type, a warm wash from the top
	draw_polygon(PackedVector2Array([Vector2(0, H * 0.45), Vector2(W, H * 0.45), Vector2(W, H), Vector2(0, H)]),
		PackedColorArray([Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.0), Color(INK, 0.95), Color(INK, 0.95)]))
	draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(W, 0), Vector2(W, H * 0.3), Vector2(0, H * 0.3)]),
		PackedColorArray([Color(EMBER, 0.25), Color(GOLD, 0.2), Color(EMBER, 0.0), Color(EMBER, 0.0)]))
	# light streaks
	for i in 6:
		var k := fmod(u * 0.35 + i * 0.17, 1.0)
		var x := lerpf(-W * 0.5, W * 1.2, k)
		draw_colored_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + 18, 0), Vector2(x + 18 - H * 0.5, H), Vector2(x - H * 0.5, H)]), Color(GOLD, 0.05))
	# the slash that opens it
	if u < 0.45:
		var k2 := clampf(u / 0.3, 0.0, 1.0)
		var w2 := lerpf(4.0, 160.0, k2)
		var al := 1.0 - clampf((u - 0.2) / 0.25, 0.0, 1.0)
		draw_colored_polygon(PackedVector2Array([Vector2(-W * 0.2, H * 0.7 + w2), Vector2(-W * 0.2, H * 0.7 - w2), Vector2(W * 1.2, H * 0.3 - w2), Vector2(W * 1.2, H * 0.3 + w2)]), Color(1, 0.95, 0.85, al))
	# the art desk's gold-thorn overlay frames the moment on phones; letterbox bars otherwise
	var ov := _tex_cached("res://assets/merch/cards/five_star_overlay.png")
	if ov != null and H > W:
		var ok := clampf(u / 0.4, 0.0, 1.0)
		draw_texture_rect(ov, Rect2(0, -H * 0.06 * (1.0 - ok), W, H * (1.0 + 0.12 * (1.0 - ok))), false, Color(1, 1, 1, ok))
	var lb := 0.0 if (ov != null and H > W) else H * 0.075 * clampf(u / 0.4, 0.0, 1.0)
	if lb <= 0.0:
		pass
	else:
		draw_rect(Rect2(0, 0, W, lb), Color.BLACK)
		draw_rect(Rect2(0, H - lb, W, lb), Color.BLACK)
		draw_line(Vector2(0, lb), Vector2(W, lb), Color(GOLD, 0.6), 2.0)
		draw_line(Vector2(0, H - lb), Vector2(W, H - lb), Color(GOLD, 0.6), 2.0)
	# the name slams in
	var nm := _short(str(c.r.name)).to_upper()
	var subt := ""
	var pi := nm.find(" (")
	if pi > 0:
		subt = nm.substr(pi + 2).trim_suffix(")")
		nm = nm.substr(0, pi)
	if u >= 0.7:
		var k3 := clampf((u - 0.7) / 0.18, 0.0, 1.0)
		var sc := lerpf(2.2, 1.0, 1.0 - pow(1.0 - k3, 3.0))
		var fs := _fit(nm, _ft, 84, W - 70.0)
		var ny := H * 0.67
		draw_set_transform(Vector2(W * 0.5, ny), 0.0, Vector2(sc, sc))
		for g in 3:
			draw_string_outline(_ft, Vector2(-W * 0.5, 0), nm, HORIZONTAL_ALIGNMENT_CENTER, W, fs, 18 - g * 5, Color(EMBER, 0.12 * k3))
		draw_string_outline(_ft, Vector2(-W * 0.5, 0), nm, HORIZONTAL_ALIGNMENT_CENTER, W, fs, 10, Color(INK, k3))
		draw_string(_ft, Vector2(-W * 0.5, 0), nm, HORIZONTAL_ALIGNMENT_CENTER, W, fs, Color(GOLD.lerp(Color.WHITE, 0.25 * (1.0 - k3)), k3))
		draw_set_transform(Vector2.ZERO)
		if subt != "":
			var sa := clampf((u - 0.95) * 5.0, 0.0, 1.0)
			draw_string_outline(_fa, Vector2(0, ny - fs - 6), subt, HORIZONTAL_ALIGNMENT_CENTER, W, 22, 6, Color(INK, sa))
			draw_string(_fa, Vector2(0, ny - fs - 6), subt, HORIZONTAL_ALIGNMENT_CENTER, W, 22, Color(BONE, sa))
		# rarity: stars pop, then the word
		var st: int = STARS[c.r.rarity]
		for j in st:
			var pop := clampf((u - 1.05 - j * 0.09) * 7.0, 0.0, 1.0)
			if pop <= 0.0:
				continue
			var p := Vector2(W * 0.5 + (j - (st - 1) * 0.5) * 54.0, ny + 52.0)
			_star(p, 24.0 * (1.0 + 0.5 * (1.0 - pop)), Color(INK, pop), 1.3)
			_star(p, 24.0 * (1.0 + 0.5 * (1.0 - pop)), Color(GOLD, pop), 1.0)
		var ra := clampf((u - 1.6) * 4.0, 0.0, 1.0)
		if ra > 0.0:
			var word := "%d-STAR %s" % [st, "LEGEND" if c.r.rarity == "legend" else "EPIC"]
			var sp := "  ".join(word.split(""))
			draw_string(_fa, Vector2(0, ny + 102.0), sp, HORIZONTAL_ALIGNMENT_CENTER, W, 18, Color(BONE, ra))
	# the shout types itself out
	if u >= 1.9:
		var line: String = c.line
		var nch := clampi(int((u - 1.9) * 34.0), 0, line.length())
		var shown := line.substr(0, nch)
		var jit := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * (2.0 if nch < line.length() else 0.6)
		var fs2 := 30
		var lw := W - 90.0
		draw_multiline_string_outline(_fa, Vector2(45, H * 0.84) + jit, shown, HORIZONTAL_ALIGNMENT_CENTER, lw, fs2, 3, 8, Color(INK, 1.0))
		draw_multiline_string(_fa, Vector2(45, H * 0.84) + jit, shown, HORIZONTAL_ALIGNMENT_CENTER, lw, fs2, 3, Color(1, 0.97, 0.92))
	if u > 2.6:
		var a2 := 0.45 + 0.35 * sin(age * 4.0)
		draw_string(_fa, Vector2(0, H - lb - 14), "tap to continue", HORIZONTAL_ALIGNMENT_CENTER, W, 16, Color(BONE, a2))


func _draw_rays(c: Vector2, k: float, cc: Color) -> void:
	var n := 14
	var rr := maxf(size.x, size.y)
	for i in n:
		var a := age * 0.3 + TAU * i / n
		var w := 0.08
		draw_colored_polygon(PackedVector2Array([c, c + Vector2(cos(a - w), sin(a - w)) * rr, c + Vector2(cos(a + w), sin(a + w)) * rr]), Color(cc, 0.08 * k))


func _pk_h(r: Rect2) -> float:
	# the packet's height as a share of the card slot (the painted packet is a little squatter)
	if _pk_tex == null:
		return 1.0
	var asp := _pk_tex.get_size().y / _pk_tex.get_size().x
	return minf(1.0, r.size.x * asp / r.size.y)


func _draw_slot(i: int) -> void:
	var c: Dictionary = cards[i]
	var r := _slot(i)
	match c.state:
		"fly":
			var k := clampf(c.t / 0.35, 0.0, 1.0)
			var from := Vector2(size.x * 0.5 - r.size.x * 0.5, -r.size.y - 30)
			var p := from.lerp(r.position, 1.0 - pow(1.0 - k, 3.0))
			if c.t < 0.0:
				return
			_draw_packet(Rect2(p, r.size), c, 1.0)
		"sealed":
			_draw_packet(r, c, 1.0)
		"ripped":
			var k := clampf(c.t / 0.28, 0.0, 1.0)
			_draw_card(r, c, 0.0, 0.0, 1.0, false)
			if OPEN_STYLE == "tear":
				_draw_packet(Rect2(r.position + Vector2(0, k * k * r.size.y * 0.9), r.size), c, 1.0 - k, true)
			else:
				if OPEN_STYLE == "dig":
					_draw_mound(Rect2(r.position + Vector2(0, k * r.size.y * 0.5), r.size), c, 1.0 - k, k)
				else:
					_draw_packet(r.grow(r.size.x * (0.05 + 0.3 * k)), c, pow(1.0 - k, 2.0))
		"flip", "open":
			var lift := 0.0
			if c.state == "open" and c.t < 0.3:
				lift = sin(c.t / 0.3 * PI) * 0.06
			_draw_card(r.grow(r.size.x * lift), c, c.flip, 0.0, 1.0, false)


## The pack and the stack: flicked cards sit in the top row; the pile under the top card shows its
## depth; the pack itself until it is torn, then its bottom half drops away.
func _draw_pack_phase() -> void:
	if mode != "stack" and phase == "stack":
		if mode == "setlist":
			var lr := Rect2(size.x * 0.08, size.y * 0.1, size.x * 0.84, size.y * 0.8)
			draw_rect(Rect2(lr.position + Vector2(8, 10), lr.size), Color(0, 0, 0, 0.4))
			draw_rect(lr, Color(0.92, 0.88, 0.8))
			draw_rect(Rect2(lr.position, Vector2(lr.size.x, size.y * 0.05)), Color(0.11, 0.04, 0.08))
			draw_string(_ft, Vector2(lr.position.x, lr.position.y + size.y * 0.036), "TONIGHT'S SETLIST", HORIZONTAL_ALIGNMENT_CENTER, lr.size.x, 30, Color("#ff5a6e"))
		for i in cards.size():
			if i == focus:
				continue
			var c: Dictionary = cards[i]
			var r := _slot(i)
			if c.state == "stack":
				_draw_card(r, c, 0.0, 0.0, 1.0, false)
				if mode == "setlist":
					var hl := "???  (HEADLINER)" if i == cards.size() - 1 else "???"
					draw_string(_fa, Vector2(r.end.x + 18, r.get_center().y + 9), "%d.  %s" % [i + 1, hl], HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(0.45, 0.3, 0.2))
			else:
				_draw_slot(i)
				if mode == "setlist":
					draw_string(_fa, Vector2(r.end.x + 18, r.get_center().y + 9), "%d.  %s" % [i + 1, _short(str(c.r.name))], HORIZONTAL_ALIGNMENT_LEFT, -1, 26, c.col.darkened(0.45))
		return
	for i in cards.size():
		if i == focus:
			continue
		var c: Dictionary = cards[i]
		if c.state == "open" and not c.get("top", false):
			_draw_slot(i)
		elif c.state == "toss":
			var k := clampf(c.t / 0.32, 0.0, 1.0)
			k = 1.0 - pow(1.0 - k, 3.0)
			var a: Rect2 = c.from
			var b := _row_slot(i)
			var rr := Rect2(a.position.lerp(b.position, k) + Vector2(0, -sin(k * PI) * 60.0), a.size.lerp(b.size, k))
			# _draw_card sets its own (absolute) transform, so the toss spin is its tilt, never an outer
			# transform (Nero 23:18: a tossed card was drawn huge in the top-left corner)
			_draw_card(rr, c, 1.0, sin(k * PI) * 0.8, 1.0, false)
	var sr := _stack_rect()
	var left := 0
	for c in cards:
		if c.state == "stack":
			left += 1
	if phase == "stack":
		for j in range(mini(left, 6), 0, -1):
			var off := Vector2(j * 3.0, j * 4.0)
			var dc: Dictionary = cards[mini(cards.size() - 1, stack_i + j)]
			_draw_card(Rect2(sr.position + off, sr.size), dc, 0.0, 0.0, 1.0, false)
		if stack_i < cards.size() and stack_i != focus:
			var tc: Dictionary = cards[stack_i]
			if tc.state in ["flip", "open"]:
				var lift := 0.0
				if tc.state == "open" and tc.t < 0.3:
					lift = sin(tc.t / 0.3 * PI) * 0.04
				_draw_card(sr.grow(sr.size.x * lift), tc, tc.flip, 0.0, 1.0, false)
	if phase == "pack":
		var drop := clampf(pack.t / 0.4, 0.0, 1.0)
		var pr := Rect2(sr.position + Vector2(0, pow(1.0 - drop, 3.0) * -size.y * 0.7), sr.size)
		_draw_packet(pr, {"col": col, "rank": RANK[best]}, 1.0)
	elif pack.state == "torn" and pack.t < 0.6 and stack_i == 0:
		var k := clampf(pack.t / 0.5, 0.0, 1.0)
		if OPEN_STYLE == "tear":
			_draw_packet(Rect2(sr.position + Vector2(0, k * k * sr.size.y * 1.1), sr.size), {"col": col, "rank": RANK[best]}, 1.0 - k, true)
		else:
			if OPEN_STYLE == "dig":
				_draw_mound(Rect2(sr.position + Vector2(0, k * sr.size.y * 0.5), sr.size), {"col": col, "rank": RANK[best]}, 1.0 - k, k)
			else:
				_draw_packet(sr.grow(sr.size.x * (0.05 + 0.3 * k)), {"col": col, "rank": RANK[best]}, pow(1.0 - k, 2.0))

func _draw_packet(r: Rect2, c: Dictionary, a: float, torn := false) -> void:
	if OPEN_STYLE == "dig":
		_draw_mound(r, c, a)
		return
	var h := r.size.y * _pk_h(r)
	var pr := Rect2(Vector2(r.position.x, r.position.y + (r.size.y - h) * 0.5), Vector2(r.size.x, h))
	var ty := pr.position.y + pr.size.y * _tear_f
	var pulse := 0.5 + 0.5 * sin(age * 6.0 + r.position.x * 0.02)
	draw_rect(Rect2(pr.position + Vector2(5, 8), pr.size), Color(0, 0, 0, 0.35 * a))
	for i in 3:
		draw_rect(pr.grow((10.0 - i * 3.0) * (0.6 + 0.4 * pulse)), Color(c.col, 0.07 * a * (1 + c.rank * 0.6)))
	if _pk_tex != null:
		var ts := _pk_tex.get_size()
		if torn:
			draw_texture_rect_region(_pk_tex, Rect2(Vector2(pr.position.x, ty), Vector2(pr.size.x, pr.end.y - ty)), Rect2(0, ts.y * _tear_f, ts.x, ts.y * (1.0 - _tear_f)), Color(1, 1, 1, a))
		else:
			draw_texture_rect(_pk_tex, pr, false, Color(1, 1, 1, a))
	else:
		draw_rect(pr, Color(PEACH, a))
		draw_rect(pr, Color(INK, a), false, 3.0)
	if not torn:
		var lw: float = 2.0 + 2.0 * pulse + 1.5 * c.rank
		draw_line(Vector2(pr.position.x + 6, ty), Vector2(pr.end.x - 6, ty), Color(c.col, 0.4 * a), lw * 2.4)
		draw_line(Vector2(pr.position.x + 6, ty), Vector2(pr.end.x - 6, ty), Color(c.col.lerp(Color.WHITE, 0.55), 0.95 * a), lw * 0.7)


var _soil_tex: Texture2D
## A mound of soil with the card buried inside: its TRUE rarity light glows through cracks (honest,
## from the first frame). No package: you dig the card up (CG-055).
## Painted mounds (assets/merch/rip/dig/, 512x448, bottom-centre aligned). open_k >= 0 = the dig-open
## animation (burst mound_c + dirt_spray fading); otherwise closed mound_a with the TRUE rarity's
## cracking mound pulsing over it. Falls back to the code-drawn mound if a texture is missing.
const DIG_DIR := "res://assets/merch/rip/dig/"
func _draw_mound(r: Rect2, c: Dictionary, a: float, open_k := -1.0) -> void:
	var rk := int(c.get("rank", 0))
	var crack := _tex_cached(DIG_DIR + ["mound_silver", "mound_plum", "mound_gold"][clampi(rk, 0, 2)] + ".png")
	var closed := _tex_cached(DIG_DIR + "mound_a.png")
	if closed != null and crack != null:
		var w := r.size.x * 1.3
		var h := w * 448.0 / 512.0
		if h > r.size.y * 1.15:
			h = r.size.y * 1.15
			w = h * 512.0 / 448.0
		var mr := Rect2(Vector2(r.get_center().x - w * 0.5, r.position.y + r.size.y * 0.98 - h), Vector2(w, h))
		var pulse := 0.5 + 0.5 * sin(age * 5.0 + r.position.x * 0.02)
		for i in 3:
			draw_circle(mr.get_center() + Vector2(0, h * 0.15), w * (0.42 - i * 0.1) * (0.85 + 0.15 * pulse), Color(c.col, (0.05 + 0.03 * rk) * a))
		if open_k >= 0.0:
			var burst := _tex_cached(DIG_DIR + "mound_c.png")
			var spray := _tex_cached(DIG_DIR + "dirt_spray.png")
			if burst != null:
				draw_texture_rect(burst, mr, false, Color(1, 1, 1, a))
			else:
				draw_texture_rect(crack, mr, false, Color(1, 1, 1, a))
			if spray != null:
				var sk := 1.0 + 0.35 * open_k
				var sr2 := Rect2(Vector2(mr.get_center().x - w * sk * 0.5, mr.end.y - h * sk - h * 0.25 * open_k), Vector2(w * sk, h * sk))
				draw_texture_rect(spray, sr2, false, Color(1, 1, 1, pow(1.0 - open_k, 1.5)))
			return
		draw_texture_rect(closed, mr, false, Color(1, 1, 1, a))
		draw_texture_rect(crack, mr, false, Color(1, 1, 1, a * (0.55 + 0.45 * pulse)))
		return
	if _soil_tex == null:
		_soil_tex = _tex("res://assets/tiles_painted/soil_cracked.png")
	var pulse := 0.5 + 0.5 * sin(age * 5.0 + r.position.x * 0.02)
	var base := r.position.y + r.size.y * 0.86
	var top := r.position.y + r.size.y * 0.34
	var cx := r.get_center().x
	var hw := r.size.x * 0.62
	# the card's back corner pokes out of the soil, tilted
	var cw := r.size.x * 0.62
	var cr := Rect2(Vector2(cx - cw * 0.5, top - r.size.y * 0.14), Vector2(cw, cw * CARD_ASP))
	draw_set_transform_matrix(Transform2D(-0.12, cr.get_center()))
	draw_texture_rect(_back_tex(), Rect2(-cr.size * 0.5, cr.size), false, Color(1, 1, 1, a))
	draw_set_transform_matrix(Transform2D())
	# glow under and around
	for i in 4:
		draw_circle(Vector2(cx, base - r.size.y * 0.18), hw * (1.0 - i * 0.18) * (0.85 + 0.15 * pulse), Color(c.col, (0.05 + 0.03 * c.rank) * a))
	var pts := PackedVector2Array()
	var uvs := PackedVector2Array()
	var n := 28
	for i in n + 1:
		var t := float(i) / n
		var x := lerpf(cx - hw, cx + hw, t)
		var bump := sin(t * PI)
		var y := base - (base - top) * 0.8 * pow(bump, 0.55) + sin(t * 23.0 + r.position.x) * 5.0 * bump
		pts.append(Vector2(x, y))
	pts.append(Vector2(cx + hw, base + 8))
	pts.append(Vector2(cx - hw, base + 8))
	for q in pts:
		uvs.append(Vector2((q.x - (cx - hw)) / (hw * 2.0), (q.y - top) / (base - top + 8)))
	draw_colored_polygon(PackedVector2Array([pts[0] + Vector2(4, 10), pts[n] + Vector2(10, 10), Vector2(cx + hw + 10, base + 18), Vector2(cx - hw + 4, base + 18)]), Color(0, 0, 0, 0.35 * a))
	if _soil_tex != null:
		draw_colored_polygon(pts, Color(0.75, 0.62, 0.58, a), uvs, _soil_tex)
	else:
		draw_colored_polygon(pts, Color(0.3, 0.2, 0.14, a))
	# cracks with the rarity light
	var lw: float = 1.6 + 1.2 * pulse + 1.0 * c.rank
	var seed_ := int(r.position.x * 7.0 + r.position.y)
	for k in 3 + int(c.rank):
		var x0 := cx + (float((seed_ + k * 37) % 100) / 100.0 - 0.5) * hw * 1.1
		var p0 := Vector2(x0, base - (base - top) * 0.15)
		var line := PackedVector2Array([p0])
		for j in 4:
			var d := sin(float(seed_ + k * 13 + j * 29) * 1.7) * 26.0
			line.append(line[j] + Vector2(d, -(base - top) * 0.16 * (1.0 - absf(x0 - cx) / hw)))
		draw_polyline(line, Color(c.col, 0.35 * a), lw * 2.6)
		draw_polyline(line, Color(c.col.lerp(Color.WHITE, 0.5), 0.9 * a), lw * 0.8)
	# loose clods on the rim
	for k in 9:
		var t2 := float((seed_ + k * 17) % 100) / 100.0
		var q2 := Vector2(lerpf(cx - hw, cx + hw, t2), base - sin(t2 * PI) * (base - top) * 0.2 + 6.0)
		draw_circle(q2, 3.0 + float(k % 3) * 1.5, Color(0.22, 0.14, 0.1, a))

func _back_tex() -> Texture2D:
	return _tex_cached("res://assets/merch/cards/card_back.png")


func _draw_strip(s: Dictionary) -> void:
	draw_set_transform_matrix(Transform2D(s.rot, s.p + Vector2(s.w, s.h) * 0.5))
	if _pk_tex != null:
		var ts := _pk_tex.get_size()
		draw_texture_rect_region(_pk_tex, Rect2(-Vector2(s.w, s.h) * 0.5, Vector2(s.w, s.h)), Rect2(0, 0, ts.x, ts.y * _tear_f))
	else:
		draw_rect(Rect2(-Vector2(s.w, s.h) * 0.5, Vector2(s.w, s.h)), PEACH.darkened(0.15))
	draw_set_transform_matrix(Transform2D())


## A collectible card at r. flip 0 = face down, 1 = face up. tl = tilt -1..1 (fake 3D: skew plus art
## parallax). big = on the stage (foil sweeps, bigger type).
func _draw_card(r: Rect2, c: Dictionary, flip: float, tl: float, a: float, big: bool) -> void:
	var sx := absf(cos(flip * PI))
	var face := flip > 0.5
	var ctr := r.get_center()
	var s := r.size
	draw_set_transform_matrix(Transform2D(tl * 0.05, Vector2(maxf(0.02, sx), 1.0), tl * 0.06, ctr))
	var lr := Rect2(-s * 0.5, s)
	var rc: Color = c.col
	var gold: bool = c.rank >= 2
	var vt := Color(1, 1, 1)
	var pv: Dictionary = c.get("press", {})
	var alt_v := str(pv.get("var", "")) == "alt"
	if alt_v and flip > 0.5:
		vt = ALT_TINT[int(pv.get("tint", 0)) % ALT_TINT.size()]
		rc = ALT_FRAME[int(pv.get("tint", 0)) % ALT_FRAME.size()]
		gold = false
	# shadow and rarity glow (honest from the start)
	var orn := FRAME == "ornate"
	var painted := orn and _frame_tex(gold) != null
	# the painted frame has a clear margin: hug its real edge so no slab shows round it
	var body := lr.grow(-s.x * 0.03) if painted else lr
	draw_rect(Rect2(body.position + Vector2(s.x * 0.03, s.y * 0.025), body.size), Color(0, 0, 0, 0.4 * a))
	var gl := 3 if not big else 6
	var gk := 0.45 if painted else 1.0
	for i in gl:
		draw_rect(body.grow((gl - i) * (2.0 if not big else 3.5) * (1.0 + 0.3 * sin(age * 4.0))), Color(rc, (0.05 + 0.04 * c.rank) * a * gk))
	var bleed := FRAME == "full"
	var m := maxf(3.0, s.x * (0.052 if orn else 0.045))
	var ptex: Texture2D = _frame_tex(gold) if orn else null
	var v2 := false
	if V2 and orn and not bleed:
		var vn := "frame_v2_gold" if gold else "frame_v2"
		if face and str(pv.get("var", "")) == "shiny":
			vn = "frame_v2_shiny"
		elif face and alt_v:
			vn = "frame_v2_alt"
		var vt2 := _tex_cached("res://assets/battle/cards_ui/%s.png" % vn)
		if vt2 != null:
			ptex = vt2
			v2 = true
	if bleed:
		m = maxf(1.5, s.x * 0.008)
		draw_rect(lr, Color(GOLD if gold else rc, a))
	elif ptex != null:
		# the art desk's painted steel frame goes on top at the end; the art runs under its band
		m = s.x * 0.042
		draw_rect(lr.grow(-s.x * 0.03), Color(INK, a))
	elif orn:
		_iron_frame(lr, m, rc, gold, a)
	else:
		draw_rect(lr, Color(rc.darkened(0.45), a))
		draw_rect(lr.grow(-m * 0.35), Color(rc.lerp(Color.WHITE, 0.2), a), false, maxf(1.0, m * 0.25))
	var ar := lr.grow(-m)
	if v2:
		# the frame v2 window (79..421 x 62..634 of 452x668), a hair under its edges
		ar = Rect2(lr.position + Vector2(s.x * 76.0 / 452.0, s.y * 58.0 / 668.0), Vector2(s.x * 349.0 / 452.0, s.y * 580.0 / 668.0))
	var btex := _tex_cached("res://assets/merch/cards/card_back.png") if not face else null
	if not face and btex != null:
		# the art desk's painted back carries its own border: it fills the whole card
		draw_texture_rect(btex, lr.grow(-s.x * 0.03) if ptex != null else lr, false, Color(1, 1, 1, a))
		var bc := lr.get_center() + Vector2(0, -lr.size.y * 0.03)
		for i in 4:
			draw_circle(bc, s.x * (0.26 - i * 0.03), Color(c.col, (0.05 + 0.05 * c.rank) * a * (0.7 + 0.3 * sin(age * 3.0))))
		draw_arc(bc, s.x * 0.235, 0, TAU, 48, Color(c.col, 0.85 * a), maxf(1.5, s.x * 0.012))
		draw_set_transform_matrix(Transform2D())
		return
	if not face:
		_card_back(ar, c, a)
	else:
		draw_rect(ar, Color(INK, a))
		var tex: Texture2D = c.art
		if tex == null:
			_pennant(ar, c, tl, a)
		if tex != null:
			var ts := tex.get_size()
			if c.cover:
				var asp := ar.size.x / ar.size.y
				var reg := Rect2(Vector2.ZERO, ts)
				if ts.x / ts.y > asp:
					reg.size.x = ts.y * asp
				else:
					reg.size.y = ts.x / asp
				var slack := Vector2(ts.x - reg.size.x, ts.y - reg.size.y)
				# parallax: the painting slides a little under the frame as the card tilts
				var zoom := 0.94 if big else 1.0
				var rs2 := reg.size * zoom
				reg.position = (ts - rs2) * 0.5 + slack * 0.0 + Vector2(-tl * ts.x * 0.025, 0.0)
				reg.size = rs2
				reg.position = reg.position.clamp(Vector2.ZERO, ts - reg.size)
				draw_texture_rect_region(tex, ar, reg, Color(vt.r, vt.g, vt.b, a))
			else:
				_backdrop(ar, rc, a)
				var k := minf(ar.size.x / ts.x, ar.size.y * 0.7 / ts.y) * 0.95
				var ds := ts * k
				draw_texture_rect(tex, Rect2(ar.get_center() - ds * 0.5 + Vector2(-tl * 4.0, -ar.size.y * 0.04), ds), false, Color(vt.r, vt.g, vt.b, a))
		# nameplate: a dark fade at the bottom
		var np := ar.size.y * 0.3
		var y0 := ar.end.y - np
		draw_polygon(PackedVector2Array([Vector2(ar.position.x, y0), Vector2(ar.end.x, y0), ar.end, Vector2(ar.position.x, ar.end.y)]),
			PackedColorArray([Color(INK, 0.0), Color(INK, 0.0), Color(INK, 0.95 * a), Color(INK, 0.95 * a)]))
		var nm := _short(str(c.r.name)).to_upper()
		var fs := _fit(nm, _ft, int(ar.size.x * 0.16), ar.size.x - m * 2.0)
		var ny := ar.end.y - ar.size.y * 0.075
		draw_string_outline(_ft, Vector2(ar.position.x, ny), nm, HORIZONTAL_ALIGNMENT_CENTER, ar.size.x, fs, maxi(2, fs / 5), Color(INK, a))
		draw_string(_ft, Vector2(ar.position.x, ny), nm, HORIZONTAL_ALIGNMENT_CENTER, ar.size.x, fs, Color((GOLD if gold else BONE), a))
		# stars along the top, on a dark ribbon
		var st: int = STARS[c.r.rarity]
		var sr := ar.size.x * 0.055
		var rib := Rect2(ar.position, Vector2(ar.size.x, sr * 3.2))
		draw_polygon(PackedVector2Array([rib.position, Vector2(rib.end.x, rib.position.y), rib.end, Vector2(rib.position.x, rib.end.y)]),
			PackedColorArray([Color(INK, 0.85 * a), Color(INK, 0.85 * a), Color(INK, 0.0), Color(INK, 0.0)]))
		for j in st:
			var p := Vector2(ar.get_center().x + (j - (st - 1) * 0.5) * sr * 2.3, ar.position.y + sr * 1.4)
			_star(p, sr, Color(INK, a), 1.35)
			_star(p, sr, Color(GOLD if gold else rc.lerp(Color.WHITE, 0.3), a), 1.0)
		if c.r.get("new", false):
			var tag := "NEW"
			var tfs := maxi(9, int(ar.size.x * 0.09))
			var tw := _fa.get_string_size(tag, HORIZONTAL_ALIGNMENT_LEFT, -1, tfs).x + 10
			var tr := Rect2(Vector2(ar.end.x - tw - 4, ar.position.y + sr * 3.0), Vector2(tw, tfs + 6))
			draw_rect(tr, Color(MINT, a))
			draw_string(_fa, Vector2(tr.position.x, tr.end.y - 4), tag, HORIZONTAL_ALIGNMENT_CENTER, tr.size.x, tfs, Color(INK, a))
		# the foil: a diagonal band of light. Every card gets one pass as it flips; 4★+ keep shining.
		var sweep := -1.0
		if c.state == "open" and c.t < 0.8:
			sweep = c.t / 0.8
		elif big and c.rank >= 1:
			sweep = fmod(age * 0.45, 1.6)
		if sweep >= 0.0 and sweep <= 1.0:
			_foil(ar, sweep, rc, a * (0.5 + 0.25 * c.rank), gold)
		if big and c.rank >= 1:
			# holo glitter scattered over the card
			for j in 14 + 10 * c.rank:
				var h := fmod(j * 0.618, 1.0)
				var v := fmod(j * 0.371 + 0.13, 1.0)
				var tw2 := 0.5 + 0.5 * sin(age * 5.0 + j * 1.7 + tl * 3.0)
				if tw2 > 0.75:
					var gp := ar.position + Vector2(h, v) * ar.size
					var gs := (tw2 - 0.75) * 4.0 * maxf(3.0, s.x * 0.012)
					draw_line(gp - Vector2(gs, 0), gp + Vector2(gs, 0), Color(1, 1, 1, 0.8 * a), 1.5)
					draw_line(gp - Vector2(0, gs), gp + Vector2(0, gs), Color(1, 1, 1, 0.8 * a), 1.5)
	if v2:
		draw_texture_rect(ptex, lr, false, Color(1, 1, 1, a))
		if face:
			_v2_sockets(lr, c, a)
		draw_set_transform_matrix(Transform2D())
		return
	if ptex != null:
		var tint: Color = Color.WHITE if (gold and _frame_tex_gold != null) else (GOLD if gold else rc).lerp(Color.WHITE, 0.5)
		draw_texture_rect(ptex, lr, false, Color(tint, a))
		# the rarity gem in the frame's socket
		var gp := Vector2(0, lr.size.y * 0.443)
		var gs := s.x * 0.03
		var gc := GOLD if gold else rc
		draw_circle(gp, gs * 1.15, Color(0, 0, 0, 0.6 * a))
		draw_colored_polygon(PackedVector2Array([gp + Vector2(-gs, 0), gp + Vector2(0, -gs * 1.1), gp + Vector2(gs, 0), gp + Vector2(0, gs * 1.1)]), Color(gc, a))
		draw_colored_polygon(PackedVector2Array([gp + Vector2(-gs * 0.5, -gs * 0.05), gp + Vector2(0, -gs * 0.75), gp + Vector2(gs * 0.15, -gs * 0.25)]), Color(1, 1, 1, (0.55 + 0.4 * sin(age * 3.0)) * a))
		_draw_variant(lr, ar, c, a, face)
		draw_set_transform_matrix(Transform2D())
		return
	if orn:
		_iron_bosses(lr, m, rc, gold, a, face)
		_draw_variant(lr, ar, c, a, face)
		draw_set_transform_matrix(Transform2D())
		return
	if bleed:
		# an edge light in the rarity colour instead of a frame
		for i in 4:
			draw_rect(lr.grow(-i * 2.0), Color((GOLD if gold else rc).lerp(Color.WHITE, 0.3), (0.5 - i * 0.12) * a), false, 2.0)
		draw_set_transform_matrix(Transform2D())
		return
	# corner thorns
	for cx in [-1.0, 1.0]:
		for cy in [-1.0, 1.0]:
			var cp := Vector2(lr.size.x * 0.5 * cx, lr.size.y * 0.5 * cy)
			var tlen := m * 2.2
			draw_colored_polygon(PackedVector2Array([cp, cp - Vector2(cx * tlen, 0), cp - Vector2(cx * m * 0.9, cy * m * 0.9), cp - Vector2(0, cy * tlen)]), Color(rc.lerp(Color.WHITE, 0.35) if not gold else GOLD, a))
	_draw_variant(lr, ar, c, a, face)
	draw_set_transform_matrix(Transform2D())


## Frame v2 sockets on a revealed card: band crest on top, water / attack / health down the spine.
func _v2_sockets(lr: Rect2, c: Dictionary, a: float) -> void:
	var s := lr.size
	var it: Dictionary = panel.gacha.item(c.r.id) if panel.gacha != null else {}
	var sp := str(it.get("seeds", it.get("species", it.get("unlock", ""))))
	var P := func(px: float, py: float) -> Vector2:
		return lr.position + Vector2(s.x * px / 452.0, s.y * py / 668.0)
	var sr := s.x * 23.0 / 452.0
	var top: Vector2 = P.call(245.0, 36.0)
	draw_circle(top, sr, Color(0.05, 0.03, 0.05, a))
	if SP_TYPE.has(sp):
		var cr := _tex_cached("res://assets/battle/cards_ui/badge_%s.png" % SP_TYPE[sp])
		if cr != null:
			draw_texture_rect(cr, Rect2(top - Vector2(sr, sr), Vector2(sr, sr) * 2.0), false, Color(1, 1, 1, a))
	if sp == "" or not BR.UNIT.has(sp):
		return
	var un: Dictionary = BR.UNIT[sp]
	var cost := int(BR.card("sow_" + sp).get("cost", 0)) if BR.card("sow_" + sp).has("cost") else 0
	var vals := [[cost, Color("#2f6fd0"), 131.0], [int(un.get("atk", 0)), Color("#d0482a"), 434.0], [int(un.get("hp", 0)), Color("#3f9a4a"), 552.0]]
	var rr := s.x * 25.0 / 452.0
	for v in vals:
		var cc: Vector2 = P.call(41.0, v[2])
		draw_circle(cc, rr, Color(0.05, 0.03, 0.05, a))
		draw_circle(cc, rr * 0.86, Color(v[1], a))
		draw_circle(cc + Vector2(-rr * 0.3, -rr * 0.35), rr * 0.22, Color(1, 1, 1, 0.25 * a))
		var t := str(v[0])
		var fs := int(rr * (1.35 if t.length() < 2 else 1.05))
		var o := cc + Vector2(-400.0, fs * 0.36)
		draw_string_outline(_ft, o, t, HORIZONTAL_ALIGNMENT_CENTER, 800.0, fs, maxi(3, fs / 4), Color(0.04, 0.01, 0.03, a))
		draw_string(_ft, o, t, HORIZONTAL_ALIGNMENT_CENTER, 800.0, fs, Color(1.0, 0.95, 0.88, a))


## Riveted thorn-iron: a dark forged frame, bevelled, with a rarity-coloured inner lip.
## Light thorn-iron (Nero 10:33 "thorn is a bit heavy"): a slim forged band with a rarity lip,
## fine thorns, a few rivets and small spiked corner studs.
var _frame_tex_steel: Texture2D
var _frame_tex_gold: Texture2D
var _frame_loaded := false
func _frame_tex(gold: bool) -> Texture2D:
	if not _frame_loaded:
		_frame_loaded = true
		_frame_tex_steel = _tex("res://assets/merch/cards/frame_steel.png")
		_frame_tex_gold = _tex("res://assets/merch/cards/frame_gold.png")
	if gold and _frame_tex_gold != null:
		return _frame_tex_gold
	return _frame_tex_steel


func _iron_frame(lr: Rect2, m: float, rc: Color, gold: bool, a: float) -> void:
	var gc := GOLD if gold else rc
	var iron_hi := Color("#5a4e63").lerp(rc, 0.22)
	var iron_lo := Color("#1b1420")
	draw_polygon(PackedVector2Array([lr.position, Vector2(lr.end.x, lr.position.y), lr.end, Vector2(lr.position.x, lr.end.y)]),
		PackedColorArray([Color(iron_hi, a), Color(iron_hi.darkened(0.2), a), Color(iron_lo, a), Color(iron_lo.lightened(0.1), a)]))
	var lw := maxf(1.0, m * 0.1)
	draw_rect(lr.grow(-lw * 0.5), Color(gc.lerp(Color.WHITE, 0.25), 0.8 * a), false, lw)
	draw_rect(lr.grow(-m + lw * 0.5), Color(gc, a), false, lw * 1.1)
	# fine thorns along the band's middle
	var band := lr.grow(-m * 0.5)
	var step := lr.size.x * 0.16
	var tl2 := m * 0.28
	var tc := Color(gc.lerp(iron_lo, 0.55), 0.9 * a)
	var x := band.position.x + step
	while x < band.end.x - step * 0.6:
		for yy in [band.position.y, band.end.y]:
			draw_colored_polygon(PackedVector2Array([Vector2(x - tl2 * 0.7, yy), Vector2(x + tl2 * 0.7, yy), Vector2(x + tl2 * 0.9, yy - tl2 * 0.5)]), tc)
		x += step
	var y := band.position.y + step
	while y < band.end.y - step * 0.6:
		for xx in [band.position.x, band.end.x]:
			draw_colored_polygon(PackedVector2Array([Vector2(xx, y - tl2 * 0.7), Vector2(xx, y + tl2 * 0.7), Vector2(xx + tl2 * 0.5, y + tl2 * 0.9)]), tc)
		y += step
	var rr := maxf(1.0, m * 0.11)
	for fx in [0.35, 0.65]:
		_rivet(Vector2(lr.position.x + lr.size.x * fx, lr.position.y + m * 0.5), rr, a)
		_rivet(Vector2(lr.position.x + lr.size.x * fx, lr.end.y - m * 0.5), rr, a)
	for fy in [0.33, 0.5, 0.67]:
		_rivet(Vector2(lr.position.x + m * 0.5, lr.position.y + lr.size.y * fy), rr, a)
		_rivet(Vector2(lr.end.x - m * 0.5, lr.position.y + lr.size.y * fy), rr, a)


func _rivet(p: Vector2, r: float, a: float) -> void:
	draw_circle(p + Vector2(r * 0.3, r * 0.4), r, Color(0, 0, 0, 0.45 * a))
	draw_circle(p, r, Color("#7a6d80", a))
	draw_circle(p - Vector2(r * 0.3, r * 0.3), r * 0.45, Color("#e8dce9", 0.8 * a))


## Small spiked studs on the corners and a slim rarity gem at the bottom.
func _iron_bosses(lr: Rect2, m: float, rc: Color, gold: bool, a: float, _face: bool) -> void:
	var gc := GOLD if gold else rc
	for cx in [-1.0, 1.0]:
		for cy in [-1.0, 1.0]:
			var cp := Vector2(lr.size.x * 0.5 * cx, lr.size.y * 0.5 * cy) - Vector2(cx, cy) * m * 0.5
			var br := m * 0.55
			var an := atan2(cy, cx)
			var tip := cp + Vector2.from_angle(an) * br * 2.3
			var sd := Vector2.from_angle(an).orthogonal() * br * 0.5
			draw_colored_polygon(PackedVector2Array([cp + sd, tip, cp - sd]), Color(gc.darkened(0.35), a))
			draw_circle(cp, br, Color("#2b2330", a))
			draw_arc(cp, br, 0, TAU, 16, Color(gc, a), maxf(1.0, m * 0.1))
			draw_circle(cp - Vector2(br, br) * 0.25, br * 0.3, Color(gc.lerp(Color.WHITE, 0.6), 0.8 * a))
	var gp := Vector2(0, lr.size.y * 0.5 - m * 0.5)
	var gs := m * 0.75
	draw_colored_polygon(PackedVector2Array([gp + Vector2(-gs * 1.4, 0), gp + Vector2(0, -gs), gp + Vector2(gs * 1.4, 0), gp + Vector2(0, gs)]), Color("#1d1522", a))
	draw_colored_polygon(PackedVector2Array([gp + Vector2(-gs, 0), gp + Vector2(0, -gs * 0.7), gp + Vector2(gs, 0), gp + Vector2(0, gs * 0.7)]), Color(gc, a))
	draw_colored_polygon(PackedVector2Array([gp + Vector2(-gs * 0.5, -gs * 0.05), gp + Vector2(0, -gs * 0.55), gp + Vector2(gs * 0.15, -gs * 0.2)]), Color(1, 1, 1, (0.5 + 0.4 * sin(age * 3.0)) * a))


func _card_back(r: Rect2, c: Dictionary, a: float) -> void:
	draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
		PackedColorArray([Color("#3a2347", a), Color("#2a1834", a), Color("#140b1a", a), Color("#1d1026", a)]))
	var ctr := r.get_center()
	var rr := r.size.x * 0.22
	for i in 4:
		draw_circle(ctr, rr * (1.6 - i * 0.18), Color(c.col, (0.06 + 0.05 * c.rank) * a))
	draw_arc(ctr, rr * 1.25, 0, TAU, 40, Color(c.col, 0.7 * a), maxf(1.5, r.size.x * 0.012))
	_skull(ctr, rr, a)
	var bw := maxf(1.0, r.size.x * 0.01)
	draw_rect(r.grow(-r.size.x * 0.06), Color(c.col, 0.45 * a), false, bw)


## Items with no picture (the fence pennants): a felt pennant hanging on a rope, drawn in code.
func _pennant(r: Rect2, c: Dictionary, tl: float, a: float) -> void:
	var rc: Color = c.col
	_backdrop(r, rc, a)
	var top := r.position.y + r.size.y * 0.16
	var w := r.size.x * 0.74
	var cx := r.get_center().x - tl * 4.0
	draw_line(Vector2(r.position.x + 4, top - 6), Vector2(r.end.x - 4, top - 6), Color(BONE.darkened(0.3), a), maxf(2.0, r.size.x * 0.012))
	var sw := sin(age * 1.3 + r.position.x) * r.size.x * 0.02
	var tip := Vector2(cx + sw, top + r.size.y * 0.56)
	draw_colored_polygon(PackedVector2Array([Vector2(cx - w * 0.5, top), Vector2(cx + w * 0.5, top), tip + Vector2(0, r.size.y * 0.02)]), Color(0, 0, 0, 0.35 * a))
	draw_colored_polygon(PackedVector2Array([Vector2(cx - w * 0.5, top), Vector2(cx + w * 0.5, top), tip]), Color(rc.darkened(0.15), a))
	draw_colored_polygon(PackedVector2Array([Vector2(cx - w * 0.5, top), Vector2(cx + w * 0.5, top), Vector2(cx + w * 0.5, top + r.size.y * 0.04), Vector2(cx - w * 0.5, top + r.size.y * 0.04)]), Color(INK, 0.5 * a))
	var nm := _short(str(c.r.name))
	var fs := _fit(nm, _ft, int(r.size.x * 0.13), w * 0.7)
	draw_string(_ft, Vector2(cx - w * 0.5, top + r.size.y * 0.17), nm, HORIZONTAL_ALIGNMENT_CENTER, w, fs, Color(INK, a))
	_skull(Vector2(cx + sw * 0.5, top + r.size.y * 0.3), r.size.x * 0.07, a)


func _backdrop(r: Rect2, rc: Color, a: float) -> void:
	draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]),
		PackedColorArray([Color(rc.darkened(0.55), a), Color(rc.darkened(0.7), a), Color(INK, a), Color(INK, a)]))
	for i in 5:
		draw_circle(r.get_center() + Vector2(0, -r.size.y * 0.06), r.size.x * (0.5 - i * 0.08), Color(rc, 0.06 * a))


func _foil(r: Rect2, u: float, rc: Color, a: float, gold: bool) -> void:
	var w := r.size.x * 0.32
	var x := lerpf(r.position.x - w - r.size.y * 0.4, r.end.x + w, u)
	var c1 := Color(GOLD if gold else rc.lerp(Color.WHITE, 0.6), 0.0)
	var c2 := Color(1, 1, 1, 0.45 * a)
	var sk := r.size.y * 0.4
	var p := PackedVector2Array([Vector2(x, r.end.y), Vector2(x + w * 0.5, r.end.y), Vector2(x + w * 0.5 + sk, r.position.y), Vector2(x + sk, r.position.y)])
	var q := PackedVector2Array([Vector2(x + w * 0.5, r.end.y), Vector2(x + w, r.end.y), Vector2(x + w + sk, r.position.y), Vector2(x + w * 0.5 + sk, r.position.y)])
	_clip_poly(p, r, PackedColorArray([c1, c2, c2, c1]))
	_clip_poly(q, r, PackedColorArray([c2, c1, c1, c2]))


## Draws a quad clipped to r (Geometry2D), colours by vertex as in the unclipped quad.
func _clip_poly(p: PackedVector2Array, r: Rect2, cols: PackedColorArray) -> void:
	var box := PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
	var res := Geometry2D.intersect_polygons(p, box)
	for poly in res:
		var cc := PackedColorArray()
		for v in poly:
			# colour from the nearest original vertex pair along x
			var t := clampf((v.x - p[0].x - (r.end.y - v.y) / r.size.y * (p[3].x - p[0].x)) / maxf(1.0, p[1].x - p[0].x), 0.0, 1.0)
			cc.append(cols[0].lerp(cols[1], t))
		if poly.size() >= 3:
			draw_polygon(poly, cc)


func _star(p: Vector2, rad: float, c: Color, k: float) -> void:
	if rad * k < 1.0:
		return
	var pts := PackedVector2Array()
	for j in 10:
		var an := -PI * 0.5 + j * PI / 5.0
		pts.append(p + Vector2(cos(an), sin(an)) * rad * k * (1.0 if j % 2 == 0 else 0.45))
	draw_colored_polygon(pts, c)


func _fit(t: String, f: Font, fs: int, w: float) -> int:
	var s := fs
	while s > 9 and f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x > w:
		s -= 1
	return s


func _skull(c: Vector2, rr: float, a: float) -> void:
	# goat skull: the Skulled Ones' mark
	for s in [-1.0, 1.0]:
		var pts := PackedVector2Array()
		for i in 12:
			var t := i / 11.0
			var ang := lerpf(-PI * 0.5, PI * 0.9, t)
			var rad := rr * (0.55 + 0.45 * t)
			pts.append(c + Vector2(s * (rr * 0.45 + cos(ang) * rad * 0.6 + t * rr * 0.5), -rr * 0.55 + sin(ang) * rad * 0.5 - t * rr * 0.2))
		draw_polyline(pts, Color(BONE.darkened(0.25), a), rr * 0.2)
	draw_circle(c, rr * 0.62, Color(BONE, a))
	draw_colored_polygon(PackedVector2Array([c + Vector2(-rr * 0.42, rr * 0.2), c + Vector2(rr * 0.42, rr * 0.2), c + Vector2(rr * 0.2, rr * 0.95), c + Vector2(-rr * 0.2, rr * 0.95)]), Color(BONE, a))
	for s in [-1.0, 1.0]:
		draw_circle(c + Vector2(s * rr * 0.26, -rr * 0.02), rr * 0.17, Color(INK, a))
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, rr * 0.25), c + Vector2(-rr * 0.07, rr * 0.42), c + Vector2(rr * 0.07, rr * 0.42)]), Color(INK, a))


func _draw_parts() -> void:
	for q in parts:
		var f: float = q.life / q.max
		var c: Color = q.c
		c.a *= minf(1.0, f * 2.0)
		match q.k:
			"leaf", "petal":
				var s: float = q.s
				var u := Vector2(cos(q.rot), sin(q.rot))
				var v := u.orthogonal() * (0.45 if q.k == "leaf" else 0.7)
				draw_colored_polygon(PackedVector2Array([q.p + u * s, q.p + v * s, q.p - u * s, q.p - v * s]), c)
			"spark":
				draw_line(q.p, q.p - q.v * 0.03, c, q.s)
			"bolt":
				draw_polyline(q.pts, Color(c, c.a * 0.4), 10.0)
				draw_polyline(q.pts, c, 3.0)
			"dust":
				draw_circle(q.p, q.s, c)
			"flame":
				var s: float = q.s
				draw_colored_polygon(PackedVector2Array([q.p + Vector2(0, -s * 1.8), q.p + Vector2(s * 0.6, 0), q.p + Vector2(0, s * 0.5), q.p + Vector2(-s * 0.6, 0)]), c)


## The stage: the focused card lifts from its slot to the centre, the room darkens, rays turn in
## its colour; 4★ get a lilac halo, 5★ a gold beam, pyro and a God of Destruction leaning in.
func _draw_stage() -> void:
	var c: Dictionary = cards[focus]
	var e := 1.0 - pow(1.0 - fk, 3.0)
	var from := _slot(focus)
	var to := _stage_rect()
	var r := Rect2(from.position.lerp(to.position, e), from.size.lerp(to.size, e))
	draw_rect(Rect2(-position, size), Color(INK, 0.75 * e))
	var rc: Color = c.col
	if c.rank >= 1:
		_draw_rays(to.get_center(), 1.4 * e, rc)
	if c.rank >= 2:
		# a beam from above
		var bw := to.size.x * 0.7
		for i in 4:
			var ww := bw * (1.0 - i * 0.2)
			draw_colored_polygon(PackedVector2Array([Vector2(to.get_center().x - ww * 0.3, -10), Vector2(to.get_center().x + ww * 0.3, -10), Vector2(to.get_center().x + ww, to.end.y), Vector2(to.get_center().x - ww, to.end.y)]), Color(GOLD.lerp(Color.WHITE, i * 0.2), (0.04 + i * 0.025) * e))
	for i in 5:
		draw_circle(to.get_center(), to.size.x * (0.95 - i * 0.12), Color(rc, (0.03 + 0.02 * c.rank) * e))
	if c.rank >= 2:
		_draw_god(c)
	var bob := sin(ft * 2.2) * 6.0 * e
	r.position.y += bob
	var grow := 1.0 + (0.06 * sin(clampf(ft / 0.5, 0.0, 1.0) * PI) if c.rank >= 1 else 0.0)
	r = r.grow_individual(r.size.x * (grow - 1.0) * 0.5, r.size.y * (grow - 1.0) * 0.5, r.size.x * (grow - 1.0) * 0.5, r.size.y * (grow - 1.0) * 0.5)
	_draw_card(r, c, 1.0, tilt * e, 1.0, true)
	if c.has("press"):
		_draw_press(r, c, e)
	if e < 0.98 or f_back:
		return
	# the blurb under the card (the name and stars are on the card itself)
	var w := size.x
	var sub := str(panel.gacha.item(c.r.id).get("blurb", "")) if panel.gacha != null else ""
	# 15 Dec polish: the trait line, the blurb and Grimgor's bubble overlapped each other and the God:
	# one dark plate holds the trait + blurb, and the God's bubble waits below it (_text_end)
	var tb := _text_box(c)
	if tb.size.y > 0.0:
		var psb := StyleBoxFlat.new()
		psb.bg_color = Color(INK, 0.82)
		psb.set_corner_radius_all(10)
		psb.border_color = Color(BONE, 0.18)
		psb.set_border_width_all(1)
		draw_style_box(psb, tb)
	if c.has("press"):
		var pr: Dictionary = c.press
		var py := to.end.y + 34.0
		var vr := str(pr.get("var", "common"))
		var lw2 := tb.size.x if tb.size.y > 0.0 else w
		var l1 := "%s  ·  %s" % [str(pr.trait), VAR_NAME.get(vr, "COMMON")]
		var lc := BONE
		if vr == "alt":
			lc = ALT_FRAME[int(pr.get("tint", 0)) % ALT_FRAME.size()]
		elif vr == "shiny":
			lc = Color.from_hsv(fmod(age * 0.25, 1.0), 0.4, 1.0)
		var lx := tb.position.x if tb.size.y > 0.0 else 0.0
		draw_string_outline(_ft, Vector2(lx, py), l1, HORIZONTAL_ALIGNMENT_CENTER, lw2, 24, 6, INK)
		draw_string(_ft, Vector2(lx, py), l1, HORIZONTAL_ALIGNMENT_CENTER, lw2, 24, lc)
		to = Rect2(to.position + Vector2(0, 34), to.size)
	if sub != "":
		var bw2 := minf(w - 60.0, to.size.x * 1.15)
		var bx := w * 0.5 - bw2 * 0.5
		if c.rank >= 2:
			bx = maxf(20.0, w * 0.5 - bw2 * 0.5 - w * 0.12)
		draw_multiline_string(_fa, Vector2(bx, to.end.y + 40.0), sub, HORIZONTAL_ALIGNMENT_CENTER if c.rank < 2 else HORIZONTAL_ALIGNMENT_LEFT, bw2 * (0.7 if c.rank >= 2 else 1.0), 17, 4, Color(BONE, 0.85))
	var pop2 := clampf((ft - 0.3) * 5.0, 0.0, 1.0)
	if pop2 > 0.0:
		var t: String = c.line
		var sz := 20
		var tw := minf(w - 50.0, _fa.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x + 36.0)
		sz = _fit(t, _fa, sz, tw - 24.0)
		var sy := to.position.y - 26.0
		var br := Rect2(Vector2(w * 0.5 - tw * 0.5, sy - sz - 12), Vector2(tw, sz + 24))
		br = Rect2(br.get_center() - br.size * 0.5 * pop2, br.size * pop2)
		draw_rect(br, BONE)
		draw_rect(br, INK, false, 3.0)
		if pop2 >= 1.0:
			draw_string(_fa, Vector2(br.position.x, sy), t, HORIZONTAL_ALIGNMENT_CENTER, br.size.x, sz, INK)
	if ft > 0.8:
		var a := 0.55 + 0.45 * sin(age * 4.0)
		draw_string(_fa, Vector2(0, size.y - 34), "drag to tilt · tap to go on", HORIZONTAL_ALIGNMENT_CENTER, w, 18, Color(BONE, a))


## Where the trait line + blurb sit under the staged card (shared by the plate and the God's bubble).
func _text_box(c: Dictionary) -> Rect2:
	if fk < 0.98 or f_back:
		return Rect2()
	var to := _stage_rect()
	var sub := str(panel.gacha.item(c.r.id).get("blurb", "")) if panel.gacha != null else ""
	var w := size.x
	var top := to.end.y + 6.0
	var h := 0.0
	if c.has("press"):
		h += 40.0
	var bw2 := minf(w - 60.0, to.size.x * 1.15)
	var bx := w * 0.5 - bw2 * 0.5
	var tw := bw2
	if c.rank >= 2:
		bx = maxf(20.0, w * 0.5 - bw2 * 0.5 - w * 0.12)
		tw = bw2 * 0.7
	if sub != "":
		var lines := mini(4, int(ceil(_fa.get_multiline_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, tw, 17).y / 22.0)))
		h += 22.0 + lines * 22.0
	if h <= 0.0:
		return Rect2()
	return Rect2(Vector2(bx - 12.0, top), Vector2(tw + 24.0, h + 14.0))


func _draw_god(c: Dictionary) -> void:
	var k := god
	if k <= 0.0 or _god_tex == null:
		return
	var e := 1.0 - pow(1.0 - k, 3.0)
	var gs := minf(size.x * 0.78, size.y * 0.5)
	var p := Vector2(size.x - gs * (0.2 + 0.72 * e), size.y - gs * 0.84)
	var r := Rect2(p, Vector2(gs, gs))
	draw_texture_rect(_god_tex, r, false, Color(1, 1, 1, 0.9))
	if _god_eyes != null:
		var pulse := 0.65 + 0.35 * sin(age * 5.0)
		draw_texture_rect(_god_eyes, r, false, Color(c.col, pulse))
		draw_texture_rect(_god_eyes, r.grow(3), false, Color(c.col.lerp(Color.WHITE, 0.4), 0.35 * pulse))
	if k >= 1.0:
		var fs := int(maxf(18.0, gs * 0.045))
		var tw := _fa.get_string_size(god_line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var bp := Vector2(maxf(24.0, p.x + gs * 0.12 - tw), p.y + gs * 0.18)
		var tb := _text_box(c)
		if tb.size.y > 0.0:
			bp.y = maxf(bp.y, tb.end.y + fs + 22.0)
		var br := Rect2(bp - Vector2(14, fs + 8), Vector2(tw + 28, fs + 22))
		draw_rect(br, BONE)
		draw_rect(br, INK, false, 3.0)
		draw_colored_polygon(PackedVector2Array([br.end - Vector2(28, 0), br.end - Vector2(8, 0), br.end + Vector2(16, 22)]), BONE)
		draw_string(_fa, bp, god_line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, INK)


func _open_word() -> String:
	return {"tear": "SWIPE ACROSS TO TEAR", "burst": "SWIPE TO BURST IT OPEN"}.get(OPEN_STYLE, "SWIPE TO DIG THEM UP")


func _draw_texts() -> void:
	var w := size.x
	if focus >= 0:
		return
	if phase == "pack" and pack.get("t", 0.0) > 0.4:
		var y := _stack_rect().end.y + 46.0
		var a := 0.6 + 0.4 * sin(age * 5.0)
		draw_string_outline(_ft, Vector2(0, y), _open_word(), HORIZONTAL_ALIGNMENT_CENTER, w, 30, 8, Color(INK, a))
		draw_string(_ft, Vector2(0, y), _open_word(), HORIZONTAL_ALIGNMENT_CENTER, w, 30, Color(col.lerp(BONE, 0.3), a))
		draw_string(_fa, Vector2(0, _stack_rect().position.y - 24.0), "TEN BURIED CARDS" if OPEN_STYLE == "dig" else "TEN-CARD PACK", HORIZONTAL_ALIGNMENT_CENTER, w, 26, Color(BONE, 0.85))
	elif phase == "stack":
		var y := _stack_rect().end.y + 40.0
		var n := mini(stack_i + 1, cards.size())
		var t := "FLICK OR TAP  ·  %d / %d" % [n, cards.size()]
		if mode == "fan":
			y = _fan_slot(0).end.y + 90.0
			t = "TAP A CARD TO TURN IT"
		elif mode == "setlist":
			y = size.y * 0.94
			t = "TAP FOR THE NEXT SONG"
		draw_string_outline(_fa, Vector2(0, y), t, HORIZONTAL_ALIGNMENT_CENTER, w, 22, 6, Color(INK, 0.9))
		draw_string(_fa, Vector2(0, y), t, HORIZONTAL_ALIGNMENT_CENTER, w, 22, Color(BONE, 0.85))
	elif phase == "ready":
		var y := (_slot(9).end.y if multi else _slot(0).end.y) + 40.0
		var a := 0.6 + 0.4 * sin(age * 5.0)
		var t := ("SWIPE ACROSS TO RIP" if multi else "SWIPE TO RIP") if OPEN_STYLE == "tear" else (("SWIPE ACROSS TO DIG" if multi else "SWIPE TO DIG") if OPEN_STYLE == "dig" else ("SWIPE ACROSS TO BURST" if multi else "SWIPE TO BURST"))
		draw_string_outline(_ft, Vector2(0, y), t, HORIZONTAL_ALIGNMENT_CENTER, w, 30, 8, Color(INK, a))
		draw_string(_ft, Vector2(0, y), t, HORIZONTAL_ALIGNMENT_CENTER, w, 30, Color(col.lerp(BONE, 0.3), a))
		if not multi:
			draw_string(_fa, Vector2(0, y + 32), "or tap", HORIZONTAL_ALIGNMENT_CENTER, w, 18, Color(BONE, 0.6))
	elif phase == "show":
		var top := _slot(0).position.y - 30.0
		draw_string_outline(_ft, Vector2(0, top), "THE HAUL", HORIZONTAL_ALIGNMENT_CENTER, w, 32, 8, INK)
		draw_string(_ft, Vector2(0, top), "THE HAUL", HORIZONTAL_ALIGNMENT_CENTER, w, 32, col.lerp(BONE, 0.3))
		var y := _slot(cards.size() - 1).end.y + 44.0
		draw_string(_fa, Vector2(0, y), "tap a card to look closer", HORIZONTAL_ALIGNMENT_CENTER, w, 18, Color(BONE, 0.7))
		if pt > 0.4:
			var a := 0.55 + 0.45 * sin(age * 4.0)
			draw_string(_fa, Vector2(0, size.y - 40), "tap anywhere else to continue", HORIZONTAL_ALIGNMENT_CENTER, w, 20, Color(BONE, a))


var _tc := {}
func _tex_cached(p: String) -> Texture2D:
	if not _tc.has(p):
		_tc[p] = load(p) if ResourceLoader.exists(p) else null
	return _tc[p]


# --- 15 Dec: the ticket cut-in before a 4★/5★ reveal ------------------------------------------

func _cut_tick(dt: float) -> void:
	cut_t += dt
	for b in CUT.beats(cut_prev, cut_t):
		match b:
			"wipe":
				_cut_sfx("cast_slash", -4.0)
			"slam":
				shake = 0.45
				flash = 0.7
				flash_col = cards[cut_i].col
				if not _cut_sfx("slam", -2.0):
					panel._play(cards[cut_i].r.rarity)
				Input.vibrate_handheld(45)
			"tear":
				_cut_sfx("card_flick", -6.0)
	cut_prev = cut_t
	shake = maxf(0.0, shake - dt)
	flash = maxf(0.0, flash - dt * 2.4)
	position = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 12.0 * shake if shake > 0.0 else Vector2.ZERO
	if cut_t >= CUT.DUR:
		cut_t = -1.0
		if cut_focus:
			_start_focus(cut_i)   # cut_i == i now, so the usual reveal (5★ moment or 4★ stage) follows
	_tick_parts(dt)
	queue_redraw()


func _cut_k() -> float:
	return minf(size.x / 720.0, size.y / 760.0)


func _draw_cut(c: Dictionary) -> void:
	var k := _cut_k()
	var org := size * 0.5 - Vector2(360, 560) * k
	var base := Transform2D(0.0, Vector2(k, k), 0.0, org)
	var st: int = STARS[c.r.rarity]
	var stars := "★".repeat(st)
	var serial := absi(hash(str(c.r.id) + str(Time.get_ticks_msec() / 60000)))
	var nm := str(c.r.get("name", panel.gacha.item(c.r.id).get("name", c.r.id))).replace(" (new species)", "")
	var reduced: bool = panel.has_method("_reduced") and panel._reduced()
	CUT.draw(self, cut_t, {
		"art": c.art, "face_y": 0.3, "col": c.col, "dirx": 1.0,
		"theme": "pull_legend" if int(c.rank) >= 2 else "pull_epic",
		"stamp": "%s %s" % [stars, str(c.r.rarity).to_upper()],
		"title": nm.to_upper(), "line": "" if int(c.rank) >= 2 else str(c.line),
		"info": "PULL No. %04d · %s" % [serial % 10000, stars],
		"stub": ["PULL", "GRIMGOR'S MERCH", "No. %04d" % (serial % 10000)],
		"serial": serial,
		"fonts": {"metal": _ft, "rocker": _fa},
		"base": base, "view": Rect2(-org / k, size / k), "reduce_motion": reduced,
	})
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _cut_sfx(n: String, db := -3.0) -> bool:
	var p := "res://assets/audio/%s.wav" % n
	if not ResourceLoader.exists(p):
		return false
	var a := AudioStreamPlayer.new()
	a.stream = load(p)
	a.volume_db = db
	add_child(a)
	a.play()
	a.finished.connect(a.queue_free)
	return true
