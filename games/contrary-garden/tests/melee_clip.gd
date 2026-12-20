extends SceneTree
## 20 Dec (Nero 14:57 "better melee fights are needed. More effects too"): a melee-heavy fight on the
## sideways board. Saves every 3rd frame of the fight to /tmp/melee/f_<n>.png (env N = frames, default 240).
## Run: xvfb-run -a godot --path . --resolution 1920x1080 -s tests/melee_clip.gd
var main
var b
var f := 0
var fought := -1
var n := 240
func _initialize() -> void:
	if OS.get_environment("N") != "":
		n = int(OS.get_environment("N"))
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		DirAccess.make_dir_recursive_absolute("/tmp/melee")
		seed(11)
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("pit")
		var R = b.R
		var mine := ["thistle", "moss", "flytrap", "rose", "pitcher", "cactus", "strangler_fig", "burdock"]
		var theirs := ["moss", "thistle", "rose", "flytrap", "cactus", "pitcher", "burdock", "thistle"]
		# sideways board: row 0 is the shared middle row (one plant per square), row 1 each side's own
		var half: int = R.COLS / 2
		for x in R.COLS:
			if x < half:
				R.put(0, Vector2i(x, 0), R._new_plant(mine[x % 8]))
				R.put(1, Vector2i(x, R.ROWS - 1), R._new_plant(theirs[x % 8]))
			else:
				R.put(1, Vector2i(x, 0), R._new_plant(theirs[x % 8]))
				R.put(0, Vector2i(x, R.ROWS - 1), R._new_plant(mine[x % 8]))
		R.weather = "clear"
		b.shown_weather = "clear"
	if f == 30:
		b._tap(b.FIGHT_R.get_center())
		b._tap(b.FIGHT_R.get_center())
	if b != null and b.phase == "fight" and fought < 0:
		fought = f
		print("fight at ", f, " rows ", b.B.ROWS, " cols ", b.B.COLS)
	if fought > 0 and (f - fought) % 3 == 0 and f - fought <= n and f - fought >= int(OS.get_environment("FROM") if OS.get_environment("FROM") != "" else "0"):
		root.get_viewport().get_texture().get_image().save_png("/tmp/melee/f_%03d.png" % (f - fought))
	if fought > 0 and (f - fought > n or b.phase != "fight"):
		print("done at ", f, " phase ", b.phase)
		quit()
	if f > 2000:
		quit()
	return false
