extends SceneTree
## Nero 00:15 tapped card to centre: env SS = stage|tags|flip -> /tmp/ss_<SS>.png (+ /tmp/ss_flip_back.png)
var main
var b
var f := 0
var ss := OS.get_environment("SS")
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		var BS = load("res://scripts/battle/battle_screen.gd")
		BS.SHOWCASE_STYLE = ss
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("pit")
		b.R.side[0].hand = ["sow_fern", "sow_nightshade", OS.get_environment("SCARD") if OS.get_environment("SCARD") != "" else "sow_thistle", "mosh", "sow_moss"]
		b.R.side[0].water = 8
		b.bark = {}
	if f == 8:
		b._tap(b._fan_rect(2, 5).get_center())
	if f == 60:
		root.get_viewport().get_texture().get_image().save_png("/tmp/ss_%s.png" % ss)
		if not ss.begins_with("flip"):
			quit()
		b._tap(b._show_rect().get_center())
	if f == 150:
		root.get_viewport().get_texture().get_image().save_png("/tmp/ss_%s_back.png" % ss)
		quit()
	return false
