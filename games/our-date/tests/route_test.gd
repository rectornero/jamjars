extends SceneTree
## Headless checks: godot --headless --path . -s tests/route_test.gd
## Every route: 4 evenings, the last a finale with stay/after/door; every mood has a figure; every place line exists;
## best play reaches the finale in 3 dates, middling play with the favourite place too, and nothing ever lowers hearts.
const D := preload("res://scripts/data.gd")
var fails := 0

func ok(c: bool, m: String) -> void:
	if not c:
		fails += 1
		print("FAIL ", m)

func walk(steps: Array, pick: int) -> int:
	var h := 0
	for st in steps:
		match st[0]:
			"s":
				ok(st[1] in ["neutral", "bright", "dozing", "flustered"], "mood " + str(st))
			"c":
				var best := 0
				var vals := []
				for o in st[1]:
					ok(int(o[1]) >= 0 and int(o[1]) <= 2, "hearts range " + str(o[0]))
					vals.append(int(o[1]))
					h += 0
					walk(o[2], pick)
				vals.sort()
				h += vals[vals.size() - 1] if pick == 2 else (vals[vals.size() / 2] if pick == 1 else vals[0])
	return h

func _initialize() -> void:
	for id in D.ORDER:
		var r: Array = D.ROUTES[id]
		ok(r.size() == 4, id + " has 4 evenings")
		ok(r[3].get("finale", false) and r[3].has("after") and r[3].has("door"), id + " finale shape")
		for m in ["neutral", "bright", "dozing", "flustered"]:
			ok(FileAccess.file_exists("res://assets/figures/%s_%s.png" % [id, m]) or ResourceLoader.exists("res://assets/figures/%s_%s.png" % [id, m]), "figure %s_%s" % [id, m])
		for p in D.PLACE_ORDER:
			ok(D.PLACE_LINES[id].has(p), "%s line at %s" % [id, p])
		var best := 0; var mid := 0; var worst := 0
		for k in 3:
			best += walk(r[k].steps, 2)
			mid += walk(r[k].steps, 1)
			worst += walk(r[k].steps, 0)
		print("%s: best %d, middling %d (+3 at the favourite place), worst %d; finale needs %d" % [id, best, mid, worst, D.FINALE_HEARTS])
		ok(best >= D.FINALE_HEARTS, id + " best play reaches the finale")
		ok(mid + 3 >= D.FINALE_HEARTS, id + " middling play at the favourite place reaches the finale")
	print("route_test: %s" % ("PASS" if fails == 0 else "%d FAIL" % fails))
	quit(1 if fails else 0)
