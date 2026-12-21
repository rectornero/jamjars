extends SceneTree
## Survey of the screens that hold lists (Q5 follow-up): xvfb-run ... -s tests/lists_survey_shots.gd -> /tmp/shots/list_<name>.png
var main
var t := 0.0
var k := -1
var mark := 0.0
var steps := ["calendar", "giftpick", "gifts"]

func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)

func _prep() -> void:
	main.settings.set_value("text_scale", 1.0)
	main.settings.set_value("high_contrast", false)
	var s: Dictionary = main.save
	s["name"] = "Robin"
	s["evenings"] = 14
	for id in ["aria", "delia", "clem", "charlotte", "mara"]:
		s.hearts[id] = 12
		s.step[id] = 4
	s.ended["clem"] = "together"
	s.ending["clem"] = "together"
	s.found["clem"] = ["together"]
	for i in 6:
		main._log_add("Evening %d. A walk on Halcyon Shore." % (i + 1))

func _go(n: String) -> void:
	main._clear()
	match n:
		"shelf": main._shelf()
		"gifts":
			var GD = load("res://scripts/features/gifts_data.gd")
			main.save["gift_known"] = {"aria": {GD.ORDER[0]: "love", GD.ORDER[4]: "love", GD.ORDER[3]: "shrug"}, "clem": {GD.ORDER[2]: "like"}}
			main._gift_page()
		"clues": main._clues()
		"album": main._album()
		"notes": main._notes()
		"calendar": main._shelf(); main.root.add_child(main.Calendar.make_page(main.save))
		"voicemail": main._shelf(); main.root.add_child(main.Calls.make_voicemail_page(main.save, {"text_scale": 1.0, "reduced": true}))
		"gacha": main._open_gacha(true)
		"picker": main._pick_date()
		"settings": main._settings()
		"hublist": main.save["hub_list"] = true; main._pick_place("aria")
		"pocket": main._pocket()
		"giftpick", "giftpick15":
			var G = load("res://scripts/features/gifts.gd")
			var GD = load("res://scripts/features/gifts_data.gd")
			for i in 7:
				G.add(main.save, GD.ORDER[i * 3], 1 + i % 2)
			main.save["gift_known"] = {"aria": {GD.ORDER[0]: "love", GD.ORDER[3]: "shrug"}}
			main._pick_place("aria")
			main.root.add_child(G.make_picker(main.save, "aria", 1.5 if n == "giftpick15" else 1.0))
		"result":
			main._date_id = "aria"; main._place = "shore"; main._scene = {"title": "A Walk"}; main._gained = 3
			main._result_card("aria", 5)

func _process(d: float) -> bool:
	t += d
	if k == -1 and t > 0.6:
		_prep()
		k = 0
		_go(steps[0])
		mark = t
	elif k >= 0 and t - mark > 0.8:
		root.get_viewport().get_texture().get_image().save_png("/tmp/shots/list_%s.png" % steps[k])
		print("saved ", steps[k])
		k += 1
		if k >= steps.size():
			return true
		_go(steps[k])
		mark = t
	return false
