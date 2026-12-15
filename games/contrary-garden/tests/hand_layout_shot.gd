extends SceneTree
## Hand readability stills (Nero 23:19): env LAYOUT = fan | fandrop | rows | tiles; saves /tmp/hl_<layout>_{hand,chosen}.png.
var main
var b
var f := 0
var lay := OS.get_environment("LAYOUT")
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/hl_%s_%s.png" % [lay, n])
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		var BS = load("res://scripts/battle/battle_screen.gd")
		BS.HAND_LAYOUT = "fan" if lay in ["", "fan", "fandrop"] else lay
		BS.HAND_DROP = lay == "fandrop"
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("grim")
		var R = b.R
		R.side[0].hand = ["sow_moss", "sow_nightshade", "frost", "weeds", "uproot", "reaper"]
		R.sort_hand(0)
		R.side[0].water = 6
		var c = R._new_plant("fern")
		c.stage = 1
		R.put(1, Vector2i(1, 0), c)
		R.put(0, Vector2i(1, 0), R._new_plant("moss"))
	if f == 12:
		_shot("hand")
		b.sel = 3
		b.info = ""
		b.focus_a = 1.0
	if f == 16:
		_shot("chosen")
		quit()
	return false
