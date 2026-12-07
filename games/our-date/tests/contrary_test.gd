extends SceneTree
## Contrary care (needs-spec.md): intimacy ways, gate drop, fray, plain ending, contrary codas, all 8 people.
const N := preload("res://scripts/needs.gd")
const D := preload("res://scripts/data.gd")
func _init() -> void:
	var fails := 0
	for id in D.ORDER:
		var E = D.EXTRA[id]
		var cm: Dictionary = (E as Script).get_script_constant_map()
		for k in ["INTIMACY_WAY", "PLAIN_ENDING", "CONTRARY_CODAS"]:
			if not cm.has(k): fails += 1; print("FAIL ", id, " lacks ", k)
		for c in ["rest", "closeness", "own", "intimacy"]:
			if not E.CONTRARY_CODAS.has(c) or (E.CONTRARY_CODAS[c].steps as Array).size() < 4: fails += 1; print("FAIL coda ", id, " ", c)
		var save := {"hearts": {id: 10}}
		# intimacy way
		var way: Dictionary = E.INTIMACY_WAY
		var act: String = way.keys()[0]
		var before := int(N.get_needs(save, id).intimacy)
		N.evening(save, id, act)
		var fx: int = int(N.EFFECTS.get(act, {}).get("intimacy", 0))
		if int(N.get_needs(save, id).intimacy) != clampi(before + fx + int(way[act]), 0, 100): fails += 1; print("FAIL way ", id)
		# gate drop
		save.needs[id].intimacy = 100
		if N.gate_drop(save, id) != 20: fails += 1; print("FAIL drop ", id)
		# balanced -> plain
		save["focus"] = {id: {"rest": 3.0, "closeness": 3.0, "own": 3.0, "intimacy": 3.0}}
		if N.story_end(save, id).end != "plain" or N.story_end(save, id).coda != "": fails += 1; print("FAIL plain ", id)
		# lopsided -> top + least
		save["focus"] = {id: {"rest": 0.0, "closeness": 9.0, "own": 2.0, "intimacy": 1.0}}
		save["fray_runs"] = {}
		var se := N.story_end(save, id)
		if se.end != "closeness" or se.coda != "rest": fails += 1; print("FAIL lopsided ", id, se)
		# fray: drive rest low 3 evenings with someone else
		save.needs[id].rest = 0
		for i in 3: N.evening(save, "aria" if id != "aria" else "martin", "date")
		if int(N.fray(save, id).get("rest", 0)) < 3: fails += 1; print("FAIL fray ", id, N.fray(save, id))
		N.nudge(save, id, "closeness", -10)
	print("contrary_test: ", "PASS" if fails == 0 else "FAIL %d" % fails)
	quit(fails)
