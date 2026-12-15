extends SceneTree
## Rare frames (Nero 00:24): none / gold / alt / shiny on four hand cards -> /tmp/rare_{hand,peek}.png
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
		BS.DEV_RARE = {"nightshade": "gold", "thistle": "alt", "rose": "shiny"}
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("pit")
		b.R.side[0].hand = ["sow_fern", "sow_nightshade", "sow_thistle", "sow_rose", "sow_moss"]
		b.R.side[0].water = 8
		b.bark = {}
	if f == 20:
		root.get_viewport().get_texture().get_image().save_png("/tmp/rare_hand.png")
		b._tap(b._fan_rect(3, 5).get_center())
	if f == 70:
		root.get_viewport().get_texture().get_image().save_png("/tmp/rare_peek.png")
		quit()
	return false
