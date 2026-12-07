extends SceneTree
## Partial, mistyped and corrupt saves: every case must start, open every screen and write a clean save.
## godot --headless --path . -s tests/save_test.gd -- case=<name>   (one case per run, so a crash names its case)
## godot --headless --path . -s tests/save_test.gd                  (lists the cases)
## Moves any real save aside first and puts it back after.

const SAVE := "user://shooting_stars_save.json"
const FULL := "{\"seed\": 12345, \"gentle\": true, \"earned_total\": 640, \"sorties\": 5, \"gear\": [\"spare_match\", \"heart_lantern\"], \"cleared\": [\"harbour\", \"survey\"], \"best\": {\"harbour\": {\"hits\": 1, \"time\": 101.5, \"ship\": \"cutter\", \"pilot\": \"laura\"}, \"starfall\": {\"hits\": 3, \"time\": 300.0, \"bosses\": 4, \"ship\": \"contrary\", \"pilot\": \"nero\"}}, \"sel\": {\"ship\": \"cutter\", \"pilot\": \"laura\", \"gear\": [\"heart_lantern\"], \"stage\": 2}, \"gacha\": {\"v\": 1, \"resources\": {\"terasparks\": 77}, \"owned\": {\"cutter\": {\"count\": 2, \"source\": \"pulled\", \"first_banner\": \"rescue\"}}, \"greenhouse\": false, \"gag_seen\": {}, \"pulls_total\": 9, \"rng_seed\": \"12345\", \"rng_state\": \"-3967554590671732814\"}}"
const CASES := {
	"full": FULL,
	"torn_with_tmp": "{\"seed\": 123",  # a torn save next to a whole .tmp: the .tmp wins
	"missing": null,
	"empty": "",
	"truncated": "{\"gacha\": {\"resources\": {\"terasparks\": 40}, \"own",
	"not_json": "hello",
	"array": "[1, 2, 3]",
	"number": "42",
	"empty_object": "{}",
	"partial_sel": "{\"sel\": {\"pilot\": \"laura\"}}",
	"sel_not_dict": "{\"sel\": \"contrary\"}",
	"sel_bad_values": "{\"sel\": {\"ship\": \"no_such_ship\", \"pilot\": 7, \"gear\": \"spare_biscuit\", \"stage\": \"x\"}}",
	"sel_stage_range": "{\"sel\": {\"ship\": \"contrary\", \"pilot\": \"nero\", \"gear\": [], \"stage\": 99}}",
	"sel_gear_bad": "{\"sel\": {\"ship\": \"contrary\", \"pilot\": \"nero\", \"gear\": [\"nope\", 3, null, \"nope\"], \"stage\": 0}}",
	"lists_mistyped": "{\"gear\": \"x\", \"cleared\": 5, \"gentle\": \"yes\", \"earned_total\": \"lots\", \"sorties\": null}",
	"best_mistyped": "{\"best\": [1], \"cleared\": [\"harbour\"]}",
	"best_entry_mistyped": "{\"best\": {\"harbour\": 3, \"x\": {\"hits\": \"a\"}}}",
	"seed_mistyped": "{\"seed\": \"abc\"}",
	"gacha_not_dict": "{\"gacha\": [1, 2]}",
	"gacha_fields_mistyped": "{\"gacha\": {\"resources\": [1], \"owned\": \"cutter\", \"gag_seen\": 3, \"pulls_total\": \"x\", \"rng_seed\": {}, \"rng_state\": []}}",
	"gacha_owned_entries": "{\"gacha\": {\"resources\": {\"terasparks\": \"40\"}, \"owned\": {\"cutter\": 1, \"no_such_ship\": {\"count\": 1}}}}",
}

var main
var case_name := ""


func _initialize() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		if kv.size() == 2: args[kv[0]] = kv[1]
	case_name = args.get("case", "")
	if not CASES.has(case_name):
		print("cases: ", " ".join(CASES.keys()))
		quit()
		return
	var real := ProjectSettings.globalize_path(SAVE)
	if FileAccess.file_exists(SAVE):
		DirAccess.rename_absolute(real, real + ".bak-save-test")
	if CASES[case_name] != null:
		var f := FileAccess.open(SAVE, FileAccess.WRITE)
		f.store_string(CASES[case_name])
		f.close()
	if case_name == "torn_with_tmp":
		var t := FileAccess.open(SAVE + ".tmp", FileAccess.WRITE)
		t.store_string(FULL)
		t.close()
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	_run.call_deferred()


func _run() -> void:
	await process_frame
	main._hangar()
	await process_frame
	main._yards()
	await process_frame
	main._rescue()
	await process_frame
	main._title()
	await process_frame
	main._write_save()
	var d = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	var ok: bool = d is Dictionary and d.get("sel") is Dictionary and d.get("gear") is Array \
		and d.get("cleared") is Array and d.get("gacha") is Dictionary and d.get("best", {}) is Dictionary \
		and String(d.sel.get("ship", "")) != "" and main.D.SHIPS.has(String(d.sel.ship))
	if ok and case_name in ["full", "torn_with_tmp"]:
		# A whole, well-formed save must come back unchanged.
		var want = JSON.parse_string(FULL)
		for k in ["seed", "gentle", "earned_total", "sorties", "gear", "cleared", "best", "sel"]:
			if JSON.stringify(d[k]) != JSON.stringify(want[k]):
				ok = false; print("  changed ", k, ": ", JSON.stringify(d[k]), " was ", JSON.stringify(want[k]))
		for k in ["resources", "owned", "pulls_total", "rng_seed", "rng_state"]:
			if JSON.stringify(d.gacha[k]) != JSON.stringify(want.gacha[k]):
				ok = false; print("  changed gacha.", k, ": ", JSON.stringify(d.gacha[k]), " was ", JSON.stringify(want.gacha[k]))
	if FileAccess.file_exists(SAVE + ".tmp"):
		ok = false; print("  a .tmp was left behind")
	print("case %-22s %s" % [case_name, "PASS" if ok else "FAIL: " + JSON.stringify(d)])
	var real := ProjectSettings.globalize_path(SAVE)
	DirAccess.remove_absolute(real)
	if FileAccess.file_exists(SAVE + ".bak-save-test"):
		DirAccess.rename_absolute(real + ".bak-save-test", real)
	quit()
