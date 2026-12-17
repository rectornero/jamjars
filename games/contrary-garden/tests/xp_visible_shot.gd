extends SceneTree
## B-Sides readability on a real board (17 Dec): hand ribbons (KEEP, song progress, Match Point),
## sleeping seed tag, water promised to next round and the Plague Clock under the vials, round-start
## call-outs (xp_notes). Writes /tmp/xpv_plant.png. Run with a display (xvfb) at 720x1280.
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
		b.start("epic")
		var R = b.R
		var seed = R._new_plant("elder_oak")
		seed["dormant"] = true
		seed["wake"] = 2
		seed.stage = 0
		R.put(0, Vector2i(2, 2), seed)
		R.put(0, Vector2i(1, 0), R._new_plant("rose"))
		R._squat_put(1, Vector2i(3, 1), "ivy", 0)
		R.side[0].song = ["verse"]
		R.side[0].next_w = 3
		R.side[1].debt = 3
		R.side[0].plague = 0
		R.score = [2, 1]
		R.side[0].hand = ["xp_verse", "xp_chorus", "xp_bridge", "xp_match_point", "xp_stage_invasion"]
		R.xp_notes = [{"s": 1, "p": Vector2i(2, 1), "txt": "IVY CREEPS"}, {"s": 0, "p": Vector2i(1, 0), "txt": "ELDER OAK GROWS"}, {"s": 0, "p": Vector2i(-1, -1), "txt": "+3 WATER"}]
		b.bark = {}
	if f == 6:
		b.info = ""
	if f == 22:
		root.get_viewport().get_texture().get_image().save_png("/tmp/xpv_plant.png")
		quit()
	return false
