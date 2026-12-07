extends Control
## "The First Week": Contrary Garden's onboarding (UI overhaul thread, 7 Dec 2026; Nero felt lost at the start).
## Sister Vex teaches over the north fence, in secret (gardening is taboo in Marrow Country).
## Six short steps that open on real moments of the first days; each closes when you do the thing.
## It only watches the game's state (no hooks in the rules), so it can never change a number.
## Skippable at any time, replayable from Help. Mockup: ui-overhaul/mockups/ui-v1-2-first-week.png

const SkinT := preload("res://scripts/ui/skin.gd")

const NOTES := [
	["water", "Water a plant"], ["night", "Bring the Night"], ["sow", "Sow a seed"],
	["listen", "Listen to a plant"], ["abstain", "Abstain once"], ["evolve", "See something evolve"],
]

## open: when the step appears ("start", "after:<note>", "day:<n>"); goal: a note key or "ok" (a button).
## mark: what pulses on screen ("plant", "plate:<gesture>", "night", "abstain", "shed:<id>").
const STEPS := [
	{"open": "start", "goal": "water", "mark": ["plant", "plate:baptise"],
		"title": "Water it. Then walk away.",
		"text": "Pick [b]Baptise[/b] (the drop, or key 1) and click one of your plants. Hover first: the marked squares show everything your splash will disturb. A disturbed plant forgets how to be still, and plants only grow up when nobody bothers them. Don't tell the Inquiry I said so."},
	{"open": "after:water", "goal": "night", "mark": ["night"],
		"title": "That's enough. Really.",
		"text": "You owe the garden [b]one[/b] gesture a day. You may add two more (Encores), but every touch costs stillness. When you're done, press [b]Bring the Night[/b]. After your third gesture you get a Dusk preview of what the night will do."},
	{"open": "day:2", "goal": "sow", "mark": ["plate:sow"],
		"title": "They fought. Good.",
		"text": "Plants that touch [b]fight[/b] every night; the red bolts on the plot point at tonight's loser. A loser that lives earns a [b]scar[/b], and only scarred adults reach their final form. The [b]3/7[/b] on a square means 3 still nights so far, 7 needed to grow up. Now [b]Sow[/b] a seed on an empty square, away from your plants: sowing shakes the whole 3 by 3."},
	{"open": "after:sow", "goal": "listen", "mark": ["shed:listen"], "ok": "Got it",
		"title": "Talk is free.",
		"text": "Everything up in the [b]Shed[/b] (top right) is free and never touches a plant: [b]Listen[/b], the Herbarium, the Armoury (seeds for notes), and [b]Games[/b] (quick minigames with your plants that pay Mulch). Try Listen and click a plant. They have opinions about you."},
	{"open": "day:3", "goal": "abstain", "mark": ["abstain"], "ok": "Not today",
		"title": "The most metal move.",
		"text": "[b]Abstain[/b] skips the whole day: no gesture at all. You get three a season, and only before your first gesture of the day. Everything stays still, which is exactly the point."},
	{"open": "day:4", "goal": "ok", "mark": [], "ok": "Thanks, Vex",
		"title": "The Frost is coming.",
		"text": "On night 40 the [b]Long Frost[/b] kills every seedling. Keep your [b]commission[/b] (in the letter below) alive through it. Then the Gods of Death stage a [b]Shout-Off[/b]: your three loudest surviving plants against a Neighbour's. Grand, scarred, rare plants are loudest. Press [b]I[/b] on any plant to see its full painted model. Help (top right) has the field manual. I was never here."},
]

var m
var active := false
var step := -1
var showing := false
var notes := {}
var last := {}
var panel: PanelContainer
var title_l: Label
var body_l: RichTextLabel
var notes_l: RichTextLabel
var ok_b: Button

func setup(main) -> void:
	m = main
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel = SkinT.make_panel("paper", 22)
	panel.position = Vector2(598, 64)
	panel.size = Vector2(664, 318)
	panel.custom_minimum_size = panel.size
	panel.visible = false
	add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	panel.add_child(v)
	var who: Label = m._label(v, "THE FIRST WEEK · Sister Vex, over the north fence", m.rocker, 14, Color("#5a4466"))
	who.name = "who"
	title_l = m._label(v, "", m.metal, 32, Color("#1d1024"))
	body_l = m._rich(v, 16)
	body_l.custom_minimum_size = Vector2(612, 0)
	notes_l = m._rich(v, 13)
	notes_l.custom_minimum_size = Vector2(612, 0)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	ok_b = m._button(row, "Got it", 16)
	ok_b.pressed.connect(func(): _done("ok"))
	var skip: Button = m._button(row, "Skip the week", 16)
	skip.pressed.connect(finish)

func begin() -> void:
	active = true
	step = -1
	notes.clear()
	last = _state()
	_open_next("start")

func finish() -> void:
	active = false
	showing = false
	panel.visible = false
	m.card.visible = true
	m.save["week_done"] = true
	m._write_save()
	m._refresh()

## The step that is waiting for `goal`, if any (main uses it to light Bring the Night).
func wants(goal: String) -> bool:
	return active and showing and step >= 0 and STEPS[step].goal == goal

func _state() -> Dictionary:
	var g = m.g
	if g == null:
		return {}
	var grown := 0
	for c in g.cells:
		if c.get("type", "") == "plant" and c.get("form", "S") != "S":
			grown += 1
	return {"day": g.day, "gest": g.gestures_today, "abst": g.abstained, "listen": m.listen_k, "plants": g.plant_count(), "grown": grown, "gesture": m.gesture}

## One-time tips after (or without) the First Week: Sister Vex, as a toast, once per save.
const TIPS := {
	"fight": "Sister Vex: Red bolts on the plot are tonight's fights. The arrow points at the loser. A loser that lives earns a scar.",
	"scar": "Sister Vex: A scar! Only scarred adults reach their final form. Press I on it to see what it could become.",
	"dusk": "Sister Vex: Dusk. Your gestures are spent; the panel shows what the night will do. Look around, then Bring the Night.",
	"frost": "Sister Vex: Five nights to the Long Frost. Every seedling dies on night 40. Keep your commission safe.",
	"grown": "Sister Vex: It grew up because you left it alone. Remember that feeling.",
	"fury": "Sister Vex: See the red thorn crown? You disturbed that square, so the plant is in Fury: it hits harder tonight, and a Fury win earns a scar.",
	"seed": "Sister Vex: Every evolution shakes out a seed of its kind. Short of seeds? Sell grown plants at the Armoury for notes and buy crates.",
	"games": "Sister Vex: Bored between gestures? Games (top right) lets one of your plants play a quick minigame. It pays Mulch and never touches the garden. Mulch buys pennants and skins at the Merch Stand; W opens the Wardrobe to dress your plants. Looks only.",
	"thirst": "Sister Vex: The blue dots on a square are its water. WILTS TONIGHT or DIES TONIGHT means it runs dry. Baptise saves it, at a price, or press D and dig a furrow beside it: the Cistern waters it for free, without a touch.",
}

func _tips() -> void:
	var g = m.g
	if not m.save.get("tips", true) or m.ghost or m.screen != "play" or not m.anim_queue.is_empty():
		return
	var seen: Dictionary = m.save.get("tips_seen", {})
	var want := ""
	if not seen.has("dusk") and m._is_dusk():
		want = "dusk"
	elif not seen.has("fight") and not m.night_prev.get("fights", []).is_empty():
		want = "fight"
	elif not seen.has("frost") and g.day >= 35:
		want = "frost"
	elif not seen.has("thirst") and not m.night_prev.get("thirsty", []).is_empty():
		want = "thirst"
	elif not seen.has("seed") and g.events.size() > 0 and g.day >= 2:
		want = "seed"
	elif not seen.has("games") and g.day >= 6 and seen.size() >= 3:
		want = "games"
	else:
		for c in g.cells:
			if c.get("type", "") != "plant":
				continue
			if not seen.has("fury") and c.get("fury", 0) > 0 and not g.is_flower(c):
				want = "fury"
				break
			if not seen.has("scar") and c.get("scars", 0) > 0:
				want = "scar"
				break
			if not seen.has("grown") and c.get("form", "S") != "S" and not g.is_flower(c):
				want = "grown"
	if want == "":
		return
	seen[want] = true
	m.save["tips_seen"] = seen
	m._write_save()
	m._toast(TIPS[want])

var _tip_t := 0.0

func _process(dt: float) -> void:
	if m.g == null:
		return
	if not active:
		_tip_t += dt
		if _tip_t > 1.0:
			_tip_t = 0.0
			_tips()
		return
	var s: Dictionary = _state()
	if s.is_empty():
		return
	if not last.is_empty() and s.day == last.day:
		if s.gest > last.gest:
			if last.gesture == "baptise":
				_note("water")
			if s.plants > last.plants and last.gesture == "sow":
				_note("sow")
	if not last.is_empty():
		if s.day > last.day:
			_note("night")
			_open_next("day:%d" % s.day)
		if s.abst > last.abst:
			_note("abstain")
		if s.listen > last.listen:
			_note("listen")
		if s.grown > last.grown:
			_note("evolve")
	last = s
	var vis: bool = showing and m.screen == "play" and m.anim_queue.is_empty() and not m.ghost
	if panel.visible != vis:
		panel.visible = vis
		m.card.visible = not vis
		if m.hud_fx != null:
			m.hud_fx.queue_redraw()  # show or clear the marks
	elif vis and m.hud_fx != null and not m.reduce_motion:
		m.hud_fx.queue_redraw()  # the marks are drawn on main's HUD layer, not here: keep them pulsing

func _note(k: String) -> void:
	if notes.get(k, false):
		return
	notes[k] = true
	_fill()
	if showing and step >= 0 and STEPS[step].goal == k:
		_done(k)
	else:
		_open_next("after:" + k)

func _done(_k: String) -> void:
	showing = false
	panel.visible = false
	m.card.visible = true
	if step >= 0 and STEPS[step].goal == "ok" or step == STEPS.size() - 1:
		finish()
		return
	_open_next("after:" + STEPS[step].goal)

func _open_next(trigger: String) -> void:
	if showing:
		return
	var n := step + 1
	if n >= STEPS.size():
		return
	var op: String = STEPS[n].open
	var ok := op == trigger
	if op.begins_with("day:") and trigger.begins_with("day:"):
		ok = int(trigger.substr(4)) >= int(op.substr(4))
	if not ok:
		return
	step = n
	if STEPS[n].goal != "ok" and notes.get(STEPS[n].goal, false):
		_open_next("after:" + STEPS[n].goal)   # already done: skip ahead
		return
	showing = true
	title_l.text = STEPS[n].title
	body_l.text = "\"" + STEPS[n].text + "\""
	ok_b.text = STEPS[n].get("ok", "")
	ok_b.visible = STEPS[n].has("ok")
	(panel.get_child(0).get_node("who") as Label).text = "THE FIRST WEEK · %d of %d · Sister Vex, over the north fence" % [n + 1, STEPS.size()]
	_fill()

func _fill() -> void:
	var t := "[color=#5a4466]Field notes:[/color]  "
	for nt in NOTES:
		t += ("[color=#3f8a5a]✔ %s[/color]   " if notes.get(nt[0], false) else "[color=#5a4466]○ %s[/color]   ") % nt[1]
	notes_l.text = t

## Pulsing ember outlines on what the open step is about (drawn by main's HUD layer).
func draw_marks(c: Control) -> void:
	if not (active and showing) or step < 0 or m.screen != "play" or not m.anim_queue.is_empty():
		return
	var a := 0.55 + 0.45 * sin(m.t_total * 4.0) if not m.reduce_motion else 1.0
	var col := Color("#ff9a3c", a)
	for mk in STEPS[step].mark:
		var r := Rect2()
		if mk == "plant":
			var p := _first_plant()
			if p.x < 0:
				continue
			r = Rect2(m.PLOT + Vector2(p) * m.CELL, Vector2(m.CELL, m.CELL))
		elif mk.begins_with("plate:"):
			var b: Button = m.btns.get(mk.substr(6))
			r = Rect2(b.position, b.size)
		elif mk == "night":
			r = Rect2(m.end_btn.position, m.end_btn.size)
		elif mk == "abstain":
			r = Rect2(m.abstain_btn.position, m.abstain_btn.size)
		elif mk.begins_with("shed:"):
			var sb: Button = m.shed_btns.get(mk.substr(5))
			r = Rect2(sb.global_position, sb.size)
		c.draw_rect(r.grow(6), col, false, 5.0)

func _first_plant() -> Vector2i:
	var g = m.g
	for y in 6:
		for x in 6:
			var c: Dictionary = g.at(Vector2i(x, y))
			if c.get("type", "") == "plant" and not g.is_flower(c):
				return Vector2i(x, y)
	return Vector2i(-1, -1)
