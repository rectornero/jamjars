extends SceneTree
## Breakfast with the whole crew (scripts/features/breakfast.gd), driven directly: no hooks in main.gd needed.
## Checks the pool (40+, no repeats), 4-8 lines, the crew noticing (last evening, nights, opportunities, endings),
## the double-booking farce (trigger, gap, +2 closeness only for who you sit beside, nothing taken), skip, and the screen.
const BF := preload("res://scripts/features/breakfast.gd")
const B := preload("res://scripts/features/breakfast_data.gd")
const D := preload("res://scripts/data.gd")
const N := preload("res://scripts/needs.gd")

var fails := 0


func ok(c: bool, msg: String) -> void:
	if not c:
		fails += 1
		print("FAIL ", msg)


func fresh() -> Dictionary:
	return {"name": "Pip", "hearts": {}, "step": {}, "ended": {}, "evenings": 0, "ending": {}, "found": {}, "leaves": 1, "seed": 4242}


func valid_who(w: String) -> bool:
	return w == "n" or D.CAST.has(w) or B.FRIENDS.has(w)


func check_lines(p: Dictionary, tag: String) -> void:
	var n: int = (p.lines as Array).size() + (2 if not (p.farce as Dictionary).is_empty() else 0)
	ok(n >= 4 and n <= 8, "%s: %d lines" % [tag, n])
	for l in p.lines:
		ok(valid_who(l[0]), "%s: speaker %s" % [tag, l[0]])
		ok(not str(l[1]).contains("{"), "%s: unfilled %s" % [tag, l[1]])
		ok(str(l[1]).strip_edges() != "", "%s: empty line" % tag)


func _initialize() -> void:
	preload("res://scripts/data.gd").ORDER = preload("res://scripts/data.gd").ORDER_ALL.duplicate()   # content checks cover every route, the hidden ones too
	# --- the pool ---
	ok(B.BEATS.size() >= 40, "pool has %d beats" % B.BEATS.size())
	var ids := {}
	for bt in B.BEATS:
		ok(not ids.has(bt.id), "duplicate beat id " + bt.id)
		ids[bt.id] = true
		ok((bt.lines as Array).size() >= 2 and (bt.lines as Array).size() <= 4, "beat %s length" % bt.id)
		for l in bt.lines:
			ok(valid_who(l[0]), "beat %s speaker %s" % [bt.id, l[0]])
	for id in D.ORDER:
		var tables := {"CAUGHT": B.CAUGHT, "MORNING": B.MORNING, "READY_REPLY": B.READY_REPLY, "CLAIM": B.CLAIM, "CHOSEN": B.CHOSEN, "GRACIOUS": B.GRACIOUS}
		for t in tables:
			ok((tables[t] as Dictionary).has(id), "%s lacks %s" % [t, id])
	# every one of the 12 at the table speaks in the pool
	var speakers := {}
	for bt in B.BEATS:
		for l in bt.lines:
			speakers[l[0]] = true
	for id in B.SEATING:
		ok(speakers.has(id), "%s never speaks in the pool" % id)
	ok(B.SEATING.size() == D.ORDER.size() + B.FRIEND_ORDER.size(), "everyone has a seat")

	# --- day one, due once per day ---
	var s := fresh()
	ok(BF.due(s), "due on day one")
	var p: Dictionary = BF.plan(s)
	ok(p.gossip == "first" and p.lines[0][1] == B.FIRST_OPENER, "first breakfast")
	ok(str(p.lines).contains("Pip"), "player name filled in")
	check_lines(p, "day1")
	BF.apply(s, p)
	ok(not BF.due(s), "not due again the same day")

	# --- every beat once before any repeats ---
	s = fresh()
	var seen_beats: Array = []
	for d in B.BEATS.size() + 2:
		s.evenings = d
		var pp: Dictionary = BF.plan(s)
		check_lines(pp, "day%d" % (d + 1))
		if d < B.BEATS.size():
			ok(not seen_beats.has(pp.beat), "beat %s repeated on day %d" % [pp.beat, d + 1])
		else:
			ok(pp.beat != seen_beats[seen_beats.size() - 1], "pool restart repeats the last beat")
		seen_beats.append(pp.beat)
		BF.apply(s, pp)
	ok(int(s.breakfast_count) == B.BEATS.size() + 2, "count")

	# --- the crew notices: last evening ---
	s = fresh()
	s.evenings = 4
	BF.note_evening(s, "wilhelm", "route")
	var g: Dictionary = BF.gossip(s)
	ok(g.kind == "last_date" and g.subject == "wilhelm", "last date gossip %s" % g)
	ok(g.lines[0][0] != "wilhelm" and str(g.lines[0][1]).contains("Wilhelm") and g.lines[1][0] == "wilhelm", "last date lines %s" % [g.lines])
	BF.note_evening(s, "clem", "night")
	ok(BF.gossip(s).kind == "last_night", "night gossip")
	ok(B.MORNING.clem.has(BF.gossip(s).lines[1][1]), "morning-after reply in her voice")
	BF.note_evening(s, "aria", "route", "stay")
	ok(BF.gossip(s).kind == "last_night", "finale stay counts as a night")
	BF.note_evening(s, "mara", "game")
	ok(BF.gossip(s).kind == "last_game", "game gossip")
	for k in ["help", "rest", "declined"]:
		BF.note_evening(s, "delia", k)
		ok(BF.gossip(s).kind == "last_" + k, "%s gossip" % k)
	# a stale record (an earlier evening) isn't gossiped about as "last night"
	s.evenings = 5
	ok(not str(BF.gossip(s).kind).begins_with("last_"), "stale last evening ignored")
	# every speaker in every LAST list, for every subject, is never the subject
	for kind in B.LAST:
		for id in D.ORDER:
			for r in 12:
				ok(BF._pick(B.LAST[kind], id, r)[0] != id, "self-gossip %s %s" % [kind, id])

	# --- a ready opportunity ---
	s = fresh()
	s.evenings = 2   # day 3: odd, so it beats last evening's gossip
	s["opps"] = {"martin": 1}
	BF.note_evening(s, "aria", "route")
	g = BF.gossip(s)
	ok(g.kind == "ready" and g.subject == "martin", "ready gossip %s" % g)
	s.evenings = 3
	BF.note_evening(s, "aria", "route")
	ok(BF.gossip(s).kind == "last_date", "even day: last evening first")

	# --- endings reached ---
	s = fresh()
	s.evenings = 9
	s.ending = {"matilda": "door"}
	BF.note_evening(s, "aria", "route")
	g = BF.gossip(s)
	ok(g.kind == "ending_door" and g.subject == "matilda", "ending gossip %s" % g)
	BF.apply(s, BF.plan(s))
	s.evenings = 10
	BF.note_evening(s, "aria", "route")
	ok(BF.gossip(s).kind == "last_date", "an ending is gossiped about once")
	s.ending["charlotte"] = "story_rest"
	ok(BF.gossip(s).kind == "ending_story", "story ending")

	# --- running nights and teasing ---
	s = fresh()
	s.evenings = 5   # day 6
	s["nights"] = {"aria": 2, "mara": 1}
	g = BF.gossip(s)
	ok(g.kind == "running", "running nights %s" % g)
	s.evenings = 6
	ok(BF.gossip(s).kind == "tease", "tease when nothing's new")

	# --- the double-booking farce ---
	s = fresh()
	s.evenings = 6
	ok(BF.farce(s).is_empty(), "no farce without a trigger")
	s["opps"] = {"wilhelm": 1}
	ok(BF.farce(s).is_empty(), "one opportunity is not a farce")
	s.opps["delia"] = 1
	var fz: Dictionary = BF.farce(s)
	ok(fz.get("a", "") == "wilhelm" and fz.get("b", "") == "delia" and fz.why == "opps", "farce on two opportunities %s" % fz)
	p = BF.plan(s)
	ok(not (p.farce as Dictionary).is_empty() and p.beat == "", "farce plan")
	check_lines(p, "farce")
	var close_before := {}
	N.get_needs(s, "wilhelm"); N.get_needs(s, "delia"); N.get_needs(s, "aria")
	for id in ["wilhelm", "delia", "aria"]:
		close_before[id] = int(s.needs[id].closeness)
	var tail: Array = BF.after_choice(s, p, "delia")
	ok(tail.size() == 2 and tail[0][0] == "delia" and tail[1][0] == "wilhelm", "chosen then gracious")
	ok(B.GRACIOUS.wilhelm.has(tail[1][1]), "gracious line in his voice")
	BF.apply(s, p, "delia")
	ok(int(s.needs.delia.closeness) == close_before.delia + BF.SEAT_BONUS, "+2 for who you sit beside")
	ok(int(s.needs.wilhelm.closeness) == close_before.wilhelm, "the other loses nothing")
	ok(int(s.needs.aria.closeness) == close_before.aria, "nobody else changes")
	ok(int(s.opps.wilhelm) == 1 and int(s.opps.delia) == 1, "opportunities untouched")
	ok(s.breakfast_beside == "delia", "beside saved")
	s.evenings = 7
	ok(BF.farce(s).is_empty(), "farce gap")
	s.evenings = 9
	ok(not BF.farce(s).is_empty(), "farce again after the gap")
	# closeness trigger, and a different pair preferred over the last one
	s = fresh()
	s.evenings = 3
	s["opps"] = {"wilhelm": 1, "delia": 1}
	s["breakfast_farce_pair"] = "wilhelm+delia"
	s["needs"] = {"aria": {"closeness": 85}, "mara": {"closeness": 80}}
	fz = BF.farce(s)
	ok(fz.get("pair", "") == "aria+mara" and fz.why == "close", "closeness farce, new pair %s" % fz)
	# skipping a farce: no reward, still recorded
	p = BF.plan(s)
	var cb := int(N.get_needs(s, "aria").closeness)
	BF.apply(s, p, "")
	ok(int(s.needs.aria.closeness) == cb, "skip gives nothing and takes nothing")
	ok(not BF.due(s), "skip still counts as today's breakfast")

	_screen.call_deferred()


func _screen() -> void:
	await process_frame
	var s := fresh()
	s.evenings = 6
	s["opps"] = {"martin": 1, "clem": 1}
	var scr: Control = BF.make(s, {"text_scale": 1.25, "reduced": true})
	var got := {"fin": 0, "chose": ""}
	scr.finished.connect(func(): got.fin += 1)
	scr.chose.connect(func(id): got.chose = id)
	root.add_child(scr)
	await process_frame
	ok(scr.lines_shown() == 1, "first line shows at once")
	var guard := 0
	while not scr._queue.is_empty() and guard < 20:
		scr._show_next()
		guard += 1
	ok(scr.lines_shown() == (scr.plan_d.lines as Array).size(), "all lines shown")
	var sit_btns: Array = []
	for b in scr._btns.get_children():
		if b is Button and not b.is_queued_for_deletion() and b.text.begins_with("Sit beside"):
			sit_btns.append(b)
	ok(sit_btns.size() == 2, "two seats to pick")
	var cm := int(N.get_needs(s, "martin").closeness)
	scr._choose("martin")
	ok(got.chose == "martin", "chose signal")
	while not scr._queue.is_empty():
		scr._show_next()
	scr._finish()
	ok(got.fin == 1, "finished signal")
	ok(int(s.needs.martin.closeness) == cm + 2, "screen applies the seat bonus")
	ok(not BF.due(s), "screen marks the day")
	scr._finish()
	ok(got.fin == 1, "finish only once")
	scr.queue_free()
	# skip straight away on an ordinary day
	s = fresh()
	s.evenings = 2
	BF.note_evening(s, "matilda", "help")
	s.evenings = 3
	BF.note_evening(s, "matilda", "help")
	var scr2: Control = BF.make(s)
	root.add_child(scr2)
	await process_frame
	scr2.finished.connect(func(): got.fin += 1)
	scr2._finish()
	ok(got.fin == 2 and not BF.due(s) and (s.breakfast_seen as Array).size() == 1, "skip at once")
	scr2.queue_free()

	print("breakfast_test: ", "PASS" if fails == 0 else "FAIL %d" % fails)
	quit(fails)
