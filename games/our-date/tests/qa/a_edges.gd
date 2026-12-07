extends SceneTree
var main
var f := 0
var E
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	E = load("res://tests/qa/a_endings.gd").new()
func _process(_d: float) -> bool:
	f += 1
	if f != 3:
		return false
	E.main = main
	var D = main.D
	# 1. door, then the next evening with the same person
	for id in D.ORDER:
		E.fresh()
		for i in 6:
			E.play_evening(id, D.CAST[id].fav, {"want": "max", "tone": "", "finale": "door"})
		var nt: String = main._next_title(id)
		main._start_date(id, D.CAST[id].fav)
		print("DOOR %s: ended=%s step=%d next card='%s' next scene='%s' (epilogue='%s')" % [id, main.save.ended[id], main.step(id), nt, main._scene.title, D.epilogue(id).title])
	# 2. games together after route ends
	E.fresh()
	for i in 6:
		E.play_evening("aria", "shore", {"want": "max", "tone": "", "finale": "stay"})
	main._mini_done("aria", 3)
	E.play_evening("aria", "shore", {"want": "max", "tone": "", "finale": "stay"})
	E.play_evening("aria", "shore", {"want": "max", "tone": "", "finale": "stay"})
	main._pick_place("aria")
	var mb_disabled := false
	var stack: Array = [main.root]
	while not stack.is_empty():
		var n = stack.pop_back()
		if n is Button and n.text.begins_with("You've already done"):
			mb_disabled = n.disabled
			print("GAME BUTTON after route + 2 more evenings: '%s' disabled=%s" % [n.text, n.disabled])
		for c in n.get_children(): stack.append(c)
	main._mini_done("aria", 3)
	E.play_evening("aria", "shore", {"want": "max", "tone": "", "finale": "stay"})
	E.play_evening("aria", "shore", {"want": "max", "tone": "", "finale": "stay"})
	main._pick_place("aria")
	stack = [main.root]
	while not stack.is_empty():
		var n = stack.pop_back()
		if n is Button and n.text.contains("together") or (n is Button and n.text.begins_with("You've")):
			print("GAME BUTTON (2nd post-route game, +2 quiet evenings): '%s' disabled=%s step=%d mg=%s" % [n.text, n.disabled, main.step("aria"), str(main.save.mg)])
		for c in n.get_children(): stack.append(c)
	# 3. 17 hearts entering the finale at the favourite place
	E.fresh()
	var r: Array = D.route("matilda")
	main.save.step["matilda"] = r.size() - 1
	main.save.hearts["matilda"] = D.FINALE_HEARTS - 1
	print("FINALE CARD at 17: '%s'" % main._next_title("matilda"))
	E.play_evening("matilda", D.CAST.matilda.fav, {"want": "max", "tone": "", "finale": "stay"})
	print("17 hearts + favourite place at finale -> ended=%s hearts after=%d" % [main.save.ended.get("matilda"), main.hearts("matilda")])
	# 4. replay of a found ending from the shelf (runtime errors?)
	E.fresh()
	for i in 6:
		E.play_evening("wilhelm", "dock", {"want": "max", "tone": "", "finale": "stay"})
	main._shelf()
	print("SHELF OK")
	return true
