extends SceneTree
## The fusion tree (Nero 14:29). Stills /tmp/qt_tree*.png
var main
var q
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.erase("quiet")
		main.save.greenhouse = true
		main.show_quiet()
		q = main.quiet_root
	if f == 8:
		q.R.fusions_found = {"daisy+moss": true, "daisy+rose": true, "fern+moss": true, "choir": true}
		q.panel = "tree"
	if f == 14:
		root.get_texture().get_image().save_png("/tmp/qt_tree.png")
		q.tree_sel = "choir"
	if f == 20:
		root.get_texture().get_image().save_png("/tmp/qt_tree_sel.png")
		quit()
	return false
