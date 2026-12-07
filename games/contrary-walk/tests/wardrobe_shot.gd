extends SceneTree
var main
var step := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	step += 1
	if step == 5:
		main.gacha.unlock_all(true)
		main.outfit = {"hat": "paper_crown", "neck": "red_scarf", "hand": "lantern", "pal": "pup"}
		main._wardrobe()
	if step == 20:
		root.get_viewport().get_texture().get_image().save_png("/tmp/cw/w.png")
		return true
	return false
