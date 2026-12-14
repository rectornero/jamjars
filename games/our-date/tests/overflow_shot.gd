extends SceneTree
## The lens only when her feelings overflow: a date line, then the last-night question (the world goes soft).
##   xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution 1280x720 -s tests/overflow_shot.gd
##   -> /tmp/shots/overflow_before.png, overflow_question.png
var main
var t := 0.0
var step := 0
var mark := 0.0

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/shots")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)

func _process(d: float) -> bool:
	t += d
	if step == 0 and t > 0.5:
		main.save["name"] = "Robin"
		main.save.hearts["aria"] = 18
		main._start_date("aria", D_fav())
		step = 1
		mark = t
	elif step == 1 and t - mark > 1.5:
		root.get_viewport().get_texture().get_image().save_png("/tmp/shots/overflow_before.png")
		main._queue = []
		main._text_lbl.text = "I'm not good at asking for things for me. So I'm asking very fast. Will you stay tonight?"
		main._show_finale_choice("Stay", "Kiss her goodnight at the door")
		step = 2
		mark = t
	elif step == 2 and t - mark > 1.2:
		root.get_viewport().get_texture().get_image().save_png("/tmp/shots/overflow_question.png")
		print("overflow shots saved")
		return true
	return false

func D_fav() -> String:
	return String(load("res://scripts/data.gd").CAST["aria"].fav)
