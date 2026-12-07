extends SceneTree
## Screens of the Shed minigames 4 to 6 inside the real main scene, to PNG.
## xvfb-run godot --path . -s tests/minigames_shot.gd -- out=/tmp
var main
var mg
var f := 0
var out := "/tmp"
var plan := [["thorn_toss", "nightshade", "B", 1], ["crowd_surf", "daisy", "W", 0], ["glass_scream", "fern", "BF", 2]]
var k := 0
var finished := {}
func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _save(p: String) -> void:
	var img := root.get_texture().get_image()
	img.save_png(p)
	print("saved ", p)
func _start_game() -> void:
	var e: Array = plan[k]
	var g = main.g if main.g != null else null
	var c := {"type": "plant", "species": e[1], "graft": "", "form": e[2], "scars": e[3], "still": 0, "water": 2, "wilt": 0, "fury": 0}
	mg = load("res://scripts/minigames/%s.gd" % e[0]).new()
	main.add_child(mg)
	mg.setup(main, c)
	mg.finished.connect(func(r): finished[e[0]] = r)
func _process(_d: float) -> bool:
	f += 1
	if f == 10:
		main.save.greenhouse = true
		main._start(false)
		_start_game()
	var base := 20 + k * 400
	if f == base + 30:
		_save("%s/mg_%s_intro.png" % [out, plan[k][0]])
		mg.play_now()
	if f > base + 30 and f < base + 330 and mg.state == "play":
		_bot()
	if f == base + 140:
		_save("%s/mg_%s_play.png" % [out, plan[k][0]])
	if f == base + 330:
		if mg.state != "end":
			mg.end_round()
	if f == base + 380:
		_save("%s/mg_%s_end.png" % [out, plan[k][0]])
		mg._leave(false)
		mg.queue_free()
		k += 1
		if k >= plan.size():
			print("results ", finished)
			return true
		_start_game()
	return false
func _bot() -> void:
	match plan[k][0]:
		"thorn_toss":
			if mg.cool <= 0.0 and mg.shots.is_empty():
				for c in mg.cans:
					if not c.down:
						mg.aim = mg.can_rect(c).get_center()
						mg.mouse = mg.aim
						break
				mg.fire()
		"crowd_surf":
			if mg.grounded and mg.to_edge() <= mg.timing_window() * 0.5:
				mg._on_press(true)
				mg._on_press(false)
		"glass_scream":
			if not mg.screaming:
				mg._on_press(true)
			elif mg.pitch >= mg.zone_centre():
				mg._on_press(false)
