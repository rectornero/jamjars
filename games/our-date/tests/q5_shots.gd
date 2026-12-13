extends SceneTree
## Q5 card pictures: the same evening with her places shown three ways (A postcards, B swipe card, C her note).
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution 1280x720 -s tests/q5_shots.gd -- [id] [scene]
##   -> /tmp/shots/q5_<id>_<A|B|C>.png
const Hub := preload("res://scripts/warm/hub.gd")
var main
var t := 0.0
var mark := 0.0
var k := -1
var id := "clem"
var scene := "together"
const MODES := ["A", "B", "C"]

func _initialize() -> void:
	var args: Array = []
	for a in OS.get_cmdline_user_args():
		if not a.begins_with("--"):
			args.append(a)
	if args.size() > 0:
		id = args[0]
	if args.size() > 1:
		scene = args[1]
	DirAccess.make_dir_recursive_absolute("/tmp/shots")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)

func _process(d: float) -> bool:
	t += d
	if k == -1 and t > 0.5:
		main.settings.set_value("text_scale", 1.0)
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
		s.hearts[id] = 10
		if not (s.get("hub_scene") is Dictionary):
			s["hub_scene"] = {}
		s.hub_scene[id] = scene
		k = 0
		_go()
	elif k >= 0 and t - mark > 1.2:
		var p := "/tmp/shots/q5_%s_%s.png" % [id, MODES[k]]
		root.get_viewport().get_texture().get_image().save_png(p)
		print("saved ", p)
		k += 1
		if k >= MODES.size():
			Hub.q5_mode = "A"
			return true
		_go()
	return false

func _go() -> void:
	Hub.q5_mode = MODES[k]
	main._pick_place(id)
	mark = t
