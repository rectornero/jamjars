extends SceneTree
## They ask about you (scripts/features/asks.gd): 12 questions a date with 3 answers each, answers stored as guest-card
## answers under namespaced keys, the question gate, and the same person bringing the answer up 6+ evenings later.
## Run: godot --headless --path . -s tests/asks_test.gd
const D := preload("res://scripts/data.gd")
const A := preload("res://scripts/features/asks.gd")
const AD := preload("res://scripts/features/asks_data.gd")
const P := preload("res://scripts/features/profile.gd")
const MOODS := ["neutral", "bright", "dozing", "flustered"]
const HEAVY := ["trauma", "therapy", "illness", "sick", "hospital", "funeral", "died", "death", "grief", "diet", "weight", "drunk", "abuse", "panic", "anxiety", "depress", "debt", " rent", "salary", "divorce", "parents", "father", "mother", "dad ", "afraid", "fear", "scar", "naked", "sex"]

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
	_flow_checks()
	_json_checks()
	print("asks_test: %d checks, %d failed" % [checks, fails])
	print("PASS" if fails == 0 else "FAIL")
	quit(1 if fails > 0 else 0)


func _data_checks() -> void:
	_ok(AD.QUESTIONS.size() == 8, "eight dates ask")
	var total := 0
	for id in D.ORDER:
		var qs: Array = AD.QUESTIONS.get(id, [])
		_ok(qs.size() == 12, "%s asks 12 questions (%d)" % [id, qs.size()])
		total += qs.size()
		var keys := {}
		for q in qs:
			_ok((q as Array).size() == 6, "%s %s is [key, mood, q, answers, back mood, back]" % [id, q[0]])
			_ok(not keys.has(q[0]), "%s key %s unique" % [id, q[0]])
			keys[q[0]] = true
			_ok(MOODS.has(q[1]) and MOODS.has(q[4]), "%s %s moods are real figure moods" % [id, q[0]])
			_ok((q[3] as Array).size() == 3, "%s %s has 3 answers" % [id, q[0]])
			_ok(str(q[5]).contains("{a}"), "%s %s back line quotes the answer" % [id, q[0]])
			var oids := {}
			var words := str(q[2]) + " " + str(q[5])
			for o in q[3]:
				_ok((o as Array).size() == 4 and str(o[0]) != "" and str(o[1]) != "" and str(o[2]) != "" and str(o[3]) != "", "%s %s option %s is [id, label, reply, echo]" % [id, q[0], o[0]])
				_ok(not oids.has(o[0]), "%s %s option id %s unique" % [id, q[0], o[0]])
				oids[o[0]] = true
				words += " " + str(o[1]) + " " + str(o[2]) + " " + str(o[3])
				_ok(not str(o[3]).begins_with(" ") and str(o[3]) == str(o[3]).strip_edges(), "%s %s echo has no stray spaces" % [id, q[0]])
			var low := words.to_lower()
			for h in HEAVY:
				_ok(not low.contains(h), "%s %s stays light (no '%s')" % [id, q[0], h])
			_ok(not low.contains("at a time"), "%s %s avoids the 'one at a time' pattern" % [id, q[0]])
	_ok(total == 96, "96 questions in all (%d)" % total)


func _fresh() -> Dictionary:
	return {"name": "Robin", "leaves": 1, "evenings": 0, "step": {}, "hearts": {}}


func _flow_checks() -> void:
	var s := _fresh()
	_ok(A.question(s, "aria", 0).is_empty(), "nobody asks on the very first date (route step 0)")
	s.step["aria"] = 1
	s.evenings = 1
	var q := A.question(s, "aria", 1)
	_ok(not q.is_empty() and q.key == AD.QUESTIONS.aria[0][0], "after the first date: the first question in data order")
	_ok((q.options as Array).size() == 3 and q.has("text"), "question gives key, text, 3 options")
	_ok(not s.has("asks"), "question() is pure")
	var st := A.steps(s, "aria", 1)
	_ok(st.size() == 2 and st[0][0] == "s" and st[1][0] == "c", "steps: their line, then a choice")
	var ch: Array = st[1][1]
	_ok(ch.size() == 3, "three choice cards")
	for c in ch:
		_ok(int(c[1]) == 0, "answering earns no hearts (no right answer)")
		_ok(c[3] is Dictionary and c[3].ask == q.key and c[3].has("opt") and c[3].feel == "tap", "choice carries {ask, opt, feel}")
		_ok((c[2] as Array).size() == 1 and c[2][0][0] == "s", "a reply line follows the answer")
	_ok(A.question(s, "aria", 2).is_empty(), "not asked again within ASK_GAP evenings")
	_ok(A.question(s, "matilda", 1).is_empty(), "other people wait for their own first date")
	# answer it
	var opt: String = ch[1][3].opt
	_ok(not A.answer(s, "aria", q.key, "nope_not_an_option"), "a made-up option is refused")
	_ok(A.answer(s, "aria", q.key, opt), "answer stored")
	_ok(P.answer(s, A.profile_key("aria", q.key)) == opt, "stored as a guest-card answer under ask_aria_<key>")
	_ok(A.profile_key("aria", "sound") == "ask_aria_sound", "namespaced key shape")
	_ok(P.answered(s) == 0, "the guest card's own count is untouched")
	# the next question moves on
	var q2 := A.question(s, "aria", 1 + A.ASK_GAP)
	_ok(not q2.is_empty() and q2.key != q.key, "the next question is a new one")
	# remembering: nothing before REMEMBER_AFTER evenings
	for ev in range(1, 1 + A.REMEMBER_AFTER):
		s.evenings = ev
		_ok(A.remember_steps(s, "aria").is_empty(), "no remember-line %d evenings after" % (ev - 1))
	s.evenings = 1 + A.REMEMBER_AFTER
	_ok(A.remember_steps(s, "matilda").is_empty(), "only the person who asked remembers")
	var r := A.remember_steps(s, "aria")
	_ok(r.size() == 1 and r[0][0] == "s" and MOODS.has(r[0][1]), "one remember-line, 6 evenings later")
	var echo := ""
	for o in AD.QUESTIONS.aria[0][3]:
		if o[0] == opt:
			echo = o[3]
	_ok(r.size() == 1 and str(r[0][2]).contains(echo), "the line quotes your answer")
	_ok(r.size() == 1 and not str(r[0][2]).contains("{"), "no token left unfilled")
	_ok(A.remember_steps(s, "aria").is_empty(), "each answer comes back once")
	_ok(A.question(s, "aria", s.evenings).is_empty(), "no new question the evening an old answer came back")
	_ok(not A.question(s, "aria", s.evenings + 1).is_empty(), "the next evening they may ask again")
	# answering everything: questions run out, every remember-line fills and plays once
	var s2 := _fresh()
	s2.step = {}
	for id in D.ORDER:
		s2.step[id] = 2
	var ev2 := 1
	var asked := 0
	for round in 14:
		for id in D.ORDER:
			s2.evenings = ev2
			var st2 := A.steps(s2, id, ev2)
			if not st2.is_empty():
				asked += 1
				var c0: Array = st2[1][1][round % 3]
				A.answer(s2, id, c0[3].ask, c0[3].opt)
		ev2 += A.ASK_GAP
	_ok(asked == 96, "every question gets asked over a long stay (%d)" % asked)
	for id in D.ORDER:
		_ok(A.answered(s2, id) == 12, "%s: all 12 answered" % id)
		_ok(A.question(s2, id, ev2 + 10).is_empty(), "%s: no questions left" % id)
	s2.evenings = ev2 + A.REMEMBER_AFTER
	var lines := 0
	for id in D.ORDER:
		for k in 12:
			var rs := A.remember_steps(s2, id)
			if rs.size() == 1:
				lines += 1
				_ok(not str(rs[0][2]).contains("{") and str(rs[0][2]).length() > 20, "%s remember-line filled" % id)
		_ok(A.remember_steps(s2, id).is_empty(), "%s: nothing after all 12" % id)
	_ok(lines == 96, "all 96 remember-lines play, once each (%d)" % lines)
	# pronouns reach the lines
	var s3 := _fresh()
	s3.step = {"aria": 1}
	P.set_answer(s3, "pronouns", "she")
	A.answer(s3, "aria", "sing", "loud")
	s3.evenings = 20
	var t := A.remember_text(s3, "aria", "sing")
	_ok(t.contains("you sing loudly"), "Aria's survey line reads right: " + t)
	# a new shore leave: answers stay, timing counts as long ago
	var s4 := _fresh()
	s4.step = {"clem": 1}
	s4.evenings = 3
	A.answer(s4, "clem", "joke", "pun")
	s4.leaves = 2
	s4.evenings = 0
	_ok(A.remember_steps(s4, "clem").size() == 1, "an answer from an earlier shore leave can come back")


func _json_checks() -> void:
	var s := _fresh()
	s.step["wilhelm"] = 1
	s.evenings = 2
	var st := A.steps(s, "wilhelm", 2)
	A.answer(s, "wilhelm", st[1][1][0][3].ask, st[1][1][0][3].opt)
	var back = JSON.parse_string(JSON.stringify(s))
	_ok(back is Dictionary, "save survives JSON")
	back.evenings = 2 + A.REMEMBER_AFTER
	_ok(A.remember_steps(back, "wilhelm").size() == 1, "remembered after loading")
