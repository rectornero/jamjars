extends SceneTree
## QA fork D: round trip, new shore leave, settings persistence, leave-date heart farming.
var m

func _initialize() -> void:
	_run.call_deferred()

func _fresh() -> Node:
	if m and is_instance_valid(m):
		m.queue_free()
		await process_frame
	m = load("res://main.tscn").instantiate()
	root.add_child(m)
	await process_frame
	return m

func _play_route_step(id: String) -> void:
	m._start_date(id, m.D.CAST[id].fav)
	var guard := 0
	while guard < 400:
		guard += 1
		if m._box == null and m._scene.get("finale", false) and m._finale_choice == "stay":
			var found := false
			for c in m.root.get_children():
				if c.has_method("_finish") and not c._done:
					c._finish(); found = true
			if found:
				continue
			break
		if m._waiting_choice:
			var bs = m._choices.get_children().filter(func(b): return not b.is_queued_for_deletion())
			bs[0].emit_signal("pressed")
			continue
		if m._box == null:
			break
		m._advance()

func _run() -> void:
	for p in ["user://our_date.json", "user://our_place.json", "user://our_date_settings.cfg", "user://our_place_settings.cfg"]:
		if FileAccess.file_exists(p): DirAccess.remove_absolute(ProjectSettings.globalize_path(p))
	await _fresh()
	m.save.name = "Tess"
	# 1) heart farming via Leave the date
	var h0: int = m.hearts("aria")
	var ev0 := int(m.save.evenings)
	for i in 3:
		m._start_date("aria", m.D.CAST["aria"].fav)
		await process_frame
		var g := 0
		while not m._waiting_choice and m._box != null and g < 50:
			m._advance(); g += 1
		if m._waiting_choice:
			var bs = m._choices.get_children().filter(func(b): return not b.is_queued_for_deletion())
			# pick the highest-heart option
			bs[0].emit_signal("pressed")
		m._leave_date()
		await process_frame
	print("QA farm: aria hearts %d -> %d after 3 started-and-left dates; evenings %d -> %d; step %d" % [h0, m.hearts("aria"), ev0, int(m.save.evenings), m.step("aria")])
	m._save()
	await _fresh()
	print("QA farm persisted after reload: aria hearts %d" % m.hearts("aria"))
	# reset
	m.save.hearts = {}
	# 2) full route + gacha, then round trip
	for i in 9:
		_play_route_step("wilhelm")
	m.gacha.add_resource("postcards", 40)
	var b0 = m.gacha.banners.keys()[0]
	var pulled = m.gacha.pull(b0, "postcards", 3)
	m._save()
	var before := JSON.stringify(m.save)
	var pc_before: int = m.gacha.balance("postcards")
	var owned_before := []
	for b in m.gacha.banners.values():
		for it in b.pool:
			if m.gacha.owns(it.id): owned_before.append(it.id)
	await _fresh()
	m._save()
	var after := JSON.stringify(m.save)
	var owned_after := []
	for b in m.gacha.banners.values():
		for it in b.pool:
			if m.gacha.owns(it.id): owned_after.append(it.id)
	print("QA roundtrip save equal: %s ; postcards %d -> %d ; owned %s -> %s ; wilhelm ended %s found %s" % [before == after, pc_before, m.gacha.balance("postcards"), owned_before, owned_after, m.save.ended.get("wilhelm"), m.save.found.get("wilhelm")])
	if before != after:
		var a = JSON.parse_string(before); var b = JSON.parse_string(after)
		for k in a:
			if JSON.stringify(a[k]) != JSON.stringify(b.get(k)): print("  diff key ", k, ": ", JSON.stringify(a[k]).left(200), " vs ", JSON.stringify(b.get(k)).left(200))
	# 3) new shore leave
	m.save.unchained = true
	m._shelf(); m._new_leave(); await process_frame
	print("QA armed once: hearts %s" % JSON.stringify(m.save.hearts))
	m._new_leave(); await process_frame
	var owned_nl := []
	for b in m.gacha.banners.values():
		for it in b.pool:
			if m.gacha.owns(it.id): owned_nl.append(it.id)
	print("QA new leave: hearts %s step %s ended %s evenings %d unchained %s leaves %d found %s postcards %d owned %s log %d" % [JSON.stringify(m.save.hearts), JSON.stringify(m.save.step), JSON.stringify(m.save.ended), int(m.save.evenings), m.save.unchained, int(m.save.leaves), JSON.stringify(m.save.found), m.gacha.balance("postcards"), owned_nl, m.save.get("log", []).size()])
	await _fresh()
	print("QA new leave persisted: leaves %d found %s postcards %d" % [int(m.save.leaves), JSON.stringify(m.save.found), m.gacha.balance("postcards")])
	# 4) settings
	m.settings.set_value("text_scale", 1.5)
	m.settings.set_value("reduce_motion", true)
	m.settings.set_value("high_contrast", true)
	m.settings.set_value("music_volume", 0.25)
	await _fresh()
	print("QA settings reload: text %s reduce %s hc %s music %s ; _fs(20)=%d ; music volume_db %.2f" % [m.settings.get_value("text_scale"), m.settings.get_value("reduce_motion"), m.settings.get_value("high_contrast"), m.settings.get_value("music_volume"), m._fs(20), m.music.volume_db])
	m._settings(); await process_frame
	var labels := []
	for c in m.root.find_children("*", "Button", true, false): labels.append(c.text)
	print("QA settings buttons: ", labels)
	# music 0.25 -> press cycles
	m.settings.set_value("music_volume", 0.95); m._settings(); await process_frame
	for c in m.root.find_children("*", "Button", true, false):
		if c.text.begins_with("Music"): c.emit_signal("pressed")
	print("QA music after press at 95%%: %s" % m.settings.get_value("music_volume"))
	m.settings.set_value("music_volume", 0.0); m._apply_volume()
	print("QA music 0 -> volume_db %s" % m.music.volume_db)
	# Evenings layer reads its own settings file?
	m._crew_evenings(); await process_frame
	var pr = null
	for ch in m.root.get_children():
		if ch.has_signal("exit"): pr = ch
	print("QA Evenings settings: text %s reduce %s hc %s music %s (main has 1.5/true/true)" % [pr.settings.get_value("text_scale"), pr.settings.get_value("reduce_motion"), pr.settings.get_value("high_contrast"), pr.settings.get_value("music_volume")])
	quit(0)
