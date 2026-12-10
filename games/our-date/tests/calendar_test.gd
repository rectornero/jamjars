extends SceneTree
## Resort calendar: every beat lands in a 30-evening leave, a missed beat comes the next evening, leaving a date
## brings it back, time unchained brings the calendar round again, every date has every line, the steps play on the
## real date screen, and the calendar page draws.
## Run: godot --headless --path . -s tests/calendar_test.gd
const Cal := preload("res://scripts/features/calendar.gd")
const CD := preload("res://scripts/features/calendar_data.gd")
const D := preload("res://scripts/data.gd")
const MOODS := ["neutral", "bright", "dozing", "flustered"]
var main
var f := 0
var bad := 0


func _initialize() -> void:
	preload("res://scripts/data.gd").ORDER = preload("res://scripts/data.gd").ORDER_ALL.duplicate()   # content checks cover every route, the hidden ones too
	main = load("res://main.tscn").instantiate()
	root.add_child(main)


func fail(msg: String) -> void:
	bad += 1
	print("FAIL: " + msg)


func check_steps(steps: Array, where: String) -> void:
	for st in steps:
		if not (st is Array) or st.is_empty():
			fail("%s: not a step %s" % [where, str(st)])
			continue
		match String(st[0]):
			"n", "y":
				if st.size() != 2 or String(st[1]).strip_edges() == "": fail("%s: bad %s step" % [where, st[0]])
			"s":
				if st.size() != 3 or not MOODS.has(st[1]): fail("%s: bad s step %s" % [where, str(st)])
			"c":
				for o in st[1]:
					if o.size() != 3 or int(o[1]) < 0 or int(o[1]) > 2: fail("%s: bad option %s" % [where, str(o)])
					check_steps(o[2], where + "/" + String(o[0]))
			_:
				fail("%s: unknown step %s" % [where, st[0]])
		if str(st).find("{who}") >= 0:
			fail("%s: unfilled {who}" % where)


func fresh() -> Dictionary:
	return {"evenings": 0, "leaves": 1, "hearts": {}, "step": {}, "ended": {}}


func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		run_logic()
		run_page()
		run_play()
		return false
	if f == 6:
		# the page drew a few frames without errors; Close frees it
		var page: Control = root.get_node_or_null("CalPage")
		if page == null: fail("page missing")
		else:
			for c in page.get_children():
				if c is Button and c.text == "Close": c.emit_signal("pressed")
		return false
	if f == 8:
		if root.get_node_or_null("CalPage") != null: fail("Close did not free the page")
		print("calendar_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
		return true
	return false


func run_logic() -> void:
	# 1. Data: 11 beats, 8 birthdays, inside the leave, distinct evenings, every date has every line.
	var days := {}
	var bdays := 0
	for b in CD.BEATS:
		if int(b.day) < 1 or int(b.day) > Cal.cycle_len(): fail("beat %s outside the leave" % b.key)
		if days.has(b.day): fail("two beats on day %d" % b.day)
		days[b.day] = true
		if b.kind == "birthday": bdays += 1
	if bdays != D.ORDER.size(): fail("birthdays %d, dates %d" % [bdays, D.ORDER.size()])
	for id in D.ORDER:
		for k in ["lantern", "storm", "springs", "own", "other"]:
			if not CD.WITH.has(id) or not CD.WITH[id].has(k): fail("no %s line for %s" % [k, id])
		if not CD.BIRTHDAY_SCENES.has(id): fail("no birthday scene for %s" % id)

	# 2. A whole leave, one evening at a time with whoever: every beat once, on its own evening.
	var s := fresh()
	var got: Array = []
	for ev in range(1, 31):
		var id: String = D.ORDER[ev % D.ORDER.size()]
		var b := Cal.beat(s)
		var q := Cal.wrap(s, id, [["n", "The evening itself."]])
		if not b.is_empty():
			if int(b.due) != ev: fail("%s due %d shown on %d" % [b.key, b.due, ev])
			got.append(b.key)
			check_steps(q, "%s with %s" % [b.key, id])
			for other in D.ORDER:
				check_steps(Cal.scene(s, b) + Cal.with_steps(s, b, other), "%s/%s" % [b.key, other])
			if q.size() < 3: fail("%s: too few steps" % b.key)
		elif q.size() != 1:
			fail("evening %d: steps added with no beat" % ev)
		s.evenings = ev
	if got.size() != CD.BEATS.size(): fail("leave saw %d of %d beats: %s" % [got.size(), CD.BEATS.size(), str(got)])
	print("whole leave: %d beats: %s" % [got.size(), ", ".join(got)])

	# 3. A game evening (no wrap) on a birthday: the birthday comes the next evening, marked late. Nothing missed.
	s = fresh()
	s.evenings = 2   # evening 3 is Aria's birthday
	if Cal.beat(s).get("key", "") != "bday_aria": fail("evening 3 is not Aria's birthday")
	s.evenings = 3   # evening 3 was a game together
	var late := Cal.beat(s)
	if late.get("key", "") != "bday_aria" or not late.get("late", false): fail("missed birthday did not come late: %s" % str(late))
	if not String(Cal.scene(s, late)[0][1]).contains("decided it's tonight"): fail("late beat has no late line")
	var bk := fresh()
	bk.evenings = 9   # a save that reaches the lantern night with three birthdays unplayed: tonight's beat first
	if Cal.beat(bk).get("key", "") != "lantern": fail("tonight's beat did not come before the backlog")
	Cal.wrap(bk, "aria", [])
	bk.evenings = 10
	if Cal.beat(bk).get("key", "") != "bday_aria": fail("backlog did not follow")

	# 4. Leave the date half-way: rollback, and the beat is due again.
	Cal.wrap(s, "wilhelm", [])
	if not Cal.seen(s, "bday_aria"): fail("wrap did not mark seen")
	Cal.rollback(s)
	if Cal.seen(s, "bday_aria") or Cal.beat(s).get("key", "") != "bday_aria": fail("rollback did not bring the beat back")
	Cal.wrap(s, "wilhelm", [])
	s.evenings = 4
	Cal.rollback(s)   # a later evening's leave never un-sees an earlier beat
	if not Cal.seen(s, "bday_aria"): fail("stale rollback un-saw a played beat")

	# 5. Own birthday vs someone else's.
	var ab := {"key": "bday_aria", "kind": "birthday", "who": "aria", "round": 0}
	if str(Cal.with_steps(s, ab, "aria")) != str(CD.WITH.aria.own): fail("aria's own birthday line")
	if not String(Cal.with_steps(s, ab, "wilhelm")[0][2]).begins_with("I made Aria a cake"): fail("wilhelm's line for aria's birthday: %s" % str(Cal.with_steps(s, ab, "wilhelm")))

	# 6. Time unchained: round two, birthdays are half-birthdays, all beats again; a new leave starts clean.
	s = fresh()
	s.unchained = true
	var round2: Array = []
	for ev in range(1, 61):
		var b := Cal.beat(s)
		Cal.wrap(s, "mara", [])
		if not b.is_empty() and ev > 30:
			round2.append(b.title)
			if int(b.round) != 1: fail("round two beat has round %d" % b.round)
		s.evenings = ev
	if round2.size() != CD.BEATS.size(): fail("unchained round two saw %d beats" % round2.size())
	if not round2.has("Mara's half-birthday"): fail("no half-birthday in round two: %s" % str(round2))
	print("unchained round two: %s" % ", ".join(round2))
	s.leaves = 2
	s.evenings = 2
	if Cal.beat(s).get("key", "") != "bday_aria": fail("new leave did not start the calendar over")
	Cal.wrap(s, "aria", [])
	for t in s.cal_seen:
		if not String(t).begins_with("2:"): fail("old leave tag kept: %s" % t)
	if Cal.button_label(fresh()) != "Calendar": fail("button label with no beat")
	var nt := fresh()
	nt.evenings = 2
	for st in Cal.wrap(nt, "aria", [], false):
		if st[0] == "c":
			for o in st[1]:
				if int(o[1]) != 0: fail("night beat choice gives hearts")


func run_page() -> void:
	var s := fresh()
	s.evenings = 11   # evening 12: Martin's birthday; earlier beats seen
	for b in CD.BEATS:
		if int(b.day) < 12: Cal._mark(s, {"key": b.key, "round": 0})
	if Cal.button_label(s) != "Calendar ♥" or not Cal.button_tooltip(s).begins_with("Tonight: Martin's birthday"): fail("label: " + Cal.button_label(s))
	var st := {}
	for e in Cal.entries(s): st[e.key] = e.status
	if st.get("lantern") != "seen" or st.get("bday_martin") != "tonight" or st.get("springs") != "soon": fail("entries: %s" % str(st))
	var page := Cal.make_page(s)
	page.name = "CalPage"
	root.add_child(page)


func run_play() -> void:
	# The steps play through the real date screen (main.gd with the v1.4 hooks): a lantern night with Clem.
	main.save.evenings = 9
	main.save.leaves = 1
	main.save.cal_seen = []
	main.save.hearts = {"clem": 4}
	main.save.step = {}
	main.save.ended = {}
	main._start_date("clem", "galley")
	main._queue = Cal.wrap(main.save, "clem", main._queue)
	var g := 0
	var lines := 0
	while main._box != null and g < 300:
		g += 1
		lines += 1
		var gp = live_gift_picker()   # v1.4: the pocket may open at the end of the evening; keep it
		if gp != null:
			gp.keep.emit_signal("pressed")
		elif main._waiting_choice:
			for b in main._choices.get_children():
				if not b.is_queued_for_deletion():
					b.emit_signal("pressed")
					break
		else:
			main._advance()
	if main._box != null: fail("date screen did not finish")
	if int(main.save.evenings) != 10: fail("evening not counted: %d" % main.save.evenings)
	if not Cal.seen(main.save, "lantern"): fail("lantern not seen after playing")
	print("played the lantern night with Clem: %d steps, %d hearts" % [lines, main.hearts("clem")])


## The gift picker (scripts/features/gifts.gd Picker) that is open now, or null. Freed ones linger until the frame ends.
func live_gift_picker():
	for c in main.root.get_children():
		if c.get("keep") is Button and c.has_signal("picked") and not c.is_queued_for_deletion():
			return c
	return null
