extends SceneTree
## Q4: the girls ask the rest of the guest card on dates (scripts/features/card_asks.gd).
## Run: godot --headless --path . -s tests/card_asks_test.gd
const CA := preload("res://scripts/features/card_asks.gd")
const CD := preload("res://scripts/features/card_asks_data.gd")
const P := preload("res://scripts/features/profile.gd")
const PD := preload("res://scripts/features/profile_data.gd")
const MOODS := ["neutral", "bright", "dozing", "flustered"]
const GIRLS := ["aria", "delia", "clem", "charlotte", "mara"]
var fails := 0
var checks := 0

func _ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		print("FAIL ", msg)

func _init() -> void:
	# data: every card question outside the checking-in page (and the private wish) is asked by two or more of the five
	var owners := {}
	for id in GIRLS:
		_ok(CD.ASKS.has(id), "%s asks card questions" % id)
		_ok((CD.REPLIES.get(id, []) as Array).size() >= 2, "%s has replies" % id)
		for key in CD.ASKS.get(id, {}):
			var e: Array = CD.ASKS[id][key]
			_ok(not P.question(key).is_empty(), "%s asks a real card question (%s)" % [id, key])
			_ok(P.question(key).get("kind", "choice") == "choice", "%s/%s has the card's answers to pick" % [id, key])
			_ok(MOODS.has(e[0]), "%s/%s mood" % [id, key])
			_ok(String(e[1]).length() > 10 and not String(e[1]).contains("{"), "%s/%s line" % [id, key])
			_ok(not PD.START.qs.has(key), "%s/%s is not on the checking-in page" % [id, key])
			owners[key] = int(owners.get(key, 0)) + 1
	for key in P.keys():
		if PD.START.qs.has(key) or key == "wish_words":
			continue
		_ok(int(owners.get(key, 0)) >= 2, "two people ask '%s' (%d)" % [key, int(owners.get(key, 0))])
	# behaviour
	for id in GIRLS:
		var s := {"name": "Robin", "leaves": 1, "evenings": 1, "step": {id: 0}}
		_ok(CA.steps(s, id, 1).is_empty(), "%s: not on the first date" % id)
		s.step[id] = 1
		var st: Array = CA.steps(s, id, 1)
		_ok(st.size() == 2 and st[0][0] == "s" and st[1][0] == "c", "%s: a question and a choice" % id)
		if st.size() != 2:
			continue
		var ch: Array = st[1][1]
		var first: Array = ch[0]
		_ok(int(first[1]) == 0, "%s: no hearts for an answer" % id)
		var key := String(first[3].card)
		_ok(CA.steps(s, id, 2).is_empty(), "%s: not two evenings running" % id)
		_ok(CA.answer(s, id, key, String(first[3].opt)), "%s: answer stored" % id)
		_ok(P.answer(s, key) == String(first[3].opt), "%s: it is on the guest card" % id)
		var nx: Array = CA.steps(s, id, 3)
		_ok(nx.size() == 2 and String(nx[1][1][0][3].card) != key, "%s: the next question is a new one" % id)
		# left unanswered: it comes round again
		var again: Array = CA.steps(s, id, 5)
		_ok(again.size() == 2 and String(again[1][1][0][3].card) == String(nx[1][1][0][3].card), "%s: an unanswered question comes back" % id)
		# everything answered: she stops asking
		for k in CD.ASKS[id]:
			P.set_answer(s, k, String(P.question(k).a[0][0]))
		_ok(CA.steps(s, id, 9).is_empty(), "%s: nothing left to ask" % id)
		# a new shore leave: the gap doesn't carry over
		var s2 := {"name": "Robin", "leaves": 1, "evenings": 4, "step": {id: 2}}
		CA.steps(s2, id, 4)
		s2["leaves"] = 2
		_ok(not CA.steps(s2, id, 1).is_empty(), "%s: a new leave can ask at once" % id)
	_ok(CA.steps({"step": {"laura": 3}}, "laura", 3).is_empty(), "friends only never ask")
	print("card_asks_test: %d checks, %d failed" % [checks, fails])
	print("PASS" if fails == 0 else "FAIL")
	quit(1 if fails else 0)
