extends SceneTree
## Depth pick card (Nero 14 Dec, "no field depth"): the same evening flat, A (paper theatre) and B (lens),
## plus A with the pointer far left and far right to show the drift.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution 1280x720 -s tests/depth_shots.gd -- [id] [scene]
##   -> /tmp/shots/depth_<id>_<shot>.png
const Hub := preload("res://scripts/warm/hub.gd")
var main
var t := 0.0
var mark := 0.0
var k := -1
var id := "aria"
var scene := "life"
const SHOTS := [["flat", "flat", Vector2.ZERO], ["A", "A", Vector2(0.001, 0)], ["A_left", "A", Vector2(-1, -0.3)],
	["A_right", "A", Vector2(1, 0.3)], ["A_lean", "A", Vector2(0.3, 0.1)], ["B", "B", Vector2.ZERO]]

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
	elif k >= 0 and t - mark > 0.8 and t - mark < 0.85 and SHOTS[k][0] == "A_lean":
		var hub = main.warm.hub_page
		for o in hub.options:
			if o.kind == "mini":
				hub._on_hover(true, o)
	elif k >= 0 and t - mark > 1.6:
		var p := "/tmp/shots/depth_%s_%s.png" % [id, SHOTS[k][0]]
		root.get_viewport().get_texture().get_image().save_png(p)
		print("saved ", p)
		k += 1
		if k >= SHOTS.size():
			Hub.depth_mode = "flat"
			Hub.depth_pointer = Vector2.ZERO
			return true
		_go()
	return false

func _go() -> void:
	Hub.depth_mode = SHOTS[k][1]
	Hub.depth_pointer = SHOTS[k][2]
	main._pick_place(id)
	mark = t
