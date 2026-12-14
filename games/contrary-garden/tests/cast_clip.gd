extends SceneTree
## 14 Dec: a clip of card plays with the impact juice (flash, hit-stop, shake, sound).
## Run: xvfb-run -a godot --path . --resolution 720x1280 --write-movie /tmp/cast.avi --fixed-fps 30 -s tests/cast_clip.gd -- --portrait
var main
var b
var f := 0
var plays := [["sow", 0, Vector2i(1, 1), "sow_rose"], ["frost", 1, Vector2i(2, 0), "frost"], ["merge", 0, Vector2i(1, 0), "ripen"],
	["water", 0, Vector2i(2, 1), "baptise"], ["reaper", 1, Vector2i(2, 0), "reaper"], ["fuse", 0, Vector2i(1, 0), "fuse"],
	["weeds", 1, Vector2i(3, 1), "weeds"], ["bury", 0, Vector2i(4, 2), "uproot"], ["god", 0, Vector2i(2, 1), "overgrow"]]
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
		var R = b.R
		R.side[0].hand = ["sow_moss", "sow_nightshade", "frost", "weeds", "uproot", "reaper"]
		R.side[0].water = 8
		R.put(0, Vector2i(1, 0), R._new_plant("moss"))
		R.put(0, Vector2i(2, 1), R._new_plant("rose"))
		R.put(1, Vector2i(2, 0), R._new_plant("thistle"))
		R.put(0, Vector2i(1, 1), R._new_plant("rose"))
	var i := (f - 30) / 40
	if f >= 30 and (f - 30) % 40 == 0 and i < plays.size():
		var pl = plays[i]
		b._played(pl[0], pl[1], pl[2], pl[3])
	if f > 30 + plays.size() * 40 + 30:
		quit()
	return false
