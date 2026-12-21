extends SceneTree
## 21 Dec fight feel pass: card plays (sow, merge, water, frost, weeds, reaper, fuse, a giant) on the
## full-width sideways board, recorded WITH SOUND, to judge how card activations land there.
## Run: xvfb-run -a godot --path . --resolution 1920x1080 --write-movie /tmp/castw.avi --fixed-fps 30 -s tests/cast_wide_clip.gd
var main
var b
var f := 0
# [what, side, square, card id]: on the sideways board row 0 is the shared middle row, row 1 each side's own
var plays := [["sow", 0, Vector2i(1, 1), "sow_rose"], ["merge", 0, Vector2i(2, 1), "ripen"], ["water", 0, Vector2i(3, 1), "baptise"],
	["frost", 1, Vector2i(5, 1), "frost"], ["weeds", 1, Vector2i(6, 1), "weeds"], ["reaper", 1, Vector2i(4, 1), "reaper"],
	["fuse", 0, Vector2i(2, 1), "fuse"], ["titan", 0, Vector2i(3, 1), "overgrow"]]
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
		R.side[0].water = 8
		R.put(0, Vector2i(1, 1), R._new_plant("rose"))
		R.put(0, Vector2i(2, 1), R._new_plant("moss"))
		R.put(0, Vector2i(3, 1), R._new_plant("thistle"))
		R.put(1, Vector2i(4, 1), R._new_plant("thistle"))
		R.put(1, Vector2i(5, 1), R._new_plant("cactus"))
		var c = R.at(0, Vector2i(3, 1))
		c.stage = 3
	var i := (f - 30) / 40
	if f >= 30 and (f - 30) % 40 == 0 and i < plays.size():
		var pl = plays[i]
		b._played(pl[0], pl[1], pl[2], pl[3])
	if f > 30 + plays.size() * 40 + 30:
		quit()
	return false
