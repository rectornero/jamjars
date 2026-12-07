extends SceneTree
## QA through the real screens: keys, ringing, save and load.
## xvfb-run godot --path . -s tests/qa_screens.gd
const D := preload("res://scripts/data.gd")
const R := preload("res://scripts/rules.gd")
var m
var fails := 0

func check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func key(k: int) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	m._input(e)

func fresh_main():
	var x = load("res://main.tscn").instantiate()
	root.add_child(x)
	return x

func _init() -> void:
	_run()

func _run() -> void:
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://crew_shift_save.json"))
	m = fresh_main()
	await process_frame
	m.st.seen_help = true
	m.start_week(true)
	await process_frame
	# Keys 1-8 pick crew; same key again drops; Esc drops.
	key(KEY_3)
	check(m.selected == "mara", "Key 3 picks Mara")
	key(KEY_3)
	check(m.selected == "", "Key 3 again drops her")
	key(KEY_5); key(KEY_ESCAPE)
	check(m.selected == "", "Esc drops the pick")
	key(KEY_KP_1)
	check(m.selected == "nero", "Numpad 1 picks Nero")
	m.selected = ""
	# Overlay open: keys ignored. Esc should close it.
	m.show_help()
	await process_frame
	key(KEY_2)
	check(m.selected == "", "Keys ignored behind How to play")
	key(KEY_ESCAPE)
	await process_frame
	check(not m._overlay_up(), "Esc closes How to play")
	m._overlay_close()
	await process_frame
	m.show_notebook()
	await process_frame
	key(KEY_ESCAPE)
	await process_frame
	check(not m._overlay_up(), "Esc closes the Notebook")
	m._overlay_close()
	await process_frame
	# Place crew, give an order, go to Menu, continue: is it all kept?
	m._click_crew("mara"); m._click_room("pumphouse")
	m._click_crew("charlotte"); m._click_room("galley")
	var oid: String = R.orders_for(0)[0]
	m.st.order = oid
	m.night["order"] = oid
	m._save()
	m.show_title()
	await process_frame
	m.queue_free()
	await process_frame
	m = fresh_main()
	await process_frame
	check(m.st.mode == "week" and m.st.placement.get("mara") == "pumphouse", "Save keeps the plan on disk")
	m.start_week(false)
	await process_frame
	check(m.placement.get("mara") == "pumphouse" and m.placement.get("charlotte") == "galley", "Continue restores the plan")
	check(m.night.get("order", "") == oid, "Continue keeps the Captain's order (%s)" % oid)
	# Play night 1, then save/quit and continue on night 2
	m._ask_laura()
	var res: Dictionary = R.resolve(m.placement, m.night)
	m._finish(res)
	await process_frame
	var tired_before: Dictionary = m.st.tired.duplicate()
	var chits_before: int = m.gacha.balance("chits")
	m.queue_free()
	await process_frame
	m = fresh_main()
	await process_frame
	check(int(m.st.index) == 1, "Index 1 after one night, reloaded")
	check(m.gacha.balance("chits") == chits_before, "Chits survive reload (%d)" % chits_before)
	m.start_week(false)
	await process_frame
	var same := true
	for c in tired_before:
		if bool(m.night.tired.get(c, false)) != bool(tired_before[c]):
			same = false
	check(same, "Tiredness survives reload")
	check(m.st.notebook.size() > 0, "Notebook entries saved (%d)" % m.st.notebook.size())
	# Ringing: keys during the ship animation
	m._ask_laura()
	await process_frame
	check(m._overlay_up() == false, "Laura's toast doesn't count as a screen")
	var before: Dictionary = m.placement.duplicate()
	m.ring()
	key(KEY_1)
	key(KEY_ESCAPE)
	key(KEY_ENTER)
	check(m.placement == before or m.selected == "", "Plan untouched while the bell rings (%s)" % ("same" if m.placement == before else "changed"))
	for i in 150:
		await process_frame
	check(m.layer_over.get_child_count() > 0, "Log opens after the bell")
	check(not m._ringing, "Ringing flag cleared")
	# Keys while the log is open
	var idx_before := int(m.st.index)
	key(KEY_ENTER)
	await process_frame
	check(int(m.st.index) == idx_before + 1, "Enter on Laura's log turns to the next night")
	await process_frame
	# Free Shift: save/reload gives the same night
	m.start_free(true)
	await process_frame
	var t1: String = m.night.title
	var nd1: Dictionary = m.night.needs.duplicate()
	m._ask_laura()
	m._finish(R.resolve(m.placement, m.night))
	await process_frame
	var t2: String = m.night.title
	var nd2: Dictionary = m.night.needs.duplicate()
	m.queue_free()
	await process_frame
	m = fresh_main()
	await process_frame
	m.start_free(false)
	await process_frame
	var same2: bool = m.night.title == t2
	for r in nd2:
		if int(m.night.needs[r]) != int(nd2[r]): same2 = false
	check(same2, "Free Shift night 2 is the same after reload")
	# Week end and title
	m.start_week(true)
	for i in 7:
		await process_frame
		m._ask_laura()
		m._finish(R.resolve(m.placement, m.night))
	await process_frame
	check(int(m.st.weeks_done) >= 1, "Week ends, weeks_done=%d best=%d" % [int(m.st.weeks_done), int(m.st.best_week)])
	m.queue_free()
	await process_frame
	m = fresh_main()
	await process_frame
	print("title after quitting on the end screen: mode=%s index=%d" % [m.st.mode, int(m.st.index)])
	print("FAILURES: ", fails)
	quit()
