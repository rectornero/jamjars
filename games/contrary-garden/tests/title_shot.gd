extends SceneTree
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 10:
		root.get_texture().get_image().save_png("/tmp/title_%s.png" % ("pt" if "--portrait" in OS.get_cmdline_user_args() else "land"))
		quit()
	return false
