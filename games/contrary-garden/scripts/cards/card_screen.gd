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

func _btns_now() -> Array:
	if help_open or deck_open:
		return []
	if night_t > 0.0:
		return []
	match run.phase:
		"touch":
			return ["pass", "hints", "deck", "help", "back"]
		"offer":
			return ["skip"]
		"gig":
			return ["go"]
		"done":
			return ["again", "gate"]
	return []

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
		for k in _btns_now():
			if BTNS[k].has_point(e.position):
				hb = k
		if hp != hover or hc != hover_card or hb != hover_btn:
			hover = hp
			hover_card = hc
			hover_btn = hb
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
	for k in _btns_now():
		if BTNS[k].has_point(pos):
			_button(k)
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
	match run.phase:
		"touch":
			if k >= KEY_1 and k <= KEY_4:
				_select(k - KEY_1)
			elif k == KEY_ESCAPE:
				if sel >= 0:
					_deselect()
				else:
					close()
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
		log_line = "%s: now pick a square %s.%s" % [cd.name, TARGET_WORDS[cd.target], " Gold rings are the best spots." if hints and not best.is_empty() else ""]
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
	queue_redraw()

func _night_show() -> void:
	var ln: Dictionary = run.last_night
	night_t = 0.6 if m.reduce_motion else 1.8
	for p in ln.fans.keys():
		_float(_cell_rect(p).get_center() + Vector2(0, -26), "+%d" % ln.fans[p], GOLD)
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
		_text(f.pos + Vector2(0, -f.t * 30.0), f.text, m.metal, 26, Color(f.col, a), true, Color(INK, a))
	if night_t > 0.0:
		draw_rect(Rect2(PLOT, Vector2(CELL, CELL) * RunT.SIZE), Color(0.05, 0.02, 0.12, 0.35 * minf(1.0, night_t)))
	if night_t <= 0.0:
		match run.phase:
			"offer":
				_draw_offer()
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
	m.cv = keep
	# the line under the garden: what the hovered square is, or what the card would do there
	_wrap(Vector2(30, 652), _hover_text(), m.body, 14, BONE, 520)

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
		return "Play %s here." % cd.name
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
	if run.phase == "touch":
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
	for k in _btns_now():
		if k in ["skip", "go", "again", "gate"]:
			continue
		var label: String = {"pass": "Pass (P)", "hints": "Hints: %s (H)" % ("on" if hints else "off"), "deck": "Deck", "help": "?", "back": "Gate"}[k]
		_btn(BTNS[k], label, hover_btn == k, k == "hints" and hints)

func _tonight() -> int:
	var n := 0
	for p in run.cells():
		n += run.fans_of(p)
	return n

func _btn(r: Rect2, label: String, hot: bool, lit := false) -> void:
	draw_rect(r, Color(INK, 0.92))
	draw_rect(r, EMBER if hot else (MINT if lit else LILAC), false, 2.0)
	_text(r.get_center() + Vector2(0, 7), label, m.rocker, 17, BONE, true)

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
	if cd.has("species"):
		var keep = m.cv
		m.cv = self
		var flower: bool = D.SPECIES[cd.species].kind == "flower"
		var sprout := {"type": "plant", "species": cd.species, "form": "S", "graft": "", "scars": 0, "water": 2, "wilt": 0}
		var grown := {"type": "plant", "species": cd.species, "form": "BL" if flower else "B", "graft": "", "scars": 0, "water": 2, "wilt": 0}
		m._draw_plant(art.position + Vector2(art.size.x * 0.34, art.size.y - 4), sprout, 1.4, 0.0 if m.reduce_motion else sin(m.t_total * 2.0 + key) * 0.06)
		m._draw_plant(art.position + Vector2(art.size.x * 0.8, art.size.y - 4), grown, 0.8, 0.0)
		m.cv = keep
		var tp: String = D.SPECIES[cd.species].type
		var role: String = RunT.SP[cd.species].get("role", "")
		_text(art.position + Vector2(6, 16), D.TYPES[tp].name.to_upper(), m.body, 11, D.TYPES[tp].tint)
		if role != "":
			_text(art.position + Vector2(6, 31), role, m.body, 11, Color(BONE, 0.8 * a))
		_text(art.position + Vector2(art.size.x - 6, 16), "grows into", m.body, 10, Color(BONE, 0.6), false, Color(0, 0, 0, 0), true)
	else:
		_icon(art.get_center(), id, a)
	_wrap(Vector2(r.position.x + 12, art.end.y + 18), cd.text, m.body, 12 if r.size.x > 180 else 11, Color(BONE, 0.92 * a), r.size.x - 24)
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

func _draw_offer() -> void:
	var gig_reward: bool = not run.offer.is_empty() and RunT.card(run.offer[0]).kind == "passive"
	_panel(Rect2(140, 90, 1000, 520))
	var head := "PICK A PASSIVE FOR THE ROAD" if gig_reward else "NIGHT %d IS OVER" % (run.week * RunT.DAYS_PER_WEEK + run.day)
	_text(Vector2(640, 140), head, m.metal, 38, Color("#f1d6ff"), true)
	_text(Vector2(640, 172), "Take one card into your deck, or skip to keep it lean." if not gig_reward else "A passive works for the rest of the run. Take one, or skip.", m.body, 15, Color(BONE, 0.85), true)
	for i in run.offer.size():
		var r := _offer_rect(i, run.offer.size())
		if hover_card == i:
			r.position.y -= 6
		_draw_card(r, run.offer[i], hover_card == i, false, i + 1)
	_btn(BTNS.skip, "Skip (S)", hover_btn == "skip")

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
