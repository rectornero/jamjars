extends SceneTree
## 15 Dec (Nero 06:39): beaten plants leave after the fight, complaining; yours through the backstage strip.
## against a rival line of shooters so the crossings read. Run:
## xvfb-run -a godot --path . --resolution 720x1280 --write-movie /tmp/leave.avi --fixed-fps 30 -s tests/leave_clip.gd
var main
var b
var f := 0
var fought := -1
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		seed(11)
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("pit")
		var R = b.R
		var mine := ["thistle", "moss", "rose", "pitcher", "cactus"]
		var theirs := ["daisy", "dandelion", "nightshade", "snowdrop", "daisy"]
		for x in 5:
			R.put(0, Vector2i(x, 0), R._new_plant(mine[x]))
			R.put(1, Vector2i(x, 1), R._new_plant(theirs[x]))
		R.put(0, Vector2i(1, 2), R._new_plant("dandelion"))
		R.put(0, Vector2i(3, 2), R._new_plant("sunflower"))
		R.put(1, Vector2i(2, 0), R._new_plant("flytrap"))
		R.weather = "clear"
		b.shown_weather = "clear"
	if f == 20:
		b._tap(b.FIGHT_R.get_center())
	if b != null and b.phase == "fight" and fought < 0:
		fought = f
	if fought > 0 and b.phase == "fight":
		b.clock += 0.12
	if fought > 0 and b.phase == "round" and int(b.t_phase * 30) in [10, 30, 50, 70]:
		root.get_viewport().get_texture().get_image().save_png("/tmp/leave_%d.png" % int(b.t_phase * 30))
	if fought > 0 and b.phase not in ["fight", "round"] and (b.phase != "plant" or b.t_phase > 3.0):
		print("leavers done, phase ", b.phase)
		quit()
	if f > 1200 or (f > 5 and b == null):
		quit()
	return false
