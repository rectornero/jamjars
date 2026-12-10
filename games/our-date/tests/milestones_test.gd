extends SceneTree
## Milestones: 24 scenes (8 dates x kiss, tiff, anniversary) of 6-12 steps; each triggers naturally and once,
## waits for calendar beats and finales, skips friends endings and nights, rolls back when a date is left,
## starts over with a new shore leave, calls the album hook, and plays through the real date screen.
## Run: godot --headless --path . -s tests/milestones_test.gd
const Ms := preload("res://scripts/features/milestones.gd")
const MD := preload("res://scripts/features/milestones_data.gd")
const Cal := preload("res://scripts/features/calendar.gd")
const CD := preload("res://scripts/features/calendar_data.gd")
const D := preload("res://scripts/data.gd")
const MOODS := ["neutral", "bright", "dozing", "flustered"]
var main
var f := 0
var bad := 0


## Stand-in album: Milestones calls this when album_path points here.
static func add(save: Dictionary, id: String, key: String, title := "", evening := -1) -> bool:
	var a: Array = save.get("test_album", [])
	a.append("%s:%s:%s:%d" % [id, key, title, evening])
	save["test_album"] = a
	return true


func _initialize() -> void:
	preload("res://scripts/data.gd").ORDER = preload("res://scripts/data.gd").ORDER_ALL.duplicate()   # content checks cover every route, the hidden ones too
	main = load("res://main.tscn").instantiate()
	root.add_child(main)


func fail(msg: String) -> void:
	bad += 1
	print("FAIL: " + msg)


func check_steps(steps: Array, where: String) -> void:
	for st in steps:
		match String(st[0]):
			"n", "y":
				if st.size() != 2 or String(st[1]).strip_edges() == "": fail("%s: bad %s step" % [where, st[0]])
			"s":
				if st.size() != 3 or not MOODS.has(st[1]): fail("%s: bad s step %s" % [where, str(st)])
			"c":
				if st[1].size() < 2: fail("%s: a choice with one option" % where)
				for o in st[1]:
					if o.size() != 3 or int(o[1]) < 0 or int(o[1]) > 2: fail("%s: bad option %s" % [where, str(o)])
					check_steps(o[2], where + "/" + String(o[0]))
			_:
				fail("%s: unknown step %s" % [where, st[0]])


## A save with every calendar beat of this leave already played, so beats don't defer milestones.
func quiet_save() -> Dictionary:
	var s := {"evenings": 0, "leaves": 1, "hearts": {}, "step": {}, "ended": {}}
	for rnd in 2:
		for b in CD.BEATS:
			Cal._mark(s, {"key": b.key, "round": rnd})
	return s


func _process(_d: float) -> bool:
	f += 1
	if f != 3:
		return false
	run_data()
	run_logic()
	run_play()
	print("milestones_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	return true


func run_data() -> void:
	var n := 0
	for id in D.ORDER:
		if not MD.SCENES.has(id):
			fail("no milestones for %s" % id)
			continue
		for k in MD.KEYS:
			var sc: Dictionary = MD.SCENES[id].get(k, {})
			var steps: Array = sc.get("steps", [])
			if String(sc.get("title", "")) == "": fail("%s %s: no title" % [id, k])
			if steps.size() < 6 or steps.size() > 12: fail("%s %s: %d steps (want 6-12)" % [id, k, steps.size()])
			check_steps(steps, "%s %s" % [id, k])
			n += 1
	if n != 24: fail("%d milestone scenes, want 24" % n)
	print("scenes: %d" % n)


func run_logic() -> void:
	Ms.album_path = "res://tests/milestones_test.gd"
	var s := quiet_save()
	var id := "wilhelm"
	s.step[id] = 1   # past the first date, the next one isn't a finale
	# evening 1: a date, 5 hearts: nothing yet, but the first date is noted
	s.hearts[id] = 5
	if not Ms.check(s, id, "date").is_empty(): fail("kiss below KISS_HEARTS")
	if int(s.ms_first.get(id, -1)) != 1: fail("first date not noted")
	s.evenings = 1
	# evening 2: 6 hearts, but a help evening: a kiss only comes on a date
	s.hearts[id] = 6
	if not Ms.check(s, id, "help").is_empty(): fail("kiss on a help evening")
	# a night never brings a milestone
	if not Ms.check(s, id, "night").is_empty(): fail("milestone on a night")
	var k := Ms.check(s, id, "date")
	if k.get("key", "") != "kiss": fail("no kiss at 6 hearts on a date: %s" % str(k))
	if (k.get("steps", []) as Array).size() < 6: fail("kiss steps missing")
	if Ms.list(s, id).find("Very Gently (evening 2)") < 0: fail("list line: " + Ms.list(s, id))
	Ms.settle(s)
	if s.has("test_album"): fail("album called before the evening was played")
	# leaving that date rolls it back, and the album never hears of it; playing again brings it back
	Ms.rollback(s)
	if Ms.done(s, id).has("kiss"): fail("rollback kept the kiss")
	if Ms.check(s, id, "date").get("key", "") != "kiss": fail("kiss did not come back after rollback")
	s.evenings = 2
	Ms.rollback(s)   # a later evening's leave never undoes an earlier milestone
	if not Ms.done(s, id).has("kiss"): fail("stale rollback undid the kiss")
	Ms.settle(s)
	Ms.settle(s)
	if str(s.get("test_album", [])) != str(["wilhelm:first_kiss:First kiss with Wilhelm:2"]): fail("album hook: %s" % str(s.get("test_album")))
	# one milestone per evening, and the tiff waits TIFF_AFTER evenings
	s.evenings = 3
	if not Ms.check(s, id, "rest").is_empty(): fail("tiff too soon")
	s.evenings = 4   # evening 5 = kiss (2) + 3
	if Ms.check(s, id, "rest").get("key", "") != "tiff": fail("no tiff on evening 5")
	s.evenings = 5
	if not Ms.check(s, id, "date").is_empty(): fail("anniversary too soon")
	s.evenings = 10   # evening 11 = first date (1) + 10
	if Ms.check(s, id, "help").get("key", "") != "anniv": fail("no anniversary on evening 11")
	s.evenings = 11
	if not Ms.check(s, id, "date").is_empty(): fail("a fourth milestone")
	var line := Ms.list(s, id)
	print(line)
	if line.count("(evening") != 3: fail("list does not show three")
	# a calendar beat tonight: the milestone waits for the next evening
	var b := {"evenings": 0, "leaves": 1, "hearts": {"aria": 9}, "step": {"aria": 1}, "ended": {}}
	b.evenings = 9   # evening 10: the Lantern Festival (and earlier birthdays not yet played)
	if not Ms.check(b, "aria", "date").is_empty(): fail("milestone on a beat evening")
	Cal.wrap(b, "aria", [])
	for x in ["bday_aria", "bday_matilda", "bday_wilhelm"]:
		Cal._mark(b, {"key": x, "round": 0})
	b.evenings = 10
	if Ms.check(b, "aria", "date").get("key", "") != "kiss": fail("milestone did not follow the beat")
	# finale evening, friends ending: nothing
	var fz := quiet_save()
	fz.hearts["martin"] = 20
	fz.step["martin"] = D.route("martin").size() - 1
	if D.route("martin")[fz.step.martin].get("finale", false) and not Ms.check(fz, "martin", "date").is_empty(): fail("milestone on a finale")
	fz.step["martin"] = 1
	fz.ended["martin"] = "friends"
	if not Ms.check(fz, "martin", "date").is_empty(): fail("milestone after a friends ending")
	# a new shore leave starts them over; ms_ever keeps what was found
	s.leaves = 2
	if not Ms.done(s, id).is_empty(): fail("new leave kept milestones")
	if not (s.ms_ever as Array).has("wilhelm:anniv"): fail("ms_ever lost")
	if (s.test_album as Array).size() != 3: fail("album got %d moments, want 3 (lazy settle in check/list)" % (s.test_album as Array).size())
	Ms.album_path = "res://scripts/features/album.gd"
	# the real album, if another feature has added it
	if ResourceLoader.exists(Ms.album_path):
		var r := quiet_save()
		r.hearts["mara"] = 8
		r.step["mara"] = 1
		Ms.check(r, "mara", "date")
		r.evenings = 1
		Ms.settle(r)
		var al: Array = r.get("album", [])
		if al.size() != 1 or al[0].key != "first_kiss" or al[0].title != "First kiss with Mara" or int(al[0].evening) != 1: fail("real album: %s" % str(al))
		else: print("real album got: %s" % str(al[0]))


func run_play() -> void:
	# Every scene plays through the real date screen (main.gd with the v1.4 hooks), after a rest evening.
	var plays := 0
	for id in D.ORDER:
		for k in MD.KEYS:
			main.save.evenings = 2   # evening 3 has a beat; mark them all played
			main.save.leaves = 1
			main.save.cal_seen = []
			for bt in CD.BEATS:
				Cal._mark(main.save, {"key": bt.key, "round": 0})
			main._start_care(id, "rest")
			main._queue = main._queue + Ms.steps(id, k)
			var g := 0
			while main._box != null and g < 300:
				g += 1
				var gp = live_gift_picker()   # v1.4: the pocket may open at the end of the evening; keep it
				if gp != null:
					gp.keep.emit_signal("pressed")
				elif main._waiting_choice:
					for c in main._choices.get_children():
						if not c.is_queued_for_deletion():
							c.emit_signal("pressed")
							break
				else:
					main._advance()
			if main._box != null: fail("%s %s did not finish (waiting %s, queue %d, picker %s, kids %s)" % [id, k, main._waiting_choice, main._queue.size(), live_gift_picker(), main.root.get_child_count()])
			else: plays += 1
	print("played %d milestone scenes on the date screen" % plays)


## The gift picker (scripts/features/gifts.gd Picker) that is open now, or null. Freed ones linger until the frame ends.
func live_gift_picker():
	for c in main.root.get_children():
		if c.get("keep") is Button and c.has_signal("picked") and not c.is_queued_for_deletion():
			return c
	return null
