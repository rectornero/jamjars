extends SceneTree
## The "who and where" page with each person's life panel: xvfb-run -a godot --path . -s tests/warm_place_shot.gd -- --shot
var main
var t := 0.0
var i := -1
var ids := ["wilhelm", "martin", "matilda", "aria"]
var mark := 0.0

func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)

func _process(d: float) -> bool:
	t += d
	if i == -1 and t > 0.3:
		main.save = {"name": "Robin", "hearts": {"wilhelm": 12, "martin": 3, "matilda": 9, "aria": 10}, "step": {}, "ended": {}, "evenings": 3, "dates": 0, "tones": {}, "ending": {}, "found": {}, "mg": {}, "leaves": 1, "unchained": false, "leave_found": [], "seed": 3,
			"needs": {"wilhelm": {"rest": 70, "closeness": 82, "hands": 75, "gentle": 60, "intimacy": 60}, "martin": {"rest": 30, "closeness": 40, "quiet": 65, "flock": 20, "intimacy": 10},
				"matilda": {"rest": 45, "closeness": 66, "orders": 100, "kit": 80, "intimacy": 35}, "aria": {"rest": 20, "closeness": 72, "timeoff": 15, "notes": 80, "intimacy": 88}}}
		i = 0
		main._pick_place(ids[0])
		mark = t
	elif i >= 0 and t - mark > 0.8:
		root.get_viewport().get_texture().get_image().save_png("/tmp/warm_place_%s.png" % ids[i])
		print("saved /tmp/warm_place_%s.png" % ids[i])
		i += 1
		if i >= ids.size():
			return true
		main._pick_place(ids[i])
		mark = t
	return false
