extends Control
## The Greenhorn Trials, Contrary Garden's story mode (story thread, Nero 10 Dec 12:37). A night-by-night climb up
## the lane to the Bone Altar: dialogue scenes with the Skulled Ones, duels against each band's gardener that teach
## the card battle, and lessons that walk you into your own plot and the Merch Stand. Every stage has 1 to 3 star
## goals; stars pay Mulch, seeds, new plants and one outfit per base plant. Studio rules: no stamina, no timers,
## nothing on chance; replays only ever add stars.
## Public API for main.gd (build thread, 59a4a14): setup(main), open(). Battle hooks: battle_screen.story and
## battle_screen.match_over. Story text: story/*.txt (format story/README.md); stages: story/campaign.json.

const VW := 720.0
const VH := 1280.0
const SS := preload("res://scripts/story/story_script.gd")
const Prog := preload("res://scripts/story/story_progress.gd")
const Skins := preload("res://scripts/story/story_skins.gd")
const QR := preload("res://scripts/quiet/quiet_rules.gd")
const D := preload("res://scripts/data.gd")
const BONE := Color("#efe3d3")
const LILAC := Color("#c9a6dc")
const GOLD := Color("#f2c14e")
const MINT := Color("#a8e6cf")
const INK := Color("#0c0710")

var m
var stage: Control              # the 720x1280 canvas, scaled to fit
var pstage: Control             # the scene player's canvas: VH tall, as wide as the window allows
var side: Control               # landscape map: the column beside the map that holds the stage card
var map_wide := false
## Scenes fill a landscape window (false = the phone column with blurred wings, as before 21 Dec)
static var WIDE_SCENES := true
## the stage card, results and buttons in the forged iron look (false = lilac outlines)
static var FORGED := true
var map
var player
var voices
var P
var scenes := {}
var fonts := {}
var card: Panel
var header: Control
var results: Panel
var pending := {}               # a duel or lesson waiting for its result: {id, kind, ...}
var gauntlet := {}              # {id, i, rounds_lost, overgod}
var hooked := false

func setup(main) -> void:
	m = main
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	fonts = {"metal": m.metal, "rocker": m.rocker, "body": m.body}
	scenes = SS.load_all()
	voices = load("res://scripts/story/story_voices.gd").new()
	add_child(voices)
	stage = Control.new()
	stage.size = Vector2(VW, VH)
	stage.clip_contents = true
	add_child(stage)
	map = load("res://scripts/story/story_map.gd").new()
	stage.add_child(map)
	player = load("res://scripts/story/story_player.gd").new()
	# UI/UX pass 21 Dec: scenes get their own stage, as wide as the window (phones: the same 720 column)
	pstage = Control.new()
	pstage.clip_contents = true
	pstage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pstage)
	pstage.add_child(player)
	player.setup(m, voices, fonts)
	player.visible = false
	player.finished.connect(_scene_done)
	_build_header()
	card = _panel(Rect2(40, 300, 640, 760))
	card.visible = false
	results = _panel(Rect2(40, 260, 640, 760))
	results.visible = false
	# UI/UX pass 21 Dec: on a landscape window the map stands left of centre and the stage card and
	# results sit beside it in their own column, instead of covering the map
	side = Control.new()
	side.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(side)
	resized.connect(_fit)
	_fit()

func _fit() -> void:
	var k := minf(size.x / VW, size.y / VH)
	if k <= 0.0:
		k = 1.0
	stage.scale = Vector2(k, k)
	stage.position = ((size - Vector2(VW, VH) * k) / 2).floor()
	map_wide = WIDE_SCENES and size.y > 0.0 and size.x / size.y > 1.3 and size.x / k >= VW + 700.0
	if side != null:
		var want: Control = side if map_wide else stage
		for pn in [card, results]:
			if pn.get_parent() != want:
				pn.reparent(want, false)
		if map_wide:
			# the map left of centre, the card column to its right, the pair centred on the window
			var pair := (VW + 40.0 + 680.0) * k
			stage.position.x = floorf((size.x - pair) / 2.0)
			side.scale = Vector2(k, k)
			side.position = Vector2(stage.position.x + (VW + 40.0) * k, stage.position.y)
			card.position = Vector2(0, 170)
			results.position = Vector2(0, 150)
		else:
			card.position = Vector2(40, 300)
			results.position = Vector2(40, 260)
		move_child(side, get_child_count() - 1)
		if pstage != null:
			move_child(pstage, get_child_count() - 1)
	if pstage != null:
		var kp := k
		var w := VW
		if WIDE_SCENES and size.y > 0.0 and size.x / size.y > 1.3:
			kp = size.y / VH
			w = size.x / kp
		pstage.scale = Vector2(kp, kp)
		pstage.size = Vector2(w, VH)
		pstage.position = Vector2.ZERO if w > VW + 1.0 else stage.position
		player.relayout(w)
	queue_redraw()

func _bg_draw() -> void:
	pass

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), INK)
	if stage != null and stage.position.x > 120.0:
		_draw_wings()

## PC wide layout (Nero 14 Dec): the phone stage stays in the middle; the sides show the same place,
## the scene's background (or the night sky over the map) stretched across the window and dimmed.
func _draw_wings() -> void:
	var tx := _wing_src()
	wing_tex = tx
	if tx != null:
		var ts := tx.get_size()
		var sc := maxf(size.x / ts.x, size.y / ts.y)
		var src := size / sc
		draw_texture_rect_region(tx, Rect2(Vector2.ZERO, size), Rect2((ts - src) / 2.0, src), Color(0.4, 0.36, 0.44))
	var x0 := stage.position.x
	var x1 := x0 + VW * stage.scale.x
	var edge := Color(0.02, 0.0, 0.04, 0.6)
	var clear := Color(0.02, 0.0, 0.04, 0.0)
	var w := 60.0 * stage.scale.x
	draw_polygon(PackedVector2Array([Vector2(x0, 0), Vector2(x0 - w, 0), Vector2(x0 - w, size.y), Vector2(x0, size.y)]), PackedColorArray([edge, clear, clear, edge]))
	draw_polygon(PackedVector2Array([Vector2(x1, 0), Vector2(x1 + w, 0), Vector2(x1 + w, size.y), Vector2(x1, size.y)]), PackedColorArray([edge, clear, clear, edge]))

func _build_header() -> void:
	header = Control.new()
	header.size = Vector2(VW, 100)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(header)
	var shade := ColorRect.new()
	shade.size = Vector2(VW, 110)
	shade.color = Color(0.08, 0.05, 0.1, 0.75)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(shade)
	var back := _button("<", Rect2(20, 22, 64, 64), 34)
	back.pressed.connect(close)
	header.add_child(back)
	var title := Label.new()
	title.name = "Title"
	title.position = Vector2(100, 22)
	title.add_theme_font_override("font", fonts.metal)
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color("#f1d6ff"))
	title.add_theme_color_override("font_outline_color", INK)
	title.add_theme_constant_override("outline_size", 10)
	header.add_child(title)
	var tot := Label.new()
	tot.name = "Stars"
	tot.position = Vector2(560, 34)
	tot.add_theme_font_override("font", fonts.rocker)
	tot.add_theme_font_size_override("font_size", 26)
	tot.add_theme_color_override("font_color", GOLD)
	header.add_child(tot)
	var sub := Label.new()
	sub.name = "Sub"
	sub.position = Vector2(102, 70)
	sub.add_theme_font_override("font", fonts.rocker)
	sub.add_theme_font_size_override("font_size", 18)
	sub.add_theme_color_override("font_color", LILAC)
	header.add_child(sub)

func _refresh_header() -> void:
	header.get_node("Title").text = P.campaign.get("title", "The Greenhorn Trials")
	header.get_node("Stars").text = "★ %d / %d" % [P.total_stars(), P.max_stars()]
	var nm: String = P.data.get("name", "")
	header.get_node("Sub").text = ("Named: " + nm) if nm != "" else "Little Thirteen, unnamed"

# ------------------------------------------------------------------ open / close

func open() -> void:
	visible = true
	if P == null:
		P = Prog.new(Prog.load_campaign(), m.save.get("story", {}))
		m.save["story"] = P.data
		map.setup(P, fonts)
		# puzzles show on the map only once the battle can load a fixed board (battle_rules.setup_puzzle)
		map.puzzles_live = (load("res://scripts/battle/battle_rules.gd").new() as Object).has_method("setup_puzzle") or bool(m.save.get("dev_puzzles", false))
		map.picked.connect(_show_card)
		Skins.register(m.gacha)
	map.reduce_motion = m.reduce_motion
	player.reduce_motion = m.reduce_motion
	_hook_battle()
	_apply_pending_seeds()
	_refresh_header()
	card.visible = false
	results.visible = false
	map.visible = true
	header.visible = true
	map.focus_current()
	if map_wide and P.current() != "" and pending.is_empty() and P.data.seen.has("prologue"):
		_show_card(P.current())   # the column beside the map is never empty
	# coming back from a duel or a lesson
	if not pending.is_empty():
		_resolve_pending()
	elif not P.data.seen.has("prologue"):
		_start_stage("prologue")

func close() -> void:
	visible = false
	player.visible = false
	voices.watch(null, "")
	_save()
	m._show_title()

func _save() -> void:
	m.save["story"] = P.data
	if m.has_method("_write_save"):
		m._write_save()

# ------------------------------------------------------------------ stage card

func _show_card(id: String) -> void:
	var s: Dictionary = P.by_id[id]
	for c in card.get_children():
		c.queue_free()
	card.visible = true
	var act := _act(s.act)
	var open: bool = P.is_open(id)
	_label(card, Vector2(36, 28), str(act.get("name", "")).to_upper() + "  ·  " + {"duel": "DRILL", "lesson": "LESSON", "scene": "STORY", "gauntlet": "THE INQUIRY", "puzzle": "PUZZLE (OPTIONAL)"}.get(s.kind, ""), fonts.rocker, 22, Color(act.get("color", "#c9a6dc")))
	_label(card, Vector2(36, 62), s.title, fonts.metal, 52, BONE)
	var y := 150.0
	if not open:
		_label(card, Vector2(36, y), "Clear the stage before this one to open it." if s.kind != "puzzle" else "Clear %s to open this puzzle." % str(P.by_id.get(str(s.get("follows", "")), {}).get("title", "the stage beside it")), fonts.body, 24, LILAC, 568)
	else:
		_label(card, Vector2(36, y), _teaser(s), fonts.body, 23, Color("#d9c8e6"), 568)
		y += 120.0
		var goals: Array = s.get("stars", [])
		var have: Array = P.stars_of(id)
		for i in goals.size():
			var on: bool = i < have.size() and have[i]
			_label(card, Vector2(36, y), ("★ " if on else "☆ ") + str(goals[i].text), fonts.rocker, 26, GOLD if on else BONE)
			var rw: Dictionary = s.get("rewards", {}).get(str(i + 1), {})
			if not rw.is_empty():
				_label(card, Vector2(70, y + 36), ("Paid: " if on else "Pays: ") + Prog.reward_text(rw, _names()), fonts.body, 19, MINT if not on else Color("#8a7a96"), 530)
			y += 84.0
		var clr: Dictionary = s.get("rewards", {}).get("clear", {})
		if not clr.is_empty():
			_label(card, Vector2(36, y + 4), ("First clear (paid): " if P.is_cleared(id) else "First clear: ") + Prog.reward_text(clr, _names()), fonts.body, 20, LILAC, 568)
	var play := _button("PLAY" if not P.is_cleared(id) else "PLAY AGAIN", Rect2(150, 640, 340, 84), 34)
	play.disabled = not open
	play.pressed.connect(_start_stage.bind(id))
	card.add_child(play)
	var x := _button("✕", Rect2(570, 20, 50, 50), 26)
	x.pressed.connect(func(): card.visible = false)
	card.add_child(x)
	if P.data.seen.has(s.get("scene", "")) and s.kind != "scene":
		var w := _button("Watch the scene", Rect2(36, 580, 260, 46), 20)
		w.pressed.connect(func():
			card.visible = false
			_play_scene(s.scene, {}))
		card.add_child(w)

func _teaser(s: Dictionary) -> String:
	match s.kind:
		"duel":
			var rv: String = s.get("rival", "")
			var who: String = {"grimgor": "Grimgor", "vex": "Sister Vex", "kettlebrand": "Kettlebrand", "mildew": "Mother Mildew"}.get(rv, rv)
			var band := ("You play the %s band." % _arch_name(s.arch)) if s.has("arch") else "Pick any band."
			return "A drill against %s. %s" % [who, band]
		"lesson":
			return "A lesson in your own %s. The goals count whenever you meet them, here or later." % ("plot" if s.get("open", "") == "garden" else "Merch Stand")
		"puzzle":
			var host: String = {"gran": "Gran", "grimgor": "Grimgor", "vex": "Sister Vex", "kettlebrand": "Kettlebrand", "mildew": "Mother Mildew", "vorga": "Mother Vorga"}.get(str(s.get("host", "")), "")
			return "A puzzle from %s. Fixed board, fixed hand, one goal.\nOptional. Retry as often as you like." % host
		"gauntlet":
			return "Four drills in a row: Grimgor, Sister Vex, Kettlebrand, Mother Mildew. Lose one and start again whenever you like."
	return "A story night."

func _arch_name(a: String) -> String:
	return {"doom": "Overgrowth", "pit": "Mosh", "epic": "Choir", "grim": "Blight"}.get(a, a)

func _act(id: String) -> Dictionary:
	for a in P.campaign.get("acts", []):
		if a.id == id:
			return a
	return {}

func _names() -> Dictionary:
	var n := Skins.names()
	for sp in D.SPECIES:
		n[sp] = D.SPECIES[sp].common
	return n

# ------------------------------------------------------------------ running a stage

func _start_stage(id: String) -> void:
	card.visible = false
	var s: Dictionary = P.by_id[id]
	if s.kind == "gauntlet":
		gauntlet = {"id": id, "i": 0, "rounds_lost": 0, "overgod": false}
	_play_scene(s.get("scene", ""), {"then": id})

func _play_scene(key: String, ctx: Dictionary) -> void:
	if not scenes.has(key):
		_scene_continue(ctx)
		return
	map.visible = false
	header.visible = false
	player.set_meta("ctx", ctx)
	player.play(scenes[key], P.data.flags, P.data.get("name", ""))
	P.data.seen[key] = true

func _scene_done(flags: Dictionary) -> void:
	P.data.flags = flags
	if flags.has("name"):
		P.data["name"] = str(flags.name)
	var ctx: Dictionary = player.get_meta("ctx", {})
	_scene_continue(ctx)

func _scene_continue(ctx: Dictionary) -> void:
	map.visible = true
	header.visible = true
	_refresh_header()
	if ctx.has("then"):
		_run_stage(str(ctx.then))
	elif ctx.has("after_of"):
		_save()
	elif ctx.has("next_duel"):
		_duel(P.by_id[gauntlet.id], str(ctx.next_duel))

func _run_stage(id: String) -> void:
	var s: Dictionary = P.by_id[id]
	match s.kind:
		"scene":
			_finish(id, {})
		"duel":
			_duel(s, str(s.rival))
		"gauntlet":
			_duel(s, str(s.gauntlet[gauntlet.i]))
		"lesson":
			_lesson(s)
		"puzzle":
			_duel(s, str(s.rival))

func _duel(s: Dictionary, rival: String) -> void:
	_ensure_battle()
	var st := {"rival": rival, "no_mulch": true, "id": str(s.id)}   # the match log names the stage
	for k in ["arch", "rival_deck", "hand", "puzzle"]:
		if s.has(k):
			st[k] = s[k]
	pending = {"id": s.id, "kind": s.kind, "info": {}}
	m.battle_root.story = st
	visible = false
	m.show_cards()

func _ensure_battle() -> void:
	if m.battle_root == null:
		m.battle_root = load("res://scripts/battle/battle_screen.gd").new()
		m.add_child(m.battle_root)
		m.battle_root.setup(m)
	_hook_battle()

func _hook_battle() -> void:
	if hooked or m.battle_root == null:
		return
	m.battle_root.match_over.connect(_on_match_over)
	hooked = true

func _on_match_over(info: Dictionary) -> void:
	if pending.is_empty():
		return
	pending.info = info

func _lesson(s: Dictionary) -> void:
	pending = {"id": s.id, "kind": "lesson", "open": s.get("open", "")}
	P.data.flags["lesson_" + s.id] = true
	if s.get("open", "") == "merch":
		P.data.flags["merch_opened"] = true
		_pay([{"mulch": 0}])
		m._show_merch()
		set_process(true)
	else:
		P.data.flags["garden_opened"] = true
		m.save["story_return"] = true   # main._show_title() comes back to the story map (build thread hook)
		_save()
		visible = false
		m.show_quiet()

var wing_tex: Texture2D
var _sky: Texture2D
func _wing_src() -> Texture2D:
	if player != null and player.visible and player.bg_tex != null:
		return player.bg_tex
	if _sky == null and ResourceLoader.exists("res://assets/story/bg/night_sky.jpg"):
		_sky = load("res://assets/story/bg/night_sky.jpg")
	return _sky
func _process(_dt: float) -> void:
	# the side wings follow the scene's background
	if visible and stage != null and stage.position.x > 120.0:
		if _wing_src() != wing_tex:
			queue_redraw()
	# the Merch Stand is an overlay: when it closes, count the lesson
	if visible and pending.get("kind", "") == "lesson" and pending.get("open", "") == "merch" and m.merch_root == null:
		_resolve_pending()

## Facts about the plot and the stand, for lesson stars (read from the save, so they count whenever they happen).
func lesson_facts() -> Dictionary:
	var f := {"winner": 0, "garden_opened": P.data.flags.has("garden_opened"), "merch_opened": P.data.flags.has("merch_opened")}
	var q: Dictionary = m.save.get("quiet", {})
	var plants := 0
	var grown := 0
	var final := 0
	var giant := 0
	for c in q.get("cells", []):
		var p: Dictionary = c.get("p", {})
		if p.is_empty() or p.get("type", "") != "plant":
			continue
		plants += 1
		var stg := QR.stage(p)
		if stg >= 1:
			grown += 1
		if stg >= 2:
			final += 1
		if int(p.get("tier", 0)) >= 3:
			giant += 1
	f["garden_plants"] = plants
	f["garden_grown"] = grown
	f["garden_final"] = final
	f["garden_giant"] = giant
	f["pulls"] = int(m.gacha.pulls_total) if m.gacha != null else 0
	return f

func _resolve_pending() -> void:
	var pd := pending
	pending = {}
	var s: Dictionary = P.by_id.get(pd.id, {})
	if s.is_empty():
		return
	match pd.kind:
		"lesson":
			_finish(pd.id, lesson_facts())
		"duel", "puzzle":
			if pd.info.is_empty():
				return   # left the duel before it ended: nothing counts, nothing lost
			_finish(pd.id, Prog.duel_facts(pd.info))
		"gauntlet":
			if pd.info.is_empty():
				gauntlet = {}
				return
			var f := Prog.duel_facts(pd.info)
			gauntlet.rounds_lost += int(f.rounds_lost)
			gauntlet.overgod = gauntlet.overgod or int(f.get("overgod", -1)) == 0
			if int(f.winner) != 0:
				_show_results(pd.id, {"new_stars": [], "cleared_now": false, "pay": []}, false, "The Inquiry won this one. Come back whenever you like.")
				gauntlet = {}
				return
			gauntlet.i += 1
			if gauntlet.i < (s.gauntlet as Array).size():
				_play_scene(s.get("between", ""), {"next_duel": s.gauntlet[gauntlet.i]})
				return
			_finish(pd.id, {"winner": 0, "gauntlet_rounds_lost": gauntlet.rounds_lost, "gauntlet_overgod": gauntlet.overgod})
			gauntlet = {}

func _finish(id: String, facts: Dictionary) -> void:
	var first_clear: bool = not P.is_cleared(id)
	var r: Dictionary = P.record(id, facts)
	_pay(r.pay)
	_save()
	_refresh_header()
	var s: Dictionary = P.by_id[id]
	if s.kind == "scene":
		if r.cleared_now and not r.pay.is_empty():
			_show_results(id, r, true, "")
		return
	var won: bool = P.is_cleared(id) and (int(facts.get("winner", 0)) == 0)
	if s.kind == "puzzle":
		won = Prog.check(str((s.get("stars", [{}]) as Array)[0].get("check", "win")), facts)
	var note := ""
	if s.kind == "lesson" and not P.stars_of(id)[0]:
		note = "Not yet. The goals count whenever you meet them: come back to the map after."
	elif not won and s.kind == "puzzle":
		var fails: int = int(P.data.flags.get("pz_fail_" + id, 0)) + 1
		P.data.flags["pz_fail_" + id] = fails
		note = ("Not this time. " + str(s.get("hint", ""))) if fails >= 3 else "Not this time. Same board, same fight: change one thing and try again."
	elif not won:
		note = "Lost this drill. Losing is honourable. Nothing is lost: try again whenever you like."
	results.set_meta("after", s.get("after", "") if won and (first_clear or not P.data.seen.has(s.get("after", ""))) else "")
	_show_results(id, r, won, note)

func _pay(pays: Array) -> void:
	for rw in pays:
		if rw.has("mulch") and int(rw.mulch) > 0 and m.gacha != null:
			m.gacha.add_resource("mulch", int(rw.mulch))
		if rw.has("seeds"):
			for sp in rw.seeds:
				_give_seeds(str(sp), int(rw.seeds[sp]))
		if rw.has("plant"):
			var un: Array = m.save.get("unlocked", [])
			if not rw.plant in un:
				un.append(rw.plant)
				m.save["unlocked"] = un
			_give_seeds(str(rw.plant), 3)
		if rw.has("skin") and m.gacha != null:
			Skins.register(m.gacha)
			if not m.gacha.owns(rw.skin):
				m.gacha.grant_earned(rw.skin)

func _give_seeds(sp: String, n: int) -> void:
	var q: Dictionary = m.save.get("quiet", {})
	if q.is_empty():
		P.data.pending_seeds[sp] = int(P.data.pending_seeds.get(sp, 0)) + n
		return
	var sd: Dictionary = q.get("seeds", {})
	sd[sp] = int(sd.get(sp, 0)) + n
	q["seeds"] = sd

func _apply_pending_seeds() -> void:
	if P.data.pending_seeds.is_empty() or m.save.get("quiet", {}).is_empty():
		return
	var ps: Dictionary = P.data.pending_seeds
	P.data.pending_seeds = {}
	for sp in ps:
		_give_seeds(sp, int(ps[sp]))

# ------------------------------------------------------------------ results

func _show_results(id: String, r: Dictionary, won: bool, note: String) -> void:
	for c in results.get_children():
		c.queue_free()
	results.visible = true
	var s: Dictionary = P.by_id[id]
	_label(results, Vector2(36, 30), s.title, fonts.metal, 50, BONE)
	_label(results, Vector2(36, 100), ("CLEARED!" if won else "NOT YET") if s.kind != "scene" else "STORY", fonts.metal, 40, MINT if won else Color("#ff9a9a"))
	var goals: Array = s.get("stars", [])
	var have: Array = P.stars_of(id)
	var y := 180.0
	for i in goals.size():
		var on: bool = i < have.size() and have[i]
		var fresh: bool = i in r.new_stars
		_label(results, Vector2(36, y), ("★ " if on else "☆ ") + str(goals[i].text) + ("   NEW!" if fresh else ""), fonts.rocker, 28, GOLD if on else Color("#8a7a96"))
		y += 56.0
	y += 20.0
	if not r.pay.is_empty():
		_label(results, Vector2(36, y), "Earned", fonts.rocker, 26, LILAC)
		y += 40.0
		for rw in r.pay:
			_label(results, Vector2(56, y), Prog.reward_text(rw, _names()), fonts.body, 22, MINT, 540)
			y += 40.0
	if note != "":
		_label(results, Vector2(36, maxf(y + 10.0, 520.0)), note, fonts.body, 21, Color("#d9c8e6"), 568)
	var ok := _button("CONTINUE", Rect2(150, 640, 340, 84), 34)
	ok.pressed.connect(_results_done)
	results.add_child(ok)
	if not r.new_stars.is_empty() or r.cleared_now:
		player._sfx("legend_moment", -6.0)

func _results_done() -> void:
	results.visible = false
	var after: String = results.get_meta("after", "")
	results.set_meta("after", "")
	if after != "" and scenes.has(after):
		_play_scene(after, {"after_of": true})
	else:
		map.focus_current()

# ------------------------------------------------------------------ ui bits

func _panel(r: Rect2) -> Panel:
	var p := Panel.new()
	p.position = r.position
	p.size = r.size
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.05, 0.1, 0.97)
	sb.border_color = LILAC
	sb.set_border_width_all(3)
	sb.set_corner_radius_all(20)
	sb.shadow_color = Color(0, 0, 0, 0.7)
	sb.shadow_size = 24
	if FORGED:
		# UI/UX pass 21 Dec: the iron of the dialogue box (pewter rim, plum face) instead of a lilac outline
		sb.bg_color = Color("#1c1124", 0.97)
		sb.border_color = Color("#9b8fa8")
		sb.set_border_width_all(4)
		sb.set_corner_radius_all(12)
	p.add_theme_stylebox_override("panel", sb)
	stage.add_child(p)
	return p

func _label(parent: Control, p: Vector2, s: String, f: Font, fs: int, col: Color, wrap := 0) -> Label:
	var l := Label.new()
	l.text = s
	l.position = p
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", fs)
	l.add_theme_color_override("font_color", col)
	if wrap > 0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size = Vector2(wrap, 0)
	parent.add_child(l)
	return l

func _button(s: String, r: Rect2, fs: int) -> Button:
	var b := Button.new()
	b.text = s
	b.position = r.position
	b.size = r.size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", fonts.metal)
	b.add_theme_font_size_override("font_size", fs)
	b.add_theme_color_override("font_color", BONE)
	b.add_theme_color_override("font_disabled_color", Color("#5a4a62"))
	var looks := [["normal", Color("#2a1834"), LILAC], ["hover", Color("#3c2448"), GOLD], ["pressed", Color("#4a2c58"), GOLD], ["disabled", Color("#1a1020"), Color("#3a2c44")]]
	if FORGED:
		var hot := s.begins_with("PLAY")
		var face := Color("#8f1d24") if hot else Color("#3a2b44")
		looks = [["normal", face, Color("#9b8fa8")], ["hover", face.lightened(0.12), Color("#d2c3cb")], ["pressed", face.darkened(0.2), Color("#f1cd72")], ["disabled", Color("#1a1020"), Color("#3a2c44")]]
		b.add_theme_color_override("font_color", Color("#f1cd72") if hot else BONE)
		b.add_theme_color_override("font_outline_color", Color("#2a1608"))
		b.add_theme_constant_override("outline_size", 8)
	for st in looks:
		var sb := StyleBoxFlat.new()
		sb.bg_color = st[1]
		sb.border_color = st[2]
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(16)
		b.add_theme_stylebox_override(st[0], sb)
	return b
