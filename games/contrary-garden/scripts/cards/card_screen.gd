extends Control
## The Card Run screen (Nero, 8 Dec 2026: "it's easier to choose among three cards, than not
## knowing what to do"). Rules live in card_rules.gd; this file only draws and takes input.
## Plants are drawn with main.gd's own painter (m.cv = self, like the Wardrobe).
## The placement hint (gold rings on the best squares) can be turned off with H or the button.

const D := preload("res://scripts/data.gd")
const RunT := preload("res://scripts/cards/card_rules.gd")

const INK := Color("#1d1024")
const INK2 := Color("#2c1a3a")
const BONE := Color("#efe3d3")
const EMBER := Color("#ff9a3c")
const BLOOD := Color("#c2243b")
const MINT := Color("#bfe3c8")
const LILAC := Color("#c9a6dc")
const VOID := Color("#7b3fe4")
const WATER := Color("#7fc8ff")
const GOLD := Color("#ffd36b")
const RARITY_COL := {"base": BONE, "common": MINT, "rare": Color("#ff9a3c")}
const TARGET_WORDS := {"soil": "on empty soil", "plant": "on a plant", "grown": "on a grown plant",
	"grave_or_plant": "on a grave or a plant", "soil_or_grave": "on soil or a grave", "any": "on any square", "none": "no square needed"}

const PLOT := Vector2(30, 128)
const CELL := 82.0

var m
var run
var sel := -1                 # selected card in the hand
var hover := Vector2i(-1, -1)
var hover_card := -1
var hover_btn := ""
var hints := true
var best: Array = []          # hinted squares for the selected card
var night_t := 0.0            # the night show, seconds left
var floaters: Array = []      # {pos, text, col, t}
var log_line := ""
var help_open := false
var deck_open := false
var paid := false             # Mulch paid for this run
# The card picker (Nero 11:06): one card at full size in the centre, swipe through them, Select below.
var view := 0                 # which card the picker shows
var peek := false             # looking at the garden instead of the picker
var drag_from := Vector2(-1, -1)
var drag_dx := 0.0
var art_cache := {}           # path -> Texture2D or null

func setup(main) -> void:
	m = main
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	visible = false

func open() -> void:
	hints = m.save.get("cards_hints", true)
	new_run()
	visible = true
	# a first run opens with the short rules
	help_open = not m.save.get("cards_seen_help", false)
	if help_open:
		m.save["cards_seen_help"] = true
		m._write_save()

func new_run() -> void:
	run = RunT.new()
	run.setup(randi() % 1000000)
	sel = -1
	best.clear()
	night_t = 0.0
	floaters.clear()
	log_line = "Week 1. Pick a card, then a square. Earn %d Fans by Friday's gig." % run.target()
	paid = false
	deck_open = false
	view = 0
	peek = false
	queue_redraw()

func close() -> void:
	visible = false
	m._show_title()

# ------------------------------------------------------------------ layout

func _cell_rect(p: Vector2i) -> Rect2:
	return Rect2(PLOT + Vector2(p) * CELL, Vector2(CELL, CELL))

func _cell_at(pos: Vector2) -> Vector2i:
	var q := ((pos - PLOT) / CELL).floor()
	var p := Vector2i(int(q.x), int(q.y))
	return p if run.inside(p) else Vector2i(-1, -1)

func _card_rect(i: int, n: int) -> Rect2:
	var w := 200.0 if n <= 3 else 156.0
	var gap := 16.0
	var total := w * n + gap * (n - 1)
	var x0 := 590.0 + (664.0 - total) / 2.0
	return Rect2(x0 + i * (w + gap), 192, w, 284)

func _offer_rect(i: int, n: int) -> Rect2:
	var w := 220.0
	var gap := 24.0
	var total := w * n + gap * (n - 1)
	return Rect2(640.0 - total / 2.0 + i * (w + gap), 196, w, 300)

const BTNS := {
	"pass": Rect2(590, 640, 150, 48),
	"hints": Rect2(752, 640, 170, 48),
	"deck": Rect2(934, 640, 140, 48),
	"help": Rect2(1086, 640, 52, 48),
	"back": Rect2(1150, 640, 104, 48),
	"skip": Rect2(560, 530, 160, 48),
	"go": Rect2(540, 560, 200, 52),
	"again": Rect2(430, 600, 200, 52),
	"gate": Rect2(650, 600, 200, 52),
}

func picker_on() -> bool:
	if help_open or deck_open or night_t > 0.0 or peek:
		return false
	return (run.phase == "touch" and sel < 0 and not run.hand.is_empty()) or (run.phase == "offer" and not run.offer.is_empty())

func _pile() -> Array:
	return run.hand if run.phase == "touch" else run.offer

## The big card: as large as the screen allows, upright (a phone in portrait gets a tall card).
func _big_rect() -> Rect2:
	var sz := size if size.x > 0 else Vector2(1280, 720)
	var w := minf(sz.x * 0.86, (sz.y - 250.0) / 1.5)
	var h := w * 1.5
	var top := 74.0 * clampf(w / 313.0, 1.0, 2.6)
	h = minf(h, sz.y - top - 214.0 * clampf(w / 313.0, 1.0, 2.6))
	w = h / 1.5
	return Rect2(sz.x / 2.0 - w / 2.0, top, w, h)

## Picker scale: 1 on a 1280 x 720 screen, bigger on a tall phone screen.
func _ui_k() -> float:
	var sz := size if size.x > 0 else Vector2(1280, 720)
	return clampf(minf(_big_rect().size.x / 313.0, sz.x * 0.94 / 500.0), 1.0, 2.6)

## Every button on screen right now, with its rectangle.
func _rects() -> Dictionary:
	if help_open or deck_open or night_t > 0.0:
		return {}
	var sz := size if size.x > 0 else Vector2(1280, 720)
	if picker_on():
		var br := _big_rect()
		var u := _ui_k()
		var by := br.end.y + 14 * u
		var cx := sz.x / 2.0
		var out := {
			"select": Rect2(cx - 120 * u, by, 240 * u, 54 * u),
			"prev": Rect2(cx - 196 * u, by, 64 * u, 54 * u),
			"next": Rect2(cx + 132 * u, by, 64 * u, 54 * u),
			"peek": Rect2(cx - 250 * u, by + 64 * u, 240 * u, 44 * u),
			(("pass") if run.phase == "touch" else "skip"): Rect2(cx + 10 * u, by + 64 * u, 240 * u, 44 * u),
		}
		if run.phase == "touch":
			out["deck"] = Rect2(cx - 160 * u, by + 116 * u, 110 * u, 40 * u)
			out["help"] = Rect2(cx - 42 * u, by + 116 * u, 46 * u, 40 * u)
			out["back"] = Rect2(cx + 12 * u, by + 116 * u, 148 * u, 40 * u)
		return out
	match run.phase:
		"touch", "offer":
			var o := {"cards": BTNS.pass, "hints": BTNS.hints, "deck": BTNS.deck, "help": BTNS.help, "back": BTNS.back}
			if run.phase == "offer":
				o.erase("hints")
			return o
		"gig":
			return {"go": BTNS.go}
		"done":
			return {"again": BTNS.again, "gate": BTNS.gate}
	return {}

# ------------------------------------------------------------------ input

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		var hp := _cell_at(e.position) if run.phase == "touch" and night_t <= 0.0 else Vector2i(-1, -1)
		var hc := -1
		var n: int = run.hand.size() if run.phase == "touch" else run.offer.size()
		for i in n:
			var r := _card_rect(i, n) if run.phase == "touch" else _offer_rect(i, n)
			if r.has_point(e.position):
				hc = i
		var hb := ""
		var rr := _rects()
		for k in rr.keys():
			if rr[k].has_point(e.position):
				hb = k
		if picker_on():
			hp = Vector2i(-1, -1)
			hc = -1
			if drag_from.x >= 0 and (e.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
				drag_dx = e.position.x - drag_from.x
		if hp != hover or hc != hover_card or hb != hover_btn:
			hover = hp
			hover_card = hc
			hover_btn = hb
			queue_redraw()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and picker_on() and _big_rect().grow(40).has_point(e.position):
		# swipe the big card: drag left or right past 60 px to turn it; a tap is a tap
		if e.pressed:
			drag_from = e.position
			drag_dx = 0.0
		elif drag_from.x >= 0:
			var dx: float = e.position.x - drag_from.x
			drag_from = Vector2(-1, -1)
			drag_dx = 0.0
			if dx < -60.0:
				_turn(1)
			elif dx > 60.0:
				_turn(-1)
			queue_redraw()
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_RIGHT:
			_deselect()
		elif e.button_index == MOUSE_BUTTON_LEFT:
			_click(e.position)
	accept_event()

func _click(pos: Vector2) -> void:
	if help_open or deck_open:
		help_open = false
		deck_open = false
		queue_redraw()
		return
	if night_t > 0.0:
		night_t = 0.0   # click skips the night show
		queue_redraw()
		return
	var rr := _rects()
	for k in rr.keys():
		if rr[k].has_point(pos):
			_button(k)
			return
	if picker_on():
		return
	match run.phase:
		"touch":
			for i in run.hand.size():
				if _card_rect(i, run.hand.size()).has_point(pos):
					_select(i)
					return
			var p := _cell_at(pos)
			if p.x >= 0 and sel >= 0:
				_play(p)
		"offer":
			for i in run.offer.size():
				if _offer_rect(i, run.offer.size()).has_point(pos):
					_take(i)
					return

func _unhandled_key_input(e: InputEvent) -> void:
	if not visible or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	get_viewport().set_input_as_handled()
	if help_open or deck_open:
		help_open = false
		deck_open = false
		queue_redraw()
		return
	if night_t > 0.0:
		night_t = 0.0
		queue_redraw()
		return
	var k: int = e.keycode
	if picker_on():
		if k in [KEY_LEFT, KEY_A]:
			_turn(-1)
		elif k in [KEY_RIGHT, KEY_D]:
			_turn(1)
		elif k in [KEY_ENTER, KEY_SPACE]:
			_button("select")
		elif k == KEY_G:
			_button("peek")
		elif k >= KEY_1 and k <= KEY_4 and k - KEY_1 < _pile().size():
			view = k - KEY_1
			queue_redraw()
		elif k == KEY_P and run.phase == "touch":
			_button("pass")
		elif k in [KEY_S, KEY_ESCAPE] and run.phase == "offer":
			_button("skip")
		elif k == KEY_ESCAPE:
			close()
		elif k == KEY_F1:
			_button("help")
		return
	if k == KEY_G and peek:
		_button("cards")
		return
	match run.phase:
		"touch":
			if k >= KEY_1 and k <= KEY_4:
				_select(k - KEY_1)
			elif k == KEY_ESCAPE:
				_button("cards")
			elif k == KEY_H:
				_button("hints")
			elif k == KEY_P:
				_button("pass")
			elif k == KEY_F1:
				_button("help")
			elif k in [KEY_ENTER, KEY_SPACE] and sel >= 0 and RunT.card(run.hand[sel]).get("target", "none") == "none":
				_play(Vector2i(-1, -1))
		"offer":
			if k >= KEY_1 and k <= KEY_3:
				_take(k - KEY_1)
			elif k in [KEY_ESCAPE, KEY_S]:
				_take(-1)
		"gig":
			if k in [KEY_ENTER, KEY_SPACE, KEY_ESCAPE]:
				_button("go")
		"done":
			if k in [KEY_ENTER, KEY_SPACE]:
				_button("again")
			elif k == KEY_ESCAPE:
				_button("gate")

func _button(k: String) -> void:
	match k:
		"pass":
			sel = -1
			best.clear()
			_after(func(): run.pass_touch(), "You let the touch pass.")
		"hints":
			hints = not hints
			m.save["cards_hints"] = hints
			m._write_save()
			_refresh_best()
			log_line = "Placement hints on: gold rings mark the best squares." if hints else "Placement hints off. The garden is all yours."
		"deck":
			deck_open = true
		"prev":
			_turn(-1)
		"next":
			_turn(1)
		"peek":
			peek = true
			log_line = "Your garden. Back to the cards when you're ready (G)."
		"cards":
			peek = false
			sel = -1
			best.clear()
		"select":
			if run.phase == "offer":
				_take(view)
			else:
				_select(view)
				if sel < 0:
					return
				if RunT.card(run.hand[sel]).get("target", "none") == "none":
					_play(Vector2i(-1, -1))
					return
		"help":
			help_open = true
		"back":
			close()
			return
		"skip":
			_take(-1)
			return
		"go":
			run.next_week()
			log_line = "Week %d. The gig is at %s: %d Fans. Pick a passive for the road." % [run.week + 1, RunT.GIGS[run.week], run.target()]
			m._sfx("riff")
		"again":
			new_run()
			m._sfx("slam")
		"gate":
			close()
			return
	queue_redraw()

func _select(i: int) -> void:
	if i < 0 or i >= run.hand.size():
		return
	if sel == i and RunT.card(run.hand[i]).get("target", "none") == "none":
		_play(Vector2i(-1, -1))
		return
	if not run.playable(run.hand[i]):
		log_line = "%s has nowhere to go right now." % RunT.card(run.hand[i]).name
		queue_redraw()
		return
	sel = i
	m._sfx("chord")
	_refresh_best()
	var cd: Dictionary = RunT.card(run.hand[i])
	if cd.get("target", "none") == "none":
		log_line = "%s: click it again (or Enter) to play it." % cd.name
	else:
		log_line = "%s: now pick where it goes (%s).%s" % [cd.name, TARGET_WORDS[cd.target], " Gold rings are the best spots." if hints and not best.is_empty() else ""]
	queue_redraw()

func _turn(d: int) -> void:
	var n := _pile().size()
	if n == 0:
		return
	view = (view + d + n) % n
	m._sfx("chord")
	queue_redraw()

func _deselect() -> void:
	sel = -1
	best.clear()
	queue_redraw()

func _refresh_best() -> void:
	best = run.best_targets(sel) if hints and sel >= 0 and run.phase == "touch" else []
	# a hint that marks half the garden says nothing: hide it
	if best.size() > 8:
		best.clear()

func _play(p: Vector2i) -> void:
	if sel < 0:
		return
	var id: String = run.hand[sel]
	var at := _cell_rect(p).get_center() if p.x >= 0 else Vector2(380, 380)
	var i := sel
	sel = -1
	best.clear()
	_after(func(): return run.play(i, p), "")
	if id.begins_with("sow_"):
		m._sfx("slam")
		_float(at, "sown", MINT)
	elif id in ["baptise", "downpour"]:
		m._sfx("chord")
		_float(at, "+water", WATER)
	elif id == "encore":
		m._sfx("riff")
		_float(Vector2(860, 170), "ENCORE!", EMBER)
	else:
		m._sfx("riff")

## Run a rules step; if it brought the night, play the night show.
func _after(step: Callable, line: String) -> void:
	var day_before: int = run.day + run.week * 100
	var res = step.call()
	if res is String and res != "":
		log_line = res
	elif line != "":
		log_line = line
	if run.day + run.week * 100 != day_before or run.phase != "touch":
		_night_show()
	view = 0
	peek = false
	queue_redraw()

func _night_show() -> void:
	var ln: Dictionary = run.last_night
	night_t = 0.6 if m.reduce_motion else 1.8
	for p in ln.fans.keys():
		_float(_cell_rect(p).get_center() + Vector2(0, -26), "+%d" % ln.fans[p], GOLD)
		for k in 3:
			floaters.append({"pos": _cell_rect(p).get_center() + Vector2(-20 + k * 20, -10), "text": "", "note": true, "col": D.TYPES[D.SPECIES[run.at(p).species].type].tint.lightened(0.35), "t": -0.15 * k})
	for p in ln.wilted:
		_float(_cell_rect(p).get_center(), "wilts", LILAC)
	for p in ln.died:
		_float(_cell_rect(p).get_center(), "dies", BLOOD)
	for p in ln.grew:
		_float(_cell_rect(p).get_center() + Vector2(0, 30), "grows!", MINT)
	if not ln.died.is_empty():
		m._sfx("frost")
	else:
		m._sfx("chord")
	var bits: Array = ["Night falls. The garden plays to the crowd: +%d Fans." % ln.total]
	if not ln.wilted.is_empty():
		bits.append("%d wilting." % ln.wilted.size())
	if not ln.died.is_empty():
		bits.append("%d dead." % ln.died.size())
	log_line = " ".join(bits)
	if run.phase == "done":
		_pay()

func _take(i: int) -> void:
	if run.phase != "offer":
		return
	var id: String = run.offer[i] if i >= 0 and i < run.offer.size() else ""
	run.take(i)
	view = 0
	peek = false
	if id == "":
		log_line = "You keep your deck as it is. Day %d." % (run.day + 1)
	else:
		var cd: Dictionary = RunT.card(id)
		log_line = ("%s joins your deck. Day %d." % [cd.name, run.day + 1]) if cd.kind == "active" else ("%s: it works for the rest of the run. Day %d." % [cd.name, run.day + 1])
		m._sfx("riff")
	queue_redraw()

## End of a run: Mulch for the Merch Stand (1 per week held, +2 for headlining) and the records.
func _pay() -> void:
	if paid:
		return
	paid = true
	var r: Dictionary = run.result()
	var mulch: int = r.weeks + (2 if r.won else 0)
	if mulch > 0 and m.gacha != null:
		m.gacha.add_resource("mulch", mulch)
	m.save["cards_runs"] = int(m.save.get("cards_runs", 0)) + 1
	if r.won:
		m.save["cards_wins"] = int(m.save.get("cards_wins", 0)) + 1
	m.save["cards_best"] = maxi(int(m.save.get("cards_best", 0)), r.fans)
	m._write_save()

func _float(pos: Vector2, text: String, col: Color) -> void:
	floaters.append({"pos": pos, "text": text, "col": col, "t": 0.0})

func _process(dt: float) -> void:
	if not visible:
		return
	if night_t > 0.0:
		night_t = maxf(0.0, night_t - dt)
	for f in floaters:
		f.t += dt
	floaters = floaters.filter(func(f): return f.t < 1.6)
	queue_redraw()

# ------------------------------------------------------------------ drawing

func _draw() -> void:
	# sky to soil
	for i in 24:
		var t := float(i) / 24
		draw_rect(Rect2(0, 720 * t, 1280, 31), Color("#3a2550").lerp(Color("#140b1a"), t))
	_draw_garden()
	_draw_side()
	for f in floaters:
		var a: float = clampf(1.6 - f.t, 0.0, 1.0)
		if f.get("note", false):
			if f.t > 0.0:
				_note(f.pos + Vector2(sin(f.t * 6.0) * 8.0, -f.t * 60.0), 5.0, Color(f.col, a), int(f.pos.x) % 2 == 0)
			continue
		_text(f.pos + Vector2(0, -f.t * 30.0), f.text, m.metal, 26, Color(f.col, a), true, Color(INK, a))
	if night_t > 0.0:
		draw_rect(Rect2(PLOT, Vector2(CELL, CELL) * RunT.SIZE), Color(0.05, 0.02, 0.12, 0.35 * minf(1.0, night_t)))
	if picker_on():
		_draw_picker()
	elif night_t <= 0.0:
		match run.phase:
			"gig":
				_draw_gig()
			"done":
				_draw_done()
	if help_open:
		_draw_help()
	elif deck_open:
		_draw_deck()

func _draw_garden() -> void:
	var keep = m.cv
	m.cv = self
	var painted: bool = not m.spr.get("tiles", {}).is_empty()
	if painted:
		m._draw_hedge_frame()
	else:
		draw_rect(Rect2(PLOT - Vector2(6, 6), Vector2(CELL * RunT.SIZE + 12, CELL * RunT.SIZE + 12)), Color("#5d8c4f"))
	var sel_id: String = run.hand[sel] if sel >= 0 and sel < run.hand.size() else ""
	var show_reach: bool = sel_id == "well" or (hover.x >= 0 and run.at(hover).type == "well")
	for p in run.cells():
		var r := _cell_rect(p)
		var c: Dictionary = run.at(p)
		if painted:
			var tn := "soil" if (p.x + p.y) % 2 == 0 else "soil_deep"
			if run.is_plant(c) and c.water >= RunT.MAX_WATER:
				tn = "soil_wet"
			draw_texture_rect(m._tile(tn), r, false)
		else:
			draw_rect(r.grow(-2), m.C_SOIL if (p.x + p.y) % 2 == 0 else m.C_SOIL2)
		if show_reach and run.near_well(p):
			draw_rect(r.grow(-3), Color(WATER, 0.18))
		match c.type:
			"well":
				_draw_well(r.get_center())
			"grave":
				if painted:
					draw_texture_rect(m._tile_file(m.spr.tiles.objects.grave), r, false)
				else:
					m._draw_grave(r.get_center(), c)
			"plant":
				var sway := 0.0 if m.reduce_motion else sin(m.t_total * 2.1 + float(p.x * 7 + p.y * 3)) * 0.09
				var sc := 1.0
				if RunT.stage(c) >= 1 and not m.reduce_motion:
					sc = 1.0 - maxf(0.0, sin(m.t_total * 4.2 + float(p.x * 7 + p.y * 3))) * 0.04
				m.rage = 0.0
				m.snarl = 0.6 if hover == p else 0.0
				var tex := plant_art(c, true)
				if tex != null:
					var foot := r.get_center() + Vector2(0, 34)
					var hgt := CELL * (0.8 if RunT.stage(c) == 0 else 1.05)
					var wid := hgt * float(tex.get_width()) / float(tex.get_height())
					draw_set_transform(foot, sway * 0.5, Vector2(1.0, sc))
					draw_texture_rect(tex, Rect2(Vector2(-wid / 2.0, -hgt), Vector2(wid, hgt)), false)
					draw_set_transform(Vector2.ZERO)
				else:
					m._draw_plant(r.get_center() + Vector2(0, 30), c, sc, sway)
				m.snarl = 0.0
				_draw_badges(r, p, c)
	# band links between bandmates
	for p in run.cells():
		if run.bandmates(p) > 0 and RunT.stage(run.at(p)) >= 1:
			for o in [Vector2i(1, 0), Vector2i(0, 1)]:
				var q: Vector2i = p + o
				if run.inside(q) and run.is_plant(run.at(q)) and not run.is_flower(run.at(q)) and RunT.stage(run.at(q)) >= 1 \
						and D.SPECIES[run.at(q).species].type == D.SPECIES[run.at(p).species].type:
					var a := _cell_rect(p).get_center()
					var b := _cell_rect(q).get_center()
					var mid := (a + b) / 2.0 + Vector2(0, 22)
					draw_circle(mid, 7, Color(D.TYPES[D.SPECIES[run.at(p).species].type].tint, 0.95))
					draw_arc(mid, 7, 0, TAU, 14, INK, 2.0)
	# targets and hints
	if sel_id != "" and run.phase == "touch" and night_t <= 0.0:
		for p in run.cells():
			var r := _cell_rect(p).grow(-3)
			if run.can_target(sel_id, p):
				draw_rect(r, Color(MINT, 0.7), false, 2.0)
			else:
				draw_rect(r, Color(INK, 0.35))
		var pulse := 0.5 + 0.5 * sin(m.t_total * 5.0)
		for p in best:
			var r := _cell_rect(p).grow(-1)
			draw_rect(r, Color(GOLD, 0.55 + 0.45 * pulse), false, 4.0)
			_text(r.position + Vector2(r.size.x / 2.0, 14), "BEST", m.body, 11, GOLD, true, INK)
	if hover.x >= 0:
		draw_rect(_cell_rect(hover).grow(-2), Color(BONE, 0.9), false, 2.0)
	# singing: every plant earning Fans tonight lets notes rise, in its metal type's colour
	for p in run.cells():
		var c: Dictionary = run.at(p)
		var sings: bool = run.fans_of(p) > 0 or run.bloomed(c)
		if not sings:
			continue
		var col: Color = D.TYPES[D.SPECIES[c.species].type].tint.lightened(0.35)
		var base := _cell_rect(p).position + Vector2(CELL * 0.7, 18)
		if m.reduce_motion:
			_note(base, 4.0, Color(col, 0.8))
			continue
		for k in 2:
			var ph := fmod(m.t_total * 0.45 + float(p.x) * 0.37 + float(p.y) * 0.61 + k * 0.5, 1.0)
			var at := base + Vector2(sin(ph * TAU + k) * 7.0 - k * 22.0, -ph * 34.0)
			_note(at, 3.6 + k * 0.6, Color(col, sin(ph * PI) * 0.9), k == 1)
	# what the picked card would change on the hovered square (Nero 11:37: easy to read)
	if sel_id != "" and hover.x >= 0 and run.can_target(sel_id, hover) and night_t <= 0.0:
		_draw_preview(sel, hover)
	m.cv = keep
	# the line under the garden: what the hovered square is, or what the card would do there
	_wrap(Vector2(30, 652), _hover_text(), m.body, 14, BONE, 520)

# ------------------------------------------------------------------ art slots (art desk, 8 Dec)
# Files dropped into these folders are used as soon as they exist; until then the code-drawn look stays.
#   res://assets/card_run/cards/<card id>.png          full-art card, 2:3, text drawn over it
#   res://assets/card_run/models/<species>_<S|B|BF|BL>.png   full model per stage
#   res://assets/card_run/small/<species>_<stage>.png  small garden model
#   res://assets/card_run/rare/<species>_<stage>_rare.png    rare variant (looks only, for the Wardrobe step)
const ART := "res://assets/card_run/"

func _art(path: String) -> Texture2D:
	if not art_cache.has(path):
		art_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return art_cache[path]

func card_art(id: String) -> Texture2D:
	return _art(ART + "cards/%s.png" % id)

## A plant's painted model for the Card Run (small for the garden), or null to fall back to code.
func plant_art(c: Dictionary, small: bool, rare := false) -> Texture2D:
	var st: String = c.form
	if st == "A" or st == "AF":
		st = "B" if st == "A" else "BF"
	if rare:
		var rt := _art(ART + "rare/%s_%s_rare.png" % [c.species, st])
		if rt != null:
			return rt
	var t := _art(ART + ("small/" if small else "models/") + "%s_%s.png" % [c.species, st])
	if t == null and small:
		t = _art(ART + "models/%s_%s.png" % [c.species, st])
	return t

func _draw_picker() -> void:
	var sz := size if size.x > 0 else Vector2(1280, 720)
	draw_rect(Rect2(Vector2.ZERO, sz), Color(0.05, 0.02, 0.08, 0.94))
	var u := _ui_k()
	var pile := _pile()
	var n := pile.size()
	view = clampi(view, 0, maxi(0, n - 1))
	var head: String
	if run.phase == "offer":
		var passive: bool = n > 0 and RunT.card(pile[0]).kind == "passive"
		head = "PICK A PASSIVE FOR THE ROAD" if passive else "NIGHT %d IS OVER: TAKE A CARD" % (run.week * RunT.DAYS_PER_WEEK + run.day)
	else:
		head = "WEEK %d · DAY %d · TOUCH %d OF %d" % [run.week + 1, run.day + 1, run.touch + 1, RunT.TOUCHES]
	_text(Vector2(sz.x / 2.0, 40 * u), head, m.metal, int(30 * u), Color("#f1d6ff"), true, INK)
	if run.phase == "touch":
		_text(Vector2(sz.x / 2.0, 62 * u), "Fans this week %d / %d · tonight %d" % [run.week_fans, run.target(), _tonight()], m.body, int(14 * u), GOLD, true)
	var br := _big_rect()
	# the neighbours peek in from the sides
	for d in [-1, 1]:
		if n > 1:
			var j: int = (view + d + n) % n
			var sr := Rect2(br.position + Vector2(d * br.size.x * 0.86, br.size.y * 0.08), br.size * 0.84)
			_draw_big_card(sr, pile[j], 0.35)
	var off := clampf(drag_dx, -br.size.x * 0.5, br.size.x * 0.5)
	_draw_big_card(Rect2(br.position + Vector2(off, 0), br.size), pile[view], 1.0)
	# dots
	for i in n:
		var dp := Vector2(sz.x / 2.0 + (i - (n - 1) / 2.0) * 22.0, br.end.y + 4)
		draw_circle(dp + Vector2((i - (n - 1) / 2.0) * 22.0 * (u - 1.0), 4 * (u - 1.0)), (5 if i == view else 3.5) * u, GOLD if i == view else Color(BONE, 0.5))
	var rr := _rects()
	var cd: Dictionary = RunT.card(pile[view])
	var can: bool = run.phase == "offer" or run.playable(pile[view])
	var sel_label := "Take it" if run.phase == "offer" else ("Select" if can else "Nowhere to play")
	_btn(rr.select, sel_label, hover_btn == "select" and can, can)
	_btn(rr.prev, "<", hover_btn == "prev")
	_btn(rr.next, ">", hover_btn == "next")
	_btn(rr.peek, "See the garden (G)", hover_btn == "peek")
	if rr.has("pass"):
		_btn(rr.pass, "Pass (P)", hover_btn == "pass")
	if rr.has("skip"):
		_btn(rr.skip, "Skip (S)", hover_btn == "skip")
	for k in ["deck", "help", "back"]:
		if rr.has(k):
			_btn(rr[k], {"deck": "Deck", "help": "?", "back": "Gate"}[k], hover_btn == k)
	_text(Vector2(sz.x / 2.0, rr.peek.end.y + (68 if rr.has("deck") else 22) * u), "Swipe or use the arrows · %s" % ("then pick its square on the garden" if cd.get("target", "none") != "none" and run.phase == "touch" else "Enter to choose"), m.body, int(12 * u), Color(LILAC, 0.8), true)

## A card at full size: the art fills it (when painted), the name sits on top and the rules on a
## dark band at the bottom, over the picture.
func _draw_big_card(r: Rect2, id: String, a: float) -> void:
	var cd: Dictionary = RunT.card(id)
	var passive: bool = cd.kind == "passive"
	var edge: Color = LILAC if passive else RARITY_COL.get(cd.rarity, BONE)
	var k := r.size.x / 320.0   # text scale
	draw_rect(Rect2(r.position + Vector2(6, 10), r.size), Color(0, 0, 0, 0.4 * a))
	draw_rect(r, Color(INK2.darkened(0.3), a))
	var tex := card_art(id)
	if tex != null:
		draw_texture_rect(tex, r, false, Color(1, 1, 1, a))
	else:
		# no painting yet: a dark field with the code-drawn subject, large
		for i in 12:
			var t := float(i) / 12
			draw_rect(Rect2(r.position.x, r.position.y + r.size.y * t, r.size.x, r.size.y / 12.0 + 1), Color(Color("#3a2550").lerp(Color("#120a18"), t), a))
		var mid := r.position + Vector2(r.size.x / 2.0, r.size.y * 0.42)
		if cd.has("species"):
			var keep = m.cv
			m.cv = self
			var flower: bool = D.SPECIES[cd.species].kind == "flower"
			var sprout := {"type": "plant", "species": cd.species, "form": "S", "graft": "", "scars": 0, "water": 2, "wilt": 0}
			var big := plant_art(sprout, false)
			if big != null:
				var hgt := r.size.y * 0.42
				var wid := hgt * float(big.get_width()) / float(big.get_height())
				draw_texture_rect(big, Rect2(mid + Vector2(-wid / 2.0, -hgt * 0.62), Vector2(wid, hgt)), false, Color(1, 1, 1, a))
			else:
				m._draw_plant(mid + Vector2(0, r.size.y * 0.2), sprout, 3.6 * k, 0.0 if m.reduce_motion else sin(m.t_total * 2.0) * 0.05)
			m.cv = keep
		else:
			draw_set_transform(mid, 0.0, Vector2(1.9, 1.9) * k)
			_icon(Vector2.ZERO, id, a)
			draw_set_transform(Vector2.ZERO)
	# name strip
	var top := Rect2(r.position, Vector2(r.size.x, 52 * k))
	draw_rect(top, Color(INK, 0.78 * a))
	_text(Vector2(r.get_center().x, r.position.y + 36 * k), cd.name, m.rocker, int(26 * k), Color(BONE, a), true)
	if cd.has("species"):
		var tp: String = D.SPECIES[cd.species].type
		var role: String = RunT.SP[cd.species].get("role", "")
		_text(Vector2(r.position.x + 12, top.end.y + 18 * k), D.TYPES[tp].name.to_upper() + ("  ·  " + role if role != "" else ""), m.body, int(13 * k), Color(D.TYPES[tp].tint.lightened(0.3), a), false, Color(INK, a))
	# rules band
	var band := Rect2(r.position.x, r.end.y - r.size.y * 0.4, r.size.x, r.size.y * 0.4)
	for i in 8:
		var t := float(i) / 8
		draw_rect(Rect2(band.position.x, band.position.y + band.size.y * t * 0.25, band.size.x, band.size.y * 0.25 / 8 + 1), Color(INK, (0.15 + 0.65 * t) * a))
	draw_rect(Rect2(band.position + Vector2(0, band.size.y * 0.25), band.size * Vector2(1, 0.75)), Color(INK, 0.85 * a))
	# Nero 11:37: effects must read at a glance. A gold headline in plain words, a diagram of the
	# squares it changes (when it has one), then the detail.
	var hy := band.position.y + band.size.y * 0.22 + 4 * k
	_wrap(Vector2(band.position.x + 16 * k, hy), str(cd.get("short", "")), m.rocker, int(19 * k), Color(GOLD, a), band.size.x - 32 * k)
	var tx := band.position.x + 16 * k
	var hh: float = m.rocker.get_multiline_string_size(str(cd.get("short", "")), HORIZONTAL_ALIGNMENT_LEFT, band.size.x - 32 * k, int(19 * k)).y
	var ty := hy + hh + 8 * k
	if DIAG.has(id):
		_draw_diagram(Vector2(tx, ty - 10 * k), 21.0 * k, id, a)
		tx += 21.0 * k * 3 + 12 * k
	_wrap(Vector2(tx, ty), cd.text, m.body, int(13 * k), Color(BONE, 0.92 * a), band.position.x + band.size.x - 16 * k - tx)
	var foot: String = "PASSIVE · works the whole run" if passive else ("ACTIVE · " + str(TARGET_WORDS[cd.get("target", "none")]))
	_text(Vector2(r.get_center().x, r.end.y - 14 * k), foot, m.body, int(13 * k), Color(edge, a), true)
	draw_rect(r, Color(edge, a), false, 3.0)

## What a card does to the squares around where you play it. Colours: blue drops, green growth,
## gold Fans, red thirst or theft. The middle square is the one you pick.
const C_DROP := Color("#7fc8ff")
const C_GROW := Color("#9be37f")
const C_FAN := Color("#ffd36b")
const C_BAD := Color("#ff8a8a")
const PLUS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const DIAG := {
	"baptise": {"c": ["+2", "drop"], "plus": ["+1", "drop"]},
	"downpour": {"c": ["+1", "drop"], "plus": ["+1", "drop"], "corner": ["+1", "drop"]},
	"well": {"c": ["W", "drop"], "plus": ["full", "drop"]},
	"shovel": {"c": ["X", "bad"], "plus": ["+1", "grow"]},
	"fertilise": {"c": ["+2", "grow"]},
	"mosh": {"c": ["+1", "fan"]},
	"sow_thistle": {"c": ["4+", "fan"], "plus": ["+1", "bad"]},
	"sow_nightshade": {"c": ["+3", "fan"], "plus": ["-1", "bad"]},
	"sow_moss": {"c": ["+1", "fan"], "plus": ["+1", "fan"]},
	"sow_daisy": {"c": ["dies", "bad"], "plus": ["+1", "fan"]},
	"sow_amp_lily": {"c": ["", "fan"], "plus": ["+1", "fan"]},
	"sow_riot_poppy": {"c": ["", "fan"], "plus": ["+2", "fan"]},
	"sow_hush_tulip": {"c": ["", "drop"], "plus": ["-1", "drop"]},
	"sow_ballad_iris": {"c": ["", "grow"], "plus": ["+1", "grow"]},
	"sow_requiem_orchid": {"c": ["", "fan"], "plus": ["safe", "grow"]},
}

func _diag_col(kind: String) -> Color:
	return {"drop": C_DROP, "grow": C_GROW, "fan": C_FAN, "bad": C_BAD}.get(kind, BONE)

func _draw_diagram(at: Vector2, cs: float, id: String, a: float) -> void:
	var dg: Dictionary = DIAG[id]
	for y in 3:
		for x in 3:
			var o := Vector2i(x - 1, y - 1)
			var r := Rect2(at + Vector2(x, y) * cs, Vector2(cs, cs)).grow(-1)
			var e: Array = []
			if o == Vector2i.ZERO:
				e = dg.get("c", [])
			elif o in PLUS:
				e = dg.get("plus", [])
			else:
				e = dg.get("corner", [])
			draw_rect(r, Color(0.2, 0.12, 0.24, a) if e.is_empty() else Color(_diag_col(e[1]).darkened(0.55), a))
			draw_rect(r, Color(BONE, (0.9 if o == Vector2i.ZERO else 0.3) * a), false, 1.5 if o == Vector2i.ZERO else 1.0)
			if not e.is_empty():
				_text(r.get_center() + Vector2(0, cs * 0.18), e[0], m.body, int(cs * (0.42 if e[0].length() > 2 else 0.55)), Color(_diag_col(e[1]), a), true)

## Plays the card on a copy and labels every square it would change: drops, growth, scars, a new
## well or plant, a cleared square. Shown while the card hovers over a legal square.
func _draw_preview(i: int, p: Vector2i) -> void:
	var r = run.copy()
	r.touch = 0
	if r.play(i, p) == "":
		return
	for q in run.cells():
		var a: Dictionary = run.at(q)
		var b: Dictionary = r.at(q)
		var bits: Array = []
		if a.type != b.type:
			match b.type:
				"well": bits.append(["WELL", C_DROP])
				"plant": bits.append(["SOWN", C_GROW])
				"soil": bits.append(["CLEARED", C_BAD])
		elif b.type == "plant":
			var dw: int = int(b.water) - int(a.water)
			var dg: int = int(b.growth) - int(a.growth)
			var ds: int = int(b.get("scars", 0)) - int(a.get("scars", 0))
			if dw != 0:
				bits.append(["%+d drop%s" % [dw, "" if absi(dw) == 1 else "s"], C_DROP])
			if dg != 0:
				bits.append(["+%d grow" % dg, C_GROW])
			if ds != 0:
				bits.append(["+%d Fan" % ds, C_FAN])
		if bits.is_empty():
			continue
		var rr := _cell_rect(q)
		draw_rect(rr.grow(-2), Color(0.05, 0.02, 0.1, 0.45))
		draw_rect(rr.grow(-2), Color(bits[0][1], 0.95), false, 3.0)
		for k in bits.size():
			_text(rr.position + Vector2(rr.size.x / 2.0, rr.size.y / 2.0 - 6 + k * 18 - (bits.size() - 1) * 9), bits[k][0], m.rocker, 16, bits[k][1], true, INK)

## A music note (Nero 11:39: plants need notes to show they are singing).
func _note(at: Vector2, sz: float, col: Color, double := false) -> void:
	draw_set_transform(at, -0.35, Vector2(1.0, 0.75))
	draw_circle(Vector2.ZERO, sz, col)
	draw_set_transform(Vector2.ZERO)
	draw_line(at + Vector2(sz * 0.85, 0), at + Vector2(sz * 0.85, -sz * 3.2), col, maxf(1.5, sz * 0.32))
	if double:
		draw_circle(at + Vector2(sz * 2.4, -sz * 0.5), sz * 0.9, col)
		draw_line(at + Vector2(sz * 3.2, -sz * 0.5), at + Vector2(sz * 3.2, -sz * 3.6), col, maxf(1.5, sz * 0.32))
		draw_line(at + Vector2(sz * 0.85, -sz * 3.2), at + Vector2(sz * 3.2, -sz * 3.6), col, maxf(2.0, sz * 0.6))
	else:
		draw_line(at + Vector2(sz * 0.85, -sz * 3.2), at + Vector2(sz * 2.0, -sz * 2.2), col, maxf(1.5, sz * 0.4))

func _draw_well(at: Vector2) -> void:
	draw_circle(at + Vector2(0, 6), 30, Color("#6b6478"))
	draw_circle(at + Vector2(0, 4), 30, Color("#9a93a8"))
	for i in 8:
		var a := float(i) / 8 * TAU
		draw_circle(at + Vector2(0, 4) + Vector2.from_angle(a) * 27, 6, Color("#b8b1c6"))
	draw_circle(at + Vector2(0, 4), 21, Color("#1f4f7a"))
	var rp := 0.0 if m.reduce_motion else fmod(m.t_total * 0.8, 1.0)
	draw_arc(at + Vector2(0, 4), 6 + rp * 13, 0, TAU, 20, Color(WATER, 1.0 - rp), 2.0)
	draw_circle(at + Vector2(-6, -2), 3, Color(1, 1, 1, 0.6))

func _draw_badges(r: Rect2, p: Vector2i, c: Dictionary) -> void:
	# water drops, bottom left
	for k in RunT.MAX_WATER:
		var dp := r.position + Vector2(10 + k * 11, r.size.y - 10)
		var full: bool = k < c.water or run.near_well(p)
		draw_circle(dp, 4.5, WATER if full else Color(INK, 0.6))
		draw_arc(dp, 4.5, 0, TAU, 10, INK, 1.5)
	# Fans a night, top right, for grown plants
	if not run.is_flower(c) and RunT.stage(c) >= 1:
		var f: int = run.fans_of(p)
		var tag := r.position + Vector2(r.size.x - 16, 14)
		draw_circle(tag, 12, INK)
		draw_arc(tag, 12, 0, TAU, 16, GOLD, 2.0)
		_text(tag + Vector2(0, 5), str(f), m.rocker, 14, GOLD, true)
	if c.get("wilt", 0) > 0:
		_text(r.position + Vector2(r.size.x / 2.0, r.size.y - 18), "WILTING", m.body, 11, LILAC, true, INK)
	elif not run.near_well(p) and c.water < run.thirst(p):
		_text(r.position + Vector2(r.size.x / 2.0, r.size.y - 18), "DRY TONIGHT", m.body, 10, Color("#ffb3b3"), true, INK)

func _hover_text() -> String:
	if run.phase != "touch":
		return ""
	if hover.x < 0:
		if sel < 0:
			return "Hover a square to read it. Cards: 1-%d · H hints · P pass · Esc back" % run.hand.size()
		return ""
	var c: Dictionary = run.at(hover)
	var sel_id: String = run.hand[sel] if sel >= 0 else ""
	if sel_id != "" and run.can_target(sel_id, hover):
		var cd: Dictionary = RunT.card(sel_id)
		if cd.has("species") and not run.is_flower({"type": "plant", "species": cd.species}):
			var r = run.copy()
			r.put(hover, r._new_plant(cd.species))
			return "Sow here: grown, this %s would earn %d Fans a night (band, anthems and perks as the garden stands)." % [D.SPECIES[cd.species].common, r.power(hover, true)]
		if cd.has("species"):
			var n := 0
			for q in run.around(hover):
				if run.is_plant(run.at(q)) and not run.is_flower(run.at(q)):
					n += 1
			return "Sow here: in bloom, its anthem reaches %d plant%s beside it. %s" % [n, "" if n == 1 else "s", RunT.SP[cd.species].perk_help]
		return "%s here: %s. The squares it changes are marked." % [cd.name, cd.get("short", "")]
	match c.type:
		"soil":
			return "Empty soil.%s" % (" A well keeps it wet." if run.near_well(hover) else "")
		"well":
			return "A well: plants within %d step%s are filled up every night." % [2 if run.has("drip_line") else 1, "s" if run.has("drip_line") else ""]
		"grave":
			return "A grave. A Shovel clears it and feeds the plants beside it."
		"plant":
			var s: Dictionary = RunT.SP[c.species]
			var name: String = D.SPECIES[c.species].forms.get(c.form, D.SPECIES[c.species].common)
			var st := RunT.stage(c)
			var bits: Array = [name]
			bits.append("water %d/%d, drinks %d%s" % [c.water, RunT.MAX_WATER, run.thirst(hover), " (a well fills it)" if run.near_well(hover) else ""])
			if run.is_flower(c):
				bits.append("blooms in %d night%s" % [s.grow - c.growth, "" if s.grow - c.growth == 1 else "s"] if c.form == "S" else "in bloom")
				bits.append(s.perk_help)
			else:
				if st == 0:
					bits.append("grows up in %d" % maxi(1, s.grow - c.growth))
				elif st == 1:
					bits.append("grand form in %d" % maxi(1, s.grand - c.growth))
				bits.append("%d Fans a night%s" % [run.power(hover, true), " once grown" if st == 0 else ""])
				if run.bandmates(hover) > 0:
					bits.append("band of %d. %s" % [run.bandmates(hover) + 1, RunT.BAND_HELP[D.SPECIES[c.species].type]])
				bits.append(s.perk_help)
			return " · ".join(bits)
	return ""

func _draw_side() -> void:
	_text(Vector2(30, 46), "THE CARD RUN", m.metal, 38, Color("#f1d6ff"))
	_text(Vector2(300, 44), "run %d" % run.seed_code, m.body, 12, Color(BONE, 0.5))
	var wk: int = mini(run.week, RunT.WEEKS - 1)
	_text(Vector2(590, 44), "Week %d of %d · Day %d of %d · Touch %d of %d" % [wk + 1, RunT.WEEKS, mini(run.day + 1, RunT.DAYS_PER_WEEK), RunT.DAYS_PER_WEEK, run.touch + 1, RunT.TOUCHES], m.rocker, 20, BONE)
	# the Fans meter for this week's gig
	var mr := Rect2(590, 60, 664, 26)
	draw_rect(mr, INK)
	var fr: float = clampf(float(run.week_fans) / float(run.target()), 0.0, 1.0)
	draw_rect(Rect2(mr.position, Vector2(mr.size.x * fr, mr.size.y)), GOLD if fr >= 1.0 else EMBER)
	draw_rect(mr, BONE, false, 1.5)
	_text(mr.position + Vector2(10, 19), "Fans this week %d / %d for the gig at %s" % [run.week_fans, run.target(), RunT.GIGS[wk]], m.body, 14, INK if fr > 0.55 else BONE)
	_text(Vector2(590, 108), "Total Fans %d · tonight the garden would earn %d" % [run.total_fans, _tonight()], m.body, 14, Color(BONE, 0.85))
	# passives on the table
	var x := 590.0
	if run.passives.is_empty():
		_text(Vector2(x, 140), "No passives yet. Each gig you hold lets you pick one.", m.body, 13, Color(LILAC, 0.8))
	for id in run.passives:
		var nm: String = RunT.card(id).name
		var w: float = m.body.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 20
		var r := Rect2(x, 124, w, 26)
		draw_rect(r, Color(VOID, 0.5))
		draw_rect(r, LILAC, false, 1.5)
		_text(r.position + Vector2(10, 18), nm, m.body, 13, BONE)
		x += w + 8
	# the hand
	if run.phase == "touch" and not picker_on():
		var n: int = run.hand.size()
		for i in n:
			var id: String = run.hand[i]
			var r := _card_rect(i, n)
			if sel == i:
				r.position.y -= 14
			elif hover_card == i:
				r.position.y -= 6
			_draw_card(r, id, sel == i, not run.playable(id), i + 1)
		_text(Vector2(590, 168), "Touch %d of %d: play one card%s" % [run.touch + 1, RunT.TOUCHES, "" if sel < 0 else " (right-click to put it back)"], m.body, 13, Color(BONE, 0.7))
	_wrap(Vector2(590, 500), log_line, m.body, 16, Color("#f3e8f7"), 664)
	_text(Vector2(590, 620), "Deck %d · draw pile %d · discard %d" % [run.deck.size(), run.draw_pile.size(), run.discard.size()], m.body, 12, Color(BONE, 0.6))
	if not picker_on():
		var rr := _rects()
		for k in rr.keys():
			if k in ["skip", "go", "again", "gate"]:
				continue
			var label: String = {"cards": "Cards (G)" if sel < 0 else "Back to cards", "hints": "Hints: %s (H)" % ("on" if hints else "off"), "deck": "Deck", "help": "?", "back": "Gate"}.get(k, k)
			_btn(rr[k], label, hover_btn == k, k == "hints" and hints)

func _tonight() -> int:
	var n := 0
	for p in run.cells():
		n += run.fans_of(p)
	return n

func _btn(r: Rect2, label: String, hot: bool, lit := false) -> void:
	var u := r.size.y / 46.0 if r.size.y > 56.0 else 1.0
	draw_rect(r, Color(INK, 0.92))
	draw_rect(r, EMBER if hot else (MINT if lit else LILAC), false, 2.0 * u)
	_text(r.get_center() + Vector2(0, 7 * u), label, m.rocker, int(17 * u), BONE, true)

func _draw_card(r: Rect2, id: String, picked: bool, dead: bool, key: int) -> void:
	var cd: Dictionary = RunT.card(id)
	var passive: bool = cd.kind == "passive"
	var edge: Color = RARITY_COL.get(cd.rarity, BONE)
	if passive:
		edge = LILAC
	var a := 0.45 if dead else 1.0
	draw_rect(Rect2(r.position + Vector2(4, 6), r.size), Color(0, 0, 0, 0.35))
	draw_rect(r, Color(INK, 0.97))
	draw_rect(r.grow(-5), Color(INK2, a))
	draw_rect(r, Color(GOLD if picked else edge, a), false, 4.0 if picked else 2.5)
	if key > 0:
		_text(r.position + Vector2(12, 22), str(key), m.body, 12, Color(BONE, 0.55 * a))
	_text(Vector2(r.get_center().x, r.position.y + 30), cd.name, m.rocker, 18 if r.size.x > 180 else 15, Color(BONE, a), true)
	# the art
	var art := Rect2(r.position + Vector2(12, 42), Vector2(r.size.x - 24, 118))
	draw_rect(art, Color(0.08, 0.04, 0.1, a))
	var painted := card_art(id)
	if painted != null:
		# the painting's middle band, cropped to the art box
		var tw := float(painted.get_width())
		var th := tw * art.size.y / art.size.x
		draw_texture_rect_region(painted, art, Rect2(0, float(painted.get_height()) * 0.42 - th / 2.0, tw, th), Color(1, 1, 1, a))
	elif cd.has("species"):
		var keep = m.cv
		m.cv = self
		var flower: bool = D.SPECIES[cd.species].kind == "flower"
		var sprout := {"type": "plant", "species": cd.species, "form": "S", "graft": "", "scars": 0, "water": 2, "wilt": 0}
		# Nero 11:19: Sow cards show the base version (the seedling you sow), never the evolved one
		m._draw_plant(art.position + Vector2(art.size.x * 0.5, art.size.y - 4), sprout, 1.4, 0.0 if m.reduce_motion else sin(m.t_total * 2.0 + key) * 0.06)
		m.cv = keep
		var tp: String = D.SPECIES[cd.species].type
		_text(art.position + Vector2(6, 16), D.TYPES[tp].name.to_upper(), m.body, 11, D.TYPES[tp].tint)
	elif painted == null:
		_icon(art.get_center(), id, a)
	_wrap(Vector2(r.position.x + 12, art.end.y + 18), str(cd.get("short", "")), m.rocker, 14 if r.size.x > 180 else 12, Color(GOLD, a), r.size.x - 24)
	var foot: String = "PASSIVE · whole run" if passive else ("ACTIVE · " + str(TARGET_WORDS[cd.get("target", "none")]))
	if dead:
		foot = "nowhere to play it"
	_text(Vector2(r.get_center().x, r.end.y - 12), foot, m.body, 11, Color(edge if not dead else BLOOD, a), true)

## Small code-drawn icons for cards without a plant.
func _icon(c: Vector2, id: String, a: float) -> void:
	var w := Color(WATER, a)
	var b := Color(BONE, a)
	var e := Color(EMBER, a)
	var l := Color(LILAC, a)
	match id:
		"baptise":
			_drop(c + Vector2(0, 4), 26, w)
			_drop(c + Vector2(-34, 22), 12, w)
			_drop(c + Vector2(34, 22), 12, w)
		"downpour":
			for k in 3:
				draw_circle(c + Vector2(-24 + k * 24, -22), 20, Color("#cfc6dc", a))
			for k in 5:
				_drop(c + Vector2(-36 + k * 18, 24 + (k % 2) * 10), 8, w)
		"well":
			_draw_well(c)
		"shovel":
			draw_line(c + Vector2(-30, -40), c + Vector2(10, 10), Color("#8a5a44", a), 7)
			draw_colored_polygon(PackedVector2Array([c + Vector2(4, 4), c + Vector2(30, 14), c + Vector2(36, 44), c + Vector2(10, 36)]), Color("#c9c4e8", a))
			draw_line(c + Vector2(-38, -46), c + Vector2(-22, -34), b, 6)
		"fertilise":
			draw_line(c + Vector2(-34, 20), c + Vector2(34, -20), b, 12)
			for s in [Vector2(-34, 20), Vector2(34, -20)]:
				draw_circle(c + s + Vector2(-5, -5), 9, b)
				draw_circle(c + s + Vector2(5, 5), 9, b)
		"mosh":
			draw_circle(c, 28, b)
			draw_circle(c + Vector2(-10, -2), 7, Color(INK, a))
			draw_circle(c + Vector2(10, -2), 7, Color(INK, a))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-24, -16), c + Vector2(-44, -42), c + Vector2(-14, -26)]), b)
			draw_colored_polygon(PackedVector2Array([c + Vector2(24, -16), c + Vector2(44, -42), c + Vector2(14, -26)]), b)
			draw_line(c + Vector2(-16, 30), c + Vector2(16, 18), Color(BLOOD, a), 4)
		"encore":
			draw_colored_polygon(PackedVector2Array([c + Vector2(8, -48), c + Vector2(-20, 6), c + Vector2(2, 6), c + Vector2(-8, 48), c + Vector2(24, -8), c + Vector2(2, -8)]), e)
		"drip_line":
			draw_line(c + Vector2(-50, -10), c + Vector2(50, -10), l, 5)
			for k in 4:
				_drop(c + Vector2(-36 + k * 24, 18), 9, w)
		"thick_roots":
			for k in 5:
				draw_line(c + Vector2(0, -30), c + Vector2(-40 + k * 20, 40), Color("#8a5a44", a), 6 - absi(k - 2))
		"mosh_pit":
			for k in 3:
				draw_arc(c, 14 + k * 14, 0, TAU, 28, e, 3)
		"roadie":
			draw_rect(Rect2(c + Vector2(-40, -26), Vector2(80, 52)), Color("#3a2a44", a))
			draw_rect(Rect2(c + Vector2(-40, -26), Vector2(80, 52)), b, false, 3)
			draw_circle(c + Vector2(-26, 30), 8, b)
			draw_circle(c + Vector2(26, 30), 8, b)
		"fan_club":
			for k in 5:
				var hx := -44 + k * 22
				draw_circle(c + Vector2(hx, 10), 9, b)
				draw_line(c + Vector2(hx, 0), c + Vector2(hx + 4, -26), b, 3)
		"compost_heap":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-46, 30), c + Vector2(0, -26), c + Vector2(46, 30)]), Color("#6b4a36", a))
			draw_circle(c + Vector2(0, -4), 8, b)
		"rain_dance":
			draw_circle(c + Vector2(0, -16), 24, Color("#cfc6dc", a))
			_drop(c + Vector2(-14, 26), 9, w)
			_drop(c + Vector2(14, 26), 9, w)
		"grow_lamp":
			draw_circle(c, 22, Color(GOLD, a))
			for k in 8:
				var d := Vector2.from_angle(k * TAU / 8)
				draw_line(c + d * 28, c + d * 42, Color(GOLD, a), 3)
		"second_wind":
			draw_arc(c, 30, -PI * 0.2, PI * 1.5, 24, l, 5)
			draw_colored_polygon(PackedVector2Array([c + Vector2(30, -24), c + Vector2(40, 2), c + Vector2(16, -4)]), l)
		_:
			draw_circle(c, 24, l)

func _drop(c: Vector2, r: float, col: Color) -> void:
	draw_circle(c, r, col)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-r * 0.86, -r * 0.5), c + Vector2(0, -r * 2.0), c + Vector2(r * 0.86, -r * 0.5)]), col)

func _panel(r: Rect2) -> void:
	draw_rect(Rect2(0, 0, 1280, 720), Color(0.05, 0.02, 0.08, 0.78))
	draw_rect(r, Color(INK, 0.98))
	draw_rect(r, LILAC, false, 3.0)

func _draw_gig() -> void:
	_panel(Rect2(240, 110, 800, 520))
	var wk: int = run.week
	_text(Vector2(640, 170), "THE GARDEN BAND HOLDS THE STAGE", m.metal, 38, GOLD, true)
	_text(Vector2(640, 214), "Week %d gig at %s" % [wk + 1, RunT.GIGS[wk]], m.rocker, 22, BONE, true)
	_text(Vector2(640, 300), "%d Fans" % run.week_fans, m.metal, 64, EMBER, true)
	_text(Vector2(640, 340), "needed %d" % run.target(), m.body, 16, Color(BONE, 0.8), true)
	var nxt: int = RunT.WEEK_TARGET[mini(wk + 1, RunT.WEEKS - 1)]
	_wrap(Vector2(300, 400), "Your plants play for every night they stay alive and grown, so a rich garden that survives the whole week is what fills the room. Next: week %d at %s, %d Fans. You get to pick a passive first." % [wk + 2, RunT.GIGS[mini(wk + 1, RunT.WEEKS - 1)], nxt], m.body, 16, BONE, 680)
	_btn(BTNS.go, "On to week %d" % (wk + 2), hover_btn == "go")

func _draw_done() -> void:
	_panel(Rect2(200, 80, 880, 610))
	var r: Dictionary = run.result()
	var head := "HEADLINERS" if r.won else "THE CROWD WALKS OUT"
	_text(Vector2(640, 150), head, m.metal, 52, GOLD if r.won else Color("#cfe3ff"), true)
	var wk: int = mini(run.week, RunT.WEEKS - 1)
	var line := "Three gigs held. The Marrow Country will talk about this garden for a whole winter." if r.won \
		else "Week %d at %s: %d Fans of the %d needed." % [wk + 1, RunT.GIGS[wk], run.week_fans, run.target()]
	_text(Vector2(640, 196), line, m.rocker, 19, BONE, true)
	var stats := "Total Fans %d · gigs held %d of %d · grown plants %d · grand forms %d · deaths %d" % [r.fans, r.weeks, RunT.WEEKS, r.grown, r.grand, r.deaths]
	_text(Vector2(640, 250), stats, m.body, 16, Color("#f3e8f7"), true)
	var mulch: int = r.weeks + (2 if r.won else 0)
	_text(Vector2(640, 290), ("+%d Mulch for the Merch Stand." % mulch) if mulch > 0 else "No Mulch this time: hold a gig to earn some.", m.body, 15, MINT, true)
	_text(Vector2(640, 330), "Best run %d Fans · runs %d · headlined %d" % [int(m.save.get("cards_best", 0)), int(m.save.get("cards_runs", 0)), int(m.save.get("cards_wins", 0))], m.body, 14, Color(BONE, 0.75), true)
	# the garden's survivors along the bottom
	var keep = m.cv
	m.cv = self
	var shown := 0
	for p in run.cells():
		var c: Dictionary = run.at(p)
		if run.is_plant(c) and RunT.stage(c) >= 1 and shown < 8:
			m._draw_plant(Vector2(330 + shown * 88, 560), c, 0.95, 0.0 if m.reduce_motion else sin(m.t_total * 2.0 + shown) * 0.05)
			shown += 1
	m.cv = keep
	_btn(BTNS.again, "Another run", hover_btn == "again")
	_btn(BTNS.gate, "Back to the gate", hover_btn == "gate")

func _draw_help() -> void:
	_panel(Rect2(160, 60, 960, 600))
	_text(Vector2(640, 116), "HOW THE CARD RUN WORKS", m.metal, 36, Color("#f1d6ff"), true)
	var lines := [
		"Each touch you see 3 cards from your deck. Play one: most go on a garden square. A day is 3 touches.",
		"Sow cards carry their own seed. A seedling grows each night it had enough water, then grows up, then reaches its grand form.",
		"Plants drink each night. A dry plant wilts; two wilts in a row and it dies. Plants beside a Well are filled up every night.",
		"Every grown plant plays for the crowd each night: it earns its power in Fans (the gold number on it).",
		"Power grows with its stage, scars, perks and flower anthems. Same metal type side by side makes a band (a coloured stud): +1 power per bandmate, and Pit bands hit harder, Doom bands drink less, Grim bands grow faster, and Epic is a choir: the whole linked chain counts and shares water.",
		"After each night, add one new card to your deck, or skip. Your deck reshuffles when the draw pile runs out.",
		"A week is 5 days. On Friday the Garden Band plays a gig: earn the Fans it needs that week to hold the stage and pick a passive.",
		"Hold all 3 gigs to headline. Gold rings show the best squares for a card; turn them off with H if you want the garden to yourself.",
		"No timers, no rush: the night only comes when you play your third card.",
	]
	var y := 160.0
	for s in lines:
		draw_circle(Vector2(214, y + 8), 4, EMBER)
		_wrap(Vector2(228, y + 14), s, m.body, 16, BONE, 840)
		y += 52
	_text(Vector2(640, 640), "Click or press any key to close", m.body, 13, Color(LILAC, 0.9), true)

func _draw_deck() -> void:
	_panel(Rect2(160, 60, 960, 600))
	_text(Vector2(640, 116), "YOUR DECK (%d)" % run.deck.size(), m.metal, 36, Color("#f1d6ff"), true)
	var counts := {}
	for id in run.deck:
		counts[id] = int(counts.get(id, 0)) + 1
	var ids: Array = counts.keys()
	ids.sort_custom(func(a, b): return RunT.card(a).name < RunT.card(b).name)
	var y := 160.0
	var col := 0
	for id in ids:
		var x := 220.0 + col * 440.0
		_text(Vector2(x, y), "%d × %s" % [counts[id], RunT.card(id).name], m.rocker, 18, BONE)
		_wrap(Vector2(x, y + 20), RunT.card(id).text, m.body, 12, Color(BONE, 0.7), 400)
		col += 1
		if col == 2:
			col = 0
			y += 64
	if not run.passives.is_empty():
		_text(Vector2(640, 620), "Passives: " + ", ".join(run.passives.map(func(p): return RunT.card(p).name)), m.body, 14, LILAC, true)
	_text(Vector2(640, 646), "Click or press any key to close", m.body, 13, Color(LILAC, 0.9), true)

func _text(pos: Vector2, s: String, font: Font, fs: int, col: Color, center := false, outline := Color(0, 0, 0, 0), right := false) -> void:
	var x := pos.x
	var align := HORIZONTAL_ALIGNMENT_LEFT
	var w := -1.0
	if center:
		x = pos.x - 2000
		align = HORIZONTAL_ALIGNMENT_CENTER
		w = 4000
	elif right:
		x = pos.x - 400
		align = HORIZONTAL_ALIGNMENT_RIGHT
		w = 400
	if outline.a > 0.0:
		draw_string_outline(font, Vector2(x, pos.y), s, align, w, fs, 4, outline)
	draw_string(font, Vector2(x, pos.y), s, align, w, fs, col)

func _wrap(pos: Vector2, s: String, font: Font, fs: int, col: Color, width: float) -> void:
	draw_multiline_string(font, pos, s, HORIZONTAL_ALIGNMENT_LEFT, width, fs, -1, col)
