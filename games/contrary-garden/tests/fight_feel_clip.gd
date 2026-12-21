extends SceneTree
## 21 Dec fight feel pass: a melee-heavy fight on the sideways board, recorded WITH SOUND.
## Same setup as tests/melee_clip.gd (Mosh vs Overgrowth rival, every lane filled), but it stops after the
## first fight and leaves the frames to the movie writer.
## Run: xvfb-run -a godot --path . --resolution 1920x1080 --write-movie /tmp/ff.avi --fixed-fps 30 -s tests/fight_feel_clip.gd
## env SEED (default 11), FIGHT_SECS (default 14: cut after this many seconds of fight)
var main
var b
var f := 0
var fought := -1
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		seed(int(OS.get_environment("SEED")) if OS.get_environment("SEED") != "" else 11)
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("pit")
		var R = b.R
		var mine := ["thistle", "moss", "flytrap", "rose", "pitcher", "cactus", "strangler_fig", "burdock"]
		var theirs := ["moss", "thistle", "rose", "flytrap", "cactus", "pitcher", "burdock", "thistle"]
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
	if f == 20:
		b._tap(b.FIGHT_R.get_center())
		b._tap(b.FIGHT_R.get_center())
	if b != null and b.phase == "fight" and fought < 0:
		fought = f
	var secs := float(OS.get_environment("FIGHT_SECS")) if OS.get_environment("FIGHT_SECS") != "" else 14.0
	if fought > 0 and (f - fought > int(secs * 30.0) or b.phase != "fight"):
		print("done at ", f, " fight frames ", f - fought, " phase ", b.phase)
		quit()
	if f > 3000:
		quit()
	return false
