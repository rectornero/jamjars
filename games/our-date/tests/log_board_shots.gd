extends SceneTree
## The Ship's Log board (Q5 follow-up, 21 Dec): front spread, then one postcard turned over in mode A and B,
## at text 1.0 and 1.5.  xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution 1280x720 -s tests/log_board_shots.gd
##   -> /tmp/shots/board_<text>_<what>.png
const LB := preload("res://scripts/ui/log_board.gd")
var main
var t := 0.0
var mark := 0.0
var jobs: Array = []
var k := -1

func _initialize() -> void:
	for ts in [1.0, 1.5]:
		for what in ["front", "A_aria", "B_aria", "A_clem", "B_clem", "front_unmet", "front_armed"]:
			jobs.append([ts, what])
	main = load("res://main.tscn").instantiate()
	root.add_child(main)

func _prep(ts: float, unmet: bool) -> void:
	main.settings.set_value("text_scale", ts)
	main.settings.set_value("high_contrast", false)   # other QA scripts leave it on in the settings file
	main.settings.set_value("reduce_motion", true)    # the postcard turns at once
	var s: Dictionary = main.save
	s["name"] = "Robin"
	s["evenings"] = 14
	s["leaves"] = 2
	s.hearts = {}
	s.step = {}
	s.ended = {}
	s.ending = {}
	s.found = {}
	var ids := ["aria", "delia", "clem", "charlotte", "mara"]
	for i in ids.size():
		if unmet and i > 1:
			continue
		s.hearts[ids[i]] = [12, 7, 21, 4, 9][i]
		s.step[ids[i]] = [4, 2, 10, 1, 3][i]
	if not unmet:
		s.ended["clem"] = "stay"
		s.ending["clem"] = "stay_playful"
		s.found["clem"] = ["stay_playful", "door", "story_closeness"]
		s.found["aria"] = ["door"]
		s["leave_found"] = ["together", "slow"]
		for id in ["k_clip", "k_shell", "k_cup", "k_bell", "k_feather"]:
			main.gacha.owned[id] = 1
	else:
		s["leave_found"] = []

func _go(j: Array) -> void:
	_prep(j[0], j[1] == "front_unmet")
	var what: String = j[1]
	LB.mode = "B" if what.begins_with("B") else "A"
	main._new_leave_armed = false
	main._shelf()
	if what == "front_armed":
		main._new_leave()   # the first press only asks
	if what.find("_") == 1:
		var b = board()
		b._turn(what.substr(2))
		print("turned ", what, " ", b.is_turned())

## The live board (the previous screen's one can still be in the tree, queued for deletion).
func board():
	for c in main.root.get_children():
		if c.get_script() == LB and not c.is_queued_for_deletion():
			return c
	return null

func _process(d: float) -> bool:
	t += d
	if k == -1 and t > 0.6:
		k = 0
		_go(jobs[0])
		mark = t
	elif k >= 0 and t - mark > 1.3:
		var j: Array = jobs[k]
		var bb = board()
		print("at shot ", j, " ", bb.is_turned() if bb else "no board")
		root.get_viewport().get_texture().get_image().save_png("/tmp/shots/board_%s_%s.png" % [str(j[0]), j[1]])
		print("saved ", j)
		k += 1
		if k >= jobs.size():
			LB.mode = "A"
			return true
		_go(jobs[k])
		mark = t
	return false
