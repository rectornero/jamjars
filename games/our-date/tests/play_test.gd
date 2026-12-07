extends SceneTree
## Plays every route start to end through the real screens (headless): godot --headless --path . -s tests/play_test.gd -- --shot
var main
var frames := 0

func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)

func _process(_d: float) -> bool:
	frames += 1
	if frames != 3:
		return false
	main.save = {"name": "Tester", "hearts": {}, "step": {}, "ended": {}, "evenings": 0, "dates": 0, "tones": {}, "ending": {}, "found": {}, "mg": {}, "seed": 3}
	for id in ["aria", "matilda", "wilhelm", "martin", "clem", "delia", "charlotte", "mara"]:
		for ev in 9:
			main._start_date(id, main.D.CAST[id].fav)
			var guard := 0
			while guard < 400:
				guard += 1
				if main._box == null and main._scene.get("finale", false) and main._finale_choice == "stay":
					# Lights Out is running: finish it
					var found := false
					for c in main.root.get_children():
						if c.has_method("_finish") and not c._done:
							c._finish()
							found = true
					if found:
						continue
					break
				if _keep_gift():
					continue
				if main._waiting_choice:
					var bs = main._choices.get_children().filter(func(b): return not b.is_queued_for_deletion())
					# pick the warmest option by label lookup is not needed: press the first button
					bs[0].emit_signal("pressed")
					continue
				if main._box == null:
					break
				main._advance()
		print("%s: %d hearts, step %d, ended %s, ending %s (%s), tone %s" % [id, main.hearts(id), main.step(id), main.save.ended.get(id, "-"), main.save.ending.get(id, "-"), main.ending_name(id, main.save.ending.get(id, "")), main.tone(id)])
	print("play_test done")
	return true


## v1.4: the gift picker (scripts/features/gifts.gd Picker) can open at the end of an evening; keep the gift.
func _keep_gift() -> bool:
	for c in main.root.get_children():
		if c.get("keep") is Button and c.has_signal("picked") and not c.is_queued_for_deletion():
			c.keep.emit_signal("pressed")
			return true
	return false
