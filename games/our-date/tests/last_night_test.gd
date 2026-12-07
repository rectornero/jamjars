extends SceneTree
## Every shore-leave ending is reachable and plays through the real date screen to its end card.
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f != 3:
		return false
	var LN = load("res://scripts/last_night.gd")
	var cases := {"together": {"aria": "stay"}, "busy": {"aria": "stay", "martin": "stay", "clem": "stay", "delia": "stay", "mara": "stay"}, "slow": {"wilhelm": "door", "clem": "door", "charlotte": "door"}, "friends": {"matilda": "friends", "clem": "friends", "delia": "friends", "charlotte": "friends", "mara": "friends"}, "pigeon": {}}
	var bad := 0
	for k in cases:
		main.save.ended = cases[k]
		main.save.hearts = {"aria": 5, "martin": 9, "wilhelm": 3, "matilda": 4, "clem": 6, "delia": 7, "charlotte": 8, "mara": 2}
		main.save.evenings = 14
		main._last_night()
		var g := 0
		while main._last_key != "" and g < 200:
			g += 1
			if main._waiting_choice:
				main._choices.get_children()[0].emit_signal("pressed")
			else:
				main._advance()
		var lf: Array = main.save.leave_found
		print("%s -> found %s" % [k, lf.has(k)])
		if not lf.has(k): bad += 1
	for id in main.D.ORDER:   # every date has their own line on the together ending
		if String(LN.TOGETHER_LINE.get(id, "")) == "":
			print("no together line for %s" % id)
			bad += 1
	main._new_leave_armed = true
	main._new_leave()
	print("after new leave: evenings %d unchained %s" % [main.save.evenings, main.save.unchained])
	print("last_night_test: %s" % ("PASS" if bad == 0 else "FAIL"))
	return true
