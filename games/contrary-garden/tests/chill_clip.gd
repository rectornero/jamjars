extends SceneTree
## 14 Dec (Nero 14:33): a pitcher chilled by back-row snowdrops shows ice + a slow wind-up bar.
## Run: xvfb-run -a godot --path . --resolution 720x1280 --write-movie /tmp/chill.avi --fixed-fps 30 -s tests/chill_clip.gd -- --portrait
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
		R.tiles = {}
		for s in 2:
			for p in R.plants(s):
				R.put(s, p, {})
		R.put(0, Vector2i(2, 0), R._new_plant("pitcher"))
		R.put(0, Vector2i(1, 0), R._new_plant("thistle"))
		R.put(1, Vector2i(1, 2), R._new_plant("snowdrop"))
		R.put(1, Vector2i(3, 2), R._new_plant("snowdrop"))
		R.put(1, Vector2i(2, 2), R._new_plant("nightshade"))
		R.weather = "clear"
		b.shown_weather = "clear"
	if f == 20:
		b._tap(b.FIGHT_R.get_center())
	if f > 30 and b.phase == "round" and b.t_phase > 1.5 or f > 900:
		quit()
	return false
