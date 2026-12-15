extends SceneTree
## 15 Dec (Nero 06:01 "move the recap away from the center towards the top"): still of the round recap.
var main
var b
var f := 0
var shot := -1
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.rival_id = "mildew"
		b.start("doom")
	if f == 10:
		for i in 6:
			var mv: Dictionary = b.R.best_move(0, 2)
			if mv.is_empty():
				break
			b.auto_run = true
			b._tick_auto(1.0)
		b.auto_run = false
		b._tap_plant(b.FIGHT_R.get_center())
		b._tap_plant(b.FIGHT_R.get_center())
		Engine.time_scale = 8.0
	if f > 10 and shot < 0 and b.phase == "round":
		print("phase seen ", b.phase, " f ", f)
		Engine.time_scale = 1.0
		shot = f
	if shot > 0 and f == shot + int(OS.get_environment("RF") if OS.get_environment("RF") != "" else "30"):
		root.get_texture().get_image().save_png("/tmp/recap.png"); print("phase ", b.phase, " t ", b.t_phase, " recap ", b.recap)
		quit()
	if f > 4000:
		print("no round phase: ", b.phase)
		quit()
	return false
