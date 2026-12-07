extends SceneTree
## Callbacks (scripts/features/callbacks.gd): every line is tied to a real choice in that person's scenes,
## records and plays back once, respects its context and earliest evening, and a warm first date always pays off.
## Run: godot --headless --path . -s tests/callbacks_test.gd
const D := preload("res://scripts/data.gd")
const CB := preload("res://scripts/features/callbacks.gd")
const CD := preload("res://scripts/features/callbacks_data.gd")
const MOODS := ["neutral", "bright", "dozing", "flustered"]

var fails := 0


func _fail(msg: String) -> void:
	fails += 1
	print("FAIL ", msg)


func _scene_steps(id: String, scene: String) -> Array:
	var E = D.EXTRA[id]
	if scene.begins_with("route:"):
		var r: Array = D.route(id)
		var i := int(scene.substr(6))
		return r[i].steps if i < r.size() else []
	if scene == "epilogue":
		return D.epilogue(id).steps
	if scene.begins_with("night:"):
		var all: Array = (E.ASKS as Array) + (E.ASKS_MORE as Array)
		var n := int(scene.substr(6))
		return all[n] if n < all.size() else []
	if scene.begins_with("care:"):
		return E.CARE.get(scene.substr(5), {}).get("steps", [])
	return []


func _labels(steps: Array, out: Array) -> Array:
	for st in steps:
		if st[0] == "c":
			for o in st[1]:
				out.append(o[0])
				_labels(o[2], out)
	return out


## The choice points of a scene, each a list of options (nested choices count as their own point).
func _points(steps: Array, out: Array) -> Array:
	for st in steps:
		if st[0] == "c":
			out.append(st[1])
			_points(st[1][0][2], out)
	return out


func _init() -> void:
	var total := 0
	for id in D.ORDER:
		var L: Array = CD.LINES.get(id, [])
		total += L.size()
		if L.size() < 4:
			_fail("%s has %d callback lines (need 4+)" % [id, L.size()])
		var keys := {}
		var per := {"date": 0, "night": 0, "ending": 0}
		for e in L:
			if keys.has(e.key):
				_fail("%s duplicate key %s" % [id, e.key])
			keys[e.key] = true
			if not per.has(e.at):
				_fail("%s %s bad context %s" % [id, e.key, e.at])
				continue
			per[e.at] += 1
			var labels := _labels(_scene_steps(id, e.scene), [])
			if not labels.has(e.pick):
				_fail("%s %s: '%s' is not a choice in %s" % [id, e.key, e.pick, e.scene])
			if e.at == "date" and e.scene.begins_with("route:") and int(e.min) <= int(e.scene.substr(6)):
				_fail("%s %s plays at date %d, not after its scene %s" % [id, e.key, int(e.min), e.scene])
			for st in e.steps:
				var ok: bool = (st[0] == "s" and st.size() == 3 and MOODS.has(st[1])) or (st[0] in ["n", "y"] and st.size() == 2)
				if not ok:
					_fail("%s %s bad step %s" % [id, e.key, str(st)])
		for c in per:
			if per[c] == 0:
				_fail("%s has no %s callback" % [id, c])

		# every line plays once, in game order, when all its choices were picked
		var save := {}
		for e in L:
			CB.record(save, id, e.scene, e.pick)
		var played := 0
		for k in range(1, D.route(id).size() + 1):
			played += 1 if not CB.extra_steps(save, id, "date:%d" % k).is_empty() else 0
		for n in 10:
			played += 1 if not CB.extra_steps(save, id, "night:%d" % n).is_empty() else 0
		for n in 2:
			played += 1 if not CB.extra_steps(save, id, "ending").is_empty() else 0
		if played != L.size():
			_fail("%s: %d of %d callbacks played over a whole story" % [id, played, L.size()])
		if not CB.extra_steps(save, id, "date:6").is_empty() or not CB.extra_steps(save, id, "ending").is_empty():
			_fail("%s: a callback played twice" % id)

		# nothing picked, nothing quoted; earliest evening respected
		var s2 := {}
		if not CB.extra_steps(s2, id, "date:5").is_empty():
			_fail("%s quoted a choice never made" % id)
		var late: Dictionary = {}
		for e in L:
			if e.at == "date" and int(e.min) >= 2:
				late = e
				break
		if not late.is_empty():
			CB.record(s2, id, late.scene, late.pick)
			if not CB.extra_steps(s2, id, "date:1").is_empty():
				_fail("%s %s played before its evening" % [id, late.key])
			if CB.extra_steps(s2, id, "date:%d" % int(late.min)).is_empty():
				_fail("%s %s did not play at its evening" % [id, late.key])

		# a real first date, warmest answer at every choice point, pays off on the second date
		var s3 := {}
		for pt in _points(D.route(id)[0].steps, []):
			var best: Array = pt[0]
			for o in pt:
				if int(o[1]) > int(best[1]):
					best = o
			CB.record(s3, id, CB.scene_key("route", 0, 0), best[0])
		if CB.extra_steps(s3, id, "date:1").is_empty():
			_fail("%s: the warmest first date has no callback on date 2" % id)

	if total < 32:
		_fail("only %d callback lines in all (need 32+)" % total)

	# keys, save shape, reset
	if CB.scene_key("route", 3, 0) != "route:3" or CB.scene_key("night", 2, 4) != "night:4" or CB.scene_key("help", 0, 0) != "care:help" or CB.scene_key("epilogue", 6, 0) != "epilogue":
		_fail("scene_key mapping")
	var s := {"name": "x"}
	CB.record(s, "aria", "route:0", "Take the clipboard. Gently. Hide it behind your back")
	CB.record(s, "aria", "route:0", "Tonight somebody did")
	CB.record(s, "aria", "route:0", "Tonight somebody did")
	if (s.cb_picks.aria["route:0"] as Array).size() != 2:
		_fail("both choice points of a scene kept, no duplicates")
	if CB.extra_steps(s, "aria", "bogus:1").size() != 0:
		_fail("unknown context returns nothing")
	CB.extra_steps(s, "aria", "date:1")
	for k in s.keys():
		if k != "name" and not String(k).begins_with("cb_"):
			_fail("save key without cb_ prefix: %s" % k)
	CB.reset(s)
	if s.has("cb_picks") or s.has("cb_used"):
		_fail("reset")
	var j = JSON.parse_string(JSON.stringify({"cb_picks": {"mara": {"route:3": ["'Yes'"]}}}))
	if CB.extra_steps(j, "mara", "ending").is_empty():
		_fail("works after a JSON save round trip")

	print("callbacks_test: %d lines. " % total, "PASS" if fails == 0 else "FAIL %d" % fails)
	quit(fails)
