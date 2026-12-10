extends SceneTree
## Every feature can be reached during an evening (Nero 8 Dec 20:10: "wire the code to allow the player to access all the features").
##   godot --headless --path . -s tests/reach_test.gd
## Picker: Ship's Log -> shelf (its pages) -> Back -> picker. Room: each of the three places has its things,
## Ship's Log from the room -> Back -> the same room.
var main
var fails := 0
var checks := 0

func _ok(c: bool, what: String) -> void:
	checks += 1
	if not c:
		fails += 1
		print("FAIL ", what)

func _texts(n: Node, out: Array) -> Array:
	if n is Button or n is Label:
		out.append(String(n.text))
	for c in n.get_children():
		_texts(c, out)
	return out

func _find_button(n: Node, prefix: String) -> Button:
	if n is Button and String(n.text).begins_with(prefix):
		return n
	for c in n.get_children():
		var b := _find_button(c, prefix)
		if b != null:
			return b
	return null

func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)

var done := false
func _process(_d: float) -> bool:
	if done:
		return true
	done = true
	main.settings.set_value("text_scale", 1.0)
	var s: Dictionary = main.save
	s["name"] = "Robin"
	s["evenings"] = 4
	s["hub_list"] = false
	# skip the morning: breakfast eaten, tonight's note read (a call is never due once it's morning)
	var day := "%d:%d" % [int(s.get("leaves", 1)), int(s.get("evenings", 0))]
	s["breakfast_day"] = day
	s["afternoon_day"] = day   # one game: the afternoon on the ship is done too
	var nk: String = load("res://scripts/features/notes.gd").KEY
	if not (s.get(nk) is Dictionary):
		s[nk] = {}
	s[nk]["day"] = day
	main._pick_date()
	var log := _find_button(main.root, "Ship's Log")
	_ok(log != null, "picker has a Ship's Log button")
	if log == null:
		return _end()
	log.pressed.emit()
	var t := " | ".join(_texts(main.root, []))
	for want in ["Notes (", "Clues", "What they like", "Calendar", "Moments album", "Guest card", "Keepsake Capsule"]:
		_ok(t.contains(want), "shelf has " + want)
	var back := _find_button(main.root, "Back")
	back.pressed.emit()
	t = " | ".join(_texts(main.root, []))
	_ok(t.contains("Who will you ask out?"), "shelf Back returns to the picker")
	for id in ["aria", "delia", "clem"]:
		var kinds_all := {}
		for sc in ["together", "life", "rest"]:
			if not (s.get("hub_scene") is Dictionary):
				s["hub_scene"] = {}
			s.hub_scene[id] = sc
			main._pick_place(id)
			var hub = main.warm.hub_page
			_ok(hub != null and is_instance_valid(hub), "%s %s: room page" % [id, sc])
			if hub == null:
				continue
			var kinds := {}
			for o in hub.options:
				kinds[o.kind] = true
				kinds_all[o.kind] = true
			for k in ["back", "list", "log", "hint", "move"]:
				_ok(kinds.has(k), "%s %s: %s" % [id, sc, k])
			_ok(hub.options.all(func(o): return Rect2(Vector2.ZERO, Vector2(1280, 720)).encloses(Rect2(o.position, o.size))), "%s %s: every option on screen" % [id, sc])
		for k in ["go", "help", "rest", "mini", "night", "item"]:
			_ok(kinds_all.has(k), "%s: %s somewhere in the three places" % [id, k])
		# the log from the room comes back to the room
		s.hub_scene[id] = "rest"
		main._pick_place(id)
		main.warm.hub_page.log_open.emit()
		var bk := _find_button(main.root, "Back")
		_ok(bk != null, "%s: shelf from the room" % id)
		if bk != null:
			bk.pressed.emit()
			_ok(main.warm.hub_page != null and is_instance_valid(main.warm.hub_page) and main.warm.hub_page.is_inside_tree(), "%s: shelf Back returns to the room" % id)
	return _end()

func _end() -> bool:
	print("reach_test: %d checks, %s" % [checks, "PASS" if fails == 0 else "%d FAIL" % fails])
	return true
