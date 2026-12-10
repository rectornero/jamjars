extends SceneTree
## Photos they send (scripts/features/photos.gd): 32 photos (4 a date); sent after evenings and milestones, at most
## one an evening, each once per shore leave, recorded in the Moments album as photo_<key> (placeholder card until the
## art desk's res://assets/album/<id>_photo_<key>.png exists); "declined" counts for nothing; a new shore leave starts
## over; the result-card note and the full-screen print build; the art request lists all 32 files.
## Run: godot --headless --path . -s tests/photos_test.gd
const Ph := preload("res://scripts/features/photos.gd")
const PD := preload("res://scripts/features/photos_data.gd")
const Album := preload("res://scripts/features/album.gd")
const D := preload("res://scripts/data.gd")
const ART := "/mnt/project-files/jamjars/cq-our-place/art-requests/photos.md"

var bad := 0


func fail(msg: String) -> void:
	bad += 1
	print("FAIL: " + msg)


func _init() -> void:
	preload("res://scripts/data.gd").ORDER = preload("res://scripts/data.gd").ORDER_ALL.duplicate()   # content checks cover every route, the hidden ones too
	_run.call_deferred()


func _find(n: Node, prefix: String, out: Array) -> Array:
	if String(n.name).begins_with(prefix):
		out.append(n)
	for c in n.get_children():
		_find(c, prefix, out)
	return out


func _run() -> void:
	run_data()
	run_logic()
	await run_ui()
	run_art_request()
	print("photos_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	for c in root.get_children():
		c.queue_free()
	await process_frame
	quit(1 if bad > 0 else 0)


func run_data() -> void:
	var total := 0
	for id in D.ORDER:
		var list: Array = PD.PHOTOS.get(id, [])
		if list.size() != 4:
			fail("%s has %d photos, want 4" % [id, list.size()])
		var keys := {}
		var springs := 0
		for p in list:
			total += 1
			var w := "%s:%s" % [id, p.get("key", "?")]
			if keys.has(p.key):
				fail("duplicate " + w)
			keys[p.key] = true
			if String(p.key).is_valid_identifier() == false or String(p.key) != String(p.key).to_lower():
				fail("%s: key must be a lowercase identifier (file name)" % w)
			for f in ["title", "caption"]:
				if String(p.get(f, "")).strip_edges() == "":
					fail("%s: empty %s" % [w, f])
			if String(p.caption).to_lower().find("at a time") >= 0:
				fail("%s: 'at a time' phrasing" % w)
			var wh: Dictionary = p.get("when", {})
			if not (wh.has("after") or wh.has("moment")):
				fail("%s: no when rule" % w)
			if p.key == "springs":
				springs += 1
			if Ph.picture_path(id, p.key) != "res://assets/album/%s_photo_%s.png" % [id, p.key]:
				fail("%s: picture path %s" % [w, Ph.picture_path(id, p.key)])
		if springs != 1:
			fail("%s: %d hot-springs photos, want 1" % [id, springs])
	if total != 32:
		fail("total photos %d, want 32" % total)


## One evening with id: counted first (like main), then after_evening.
func _evening(save: Dictionary, id: String, act: String) -> Dictionary:
	save.evenings = int(save.evenings) + 1
	return Ph.after_evening(save, id, act)


func run_logic() -> void:
	var save := {"evenings": 0, "leaves": 1}
	if not _evening(save, "mara", "date").is_empty():
		fail("a photo after the first evening")
	var p1 := _evening(save, "mara", "date")
	if p1.get("key", "") != "letter" or p1.get("id", "") != "mara" or String(p1.get("caption", "")) == "":
		fail("second evening: %s" % str(p1))
	if not Album.has(save, "mara", "photo_letter"):
		fail("photo not in the album")
	var m: Dictionary = (save.album as Array).back()
	if m.title != "A letter to Nadir" or int(m.evening) != int(save.evenings):
		fail("album moment %s" % str(m))
	if Ph.result_line(p1) != "Mara sent you a photo: A letter to Nadir.":
		fail("result line: " + Ph.result_line(p1))
	if Ph.caption_for(save, "mara", "photo_letter") != String(p1.caption):
		fail("caption_for")
	# at most one an evening (a second call the same evening sends nothing)
	if not Ph.after_evening(save, "mara", "help").is_empty():
		fail("two photos in one evening")
	# a date evening doesn't bring the help/rest photo; a help evening does
	var p2 := _evening(save, "mara", "date")
	if not p2.is_empty():
		fail("date evening sent %s" % str(p2))
	p2 = _evening(save, "mara", "help")
	if p2.get("key", "") != "gerald":
		fail("help evening: %s" % str(p2))
	# declined counts for nothing
	var n_before := Ph.evenings_with(save, "mara")
	if not Ph.after_evening(save, "mara", "declined").is_empty() or Ph.evenings_with(save, "mara") != n_before:
		fail("declined counted")
	# the milestone: first kiss in the album brings the springs photo at the end of the evening
	save.evenings += 1
	Album.add(save, "mara", "first_kiss")
	var p3 := Ph.after_evening(save, "mara", "date")
	if p3.get("key", "") != "springs":
		fail("first kiss: %s" % str(p3))
	# the seventh evening with them
	var p4: Dictionary = {}
	for i in 6:
		var r := _evening(save, "mara", "rest")
		if not r.is_empty():
			p4 = r
	if p4.get("key", "") != "crab":
		fail("seventh evening: %s" % str(p4))
	for i in 10:
		if not _evening(save, "mara", "date").is_empty():
			fail("a fifth photo")
	if Ph.sent(save, "mara").size() != 4:
		fail("sent %s" % str(Ph.sent(save, "mara")))
	# other people keep their own counts
	if Ph.evenings_with(save, "aria") != 0:
		fail("aria counted")
	# a game evening counts too
	_evening(save, "aria", "game")
	if _evening(save, "aria", "game").get("key", "") != "far_pier":
		fail("game evenings don't count")
	# new shore leave: counts and sends start over; the album keeps the first leave's photos too
	var before := (save.album as Array).size()
	save.leaves = 2
	if Ph.evenings_with(save, "mara") != 0:
		fail("count kept across leaves")
	_evening(save, "mara", "date")
	if _evening(save, "mara", "date").get("key", "") != "letter":
		fail("no photo in the new shore leave")
	if (save.album as Array).size() != before + 1:
		fail("album size %d, want %d" % [(save.album as Array).size(), before + 1])
	# the save survives JSON
	var j = JSON.parse_string(JSON.stringify(save))
	_evening(j, "mara", "help")
	if not Ph.sent(j, "mara").has("letter"):
		fail("json round trip lost the sent list")
	# every date sends their first photo on the second evening
	for id in D.ORDER:
		var s := {"evenings": 0, "leaves": 1}
		_evening(s, id, "date")
		var p := _evening(s, id, "date")
		if p.get("key", "") != PD.PHOTOS[id][0].key:
			fail("%s: second evening sent %s" % [id, str(p)])
	if not Ph.after_evening({"evenings": 3}, "nobody", "date").is_empty():
		fail("unknown id")


func run_ui() -> void:
	var save := {"evenings": 0, "leaves": 1}
	for id in D.ORDER:
		for p in PD.PHOTOS[id]:
			Album.add(save, id, Ph.album_key(p.key), p.title)
	# the album shows all 32 with placeholder cards (no pictures yet) or pictures once drawn
	var page := Album.make_page(save)
	root.add_child(page)
	await process_frame
	var cards := _find(page, "Moment_", [])
	if cards.size() != 8:
		fail("album spread shows %d" % cards.size())
	for c in cards:
		if _find(c, "Placeholder", []).is_empty() and _find(c, "Picture", []).is_empty():
			fail("album card without picture or placeholder: %s" % c.name)
	page.queue_free()
	# the result-card note and the print, at two text sizes
	for ts in [1.0, 1.5]:
		var ph := {"id": "wilhelm", "key": "sandcastle", "title": "Wilhelm's sandcastle", "caption": PD.PHOTOS.wilhelm[0].caption}
		var note := Ph.make_note(ph, ts)
		root.add_child(note)
		await process_frame
		var look := _find(note, "LookPhoto", [])
		if look.is_empty():
			fail("no Look button")
			continue
		(look[0] as Button).pressed.emit()
		await process_frame
		var views := _find(root, "PhotoView", [])
		if views.size() != 1:
			fail("print not opened (%d)" % views.size())
		else:
			var v: Control = views[0]
			if _find(v, "Placeholder", []).is_empty() and _find(v, "Picture", []).is_empty():
				fail("print has no picture")
			var closed := []
			v.closed.connect(func(): closed.append(1))
			(_find(v, "Close", [])[0] as Button).pressed.emit()
			await process_frame
			if closed.size() != 1 or is_instance_valid(v) and v.is_inside_tree() and not v.is_queued_for_deletion():
				fail("print did not close")
		note.queue_free()
	var empty := Ph.make_note({}, 1.0)
	if empty.visible:
		fail("empty note visible")
	empty.free()


func run_art_request() -> void:
	if not FileAccess.file_exists(ART):
		print("photos_test: art request not on this machine, skipped (%s)" % ART)
		return
	var txt := FileAccess.get_file_as_string(ART)
	for id in D.ORDER:
		for p in PD.PHOTOS[id]:
			var f := "assets/album/%s_photo_%s.png" % [id, p.key]
			if txt.find(f) < 0:
				fail("art request misses " + f)
