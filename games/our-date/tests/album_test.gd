extends SceneTree
## Moments album (scripts/features/album.gd): records once per person/moment/shore leave with the evening number,
## and the code-drawn log page shows a placeholder card (title + "evening n") when no picture exists, eight to a spread.
## Run: godot --headless --path . -s tests/album_test.gd
const AL := preload("res://scripts/features/album.gd")

var fails := 0


func _fail(msg: String) -> void:
	fails += 1
	print("FAIL ", msg)


func _find(n: Node, name_prefix: String, out: Array) -> Array:
	if String(n.name).begins_with(name_prefix):
		out.append(n)
	for c in n.get_children():
		_find(c, name_prefix, out)
	return out


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var save := {"evenings": 3, "leaves": 1}
	if not AL.add(save, "aria", "first_date", ""):
		_fail("first add")
	if AL.add(save, "aria", "first_date", "again"):
		_fail("same moment recorded twice")
	var m: Dictionary = save.album[0]
	if m.title != "First date with Aria" or int(m.evening) != 3 or int(m.leave) != 1:
		_fail("default title / evening: %s" % str(m))
	save.evenings = 7
	AL.add(save, "wilhelm", "first_night", "")
	AL.add(save, "clem", "story_end", "Clem: One Mark Every Night")
	AL.add(save, "mara", "first_kiss", "", 5)
	if int(save.album[3].evening) != 5 or save.album[2].title != "Clem: One Mark Every Night":
		_fail("explicit evening / title")
	if AL.picture_path("aria", "first_date") != "res://assets/album/aria_first_date.png":
		_fail("picture path")
	if AL.caption(save.album[1]) != "evening 7":
		_fail("caption")
	# a new shore leave may record the same moment again, and says so
	save.leaves = 2
	if not AL.add(save, "aria", "first_date", "") or AL.caption(save.album[4]).find("shore leave 2") < 0:
		_fail("new shore leave")
	# survives a JSON round trip (save file)
	var j = JSON.parse_string(JSON.stringify(save))
	if not AL.has(j, "aria", "first_date") or AL.add(j, "aria", "first_date", ""):
		_fail("json round trip")

	# empty page
	var empty := AL.make_page({})
	get_root().add_child(empty)
	if _find(empty, "Empty", []).is_empty():
		_fail("empty page message")

	# five moments: one spread, five placeholder cards with title and evening
	var page := AL.make_page(save)
	get_root().add_child(page)
	await process_frame
	var cards := _find(page, "Moment_", [])
	if cards.size() != 5:
		_fail("cards on page: %d" % cards.size())
	for c in cards:
		var ph := _find(c, "Placeholder", [])
		var t := _find(c, "Title", [])
		var ev := _find(c, "Evening", [])
		if ph.is_empty() or t.is_empty() or ev.is_empty():
			_fail("placeholder parts in %s" % c.name)
		elif not (ev[0] as Label).text.begins_with("evening "):
			_fail("evening label: %s" % (ev[0] as Label).text)
	if not _find(page, "Next", []).is_empty():
		_fail("no paging with one spread")

	# twelve moments: two spreads, Next shows the last four
	var big := {"evenings": 1, "leaves": 1}
	var ids := ["aria", "matilda", "wilhelm", "martin", "clem", "delia", "charlotte", "mara"]
	for k in 12:
		big.evenings = k + 1
		AL.add(big, ids[k % 8], "first_date" if k < 8 else "first_night", "")
	if AL.spreads(big) != 2:
		_fail("spreads")
	var p2 := AL.make_page(big)
	get_root().add_child(p2)
	await process_frame
	if _find(p2, "Moment_", []).size() != 8:
		_fail("first spread shows eight")
	var nx := _find(p2, "Next", [])
	if nx.is_empty():
		_fail("next button")
	else:
		(nx[0] as Button).pressed.emit()
		await process_frame
		var shown := _find(p2, "Moment_", []).filter(func(n): return not n.is_queued_for_deletion())
		if shown.size() != 4 or _find(p2, "Prev", []).filter(func(n): return not n.is_queued_for_deletion()).is_empty():
			_fail("second spread: %d cards" % shown.size())
	await process_frame
	print("album_test: ", "PASS" if fails == 0 else "FAIL %d" % fails)
	quit(fails)
