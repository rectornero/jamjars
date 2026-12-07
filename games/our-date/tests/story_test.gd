extends SceneTree
## Ten opportunities lead to a story ending chosen by focus; every character, every focus is reachable.
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _alive_finish() -> bool:
	for c in main.root.get_children():
		if c.has_method("_finish") and not c.get("_done") and not c.is_queued_for_deletion(): return true
	return false
func _play() -> void:
	var g := 0
	while g < 600 and (main._box != null or _alive_finish()):
		g += 1
		if _alive_finish():
			for c in main.root.get_children():
				if c.has_method("_finish") and not c._done and not c.is_queued_for_deletion(): c._finish()
			continue
		if main._waiting_choice:
			for b in main._choices.get_children():
				if not b.is_queued_for_deletion(): b.emit_signal("pressed"); break
		else:
			main._advance()
func _process(_d: float) -> bool:
	f += 1
	if f != 3: return false
	var N = load("res://scripts/needs.gd")
	var bad := 0
	for id in ["aria", "matilda", "wilhelm", "martin", "clem", "delia", "charlotte", "mara"]:
		for focus in ["rest", "closeness", "own", "intimacy"]:
			main.save.hearts = {id: 9}
			main.save.needs = {}
			main.save["nights"] = {}
			main.save["opps"] = {}
			main.save["focus"] = {id: {focus: 50.0}}
			main.save.ended = {}
			main.save.ending = {}
			for i in 10:
				var nd: Dictionary = N.get_needs(main.save, id)
				for k in nd: nd[k] = 85
				main.save.opps[id] = 1
				main._start_night(id)
				_play()
			var e: String = main.save.ending.get(id, "")
			print("%s focus %s -> %s (%s), nights %d" % [id, focus, e, main.ending_name(id, e), N.nights(main.save, id)])
			if e != "story_" + focus: bad += 1
	print("story_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	return true
