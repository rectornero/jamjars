extends SceneTree
## The warm date screen, mid-gesture: xvfb-run -a godot --path . -s tests/warm_date_shot.gd -- --shot
## Writes /tmp/warm_date_*.png and checks that a hold picks its option.
var main
var t := 0.0
var stage := 0
var card
var mark := 0.0
var fails := 0

func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)

func _shot(p: String) -> void:
	root.get_viewport().get_texture().get_image().save_png(p)
	print("saved ", p)

func _to_choice() -> void:
	var guard := 0
	while not main._waiting_choice and not main._queue.is_empty() and guard < 200:
		guard += 1
		main._advance()

func _cards() -> Array:
	return main._choices.get_children().filter(func(c): return not c.is_queued_for_deletion())

func _process(d: float) -> bool:
	t += d
	match stage:
		0:
			if t > 0.2:
				main.save = {"name": "Robin", "hearts": {"wilhelm": 9}, "step": {}, "ended": {}, "evenings": 0, "dates": 0, "tones": {}, "ending": {}, "found": {}, "mg": {}, "seed": 3}
				main._start_date("wilhelm", main.D.CAST["wilhelm"].fav)
				_to_choice()
				stage = 1; mark = t
		1:
			if t - mark > 0.6:
				_shot("/tmp/warm_date_1_choices.png")
				for c in _cards():
					if int(c.o[1]) == 2:
						c.emit_signal("pressed")
						break
				_to_choice()
				stage = 2; mark = t
		2:
			if t - mark > 0.5:
				for c in _cards():
					if c.kind == "hold":
						card = c
				if card == null:
					print("FAIL: no hold card"); fails += 1; stage = 9
				else:
					card.hovered = true
					card.holding = true
					stage = 3; mark = t
		3:
			if t - mark > 0.8:
				_shot("/tmp/warm_date_2_holding.png")
				stage = 4; mark = t
		4:
			if not main._waiting_choice:
				print("hold picked its option: ok")
				stage = 5; mark = t
			elif t - mark > 4.0:
				print("FAIL: hold never completed"); fails += 1; stage = 9
		5:
			if t - mark > 0.4:
				main._advance()
				stage = 6; mark = t
		6:
			if t - mark > 1.3:
				_shot("/tmp/warm_date_3_after.png")
				stage = 9
		9:
			print("warm_date_shot: %s" % ("PASS" if fails == 0 else "FAIL"))
			return true
	return false
