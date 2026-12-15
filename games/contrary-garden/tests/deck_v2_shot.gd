extends SceneTree
## UI spec 5: deck editor -> /tmp/deck_v2.png (env OLD=1 for the old one, TAB=borrow)
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		var DB = load("res://scripts/ui/deck_builder.gd")
		DB.V2 = OS.get_environment("OLD") == ""
		main.show_decks("pit")
	if f == 5 and OS.get_environment("TAB") != "":
		for c in main.get_children():
			if c.get_script() != null and str(c.get_script().resource_path).ends_with("deck_builder.gd"):
				c.tab = OS.get_environment("TAB")
				c.queue_redraw()
	if f == 12:
		root.get_viewport().get_texture().get_image().save_png("/tmp/deck_v2.png")
		quit()
	return false
