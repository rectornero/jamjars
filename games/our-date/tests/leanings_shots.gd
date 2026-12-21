extends SceneTree
## Pictures for "your guest card steers the evenings" (scripts/features/leanings.gd): Clem's board with your sort of
## place shown three ways (A pen star, B she suggests it, C nothing), then the date there, a flirt line and her gift.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution 1280x720 -s tests/leanings_shots.gd
##   -> /tmp/shots/lean_<A|B|C|date|touch|gift>.png
const Leanings := preload("res://scripts/features/leanings.gd")
const Profile := preload("res://scripts/features/profile.gd")
var main
var t := 0.0
var mark := 0.0
var k := -1
var id := "clem"
const SHOTS := ["A", "B", "C", "date", "touch", "gift"]

func _initialize() -> void:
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
		s.hub_scene[id] = "together"
		s.erase("profile")   # a clean guest card: only the answers below
		s.erase("leanings")
		s.erase("gift_given")
		Profile.set_answer(s, "beach", "skip")
		Profile.set_answer(s, "wish", "creature")
		Profile.set_answer(s, "touch", "hands")
		Profile.set_answer(s, "gift", "note")
		print("your sort of place: ", Leanings.yours(s))
		k = 0
		_go()
	elif k >= 0 and t - mark > (1.4 if k < 3 else 6.0):   # the date lines finish typing first
		var p := "/tmp/shots/lean_%s.png" % SHOTS[k]
		root.get_viewport().get_texture().get_image().save_png(p)
		print("saved ", p)
		k += 1
		if k >= SHOTS.size():
			Leanings.mark_mode = "A"
			return true
		_go()
	return false

func _until_remembered() -> void:
	main._advance()
	var guard := 0
	while guard < 60 and not main._waiting_choice and not main._queue.is_empty() and (main._box == null or String(main._box.remembered) == ""):
		guard += 1
		main._advance()

func _go() -> void:
	mark = t
	var s: Dictionary = main.save
	match SHOTS[k]:
		"A", "B", "C":
			Leanings.mark_mode = {"A": "A", "B": "B", "C": ""}[SHOTS[k]]
			main._pick_place(id)
		"date":
			Leanings.mark_mode = "A"
			s.step[id] = 3
			main._start_date(id, Leanings.yours(s))
			main._queue.push_front(["n", "x"])   # _start_date already showed the first line
			_until_remembered()
		"touch":
			s["ms_leave"] = int(s.get("leaves", 1))
			s["ms_done"] = {id: {"kiss": true}}
			s.evenings = 14
			s.erase("leanings")   # a fresh leave's worth of lines (this save may have kissed already, so touch played above)
			main._start_date(id, "dock")
			main._queue.push_front(["n", "x"])
			_until_remembered()
		"gift":
			s["gift_given"] = {id: ["sea_glass", "yuzu"]}
			s.erase("leanings")
			s.evenings = 16
			main._start_date(id, "bridge")
			main._queue.push_front(["n", "x"])
			_until_remembered()
