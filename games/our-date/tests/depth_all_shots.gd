extends SceneTree
## Every painted place in the paper theatre, the pointer pushed hard right (worst case for edges):
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution 1280x720 -s tests/depth_all_shots.gd
##   -> /tmp/shots/depth_all/<id>_<scene>.png
const Hub := preload("res://scripts/warm/hub.gd")
var main
var t := 0.0
var mark := 0.0
var k := -1
var jobs: Array = []

func _initialize() -> void:
	for id in ["aria", "clem", "delia", "charlotte", "mara"]:
		for sc in ["life", "together", "rest"]:
			jobs.append([id, sc])
	DirAccess.make_dir_recursive_absolute("/tmp/shots/depth_all")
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
		if not (s.get("hub_scene") is Dictionary):
			s["hub_scene"] = {}
		for j in jobs:
			s.hearts[j[0]] = 10
		Hub.depth_mode = "A"
		Hub.depth_pointer = Vector2(1, 0.4)
		k = 0
		_go()
	elif k >= 0 and t - mark > 1.3:
		var p := "/tmp/shots/depth_all/%s_%s.png" % jobs[k]
		root.get_viewport().get_texture().get_image().save_png(p)
		k += 1
		if k >= jobs.size():
			Hub.depth_pointer = Vector2.ZERO
			print("depth_all: %d shots" % jobs.size())
			return true
		_go()
	return false

func _go() -> void:
	main.save.hub_scene[jobs[k][0]] = jobs[k][1]
	main._pick_place(jobs[k][0])
	mark = t
