extends SceneTree
## UI/UX pass (21 Dec): match-end stills at the window size -> /tmp/ux/over_<TAG>_<won|lost>.png ; env TAG, OLD=1 (old screen)
var main
var b
var f := 0
var tag := "wide"
func _initialize() -> void:
	if OS.get_environment("TAG") != "":
		tag = OS.get_environment("TAG")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/ux")
	root.get_viewport().get_texture().get_image().save_png("/tmp/ux/over_%s_%s.png" % [tag, n])
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		if OS.get_environment("OLD") == "1":
			load("res://scripts/battle/battle_screen.gd").OVER_V2 = false   # the old screen, for before/after sheets
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("epic")
	if f == 12:
		b.bark = {}
		b.R.winner = 0
		b.R.score = [3, 1]
		b.reward = 40
		b.phase = "over"
	if f == 40:
		_shot("won")
		b.R.winner = 1
		b.R.score = [1, 3]
	if f == 60:
		_shot("lost")
		quit()
	return false
