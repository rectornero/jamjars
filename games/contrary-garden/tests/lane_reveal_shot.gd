extends SceneTree
## 14 Dec: rival plants first on turns 1-3 (shot of the turn-2 board, /tmp/lr0.png), then the lane-by-lane
## showdown reveal (/tmp/lr1.png mid-reveal, /tmp/lr2.png with the tally and banner).
var main
var b
var f := 0
var shot := 0
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.m.save["match_mode"] = "showdown"
		b.m.save["difficulty"] = 1
		b.rival_id = "grimgor"
		b.start("doom")
		print("turn ", b.R.turn, " rival plants at start ", b.R.plants(1).size())
	if b != null and b.phase == "plant" and f > 4 and f % 4 == 0:
		if b.R.turn == 2 and shot == 0:
			shot = 1
			root.get_texture().get_image().save_png("/tmp/lr0.png")
			print("turn 2: rival plants ", b.R.plants(1).size(), " info ", b.info)
		b.R.bot_plan(0)
		b._tap(b.FIGHT_R.get_center())
	if b != null and b.phase == "round":
		if shot == 1 and b.t_phase > 1.3:
			shot = 2
			root.get_texture().get_image().save_png("/tmp/lr1.png")
		if shot == 2 and b.t_phase > 3.6:
			shot = 3
			root.get_texture().get_image().save_png("/tmp/lr2.png")
			print("lanes ", b.R.last_round.get("lanes", []), " facts ", b._sd_facts())
	if b != null and b.phase == "fight":
		b.m.save["fight_speed"] = 2
	if shot == 3 or f > 6000:
		quit()
	return false

func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
