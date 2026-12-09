extends SceneTree
## A tour of the evening for the test release: the picker, then each person's three places.
##   xvfb-run -a godot --path . -s tests/op_tour_shot.gd -- [ids...]   -> /tmp/shots/tour_<id>_<scene>.png
var main
var t := 0.0
var mark := 0.0
var steps: Array = []
var k := -1

func _initialize() -> void:
	var ids: Array = []
	for a in OS.get_cmdline_user_args():
		if not a.begins_with("--"):
			ids.append(a)
	if ids.is_empty():
		ids = ["aria", "delia", "clem"]
	steps.append(["picker", ""])
	for id in ids:
		for sc in ["together", "life", "rest"]:
			steps.append([id, sc])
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
		for id in ["aria", "delia", "clem"]:
			s.hearts[id] = 10
		k = 0
		_go()
	elif k >= 0 and t - mark > 1.0:
		var st: Array = steps[k]
		var nm := "picker" if st[0] == "picker" else "%s_%s" % [st[0], st[1]]
		root.get_viewport().get_texture().get_image().save_png("/tmp/shots/tour_%s.png" % nm)
		print("saved ", nm)
		k += 1
		if k >= steps.size():
			return true
		_go()
	return false

func _go() -> void:
	var st: Array = steps[k]
	if st[0] == "picker":
		main._pick_date()
	else:
		if not (main.save.get("hub_scene") is Dictionary):
			main.save["hub_scene"] = {}
		main.save.hub_scene[st[0]] = st[1]
		main._pick_place(st[0])
	mark = t
