extends SceneTree
## B-Sides check on a real board: the four squatter tags on the rival side, Elder Oak + Nettle planted, expansion cards in hand.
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
		b.start("doom")
		var R = b.R
		var ks := ["surfer", "lullaby", "cuckoo", "ivy"]
		for i in 4:
			R._squat_put(1, Vector2i(i, 1), ks[i], 0)
		R.put(0, Vector2i(1, 1), R._new_plant("elder_oak"))
		R.put(0, Vector2i(3, 1), R._new_plant("nettle"))
		R.side[0].hand = ["xp_crowd_surfer", "xp_lullaby", "xp_cuckoo_egg", "xp_ivy_creep", "sow_elder_oak" if B_has("sow_elder_oak") else "xp_seed_vault"]
		b.bark = {}
	if f == 6:
		b.info = ""
	if f == 16:
		root.get_viewport().get_texture().get_image().save_png("/tmp/squat.png")
		quit()
	return false
func B_has(id: String) -> bool:
	return load("res://scripts/battle/battle_rules.gd").CARDS.has(id) if "CARDS" in load("res://scripts/battle/battle_rules.gd").get_script_constant_map() else false
