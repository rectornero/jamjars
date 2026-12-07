extends SceneTree
## Bot walks: godot --headless --path . -s tests/sim.gd
## Bots play 300 runs each: [name, share of the Row met per day, chance to spot a pair it holds each day].
## "perfect" meets everyone and ties at once (the shortest walk); "lazy" meets about a quarter of the Row. Prints days to the end and Pebbles.

const WS := preload("res://scripts/walk_state.gd")
const S := preload("res://scripts/story.gd")


func _initialize() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for bot in [["perfect", 1.0, 1.0], ["thorough", 1.0, 0.6], ["casual", 0.5, 0.5], ["lazy", 0.25, 0.4]]:
		var days := []
		var pebbles := []
		var wrong := []
		var stuck := 0
		for run in 300:
			var st = WS.new()
			var ids: Array = S.PEOPLE.keys() + ["board", "no9", "bench", "event"]
			while not st.all_known() and st.day < 60:
				var met := 0
				for id in ids:
					if rng.randf() < bot[1] or (bot[0] == "lazy" and met < 2 and rng.randf() < 0.3):
						st.meet(id)
						met += 1
				# tie: a few random pokes, then it spots each real pair it holds with chance "insight"
				for i in 3:
					if st.pieces.size() < 2:
						break
					st.tie(st.pieces[rng.randi() % st.pieces.size()], st.pieces[rng.randi() % st.pieces.size()])
				for t in S.TRUTHS:
					for p in t.pairs:
						if st.pieces.has(p[0]) and st.pieces.has(p[1]) and rng.randf() < bot[2]:
							st.tie(p[0], p[1])
				if st.all_known():
					break
				st.end_day()
			if not st.all_known():
				stuck += 1
			st.ending = "tell"
			days.append(st.day)
			pebbles.append(st.pebbles_earned().amount)
			wrong.append(st.wrong_ties)
		days.sort()
		print("%-9s days median %d (p10 %d, p90 %d) | pebbles avg %.1f | wrong ties avg %.1f | stuck %d" % [
			bot[0], days[150], days[30], days[270], _avg(pebbles), _avg(wrong), stuck])
	# every truth is reachable and every piece is used or a known decoy
	var used := {}
	for t in S.TRUTHS:
		for p in t.pairs:
			used[p[0]] = true
			used[p[1]] = true
	var decoys := []
	for p in S.PIECES:
		if not used.has(p):
			decoys.append(p)
	print("pieces %d, in truths %d, decoys %s" % [S.PIECES.size(), used.size(), ", ".join(decoys)])
	quit()


func _avg(a: Array) -> float:
	var s := 0.0
	for x in a:
		s += x
	return s / a.size()
