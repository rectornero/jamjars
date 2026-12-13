extends SceneTree
## A whole shore leave through main.gd with the v1.4 features on: breakfast every morning, dates, help, rest,
## nights, games, gifts given and kept, calendar beats, clues, callbacks, milestones, then the last night, the shelf's
## log pages and a new shore leave. The save goes through JSON every evening, like the real save file.
## v1.5: late calls (picked up or left to ring), notes under the door, the pocket slate (replies), glimpses (joined or
## left), questions they ask, photos they send, and the shelf's Notes and Voicemails pages.
## Run: XDG_DATA_HOME=/tmp/xdg godot --headless --path . -s tests/leave_sim_test.gd   (exit 0 = PASS)
const PhoneScript := preload("res://scripts/phone/phone.gd")
const D := preload("res://scripts/data.gd")
const N := preload("res://scripts/needs.gd")
const LN := preload("res://scripts/last_night.gd")
const BF := preload("res://scripts/features/breakfast.gd")
const CD := preload("res://scripts/features/crew_days.gd")
const Gifts := preload("res://scripts/features/gifts.gd")
const Mysteries := preload("res://scripts/features/mysteries.gd")
const Calendar := preload("res://scripts/features/calendar.gd")
const Album := preload("res://scripts/features/album.gd")
const Diary := preload("res://scripts/warm/diary.gd")
const Calls := preload("res://scripts/features/calls.gd")
const PhoneCall := preload("res://scripts/phone/phone_call.gd")   # late calls ring on the upright phone
const Notes := preload("res://scripts/features/notes.gd")
const Pocket := preload("res://scripts/features/pocket.gd")
const Glimpses := preload("res://scripts/features/glimpses.gd")
const Asks := preload("res://scripts/features/asks.gd")
const Photos := preload("res://scripts/features/photos.gd")

var main
var f := 0
var fails := 0
var pick := 0
var gifts_given := 0
var breakfasts := 0
var kinds := {}
var v15 := {"call_up": 0, "call_rang": 0, "note": 0, "slate": 0, "reply": 0, "glimpse_join": 0, "glimpse_left": 0}


func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("FAIL ", what)


func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)


func live(pred: Callable):
	for c in main.root.get_children():
		if not c.is_queued_for_deletion() and pred.call(c):
			return c
	return null


func _is_picker(c) -> bool:
	return c.get("keep") is Button and c.has_signal("picked")


## Plays whatever is on screen until nothing waits for input. Returns the number of steps taken.
func drive(limit := 600) -> int:
	var g := 0
	while g < limit:
		g += 1
		var pk = live(_is_picker)
		if pk != null:
			if pick % 2 == 0 and not pk.buttons.is_empty():
				pk.buttons[0].emit_signal("pressed")
				gifts_given += 1
			else:
				pk.keep.emit_signal("pressed")
			pick += 1
			continue
		var dy = live(func(c): return c.get_script() == Diary and not c._done)
		if dy != null:
			dy._close()
			continue
		var fin = live(func(c): return c.has_method("_finish") and c.get("_done") == false and c.get_script() != BF)
		if fin != null:
			fin._finish()
			continue
		if main._waiting_choice:
			var bs: Array = main._choices.get_children().filter(func(b): return not b.is_queued_for_deletion())
			if bs.is_empty():
				ok(false, "waiting for a choice with no choices (evening %d)" % int(main.save.evenings))
				return g
			pick += 1
			bs[pick % bs.size()].emit_signal("pressed")
			continue
		if main._box == null:
			return g
		main._advance()
	ok(false, "drive hit its limit (evening %d)" % int(main.save.evenings))
	return g


func breakfast() -> void:
	var bf = live(func(c): return c.get_script() == BF)
	if bf == null:
		return
	breakfasts += 1
	while not bf._queue.is_empty():
		bf._show_next()
	if not (bf.plan_d.farce as Dictionary).is_empty():
		bf._choose(bf.plan_d.farce.a)
		while not bf._queue.is_empty():
			bf._show_next()
	bf._finish()


## Every fourth day, after breakfast: the crew day (join, team up with one of the four in turn, or skip one in four).
var crew_days := 0
func crew_day() -> void:
	var cd = live(func(c): return c.get_script() == CD)
	if cd == null:
		return
	crew_days += 1
	if crew_days % 4 == 0:
		cd._skip()
		return
	cd._join()
	while not cd._queue.is_empty():
		cd._show_next()
	cd._choose(CD.FOUR[crew_days % 4])
	while not cd._queue.is_empty():
		cd._show_next()
	cd._finish()


## One game: the afternoon on the ship (place_root), one visit and then on to the evening.
func afternoon() -> void:
	var pr = live(func(c): return c.get_script() != null and str(c.get_script().resource_path).ends_with("place_root.gd"))
	if pr == null:
		return
	pr._end_afternoon()


## The night and the morning before breakfast: a late call (pick up and talk it through, or let it ring), then a note
## under the door. Each one reopens the picker, as main.gd does.
func morning() -> void:
	for guard in 6:
		var cl = live(func(c): return (c.get_script() == Calls or c.get_script() == PhoneCall) and not c._done)
		if cl != null:
			if (v15.call_up + v15.call_rang) % 2 == 0:
				cl.pick_up()
				var n := 0
				while cl.state != "end" and n < 60:
					n += 1
					if cl.state in ["ask", "ask2"]:
						cl.choose(n % 2)
					else:
						cl.next_line()
				ok(cl.state == "end", "the call ends")
				v15.call_up += 1
			else:
				cl.let_ring()
				v15.call_rang += 1
			cl._close()
			continue
		var nt = live(func(c): return c.get_script() == Notes and not c._done)
		if nt != null:
			v15.note += 1
			nt._finish()
			continue
		return


## On the date picker, before asking someone out: read the slate (answer what waits), then look at a glimpse.
func picker_extras(ev: int) -> void:
	var slate = null
	for b in main.root.find_children("*", "Button", true, false):
		if not b.is_queued_for_deletion() and String(b.tooltip_text).begins_with("Messages between evenings"):
			slate = b
	ok((slate != null) == Pocket.has_any(main.save), "the slate shows when something arrived (evening %d)" % ev)
	if slate != null and ev % 3 != 2:
		slate.emit_signal("pressed")
		var ps = live(func(c): return c.get_script() == PhoneScript)   # 9 Dec: the slate became the phone
		ok(ps != null, "the phone opens")
		if ps != null:
			v15.slate += 1
			var inbox: Array = main.save.pocket_chat.inbox
			for i in inbox.size():
				if inbox[i].t == "dm" and int(inbox[i].get("pick", -1)) < 0:
					Pocket.reply(main.save, i, i % 2)
					v15.reply += 1
				elif inbox[i].t == "chat":
					var n := 0
					while not bool(inbox[i].done) and n < 60:
						n += 1
						if Pocket.chat_pop(main.save, i) == null:
							var o := Pocket.chat_opts(main.save, i)
							if o.is_empty():
								break
							Pocket.chat_reply(main.save, i, i % o.size())
							v15.reply += 1
			ps.close()
			ok(main.root.get_window().content_scale_size == Vector2i(1280, 720), "the phone turns the game back to landscape")
	var chips: Array = main.root.find_children("Glimpse_*", "Button", true, false).filter(func(b): return not b.is_queued_for_deletion())
	if not chips.is_empty():
		chips[0].emit_signal("pressed")
		var gv = live(func(c): return c.get_script() == Glimpses and not c._done)
		ok(gv != null, "a glimpse opens")
		if gv != null:
			if ev % 2 == 0:
				gv._join()
				var n := 0
				while not gv._queue.is_empty() and n < 40:
					n += 1
					gv._next()
				v15.glimpse_join += 1
			else:
				gv._leave()
				v15.glimpse_left += 1
			gv._finish()


func roundtrip() -> void:
	main.save = JSON.parse_string(JSON.stringify(main.save))


func _process(_d: float) -> bool:
	f += 1
	if f != 3:
		return false
	main.save = {"name": "Tester", "hearts": {}, "step": {}, "ended": {}, "evenings": 0, "dates": 0, "tones": {}, "ending": {}, "found": {}, "mg": {}, "leaves": 1, "unchained": false, "leave_found": [], "seed": 7}
	var order: Array = D.ORDER
	for ev in LN.LEAVE_NIGHTS:
		roundtrip()
		main._pick_date()
		morning()
		ok(BF.due(main.save) == (live(func(c): return c.get_script() == BF) != null), "breakfast shows when due")
		breakfast()
		ok(not BF.due(main.save), "breakfast done for the day %d" % ev)
		ok(CD.crew_due(main.save) == (live(func(c): return c.get_script() == CD) != null), "crew day shows when due (day %d)" % ev)
		crew_day()
		ok(not CD.crew_due(main.save), "crew day done (day %d)" % ev)
		afternoon()
		ok(Calls.due(main.save) == "" and Notes.morning(main.save).is_empty(), "no call or note after breakfast (day %d)" % ev)
		picker_extras(ev)
		var id: String = order[ev % order.size()]
		var kind := "date"
		if ev in [9, 17, 25]:   # look after them well enough that a night opens up (as tests/night_test.gd does)
			main.save.hearts[id] = maxi(main.hearts(id), 9)
			var nd: Dictionary = N.get_needs(main.save, id)
			for k in nd:
				nd[k] = 80
			N.evening(main.save, id, "rest")
		if N.gate(id, main.save).open and N.nights(main.save, id) < N.STORY_NIGHTS:
			kind = "night"
		elif ev % 7 == 5 and main.MINI.has(id) and int(main.save.mg.get(id, -1)) != main.step(id):
			kind = "game"
		elif ev % 4 == 1:
			kind = "help"
		elif ev % 4 == 3:
			kind = "rest"
		kinds[kind] = int(kinds.get(kind, 0)) + 1
		var before := int(main.save.evenings)
		match kind:
			"date": main._start_date(id, D.CAST[id].fav)
			"night": main._start_night(id)
			"help", "rest": main._start_care(id, kind)
			"game":
				main._minigame(id)
				var g = live(func(c): return c.has_signal("finished") and c.get("who_name") != null)
				ok(g != null, "minigame on screen")
				if g:
					g.finished.emit(2)
		drive()
		ok(int(main.save.evenings) == before + 1, "evening %d counted (%s with %s)" % [ev + 1, kind, id])
	roundtrip()
	main._pick_date()
	main._last_night()
	drive()
	ok((main.save.get("leave_found", []) as Array).size() == 1, "last night found a shore leave ending")
	# the shelf and its log pages
	main._shelf()
	var names: Array = []
	for b in main.root.find_children("*", "Button", true, false):
		names.append(b.text)
	for want in ["Clues", "What they like", "Calendar"]:
		ok(names.has(want), "shelf has " + want)
	ok(names.any(func(t): return String(t).begins_with("Moments album (")), "shelf has the album")
	main._clues()
	main._shelf()
	main._gift_page()
	main._shelf()
	main._album()
	main._shelf()
	for want in ["Notes (", "Voicemails ("]:
		ok(main.root.find_children("*", "Button", true, false).any(func(b): return String(b.text).begins_with(want)), "shelf has " + want)
	main._notes()
	main._shelf()
	for b in main.root.find_children("*", "Button", true, false):
		if String(b.text).begins_with("Voicemails (") and not b.is_queued_for_deletion():
			b.emit_signal("pressed")
	var vp = live(func(c): return c.has_signal("closed") and c.has_method("_close"))
	ok(vp != null, "voicemail page opens")
	if vp != null:
		vp._close()
	main.root.add_child(Calendar.make_page(main.save))
	var cal_seen: int = (main.save.get("cal_seen", []) as Array).size()
	var clues := 0
	for k in order:
		clues += Mysteries.clues_found(main.save, k)
	print("leave_sim: %d evenings %s, %d breakfasts, %d gifts given, %d calendar beats, %d clues, %d album moments, %d log lines" % [int(main.save.evenings), str(kinds), breakfasts, gifts_given, cal_seen, clues, Album.moments(main.save).size(), (main.save.get("log", []) as Array).size()])
	ok(breakfasts >= LN.LEAVE_NIGHTS, "a breakfast every day")
	ok(crew_days == 7, "seven crew days in a leave (%d)" % crew_days)
	ok(cal_seen >= 5, "calendar beats played")
	ok(clues >= 1, "clues found")
	ok(Album.moments(main.save).size() >= 5, "album moments")
	ok(int(kinds.get("night", 0)) >= 2, "nights together played")
	var asked := 0
	var photos := 0
	for k in order:
		asked += Asks.answered(main.save, k)
		photos += (Photos.sent(main.save, k) as Array).size()
	print("leave_sim v1.5: %s, %d questions answered, %d photos, %d notes kept, %d voicemails" % [str(v15), asked, photos, Notes.kept(main.save).size(), Calls.voicemails(main.save).size()])
	ok(v15.call_up >= 1 and v15.call_rang >= 1, "calls picked up and left to ring")
	ok(Calls.voicemails(main.save).size() == v15.call_rang, "a voicemail for every call left to ring")
	ok(v15.note >= 1 and Notes.kept(main.save).size() == v15.note, "notes under the door, all kept")
	ok(v15.slate >= 1 and v15.reply >= 1, "the slate read and answered")
	ok(v15.glimpse_join >= 1 and v15.glimpse_left >= 1, "glimpses joined and left")
	ok(asked >= 1, "questions answered")
	ok(photos >= 1, "photos sent")
	# a new shore leave starts with a welcome breakfast
	main._new_leave_armed = true
	main._new_leave()
	ok(int(main.save.leaves) == 2 and int(main.save.evenings) == 0, "new shore leave")
	morning()
	ok(live(func(c): return c.get_script() == BF) != null, "new leave opens with breakfast")
	breakfast()
	print("leave_sim_test: ", "PASS" if fails == 0 else "FAIL %d" % fails)
	quit(fails)
	return true
