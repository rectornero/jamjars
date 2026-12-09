extends SceneTree
## The evening page (scripts/warm/hub.gd): wired through main, keyboard, blocked choices, list view and
## back, layout at every text size. Run: godot --headless --path . -s tests/warm_hub_test.gd -- --shot

const Hub := preload("res://scripts/warm/hub.gd")
const Stub := preload("res://tests/warm_hub_stub.gd")
const Figure := preload("res://scripts/warm/hub_figure.gd")

var main
var f := 0
var fails := 0
var stage := 0
var wait_until := 0
var got: Array = []


func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)


func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", what)


func _key(target: Node, code: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	target._unhandled_key_input(e)


func _opt(hub: Control, kind: String) -> Control:
	for o in hub.options:
		if o.kind == kind:
			return o
	return null


func _page() -> Control:
	var h = main.warm.hub_page
	return h if h != null and is_instance_valid(h) and not h.is_queued_for_deletion() and h.is_inside_tree() else null


func _save_for_clem(open: bool, scene := "together") -> void:
	main.save["hub_scene"] = {"clem": scene}
	main.save.name = "Robin"
	main.save.hearts = {"clem": 9 if open else 2}
	main.save.needs = {}
	main.save["nights"] = {}
	main.save["opps"] = {"clem": 1 if open else 0}
	main.save.mg = {}
	main.save.erase("hub_list")
	var nd: Dictionary = main.N.get_needs(main.save, "clem")
	for k in nd:
		nd[k] = 80 if open else 30


func _process(_d: float) -> bool:
	f += 1
	if f < wait_until:
		return false
	match stage:
		0:
			if f < 3:
				return false
			# 1. Clem's page comes up in her room, with every choice of the old page on it
			_save_for_clem(false)
			main._pick_place("clem")
			stage = 1
			wait_until = f + 2
		1:
			var hub := _page()
			check(hub != null, "clem: the evening page is shown")
			if hub == null:
				return _done()
			var gos := 0
			for o in hub.options:
				if o.kind == "go":
					gos += 1
			var extra: int = main.Resort.open_places(main.save).size() + (1 if main.Plans.ready(main.save, "clem") else 0)
			check(gos == main.D.PLACE_ORDER.size() + 2 + extra, "clem: one option per place, plus her seaside spot and hot spring, the open resort places and her plan (%d)" % gos)
			for k in ["move", "back", "list"]:
				check(_opt(hub, k) != null, "clem: has %s" % k)
			var nums: Array = []
			var moves := 0
			var items := 0
			for o in hub.options:
				if o.num > 0:
					nums.append(o.num)
				if o.kind == "move":
					moves += 1
				if o.kind == "item":
					items += 1
			check(moves == 2, "clem: the together place has a way to each of the other two (%d)" % moves)
			check(items == 1, "clem: one thing of hers to ask about in each place (%d)" % items)
			check(nums.size() == gos + moves + items and nums.max() == nums.size(), "clem: numbered 1..%d" % nums.size())
			# her life place holds help and the game; her rest place holds rest and the night
			hub.go_to("life")
			check(_opt(hub, "help") != null and _opt(hub, "mini") != null and _opt(hub, "go") == null, "clem: her life place has help and the game")
			hub.go_to("rest")
			check(_opt(hub, "rest") != null and _opt(hub, "night") != null, "clem: her rest place has rest and the night")
			check(String(main.save.get("hub_scene", {}).get("clem", "")) == "rest", "clem: the place you walked to is remembered")
			# 2. the night is closed: choosing it says why, in her voice, and goes nowhere
			var n := _opt(hub, "night")
			check(n.blocked, "clem: night blocked when the gate is closed")
			n.choose()
			check(hub.card.shown() and hub.card.a != "", "clem: blocked night shows the reason")
			var conds: Array = main.N.conditions("clem", main.save)
			check(hub.card.a == String(conds[0][2]), "clem: reason is the first unmet condition's line")
			check(main._kind != "night", "clem: blocked night starts nothing")
			# 3. keyboard: Tab focuses the first option, the numbers choose
			_key(hub, KEY_TAB)
			check(root.get_viewport().gui_get_focus_owner() == hub.options[0], "clem: Tab focuses the first option")
			check(hub.options[0].show_num, "clem: Tab shows the number keys")
			# 4. list view, then back to the room
			_opt(hub, "list").choose()
			stage = 2
			wait_until = f + 2
		2:
			check(bool(main.save.get("hub_list", false)), "list: remembered in the save")
			check(_page() == null, "list: the room page is gone")
			var chip: Button = null
			for c in main.root.get_children():
				if c is Button and c.text == "Room view" and not c.is_queued_for_deletion():
					chip = c
			check(chip != null, "list: a Room view chip is on the old page")
			if chip != null:
				chip.pressed.emit()
			stage = 3
			wait_until = f + 2
		3:
			check(_page() != null, "room view: back in the room")
			check(not bool(main.save.get("hub_list", false)), "room view: remembered")
			# 5. an open night goes to main's own night (number key)
			_save_for_clem(true, "rest")
			main._pick_place("clem")
			stage = 4
			wait_until = f + 2
		4:
			var hub := _page()
			check(hub != null, "clem open: page shown")
			if hub == null:
				return _done()
			var n := _opt(hub, "night")
			check(not n.blocked and n.lit > 0.5, "clem open: night is open and lit")
			_key(hub, KEY_0 + n.num)
			stage = 5
			wait_until = f + 2
		5:
			check(main._kind == "night", "clem open: number key starts the night (kind %s)" % main._kind)
			# 6. help goes to main's own care scene
			_save_for_clem(false, "life")
			main._pick_place("clem")
			stage = 6
			wait_until = f + 2
		6:
			var hub := _page()
			if hub != null:
				_opt(hub, "help").choose()
			stage = 7
			wait_until = f + 2
		7:
			check(main._kind == "help", "clem: Help starts her care scene (kind %s)" % main._kind)
			# 7. a date at her favourite place
			main.save["hub_scene"] = {"clem": "together"}
			main._pick_place("clem")
			stage = 8
			wait_until = f + 2
		8:
			var hub := _page()
			if hub != null:
				for o in hub.options:
					if o.kind == "go" and o.key == String(main.D.CAST.clem.fav):
						o.choose()
			stage = 9
			wait_until = f + 2
		9:
			check(main._place == String(main.D.CAST.clem.fav) and main._kind != "", "clem: a place starts a date there (place %s)" % main._place)
			# 8. the first four have rooms too
			main.save.erase("hub_list")
			main._pick_place("aria")
			stage = 10
			wait_until = f + 2
		10:
			check(_page() != null and _page().ctx.get("room", "") == "aria", "aria: her own room (the hall)")
			check(not Hub.has_room("nobody"), "someone without a room keeps the old page")
			# 9. Esc goes back to the Ship's Log
			main._pick_place("clem")
			stage = 11
			wait_until = f + 2
		11:
			var hub := _page()
			if hub != null:
				_key(hub, KEY_ESCAPE)
			stage = 12
			wait_until = f + 2
		12:
			check(_page() == null, "Esc leaves the page")
			# 10. every new date opens in their own room; flat "art coming" figures give way to the stand-in
			for id in main.D.ORDER:
				if not main.D.CAST.has(id):
					continue
				main._pick_place(id)
				var hub := _page()
				check(hub != null, "%s: the evening page is shown" % id)
				if hub != null:
					var placeholder: bool = Figure.flat(load("res://assets/figures/%s_neutral.png" % id))
					check(hub.figure.painted() == not placeholder, "%s: painted %s, placeholder %s" % [id, hub.figure.painted(), placeholder])
			check(not Figure.flat(load("res://assets/figures/aria_neutral.png")), "a painted figure is not flat")
			_layout()
			return _done()
	return false


## Every room at every text size: options stay on screen, don't sit on each other or on the face.
func _layout() -> void:
	for id in Stub.NAMES:
		for sc in [1.0, 1.25, 1.5]:
			for open in [false, true]:
				for place in ["life", "together", "rest"]:
					var hub: Control = Hub.new()
					hub.size = Vector2(1280, 720)
					var cx: Dictionary = Stub.ctx(id, open)
					cx["scene"] = place
					hub.setup(cx, Stub.fonts(), false, sc, false)
					root.add_child(hub)
					var screen := Rect2(0, 0, 1280, 720)
					var head: Rect2 = hub.figure.head()
					var rects: Array = []
					for o in hub.options:
						var r := Rect2(o.position, o.size)
						check(screen.encloses(r), "%s x%.2f: %s '%s' on screen %s" % [id, sc, o.kind, o.title, r])
						if o.kind in ["go", "help", "rest", "mini", "night", "item", "diary"]:
							check(not r.grow(-4).intersects(head), "%s x%.2f: %s '%s' clear of the face" % [id, sc, o.kind, o.title])
							var want: Vector2 = o.wanted()
							check(want.x <= r.size.x + 1.0 or o.size_main <= 14, "%s x%.2f: '%s' fits (%d < %d)" % [id, sc, o.title, int(r.size.x), int(want.x)])
							rects.append([o, r])
					for a in rects.size():
						for b in range(a + 1, rects.size()):
							var ra: Rect2 = rects[a][1]
							var rb: Rect2 = rects[b][1]
							var inter := ra.intersection(rb)
							var small := minf(ra.get_area(), rb.get_area())
							check(inter.get_area() < 0.2 * small, "%s x%.2f: '%s' and '%s' overlap %d%%" % [id, sc, rects[a][0].title, rects[b][0].title, int(100.0 * inter.get_area() / small)])
					hub.free()


func _done() -> bool:
	print("warm_hub_test: ", "PASS" if fails == 0 else "FAIL %d" % fails)
	quit(fails)
	return true
