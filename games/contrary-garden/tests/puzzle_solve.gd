extends SceneTree
## Story thread: random-search solver for the story puzzles. For each puzzle, plays N random legal lines of the fixed
## hand and reports how many tries met each star and the first line that met all three. Run:
## godot --headless --path . -s tests/puzzle_solve.gd [-- N]
const B := preload("res://scripts/battle/battle_rules.gd")
const Prog := preload("res://scripts/story/story_progress.gd")
func _init() -> void:
	var n := 400
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		n = int(args[0])
	var only := args[1] if args.size() > 1 else ""
	var camp: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://story/campaign.json"))
	seed(7)
	for st in camp.puzzles:
		if only != "" and st.id != only:
			continue
		var hits := [0, 0, 0]
		var all3 := 0
		var best_line := []
		for t in n:
			var r = B.new()
			r.setup_puzzle(st.puzzle, str(st.rival))
			var line := []
			var guard := 0
			while r.phase != "over" and guard < 10:
				guard += 1
				var tries := 0
				while tries < 12 and r.side[0].hand.size() > 0:
					tries += 1
					if randf() < 0.12:
						break
					var i: int = randi() % r.side[0].hand.size()
					var id: String = r.side[0].hand[i]
					var p := Vector2i(randi() % B.COLS, randi() % B.ROWS)
					var roll := randf()
					var mine: Array = r.plants(0)
					var theirs: Array = r.plants(1)
					if roll < 0.5 and not mine.is_empty():
						p = mine[randi() % mine.size()]
					elif roll < 0.7 and not theirs.is_empty():
						p = theirs[randi() % theirs.size()]
					var w: String = r.play(0, i, p)
					if w != "" and not (w in ["bury", "bank"]):
						line.append("r%d %s@%d,%d" % [r.round_i, id, p.x, p.y])
					elif w in ["bury", "bank"]:
						pass
				r.end_planting()
			var f: Dictionary = r.puzzle_facts()
			f["winner"] = r.winner
			f["overgod"] = r.overgod
			f["lost"] = int(f.get("lost", 0))   # tally.lost lives in battle_screen: "lost" stars read as met here
			var got := []
			for k in 3:
				var g: bool = Prog.check(str(st.stars[k].check), f)
				got.append(g)
				if g:
					hits[k] += 1
			if got[0] and got[1] and got[2]:
				all3 += 1
				if best_line.is_empty():
					best_line = line
		print("%-22s star1 %4d  star2 %4d  star3 %4d  all3 %4d / %d  %s" % [st.id, hits[0], hits[1], hits[2], all3, n, str(best_line)])
	quit()
