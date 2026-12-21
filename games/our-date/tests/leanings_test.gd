extends SceneTree
## Your guest card steers the evenings (scripts/features/leanings.gd): your sort of place, finds, her flirting, her gift.
## Run: godot --headless --path . -s tests/leanings_test.gd
const L := preload("res://scripts/features/leanings.gd")
const LD := preload("res://scripts/features/leanings_data.gd")
const P := preload("res://scripts/features/profile.gd")
const GD := preload("res://scripts/features/gifts_data.gd")
const Gifts := preload("res://scripts/features/gifts.gd")
const D := preload("res://scripts/data.gd")
const Resort := preload("res://scripts/features/resort.gd")
const N := preload("res://scripts/needs.gd")
const MOODS := ["neutral", "bright", "dozing", "flustered"]
const GIRLS := ["aria", "delia", "clem", "charlotte", "mara"]
const TOKENS := ["{why}", "{place}", "{fav_food}", "{name}", "{nickname}", "{place_missed}"]
var fails := 0
var checks := 0

func _ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		print("FAIL ", msg)

func _clean(t: String, msg: String) -> void:
	_ok(t.length() > 10, msg + " has words")
	var rest := t
	for tk in TOKENS:
		rest = rest.replace(tk, "")
	_ok(not rest.contains("{") and not rest.contains("}"), msg + " has only known tokens")

func _opts(key: String) -> Array:
	var out: Array = []
	for o in P.question(key).get("a", []):
		out.append(String(o[0]))
	return out

func _save(id: String) -> Dictionary:
	return {"name": "Robin", "leaves": 1, "evenings": 4, "step": {id: 2}}

func _kiss(s: Dictionary, id: String) -> void:
	s["ms_leave"] = int(s.leaves)
	s["ms_done"] = {id: {"kiss": true}}

func _init() -> void:
	# --- data
	var all_places: Array = D.PLACE_ORDER + L.SHORE_IDS + Resort.ORDER
	for e in LD.PLACES:
		_ok(_opts(String(e[0])).has(String(e[1])), "place map: %s/%s is a card answer" % [e[0], e[1]])
		for pid in e[2]:
			_ok(all_places.has(pid), "place map: %s is a place" % pid)
		_ok(String(e[3]).begins_with("you") or String(e[3]).begins_with("the ") or String(e[3]).begins_with("your") or String(e[3]).begins_with("puddles"), "why reads after 'You said': %s" % e[3])
	for key in LD.FINDS:
		for a in LD.FINDS[key]:
			_ok(_opts(String(key)).has(String(a)), "finds: %s/%s is a card answer" % [key, a])
			for it in LD.FINDS[key][a]:
				_ok(GD.ITEMS.has(it), "finds: %s is a gift item" % it)
	for id in GIRLS:
		_ok(LD.SAY.has(id) and MOODS.has(LD.SAY[id][0]) and String(LD.SAY[id][1]).contains("{why}"), "%s: place line" % id)
		_ok(LD.HELLO.has(id) and String(LD.HELLO[id]).contains("{place}") and String(LD.HELLO[id]).contains("{why}"), "%s: hello" % id)
		var f: Dictionary = LD.FLIRT.get(id, {})
		for a in _opts("tease"):
			for when in ["early", "close"]:
				var e: Array = f.get("tease", {}).get(a, {}).get(when, [])
				_ok(e.size() == 2 and MOODS.has(e[0]), "%s: tease %s %s" % [id, a, when])
				if e.size() == 2:
					_clean(String(e[1]), "%s tease %s %s" % [id, a, when])
		for a in _opts("compliment"):
			var e: Array = f.get("compliment", {}).get(a, [])
			_ok(e.size() == 2 and MOODS.has(e[0]), "%s: compliment %s" % [id, a])
			if e.size() == 2:
				_clean(String(e[1]), "%s compliment %s" % [id, a])
		for a in _opts("touch"):
			var e: Array = f.get("touch", {}).get(a, [])
			_ok(e.size() == 3 and MOODS.has(e[1]), "%s: touch %s" % [id, a])
			if e.size() == 3:
				_clean(String(e[0]), "%s touch %s narration" % [id, a])
				_clean(String(e[2]), "%s touch %s" % [id, a])
		for a in _opts("gift"):
			var e: Array = LD.GIVE.get(id, {}).get(a, [])
			_ok(e.size() == 3 and MOODS.has(e[1]), "%s: gives back for %s" % [id, a])
			if e.size() == 3:
				_clean(String(e[0]), "%s gift %s narration" % [id, a])
				_clean(String(e[2]), "%s gift %s" % [id, a])

	# --- your sort of place
	var s := _save("clem")
	s.evenings = 3
	_ok(L.yours(s) == "", "no answers: no place of yours")
	P.set_answer(s, "boat", "row")
	_ok(L.yours(s) == "", "one answer is not enough")
	P.set_answer(s, "sun", "set")   # pier (not open until evening 5) + the dock from rowing
	_ok(L.yours(s) == "", "the pier isn't open yet, and the dock has one answer")
	s.evenings = 4
	_ok(L.yours(s) == "pier", "two answers point at the pier once it opens (%s)" % L.yours(s))
	_ok(L.why(s, "pier") == "you like a sunset with everyone", "why: the first answer that points there")
	_ok(L.hello(s, "clem") == "Free tip: the Night Pier. You said you like a sunset with everyone.", "Clem's hello: %s" % L.hello(s, "clem"))
	_ok(L.hello(s, "mara").begins_with("The Night Pier!"), "at the start the place keeps its capital: %s" % L.hello(s, "mara"))
	_ok(L.hello(s, "delia").begins_with("May I suggest the Night Pier?"), "mid-sentence the place is lower case: %s" % L.hello(s, "delia"))
	_ok(L.place_steps(s, "clem", "dock").is_empty(), "nothing at another place")
	var before := int(N.get_needs(s, "clem").closeness)
	var ps: Array = L.place_steps(s, "clem", "pier")
	_ok(ps.size() == 1 and ps[0][0] == "s" and String(ps[0][2]).contains("you like a sunset with everyone") and bool(ps[0][3].remembered), "her line at your place")
	_ok(int(s.needs.clem.closeness) == before + L.CLOSE_BONUS, "a little more closeness there")
	_ok(L.place_steps(s, "clem", "pier").is_empty(), "the line plays once a leave")
	_ok(int(s.needs.clem.closeness) == before + 2 * L.CLOSE_BONUS, "the closeness comes every time")
	s.leaves = 2
	_ok(L.place_steps(s, "clem", "pier").size() == 1, "a new leave: she can say it again")

	# --- finds
	var g := {"leaves": 1}
	_ok(L.prefer(g, ["sea_glass", "beach_rose"]).is_empty(), "no answers: no lean")
	P.set_answer(g, "keepsake", "flower")
	_ok(L.prefer(g, ["sea_glass", "beach_rose"]) == ["beach_rose"], "keeps flowers: the beach rose")
	var found := Gifts.find_after(g, "date")
	_ok(found == "beach_rose", "the first find leans to what you keep (%s)" % found)
	var spread := {}
	for i in 30:
		spread[Gifts.find_after(g, "date")] = true
	_ok(spread.size() >= 10, "finds still spread across the things (%d kinds)" % spread.size())

	# --- flirting
	for id in GIRLS:
		var f := _save(id)
		P.set_answer(f, "tease", "gentle")
		P.set_answer(f, "compliment", "funny")
		P.set_answer(f, "touch", "arm")
		var st: Array = L.steps(f, id, 4)
		_ok(st.size() == 1 and st[0][0] == "s" and bool(st[0][3].remembered), "%s: a flirt line" % id)
		_ok(st.size() == 1 and String(st[0][2]) == P.fill(f, String(LD.FLIRT[id].tease.gentle.early[1])), "%s: the early tease first" % id)
		_ok(L.steps(f, id, 5).is_empty(), "%s: not two evenings running" % id)
		var st2: Array = L.steps(f, id, 6)
		_ok(st2.size() == 1 and String(st2[0][2]) == String(LD.FLIRT[id].compliment.funny[1]), "%s: then the compliment" % id)
		_ok(L.steps(f, id, 8).is_empty(), "%s: no touch before the first kiss, early tease used" % id)
		_kiss(f, id)
		var st3: Array = L.steps(f, id, 10)
		_ok(st3.size() == 2 and st3[0][0] == "n" and String(st3[0][1]) == String(LD.FLIRT[id].touch.arm[0]), "%s: after the kiss, touch" % id)
		var st4: Array = L.steps(f, id, 12)
		_ok(st4.size() == 1 and String(st4[0][2]) == P.fill(f, String(LD.FLIRT[id].tease.gentle.close[1])), "%s: and the closer tease" % id)
		_ok(L.steps(f, id, 14).is_empty(), "%s: everything said once this leave" % id)
		var first := _save(id)
		first.step[id] = 0
		P.set_answer(first, "compliment", "kind")
		_ok(L.steps(first, id, 1).is_empty(), "%s: not on the very first date" % id)

	# --- her gift back
	for id in GIRLS:
		var h := _save(id)
		P.set_answer(h, "gift", "story")
		h["gift_given"] = {id: ["sea_glass", "yuzu"]}
		_ok(not L.gift_due(h, id), "%s: no gift back before the first kiss" % id)
		_kiss(h, id)
		h.gift_given[id] = ["sea_glass"]
		_ok(not L.gift_due(h, id), "%s: not after only one thing" % id)
		h.gift_given[id].append("yuzu")
		_ok(L.gift_due(h, id), "%s: due after two" % id)
		var gs: Array = L.steps(h, id, 7)
		_ok(gs.size() == 2 and gs[0][0] == "n" and String(gs[0][1]) == String(LD.GIVE[id].story[0]), "%s: the story gift" % id)
		_ok(not L.gift_due(h, id), "%s: once a leave" % id)
		var food := _save(id)
		_kiss(food, id)
		food["gift_given"] = {id: ["a", "b"]}
		P.set_answer(food, "gift", "food")
		P.set_answer(food, "fav_food", "plum cake")
		var fs: Array = L.steps(food, id, 7)
		_ok(fs.size() == 2 and String(fs[0][1]).contains("plum cake"), "%s: your favourite food" % id)

	print("leanings_test: %d checks, %d fails" % [checks, fails])
	quit(1 if fails > 0 else 0)
