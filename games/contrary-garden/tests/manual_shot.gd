extends SceneTree
## QA 1.0: How it works, five pages. Stills /tmp/mn_<page>.png
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_quiet()
		main.quiet_root.panel = "help"
	if f >= 8 and f % 4 == 0:
		var pg: int = (f - 8) / 4
		main.quiet_root.list_page = pg
		main.quiet_root.queue_redraw()
	if f >= 10 and f % 4 == 2:
		root.get_texture().get_image().save_png("/tmp/mn_%d.png" % ((f - 10) / 4))
		if (f - 10) / 4 >= 4:
			quit()
	return false
