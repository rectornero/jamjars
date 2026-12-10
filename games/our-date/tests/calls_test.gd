extends SceneTree
## Late calls (scripts/features/calls.gd): the 40 calls and their voicemails, when a call comes (deterministic, never
## two nights running, never after a night together), picking up vs letting it ring, the breakfast line, the
## voicemail log, guest-card lines, and both screens driven by hand.
## Run: godot --headless --path . -s tests/calls_test.gd
const D := preload("res://scripts/data.gd")
const C := preload("res://scripts/features/calls.gd")
const CD := preload("res://scripts/features/calls_data.gd")
const P := preload("res://scripts/features/profile.gd")
const Breakfast := preload("res://scripts/features/breakfast.gd")
const HEAVY := ["trauma", "therapy", "illness", "sick", "hospital", "funeral", "died", "death", "dead", "grief", "suicid", "hurt myself", "kill", "drunk", "abuse", "panic", "anxiety", "depress", "crisis", "emergency", "naked", "nude", "undress", "sex"]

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
	_text_checks()
	_due_checks()
	_record_checks()
	_run_ui.call_deferred()


## A save on the evening `ev`, last evening spent with `with` (kind), the given hearts and closeness.
func _save(ev: int, last_with: String, kind := "date", hearts := {}, close := {}) -> Dictionary:
	var s := {"name": "Robin", "leaves": 1, "evenings": ev, "hearts": hearts.duplicate(), "needs": {}, "ended": {}}
	for id in close:
		s.needs[id] = {"closeness": close[id]}
	s["breakfast_last"] = {"id": last_with, "kind": kind, "key": "1:%d" % ev}
	return s


func _data_checks() -> void:
	var keys := {}
	var guest := 0
	_ok(CD.CALLS.size() == 8, "eight dates call")
	for id in D.ORDER:
		var all: Array = C.calls_for(id)
		_ok(all.size() == 5, "%s has 5 calls (%d)" % [id, all.size()])
		var mine := 0
		for c in all:
			_ok(not keys.has(c.key), "call key %s is unique" % c.key)
			keys[c.key] = true
			_ok(C.id_of(c.key) == id, "%s belongs to %s" % [c.key, id])
			for f in ["title", "open", "ask", "mid", "ask2", "close", "bf", "vm"]:
				_ok(c.has(f), "%s has %s" % [c.key, f])
			_ok((c.open as Array).size() >= 2 and (c.open as Array).size() <= 3, "%s opens in 2-3 lines" % c.key)
			_ok((c.ask as Array).size() == 3, "%s first choice has 3 options" % c.key)
			_ok((c.ask2 as Array).size() == 2, "%s second choice has 2 options" % c.key)
			var src := var_to_str(c)
			if src.contains("\"q\":") or src.contains("{nickname}") or src.contains("{fav_food}") or src.contains("{place_missed}"):
				mine += 1
			_guest_refs(c.key, c)
		_ok(mine >= 1, "%s uses the guest card at least once (%d)" % [id, mine])
		guest += mine
	_ok(keys.size() == 40, "40 calls in all (%d)" % keys.size())
	_ok(guest >= 12, "guest-card answers in 12+ calls (%d)" % guest)
	var code := FileAccess.get_file_as_string("res://scripts/features/calls.gd")
	for bad in ["Time.get", "OS.get_ticks", "OS.get_unix", "randi", "randf", "RandomNumberGenerator"]:
		_ok(not code.contains(bad), "no real clock or randomness in calls.gd (%s)" % bad)


## Every guest-card condition names a real question, and its answer ids are real options.
func _guest_refs(where: String, v) -> void:
	if v is Dictionary:
		if v.has("q") and v.has("t"):
			var q := P.question(str(v.q))
			_ok(not q.is_empty(), "%s: question %s exists" % [where, v.q])
			for a in v.get("is", []):
				_ok(not P.option(str(v.q), str(a)).is_empty(), "%s: %s is an answer to %s" % [where, a, v.q])
		for k in v:
			_guest_refs(where, v[k])
	elif v is Array:
		for x in v:
			_guest_refs(where, x)


func _full_profile(s: Dictionary) -> void:
	for k in P.keys():
		var q := P.question(k)
		P.set_answer(s, k, "Bean" if q.kind == "text" else str(q.a[0][0]))


func _text_checks() -> void:
	var blank := {"name": "Robin", "leaves": 1, "evenings": 3}
	var full := blank.duplicate(true)
	_full_profile(full)
	var rx := RegEx.create_from_string("(?i)\\bone [a-z]+ at a time")
	for id in D.ORDER:
		for c in C.calls_for(id):
			var opening := ""
			for l in C.lines(blank, id, c.open):
				opening += str(l[1]) + " "
			_ok(opening.to_lower().contains("can't sleep"), "%s: they say they can't sleep" % c.key)
			var bad: Array = []
			for s in [blank, full]:
				for a1 in 3:
					for a2 in 2:
						var sc: Array = C.script_for(s, c, a1, a2)
						var theirs := 0
						for l in sc:
							var t: String = str(l[1])
							if t == "" or t.contains("{") or t.contains("}"):
								bad.append("unfilled: " + t.left(40))
							if l[0] != "you":
								theirs += 1
								if l[0] != "n" and l[0] != id:
									bad.append("speaker " + str(l[0]))
							var low := t.to_lower()
							for h in HEAVY:
								if low.contains(h):
									bad.append(h)
							if rx.search(t) != null:
								bad.append("one X at a time")
						_ok(theirs >= 6 and theirs <= 10, "%s: 6-10 lines from them (%d)" % [c.key, theirs])
				_ok(C.text(s, c.bf) != "", "%s: breakfast line" % c.key)
				_ok(C.voicemail_text(s, c.key).length() > 20, "%s: voicemail" % c.key)
				for t in [C.text(s, c.bf), C.voicemail_text(s, c.key)]:
					for h in HEAVY:
						if t.to_lower().contains(h):
							bad.append(h)
			_ok(bad.is_empty(), "%s: nothing heavy or explicit, no 'one X at a time' (%s)" % [c.key, bad])
	# guest-card lines switch on the answer
	var s2 := blank.duplicate(true)
	var aria2: Dictionary = C.calls_for("aria")[1]
	var plain: String = C.reply(s2, "aria", aria2.ask[2][1])[0][1]
	P.set_answer(s2, "springs", "hottest")
	var soup: String = C.reply(s2, "aria", aria2.ask[2][1])[0][1]
	_ok(soup.contains("soup") and not plain.contains("soup"), "Aria's pool line follows the guest card")
	var clem5: Dictionary = C.calls_for("clem")[4]
	P.set_answer(s2, "nickname", "Bean")
	_ok(C.lines(s2, "clem", clem5.mid)[0][1].contains("Bean"), "Clem says your nickname")
	_ok(C.label(s2, C.calls_for("delia")[2].ask[0]) == "Was it something warm?", "a blank favourite food falls back")


func _due_checks() -> void:
	# the 2nd evening onwards, someone close, an evening spent with someone else
	var s := _save(3, "matilda", "date", {"aria": 3, "matilda": 6}, {"aria": 70, "matilda": 80})
	_ok(C.due(s) == "aria", "Aria calls after an evening with Matilda (%s)" % C.due(s))
	_ok(C.due(s) == C.due(s.duplicate(true)), "due is deterministic")
	_ok(C.due(_save(1, "matilda", "date", {"aria": 3}, {"aria": 70})) == "", "no call after the first evening")
	_ok(C.due(_save(3, "matilda", "night", {"aria": 3}, {"aria": 70})) == "", "no call after a night together")
	_ok(C.due(_save(3, "matilda", "date", {"aria": 1}, {"aria": 70})) == "", "not before the first call's hearts")
	_ok(C.due(_save(3, "matilda", "date", {"aria": 3}, {"aria": 50})) == "", "not when closeness is low")
	var nb := _save(3, "matilda", "date", {"aria": 3}, {"aria": 70})
	nb.erase("breakfast_last")
	_ok(C.due(nb) == "", "no call when we don't know how the evening went")
	var fr := _save(3, "matilda", "date", {"aria": 3}, {"aria": 70})
	fr.ended["aria"] = "friends"
	_ok(C.due(fr) == "", "no late calls after a friends ending")
	var bk := _save(3, "matilda", "date", {"aria": 3}, {"aria": 70})
	bk["breakfast_day"] = "1:3"
	_ok(C.due(bk) == "", "no call once breakfast has been eaten")
	# the closest one rings
	var two := _save(4, "clem", "date", {"aria": 3, "mara": 3}, {"aria": 64, "mara": 77})
	_ok(C.due(two) == "mara", "the closest date rings (%s)" % C.due(two))
	# a milestone tonight: they ring, even though the evening was theirs
	var ms := _save(5, "wilhelm", "date", {"wilhelm": 6, "aria": 3}, {"wilhelm": 90, "aria": 75})
	ms["ms_leave"] = 1
	ms["ms_done"] = {"wilhelm": {"kiss": 5}}
	_ok(C.due(ms) == "wilhelm", "after a first kiss, they call (%s)" % C.due(ms))
	ms.ms_done.wilhelm.kiss = 4
	_ok(C.due(ms) == "aria", "an older milestone doesn't count (%s)" % C.due(ms))
	# a whole shore leave: at most one a night, never two nights running, never every night
	var run := _save(0, "", "date", {}, {})
	var calls := 0
	var last := -9
	for ev in range(1, 31):
		run.evenings = ev
		var tonight: String = D.ORDER[ev % 2]   # alternating aria / matilda
		run.breakfast_last = {"id": tonight, "kind": "date", "key": "1:%d" % ev}
		run.hearts = {"aria": ev, "matilda": ev}
		run.needs = {"aria": {"closeness": 75}, "matilda": {"closeness": 75}}
		var who := C.due(run)
		if who != "":
			_ok(ev - last >= C.GAP, "never two nights running (evening %d)" % ev)
			_ok(who != tonight, "the caller wasn't tonight's date (evening %d)" % ev)
			C.record(run, who, ev % 4 == 1)
			_ok(C.due(run) == "", "one call a night (evening %d)" % ev)
			calls += 1
			last = ev
		run["breakfast_day"] = "1:%d" % ev
	_ok(calls >= 6 and calls <= 15, "a shore leave of 30 evenings has some calls, not every night (%d)" % calls)


func _record_checks() -> void:
	var s := _save(3, "matilda", "date", {"aria": 3}, {"aria": 70})
	var c := C.record(s, "aria", true, ["Read me the list.", "Then I'm honoured."])
	_ok(c.key == "aria_1", "Aria's first call is aria_1")
	_ok(C.done_count(s, "aria") == 1 and C.next_call(s, "aria").key == "aria_2", "the next call is aria_2")
	_ok(int(s.needs.aria.closeness) == 70 + C.ANSWER_CLOSENESS, "picking up: +%d closeness" % C.ANSWER_CLOSENESS)
	_ok(C.due(s) == "", "the call is done for tonight")
	var bl := C.breakfast_line(s)
	_ok(bl != "" and bl == C.text(s, c.bf), "the breakfast line is the call's own")
	_ok(C.breakfast_line(s) == bl, "breakfast_line is pure")
	var st := C.breakfast_steps(s)
	_ok(st.size() == 1 and st[0][0] == "aria" and st[0][1] == bl, "breakfast_steps gives [[aria, line]]")
	_ok(C.breakfast_steps(s).is_empty() and C.breakfast_line(s) == "", "the breakfast line plays once")
	_ok(C.voicemails(s).is_empty(), "no voicemail when you picked up")
	# the next night: too soon. The one after: again, if the hearts are there.
	s.evenings = 4
	s.breakfast_last = {"id": "matilda", "kind": "date", "key": "1:4"}
	_ok(C.due(s) == "", "not two nights running")
	s.evenings = 5
	s.breakfast_last = {"id": "matilda", "kind": "date", "key": "1:5"}
	_ok(C.due(s) == "", "the second call needs %d hearts" % C.HEARTS[1])
	s.hearts.aria = 5
	_ok(C.due(s) == "aria", "two nights later, with the hearts, Aria calls again")
	_ok(C.breakfast_line(s) == "", "yesterday's breakfast line doesn't come back")
	# let it ring: no penalty, a voicemail
	var before := int(s.needs.aria.closeness)
	var c2 := C.record(s, "aria", false)
	_ok(c2.key == "aria_2", "the call that rang out was aria_2")
	_ok(int(s.needs.aria.closeness) == before, "letting it ring costs nothing")
	_ok(C.breakfast_line(s) == "", "no breakfast line for a call you didn't take")
	var vms := C.voicemails(s)
	_ok(vms.size() == 1 and vms[0].key == "aria_2" and str(vms[0].text).length() > 20, "a voicemail waits in the log")
	_ok(C.unheard(s) == 1 and C.log_label(s) == "Voicemails (1 new)", "the log shows it as new (%s)" % C.log_label(s))
	C.mark_heard(s, "aria_2")
	_ok(C.unheard(s) == 0 and C.log_label(s) == "Voicemails (1)", "heard once, it stays in the log")
	_ok(C.next_call(s, "aria").key == "aria_3", "a call you let ring is done too")
	# five calls, then no more; kept across shore leaves
	for k in 3:
		C.record(s, "aria", true)
	_ok(C.next_call(s, "aria").is_empty() and not C.eligible(s, "aria"), "five calls, then Aria has said it all")
	s.leaves = 2
	s.evenings = 0
	_ok(C.done_count(s, "aria") == 5 and C.voicemails(s).size() == 1, "calls and voicemails stay across shore leaves")


# --- Screens --------------------------------------------------------------------

var _answered := -1


func _run_ui() -> void:
	# pick up, answer every choice, hang up
	var s := _save(3, "matilda", "date", {"aria": 3}, {"aria": 70})
	_full_profile(s)
	var scr: Control = C.make(s, "aria", {"text_scale": 1.25})
	scr.finished.connect(func(a: bool): _answered = 1 if a else 0)
	root.add_child(scr)
	await process_frame
	_ok(scr.state == "ring", "the phone rings first")
	scr.pick_up()
	var guard := 0
	while scr.state != "end" and guard < 40:
		guard += 1
		if scr.state in ["ask", "ask2"]:
			scr.choose(1)
		else:
			scr.next_line()
		await process_frame
	_ok(scr.state == "end", "the call reaches its goodnight")
	_ok(scr.lines_shown() >= 10, "the whole call is shown (%d lines)" % scr.lines_shown())
	_ok((s.calls.answered as Array).has("aria_1") and (s.calls.picks.aria_1 as Array).size() == 2, "the call and both picks are saved")
	scr._next_btn.pressed.emit()
	await process_frame
	_ok(_answered == 1, "finished(true) when you picked up")
	_ok(C.breakfast_line(s) != "", "picking up leaves a breakfast line")
	# the breakfast hook: the line lands in plan_d.lines
	var bf: Control = Breakfast.make(s, {})
	var n_before: int = (bf.plan_d.lines as Array).size()
	bf.plan_d.lines.append_array(C.breakfast_steps(s))
	_ok((bf.plan_d.lines as Array).size() == n_before + 1 and bf.plan_d.lines[-1][0] == "aria", "breakfast gets Aria's line")
	root.add_child(bf)
	await process_frame
	bf.queue_free()
	scr.queue_free()
	# let it ring
	_answered = -1
	var s2 := _save(3, "clem", "date", {"mara": 3}, {"mara": 80})
	var r: Control = C.make(s2, "mara", {"reduced": true})
	r.finished.connect(func(a: bool): _answered = 1 if a else 0)
	root.add_child(r)
	await process_frame
	r.let_ring()
	await process_frame
	_ok(r.state == "rang" and C.voicemails(s2).size() == 1, "letting it ring leaves a voicemail")
	r._next_btn.pressed.emit()
	await process_frame
	_ok(_answered == 0, "finished(false) when you let it ring")
	r.queue_free()
	# say goodnight early: still a call you took
	var s3 := _save(3, "aria", "date", {"delia": 3}, {"delia": 80})
	var g: Control = C.make(s3, "delia", {})
	root.add_child(g)
	await process_frame
	g.pick_up()
	g.goodnight()
	_ok(g.state == "end" and (s3.calls.answered as Array).has("delia_1"), "an early goodnight still counts as answered")
	g.queue_free()
	# nobody left to call: the screen closes itself
	_answered = -1
	var e: Control = C.make(s, "aria", {})
	for k in 4:
		C.record(s, "aria", true)
	e.call_d = {}
	e.finished.connect(func(a: bool): _answered = 1 if a else 0)
	root.add_child(e)
	await process_frame
	await process_frame
	_ok(_answered == 0, "an empty call finishes at once")
	e.queue_free()
	# the voicemail page
	var closed := [false]
	var vp: Control = C.make_voicemail_page(s2, {"text_scale": 1.0})
	vp.closed.connect(func(): closed[0] = true)
	root.add_child(vp)
	await process_frame
	_ok(C.unheard(s2) == 1, "one new message before playing")
	vp.play("mara_1")
	await process_frame
	_ok(C.unheard(s2) == 0 and vp._msg.text == C.voicemail_text(s2, "mara_1"), "playing shows the message and marks it heard")
	vp._close()
	await process_frame
	_ok(closed[0], "the voicemail page closes itself")
	var empty: Control = C.make_voicemail_page({"leaves": 1}, {})
	root.add_child(empty)
	await process_frame
	_ok(empty._msg.text.begins_with("No messages"), "an empty log says so")
	empty.queue_free()
	await process_frame
	print("calls_test: %d checks, %d failed" % [checks, fails])
	print("PASS" if fails == 0 else "FAIL")
	quit(1 if fails > 0 else 0)
