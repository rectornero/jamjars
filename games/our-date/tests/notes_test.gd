extends SceneTree
## Notes under your door (scripts/features/notes.gd): 64 notes (8 triggers x 8 dates), each person's paper drawn in
## code, at most one note a morning, each trigger set off by the state it names, the morning scene and the log page.
## Run: godot --headless --path . -s tests/notes_test.gd
const D := preload("res://scripts/data.gd")
const NT := preload("res://scripts/features/notes.gd")
const ND := preload("res://scripts/features/notes_data.gd")
const CalData := preload("res://scripts/features/calendar_data.gd")
const GD := preload("res://scripts/features/gifts_data.gd")
const HEAVY := ["trauma", "therapy", "illness", "hospital", "funeral", "died", "death", "grief", "drunk", "abuse", "panic", "naked", "sex", "debt"]
const KINDS := ["stationery", "grid", "tag", "card", "chalk", "staff", "singed", "notebook"]

var fails := 0
var checks := 0


func _ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		print("FAIL ", msg)


func _init() -> void:
	preload("res://scripts/data.gd").ORDER = preload("res://scripts/data.gd").ORDER_ALL.duplicate()   # content checks cover every route, the hidden ones too
	_data_checks()
	_trigger_checks()
	_morning_checks()
	_run_ui.call_deferred()


func _data_checks() -> void:
	var total := 0
	var kinds := {}
	var inks := {}
	for id in D.ORDER:
		_ok(ND.NOTES.has(id) and ND.STYLES.has(id), "%s has notes and a hand" % id)
		var st: Dictionary = ND.STYLES[id]
		_ok(KINDS.has(st.kind), "%s paper kind %s is drawn" % [id, st.kind])
		_ok(st.font in ["hand", "body", "title"], "%s writes in one of the game's fonts" % id)
		kinds[st.kind] = true
		inks[st.ink] = true
		for t in ND.TRIGGERS:
			var ls: Array = ND.NOTES[id].get(t, [])
			_ok(ls.size() >= 1 and ls.size() <= 4, "%s %s note is 1-4 lines (%d)" % [id, t, ls.size()])
			total += 1
			for l in ls:
				_ok(str(l).length() > 2 and str(l).length() <= 72, "%s %s line is short: %s" % [id, t, l])
				var low := str(l).to_lower()
				for h in HEAVY:
					_ok(not low.contains(h), "%s %s stays light (no '%s')" % [id, t, h])
				_ok(not low.contains("at a time"), "%s %s avoids the 'one at a time' pattern" % [id, t])
		_ok((ND.NOTES[id] as Dictionary).size() == ND.TRIGGERS.size(), "%s: exactly the 8 triggers" % id)
	_ok(total == 64, "64 notes in all (%d)" % total)
	_ok(kinds.size() == 8 and inks.size() == 8, "eight different papers and inks")


func _save() -> Dictionary:
	return {"name": "Robin", "leaves": 1, "evenings": 0, "hearts": {}, "step": {}}


## A save the morning after an evening with id of this kind (breakfast.gd's record).
func _after(id: String, kind: String, ev := 7) -> Dictionary:
	var s := _save()
	s.evenings = ev
	s.hearts[id] = 2
	s["breakfast_last"] = {"id": id, "kind": kind, "key": "1:%d" % ev}
	return s


func _first_ready(s: Dictionary) -> Array:
	var r := NT.ready(s)
	return r[0] if not r.is_empty() else []


func _trigger_checks() -> void:
	_ok(NT.ready(_save()).is_empty(), "nothing before the first evening")
	_ok(NT.morning(_save()).is_empty(), "no note on the very first morning")
	_ok(_first_ready(_after("wilhelm", "date")) == ["wilhelm", "first"], "after an evening together: a thank-you from them")
	_ok(_first_ready(_after("delia", "night")) == ["delia", "night"], "after a night: the morning-after note")
	_ok(_first_ready(_after("mara", "game")) == ["mara", "game"], "after a game together: the game note")
	# a gift they loved, given last evening
	var love_id := "charlotte"
	var love: String = GD.TASTES[love_id].love[0]
	var g := _after(love_id, "date")
	g["gift_last"] = {love_id: "1:6"}
	g["gift_given"] = {love_id: [love]}
	_ok(_first_ready(g) == [love_id, "gift"], "after a gift they loved: the gift note")
	var shrug := _after(love_id, "date")
	var not_loved := ""
	for it in GD.ITEMS.keys():
		if not (GD.TASTES[love_id].love as Array).has(it):
			not_loved = it
			break
	shrug["gift_last"] = {love_id: "1:6"}
	shrug["gift_given"] = {love_id: [not_loved]}
	_ok(_first_ready(shrug) == [love_id, "first"], "a gift they didn't love writes no gift note")
	# birthdays from the calendar module: the morning before
	for b in CalData.BEATS:
		if str(b.kind) != "birthday":
			continue
		var s := _save()
		s.evenings = int(b.day) - 2   # the evening about to be played is the day before the birthday
		s.hearts[b.who] = 1
		var ok := false
		for r in NT.ready(s):
			ok = ok or r == [b.who, "birthday"]
		_ok(ok and _first_ready(s) == [b.who, "birthday"], "%s: a note the morning before the birthday (day %d)" % [b.who, b.day])
		var s0 := _save()
		s0.evenings = int(b.day) - 2
		_ok(not NT.ready(s0).has([b.who, "birthday"]), "%s: no birthday note before you've met" % b.who)
		var s2 := _save()
		s2.evenings = int(b.day) - 1
		s2.hearts[b.who] = 5
		_ok(not NT.ready(s2).has([b.who, "birthday"]), "%s: not on the birthday itself" % b.who)
	# a mystery clue
	var c := _save()
	c.evenings = 9
	c["mystery_clues"] = {"martin": 1}
	_ok(NT.ready(c).has(["martin", "clue"]), "after a mystery clue: the clue note")
	# fond and missed
	var f := _save()
	f.evenings = 9
	f.hearts["aria"] = NT.FOND_HEARTS
	_ok(NT.ready(f).has(["aria", "fond"]), "12+ hearts: the fond note")
	var m := _save()
	m.evenings = 12
	m.hearts["matilda"] = 4
	m["notes"] = {"got": [], "seen": {"matilda": "1:6"}}
	_ok(NT.ready(m).has(["matilda", "missed"]), "5+ evenings apart: the missed note")
	m.notes.seen.matilda = "1:9"
	_ok(not NT.ready(m).has(["matilda", "missed"]), "only 3 evenings apart: not yet")
	# last-evening notes come only from the person you spent it with
	var other := _after("aria", "night")
	for r in NT.ready(other):
		if NT.LAST_EVENING.has(r[1]):
			_ok(r[0] == "aria", "last-evening notes only from last evening's date (%s)" % str(r))


func _morning_checks() -> void:
	var s := _after("clem", "date", 3)
	var n := NT.morning(s)
	_ok(not n.is_empty() and n.id == "clem" and n.key == "first", "morning(): Clem's thank-you")
	_ok((n.get("lines", []) as Array).size() >= 1, "the note carries its lines")
	_ok(NT.morning(s).is_empty(), "at most one note a morning (second call: nothing)")
	_ok(NT.kept(s).size() == 1, "kept in the log at once")
	# the next morning: another evening with Clem, a game. NOTE_GAP holds it back one morning.
	s.evenings = 4
	s["breakfast_last"] = {"id": "clem", "kind": "game", "key": "1:4"}
	_ok(NT.morning(s).is_empty(), "no note two mornings running")
	s.evenings = 5
	s["breakfast_last"] = {"id": "clem", "kind": "game", "key": "1:5"}
	_ok(NT.morning(s).is_empty(), "nor the morning after that")
	s.evenings = 6
	s["breakfast_last"] = {"id": "clem", "kind": "game", "key": "1:6"}
	var n2 := NT.morning(s)
	_ok(n2.get("key", "") == "game", "NOTE_GAP mornings later the game note comes")
	# a night note doesn't wait
	s.evenings = 7
	s["breakfast_last"] = {"id": "clem", "kind": "night", "key": "1:7"}
	_ok(NT.morning(s).get("key", "") == "night", "the morning after a night: no waiting")
	# notes never repeat
	s.evenings = 9
	s["breakfast_last"] = {"id": "clem", "kind": "date", "key": "1:9"}
	_ok(NT.morning(s).get("key", "") != "first", "each note comes once, ever")
	# a whole long stay: every morning at most one, every note at most once
	var sim := _save()
	var got_keys := {}
	var per_morning_ok := true
	for ev in range(1, 200):
		sim.evenings = ev
		var id: String = D.ORDER[(ev * 3) % D.ORDER.size()]
		var kind: String = ["date", "game", "night", "help", "rest"][ev % 5]
		sim.hearts[id] = int(sim.hearts.get(id, 0)) + 2
		sim["breakfast_last"] = {"id": id, "kind": kind, "key": "1:%d" % ev}
		var before := NT.kept(sim).size()
		var nn := NT.morning(sim)
		NT.morning(sim)
		per_morning_ok = per_morning_ok and NT.kept(sim).size() - before <= 1
		if not nn.is_empty():
			var tag: String = nn.id + ":" + nn.key
			_ok(not got_keys.has(tag), "note %s only once" % tag)
			got_keys[tag] = true
	_ok(per_morning_ok, "never more than one note a morning")
	_ok(got_keys.size() >= 36, "a long stay finds most notes (%d)" % got_keys.size())
	var back = JSON.parse_string(JSON.stringify(sim))
	_ok(back is Dictionary and NT.kept(back).size() == NT.kept(sim).size(), "notes survive the JSON save")


func _run_ui() -> void:
	# the morning scene, for every hand
	for id in D.ORDER:
		var s := _after(id, "date", 2)
		var n := NT.morning(s)
		var scr: Control = NT.make(s, n, {"text_scale": 1.25, "reduced": id != "aria"})
		var done := [false]
		scr.finished.connect(func(): done[0] = true)
		root.add_child(scr)
		await process_frame
		await process_frame
		var paper: Control = scr.find_child("Note", true, false)
		_ok(paper != null and paper.size.x > 100, "%s: the note is on screen" % id)
		var keep: Button = scr.find_child("Keep", true, false)
		_ok(keep != null, "%s: a keep button" % id)
		if keep:
			keep.pressed.emit()
		_ok(done[0], "%s: keeping it finishes the scene" % id)
		scr.queue_free()
		await process_frame
	# the log page: empty, then many notes over several spreads
	var empty: Control = NT.make_page({"leaves": 1, "evenings": 0})
	root.add_child(empty)
	await process_frame
	_ok(empty.find_child("Empty", true, false) != null, "empty Notes page says how notes arrive")
	empty.queue_free()
	var s := _save()
	var got: Array = []
	var ev := 1
	for id in D.ORDER:
		for t in ["first", "fond"]:
			got.append({"id": id, "key": t, "evening": ev, "leave": 1})
			ev += 1
	s["notes"] = {"got": got, "seen": {}}
	s.evenings = ev
	var pg: Control = NT.make_page(s, {"text_scale": 1.0})
	root.add_child(pg)
	await process_frame
	_ok(pg.find_child("Note0", true, false) != null and pg.find_child("Note3", true, false) != null, "four notes to a spread")
	_ok(NT.spreads(s) == 4, "16 notes make 4 spreads")
	var later: Button = null
	for b in pg.find_children("*", "Button", true, false):
		if (b as Button).text.begins_with("Earlier"):
			later = b
	_ok(later != null, "an Earlier button")
	if later:
		later.pressed.emit()
		await process_frame
		_ok(int(pg.get_meta("spread")) == 1, "Earlier turns the page")
	pg.queue_free()
	await process_frame
	print("notes_test: %d checks, %d failed" % [checks, fails])
	print("PASS" if fails == 0 else "FAIL")
	quit(1 if fails > 0 else 0)
