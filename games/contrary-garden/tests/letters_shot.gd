extends SceneTree
## Lettering option stills (type thread, 14 Dec): the title and a battle in the current look.
## Run: godot --resolution WxH -s tests/letters_shot.gd -- --letters=candy [--portrait]
## writes /tmp/letters_<look>_<tag>_<screen>.png
var main
var b
var f := 0
var lk := "candy"
var tag := "wide"
func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--letters="):
			lk = a.trim_prefix("--letters=")
	if "--portrait" in OS.get_cmdline_user_args():
		tag = "phone"
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/letters_%s_%s_%s.png" % [lk, tag, n])
func _process(_d: float) -> bool:
	f += 1
	if f == 14:
		_shot("title")
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("grim")
		var R = b.R
		R.tiles = {Vector2i(0, 0): "pond", Vector2i(3, 2): "altar", Vector2i(2, 1): "spotlight", Vector2i(4, 0): "hedge"}
		R.side[0].hand = ["sow_moss", "sow_nightshade", "frost", "weeds", "uproot", "reaper"]
		R.side[0].water = 6
		var c = R._new_plant("fern")
		c.stage = 1
		R.put(1, Vector2i(1, 0), c)
		R.put(0, Vector2i(1, 0), R._new_plant("moss"))
	if f == 26:
		_shot("battle")
		b.peek_card = "frost"
	if f == 32:
		_shot("peek")
		quit()
	return false
