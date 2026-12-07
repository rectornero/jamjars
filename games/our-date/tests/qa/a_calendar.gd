extends SceneTree
## QA fork A: 14-evening calendar, last night endings reached organically, Unchain time, new shore leave, TONES key check.
var main
var f := 0
var fails := 0
var E

func ok(c: bool, m: String) -> void:
	print(("ok   " if c else "FAIL ") + m)
	if not c:
		fails += 1

func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	E = load("res://tests/qa/a_endings.gd").new()

func labels(steps: Array, out: Array) -> void:
	for st in steps:
		if st[0] == "c":
			for o in st[1]:
				out.append([o[0], int(o[1])])
				labels(o[2], out)

func texts() -> Array:
	var out := []
	var stack: Array = [main.root]
	while not stack.is_empty():
		var n = stack.pop_back()
		if n is Button or n is Label:
			out.append(n.text)
		for c in n.get_children():
			if not c.is_queued_for_deletion():
				stack.append(c)
	return out

func press(t: String) -> bool:
	var stack: Array = [main.root]
	while not stack.is_empty():
		var n = stack.pop_back()
		if n is Button and n.text == t and not n.is_queued_for_deletion():
			n.emit_signal("pressed")
			return true
		for c in n.get_children():
			stack.append(c)
	return false

func finish_last_night() -> void:
	var g := 0
	while main._last_key != "" and g < 300:
		g += 1
		if main._waiting_choice:
			main._choices.get_children().filter(func(b): return not b.is_queued_for_deletion())[0].emit_signal("pressed")
		else:
			main._advance()

func _process(_d: float) -> bool:
	f += 1
	if f != 3:
		return false
	E.main = main
	var D = main.D
	# TONES keys match real option labels; every >0-heart route option has a tone
	for id in D.ORDER:
		var all := []
		for ev in D.route(id):
			labels(ev.steps, all)
		labels(D.epilogue(id).steps, all)
		var names := all.map(func(x): return x[0])
		var T: Dictionary = D.EXTRA[id].TONES
		var orphan := T.keys().filter(func(k): return not names.has(k))
		ok(orphan.is_empty(), "%s TONES keys all match an option label (orphans: %s)" % [id, str(orphan)])
		var untoned := []
		for ev in D.route(id):
			var a := []
			labels(ev.steps, a)
			for x in a:
				if x[1] > 0 and not T.has(x[0]):
					untoned.append(x[0])
		ok(untoned.is_empty(), "%s every hearts-giving route option has a tone (untoned: %s)" % [id, str(untoned)])
	# Calendar: 14 evenings then leave over
	E.fresh()
	var pol := {"want": "max", "tone": "", "finale": "stay"}
	for i in 6:
		E.play_evening("aria", D.CAST.aria.fav, pol)
	for i in 6:
		E.play_evening("martin", D.CAST.martin.fav, pol)
	ok(main.save.ended.get("aria") == "stay" and main.save.ended.get("martin") == "stay", "two Stays fit inside 14 evenings with best play (evenings=%d)" % int(main.save.evenings))
	main._mini_done("wilhelm", 2)
	main._mini_done("matilda", 1)
	ok(int(main.save.evenings) == 14, "games together count as evenings (evenings=%d)" % int(main.save.evenings))
	main._pick_date()
	var tx := texts()
	ok(tx.has("Shore leave ends tomorrow.") and tx.has("Spend the last night"), "after evening 14 the picker shows the leave-over screen")
	ok(not tx.has("Spend the last night now"), "no 'now' button when chained")
	press("Spend the last night")
	finish_last_night()
	ok((main.save.leave_found as Array).has("busy"), "two Stays -> A Very Busy Shore Leave (found %s)" % str(main.save.leave_found))
	ok(texts().has("Start a new shore leave"), "end card offers a new shore leave")
	var found_before: int = main.found_count()
	press("Start a new shore leave")
	ok(int(main.save.evenings) == 0 and not main.save.unchained and main.save.ended.is_empty() and main.save.hearts.is_empty(), "new shore leave resets evenings/hearts/routes")
	ok(main.found_count() == found_before and (main.save.leave_found as Array).has("busy"), "new shore leave keeps found endings (%d)" % found_before)
	ok(int(main.save.leaves) == 2, "leave counter 2")
	# Unchain on picker
	main._pick_date()
	ok(texts().has("Unchain time"), "picker has Unchain time")
	press("Unchain time")
	ok(main.save.unchained and texts().has("Spend the last night now"), "Unchain sets flag and shows 'Spend the last night now'")
	var hd := texts().filter(func(t): return str(t).contains("time unchained"))
	ok(hd.size() == 1, "header says time unchained")
	# go past 14 unchained
	main.save.evenings = 20
	main._pick_date()
	ok(not texts().has("Shore leave ends tomorrow."), "unchained: evening 21 still shows the picker")
	# pigeon via 'now'
	press("Spend the last night now")
	finish_last_night()
	ok((main.save.leave_found as Array).has("pigeon"), "no routes finished -> The Pigeon's Plus-One")
	# Unchain from leave-over screen
	main._new_leave_armed = true
	main._new_leave()
	main.save.evenings = 14
	main._pick_date()
	ok(press("Unchain time: keep the leave going"), "leave-over screen has an Unchain button")
	ok(main.save.unchained and texts().has("Spend the last night now"), "unchain from leave-over returns to picker")
	# slow / friends / together organically
	for case in [["slow", "wilhelm", {"want": "max", "tone": "", "finale": "door"}], ["friends", "matilda", {"want": "min", "tone": "", "finale": "stay"}], ["together", "martin", {"want": "max", "tone": "", "finale": "stay"}]]:
		main._new_leave_armed = true
		main._new_leave()
		for i in 6:
			E.play_evening(case[1], D.CAST[case[1]].fav if case[2].want == "max" else "galley", case[2])
		main.save.evenings = 14
		main._pick_date()
		press("Spend the last night")
		finish_last_night()
		ok((main.save.leave_found as Array).has(case[0]), "%s route -> %s" % [case[1], case[0]])
	# end card count text
	ok(texts().filter(func(t): return str(t).contains("shore leave endings found")).size() == 1, "end card shows counts")
	# last-night card after evening count of 14 — off-by-one check: 13 evenings must still show the picker
	main._new_leave_armed = true
	main._new_leave()
	main.save.evenings = 13
	main._pick_date()
	ok(texts().filter(func(t): return str(t).contains("evening 14 of 14")).size() == 1, "evening 14 of 14 is playable")
	print("a_calendar: %s" % ("PASS" if fails == 0 else "%d FAIL" % fails))
	return true
