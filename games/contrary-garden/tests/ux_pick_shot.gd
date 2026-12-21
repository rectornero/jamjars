extends SceneTree
## UI/UX pass (21 Dec): band pick stills at the window size -> /tmp/ux/pick_<TAG>_<sel>.png
## Run: godot --resolution 1920x1080 -s tests/ux_pick_shot.gd ; env TAG
var main
var b
var f := 0
var tag := "wide"
func _initialize() -> void:
	if OS.get_environment("TAG") != "":
		tag = OS.get_environment("TAG")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/ux")
	root.get_viewport().get_texture().get_image().save_png("/tmp/ux/pick_%s_%s.png" % [tag, n])
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save["battle_arch"] = "epic"
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
	if f == 30:
		_shot("epic")
		b.pick_sel = "grim"
	if f == 50:
		_shot("grim")
		quit()
	return false
