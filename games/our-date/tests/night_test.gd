extends SceneTree
## Nights together: gate closed at start, open when needs and bond allow; a night raises the bond and drifts needs;
## "Not tonight after all" always works and costs nothing.
var main
var f := 0
func _initialize() -> void:
	preload("res://scripts/data.gd").ORDER = preload("res://scripts/data.gd").ORDER_ALL.duplicate()   # content checks cover every route, the hidden ones too
	main = load("res://main.tscn").instantiate()
	root.add_child(main)

func _play_out() -> void:
	var g := 0
	while g < 400 and (main._box != null or _has_finish()):
		g += 1
		if _has_finish():
			for c in main.root.get_children():
				if c.has_method("_finish") and not c._done: c._finish()
			continue
		if _keep_gift():
			continue
		if main._waiting_choice:
			for b in main._choices.get_children():
				if not b.is_queued_for_deletion(): b.emit_signal("pressed"); break
		else:
			main._advance()

func _has_finish() -> bool:
	for c in main.root.get_children():
		if c.has_method("_finish") and not c.get("_done") and not c.is_queued_for_deletion(): return true
	return false

func _process(_d: float) -> bool:
	f += 1
	if f != 3:
		return false
	var N = load("res://scripts/needs.gd")
	var bad := 0
	for id in ["aria", "matilda", "wilhelm", "martin", "clem", "delia", "charlotte", "mara"]:
		main.save.hearts = {}
		main.save.needs = {}
		main.save["nights"] = {}
		main.save["opps"] = {}
		main.save["focus"] = {}
		var g0: Dictionary = N.gate(id, main.save)
		if g0.open: bad += 1; print("FAIL gate open at start ", id)
		main.save.hearts[id] = 9
		var nd: Dictionary = N.get_needs(main.save, id)
		for k in nd: nd[k] = 80
		var earned: Array = N.evening(main.save, id, "rest")
		if not earned.has(id): bad += 1; print("FAIL no opportunity earned ", id)
		var g1: Dictionary = N.gate(id, main.save)
		if not g1.open: bad += 1; print("FAIL gate closed when met ", id, g1.lines)
		main._start_night(id)
		_play_out()
		var h := int(main.save.hearts[id])
		var n := int(main.save.nights.get(id, 0))
		print("%s night: hearts %d nights %d rest %d closeness %d" % [id, h, n, main.save.needs[id].rest, main.save.needs[id].closeness])
		if h < 12 or n != 1: bad += 1
		if N.opps(main.save, id) != 0: bad += 1; print("FAIL opportunity not spent ", id)
		# refill again for the decline test
		var nd2: Dictionary = N.get_needs(main.save, id)
		for k in nd2: nd2[k] = 80
		N.evening(main.save, id, "rest")
		# decline
		main._start_night(id)
		var g := 0
		while g < 50 and not _has_finish():
			g += 1
			if main._waiting_choice:
				for b in main._choices.get_children():
					if not b.is_queued_for_deletion(): b.emit_signal("pressed"); break
			else:
				main._advance()
		for c in main.root.get_children():
			if c.has_signal("declined") and not c._done and not c.is_queued_for_deletion(): c.emit_signal("declined")
		_play_out()
		if int(main.save.hearts[id]) != h: bad += 1; print("FAIL decline changed hearts ", id)
		for w in ["help", "rest"]:
			main._start_care(id, w)
			_play_out()
	print("night_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	return true


## v1.4: the gift picker (scripts/features/gifts.gd Picker) can open at the end of an evening; keep the gift.
func _keep_gift() -> bool:
	for c in main.root.get_children():
		if c.get("keep") is Button and c.has_signal("picked") and not c.is_queued_for_deletion():
			c.keep.emit_signal("pressed")
			return true
	return false
