extends SceneTree
## 14 Dec (Nero 14:59): the forecast plaque while planting + the match log button at the end.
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
		b.rival_id = "mildew"
		b.start("doom")
		print("level ", b.R.level, " rival plants at start ", b.R.plants(1).size())
	if f == 14:
		root.get_texture().get_image().save_png("/tmp/fc1.png")
		print("fc ", b.fc)
		print(b.R.match_log("0.17.8"))
		quit()
	return false
