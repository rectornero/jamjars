extends SceneTree
## Horizontal battle layout test (Nero 20 Dec "test a horizontal layout with cards well spread out").
## Stills of one match at the window size: plant phase, a card chosen, round 2 plant, the fight.
## Run: godot --resolution 2400x1080 -s tests/land_shot.gd ; env TAG (file prefix), LAND (wing/off), ROUND3 (1 = also round 3)
var main
var b
var f := 0
var tag := "land"
var shots := {}
var plant_f := -1
func _initialize() -> void:
	if OS.get_environment("TAG") != "":
		tag = OS.get_environment("TAG")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _snap(nm: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/land/%s_%s.png" % [tag, nm])
	print("shot ", nm)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		DirAccess.make_dir_recursive_absolute("/tmp/land")
		var lv := OS.get_environment("LAND")
		if lv != "":
			main.battle_root.get_script().set("LAND", "" if lv == "off" else lv)
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start(OS.get_environment("BAND") if OS.get_environment("BAND") != "" else "epic")
	if f < 6 or b == null:
		return false
	if b.phase == "plant" and plant_f < 0:
		plant_f = f
	if plant_f > 0 and b.phase == "plant":
		var d := f - plant_f
		var key := "r%d" % b.R.round_i
		if d == 40 and not shots.has(key + "a"):
			shots[key + "a"] = true
			_snap(key + "_hand")
		elif d == 45 and not shots.has(key + "s"):
			shots[key + "s"] = true
			b.sel = 1
			b.hover_i = 1
		elif d == 70 and not shots.has(key + "b"):
			shots[key + "b"] = true
			_snap(key + "_chosen")
			b.sel = -1
			b.hover_i = -1
			b.auto_run = true
		elif d > 90 and not b.auto_run and f % 20 == 0:
			b._tap(b.FIGHT_R.get_center())
			b._tap(b.FIGHT_R.get_center())
	if b.phase != "plant":
		plant_f = -1
	if b.phase == "fight":
		var key2 := "fight%d" % b.R.round_i
		if not shots.has(key2):
			shots[key2] = f
		elif f - int(shots[key2]) == 90:
			_snap(key2)
	elif b.phase in ["round", "patch", "patches"] and f % 60 == 0:
		b._tap(Vector2(360, 640))
	if shots.has("fight2") and f - int(shots.fight2) > 100 or f > 5000:
		quit()
	return false
