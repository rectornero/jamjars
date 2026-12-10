extends SceneTree
## v1.5 layout: the date picker's bottom bar (Back, the keepsake line, glimpse chips, the pocket slate, Postcards) and
## the shelf's "Log pages:" rows never overlap each other or the screen edge, at text sizes 1.0, 1.25 and 1.5.
## Run: godot --headless --path . -s tests/bar_layout_test.gd   (exit 0 = PASS)
## Pictures: xvfb-run godot --path . -s tests/bar_layout_test.gd -- --shot   (/tmp/bar_<scale>.png, /tmp/shelf_<scale>.png)
const D := preload("res://scripts/data.gd")
const Pocket := preload("res://scripts/features/pocket.gd")
const Glimpses := preload("res://scripts/features/glimpses.gd")
const BF := preload("res://scripts/features/breakfast.gd")

var main
var fails := 0
var checks := 0


func ok(c: bool, what: String) -> void:
	checks += 1
	if not c:
		fails += 1
		print("FAIL ", what)


func _initialize() -> void:
	preload("res://scripts/data.gd").ORDER = preload("res://scripts/data.gd").ORDER_ALL.duplicate()   # content checks cover every route, the hidden ones too
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	_run.call_deferred()


func _longest_keep() -> Array:
	var best := ["", ""]
	for id in main.KEEPS:
		for it in main.KEEPS[id]:
			if ("%s%s" % [it, D.CAST[id].name]).length() > (best[0] + best[1]).length():
				best = [it, id]
	return best


func _r(c: Control) -> Rect2:
	return c.get_global_rect()


func _apart(a: Rect2, b: Rect2) -> bool:
	return not a.grow(-0.5).intersects(b.grow(-0.5))


func _run() -> void:
	var shots := "--shot" in OS.get_cmdline_user_args()
	var shot_done: Array = []
	var lk := _longest_keep()
	var two_chips := 0
	for ts in [1.0, 1.25, 1.5]:
		main.settings.values["text_scale"] = ts
		for ev in range(1, 13):
			var save := {"name": "Tester", "hearts": {}, "step": {}, "ended": {}, "evenings": ev, "dates": ev, "tones": {}, "ending": {}, "found": {}, "mg": {}, "leaves": 1, "unchained": false, "leave_found": [], "seed": 7}
			save["pocket"] = {"id": lk[1], "item": lk[0], "evening": ev}
			for k in ev:   # an evening with someone each night, so the slate has messages waiting
				save.evenings = k + 1
				save.hearts[D.ORDER[k % 8]] = 6
				Pocket.after_evening(save, {"id": D.ORDER[k % 8], "act": "date", "place": "the shore"})
			save.evenings = ev
			main.save = save
			main._clear()
			await process_frame   # the last bar is freed first, so names stay as given
			main._bottom_bar()
			await process_frame
			await process_frame
			var items: Array = []
			var slate: Control = main.root.find_child("PocketSlate", true, false)
			var line: Control = main.root.find_child("PocketLine", true, false)
			var strip: Control = main.root.find_child("Glimpses", true, false)
			ok(slate != null, "slate at %s ev %d" % [ts, ev])
			ok(line != null, "keepsake line at %s ev %d" % [ts, ev])
			for c in main.root.get_children():
				if c is Control and c.visible and not c.is_queued_for_deletion() and c.name != "Glimpses":
					items.append(c)
			if strip != null and strip.visible:
				for ch in strip.get_children():
					items.append(ch)
				if strip.get_child_count() >= 2:
					two_chips += 1
			for i in items.size():
				var a: Rect2 = _r(items[i])
				ok(a.position.x >= 0.0 and a.end.x <= 1280.0, "%s on screen at %s ev %d: %s" % [items[i].name, ts, ev, a])
				ok(a.position.y >= 678.0, "%s below the cards at %s ev %d: %s" % [items[i].name, ts, ev, a])
				for j in range(i + 1, items.size()):
					ok(_apart(a, _r(items[j])), "%s and %s apart at %s ev %d: %s %s" % [items[i].name, items[j].name, ts, ev, a, _r(items[j])])
			if shots and strip != null and strip.get_child_count() >= 2 and not shot_done.has(ts):
				shot_done.append(ts)
				save["breakfast_day"] = BF.day_key(save)
				main._pick_date()
				await process_frame
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("/tmp/bar_%s.png" % ts)
			if line != null:
				ok(line.size.x >= 120.0, "keepsake line keeps some room at %s ev %d (%d px)" % [ts, ev, int(line.size.x)])
		# the shelf: its log pages rows stay on screen, apart, and below the memories
		main._shelf()
		await process_frame
		await process_frame
		var rows: Array = []
		for c in main.root.get_children():
			if c is HBoxContainer and String(c.name).begins_with("Row"):
				rows.append(c)
		ok(rows.size() >= 1, "log pages rows at %s" % ts)
		var btns: Array = []
		for rw in rows:
			for b in rw.get_children():
				btns.append(b)
		var names := btns.map(func(b): return b.text if b is Button else "")
		ok(names.any(func(t): return String(t).begins_with("Notes (")), "Notes on the shelf at %s" % ts)
		ok(names.any(func(t): return String(t).begins_with("Voicemail")), "Voicemail on the shelf at %s" % ts)
		var scr: Control = null
		for c in main.root.get_children():
			if c is ScrollContainer:
				scr = c
		for i in btns.size():
			var a: Rect2 = _r(btns[i])
			ok(a.position.x >= 0.0 and a.end.x <= 1280.0, "shelf %s on screen at %s: %s" % [names[i], ts, a])
			if scr:
				ok(_apart(a, _r(scr)), "shelf %s below the memories at %s" % [names[i], ts])
			for j in range(i + 1, btns.size()):
				ok(_apart(a, _r(btns[j])), "shelf %s and %s apart at %s" % [names[i], names[j], ts])
		print("text %s: shelf in %d row(s)" % [ts, rows.size()])
		if shots:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("/tmp/shelf_%s.png" % ts)
	ok(two_chips > 0, "some day has two glimpse chips")
	main.settings.values["text_scale"] = 1.0
	print("bar_layout_test: %d checks, %s" % [checks, "PASS" if fails == 0 else "FAIL %d" % fails])
	quit(fails)
