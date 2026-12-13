extends "res://scripts/features/breakfast.gd"
## Crew days (Nero 9 Dec 00:13, "implement all", idea 1): every fourth day the whole crew goes out together after
## breakfast. You pick who to team up with, and the other three notice: it colours how they greet you on your next
## evening with them (scripts/features/jealousy.gd), warmly, never as a penalty. Optional: "Not today" is always there.
## Only Aria, Delia, Clem and Mara are picked from for now (Nero's directive); the friends keep the day lively.
## It happens in daylight and never uses up an evening. Nothing runs on the real clock.
##
## API (wiring in main.gd, morning flow after breakfast):
##   CrewDays.crew_due(save) -> bool        true on days 4, 8, 12... once each
##   CrewDays.make_day(save, opts) -> Control   full-rect screen; signals finished(), chose(id)
##   CrewDays.day_plan(save) -> Dictionary  pure: which outing, its lines (tests use it)
##   CrewDays.day_apply(save, plan, chosen) writes crew_* keys ("" = stayed with the crew, "skip" = not today)
## Save keys: crew_day (day key), crew_count, crew_last {id, outing, day}, crew_noticed {id: {with, outing}}.

const EVERY := 4             # a crew day on days 4, 8, 12...
const TEAM_BONUS := 3        # closeness for who you team up with (nothing is ever taken from the others)
const FOUR := ["aria", "delia", "clem", "mara", "charlotte"]   # the girls you can date (Charlotte joined 10 Dec)

const OUTINGS := [
	{"id": "volleyball", "title": "Beach volleyball", "bg": "res://assets/bg/beach.jpg", "verb": "Team up with %s",
	 "where": "on the sand by the lifeguard hut",
	 "open": "Nero has found a volleyball net. Nobody knows where. Laura has drawn a court in the sand with a ruler she also found.",
	 "again": "Rematch. Laura has redrawn the court, straighter. Nero says the net was always this low.",
	 "lines": [
		["nero", "Teams of two! Winners get the shade. Losers carry the cooler back up the hill."],
		["mara", "I've been training for this my whole life! Well. For a different sport. Same arms!"],
		["clem", "I'll keep score. I always keep score. Somebody give me chalk and a reason."],
		["aria", "I've read the rules. All of them. There's a lot about the net."],
		["delia", "I'll play, if someone tells me where to stand. And forgives me in advance."],
		["charlotte", "If the ball catches fire, it wasn't me. It was probably me. Stand back from the net."]]},
	{"id": "bonfire", "title": "Bonfire on the beach", "bg": "res://assets/bg/beach_night.jpg", "verb": "Sit by %s",
	 "where": "round the driftwood fire",
	 "open": "The sun goes down over the beach. Zephir has built a fire out of driftwood, in a perfect circle, and refuses to say how.",
	 "again": "Another bonfire. Zephir has made the circle bigger. 'For the size of this crew,' he says, looking at you.",
	 "lines": [
		["zephir", "One log each. Say a thing you're glad of, then it goes on the fire. Those are the rules. I made them up."],
		["delia", "I brought the good bread. It toasts on a stick. Mind your fingers, everyone."],
		["clem", "Cider's on the house. The house is me. The cider's warm. Don't ask."],
		["aria", "I made a seating plan. Then I threw it in the fire. That's growth. Lucene, write that down."],
		["mara", "I'll find the best sticks! I know where the sticks are! I always know where the sticks are!"],
		["charlotte", "Zephir built it. I'm not touching it. I'm sitting on my hands. Somebody pass me a stick for my bread, carefully."]]},
	{"id": "lanterns", "title": "The lantern evening", "bg": "res://assets/bg/resort_market.jpg", "verb": "Walk with %s",
	 "where": "under the paper lanterns",
	 "open": "The resort hangs paper lanterns over the market lane. Lucene has a list of every stall. Nero has already eaten from three.",
	 "again": "The lanterns are up again. Lucene has a new list. The sweet-bun stall has a new sign: 'NO, NERO.'",
	 "lines": [
		["lucene", "Two by two, so nobody gets lost. Meet at the lantern boat at the end of the lane."],
		["aria", "Two by two is very sensible. I approve of two by two. ...I'm looking at nobody in particular."],
		["mara", "There's a strongman bell! There's a strongman bell AND a candied-apple stall! Best night ever!"],
		["delia", "There's a little man tuning a music box. I'd like to watch him for an hour. Is that dull? It's not dull."],
		["clem", "Stall six waters the punch. Stall nine's honest. Follow me, I know every stall here."],
		["charlotte", "Paper lanterns. Of course it's paper lanterns. I'll walk down the middle. Nobody sneeze near me."]]},
	{"id": "rowing", "title": "Round the lighthouse", "bg": "res://assets/bg/dock.jpg", "verb": "Row with %s",
	 "where": "out round the lighthouse rocks",
	 "open": "The harbourmaster lends the crew four little rowing boats. Laura reads the rules aloud. Nobody listens to the rules.",
	 "again": "The harbourmaster has lent the boats again, against his better judgement. Laura has laminated the rules.",
	 "lines": [
		["laura", "Two to a boat. Out round the lighthouse and back. No ramming. Nero, no ramming."],
		["clem", "I'll steer. I've rowed in worse water than this. Long story. Different coast."],
		["mara", "I'll row! I'll row SO fast! We'll be back before we left!"],
		["aria", "I can steer by the lighthouse. I've been reading the charts every evening. For fun. It is fun."],
		["delia", "I'll sit very still in the middle and keep time. A boat likes a steady beat. So do people."],
		["charlotte", "A whole sea, and nothing out here can burn. Best day out all month. I'm rowing. I'm rowing badly. It's fine."]]},
]

## Who you teamed up with: one warm line each, per outing.
const CHOSEN := {
	"volleyball": {
		"aria": "Oh! Partners. Right. I'll take the left. You take the right. We'll take... the shade, eventually.",
		"delia": "Thank you. Stand close; I'll stand where you tell me. I'm going to apologise a lot. Ignore it.",
		"clem": "Partners. Good. I'll serve, you look charming. It's a strategy. Two marks if it works.",
		"mara": "We're going to WIN! Hands up if you're on my team! ...It's just you. Perfect. Hi!",
		"charlotte": "You picked me? Brave. I'll keep my hands to the ball. Mostly. If we lose, it was the wind."},
	"bonfire": {
		"aria": "Here. I saved you this log. It's the flattest one. I checked them all. ...Sit closer, it's warmer.",
		"delia": "Sit. Here's your stick. Turn the bread slowly, the way you'd turn a page.",
		"clem": "Sit on my side. Cider's warmer this side of the fire. That's a lie. Sit anyway.",
		"mara": "You sat by me! I found you the best stick! It's perfectly straight! Two straight lines!",
		"charlotte": "Sit on this side. If I get nervous, the fire gets bigger. With you here it's staying small. See? Small."},
	"lanterns": {
		"aria": "Two by two. That's us. I'll hold the map. You hold... well. There's a free hand.",
		"delia": "Will you watch the music-box man with me? Just for a bit. ...It's a long bit. Thank you.",
		"clem": "Stick with me. Stall nine, then the honest punch, then I'll show you the best lantern. It's mine.",
		"mara": "Strongman bell FIRST! Then apples! Then you hold my apple while I ring the bell again!",
		"charlotte": "Walk on my left. The side away from the paper. ...You don't have to hold my hand. You're holding my hand. Fine."},
	"rowing": {
		"aria": "I'll steer by the lighthouse. You row. ...Not that fast. I want this to take a while.",
		"delia": "I'll keep time. In, and out. In, and out. You're very good at this. Don't let it go to your head.",
		"clem": "You row, I'll steer. We'll go the long way. Nobody needs to know the long way exists.",
		"mara": "Row row row row row! ...Okay, slower. Slower is nice. Look, a seal! Look at his face!",
		"charlotte": "You row. I'll sit at the back and look at all this water that can't catch fire. Bliss. Row slower."},
}

## The other three notice, on the day: warm, funny, never sulking.
const OTHERS := {
	"aria": [
		"That's all right! I'll welcome the other team. Welcome, other team. ...Good luck, {who}. You'll need it. Kindly.",
		"I'm fine. I'm writing it down so I remember to be fine later.",
		"Lovely pairing. Very sensible. I'd have chosen it too. ...I'd have chosen differently, but also that."],
	"delia": [
		"Off you go. Have a lovely time. I'll keep a seat warm and a fork in tune.",
		"That's a good pairing. I can hear it from here.",
		"I'll stay with the crew. Somebody has to keep Nero in time."],
	"clem": [
		"Noted. In chalk. Chalk washes off, mind. Eventually.",
		"Traitor. With love. Go on, I'll want a full report.",
		"Fine. I'll partner Nero and we'll lose loudly. It's what we're good at."],
	"mara": [
		"Okay! That's okay! I'll partner Gerald. Gerald's a great partner. He never drops anything.",
		"Aww. Next time me, okay? Pinky swear. ...Two pinkies.",
		"Go go go! I'll cheer! I'm the best cheerer! I'll cheer for both of you! Mostly you!"],
	"charlotte": [
		"Hmph. Fine. Good pairing. I'm not jealous. I'm warm. It's the weather.",
		"Go on. I'll stay back here where it's safe for everyone.",
		"Next time you're with me. That's not a question. Well. It's a small question."],
}

## You stay with the crew (nobody picked): the friends are delighted.
const STAY_CREW := [
	["nero", "{you} sticks with the crew! Best choice anyone has made all holiday. I'm not biased. I'm very biased."],
	["laura", "Logged: {you} on the crew team. The crew team is undefeated. The crew team has never played."],
	["zephir", "Good. Somebody has to watch the rest of them with me."],
	["lucene", "I'll put you in the book as 'everyone's'. It's a better title than most."],
]

const SKIP_LINE := "You wave them off from the terrace. Someone will tell you all about it tonight. Probably everyone."


# --- Pure logic ---------------------------------------------------------------

static func crew_day_no(save: Dictionary) -> int:
	return int(save.get("evenings", 0)) + 1


static func crew_due(save: Dictionary) -> bool:
	var day := crew_day_no(save)
	return day % EVERY == 0 and str(save.get("crew_day", "")) != day_key(save)


static func _who(save: Dictionary) -> Array:
	return FOUR.duplicate()


static func day_plan(save: Dictionary) -> Dictionary:
	var day := crew_day_no(save)
	var k := day / EVERY - 1   # 0 on day 4
	var o: Dictionary = OUTINGS[k % OUTINGS.size()]
	var lines: Array = [["n", o.again if k >= OUTINGS.size() else o.open]]
	for l in o.lines:
		lines.append([l[0], _fill(l[1], save)])
	return {"day": day, "key": day_key(save), "outing": o.id, "title": o.title, "bg": o.bg, "verb": o.verb,
		"where": o.where, "lines": lines, "pick": _who(save), "beside": "", "farce": {}}


## Lines after the pick: the chosen one, then the other three (one each, rotating by day so repeats differ).
static func after_pick(save: Dictionary, p: Dictionary, chosen: String) -> Array:
	var out: Array = []
	var r := int(p.day) / EVERY
	if chosen == "":
		for i in 2:
			var l: Array = STAY_CREW[(r + i) % STAY_CREW.size()]
			out.append([l[0], _fill(l[1], save)])
		return out
	out.append(["n", "You and %s, %s." % [person_name(chosen), p.where]])
	out.append([chosen, _fill(CHOSEN[p.outing][chosen], save)])
	var i := 0
	for id in p.pick:
		if id == chosen:
			continue
		var pool: Array = OTHERS[id]
		out.append([id, _fill(pool[(r + i) % pool.size()], save, chosen)])
		i += 1
	return out


static func day_apply(save: Dictionary, p: Dictionary, chosen := "") -> void:
	save["crew_day"] = p.key
	if chosen == "skip":
		return
	save["crew_count"] = int(save.get("crew_count", 0)) + 1
	save["crew_last"] = {"id": chosen, "outing": p.outing, "day": int(p.day)}
	var noticed: Dictionary = save.get("crew_noticed", {})
	for id in p.pick:
		noticed[id] = {"with": chosen, "outing": p.outing}   # brought up once, at your next evening with them
	save["crew_noticed"] = noticed
	if chosen != "":
		N.nudge(save, chosen, "closeness", TEAM_BONUS)


static func make_day(save: Dictionary, opts := {}) -> Control:
	var c: Control = load("res://scripts/features/crew_days.gd").new()
	c.save = save
	c.plan_d = day_plan(save)
	c.text_scale = float(opts.get("text_scale", 1.0))
	c.reduced = bool(opts.get("reduced", false))
	return c


# --- Screen (reuses breakfast's lines, buttons and fonts) ----------------------------------------

var _joined := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if plan_d.is_empty():
		plan_d = day_plan(save)
	var bg := TextureRect.new()
	if ResourceLoader.exists(str(plan_d.bg)):
		bg.texture = load(str(plan_d.bg))
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	_table = Faces.new()
	_table.owner_bf = self
	_table.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_table.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_table)
	_table.ids = (plan_d.pick as Array) + B.FRIEND_ORDER
	_table.n_pick = (plan_d.pick as Array).size()
	var band := ColorRect.new()   # a dark band so the heading reads over any painting
	band.color = Color(0, 0, 0, 0.4)
	band.position = Vector2.ZERO
	band.size = Vector2(1280, 100)
	band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(band)
	var page := Panel.new()   # the page the lines are written on: the warm log paper when it is there
	var sb: StyleBox = load("res://scripts/ui/letter_box.gd").paper_style("res://assets/ui/log_paper.png", 60, 60)
	if sb == null:
		var flat := StyleBoxFlat.new()
		flat.bg_color = C_PAPER
		flat.border_color = C_ROSE
		flat.set_border_width_all(2)
		flat.set_corner_radius_all(14)
		sb = flat
	page.add_theme_stylebox_override("panel", sb)
	page.position = Vector2(664, 78)
	page.size = Vector2(566, 508)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(page)
	var head := _label("Crew day · %s" % plan_d.title, 26, f_title, C_PAPER)
	head.position = Vector2(30, 18)
	head.autowrap_mode = TextServer.AUTOWRAP_OFF
	add_child(head)
	var sub := _label("Day %d. The whole crew, out together. Your evening is still yours." % int(plan_d.day), 19, f_hand, C_PAPER)
	sub.position = Vector2(32, 60)
	sub.size = Vector2(600, 30)
	add_child(sub)
	_scroll = ScrollContainer.new()
	_scroll.position = Vector2(682, 92)
	_scroll.size = Vector2(530, 480)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_list = VBoxContainer.new()
	_list.custom_minimum_size = Vector2(510, 0)
	_list.add_theme_constant_override("separation", 10)
	_scroll.add_child(_list)
	_btns = HBoxContainer.new()
	_btns.position = Vector2(40, 600)
	_btns.add_theme_constant_override("separation", 10)
	add_child(_btns)
	_queue = [(plan_d.lines as Array)[0]]
	_show_next()


func _draw() -> void:
	pass   # the painting, band and page are children (drawn above anything here)


func _buttons() -> void:
	for c in _btns.get_children():
		c.queue_free()
	_next_btn = null
	if _done:
		return
	if not _joined:
		_next_btn = _button("Join the crew", _join, true)
		_btns.add_child(_next_btn)
		_btns.add_child(_button("Not today", _skip))
	elif not _queue.is_empty():
		_next_btn = _button("Go on", _show_next, true)
		_btns.add_child(_next_btn)
	elif not bool(plan_d.get("picked", false)):
		for id in plan_d.pick:
			_btns.add_child(_button(str(plan_d.verb) % person_name(id), _choose.bind(id), true))
		_btns.add_child(_button("Stay with the crew", _choose.bind("")))
	else:
		_next_btn = _button("Back to the Ship's Log", _finish, true)
		_btns.add_child(_next_btn)
	if _next_btn and is_inside_tree():
		_next_btn.grab_focus.call_deferred()


func _join() -> void:
	_joined = true
	_queue = (plan_d.lines as Array).slice(1)
	_show_next()


func _skip() -> void:
	if _done:
		return
	_add_line(["n", SKIP_LINE])
	_done = true
	day_apply(save, plan_d, "skip")
	_buttons()
	finished.emit()


func _choose(id: String) -> void:
	if bool(plan_d.get("picked", false)) or _done:
		return
	plan_d.picked = true
	chosen_id = id
	_table.beside = id
	chose.emit(id)
	_queue.append_array(after_pick(save, plan_d, id))
	_show_next()


func _finish() -> void:
	if _done:
		return
	_done = true
	day_apply(save, plan_d, chosen_id)
	_buttons()
	finished.emit()


# --- The crew along the left, drawn in code (head crops, like breakfast) -----------------------

class Faces extends Control:
	const D := preload("res://scripts/data.gd")
	const B := preload("res://scripts/features/breakfast_data.gd")
	const C_GOLD := Color("#e8b45a")
	const C_ROSE := Color("#e46b8a")
	const C_PAPER := Color("#f5e9d4")
	var owner_bf
	var ids: Array = []
	var n_pick := 4
	var beside := ""
	var speaking := ""
	var _tex := {}

	func speak(id: String) -> void:   # breakfast's _show_next calls this on its table
		speaking = id
		queue_redraw()

	func _face(id: String):
		if not _tex.has(id):
			var path := ("res://assets/figures/%s_neutral.png" % id) if D.CAST.has(id) else ("res://assets/place/faces/%s.png" % id)
			_tex[id] = load(path) if ResourceLoader.exists(path) else null
		return _tex[id]

	func _draw() -> void:
		var f: Font = owner_bf.f_hand if owner_bf else ThemeDB.fallback_font
		for i in ids.size():
			var id: String = ids[i]
			var big := i < n_pick
			# big row: every pick spread across the left side; friends below
			var gap := 520.0 / maxf(1.0, n_pick - 1) if n_pick > 1 else 0.0
			var c := Vector2(90 + i * gap, 230.0) if big else Vector2(110 + (i - n_pick) * 140, 440.0)
			var r := (46.0 if n_pick <= 4 else 42.0) if big else 34.0
			var col: Color = owner_bf.person_color(id)
			if id == speaking:
				draw_circle(c, r + 8, Color(C_GOLD, 0.95))
			draw_circle(c, r + 3, col)
			var tex = _face(id)
			if tex:
				var ts: Vector2 = tex.get_size()
				var cr: Array = B.CROP.get(id, [0, 0, int(min(ts.x, ts.y))])
				var pts := PackedVector2Array()
				var uvs := PackedVector2Array()
				for k in 32:
					var a := TAU * k / 32.0
					var d := Vector2(cos(a), sin(a))
					pts.append(c + d * r)
					uvs.append(Vector2((cr[0] + cr[2] * (0.5 + d.x * 0.5)) / ts.x, (cr[1] + cr[2] * (0.5 + d.y * 0.5)) / ts.y))
				draw_colored_polygon(pts, Color.WHITE, uvs, tex)
			else:
				draw_circle(c, r, col.lightened(0.4))
			if id == beside:
				draw_string(f, c + Vector2(r - 6, -r + 14), "♥", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, C_ROSE)
			var nm: String = owner_bf.person_name(id)
			var w := f.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 22
			var tag := Rect2(c.x - w / 2, c.y + r + 6, w, 28)   # a small paper tag, ink on cream
			draw_rect(Rect2(tag.position + Vector2(2, 3), tag.size), Color(0, 0, 0, 0.25))
			draw_rect(tag, C_PAPER)
			draw_line(tag.position + Vector2(6, 25), tag.position + Vector2(w - 6, 25), Color(col, 0.8), 2.0)
			draw_string(f, Vector2(c.x - 60, c.y + r + 27), nm, HORIZONTAL_ALIGNMENT_CENTER, 120, 21, Color("#4a3854"))
