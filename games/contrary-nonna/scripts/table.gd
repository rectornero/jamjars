extends Control
## The kitchen table: one evening of cards against Nonna Ines. Draws everything in code and runs the turn flow.

signal finished(verdict: Dictionary)
signal menu

const R := preload("res://scripts/rules.gd")
const B := preload("res://scripts/bot.gd")
const A := preload("res://scripts/art.gd")
const K := preload("res://scripts/riso.gd")
const L := preload("res://scripts/lines.gd")

const CARD := Vector2(118, 177)
const SMALL := Vector2(84, 126)
const HAND_Y := 506.0
const PANEL := Rect2(1000, 20, 260, 540)

var main  # main.gd (fonts, settings, equipped looks, sounds)
var g
var ev := {}
var ghost := false
var t := 0.0
var hover := -1
var busy := false
var shown: Array = []          # cards on the table right now [{who, card}]
var line := ""
var line_who := "nonna"
var mood := "smile"
var brow := 0.0                 # drawn eyebrow, eases toward the real suspicion
var tier := 0
var _said_last := false
var trick_flash := ""           # "+13 to you" etc.
var flash_t := 0.0
var _gen := 0
var _story_due := 4
var line_rng := RandomNumberGenerator.new()
var sweep_to := Vector2.ZERO     # where the finished trick slides (her side or yours)
var sweep_t0 := -1
var float_txt := ""              # "+12 eyebrow" floating up from the meter
var float_t0 := -1
var last_rec := {}               # the previous trick, for the panel
const TIPS := [
	"Tip 1 of 3: Nonna has to WIN. Her pile must end on 61 or more, but only just: 61 to 68 is a Perfect evening.",
	"Tip 2 of 3: hover a card to see what it does. Handing her an Ace or a Three on a trick you could take makes her eyebrow jump.",
	"Tip 3 of 3: quiet ways to lose: pass small tricks with plain cards, keep your trumps, and win a cheap trick now and then to calm her.",
]
const TIP_RECT := Rect2(350, 176, 420, 100)
var tip_i := -1


func start(evening: Dictionary, seed_value: int, ghost_mode := false) -> void:
	ev = evening
	ghost = ghost_mode
	g = R.new()
	g.setup(seed_value, ev)
	line_rng.seed = seed_value + 5
	_gen += 1
	shown = []
	busy = false
	tier = 0
	mood = "smile"
	_say(L.INTRO.get(ev.id, "Deal, tesoro."))
	tip_i = 0 if (not ghost and int(main.save.get("stats", {}).get("evenings", 0)) == 0 and not main.pref("tips_seen", false)) else -1
	_step(_gen)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL


func _process(delta: float) -> void:
	if not main.reduced():
		t += delta
	var target: float = (g.suspicion / R.CAUGHT_AT) if g != null else 0.0
	# she watches your hand: hovering a loud card makes her brow twitch a little
	if g != null and hover >= 0 and _my_turn() and hover < g.hands[R.ME].size():
		target += minf(0.12, g.eyebrow_for(g.hands[R.ME][hover]) / 150.0)
	brow = lerpf(brow, target, clampf(delta * (20.0 if main.reduced() else 4.0), 0.0, 1.0))
	flash_t = maxf(0.0, flash_t - delta)
	queue_redraw()


func _say(text: String, who := "nonna") -> void:
	line = text
	line_who = who


func _wait(sec: float, gen: int) -> bool:
	await get_tree().create_timer(sec * main.speed()).timeout
	return gen == _gen and is_inside_tree()


var _stepping := -1   # the generation whose loop is running


func _step(gen: int) -> void:
	if _stepping == gen:
		return
	_stepping = gen
	await _loop(gen)
	if _stepping == gen:
		_stepping = -1


func _loop(gen: int) -> void:
	while g != null and not g.is_over() and gen == _gen:
		if busy:
			return
		var who: int = g.to_play()
		if who == R.NONNA:
			if not await _wait(0.75, gen):
				return
			if busy or g.is_over() or g.to_play() != R.NONNA:
				continue
			await _play(g.nonna_choice(), gen)
		elif ghost:
			if not await _wait(0.85, gen):
				return
			if busy or g.is_over() or g.to_play() != R.ME:
				continue
			await _play(B.choose(g), gen)
		else:
			return  # wait for the player's click


func _click_play(c: int) -> void:
	var gen := _gen
	await _play(c, gen)
	if gen == _gen:
		_step(gen)


func _play(c: int, gen: int) -> void:
	var who: int = g.to_play()
	busy = true
	var before: float = g.suspicion
	var from := Vector2(790, 30)
	if who == R.ME:
		var idx: int = g.hands[R.ME].find(c)
		var rs := _hand_rects()
		if idx >= 0 and idx < rs.size():
			from = rs[idx].position
	else:
		from = Vector2(790 + g.hands[R.NONNA].find(c) * 54, 30)
	shown.append({"who": who, "card": c, "from": from, "t0": Time.get_ticks_msec()})
	main.sfx("card")
	var rec: Dictionary = g.play(c)
	if who == R.ME:
		_react_to_play(before)
	if rec.is_empty():
		busy = false
		return
	# trick complete: hold it on the table
	if not await _wait(0.9, gen):
		return
	var pts: int = rec.points
	if rec.winner == R.ME:
		trick_flash = "+%d to you" % pts if pts > 0 else "your trick"
		if g.suspicion < 30.0:
			mood = "flat"
			if pts >= 10 or line_rng.randf() < 0.5:
				_say(L.pick(L.YOU_TAKE, line_rng))
	else:
		trick_flash = "+%d to her" % pts if pts > 0 else "her trick"
		if g.suspicion < 30.0:
			mood = "proud" if pts >= 10 else "smile"
			var her_card: int = rec.follow if rec.leader == R.ME else rec.lead
			var trumped: bool = R.suit_of(her_card) == g.trump_suit and R.suit_of(rec.lead) != g.trump_suit
			if trumped and line_rng.randf() < 0.6:
				_say(L.pick(L.TRUMP_WIN, line_rng))
			elif pts >= 10:
				_say(L.pick(L.SHE_TAKES_BIG, line_rng))
			elif line_rng.randf() < 0.35:
				_say(L.pick(L.SHE_TAKES_SMALL, line_rng))
	# her mood settles when the eyebrow comes down a tier
	var now_tier := _tier_of(g.suspicion)
	if now_tier < tier and tier >= 2:
		_say(L.pick(L.CALMER, line_rng))
		mood = "smile"
	tier = now_tier
	if g.cards_left() == 0 and not _said_last and not g.is_over():
		_said_last = true
		_say(L.pick(L.LAST_CARDS, line_rng))
	flash_t = 1.4
	main.sfx("sweep")
	last_rec = rec
	sweep_to = Vector2(470, -220) if rec.winner == R.NONNA else Vector2(560, 760)
	sweep_t0 = Time.get_ticks_msec()
	if not await _wait(0.3, gen):
		return
	sweep_t0 = -1
	shown = []
	if g.caught:
		mood = "shock"
		_say(L.pick(L.CAUGHT, line_rng))
		main.sfx("gasp")
		if not await _wait(2.6, gen):
			return
		finished.emit(g.verdict(ev))
		return
	if g.trick_no >= _story_due and g.suspicion < 25.0 and not g.is_over():
		_story_due += 4 + line_rng.randi_range(0, 2)
		var guest: Array = L.GUESTS.get(ev.get("id", ""), [])
		if not guest.is_empty() and line_rng.randf() < 0.6:
			var gl: Array = guest[line_rng.randi_range(0, guest.size() - 1)]
			_say(L.NAMES.get(gl[0], "") + gl[1], gl[0])
		else:
			_say(L.pick(L.STORIES, line_rng))
	busy = false
	if g.is_over():
		if not await _wait(1.2, gen):
			return
		finished.emit(g.verdict(ev))
		return


func _tier_of(s: float) -> int:
	if s >= 75.0:
		return 3
	if s >= 45.0:
		return 2
	if s >= 20.0:
		return 1
	return 0


func _react_to_play(before: float) -> void:
	var s: float = g.suspicion
	var new_tier := _tier_of(s)
	if s - before >= 1.0:
		float_txt = "+%d eyebrow" % int(round(s - before))
		float_t0 = Time.get_ticks_msec()
	if new_tier > tier or (s - before) >= 12.0:
		match new_tier:
			3: _say(L.pick(L.EYEBROW_3, line_rng)); mood = "flat"
			2: _say(L.pick(L.EYEBROW_2, line_rng)); mood = "flat"
			1: _say(L.pick(L.EYEBROW_1, line_rng)); mood = "flat"
		if s - before >= 8.0:
			main.sfx("hm")
			if ev.get("id", "") == "wed" and line_rng.randf() < 0.5:
				_say("Teo: Nonna, did you see what they just-  Nonna: I SAW.", "teo")
	tier = new_tier


# --- Input ---------------------------------------------------------------------

func _hand_rects() -> Array:
	var out := []
	if g == null:
		return out
	var n: int = g.hands[R.ME].size()
	var gap := 146.0
	var x0 := 560.0 - (n - 1) * gap * 0.5 - CARD.x * 0.5
	for i in n:
		var lift := 22.0 if i == hover and _my_turn() else 0.0
		out.append(Rect2(Vector2(x0 + i * gap, HAND_Y - lift), CARD))
	return out


func _my_turn() -> bool:
	return g != null and not ghost and not busy and not g.is_over() and g.to_play() == R.ME


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		var h := -1
		var rs := _hand_rects()
		for i in rs.size():
			if rs[i].grow(4).has_point(e.position):
				h = i
		if h != hover and h >= 0 and _my_turn():
			main.sfx("click")
		hover = h
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		if tip_i >= 0 and TIP_RECT.has_point(e.position):
			tip_i += 1
			if tip_i >= TIPS.size():
				tip_i = -1
				main.set_pref("tips_seen", true)
			return
		if hover >= 0 and _my_turn() and hover < g.hands[R.ME].size():
			var c: int = g.hands[R.ME][hover]
			hover = -1
			_click_play(c)


func _unhandled_key_input(e: InputEvent) -> void:
	if not e.pressed or not is_visible_in_tree():
		return
	var k: int = (e as InputEventKey).keycode
	if k == KEY_ESCAPE:
		menu.emit()
		accept_event()
		return
	if k in [KEY_1, KEY_2, KEY_3] and _my_turn():
		var i := k - KEY_1
		if i < g.hands[R.ME].size():
			if hover != i and main.settings.get_value("hints"):
				hover = i  # first press previews, second press plays
			else:
				hover = -1
				_click_play(g.hands[R.ME][i])
		accept_event()


# --- Drawing -------------------------------------------------------------------

func _draw() -> void:
	if g == null:
		return
	var body: Font = main.font_body
	var bold: Font = main.font_bold
	var title: Font = main.font_title
	A.tablecloth(self, Rect2(Vector2.ZERO, size), main.equipped("cloth"))
	# Nonna
	var glasses: bool = ev.get("id", "") != "mon"
	A.nonna(self, Vector2(185, 250), 1.0, brow, mood, glasses, t, K.PINK if ev.get("id", "") != "thu" else K.YELLOW)
	if ev.get("id", "") == "wed":
		_teo()
	# her hand
	var hn: int = g.hands[R.NONNA].size()
	for i in hn:
		A.card_back(self, body, Rect2(Vector2(790 + i * 54, 30 + absf(i - 1) * 4), SMALL), main.equipped("back"))
	# speech bubble
	if line != "":
		var hs := mini(main.fs(24), 28)
		var br := Rect2(350, 20, 420, 140 if hs <= 24 else 150)
		var inner := A.bubble(self, br, Vector2(300, 170))
		draw_multiline_string(main.font_hand, inner.position + Vector2(0, hs), line, HORIZONTAL_ALIGNMENT_LEFT, inner.size.x, hs, 4, K.INK if line_who == "nonna" else K.PURPLE)
	# first-evening tips
	if tip_i >= 0:
		K.halftone_rect(self, Rect2(TIP_RECT.position + Vector2(5, 5), TIP_RECT.size), K.PINK, 0.9, 5)
		draw_rect(TIP_RECT, K.YELLOW)
		draw_rect(TIP_RECT, K.BLUE, false, 2.5)
		draw_multiline_string(body, TIP_RECT.position + Vector2(12, 22), TIPS[tip_i], HORIZONTAL_ALIGNMENT_LEFT, TIP_RECT.size.x - 24, mini(main.fs(15), 18), 3, K.INK)
		draw_string(main.font_bold, TIP_RECT.end - Vector2(150, 8), "click: next" if tip_i < TIPS.size() - 1 else "click: got it", HORIZONTAL_ALIGNMENT_RIGHT, 140, main.fs(13), K.PINK)
	# deck and trump
	var dpos := Vector2(820, 232)
	if g.trump_card >= 0:
		draw_set_transform(dpos + Vector2(SMALL.y * 0.5 + 18, SMALL.y * 0.5 - 8), PI / 2, Vector2.ONE)
		A.card_face(self, bold, Rect2(-SMALL * 0.5, SMALL), g.trump_card, g.trump_suit)
		draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	var left: int = g.deck.size()
	for i in mini(left, 6):
		A.card_back(self, body, Rect2(dpos + Vector2(-i * 1.5, -i * 2.0), SMALL), main.equipped("back"))
	draw_string(bold, dpos + Vector2(0, SMALL.y + 26), "%d left" % g.cards_left(), HORIZONTAL_ALIGNMENT_LEFT, -1, main.fs(16), K.INK)
	# cards on the table
	var now := Time.get_ticks_msec()
	for i in shown.size():
		var it: Dictionary = shown[i]
		var p: Vector2 = Vector2(470, 250) if it.who == R.NONNA else Vector2(570, 280)
		if i == 0 and it.who == R.ME:
			p = Vector2(520, 290)
		if not main.reduced():
			var k := clampf((now - int(it.get("t0", 0))) / 180.0, 0.0, 1.0)
			k = 1.0 - pow(1.0 - k, 3.0)
			p = (it.get("from", p) as Vector2).lerp(p, k)
			if sweep_t0 >= 0:
				var k2 := clampf((now - sweep_t0) / 300.0, 0.0, 1.0)
				p = p.lerp(sweep_to, k2 * k2)
		var cs := CARD * 0.9
		var flip := 1.0
		if it.who == R.NONNA and not main.reduced():
			flip = clampf((now - int(it.get("t0", 0))) / 220.0, 0.0, 1.0) * 2.0 - 1.0   # -1 back .. +1 face
		if flip >= 1.0:
			A.card_face(self, bold, Rect2(p, cs), it.card, g.trump_suit)
		else:
			var ctr := p + cs * 0.5
			draw_set_transform(ctr, 0.0, Vector2(maxf(0.04, absf(flip)), 1.0))
			if flip < 0.0:
				A.card_back(self, body, Rect2(-cs * 0.5, cs), main.equipped("back"))
			else:
				A.card_face(self, bold, Rect2(-cs * 0.5, cs), it.card, g.trump_suit)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if flash_t > 0.0 and trick_flash != "":
		var a: float = clampf(flash_t, 0.0, 1.0)
		K.headline(self, title, Vector2(440, 236), trick_flash, main.fs(30), Color(K.BLUE, a), Color(K.PINK, a), HORIZONTAL_ALIGNMENT_CENTER, 320)
	# my hand
	var rs := _hand_rects()
	for i in rs.size():
		var c: int = g.hands[R.ME][i]
		A.card_face(self, bold, rs[i], c, g.trump_suit, i == hover and _my_turn(), not _my_turn() and not ghost)
		draw_string(body, rs[i].position + Vector2(0, CARD.y + 20), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, CARD.x, main.fs(14), Color(K.INK, 0.6))
	if _my_turn():
		var msg := "Your lead." if g.table.is_empty() else "Your turn: answer her card."
		K.headline(self, title, Vector2(250, 468), msg, mini(main.fs(22), 28), K.BLUE, K.PINK)
	elif ghost:
		K.headline(self, title, Vector2(250, 468), "Ghost evening: the good grandchild plays.", mini(main.fs(20), 26), K.BLUE, K.PINK)
	# teacup
	A.teacup(self, Vector2(880, 640), main.equipped("cup"), t, not main.reduced())
	_panel(body, bold, title)


func _teo() -> void:
	# Cousin Teo peeking over your shoulder from the bottom-left corner
	var c := Vector2(70, 640)
	K.two_ink(self, K.circle_pts(c, 56, 60, 24), K.PAPER, K.BLUE)
	K.outline(self, K.circle_pts(c, 56, 60, 24), K.BLUE, 2.0)
	K.two_ink(self, K.circle_pts(c + Vector2(0, -40), 58, 26, 20, PI, TAU), K.INK, K.PINK)
	draw_circle(c + Vector2(-18, -6), 5, K.INK)
	draw_circle(c + Vector2(18, -6), 5, K.INK)
	draw_arc(c + Vector2(0, 14), 12, 0.2, PI - 0.2, 10, K.INK, 3.0)
	draw_string(main.font_hand, c + Vector2(-60, -76), "Teo", HORIZONTAL_ALIGNMENT_CENTER, 120, main.fs(22), K.PINK)


func _panel(body: Font, bold: Font, title: Font) -> void:
	var r := PANEL
	K.halftone_rect(self, Rect2(r.position + Vector2(6, 6), r.size), Color(K.BLUE, 0.6), 0.8, 6)
	draw_rect(r, K.PAPER)
	draw_rect(r, K.BLUE, false, 3.0)
	var x := r.position.x + 18
	var y := r.position.y + 40
	K.headline(self, title, Vector2(x, y), ev.get("day", ""), main.fs(26), K.BLUE, K.PINK)
	y += 26
	draw_string(bold, Vector2(x, y), ev.get("name", ""), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 30, mini(main.fs(16), 19), K.PINK, TextServer.JUSTIFICATION_NONE)
	y += 34
	draw_string(bold, Vector2(x, y), "Her pile", HORIZONTAL_ALIGNMENT_LEFT, -1, main.fs(18), K.INK)
	draw_string(bold, Vector2(r.end.x - 118, y + 2), str(g.score[R.NONNA]), HORIZONTAL_ALIGNMENT_RIGHT, 100, mini(main.fs(28), 34), K.PINK)
	y += 32
	draw_string(bold, Vector2(x, y), "Your pile", HORIZONTAL_ALIGNMENT_LEFT, -1, main.fs(18), K.INK)
	draw_string(bold, Vector2(r.end.x - 118, y + 2), str(g.score[R.ME]), HORIZONTAL_ALIGNMENT_RIGHT, 100, mini(main.fs(28), 34), K.BLUE)
	y += 26
	var perfect_max: int = ev.get("perfect_max", 68)
	draw_multiline_string(body, Vector2(x, y), "Goal: she ends with 61 to %d." % perfect_max, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 30, mini(main.fs(15), 18), 2, K.INK)
	if main.fs(15) > 16:
		y += 20
	y += 36
	draw_string(bold, Vector2(x, y), "Trump", HORIZONTAL_ALIGNMENT_LEFT, -1, main.fs(18), K.INK)
	A.suit(self, g.trump_suit, Vector2(x + 110, y - 6), 34)
	draw_string(body, Vector2(x + 136, y), R.SUITS[g.trump_suit], HORIZONTAL_ALIGNMENT_LEFT, -1, main.fs(16), K.INK)
	y += 40
	# eyebrow meter
	draw_string(bold, Vector2(x, y), "Her eyebrow", HORIZONTAL_ALIGNMENT_LEFT, -1, main.fs(18), K.INK)
	y += 12
	var bar := Rect2(x, y, r.size.x - 36, 22)
	draw_rect(bar, K.PAPER_DARK)
	var fill := Rect2(bar.position, Vector2(bar.size.x * clampf(g.suspicion / R.CAUGHT_AT, 0.0, 1.0), bar.size.y))
	K.halftone_rect(self, fill, K.PINK, 1.0, 5)
	draw_rect(bar, K.BLUE, false, 2.0)
	# pulse when it just rose
	if float_t0 >= 0 and not main.reduced():
		var age2 := (Time.get_ticks_msec() - float_t0) / 1000.0
		if age2 < 0.6:
			draw_rect(bar.grow(2.0 + age2 * 10.0), Color(K.PINK, 1.0 - age2 / 0.6), false, 3.0)
	for k in [0.2, 0.45, 0.75]:
		draw_line(bar.position + Vector2(bar.size.x * k, 0), bar.position + Vector2(bar.size.x * k, bar.size.y), K.BLUE, 1.5)
	if float_t0 >= 0:
		var age := (Time.get_ticks_msec() - float_t0) / 1000.0
		if age < 1.6:
			var a2 := clampf(1.6 - age, 0.0, 1.0)
			var rise := 0.0 if main.reduced() else age * 18.0
			draw_string(title, Vector2(bar.end.x - 110, bar.position.y - 6 - rise), float_txt, HORIZONTAL_ALIGNMENT_RIGHT, 110, main.fs(18), Color(K.PINK, a2))
		else:
			float_t0 = -1
	y += 44
	var words := ["Calm", "Hm.", "Eyebrow up", "Very suspicious"]
	draw_string(title, Vector2(x, y), "%s  %d%%" % [words[tier], int(g.suspicion)], HORIZONTAL_ALIGNMENT_LEFT, -1, main.fs(20), K.PINK if tier >= 2 else K.BLUE)
	y += 34
	# hint for the hovered card
	if main.settings.get_value("hints") and hover >= 0 and _my_turn() and hover < g.hands[R.ME].size():
		var c: int = g.hands[R.ME][hover]
		var hint := R.card_name(c)
		var lines: Array = [hint]
		if not g.table.is_empty():
			var v: int = g.follow_value(g.table[0].card, c)
			lines.append(("Wins: +%d to you" % v) if v > 0 else ("Loses: +%d to her" % -v if v < 0 else "Loses: nothing changes hands"))
		else:
			lines.append("You lead with it.")
		var rise: float = g.eyebrow_for(c)
		lines.append("She won't notice." if rise < 1.0 else ("Eyebrow +%d" % int(round(rise))))
		for ln in lines:
			draw_string(body, Vector2(x, y), ln, HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 30, main.fs(16), K.INK)
			y += 24
	elif _my_turn():
		draw_string(body, Vector2(x, y), "Hover a card (or press 1-3) to see what it does.", HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 30, main.fs(15), Color(K.INK, 0.7))
	# the previous trick, at the foot of the panel
	if not last_rec.is_empty():
		var ly := r.end.y - 96
		draw_line(Vector2(x, ly - 22), Vector2(r.end.x - 18, ly - 22), Color(K.BLUE, 0.4), 1.5)
		draw_string(bold, Vector2(x, ly), "Last trick", HORIZONTAL_ALIGNMENT_LEFT, -1, main.fs(15), K.INK)
		var who_led := "She" if last_rec.leader == R.NONNA else "You"
		draw_string(body, Vector2(x, ly + 22), "%s led %s" % [who_led, R.card_name(last_rec.lead)], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 30, main.fs(14), K.INK)
		draw_string(body, Vector2(x, ly + 42), "answered %s" % R.card_name(last_rec.follow), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 30, main.fs(14), K.INK)
		draw_string(bold, Vector2(x, ly + 62), ("Hers, +%d" if last_rec.winner == R.NONNA else "Yours, +%d") % last_rec.points, HORIZONTAL_ALIGNMENT_LEFT, -1, main.fs(14), K.PINK if last_rec.winner == R.NONNA else K.BLUE)
