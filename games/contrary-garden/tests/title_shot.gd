extends SceneTree
## Title screen still -> /tmp/title_<w>.png
var f := 0
func _initialize() -> void:
	root.add_child(load("res://main.tscn").instantiate())
func _process(_d: float) -> bool:
	f += 1
	if f == 40:
		var img := root.get_texture().get_image()
		img.save_png("/tmp/title_%d.png" % img.get_width())
		quit()
	return false
