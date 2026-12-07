extends SceneTree
## QA fork D: one save case per run. QA_CASE env picks it.
## XDG_DATA_HOME=/tmp/qa/x QA_CASE=corrupt timeout 90 godot --headless --path . -s tests/qa/save_cases.gd

func _initialize() -> void:
	_run.call_deferred()

func _w(p: String, s: String) -> void:
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(s)
	f.close()

func _run() -> void:
	var c := OS.get_environment("QA_CASE")
	var od := "user://our_date.json"
	var op := "user://our_place.json"
	for p in [od, op]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	match c:
		"none": pass
		"empty": _w(od, ""); _w(op, "")
		"corrupt": _w(od, "{\"name\": \"Bo\", \"hearts\": {"); _w(op, "{\"warmth\": [1,2")
		"array": _w(od, "[1,2,3]"); _w(op, "[1,2,3]")
		"partial": _w(od, "{\"name\": \"Bo\", \"evenings\": 3}"); _w(op, "{\"player_name\": \"Bo\", \"evening\": 4}")
		"types_od": _w(od, "{\"name\": 5, \"hearts\": [], \"step\": \"x\", \"ended\": 3, \"evenings\": \"abc\", \"found\": [], \"tones\": 1, \"leave_found\": {}, \"log\": 7, \"gacha\": [], \"unchained\": \"yes\"}")
		"types_op": _w(op, "{\"player_name\": 5, \"evening\": \"x\", \"warmth\": [], \"talks_done\": 3, \"answers\": [], \"keepsakes\": {}, \"placed\": [], \"sat_with\": 2, \"liked\": [] , \"gacha\": 5}")
		"huge": _w(od, "{\"name\": \"%s\", \"evenings\": 1e30, \"hearts\": {\"aria\": 99999999999, \"martin\": -50}, \"step\": {\"aria\": 999}, \"seed\": 1e40, \"leaves\": -3}" % "N".repeat(5000)); _w(op, "{\"evening\": 1e30, \"warmth\": {\"laura\": 9999999}, \"talks_done\": {\"laura\": 999}, \"barley_total\": -5}")
		"unknown_ids": _w(od, "{\"name\": \"Bo\", \"evenings\": 2, \"hearts\": {\"nero\": 30, \"laura\": 25}, \"step\": {\"nero\": 6}, \"ended\": {\"charlotte\": \"stay\"}, \"found\": {\"zephir\": [\"stay_bold\"]}}")
	var m: Control = load("res://main.tscn").instantiate()
	root.add_child(m)
	await process_frame
	print("QA loaded save evenings=", m.save.get("evenings"), " name=", m.save.get("name"))
	var steps := ["_title", "_pick_date", "_shelf", "_open_gacha", "_settings", "_title"]
	for s in steps:
		print("QA step ", s)
		m.call(s)
		await process_frame
		await process_frame
	print("QA step _crew_evenings")
	m._crew_evenings()
	await process_frame
	await process_frame
	var pr: Node = null
	for ch in m.root.get_children():
		if ch.has_signal("exit"):
			pr = ch
	if pr:
		for s in ["show_ship", "show_bonds", "show_evening_end"]:
			print("QA place step ", s)
			pr.call(s)
			await process_frame
	print("QA saving")
	m._save()
	if pr:
		pr._save()
	print("QA DONE ", c)
	quit(0)
