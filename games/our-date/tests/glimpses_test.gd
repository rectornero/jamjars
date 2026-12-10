extends SceneTree
## Glimpses (scripts/features/glimpses.gd): 48 glimpses (6 a date) with 4-8 step scenes; 1-2 a day from the second
## day, deterministic, never two of one person a day; joining gives closeness +4 and spends no evening; leaving them be
## brings a smile at the next breakfast (once); answered glimpses don't come back until all 48 have been seen; the card
## plays both ways at text 1.0 and 1.5; the breakfast takes the smile through plan_d like the hook does.
## Run: godot --headless --path . -s tests/glimpses_test.gd
const Gl := preload("res://scripts/features/glimpses.gd")
const GD := preload("res://scripts/features/glimpses_data.gd")
const D := preload("res://scripts/data.gd")
const N := preload("res://scripts/needs.gd")
const Breakfast := preload("res://scripts/features/breakfast.gd")

var bad := 0


func fail(msg: String) -> void:
	bad += 1
	print("FAIL: " + msg)


func _init() -> void:
	preload("res://scripts/data.gd").ORDER = preload("res://scripts/data.gd").ORDER_ALL.duplicate()   # content checks cover every route, the hidden ones too
	_run.call_deferred()


func _find(n: Node, prefix: String, out: Array) -> Array:
	if String(n.name).begins_with(prefix):
		out.append(n)
	for c in n.get_children():
		_find(c, prefix, out)
	return out


func _run() -> void:
	run_data()
	run_logic()
	await run_card()
	await run_breakfast()
	print("glimpses_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	for c in root.get_children():
		c.queue_free()
	await process_frame
	quit(1 if bad > 0 else 0)


func run_data() -> void:
	var total := 0
	for id in D.ORDER:
		var list: Array = GD.GLIMPSES.get(id, [])
		if list.size() != 6:
			fail("%s has %d glimpses, want 6" % [id, list.size()])
		var keys := {}
		for e in list:
			total += 1
			var w := "%s:%s" % [id, e.get("key", "?")]
			if keys.has(e.key):
				fail("duplicate key " + w)
			keys[e.key] = true
			for f in ["title", "see", "join", "left", "smile"]:
				if String(e.get(f, "")).strip_edges() == "":
					fail("%s: empty %s" % [w, f])
			if not GD.SCENES.has(e.get("scene", "")):
				fail("%s: unknown scene %s" % [w, e.get("scene", "")])
			if not GD.PROPS.has(e.get("prop", "")):
				fail("%s: unknown prop %s" % [w, e.get("prop", "")])
			var steps: Array = e.get("steps", [])
			if steps.size() < 4 or steps.size() > 8:
				fail("%s: %d steps, want 4-8" % [w, steps.size()])
			var they_speak := false
			for st in steps:
				if st.size() != 2 or String(st[1]).strip_edges() == "":
					fail("%s: bad step %s" % [w, str(st)])
				elif not (st[0] in ["n", "y", id]):
					fail("%s: step speaker %s" % [w, st[0]])
				if st[0] == id:
					they_speak = true
			if not they_speak:
				fail("%s: they never speak" % w)
			var all_text := " ".join([e.title, e.see, e.join, e.left, e.smile] + steps.map(func(s): return String(s[1])))
			if all_text.find("[") >= 0:
				fail("%s: '[' in text (bbcode)" % w)
			if all_text.to_lower().find("at a time") >= 0:
				fail("%s: 'at a time' phrasing" % w)
			if String(e.title).find(D.CAST[id].name) < 0:
				fail("%s: title should name them" % w)
	if total != 48:
		fail("total glimpses %d, want 48" % total)
	if Gl.all_keys().size() != 48:
		fail("all_keys %d" % Gl.all_keys().size())


func run_logic() -> void:
	# day one: none; then 1-2 a day, distinct people, stable within the day and through a JSON round trip
	var save := {"evenings": 0, "leaves": 1, "seed": 4242, "name": "Robin"}
	if not Gl.today(save).is_empty():
		fail("glimpses on the first day")
	var twos := 0
	for ev in range(1, 31):
		save.evenings = ev
		var t := Gl.today(save)
		if t.size() < 1 or t.size() > 2:
			fail("evening %d: %d glimpses" % [ev, t.size()])
		if t.size() == 2:
			twos += 1
			if t[0].id == t[1].id:
				fail("evening %d: same person twice" % ev)
		for g in t:
			if not (g.has("id") and g.has("key") and g.has("title")):
				fail("glimpse shape %s" % str(g))
		if str(Gl.today(save)) != str(t):
			fail("evening %d: not stable within the day" % ev)
		var j = JSON.parse_string(JSON.stringify(save))
		if str(Gl.today(j)) != str(t):
			fail("evening %d: changed after a JSON round trip" % ev)
	if twos == 0 or twos == 30:
		fail("days with two glimpses: %d of 30 (want some, not all)" % twos)
	# same seed, same days: same picks
	var a := {"evenings": 5, "leaves": 1, "seed": 7}
	var b := {"evenings": 5, "leaves": 1, "seed": 7}
	if str(Gl.today(a)) != str(Gl.today(b)):
		fail("not deterministic")

	# join: closeness +4, evening untouched, gone from today, the other one stays
	var s := {"evenings": 3, "leaves": 1, "seed": 11, "name": "Robin"}
	var t2: Array = []
	while true:   # find a day with two
		t2 = Gl.today(s)
		if t2.size() == 2:
			break
		s.evenings += 1
	var g0: Dictionary = t2[0]
	var before := int(N.get_needs(s, g0.id).closeness)
	var ev_before := int(s.evenings)
	Gl.resolve(s, g0, true)
	if int(N.get_needs(s, g0.id).closeness) != before + Gl.JOIN_CLOSENESS:
		fail("join closeness: %d -> %d" % [before, int(N.get_needs(s, g0.id).closeness)])
	if int(s.evenings) != ev_before:
		fail("joining used up the evening")
	var left := Gl.today(s)
	if left.size() != 1 or left[0].key != t2[1].key:
		fail("after joining, today = %s" % str(left))
	if not Gl.breakfast_line(s).is_empty():
		fail("a joined glimpse makes no breakfast smile")

	# leave: a smile at the next breakfast, not today's, said once
	var g1: Dictionary = t2[1]
	var cl := int(N.get_needs(s, g1.id).closeness)
	Gl.resolve(s, g1, false)
	if int(N.get_needs(s, g1.id).closeness) != cl:
		fail("leaving changed closeness")
	if not Gl.today(s).is_empty():
		fail("both answered, today still shows %s" % str(Gl.today(s)))
	s.evenings += 1   # next day (no breakfast was made yet this day in the test)
	var bl := Gl.breakfast_line(s)
	if bl.size() != 2 or bl[0][0] != "n" or bl[1][0] != g1.id:
		fail("breakfast smile shape %s" % str(bl))
	elif String(bl[0][1]).find(D.CAST[g1.id].name) < 0 or String(bl[1][1]).find("{") >= 0:
		fail("breakfast smile not filled: %s" % str(bl))
	if str(Gl.breakfast_line(s)) != str(bl):
		fail("breakfast_line not stable within the day")
	s.evenings += 1
	if not Gl.breakfast_line(s).is_empty():
		fail("smile said twice")

	# a glimpse left on the same day as the breakfast waits for the next one
	var s2 := {"evenings": 4, "leaves": 1, "seed": 99}
	Gl.breakfast_line(s2)   # this morning's breakfast, nothing yet
	var g2: Dictionary = Gl.today(s2)[0]
	Gl.resolve(s2, g2, false)
	if not Gl.breakfast_line(s2).is_empty():
		fail("smiled the same morning")
	s2.evenings += 1
	if Gl.breakfast_line(s2).size() != 2:
		fail("no smile next morning")

	# answering everything: no repeats until all 48 have been seen, then the round starts again
	var s3 := {"evenings": 1, "leaves": 1, "seed": 31337}
	var seen := {}
	var days := 0
	while seen.size() < 48 and days < 80:
		for g in Gl.today(s3):
			var k := "%s:%s" % [g.id, g.key]
			if seen.has(k):
				fail("repeat before the round ended: " + k)
			seen[k] = true
			Gl.resolve(s3, g, days % 2 == 0)
			Gl.breakfast_line(s3)
		s3.evenings += 1
		days += 1
	if seen.size() != 48:
		fail("only %d of 48 seen in %d days" % [seen.size(), days])
	for i in 3:
		s3.evenings += 1
		if Gl.today(s3).is_empty():
			fail("nothing after the round ended")
	# an ignored glimpse can come back
	var s4 := {"evenings": 2, "leaves": 1, "seed": 5}
	var ign: Dictionary = Gl.today(s4)[0]
	var back := false
	for ev in range(3, 80):
		s4.evenings = ev
		for g in Gl.today(s4):
			if g.key == ign.key and g.id == ign.id:
				back = true
	if not back:
		fail("an ignored glimpse never came back")


func _press(n: Node, name: String) -> bool:
	var found := _find(n, name, [])
	if found.is_empty():
		return false
	(found[0] as Button).pressed.emit()
	return true


func run_card() -> void:
	for ts in [1.0, 1.5]:
		for joined in [true, false]:
			var save := {"evenings": 2, "leaves": 1, "seed": 8, "name": "Robin"}
			var g: Dictionary = Gl.today(save)[0]
			var card: Control = Gl.make(save, g, {"text_scale": ts, "reduced": ts > 1.0})
			var got := []
			card.finished.connect(func(j): got.append(j))
			root.add_child(card)
			await process_frame
			if _find(card, "Vignette", []).is_empty():
				fail("no vignette")
			if not _press(card, "Join" if joined else "Leave"):
				fail("no %s button" % ("Join" if joined else "Leave"))
				continue
			await process_frame
			var guard := 0
			while _find(card, "Done", []).is_empty() and guard < 20:
				if not _press(card, "Next"):
					break
				guard += 1
				await process_frame
			var data := Gl.find(g.id, g.key)
			if joined and guard != (data.steps as Array).size() - 1:
				fail("joined scene took %d presses for %d steps" % [guard, (data.steps as Array).size()])
			if not _press(card, "Done"):
				fail("no Done button (joined %s)" % joined)
			await process_frame
			if got != [joined]:
				fail("finished emitted %s, want [%s]" % [str(got), joined])
			if not Gl.today(save).filter(func(x): return x.key == g.key).is_empty():
				fail("answered glimpse still on today's list")
	# every glimpse's card builds and draws
	for id in D.ORDER:
		for e in GD.GLIMPSES[id]:
			var c: Control = Gl.make({"evenings": 1, "leaves": 1}, {"id": id, "key": e.key, "title": e.title})
			root.add_child(c)
			await process_frame
			c.queue_free()
	# the picker strip: one chip per glimpse today, pressing opens it
	var s := {"evenings": 6, "leaves": 1, "seed": 3}
	var opened := []
	var strip := Gl.make_strip(s, func(g): opened.append(g), 1.0)
	root.add_child(strip)
	await process_frame
	var chips := _find(strip, "Glimpse_", [])
	if chips.size() != Gl.today(s).size():
		fail("strip has %d chips for %d glimpses" % [chips.size(), Gl.today(s).size()])
	(chips[0] as Button).pressed.emit()
	if opened.size() != 1 or opened[0].key != Gl.today(s)[0].key:
		fail("chip did not open its glimpse")
	if strip.get_combined_minimum_size().x > 420:
		fail("strip too wide for the picker's bottom bar: %d" % strip.get_combined_minimum_size().x)
	var big := Gl.make_strip(s, func(_g): pass, 1.5)
	root.add_child(big)
	await process_frame
	if big.get_combined_minimum_size().x > 420:
		fail("strip at text 1.5 too wide: %d" % big.get_combined_minimum_size().x)
	var none := Gl.make_strip({"evenings": 0}, func(_g): pass)
	if none.visible:
		fail("strip visible with nothing to see")
	none.free()
	strip.queue_free()
	big.queue_free()


## The hook: bf.plan_d.lines.append_array(Glimpses.breakfast_line(save)) before the breakfast is added.
func run_breakfast() -> void:
	var save := {"evenings": 3, "leaves": 1, "seed": 21, "name": "Robin", "hearts": {}, "step": {}, "ended": {}}
	var g: Dictionary = Gl.today(save)[0]
	Gl.resolve(save, g, false)
	save.evenings = 4
	var bf: Control = Breakfast.make(save, {})
	var before: int = (bf.plan_d.lines as Array).size()
	bf.plan_d.lines.append_array(Gl.breakfast_line(save))
	if (bf.plan_d.lines as Array).size() != before + 2:
		fail("breakfast did not take the smile")
	root.add_child(bf)
	await process_frame
	var guard := 0
	while bf.lines_shown() < before + 2 and guard < 30:
		bf._show_next()
		guard += 1
	if bf.lines_shown() < before + 2:
		fail("breakfast showed %d of %d lines" % [bf.lines_shown(), before + 2])
	bf.queue_free()
