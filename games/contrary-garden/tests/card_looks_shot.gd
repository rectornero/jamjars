extends SceneTree
## Nero 23:49 card looks: garden tier dresses the card (none / Final / Titan / Colossus / God) -> /tmp/looks_{hand,peek}.png
var main
var b
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		var BS = load("res://scripts/battle/battle_screen.gd")
		BS.DEV_GTIER = {"nightshade": 2, "thistle": 3, "rose": 4, "moss": 5}
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("grim")
		var R = b.R
		R.side[0].hand = ["sow_fern", "sow_nightshade", "sow_thistle", "sow_rose", "sow_moss"]
		R.side[0].water = 8
		b.info = ""
	if f == 14:
		root.get_viewport().get_texture().get_image().save_png("/tmp/looks_hand.png")
		b.peek_card = "sow_moss"
	if f == 18:
		root.get_viewport().get_texture().get_image().save_png("/tmp/looks_peek.png")
		quit()
	return false
