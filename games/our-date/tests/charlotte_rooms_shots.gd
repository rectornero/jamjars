extends SceneTree
## Charlotte's three painted places (13 Dec): life, together, rest, one screenshot each.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution 1280x720 -s tests/charlotte_rooms_shots.gd -- [id]
##   -> /tmp/shots/rooms_<id>_<scene>.png
var main
var t := 0.0
var mark := 0.0
var k := -1
var id := "charlotte"
const SCENES := ["life", "together", "rest"]

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if not a.begins_with("--"):
			id = a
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
		k = 0
		_go()
	elif k >= 0 and t - mark > 1.4:
		var p := "/tmp/shots/rooms_%s_%s.png" % [id, SCENES[k]]
		root.get_viewport().get_texture().get_image().save_png(p)
		print("saved ", p)
		k += 1
		if k >= SCENES.size():
			return true
		_go()
	return false

func _go() -> void:
	main.save.hub_scene[id] = SCENES[k]
	main._pick_place(id)
	mark = t
