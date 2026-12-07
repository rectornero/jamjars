extends SceneTree
## Rules test: every ledger day has exactly one right matching, decoys exist, texts fill in.
## Run: godot --headless --path games/contrary-questgiver -s tests/puzzle_test.gd
const P := preload("res://scripts/puzzle.gd")
const D := preload("res://scripts/data.gd")

func _init() -> void:
	var fails := 0
	for a in D.ADVENTURERS:
		if not a.chat.has(a.fear) or a.chat.size() < 3:
			print("FAIL chat lines: ", a.id); fails += 1
		for k in a.chat:
			if k != a.fear and not a.talents.has(k):
				print("FAIL chat line for a talent they lack: ", a.id, " ", k); fails += 1
	for r in D.REQUESTS:
		var t := P.request_text(r, false)
		if t.find("{") >= 0:
			print("FAIL unfilled text: ", r.id, " ", t); fails += 1
		var any := false
		for a in D.ADVENTURERS:
			if P.fits(a, r): any = true
		if not any:
			print("FAIL nobody fits: ", r.id); fails += 1
	var t0 := Time.get_ticks_msec()
	for i in D.DAYS.size():
		var d := P.campaign_day(i)
		var sols := P.solutions(d.advs, d.reqs)
		if sols.size() != 1:
			print("FAIL day ", i + 1, " has ", sols.size(), " solutions"); fails += 1
		print("day %d: %d pairs, %d fitting pairs, seed %d" % [i + 1, d.advs.size(), P.fit_pairs(d.advs, d.reqs), d.seed])
	print("generated in %d ms" % (Time.get_ticks_msec() - t0))
	print("PASS" if fails == 0 else "FAILURES: %d" % fails)
	quit(1 if fails else 0)
