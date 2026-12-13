extends SceneTree
## Q4 card pictures: A the short checking-in card, B the full seven-page card, C a guest-card question asked on a date.
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution 1280x720 -s tests/q4_shots.gd -> /tmp/shots/q4_<A|B|C>.png
const Profile := preload("res://scripts/features/profile.gd")
var main
var t := 0.0
var mark := 0.0
var k := -1
const MODES := ["A", "B", "C"]

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/shots")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)

func _process(d: float) -> bool:
	t += d
	if k == -1 and t > 0.5:
		main.settings.set_value("text_scale", 1.0)
		main.save["name"] = "Robin"
		k = 0
		_go()
	elif k >= 0 and t - mark > 1.2:
		var p := "/tmp/shots/q4_%s.png" % MODES[k]
		root.get_viewport().get_texture().get_image().save_png(p)
		print("saved ", p)
		k += 1
		if k >= MODES.size():
			Profile.q4_short = true
			return true
		_go()
	return false

func _go() -> void:
	mark = t
	match MODES[k]:
		"A", "B":
			Profile.q4_short = MODES[k] == "A"
			main._guest_card(true)
		"C":
			main.save.hearts["clem"] = 6
			main._start_date("clem", "pier")
			var q: Dictionary = Profile.question("sound")
			var choices: Array = []
			for o in q.a:
				choices.append([o[1], 0, [["s", "bright", "Noted. On the board, in chalk."]], {}])
			main._queue = [["s", "bright", "Quick one for the board, since the desk never asked. Favourite sound? Mine is a till drawer opening."], ["c", choices]]
			main._advance()
			var guard := 0
			while not main._waiting_choice and not main._queue.is_empty() and guard < 50:
				guard += 1
				main._advance()
			main._name_lbl.text = "Clem"   # keep her question on the letter while the answers show
			main._text_lbl.text = "Quick one for the board, since the desk never asked. Favourite sound? Mine is a till drawer opening."
