extends SceneTree
## 15 Dec (Nero 00:55 "make better ultimate cut-ins"): plays the cut-in for a few plants, yours and the rival's.
## Run: xvfb-run -a godot --path . --resolution 720x1280 --write-movie /tmp/ult.avi --fixed-fps 30 -s tests/ult_clip.gd -- [poster]
var main
var b
var f := 0
var i := 0
const SEQ := [["thistle", 0, "Thorn Riot"], ["rose", 1, "Crimson Encore"], ["moss", 0, "Landslide Choir"], ["flytrap", 1, "Last Supper"]]
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		seed(3)
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("pit")
		if "poster" in OS.get_cmdline_user_args():
			b.ULT_STYLE = "poster"
		var R = b.R
		for x in 5:
			R.put(0, Vector2i(x, 0), R._new_plant(["thistle", "rose", "moss", "cactus", "thistle"][x]))
			R.put(1, Vector2i(x, 0), R._new_plant(["moss", "thistle", "rose", "flytrap", "pitcher"][x]))
	if f == 20:
		b._tap(b.FIGHT_R.get_center())
	if f > 24 and b.phase == "fight" and b.cut.is_empty():
		if i >= SEQ.size():
			quit()
			return false
		var s: Array = SEQ[i]
		i += 1
		b.cut = {"sp": s[0], "stage": 2, "name": s[2], "side": s[1], "t": 0.0}
	if f > 1500:
		quit()
	return false
