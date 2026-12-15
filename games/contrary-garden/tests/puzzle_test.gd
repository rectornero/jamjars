extends SceneTree
## Story puzzles (story thread 15 Dec): every puzzle in story/campaign.json loads a fixed board, runs its
## rounds with the bot playing your hand, ends, and gives every star fact; the scripted rival plays.
const B := preload("res://scripts/battle/battle_rules.gd")
var fails := 0
func ok(c: bool, w: String) -> void:
	print(("ok   " if c else "FAIL ") + w)
	if not c:
		fails += 1
func _init() -> void:
	var camp: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://story/campaign.json"))
	var keys := ["water_left", "foe_left", "kills_max", "cleared_round", "foe_giants_killed", "giant_kill_round", "fused_kill", "fighters",
		"ults_first", "spot_alive", "stage_max", "god_round", "altar_alive", "poison_kills", "foe_overgod", "foe_stage_max", "rounds_won", "overgod_round"]
	for st in camp.puzzles:
		var pz: Dictionary = st.puzzle
		var r = B.new()
		r.setup_puzzle(pz, str(st.get("rival", "grimgor")))
		var n_you: int = 0
		for p in r.plants(0):
			n_you += 1
		ok(r.plants(1).size() > 0 or pz.get("foe", []).is_empty(), "%s: rival board placed (%d)" % [st.id, r.plants(1).size()])
		ok(r.side[0].water == int(pz.water[0]), "%s: round 1 water %d" % [st.id, r.side[0].water])
		var guard := 0
		var scripted := 0
		while r.phase != "over" and guard < 10:
			guard += 1
			var before: int = r.rec.size()
			r.bot_plan(0)
			r.end_planting()
			for i in range(before, r.rec.size()):
				if r.rec[i].begins_with("  rival"):
					scripted += 1
		ok(r.phase == "over", "%s: ends after %d rounds (rounds %d)" % [st.id, r.round_i, int(pz.rounds)])
		var f: Dictionary = r.puzzle_facts()
		var miss: Array = []
		for k in keys:
			if not f.has(k):
				miss.append(k)
		ok(miss.is_empty(), "%s: all facts present %s" % [st.id, str(miss)])
		print("   %s winner %d facts %s" % [st.id, r.winner, JSON.stringify(f)])
	# scripted rival: pz_stop_the_god round 1 plays Ripen on [2, 2]
	for st in camp.puzzles:
		if st.id == "pz_stop_the_god":
			var r = B.new()
			r.setup_puzzle(st.puzzle, str(st.rival))
			var before: int = int(r.at(1, Vector2i(2, 2)).get("pts", 0)) + int(r.at(1, Vector2i(2, 2)).get("stage", 0)) * 10
			r.end_planting()
			var c: Dictionary = r.at(1, Vector2i(2, 2))
			print("   stop_the_god: rival plant at 2,2 now ", c.get("sp", "-"), " stage ", c.get("stage", -1), " pts ", c.get("pts", 0))
			var played := false
			for line in r.rec:
				if "ripen" in line:
					played = true
			ok(played, "stop_the_god: the scripted Ripen is in the match log")
	print("puzzle_test: %d failures" % fails)
	quit(fails)
