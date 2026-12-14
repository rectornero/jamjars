extends SceneTree
## 14 Dec (Nero 13:15): the fight's centre stage (clash, scoreboard, pyro, lasers, slow-mo KO). Records a full round.
## Run: xvfb-run -a godot --path . --resolution 720x1280 --write-movie /tmp/stage.avi --fixed-fps 30 -s tests/stage_clip.gd -- --portrait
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
		b.rival_id = "kettlebrand"
		b.start("pit")
		var R = b.R
		for x in 5:
			R.put(0, Vector2i(x, 0), R._new_plant(["thistle", "rose", "fern", "nightshade", "daisy"][x]))
			R.put(1, Vector2i(x, 0), R._new_plant(["moss", "thistle", "rose", "fern", "nightshade"][x]))
		R.put(0, Vector2i(2, 1), R._new_plant("dandelion"))
		R.put(1, Vector2i(2, 1), R._new_plant("pitcher"))
		var wx := "fog" if "--fog" in OS.get_cmdline_user_args() else "rain"
		R.weather = wx
		b.shown_weather = wx
	if f == 20:
		b._tap(b.FIGHT_R.get_center())
	if f > 20 and b.phase == "over" or f > 1500:
		quit()
	if f > 30 and b.phase == "round" and b.t_phase > 2.0:
		quit()
	return false
