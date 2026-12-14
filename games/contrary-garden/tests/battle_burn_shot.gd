extends SceneTree
## 14 Dec (Nero 11:39): played card full screen, then it burns (/tmp/burn_<t>.png).
var main
var b
var f := 0
const TS := [0.2, 0.7, 0.85, 1.0]
var i := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("grim")
	if f >= 12 and f % 3 == 0:
		if i > 0:
			root.get_viewport().get_texture().get_image().save_png("/tmp/burn_%d.png" % (i - 1))
		if i >= TS.size():
			quit()
			return false
		b.shows = [{"id": "sow_moss", "t": TS[i], "ash": true}]
		i += 1
	return false
