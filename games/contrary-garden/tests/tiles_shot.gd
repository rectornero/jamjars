extends SceneTree
## Board tiles question (Nero 22:52 "not sure i like random altar, spotlight and roots") -> /tmp/tiles_<mode>.png
const B := preload("res://scripts/battle/battle_rules.gd")
var main
var b
var f := 0
var mode := ""
func _initialize() -> void:
	mode = OS.get_environment("TMODE")
	if mode == "place":
		main = load("res://main.tscn").instantiate()
		root.add_child(main)
		main.save["sw_patches"] = true
	else:
		main = load("res://main.tscn").instantiate()
		root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("pit")
		var R = b.R
		if mode == "now":
			R.tiles = {Vector2i(3, 2): "altar", Vector2i(1, 1): "spotlight", Vector2i(4, 0): "hedge"}
		elif mode == "altar":
			R.tiles = {Vector2i(2, 2): "altar"}
		elif mode == "none":
			R.tiles = {}
		b.info = ""
	if f == 30:
		root.get_texture().get_image().save_png("/tmp/tiles_%s.png" % mode)
		quit()
	return false
