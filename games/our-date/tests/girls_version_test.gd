extends SceneTree
## Girls' version (Nero 10 Dec 18:55): only Aria, Clem, Delia, Charlotte and Mara can be asked out, and nobody else
## writes notes under your door or rings at night, even with a save full of hearts for everyone (old saves).
const D := preload("res://scripts/data.gd")
const Notes := preload("res://scripts/features/notes.gd")
const Calls := preload("res://scripts/features/calls.gd")
const BF := preload("res://scripts/features/breakfast.gd")

func _initialize() -> void:
	var ok := true
	if D.ORDER != D.ORDER_GIRLS or D.ORDER.size() != 5:
		ok = false; print("FAIL picker cast ", D.ORDER)
	for g in ["wilhelm", "martin", "matilda"]:
		if D.ORDER.has(g):
			ok = false; print("FAIL ", g, " can be asked out")
	var s := {"name": "Robin", "hearts": {}, "step": {}, "ended": {}, "evenings": 0, "dates": 0, "tones": {}, "ending": {}, "found": {}, "mg": {}, "leaves": 1, "unchained": true, "leave_found": [], "seed": 7}
	for id in D.ORDER_ALL:
		s.hearts[id] = 9
		s.step[id] = 6
	var seen := {}
	for ev in range(1, 31):
		s["evenings"] = ev
		BF.note_evening(s, D.ORDER_ALL[ev % D.ORDER_ALL.size()], "date")
		var n := Notes.morning(s)
		if n.has("id"):
			seen[str(n.id)] = true
		var c := Calls.due(s)
		if c != "":
			seen[c] = true
		var p := BF.plan(s)
		if not (p.farce as Dictionary).is_empty():
			seen[str(p.farce.a)] = true
			seen[str(p.farce.b)] = true
	for id in seen:
		if not D.ORDER_GIRLS.has(id):
			ok = false; print("FAIL ", id, " reached you in the girls' version")
	print("girls_version_test: ", ("PASS %s" % [seen.keys()]) if ok else "FAIL")
	quit(0 if ok else 1)
