extends SceneTree
## One small thing touched in every painted place (pen ring, her glance, her line), plus the hint dots:
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution 1280x720 -s tests/nooks_shots.gd
##   -> /tmp/shots/nooks/<id>_<scene>.png, /tmp/shots/nooks/hints_<id>_<scene>.png
const Hub := preload("res://scripts/warm/hub.gd")
const Nooks := preload("res://scripts/warm/nooks.gd")
var main
var t := 0.0
var mark := 0.0
var k := -1
var tapped := false
var jobs: Array = []


func _initialize() -> void:
	for id in ["aria", "clem", "delia", "charlotte", "mara"]:
		for sc in ["life", "together", "rest"]:
			jobs.append([id, sc, ""])
	jobs.append(["clem", "life", "hints"])
	jobs.append(["delia", "together", "hints"])
	DirAccess.make_dir_recursive_absolute("/tmp/shots/nooks")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)


func _process(d: float) -> bool:
	t += d
	if k == -1 and t > 0.5:
		var s: Dictionary = main.save
		s["name"] = "Robin"
		s["evenings"] = 12
		s["hub_list"] = false
		var day := "%d:%d" % [int(s.get("leaves", 1)), int(s.get("evenings", 0))]
		s["breakfast_day"] = day
		var nk: String = load("res://scripts/features/notes.gd").KEY
		if not (s.get(nk) is Dictionary):
			s[nk] = {}
		s[nk]["day"] = day
		s["hub_scene"] = {}
		s.erase("nooks")
		for j in jobs:
			s.hearts[j[0]] = 6
		Hub.depth_mode = "A"
		Hub.depth_pointer = Vector2(0.2, 0.1)
		k = 0
		_go()
	elif k >= 0 and not tapped and t - mark > 1.0:
		var hub = main.warm.hub_page
		tapped = true
		if jobs[k][2] == "hints":
			hub._show_keys()
		else:
			var list: Array = hub.nooks
			var n: Dictionary = list[(k * 2) % list.size()]   # a different one in each place
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = true
			e.position = (n.rect as Rect2).get_center()
			hub._gui_input(e)
		mark = t
	elif k >= 0 and tapped and t - mark > 0.7:
		var p := "/tmp/shots/nooks/%s%s_%s.png" % ["hints_" if jobs[k][2] == "hints" else "", jobs[k][0], jobs[k][1]]
		root.get_viewport().get_texture().get_image().save_png(p)
		k += 1
		if k >= jobs.size():
			Hub.depth_pointer = Vector2.ZERO
			print("nooks_shots: %d shots" % jobs.size())
			return true
		_go()
	return false


func _go() -> void:
	main.save.hub_scene[jobs[k][0]] = jobs[k][1]
	main._pick_place(jobs[k][0])
	mark = t
	tapped = false
