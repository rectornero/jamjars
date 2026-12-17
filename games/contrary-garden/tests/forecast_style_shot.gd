extends SceneTree
## Forecast plaque options (Nero 17 Dec 19:31): env FC = tag|board|tug|big -> /tmp/fcs_<FC>.png (AUTO plays round 1 first)
var main
var b
var f := 0
var st := "board"
func _initialize() -> void:
	st = OS.get_environment("FC") if OS.get_environment("FC") != "" else "board"
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.FC_STYLE = st
		b.rival_id = "kettlebrand"
		b.start("pit")
	if f == 20:
		b.auto_run = true
	if f == 160:
		root.get_viewport().get_texture().get_image().save_png("/tmp/fcs_%s.png" % st)
		quit()
	return false
