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
var guest_line := ""             # Teo or Pia, in their own little bubble
var guest_until := -1            # trick number after which the guest bubble goes
var guest_mood := ""             # "" | "gasp" | "grin"
var guest_mood_until := -1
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
	if g != null and hover >= 0 and _my_turn() and hover < g.hands[R.ME].size() and _hints_on():
		target += minf(0.12, g.eyebrow_for(g.hands[R.ME][hover]) / 150.0)
	brow = lerpf(brow, target, clampf(delta * (20.0 if main.reduced() else 4.0), 0.0, 1.0))
	flash_t = maxf(0.0, flash_t - delta)
	queue_redraw()


func _say(text: String, who := "nonna") -> void:
	if who == "nonna":
		line = text
		line_who = who
	else:
		guest_line = text
		guest_until = (g.trick_no if g != null else 0) + 2


func _guest_react(m: String) -> void:
	guest_mood = m
	guest_mood_until = (g.trick_no if g != null else 0) + 1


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
		if pts >= 10 and _gmood() == "":
			_guest_react("grin")   # the guest enjoys seeing Nonna lose a big one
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
		var guest: Array = L.GUESTS.get(ev.get("id", ""), L.GUESTS_2.get(ev.get("id", ""), []))
		if not guest.is_empty() and line_rng.randf() < 0.6:
			var gl: Array = guest[line_rng.randi_range(0, guest.size() - 1)]
			_say(gl[1], gl[0])
			if gl[0] != "nonna":
				_guest_react("grin")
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
			var gid := _guest_id()
			if gid != "":
				_guest_react("gasp")
				main.sfx("ooh")
			if gid == "teo" and line_rng.randf() < 0.3:
				_say("Nonna, did you see what they just-", "teo")
				_say("I SAW.")
			elif gid == "pia" and line_rng.randf() < 0.5:
				_say(L.pick(L.PIA_GASP, line_rng), "pia")
			elif gid != "" and line_rng.randf() < 0.5:
				_say(L.pick(L.GASP.get(gid, ["Hm!"]), line_rng), gid)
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
			if hover != i and _hints_on():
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
	match _guest_id():
		"teo": _teo()
		"pia": _pia()
		"franco": _franco()
		"carla": _carla()
	if guest_line != "" and g.trick_no <= guest_until and _guest_id() != "":
		var gs := mini(main.fs(19), 23)
		var gsz: Vector2 = main.font_hand.get_multiline_string_size(guest_line, HORIZONTAL_ALIGNMENT_LEFT, 198, gs, 3)
		var gh := clampf(gsz.y + 34, 56, 150)
		var gr := Rect2(14, 500 - gh, 230, gh)
		var gin := A.bubble(self, gr, Vector2(104, 546))
		draw_multiline_string(main.font_hand, gin.position + Vector2(0, gs), guest_line, HORIZONTAL_ALIGNMENT_LEFT, gin.size.x, gs, 3, K.PURPLE)
	_evening_prop()
	# her hand (on Friday her hands shake)
	var hn: int = g.hands[R.NONNA].size()
	var shaky: bool = ev.get("id", "") == "fri" and not main.reduced()
	for i in hn:
		var wob: Vector2 = Vector2(sin(t * 23.0 + i * 1.7), cos(t * 19.0 + i)) * 1.6 if shaky else Vector2.ZERO
		A.card_back(self, body, Rect2(Vector2(790 + i * 54, 30 + absf(i - 1) * 4) + wob, SMALL), main.equipped("back"))
	# speech bubble
	if line != "":
		var hs := mini(main.fs(24), 28)
		var tsz: Vector2 = main.font_hand.get_multiline_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, 388, hs, 4)
		var br := Rect2(350, 20, 420, clampf(tsz.y + 40, 76, 150))
		var inner := A.bubble(self, br, Vector2(300, 170))
		draw_multiline_string(main.font_hand, inner.position + Vector2(0, hs), line, HORIZONTAL_ALIGNMENT_LEFT, inner.size.x, hs, 4, K.INK)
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


func _guest_id() -> String:
	return String(ev.get("guest", ""))


func _hints_on() -> bool:
	return bool(main.settings.get_value("hints")) and not ev.get("no_hints", false)


func _evening_prop() -> void:
	# one small thing on the table that says which evening it is
	var id: String = ev.get("id", "")
	if id == "sun":
		# birthday cake with candles
		var c := Vector2(392, 372)
		var plate := K.circle_pts(c + Vector2(0, 30), 70, 14, 30)
		K.two_ink(self, plate, K.PAPER, K.BLUE)
		K.outline(self, plate, K.BLUE, 2.0)
		var cake := K.round_rect_pts(Rect2(c + Vector2(-52, -14), Vector2(104, 48)), 10)
		K.two_ink(self, cake, K.PINK, K.BLUE)
		K.halftone_poly(self, cake, Color(K.PAPER, 0.5), 0.35, 6)
		K.outline(self, cake, K.BLUE, 2.0)
		# icing drips
		for i in 7:
			var x := -46.0 + i * 15.3
			draw_circle(c + Vector2(x, -12 + (i % 2) * 5), 7, K.PAPER)
		draw_rect(Rect2(c + Vector2(-52, -20), Vector2(104, 10)), K.PAPER)
		for i in 3:
			var cx := -24.0 + i * 24.0
			draw_rect(Rect2(c + Vector2(cx - 3, -44), Vector2(6, 24)), K.YELLOW if i != 1 else K.BLUE)
			var fl := 1.0 + (sin(t * 9.0 + i * 2.0) * 0.18 if not main.reduced() else 0.0)
			var flame := PackedVector2Array([c + Vector2(cx, -62 * fl + 6), c + Vector2(cx + 5, -48), c + Vector2(cx, -44), c + Vector2(cx - 5, -48)])
			draw_colored_polygon(flame, K.YELLOW)
			draw_polyline(PackedVector2Array([flame[0], flame[1], flame[2], flame[3], flame[0]]), K.PINK, 1.5, true)
	elif id == "tue":
		# the minestrone, still steaming
		var c := Vector2(392, 380)
		var bowl := K.circle_pts(c, 58, 30, 30, 0.0, PI)
		bowl.append(c + Vector2(-58, 0))
		K.two_ink(self, bowl, K.BLUE, K.PINK)
		K.outline(self, bowl, K.INK, 2.0)
		var soup := K.circle_pts(c, 58, 12, 30)
		draw_colored_polygon(soup, Color("f08a3c"))
		K.outline(self, soup, K.INK, 2.0)
		for v in [Vector2(-30, -2), Vector2(-8, 3), Vector2(14, -4), Vector2(34, 2), Vector2(2, -6)]:
			draw_circle(c + v, 4, K.YELLOW if int(v.x) % 2 == 0 else Color("6fb35a"))
		if not main.reduced():
			for i in 3:
				var ph := fmod(t * 0.6 + i * 0.33, 1.0)
				var sx := -20.0 + i * 20.0
				var pts := PackedVector2Array()
				for k in 8:
					var yy := -10.0 - k * 6.0 - ph * 12.0
					pts.append(c + Vector2(sx + sin(k * 0.9 + t * 2.0 + i) * 5.0, yy))
				draw_polyline(pts, Color(K.BLUE, 0.45 * (1.0 - ph)), 3.0, true)
	elif id == "tue2":
		# power cut: the kitchen goes dark around one candle
		var cc := Vector2(392, 392)
		for i in 6:
			var rr := 900.0 - i * 120.0
			draw_circle(cc, rr, Color(K.INK, 0.07))
		var glow := 1.0 + (sin(t * 7.0) * 0.06 if not main.reduced() else 0.0)
		draw_circle(cc + Vector2(0, -40), 70 * glow, Color(K.YELLOW, 0.12))
		draw_circle(cc + Vector2(0, -40), 36 * glow, Color(K.YELLOW, 0.2))
		var saucer := K.circle_pts(cc + Vector2(0, 14), 40, 10, 24)
		K.two_ink(self, saucer, K.PAPER, K.BLUE)
		K.outline(self, saucer, K.BLUE, 2.0)
		draw_rect(Rect2(cc + Vector2(-9, -30), Vector2(18, 44)), K.PAPER)
		draw_rect(Rect2(cc + Vector2(-9, -30), Vector2(18, 44)), K.BLUE, false, 2.0)
		var fl := 1.0 + (sin(t * 11.0) * 0.15 if not main.reduced() else 0.0)
		var flame := PackedVector2Array([cc + Vector2(0, -30 - 26 * fl), cc + Vector2(7, -38), cc + Vector2(0, -31), cc + Vector2(-7, -38)])
		draw_colored_polygon(flame, K.YELLOW)
		draw_polyline(PackedVector2Array([flame[0], flame[1], flame[2], flame[3], flame[0]]), K.PINK, 1.5, true)
	elif id == "wed2":
		# Pia's bet, written on a napkin
		var c := Vector2(392, 380)
		draw_set_transform(c, 0.12, Vector2.ONE)
		var nap := Rect2(-62, -40, 124, 80)
		K.two_ink(self, K.round_rect_pts(nap, 4), K.PAPER, K.PINK)
		draw_rect(nap, K.BLUE, false, 1.5)
		draw_string(main.font_hand, Vector2(-56, -12), "Ines wins", HORIZONTAL_ALIGNMENT_CENTER, 112, main.fs(19), K.INK)
		draw_string(main.font_hand, Vector2(-56, 14), "by A MILE", HORIZONTAL_ALIGNMENT_CENTER, 112, main.fs(19), K.PINK)
		draw_string(main.font_hand, Vector2(-56, 34), "- P.", HORIZONTAL_ALIGNMENT_RIGHT, 112, main.fs(15), K.INK)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif id == "sun2":
		# a big dish of lasagne for twelve
		var c := Vector2(392, 382)
		var dish := K.round_rect_pts(Rect2(c + Vector2(-70, -26), Vector2(140, 58)), 14)
		K.two_ink(self, dish, K.BLUE, K.PINK)
		K.outline(self, dish, K.INK, 2.0)
		var top := K.round_rect_pts(Rect2(c + Vector2(-60, -22), Vector2(120, 34)), 8)
		draw_colored_polygon(top, Color("f08a3c"))
		for i in 6:
			draw_circle(c + Vector2(-48 + i * 19, -6 + (i % 2) * 6), 5, K.YELLOW)
		draw_line(c + Vector2(-60, 0), c + Vector2(60, 0), Color("c9452f"), 3.0)
	elif id == "mon":
		# her glasses, left behind (she brought the case, not the glasses)
		var c := Vector2(392, 384)
		var case_pts := K.round_rect_pts(Rect2(c + Vector2(-46, -16), Vector2(92, 32)), 15)
		K.two_ink(self, case_pts, K.PURPLE, K.PINK)
		K.outline(self, case_pts, K.INK, 2.0)
		draw_line(c + Vector2(-40, 0), c + Vector2(40, 0), Color(K.PAPER, 0.7), 2.0)
		draw_string(main.font_hand, c + Vector2(-60, 44), "(empty)", HORIZONTAL_ALIGNMENT_CENTER, 120, main.fs(18), K.PURPLE)


func _gmood() -> String:
	return guest_mood if (g != null and g.trick_no <= guest_mood_until) else ""


func _teo() -> void:
	# Cousin Teo peeking over your shoulder from the bottom-left corner
	var c := Vector2(112, 614) + Vector2(0, sin(t * 1.7) * 2.0)
	var m := _gmood()
	# shoulders and striped tee
	var tee := K.round_rect_pts(Rect2(c + Vector2(-86, 44), Vector2(172, 120)), 40)
	K.two_ink(self, tee, K.YELLOW, K.PINK)
	for i in 4:
		draw_line(c + Vector2(-80, 64 + i * 18), c + Vector2(80, 64 + i * 18), Color(K.BLUE, 0.7), 5.0)
	K.outline(self, tee, K.BLUE, 2.0)
	# head
	var head := K.circle_pts(c, 50, 54, 28)
	K.two_ink(self, head, K.PAPER, K.PINK)
	K.outline(self, head, K.BLUE, 2.0)
	draw_circle(c + Vector2(-50, 0), 7, K.PAPER)
	draw_arc(c + Vector2(-50, 0), 7, PI * 0.5, PI * 1.5, 8, K.BLUE, 2.0)
	draw_circle(c + Vector2(50, 0), 7, K.PAPER)
	draw_arc(c + Vector2(50, 0), 7, -PI * 0.5, PI * 0.5, 8, K.BLUE, 2.0)
	# messy hair: a cap of spikes
	var hair := PackedVector2Array()
	for i in 11:
		var a := PI + i * PI / 10.0
		var r := 54.0 if i % 2 == 0 else 66.0
		hair.append(c + Vector2(cos(a) * r, sin(a) * r * 0.9 - 6))
	hair.append(c + Vector2(40, -18))
	hair.append(c + Vector2(-40, -18))
	K.two_ink(self, hair, K.INK, K.PINK)
	# face
	var ey := c + Vector2(0, 4)
	if m == "gasp":
		draw_circle(ey + Vector2(-17, 0), 7, K.PAPER)
		draw_arc(ey + Vector2(-17, 0), 7, 0, TAU, 14, K.INK, 2.0)
		draw_circle(ey + Vector2(17, 0), 7, K.PAPER)
		draw_arc(ey + Vector2(17, 0), 7, 0, TAU, 14, K.INK, 2.0)
		draw_circle(ey + Vector2(-17, 0), 2.5, K.INK)
		draw_circle(ey + Vector2(17, 0), 2.5, K.INK)
		draw_circle(c + Vector2(0, 28), 8, K.INK)
		# hands on cheeks
		draw_circle(c + Vector2(-40, 30), 12, K.PAPER)
		draw_arc(c + Vector2(-40, 30), 12, 0, TAU, 14, K.BLUE, 2.0)
		draw_circle(c + Vector2(40, 30), 12, K.PAPER)
		draw_arc(c + Vector2(40, 30), 12, 0, TAU, 14, K.BLUE, 2.0)
	elif m == "grin":
		draw_arc(ey + Vector2(-17, 2), 6, PI + 0.3, TAU - 0.3, 8, K.INK, 3.0)
		draw_arc(ey + Vector2(17, 2), 6, PI + 0.3, TAU - 0.3, 8, K.INK, 3.0)
		draw_colored_polygon(K.circle_pts(c + Vector2(0, 22), 16, 10, 12, 0.0, PI), K.INK)
	else:
		var look := Vector2(3, -1) if int(t * 0.5) % 2 == 0 else Vector2(-2, 0)
		draw_circle(ey + Vector2(-17, 0) + look, 5, K.INK)
		draw_circle(ey + Vector2(17, 0) + look, 5, K.INK)
		draw_arc(c + Vector2(4, 20), 11, 0.3, PI - 0.6, 10, K.INK, 3.0)
	# freckles
	for f in [Vector2(-26, 16), Vector2(-20, 20), Vector2(22, 18), Vector2(28, 14)]:
		draw_circle(c + f, 1.8, K.PINK)
	draw_string(main.font_hand, c + Vector2(64, -30), "Teo", HORIZONTAL_ALIGNMENT_LEFT, 120, main.fs(22), K.PINK)


func _franco() -> void:
	# Zio Franco, her brother: bald, big moustache, braces
	var c := Vector2(112, 612) + Vector2(0, sin(t * 1.5) * 1.5)
	var m := _gmood()
	var shirt := K.round_rect_pts(Rect2(c + Vector2(-92, 46), Vector2(184, 120)), 46)
	K.two_ink(self, shirt, K.PAPER, K.BLUE)
	K.outline(self, shirt, K.BLUE, 2.0)
	draw_line(c + Vector2(-42, 54), c + Vector2(-50, 120), K.PINK, 8.0)
	draw_line(c + Vector2(42, 54), c + Vector2(50, 120), K.PINK, 8.0)
	var head := K.circle_pts(c, 48, 52, 28)
	K.two_ink(self, head, K.PAPER, K.PINK)
	K.outline(self, head, K.BLUE, 2.0)
	# grey tufts above the ears, shiny top
	draw_circle(c + Vector2(-46, -6), 12, Color("d9d4e6"))
	draw_circle(c + Vector2(46, -6), 12, Color("d9d4e6"))
	draw_arc(c + Vector2(-14, -30), 12, PI * 1.1, PI * 1.6, 6, Color(K.PAPER, 0.9), 3.0)
	var ey := c + Vector2(0, -4)
	if m == "gasp":
		draw_circle(ey + Vector2(-17, 0), 6, K.INK)
		draw_circle(ey + Vector2(17, 0), 6, K.INK)
	elif m == "grin":
		draw_arc(ey + Vector2(-17, 2), 6, PI + 0.3, TAU - 0.3, 8, K.INK, 3.0)
		draw_arc(ey + Vector2(17, 2), 6, PI + 0.3, TAU - 0.3, 8, K.INK, 3.0)
	else:
		draw_line(ey + Vector2(-23, 0), ey + Vector2(-11, 1), K.INK, 3.0)  # half asleep
		draw_line(ey + Vector2(11, 1), ey + Vector2(23, 0), K.INK, 3.0)
	draw_line(ey + Vector2(-26, -14), ey + Vector2(-8, -12), K.INK, 4.0)
	draw_line(ey + Vector2(8, -12), ey + Vector2(26, -14), K.INK, 4.0)
	# the moustache
	var mo := PackedVector2Array([c + Vector2(-34, 22), c + Vector2(-16, 12), c + Vector2(0, 16), c + Vector2(16, 12), c + Vector2(34, 22), c + Vector2(16, 24), c + Vector2(0, 20), c + Vector2(-16, 24)])
	K.two_ink(self, mo, Color("d9d4e6"), K.BLUE)
	K.outline(self, mo, K.BLUE, 1.5)
	if m == "gasp":
		draw_circle(c + Vector2(0, 32), 6, K.INK)
	draw_string(main.font_hand, c + Vector2(64, -30), "Zio Franco", HORIZONTAL_ALIGNMENT_LEFT, 130, main.fs(20), K.PINK)


func _carla() -> void:
	# Zia Carla, the accountant: neat bob, red glasses, pencil behind the ear, ledger
	var c := Vector2(112, 612) + Vector2(0, sin(t * 1.4) * 1.5)
	var m := _gmood()
	var jacket := K.round_rect_pts(Rect2(c + Vector2(-90, 46), Vector2(180, 120)), 40)
	K.two_ink(self, jacket, K.PURPLE, K.PINK)
	K.outline(self, jacket, K.INK, 2.0)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-20, 46), c + Vector2(0, 80), c + Vector2(20, 46)]), K.PAPER)
	# bob
	var bob := K.round_rect_pts(Rect2(c + Vector2(-60, -60), Vector2(120, 100)), 40)
	K.two_ink(self, bob, K.INK, K.PINK)
	var head := K.circle_pts(c + Vector2(0, 4), 44, 48, 28)
	K.two_ink(self, head, K.PAPER, K.PINK)
	K.outline(self, head, K.BLUE, 2.0)
	draw_colored_polygon(K.circle_pts(c + Vector2(6, -34), 50, 18, 16, PI, TAU), K.INK)
	# pencil behind the ear
	draw_line(c + Vector2(40, -30), c + Vector2(64, 14), K.YELLOW, 6.0)
	draw_line(c + Vector2(62, 10), c + Vector2(66, 18), K.INK, 3.0)
	var ey := c + Vector2(0, 4)
	for sx in [-17.0, 17.0]:
		draw_rect(Rect2(ey + Vector2(sx - 12, -9), Vector2(24, 18)), Color("e0413a"), false, 3.0)
		if m == "gasp":
			draw_circle(ey + Vector2(sx, 0), 4.5, K.INK)
		elif m == "grin":
			draw_arc(ey + Vector2(sx, 3), 5, PI + 0.3, TAU - 0.3, 8, K.INK, 2.5)
		else:
			draw_circle(ey + Vector2(sx + 3, 2), 3.5, K.INK)  # looking down at the ledger
	draw_line(ey + Vector2(-5, -2), ey + Vector2(5, -2), Color("e0413a"), 2.5)
	if m == "gasp":
		draw_circle(c + Vector2(0, 30), 6, K.INK)
	elif m == "grin":
		draw_colored_polygon(K.circle_pts(c + Vector2(0, 26), 12, 7, 12, 0.0, PI), K.PINK)
	else:
		draw_line(c + Vector2(-8, 29), c + Vector2(8, 29), K.PINK, 4.0)
	# ledger
	var led := Rect2(c + Vector2(46, 56), Vector2(60, 70))
	draw_rect(led, K.BLUE)
	draw_rect(led.grow(-5), K.PAPER)
	for i in 5:
		draw_line(led.position + Vector2(10, 14 + i * 11), led.position + Vector2(50, 14 + i * 11), Color(K.INK, 0.5), 1.2)
	draw_line(led.position + Vector2(30, 8), led.position + Vector2(30, 64), Color(K.PINK, 0.8), 1.2)
	draw_string(main.font_hand, c + Vector2(64, -30), "Zia Carla", HORIZONTAL_ALIGNMENT_LEFT, 130, main.fs(20), K.PINK)


func _pia() -> void:
	# Signora Pia from next door, with her notepad, at the bottom-left corner
	var c := Vector2(112, 612) + Vector2(0, sin(t * 1.3) * 1.5)
	var m := _gmood()
	# coat
	var coat := K.round_rect_pts(Rect2(c + Vector2(-92, 46), Vector2(184, 120)), 46)
	K.two_ink(self, coat, K.BLUE, K.PINK)
	K.halftone_poly(self, coat, Color(K.INK, 0.5), 0.5, 6)
	K.outline(self, coat, K.INK, 2.0)
	# head and silver curls
	var head := K.circle_pts(c, 46, 50, 28)
	for i in 9:
		var a := PI * 0.95 + i * PI * 1.1 / 8.0
		draw_circle(c + Vector2(cos(a) * 48, sin(a) * 46 - 4), 16, Color("d9d4e6"))
		draw_arc(c + Vector2(cos(a) * 48, sin(a) * 46 - 4), 16, 0, TAU, 14, K.BLUE, 1.5)
	K.two_ink(self, head, K.PAPER, K.PINK)
	K.outline(self, head, K.BLUE, 2.0)
	# big earrings
	draw_circle(c + Vector2(-46, 24), 6, K.YELLOW)
	draw_circle(c + Vector2(46, 24), 6, K.YELLOW)
	# opera-glass spectacles on a chain
	var ey := c + Vector2(0, 2)
	for sx in [-17.0, 17.0]:
		draw_arc(ey + Vector2(sx, 0), 11, 0, TAU, 18, K.PURPLE, 3.0)
		if m == "gasp":
			draw_circle(ey + Vector2(sx, 0), 4.5, K.INK)
		elif m == "grin":
			draw_arc(ey + Vector2(sx, 3), 5, PI + 0.3, TAU - 0.3, 8, K.INK, 2.5)
		else:
			draw_line(ey + Vector2(sx - 5, 1), ey + Vector2(sx + 5, 1), K.INK, 3.0)  # narrowed, suspicious
	draw_line(ey + Vector2(-6, 0), ey + Vector2(6, 0), K.PURPLE, 2.5)
	draw_polyline(PackedVector2Array([ey + Vector2(-28, 2), ey + Vector2(-40, 40), ey + Vector2(-20, 60)]), K.YELLOW, 1.5, true)
	# lipstick mouth
	if m == "gasp":
		draw_circle(c + Vector2(0, 28), 7, K.PINK)
		draw_arc(c + Vector2(0, 28), 7, 0, TAU, 12, K.INK, 2.0)
	elif m == "grin":
		draw_colored_polygon(K.circle_pts(c + Vector2(0, 24), 13, 8, 12, 0.0, PI), K.PINK)
	else:
		draw_line(c + Vector2(-9, 27), c + Vector2(9, 25), K.PINK, 5.0)
	# the notepad she keeps the record in
	var pad := Rect2(c + Vector2(50, 50), Vector2(52, 64))
	draw_set_transform(pad.get_center(), -0.18, Vector2.ONE)
	var pr := Rect2(-pad.size * 0.5, pad.size)
	draw_rect(pr, K.PAPER)
	draw_rect(pr, K.BLUE, false, 2.0)
	for i in 4:
		draw_line(Vector2(-18, -16 + i * 11), Vector2(18 - (i % 2) * 10, -16 + i * 11), Color(K.INK, 0.6), 1.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_string(main.font_hand, c + Vector2(64, -30), "Signora Pia", HORIZONTAL_ALIGNMENT_LEFT, 130, main.fs(20), K.PINK)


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
	draw_multiline_string(body, Vector2(x, y), "Goal: she ends with %d to %d." % [int(ev.get("perfect_min", 61)), perfect_max], HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 30, mini(main.fs(15), 18), 2, K.INK)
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
	if not _hints_on() and ev.get("no_hints", false):
		draw_multiline_string(body, Vector2(x, y), "Candlelight only. No hints tonight: trust your memory.", HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 36, mini(main.fs(15), 18), 3, Color(K.INK, 0.7))
	if _hints_on() and hover >= 0 and _my_turn() and hover < g.hands[R.ME].size():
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
	elif _my_turn() and not ev.get("no_hints", false):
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
