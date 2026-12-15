extends SceneTree
## Nero 15 Dec 00:08 stat layout options: env SL = spine|foot|corners|old -> /tmp/sl_<SL>_{hand,peek}.png
var main
var b
var f := 0
var sl := OS.get_environment("SL")
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		var BS = load("res://scripts/battle/battle_screen.gd")
		BS.STAT_ICONS_V2 = sl != "old"
		BS.STAT_LAYOUT = sl if sl != "old" else "spine"
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("grim")
		b.R.side[0].hand = ["sow_fern", "sow_nightshade", "sow_thistle", "sow_rose", "sow_moss", "frost"]
		b.R.side[0].water = 8
		b.info = ""
		b.bark = {}
	if f == 14:
		root.get_viewport().get_texture().get_image().save_png("/tmp/sl_%s_hand.png" % sl)
		b.peek_card = "sow_moss"
	if f == 18:
		root.get_viewport().get_texture().get_image().save_png("/tmp/sl_%s_peek.png" % sl)
		quit()
	return false
