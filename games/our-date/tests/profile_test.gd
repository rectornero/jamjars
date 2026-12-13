extends SceneTree
## Your guest card (scripts/features/profile.gd): the questionnaire's shape, every personal line tied to a real answer,
## pronouns and tokens, once-per-shore-leave playback, and the screen driven by hand (pick, skip, sign, edit later).
## Run: godot --headless --path . -s tests/profile_test.gd
const D := preload("res://scripts/data.gd")
const P := preload("res://scripts/features/profile.gd")
const PD := preload("res://scripts/features/profile_data.gd")
const B := preload("res://scripts/features/breakfast_data.gd")
const MOODS := ["neutral", "bright", "dozing", "flustered"]
const HEAVY := ["trauma", "therapy", "illness", "sick", "hospital", "funeral", "died", "death", "grief", "diet", "weight", "drunk", "abuse", "panic", "anxiety", "depress"]

var fails := 0
var checks := 0


func _ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		print("FAIL ", msg)


## A save with every question answered: the first option, or text.
func _full_save() -> Dictionary:
	var s := {"name": "Robin", "leaves": 1, "evenings": 0}
	for k in P.keys():
		var q := P.question(k)
		P.set_answer(s, k, "pea soup" if q.kind == "text" else str(q.a[0][0]))
	return s


func _init() -> void:
	preload("res://scripts/data.gd").ORDER = preload("res://scripts/data.gd").ORDER_ALL.duplicate()   # content checks cover every route, the hidden ones too
	_data_checks()
	_pronoun_checks()
	_line_checks()
	_short_checks()
	P.q4_short = false   # the screen walk below drives the full seven-page card
	_run_ui.call_deferred()


## Q4 preview: a new game opens only the checking-in page; its questions are real card questions, and signing it
## starts the card without leaving any page "for later" (so the desk's nudge never fires for the six pages unseen).
func _short_checks() -> void:
	_ok(P.q4_short, "Q4: the short checking-in card is on")
	for k in PD.START.qs:
		_ok(P.keys().has(k), "Q4: %s is a card question" % k)
	var s := {"name": "Robin", "leaves": 1, "evenings": 0}
	var scr = P.make(s, {})
	root.add_child(scr)
	_ok(scr._short, "Q4: a new game shows the short card")
	scr._finish(false)
	_ok(not P.due(s), "Q4: signing the short card starts the card")
	_ok(P.later_pages(s).is_empty(), "Q4: no page is left 'for later'")
	s["evenings"] = 5
	_ok(not P.nudge_due(s), "Q4: no nudge about the six pages")
	scr.queue_free()
	var e := {"name": "Robin", "leaves": 1, "evenings": 0}
	var ed = P.make(e, {"edit": true})
	root.add_child(ed)
	_ok(not ed._short, "Q4: the log opens the whole card")
	ed.queue_free()


func _data_checks() -> void:
	var all := P.keys()
	_ok(all.size() >= 30 and all.size() <= 40, "30-40 questions (%d)" % all.size())
	_ok(PD.PAGES.size() == 7, "seven themed pages")
	var seen := {}
	var texts := 0
	for pg in PD.PAGES:
		var n: int = (pg.qs as Array).size()
		_ok(n >= 5 and n <= 8, "page %s has 5-8 questions (%d)" % [pg.id, n])
	for k in all:
		_ok(not seen.has(k), "question %s appears once" % k)
		seen[k] = true
		var q := P.question(k)
		_ok(not q.is_empty(), "question %s exists (borrowed ones must still be in place/data.gd)" % k)
		if q.is_empty():
			continue
		if q.kind == "text":
			texts += 1
			_ok(int(q.get("max", 0)) > 0, "%s has a length limit" % k)
		else:
			var na: int = (q.a as Array).size()
			_ok(na >= 3 and na <= 5, "%s has 3-5 options (%d)" % [k, na])
			var ids := {}
			for o in q.a:
				_ok((o as Array).size() == 3, "%s option %s is [id, text, echo]" % [k, str(o)])
				_ok(not ids.has(o[0]), "%s option id %s unique" % [k, o[0]])
				ids[o[0]] = true
		var lower: String = (str(q.q) + " " + str(q.get("a", ""))).to_lower()
		for w in HEAVY:
			_ok(not lower.contains(w), "%s stays light (found '%s')" % [k, w])
	_ok(texts >= 3, "a few free-text answers (%d)" % texts)
	for k in ["fav_food", "nickname", "place_missed", "pronouns"]:
		_ok(all.has(k), "asks %s" % k)
	_ok((P.question("pronouns").a as Array).size() == 3, "she / he / they")


func _pronoun_checks() -> void:
	var s := {"name": "Robin"}
	_ok(P.p(s, "they") == "they" and P.p(s, "their") == "their", "they/them by default")
	_ok(P.fill(s, "{They} said {nickname} likes {fav_food} from {place_missed}.") == "They said Robin likes something warm from home.", "fallbacks: " + P.fill(s, "{They} said {nickname} likes {fav_food} from {place_missed}."))
	P.set_answer(s, "pronouns", "she")
	_ok(P.p(s, "they") == "she" and P.p(s, "them") == "her" and P.p(s, "theirs") == "hers" and P.p(s, "They're") == "She's", "she/her forms")
	_ok(P.fill(s, "{name} said {they} want{s} {their} cup") == "Robin said she wants her cup", "verb agreement: " + P.fill(s, "{name} said {they} want{s} {their} cup"))
	P.set_answer(s, "pronouns", "he")
	_ok(P.p(s, "Them") == "Him" and P.p(s, "themself") == "himself", "he/him forms")
	P.set_answer(s, "pronouns", "they")
	_ok(P.fill(s, "{they} want{s} it") == "They want it", "they agreement")
	_ok(not P.set_answer(s, "pronouns", "xe"), "unknown option refused")
	P.set_answer(s, "nickname", "  [b]Bean{x}\nie  ")
	_ok(P.answer(s, "nickname") == "bBeanx ie", "typed text cleaned: '%s'" % P.answer(s, "nickname"))
	P.set_answer(s, "fav_food", "pea soup")
	_ok(P.fill(s, "{fav_food}. Lovely.") == "Pea soup. Lovely.", "sentence opening on a typed answer gets a capital")
	_ok(P.echo(s, "pronouns") == "go by they/them", "echo of a choice")
	_ok(P.echo(s, "fav_food") == "pea soup", "echo of text")


func _line_checks() -> void:
	var full := _full_save()
	# every line names a real question and real answers, valid shape, no leftover tokens
	for id in D.ORDER:
		var L: Array = PD.LINES.get(id, [])
		_ok(L.size() >= 6, "%s has 6+ personal lines (%d)" % [id, L.size()])
		var per := {"date": 0, "night": 0, "gift": 0, "ending": 0}
		var keys := {}
		for e in L:
			_ok(not keys.has(e.key), "%s key %s unique" % [id, e.key])
			keys[e.key] = true
			_ok(per.has(e.at), "%s %s context %s" % [id, e.key, e.at])
			per[e.at] = int(per.get(e.at, 0)) + 1
			_check_line(id, e, full)
		for c in per:
			_ok(per[c] >= 1, "%s has a %s line" % [id, c])
	_ok(PD.BREAKFAST.size() >= 12, "12+ crew breakfast lines (%d)" % PD.BREAKFAST.size())
	var bkeys := {}
	for e in PD.BREAKFAST:
		_ok(B.FRIENDS.has(e.who), "breakfast %s speaker %s is crew" % [e.key, e.who])
		_ok(not bkeys.has(e.key), "breakfast key %s unique" % e.key)
		bkeys[e.key] = true
		_check_line(e.who, e, full)
	# nothing answered: nothing plays
	var empty := {"name": "Robin", "leaves": 1, "evenings": 0}
	for id in D.ORDER:
		_ok(P.lines(empty, id, "date:0").is_empty(), "%s says nothing personal to a blank card" % id)
	_ok(P.lines(empty, "", "breakfast").is_empty(), "breakfast quiet for a blank card")
	_ok(not empty.has("profile"), "reading never creates the save key")
	# a specific answer brings its line, once per shore leave, one per call
	var s := {"name": "Robin", "leaves": 1, "evenings": 0}
	P.set_answer(s, "pack", "forgot")
	var a := P.lines(s, "aria", "date:0")
	_ok(a.size() == 1 and a[0][0] == "s" and String(a[0][2]).contains("forgot"), "Aria answers 'forgot': " + str(a))
	_ok(P.lines(s, "aria", "date:1").is_empty(), "once per shore leave")
	_ok(P.lines(s, "aria", "night:0").is_empty(), "date lines don't leak into nights")
	_ok(P.lines(s, "matilda", "date:0").is_empty(), "another person's answer doesn't make Matilda talk")
	s.leaves = 2
	_ok(P.lines(s, "aria", "date:2").size() == 1, "a new shore leave brings it back")
	# a full card: count everything each person can say in one shore leave, one at a time
	var f := _full_save()
	for id in D.ORDER:
		var n := 0
		for ctx in ["date:0", "date:1", "date:2", "date:3", "date:4", "night:0", "gift", "ending"]:
			var got := P.lines(f, id, ctx)
			_ok(got.size() <= 1, "%s %s returns at most one line" % [id, ctx])
			n += got.size()
		_ok(n >= 1, "%s says something to a full card (%d)" % [id, n])
	# breakfast: crew format, every other morning
	var bs := _full_save()
	bs.evenings = 1
	_ok(P.lines(bs, "", "breakfast").is_empty(), "no profile line on odd mornings")
	bs.evenings = 2
	var bl := P.lines(bs, "", "breakfast")
	_ok(bl.size() == 1 and B.FRIENDS.has(bl[0][0]) and (bl[0] as Array).size() == 2, "breakfast line is [who, text]: " + str(bl))
	_ok(P.lines(bs, "laura", "breakfast").size() <= 1, "breakfast for one crew member")
	# every crew line can play: pick answers that match each and drain them
	var crew_total := 0
	for e in PD.BREAKFAST:
		var cs := {"name": "Robin", "leaves": 1, "evenings": 0}
		P.set_answer(cs, e.q, "Bean" if P.question(e.q).kind == "text" else str((e["is"] as Array)[0]))
		var got := P.lines(cs, e.who, "breakfast")
		_ok(got.size() == 1 and got[0][0] == e.who, "breakfast %s plays: %s" % [e.key, str(got)])
		crew_total += got.size()
	_ok(crew_total == PD.BREAKFAST.size(), "all crew lines reachable")
	# every date line can play when its answer is given
	for id in D.ORDER:
		for e in PD.LINES[id]:
			var cs := {"name": "Robin", "leaves": 1, "evenings": 0}
			P.set_answer(cs, e.q, "Bean" if P.question(e.q).kind == "text" else str((e["is"] as Array)[0]))
			var ctx: String = e.at + (":%d" % int(e.get("min", 0)) if e.at in ["date", "night"] else "")
			var got := P.lines(cs, id, ctx)
			_ok(got.size() == 1 and String(got[0][2]) == P.fill(cs, e.t), "%s %s plays in %s" % [id, e.key, ctx])
	var total := 0
	for id in D.ORDER:
		total += (PD.LINES[id] as Array).size()
	_ok(total >= 48, "48+ date lines (%d)" % total)
	print("profile lines: %d for the dates, %d for the crew at breakfast" % [total, PD.BREAKFAST.size()])


func _check_line(id: String, e: Dictionary, full: Dictionary) -> void:
	var q := P.question(e.q)
	_ok(not q.is_empty(), "%s %s asks about a real question (%s)" % [id, e.key, e.q])
	if q.is_empty():
		return
	_ok(not q.get("private", false), "%s %s never quotes a private answer" % [id, e.key])
	if q.kind == "text":
		_ok(not e.has("is"), "%s %s: text answers match on any text" % [id, e.key])
	else:
		_ok(e.has("is") and not (e["is"] as Array).is_empty(), "%s %s names its answers" % [id, e.key])
		for v in e.get("is", []):
			_ok(not P.option(e.q, v).is_empty(), "%s %s: '%s' is an answer to %s" % [id, e.key, v, e.q])
	if e.has("mood"):
		_ok(MOODS.has(e.mood), "%s %s mood %s" % [id, e.key, e.mood])
	var t := P.fill(full, e.t)
	_ok(not t.contains("{") and not t.contains("}"), "%s %s leaves no token: %s" % [id, e.key, t])
	_ok(not t.to_lower().contains("at a time"), "%s %s avoids the 'one at a time' cadence" % [id, e.key])
	for w in HEAVY:
		_ok(not (" " + t.to_lower()).contains(" " + w), "%s %s stays light ('%s')" % [id, e.key, w])


func _run_ui() -> void:
	var s := {"name": "Robin", "leaves": 1, "evenings": 0}
	_ok(P.due(s), "a new game is due a guest card")
	var scr: Control = P.make(s, {"text_scale": 1.0})
	var done := [false]
	scr.finished.connect(func(): done[0] = true)
	root.add_child(scr)
	await process_frame
	await process_frame
	_ok(scr.page == 0, "starts on page 1")
	scr._pick("pronouns", "she")
	scr._pick("pack", "light")
	_ok(P.answer(s, "pronouns") == "she" and P.answer(s, "pack") == "light", "chips store answers")
	scr._pick("pack", "light")
	_ok(P.answer(s, "pack") == "", "clicking a chosen answer clears it")
	scr._pick("pack", "light")
	var le: LineEdit = scr._list.find_child("q_nickname", false, false)
	_ok(le != null, "nickname has a text field")
	if le:
		le.text = "Bean"
		le.text_changed.emit("Bean")
	_ok(P.answer(s, "nickname") == "Bean", "typed nickname stored")
	scr._next()
	_ok(scr.page == 1 and P.page_state(s, 0) == "done", "next page, page 1 filled in")
	scr._later()
	_ok(scr.page == 2 and P.page_state(s, 1) == "later", "ask me later")
	scr._pick("springs", "hottest")
	scr._back()
	_ok(scr.page == 1 and P.page_state(s, 2) == "done", "back keeps what was answered")
	scr._goto(6)
	_ok(scr.page == 6, "the page list jumps")
	await process_frame
	scr._next()   # last page, nothing answered: "Sign the card"
	await process_frame
	_ok(done[0], "signing the card finishes")
	_ok(not P.due(s), "not due again once signed")
	_ok(P.page_state(s, 6) == "later", "an empty last page is for later")
	_ok(P.later_pages(s).has(1), "page 2 is waiting for later")
	_ok(not P.nudge_due(s), "no nudge before evening %d" % P.NUDGE_FROM)
	s.evenings = 3
	_ok(P.nudge_due(s), "the desk asks once about pages left for later")
	scr.queue_free()
	await process_frame
	# reopened from the log, as a nudge: starts on the first page left for later, then never nudges again
	var ed: Control = P.make(s, {"edit": true, "nudge": true, "text_scale": 1.5})
	var closed := [false]
	ed.finished.connect(func(): closed[0] = true)
	root.add_child(ed)
	await process_frame
	await process_frame
	_ok(ed.page == 1, "nudge opens the first page left for later (%d)" % ed.page)
	ed._pick("bread", "crust")
	ed._finish()
	_ok(closed[0] and not P.nudge_due(s), "closing from the log, nudged once")
	_ok(P.page_state(s, 1) == "done", "a later page counts once answered")
	# "Fill in the rest later" marks every untouched page
	var s2 := {"name": "Sam", "leaves": 1, "evenings": 0}
	var q: Control = P.make(s2)
	root.add_child(q)
	await process_frame
	q._all_later()
	var all_later := true
	for i in PD.PAGES.size():
		all_later = all_later and P.page_state(s2, i) == "later"
	_ok(all_later and not P.due(s2), "fill in the rest later: every page for later, card done")
	# the save survives JSON
	var back = JSON.parse_string(JSON.stringify(s))
	_ok(back is Dictionary and P.answer(back, "nickname") == "Bean" and P.p(back, "their") == "her", "survives the JSON save")
	_ok(P.lines(back, "delia", "date:0").size() == 1, "Delia remembers the crust after loading")
	ed.queue_free()
	q.queue_free()
	await process_frame
	print("profile_test: %d checks, %d failed" % [checks, fails])
	print("PASS" if fails == 0 else "FAIL")
	quit(1 if fails > 0 else 0)
