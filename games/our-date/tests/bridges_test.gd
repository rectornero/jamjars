extends SceneTree
## Bridge lines: the morning card recalls last evening, the evening card recalls breakfast; nothing stale.
const Br := preload("res://scripts/features/bridges.gd")
const BF := preload("res://scripts/features/breakfast.gd")

func _initialize() -> void:
	var ok := true
	var s := {"leaves": 1, "evenings": 4}
	if Br.morning(s) != "" or Br.evening(s) != "":
		ok = false; print("FAIL empty save gave a line")
	for id in ["aria", "delia", "clem", "mara", "charlotte"]:
		for kind in ["date", "night", "game", "declined"]:
			BF.note_evening(s, id, kind)
			var m := Br.morning(s)
			if m == "" or m.length() > 56:
				ok = false; print("FAIL morning ", id, " ", kind, " -> '", m, "'")
	BF.note_evening(s, "laura", "date")
	if Br.morning(s) != "":
		ok = false; print("FAIL crew member got a bridge")
	BF.note_evening(s, "clem", "date")
	s["evenings"] = 5   # a day later: last evening's line is stale
	if Br.morning(s) != "":
		ok = false; print("FAIL stale morning line")
	s["breakfast_day"] = BF.day_key(s)
	s["breakfast_beside"] = "mara"
	if Br.evening(s) == "":
		ok = false; print("FAIL no evening line after sitting beside Mara")
	s["evenings"] = 6
	if Br.evening(s) != "":
		ok = false; print("FAIL stale evening line")
	print("bridges_test: ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)
