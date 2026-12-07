extends SceneTree
const D := preload("res://scripts/data.gd")
const C := preload("res://scripts/cards.gd")
const Sortie := preload("res://scripts/sortie.gd")

func _initialize() -> void:
	_run.call_deferred()

func mk(ship := "contrary", pilot := "nero", gear := [], stage := 0, bot := false, seed_v := 7):
	var s = Sortie.new()
	s.setup({"ship": ship, "pilot": pilot, "gear": gear, "stage": stage, "font": ThemeDB.fallback_font, "bot": bot, "seed": seed_v})
	root.add_child(s)
	if s.stage.is_empty(): s._ready()
	s.set_process(false)
	return s

func key(s, k):
	var e := InputEventKey.new(); e.keycode = k; e.physical_keycode = k; e.pressed = true
	s._unhandled_input(e)
func pad(s, b):
	var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = true
	s._unhandled_input(e)
func click(s, p):
	var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = true; e.position = p
	s._unhandled_input(e)

func trigger(s):
	s.kills = s.next_pick
	s._process(1.0 / 60.0)

func _run() -> void:
	# ---- 1 trigger + input
	print("== 1 TRIGGER")
	var s = mk()
	print("next_pick initial ", s.next_pick)
	s.kills = 7; s._process(1.0/60.0); print("at 7 kills picking=", s.picking)
	s.kills = 8; s._process(1.0/60.0); print("at 8 kills picking=", s.picking, " offer=", s.offer)
	var t0 = s.t
	for i in 30: s._process(1.0/60.0)
	print("paused while picking: t advanced ", s.t - t0)
	var gaps := [8]
	var prev = 8
	key(s, KEY_1); print("KEY_1 took ", s.pw, " picking=", s.picking, " next_pick=", s.next_pick)
	for i in 5:
		gaps.append(s.next_pick - prev); prev = s.next_pick
		trigger(s); key(s, KEY_1)
	print("gaps between picks (kills): ", gaps)
	# distinct offers
	var bad := 0
	var rng := RandomNumberGenerator.new(); rng.seed = 1
	for i in 5000:
		var o = C.offer({}, "straight", "contrary", "nero", [], rng)
		var u := {}
		for x in o: u[x] = 1
		if o.size() != 3 or u.size() != 3: bad += 1
	print("offers not 3 distinct: ", bad, "/5000")
	# input methods
	for meth in ["1", "2", "3", "arrows+enter", "pad_a", "click1", "click2", "pad_right_a"]:
		var s2 = mk()
		trigger(s2)
		var o = s2.offer.duplicate()
		match meth:
			"1": key(s2, KEY_1)
			"2": key(s2, KEY_2)
			"3": key(s2, KEY_3)
			"arrows+enter":
				key(s2, KEY_RIGHT); key(s2, KEY_RIGHT); key(s2, KEY_LEFT); key(s2, KEY_ENTER)
			"pad_a": pad(s2, JOY_BUTTON_A)
			"pad_right_a": pad(s2, JOY_BUTTON_DPAD_RIGHT); pad(s2, JOY_BUTTON_A)
			"click1", "click2":
				s2.queue_redraw(); await process_frame; await process_frame
				var idx = 0 if meth == "click1" else 1
				print("  card_rects ", s2.card_rects.size(), " reroll_rect ", s2.reroll_rect)
				if s2.card_rects.size() > idx: click(s2, s2.card_rects[idx].get_center())
		print("input %-12s offer=%s took=%s picking=%s" % [meth, o, s2.pw.keys(), s2.picking])
		s2.queue_free()
	# ---- 5 redraw
	print("== 5 REDRAW")
	for pl in ["nero", "laura"]:
		for how in ["R", "padY", "button"]:
			var s3 = mk("contrary", pl)
			trigger(s3)
			var log := []
			for k in 3:
				var before = s3.offer.duplicate()
				match how:
					"R": key(s3, KEY_R)
					"padY": pad(s3, JOY_BUTTON_Y)
					"button":
						s3.queue_redraw(); await process_frame; await process_frame
						click(s3, s3.reroll_rect.get_center())
				log.append("%s->%s" % [before != s3.offer, s3.rerolls])
			# next pick in same sortie: rerolls should not refill
			key(s3, KEY_1); trigger(s3)
			var b2 = s3.offer.duplicate(); key(s3, KEY_R)
			print("redraw pilot=%s via %s: changed->left %s ; still picking=%s ; 2nd pick changed=%s" % [pl, how, log, s3.picking, b2 != s3.offer])
			s3.queue_free()
	# reroll identical-offer rate
	var same := 0
	for i in 500:
		var s4 = mk("contrary", "nero", [], 0, false, 100 + i)
		trigger(s4); var o1 = s4.offer.duplicate(); key(s4, KEY_R)
		var ov := 0
		for x in s4.offer: if o1.has(x): ov += 1
		if ov == 3: same += 1
		s4.free()
	print("redraw gave the very same 3 cards: ", same, "/500")
	# ---- 4 HP scaling
	print("== 4 HP")
	for p in [0, 1, 3, 5]:
		var s5 = mk("contrary", "nero", [], 0)
		s5.picks = p
		var f = s5._foe("moth", Vector2(900, 300))
		s5._spawn_boss()
		var b = s5.foes.filter(func(x): return x.boss)[0]
		print("picks=%d moth hp=%.3f boss hp=%.3f" % [p, f.hp, b.hp])
		s5.queue_free()
	print("ALLDONE")
	quit()
