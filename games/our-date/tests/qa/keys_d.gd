extends SceneTree
## QA fork D: keyboard (Esc, Enter, number keys, Tab) on each screen via push_input.
var m

func _initialize() -> void:
	_run.call_deferred()

func _key(k: Key) -> void:
	var e := InputEventKey.new(); e.keycode = k; e.physical_keycode = k; e.pressed = true
	root.push_input(e)
	var u := InputEventKey.new(); u.keycode = k; u.physical_keycode = k; u.pressed = false
	root.push_input(u)

func _sig() -> String:
	# screen signature: class/script names of root children + first label/button texts
	var parts := []
	for c in m.root.get_children():
		var s = c.get_script()
		parts.append(s.resource_path.get_file() if s else c.get_class())
	var btns := []
	for b in m.root.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and not b.is_queued_for_deletion(): btns.append(b.text.left(24))
	return "%s | btns=%s" % [",".join(parts).left(120), str(btns.slice(0, 5))]

func _try(name: String, k: Key) -> void:
	var a := _sig()
	var f = root.gui_get_focus_owner()
	_key(k)
	await process_frame
	await process_frame
	var b := _sig()
	print("QA %-28s key %-8s focus=%s changed=%s%s" % [name, OS.get_keycode_string(k), (f.text.left(20) if f is Button else str(f)), a != b, ("" if a == b else "\n     before: " + a + "\n     after:  " + b)])

func _run() -> void:
	for p in ["user://our_date.json", "user://our_place.json"]:
		if FileAccess.file_exists(p): DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await process_frame
	await _try("age gate", KEY_ESCAPE)
	await _try("age gate", KEY_ENTER)
	await _try("age gate", KEY_TAB)
	m._title(); await process_frame
	await _try("title", KEY_ESCAPE)
	await _try("title", KEY_ENTER)
	m.save.name = "Tess"
	m._title(); await process_frame
	m._pick_date(); await process_frame
	await _try("pick date", KEY_ESCAPE)
	await _try("pick date", KEY_1)
	m._pick_place("aria"); await process_frame
	await _try("pick place", KEY_ESCAPE)
	await _try("pick place", KEY_1)
	m._start_date("aria", "shore"); await process_frame
	await _try("date line", KEY_ESCAPE)
	var g := 0
	while not m._waiting_choice and g < 40:
		_key(KEY_ENTER); await process_frame; g += 1
	print("QA date: Enter pressed %d times to reach choices: waiting_choice=%s" % [g, m._waiting_choice])
	await _try("date choices", KEY_1)
	print("QA   after KEY_1 waiting_choice=%s" % m._waiting_choice)
	await _try("date choices", KEY_ENTER)
	print("QA   after ENTER waiting_choice=%s" % m._waiting_choice)
	await _try("date choices", KEY_TAB)
	await _try("date choices", KEY_ENTER)
	print("QA   after TAB+ENTER waiting_choice=%s" % m._waiting_choice)
	# double-fire check: count advances per Enter
	if not m._waiting_choice:
		var q0: int = m._queue.size()
		_key(KEY_ENTER); await process_frame
		print("QA   one Enter consumed %d queue steps" % (q0 - m._queue.size()))
	m._leave_date(); await process_frame
	# Closer
	m._date_id = "aria"; m._place = "shore"; m._closer(); await process_frame
	await _try("closer", KEY_ESCAPE)
	await _try("closer", KEY_ENTER)
	await _try("closer", KEY_1)
	m._lights_out(); await process_frame
	await _try("lights out", KEY_ESCAPE)
	await _try("lights out", KEY_ESCAPE)
	# games
	for id in ["aria", "matilda", "wilhelm", "martin", "clem", "delia", "charlotte", "mara"]:
		m._minigame(id); await process_frame
		await _try("game " + id, KEY_ESCAPE)
		await _try("game " + id, KEY_ENTER)
		await _try("game " + id, KEY_SPACE)
	m._open_gacha(); await process_frame
	await _try("gacha", KEY_ESCAPE)
	m._shelf(); await process_frame
	await _try("shelf", KEY_ESCAPE)
	m._settings(); await process_frame
	await _try("settings", KEY_ESCAPE)
	m._credits(); await process_frame
	await _try("credits", KEY_ESCAPE)
	m._crew_evenings(); await process_frame; await process_frame
	await _try("evenings title", KEY_ESCAPE)
	var pr = null
	for ch in m.root.get_children():
		if ch.has_signal("exit"): pr = ch
	if pr:
		pr.show_ship(); await process_frame
		await _try("evenings ship", KEY_ESCAPE)
		pr.show_bonds(); await process_frame
		await _try("evenings bonds", KEY_ESCAPE)
	quit(0)
