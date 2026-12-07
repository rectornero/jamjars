extends SceneTree
## QA (meta): screens, save/load, settings, input on the real main.tscn.
## XDG_DATA_HOME=/tmp/qa/meta_xdg timeout 120 xvfb-run -a godot --path . -s tests/qa/meta_main.gd -- state=fresh shots=1
## states: fresh (no file), empty, corrupt, old (v0.5-style save, no best/seed/rng), all (everything owned), cleared (all stages)

const D := preload("res://scripts/data.gd")
const SAVE := "user://shooting_stars_save.json"
var fails := 0
var state := "fresh"
var shots := false
var m: Control

func ok(c: bool, msg: String) -> void:
	print(("PASS " if c else "FAIL ") + "[%s] %s" % [state, msg])
	if not c: fails += 1

func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		if kv.size() == 2 and kv[0] == "state": state = kv[1]
		if kv.size() == 2 and kv[0] == "shots": shots = kv[1] == "1"
	_prep()
	_run.call_deferred()

func _write(txt: String) -> void:
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	f.store_string(txt)
	f.close()

func _prep() -> void:
	if FileAccess.file_exists(SAVE): DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	if FileAccess.file_exists("user://jj_settings.cfg"): DirAccess.remove_absolute(ProjectSettings.globalize_path("user://jj_settings.cfg"))
	match state:
		"empty": _write("")
		"corrupt": _write("{\"gacha\": {\"resources\": {\"terasparks\": 40}, \"owned\": ")
		"old": _write(JSON.stringify({"gacha": {"v": 1, "resources": {"terasparks": 90}, "owned": {"cutter": {"count": 2, "source": "pulled", "first_banner": "rescue"}}, "greenhouse": false, "gag_seen": {}, "pulls_total": 3},
			"gear": ["heart_lantern"], "cleared": ["harbour"], "gentle": false, "sel": {"ship": "cutter", "pilot": "aria", "gear": ["heart_lantern"], "stage": 1}}))
		"oldsel": _write(JSON.stringify({"gacha": {}, "gear": [], "cleared": [], "sel": {"ship": "contrary"}}))
		"wrongtypes": _write(JSON.stringify({"gacha": [], "gear": {}, "cleared": "x", "sel": [], "best": []}))
		"all", "cleared":
			var cl := []
			for st in D.STAGES: cl.append(st.id)
			var owned := {}
			if state == "all":
				for id in D.SHIPS:
					if D.SHIPS[id].rarity != "": owned[id] = {"count": 3, "source": "pulled", "first_banner": "rescue"}
			var best := {}
			for st in D.STAGES:
				best[st.id] = {"hits": 2, "time": 101.5, "bosses": 3, "ship": "duet", "pilot": "lucene"}
			_write(JSON.stringify({"seed": 4242, "gacha": {"v": 1, "resources": {"terasparks": 5000}, "owned": owned, "greenhouse": false, "gag_seen": {}, "pulls_total": 40, "rng_seed": "4242", "rng_state": "123456789"},
				"gear": D.GEAR.keys() if state == "all" else [], "cleared": cl, "gentle": true, "sel": {"ship": "duet" if state == "all" else "contrary", "pilot": "lucene", "gear": [], "stage": D.STAGES.size() - 1}, "earned_total": 999, "sorties": 9, "best": best}))

func _frames(n := 3) -> void:
	for i in n: await process_frame

func _shot(name: String) -> void:
	if not shots: return
	await _frames(4)
	var img := root.get_texture().get_image()
	if img and not img.is_empty():
		img.save_png("/tmp/qa/shots/meta_%s_%s.png" % [state, name])

func _run() -> void:
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await _frames(3)
	ok(m.gacha != null, "main ready; sparks=%d owned=%d cleared=%s" % [m.gacha.balance(D.SPARK), m.gacha.owned.size(), str(m.save.cleared)])
	await _shot("title")
	m._hangar(); await _frames(); await _shot("hangar")
	m._rescue(); await _frames(); await _shot("rescue")
	m._title(); await _frames()
	m._rescue(); await _frames()  # second visit: duplicate signal connection?
	m._settings_screen(); await _frames(); await _shot("settings")
	m._yards(); await _frames(); await _shot("yards")
	m._credits(); await _frames()
	for si in D.STAGES.size():
		var r := {"endless": D.STAGES[si].get("endless", false), "bosses": 2, "cleared": si % 2 == 0, "retreated": si == 5, "sparks": 37, "lost": 4, "kills": 20, "hits": 1, "time": 88.0, "stage": si, "ship": m.sel.ship, "pilot": m.sel.pilot, "best": true}
		m._result(r, D.STAGES[si].gear)
		await _frames(2)
	await _shot("result")
	# --- rewards saved: first clear of the current stage
	var stg: int = 0
	for i in D.STAGES.size():
		if not m.save.cleared.has(D.STAGES[i].id) and not D.STAGES[i].get("endless", false): stg = i; break
	m.sel.stage = stg
	var before: int = m.gacha.balance(D.SPARK)
	var r2 := {"endless": false, "bosses": 1, "cleared": true, "retreated": false, "sparks": 50, "lost": 0, "kills": 30, "hits": 0, "time": 99.0, "stage": stg, "ship": m.sel.ship, "pilot": m.sel.pilot}
	m._on_finished(r2)
	await create_timer(0.8).timeout
	var sv = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	ok(sv is Dictionary, "save written after _on_finished")
	if sv is Dictionary:
		ok(int(sv.gacha.resources.terasparks) == before + 50, "sparks saved (%s vs %d)" % [str(sv.gacha.resources.terasparks), before + 50])
		ok(sv.cleared.has(D.STAGES[stg].id), "clear saved")
		var gear_ok := true
		for g in D.STAGES[stg].gear: if not sv.gear.has(g): gear_ok = false
		ok(gear_ok, "first-clear gear saved")
		ok(sv.has("best") and sv.best.has(D.STAGES[stg].id), "logbook best saved")
		ok(sv.has("seed") and sv.gacha.has("rng_state"), "seed + rng state saved")
	# loss and retreat pay out
	var b2: int = m.gacha.balance(D.SPARK)
	m._on_finished({"endless": false, "bosses": 0, "cleared": false, "retreated": true, "sparks": 21, "lost": 0, "kills": 3, "hits": 2, "time": 20.0, "stage": 0, "ship": m.sel.ship, "pilot": m.sel.pilot})
	await create_timer(0.8).timeout
	sv = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	ok(int(sv.gacha.resources.terasparks) == b2 + 21, "retreat sparks saved")
	# endless best
	var last := D.STAGES.size() - 1
	m._on_finished({"endless": true, "bosses": 4, "cleared": false, "retreated": false, "sparks": 5, "lost": 0, "kills": 3, "hits": 9, "time": 9999.0, "stage": last, "ship": m.sel.ship, "pilot": m.sel.pilot})
	await create_timer(0.8).timeout
	sv = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
	ok(sv.has("best") and float(sv.best[D.STAGES[last].id].time) == 9999.0, "Starfall best saved")
	# --- full round trip: reload a fresh main from this save and compare
	var snap: Dictionary = m.gacha.to_dict()
	var sel_snap: String = JSON.stringify(m.sel)
	var save_snap: Dictionary = m.save.duplicate(true)
	m.queue_free(); await _frames(2)
	m = load("res://main.tscn").instantiate()
	root.add_child(m); await _frames(2)
	var s2: Dictionary = m.gacha.to_dict()
	ok(int(s2.resources.terasparks) == int(snap.resources.terasparks) and s2.owned.size() == snap.owned.size() and s2.rng_state == snap.rng_state and s2.greenhouse == snap.greenhouse, "gacha round-trip %s / %s" % [JSON.stringify(s2), JSON.stringify(snap)])
	ok(JSON.stringify(m.save.cleared) == JSON.stringify(save_snap.cleared) and JSON.stringify(m.save.gear) == JSON.stringify(save_snap.gear) and m.save.best.size() == save_snap.best.size(), "cleared/gear/best round-trip")
	ok(JSON.stringify(m.sel) == sel_snap, "sel round-trip %s vs %s" % [JSON.stringify(m.sel), sel_snap])
	m._hangar(); await _frames()
	# --- settings persist
	m.settings.set_value("text_scale", 1.5)
	m.settings.set_value("reduce_motion", true)
	m.settings.set_value("master_volume", 0.3)
	m.settings.set_value("music_volume", 0.2)
	m.settings.set_value("show_odds_always", false)
	var S = load("res://addons/jj_kit/jj_settings.gd").new(); S.load_settings()
	ok(float(S.get_value("text_scale")) == 1.5 and S.get_value("reduce_motion") == true and absf(float(S.get_value("master_volume")) - 0.3) < 0.001 and absf(float(S.get_value("music_volume")) - 0.2) < 0.001 and S.get_value("show_odds_always") == true, "settings persisted")
	ok(absf(AudioServer.get_bus_volume_db(0) - linear_to_db(0.3)) < 0.01, "master volume applied to bus (%.2f dB)" % AudioServer.get_bus_volume_db(0))
	ok(absf(m.music.volume_db - (linear_to_db(0.2) - 8.0)) < 0.01, "music volume applied")
	ok(m.theme.default_font_size == 27, "theme default font size follows text size live (got %d, want 27)" % m.theme.default_font_size)
	m._title(); await _frames(30)  # reduce motion title: tween with loops and no tweeners
	await _shot("title_big_text")
	# --- input on a real sortie
	m._launch(); await _frames(2)
	var so = m.sortie
	ok(so != null and so.reduce_motion, "sortie launched with reduce_motion")
	for spec in [["space", _key(KEY_SPACE)], ["k", _key(KEY_K)], ["x", _key(KEY_X)], ["shift", _key(KEY_SHIFT)], ["padA", _joy(JOY_BUTTON_A)], ["padRB", _joy(JOY_BUTTON_RIGHT_SHOULDER)], ["rclick", _mouse(MOUSE_BUTTON_RIGHT)]]:
		so.charge = 100.0
		root.push_input(spec[1])
		await _frames(1)
		ok(so.charge < 100.0, "special via %s through the viewport (charge %.0f)" % [spec[0], so.charge])
		ok(so.flash == 0.0, "no flash with reduce motion after special (%s)" % spec[0])
	# movement
	for spec in [["right arrow", KEY_RIGHT, Vector2(1, 0)], ["D", KEY_D, Vector2(1, 0)], ["left arrow", KEY_LEFT, Vector2(-1, 0)], ["A", KEY_A, Vector2(-1, 0)], ["up", KEY_UP, Vector2(0, -1)], ["W", KEY_W, Vector2(0, -1)], ["down", KEY_DOWN, Vector2(0, 1)], ["S", KEY_S, Vector2(0, 1)]]:
		so.pos = Vector2(500, 380)
		var p0: Vector2 = so.pos
		so.paused = true
		Input.parse_input_event(_key(spec[1]))
		await _frames(1)
		so._move_player(0.05)
		var ev := _key(spec[1]); ev.pressed = false
		Input.parse_input_event(ev)
		await _frames(1)
		so.paused = false
		var d: Vector2 = (so.pos - p0).normalized()
		ok(d.dot(spec[2]) > 0.9, "move with %s (delta %s)" % [spec[0], str(so.pos - p0)])
	# pad stick
	var jm := InputEventJoypadMotion.new(); jm.axis = JOY_AXIS_LEFT_X; jm.axis_value = 1.0
	so.paused = true
	Input.parse_input_event(jm); await _frames(1)
	so.pos = Vector2(500, 380); so._move_player(0.05)
	ok(so.pos.x > 500.0, "move with pad left stick (x %.1f)" % so.pos.x)
	jm = jm.duplicate(); jm.axis_value = 0.0; Input.parse_input_event(jm); await _frames(1)
	var jd := InputEventJoypadButton.new(); jd.button_index = JOY_BUTTON_DPAD_RIGHT; jd.pressed = true
	Input.parse_input_event(jd); await _frames(1)
	so.pos = Vector2(500, 380); so._move_player(0.05)
	ok(so.pos.x > 500.0, "move with pad d-pad")
	jd = jd.duplicate(); jd.pressed = false; Input.parse_input_event(jd); await _frames(1)
	so.paused = false
	for act in ["ui_cancel", "ui_left", "ui_accept"]:
		print("INFO InputMap %s: %s" % [act, str(InputMap.action_get_events(act).map(func(e): return e.as_text()))])
	print("INFO main root mouse_filter=%d main mouse_filter=%d" % [m.root.mouse_filter, m.mouse_filter])
	var rc := _mouse(MOUSE_BUTTON_RIGHT); so.charge = 100.0
	so._unhandled_input(rc)
	print("INFO right click delivered directly to sortie._unhandled_input consumes charge: %s" % (so.charge < 100.0))
	# hit with reduce motion
	if so.has_method("_hurt"):
		pass
	# pause and retreat
	so.sparks = 33
	root.push_input(_key(KEY_ESCAPE)); await _frames(1)
	ok(so.paused, "Esc pauses")
	var pb := _joy(JOY_BUTTON_START)
	root.push_input(_key(KEY_ESCAPE)); await _frames(1)
	ok(not so.paused, "Esc resumes")
	root.push_input(pb); await _frames(1)
	print("INFO pad Start pauses: %s" % so.paused)
	if so.paused: root.push_input(pb); await _frames(1)
	root.push_input(_joy(JOY_BUTTON_B)); await _frames(1)
	print("INFO pad B pauses: %s" % so.paused)
	if not so.paused: root.push_input(_key(KEY_ESCAPE)); await _frames(1)
	var sb: int = m.gacha.balance(D.SPARK)
	root.push_input(_key(KEY_R)); await _frames(1)
	ok(so.done, "R in pause heads home")
	await create_timer(1.0).timeout
	ok(m.gacha.balance(D.SPARK) == sb + 33, "retreat kept carried sparks (%d -> %d)" % [sb, m.gacha.balance(D.SPARK)])
	ok(m.last_result.get("retreated", false), "result marked retreated")
	await _shot("after_retreat")
	print("RESULT meta_main[%s] fails=%d" % [state, fails])
	quit()

func _key(k: Key) -> InputEventKey:
	var e := InputEventKey.new(); e.keycode = k; e.physical_keycode = k; e.pressed = true
	return e

func _joy(b: JoyButton) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = true
	return e

func _mouse(b: MouseButton) -> InputEventMouseButton:
	var e := InputEventMouseButton.new(); e.button_index = b; e.pressed = true; e.position = Vector2(640, 400); e.global_position = Vector2(640, 400)
	return e
