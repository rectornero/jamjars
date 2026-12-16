extends SceneTree
## 14 Dec feel pass: gig poster ultimate at drop / hold / tear (/tmp/poster_<n>.png).
var main
var b
var f := 0
const TS := [0.12, 1.0, 1.95, 2.15]
var i := 0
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
		b.events = []
	if f >= 6 and f % 3 == 0:
		if i > 0:
			root.get_viewport().get_texture().get_image().save_png("/tmp/poster_%d.png" % (i - 1))
		if i >= TS.size():
			quit()
			return false
		b.cut = {"sp": "rose", "stage": 2, "name": "Thorn Serenade", "side": 0, "t": TS[i], "slam": true, "torn": TS[i] < 1.9}
		i += 1
	return false
