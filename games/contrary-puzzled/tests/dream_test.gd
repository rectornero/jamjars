extends SceneTree
## Bad Dreams: same code -> same room; time per try; every offered room solvable.
const G := preload("res://scripts/roomgen.gd")
func _init() -> void:
	var fails := 0
	for code in ["CRUMB", "HORNS", "BZZTK", "MOTHS", "VORGA", "NERO1", "LLAMA", "TITHE"]:
		var sd := G.code_to_seed(code)
		var t0 := Time.get_ticks_msec()
		var best := {}
		var good := 0
		for t in 40:
			var c := G.candidate(sd, t)
			if not c.is_empty():
				good += 1
				if best.is_empty() or c.score > best.score:
					best = c
		var ms := Time.get_ticks_msec() - t0
		print("%s %s par=%s good=%d ms=%d" % [code, best.get("name", "-"), best.get("par", "-"), good, ms])
		if best.is_empty():
			fails += 1
		elif JSON.stringify(G.candidate(sd, 0)) != JSON.stringify(G.candidate(sd, 0)):
			fails += 1
	print("DREAM TEST OK" if fails == 0 else "FAILS %d" % fails)
	quit(fails)
