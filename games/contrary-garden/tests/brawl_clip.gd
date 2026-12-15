extends SceneTree
## 15 Dec (Nero 00:38): melee plants leap into the rival garden and brawl, shots lock onto their target,
## supporters send light to who they help. --shots saves stills to /tmp/brawl_<frame>.png.
## Run: xvfb-run -a godot --path . --resolution 720x1280 --write-movie /tmp/brawl.avi --fixed-fps 30 -s tests/brawl_clip.gd
var main
var b
var f := 0
var shots_mode := false
var fought := -1
func _initialize() -> void:
	shots_mode = "--shots" in OS.get_cmdline_user_args()
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		seed(7)
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("pit")
		var R = b.R
		var mine := ["thistle", "rose", "moss", "cactus", "thistle"]
		var theirs := ["moss", "thistle", "rose", "flytrap", "pitcher"]
		for x in 5:
			R.put(0, Vector2i(x, 0), R._new_plant(mine[x]))
			R.put(1, Vector2i(x, 0), R._new_plant(theirs[x]))
		R.put(0, Vector2i(1, 2), R._new_plant("nightshade"))
		R.put(0, Vector2i(3, 2), R._new_plant("dandelion"))
		R.put(0, Vector2i(2, 2), R._new_plant("daisy"))
		R.put(1, Vector2i(2, 1), R._new_plant("snowdrop"))
		R.put(1, Vector2i(3, 2), R._new_plant("sunflower"))
		R.weather = "clear"
		b.shown_weather = "clear"
	if f == 20:
		b._tap(b.FIGHT_R.get_center())
	if b != null and b.phase == "fight" and fought < 0:
		fought = f
		print("fight at ", f)
	if shots_mode and fought > 0 and (f - fought) in [8, 16, 24, 34, 46, 60, 80]:
		root.get_viewport().get_texture().get_image().save_png("/tmp/brawl_%d.png" % (f - fought))
	if fought > 0 and b.phase != "fight":
		print("phase ", b.phase, " at ", f)
		quit()
	if f > 900 or (f > 5 and b == null):
		quit()
	return false
