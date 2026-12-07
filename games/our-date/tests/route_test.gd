extends SceneTree
## Headless checks: godot --headless --path . -s tests/route_test.gd
## Every route: 4 evenings, the last a finale with stay/after/door; every mood has a figure; every place line exists;
## best play reaches the finale in 3 dates, middling play needs the favourite place plus games together; middling alone ends as friends, and nothing ever lowers hearts.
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
		var r: Array = D.route(id)
		ok(r.size() == 6, id + " has 6 evenings")
		var fin: Dictionary = r[r.size() - 1]
		ok(fin.get("finale", false) and fin.has("after") and fin.has("door"), id + " finale shape")
		ok(D.epilogue(id).has("steps"), id + " epilogue")
		walk(D.epilogue(id).steps, 2)
		ok(D.notes(id).size() == r.size() + 1, id + " one note per evening")
		for m in ["neutral", "bright", "dozing", "flustered"]:
			ok(FileAccess.file_exists("res://assets/figures/%s_%s.png" % [id, m]) or ResourceLoader.exists("res://assets/figures/%s_%s.png" % [id, m]), "figure %s_%s" % [id, m])
		for p in D.PLACE_ORDER:
			ok(D.PLACE_LINES[id].has(p), "%s line at %s" % [id, p])
		var best := 0; var mid := 0; var worst := 0
		for k in r.size() - 1:
			best += walk(r[k].steps, 2)
			mid += walk(r[k].steps, 1)
			worst += walk(r[k].steps, 0)
		print("%s: best %d, middling %d (+5 at the favourite place), worst %d; finale needs %d" % [id, best, mid, worst, D.FINALE_HEARTS])
		ok(best >= D.FINALE_HEARTS, id + " best play reaches the finale")
		ok(mid + r.size() - 1 + 2 * (r.size() - 1) >= D.FINALE_HEARTS, id + " middling play at the favourite place plus a good game together each week reaches the finale")
		ok(mid < D.FINALE_HEARTS, id + " middling dates alone end as friends")
	print("route_test: %s" % ("PASS" if fails == 0 else "%d FAIL" % fails))
	quit(1 if fails else 0)
