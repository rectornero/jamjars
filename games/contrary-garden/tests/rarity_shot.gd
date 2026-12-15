extends SceneTree
## Nero 15 Dec 10:41 rarity frames: common / Silver / Gold / Thorn in the hand fan and the showcase.
var main
var b
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		var DB = load("res://scripts/ui/deck_builder.gd")
		DB.DEV_RARITY = {"sow_nightshade": "silver", "overgrow": "gold", "sow_moss": "thorn"}
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("doom")
		b.R.side[0].hand = ["sow_thistle", "sow_nightshade", "overgrow", "sow_moss"]
		b.R.side[0].water = 8
		b.bark = {}
	if f == 14:
		root.get_viewport().get_texture().get_image().save_png("/tmp/rarity_fan.png")
		b._tap(b._fan_rect(3, 4).get_center())
	if f == 60:
		root.get_viewport().get_texture().get_image().save_png("/tmp/rarity_show.png")
		quit()
	return false
