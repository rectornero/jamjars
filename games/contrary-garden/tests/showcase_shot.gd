extends SceneTree
## Nero 23:52 Showcase -> /tmp/showcase_{grid,detail}.png
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save["card_wins"] = {"nightshade": 3, "thistle": 6, "rose": 11, "moss": 22, "fern": 1}
		main.show_showcase()
	if f == 12:
		root.get_viewport().get_texture().get_image().save_png("/tmp/showcase_grid.png")
		main.showcase_root.sel = "moss"
	if f == 16:
		root.get_viewport().get_texture().get_image().save_png("/tmp/showcase_detail.png")
		quit()
	return false
