extends SceneTree
## Nights that move her story (scripts/features/arcs.gd): ten chapters each for the four, chapter k only after night k,
## each plays once, one an evening, steps well-formed. Run: godot --headless --path . -s tests/arcs_test.gd
const Arcs := preload("res://scripts/features/arcs.gd")
const FOUR := ["aria", "delia", "clem", "mara", "charlotte"]
const MOODS := ["neutral", "bright", "dozing", "flustered"]
const EXPLICIT := ["naked", "nude", "sex", "underwear", "lingerie", "bra "]

var fails := 0
var checks := 0


func _ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		print("FAIL ", msg)


func _init() -> void:
	for id in FOUR:
		_ok(Arcs.count(id) == 10, "%s has 10 chapters (%d)" % [id, Arcs.count(id)])
		_ok(Arcs.TITLES.has(id), "%s has an arc title" % id)
		for ch in Arcs.ARCS[id]:
			_ok(String(ch.t) != "", "%s chapter titled" % id)
			for st in ch.s:
				_ok(st is Array and st.size() >= 2, "%s step shape" % id)
				match String(st[0]):
					"n", "y":
						_ok(st.size() == 2 and String(st[1]) != "", "%s n/y text" % id)
					"s":
						_ok(st.size() == 3 and String(st[1]) in MOODS, "%s mood %s" % [id, st[1]])
					_:
						_ok(false, "%s unknown step %s" % [id, st[0]])
				var low := String(st[-1]).to_lower()
				for w in EXPLICIT:
					_ok(not low.contains(w), "%s keeps it warm (%s)" % [id, w])
		# flow: nothing before a night; one chapter per night; each once
		var save := {"nights": {}}
		_ok(Arcs.steps(save, id).is_empty(), "%s: no chapter before the first night" % id)
		for k in range(1, 11):
			save.nights[id] = k
			var st: Array = Arcs.steps(save, id)
			_ok(not st.is_empty(), "%s: chapter %d after night %d" % [id, k, k])
			if not st.is_empty():
				_ok(String(st[0][1]).contains("chapter %d:" % k), "%s: header names chapter %d" % [id, k])
			_ok(Arcs.steps(save, id).is_empty(), "%s: chapter %d plays once" % [id, k])
		save.nights[id] = 15
		_ok(Arcs.steps(save, id).is_empty(), "%s: nothing after chapter ten" % id)
		# several nights at once still give one chapter an evening
		var s2 := {"nights": {id: 4}}
		Arcs.steps(s2, id)
		_ok(int(s2.arc_seen[id]) == 1, "%s: one chapter an evening" % id)
	_ok(Arcs.steps({"nights": {"matilda": 3}}, "matilda").is_empty(), "paused dates get no arc yet")
	print("arcs_test: %d checks, %d failed" % [checks, fails])
	print("PASS" if fails == 0 else "FAIL")
	quit(1 if fails > 0 else 0)
