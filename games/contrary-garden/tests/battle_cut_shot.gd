extends SceneTree
var main
var b
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.start("doom")
		b.phase = "fight"
		b.cut = {"sp": "moss", "stage": 2, "name": "Overgrowth", "side": 0, "t": 1.2}
	if f == 6:
		b.cut.t = 1.2
		root.get_viewport().get_texture().get_image().save_png("/tmp/cut.png")
		quit()
	return false
