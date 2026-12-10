extends SceneTree
## Gifts with tastes you discover: table, finding, giving, picker, page, and the gift hook lines in main.gd
## (compiled fresh) and played through a real date. Run:
##   godot --headless --path . -s tests/gifts_test.gd -- --shot
const Gifts := preload("res://scripts/features/gifts.gd")
const GD := preload("res://scripts/features/gifts_data.gd")
const D := preload("res://scripts/data.gd")
const N := preload("res://scripts/needs.gd")

var fails := 0
var frames := 0
var main
var picked_log: Array = []
var page_closed := false


func ok(cond: bool, what: String) -> void:
	if not cond:
		fails += 1
		print("FAIL ", what)


func _initialize() -> void:
	preload("res://scripts/data.gd").ORDER = preload("res://scripts/data.gd").ORDER_ALL.duplicate()   # content checks cover every route, the hidden ones too
	test_table()
	test_lines()
	test_find()
	test_give()
	test_json()
	test_hook_text()


func _process(_d: float) -> bool:
	frames += 1
	if frames == 2:
		test_controls()
	elif frames == 4:
		test_controls_after()
	elif frames == 5:
		test_main_hooks()
	elif frames == 8:
		test_main_after()
		print("gifts_test: ", "PASS" if fails == 0 else "FAIL %d" % fails)
		quit(fails)
		return true
	return false


# --- The table --------------------------------------------------------------

func test_table() -> void:
	ok(GD.ORDER.size() == 24 and GD.ITEMS.size() == 24, "24 items")
	ok(D.ORDER.size() == 8, "8 dates")
	var loved := {}
	for id in D.ORDER:
		ok(GD.TASTES.has(id), "tastes for " + id)
		var t: Dictionary = GD.TASTES[id]
		ok((t.love as Array).size() == 4, id + " has 4 loves")
		ok((t.like as Array).size() == 8, id + " has 8 likes")
		var counts := {"love": 0, "like": 0, "shrug": 0}
		for it in GD.ORDER:
			var tr := Gifts.tier(id, it)
			ok(tr in ["love", "like", "shrug"], "cell %s/%s" % [id, it])
			counts[tr] += 1
			if tr == "love":
				loved[it] = true
		ok(counts.love == 4 and counts.like == 8 and counts.shrug == 12, id + " 4/8/12 across the 24")
		for it in (t.love as Array) + (t.like as Array):
			ok(GD.ITEMS.has(it), "%s names a real item %s" % [id, it])
		for it in t.love:
			ok(not (t.like as Array).has(it), "%s: %s not both love and like" % [id, it])
			ok(GD.LOVE_LINES[id].has(it), "love line %s/%s" % [id, it])
		ok(GD.LOVE_AGAIN.has(id) and (GD.LIKE_LINES[id] as Array).size() >= 3 and (GD.SHRUG_LINES[id] as Array).size() >= 3, "like/shrug lines for " + id)
	for it in GD.ORDER:
		ok(loved.has(it), "someone loves " + it)
		var I: Dictionary = GD.ITEMS[it]
		for k in ["short", "name", "the", "find", "give", "shape", "col", "where"]:
			ok(I.has(k), "%s has %s" % [it, k])


# --- The words --------------------------------------------------------------

func all_lines() -> Array:
	var out: Array = []
	for id in D.ORDER:
		for it in GD.LOVE_LINES[id]:
			out.append(GD.LOVE_LINES[id][it])
		out.append(GD.LOVE_AGAIN[id])
		out.append_array(GD.LIKE_LINES[id])
		out.append_array(GD.SHRUG_LINES[id])
	return out


func test_lines() -> void:
	var bad := RegEx.create_from_string("(?i)\\bone [a-z]+ at a time\\b|\\b(buy|bought|coins?|price|gamble|lottery|nude|naked)\\b")
	for l in all_lines():
		ok(String(l[0]) in ["neutral", "bright", "dozing", "flustered"], "mood " + String(l[0]))
		var s := String(l[1])
		ok(not s.contains("[") and not s.contains("]"), "no bbcode brackets: " + s.left(40))
		ok(bad.search(s) == null, "content rule: " + s.left(60))
		ok(s.replace("{name}", "").find("{") < 0, "only {name} placeholders: " + s.left(40))
	for it in GD.ORDER:
		for k in ["find", "give"]:
			var s := String(GD.ITEMS[it][k])
			ok(bad.search(s) == null and not s.contains("["), "item words %s.%s" % [it, k])


# --- Finding ----------------------------------------------------------------

func test_find() -> void:
	var save := {"seed": 7}
	ok(Gifts.find_after(save, "game") == "", "games find nothing")
	ok(Gifts.find_after(save, "night") == "", "nights find nothing")
	ok(Gifts.find_after(save, "declined") == "", "declined finds nothing")
	for i in 6:
		ok(Gifts.find_after(save, "date") != "", "a date always finds something")
	var care: Array = []
	for i in 6:
		care.append(Gifts.find_after(save, ["help", "rest"][i % 2]))
	ok(care[0] != "" and care[1] == "" and care[2] != "" and care[3] == "", "care finds every other evening")
	ok(Gifts.find_after(save, "walk") != "", "a walk finds something")
	# all 24 turn up; a fresh save with the same seed finds the same things (no real clock, no chance on money)
	var a := {"seed": 11}
	var b := {"seed": 11}
	var seq_a: Array = []
	var seq_b: Array = []
	for i in 60:
		var act: String = ["date", "help", "rest", "walk"][i % 4]
		seq_a.append(Gifts.find_after(a, act))
		seq_b.append(Gifts.find_after(b, act))
	ok(seq_a == seq_b, "finds are repeatable from the save")
	ok((a.gift_seen as Dictionary).size() == 24, "all 24 found within 60 evenings (%d)" % (a.gift_seen as Dictionary).size())
	ok(Gifts.found_text("sea_glass").contains("sea glass"), "found text")


# --- Giving -----------------------------------------------------------------

func fresh(id: String) -> Dictionary:
	var s := {"seed": 3, "hearts": {id: 5}, "evenings": 4, "leaves": 1}
	N.get_needs(s, id)
	return s


func test_give() -> void:
	for id in D.ORDER:
		var love: String = GD.TASTES[id].love[0]
		var like: String = GD.TASTES[id].like[0]
		var shrug := ""
		for it in GD.ORDER:
			if Gifts.tier(id, it) == "shrug":
				shrug = it
				break
		var s := fresh(id)
		ok(not Gifts.can_give(s, id), id + ": empty pocket, nothing to give")
		Gifts.add(s, love, 2)
		Gifts.add(s, like)
		Gifts.add(s, shrug)
		ok(Gifts.known(s, id, love) == "", id + ": tastes start unknown")
		var c0 := int(N.get_needs(s, id).closeness)
		var r := Gifts.give(s, id, love)
		ok(r.ok and r.tier == "love" and r.first and r.hearts == 1 and r.closeness == 8, id + ": love result")
		ok(int(s.hearts[id]) == 6, id + ": love +1 heart")
		ok(int(N.get_needs(s, id).closeness) == c0 + 8, id + ": love closeness +8")
		ok((r.steps as Array).size() == 3 and r.steps[1][0] == "s" and String(r.steps[2][1]).contains("loves"), id + ": love steps with log line")
		ok(String(r.steps[1][2]) == GD.LOVE_LINES[id][love][1], id + ": love uses its own line")
		ok(Gifts.known(s, id, love) == "love" and Gifts.favourites(s, id) == [love], id + ": love learned, favourite")
		ok(int(Gifts.pocket(s)[love]) == 1, id + ": pocket down by one")
		# one per evening per person
		var again := Gifts.give(s, id, like)
		ok(not again.ok, id + ": one gift per evening")
		ok(not Gifts.should_offer(s, id, "route"), id + ": no second offer tonight")
		ok(Gifts.can_give(s, D.ORDER[(D.ORDER.find(id) + 1) % 8]), id + ": someone else can still get one tonight")
		s.evenings = 5
		ok(Gifts.should_offer(s, id, "route") and Gifts.should_offer(s, id, "help"), id + ": next evening offers again")
		ok(not Gifts.should_offer(s, id, "night") and not Gifts.should_offer(s, id, "declined"), id + ": not after a night")
		var c1 := int(N.get_needs(s, id).closeness)
		r = Gifts.give(s, id, like)
		ok(r.ok and r.tier == "like" and r.hearts == 0 and r.closeness == 4 and int(s.hearts[id]) == 6, id + ": like")
		ok(int(N.get_needs(s, id).closeness) == c1 + 4, id + ": like closeness +4")
		ok(not String(r.steps[1][2]).contains("%s"), id + ": like line filled")
		s.evenings = 6
		var c2 := int(N.get_needs(s, id).closeness)
		r = Gifts.give(s, id, shrug, false)
		ok(r.ok and r.tier == "shrug" and r.hearts == 0 and r.closeness == 0, id + ": shrug")
		ok(int(N.get_needs(s, id).closeness) == c2 and int(s.hearts[id]) == 6, id + ": shrug takes nothing away")
		ok(String(r.steps[1][2]).length() > 20 and String(r.steps[2][1]).contains("fond of you"), id + ": shrug is still kind")
		# a second of a love: the "again" line, no new reveal, still +1 heart (here left to main)
		s.evenings = 7
		r = Gifts.give(s, id, love, false)
		ok(r.ok and not r.first and (r.steps as Array).size() == 2 and r.hearts == 1 and int(s.hearts[id]) == 6, id + ": love again")
		ok(Gifts.favourites(s, id) == [love] and Gifts.given(s, id).size() == 4, id + ": favourites keep order, given keeps all")
		ok(Gifts.known_count(s, id) == 3, id + ": three tastes learned")
		# keep it
		Gifts.add(s, love)
		s.evenings = 8
		Gifts.pass_tonight(s, id)
		ok(not Gifts.can_give(s, id), id + ": kept in pocket, no more asking tonight")
		# a new shore leave resets evenings to 0; leave number keeps tonight distinct
		s.leaves = 2
		s.evenings = 8
		ok(Gifts.can_give(s, id), id + ": new leave, new evenings")
	ok(not Gifts.give(fresh("aria"), "aria", "sea_glass").ok, "cannot give what you don't have")


func test_json() -> void:
	var s := fresh("clem")
	Gifts.add(s, "postcard", 2)
	Gifts.give(s, "clem", "postcard")
	var back = JSON.parse_string(JSON.stringify(s))
	ok(back is Dictionary, "json round trip")
	ok(Gifts.pocket(back) == {"postcard": 1}, "pocket counts survive JSON as ints")
	ok(Gifts.known(back, "clem", "postcard") == "love" and Gifts.favourites(back, "clem") == ["postcard"], "tastes survive JSON")
	ok(not Gifts.can_give(back, "clem"), "tonight survives JSON")
	back.evenings = 5
	ok(Gifts.can_give(back, "clem"), "next evening after JSON")
	for k in back:
		ok(not String(k).begins_with("gift") or String(k).begins_with("gift_"), "save keys prefixed gift_: " + String(k))


# --- Controls ---------------------------------------------------------------

var picker
var page
var csave := {}


func test_controls() -> void:
	csave = fresh("mara")
	for it in ["postcard", "sea_glass", "warm_stone", "heart_pebble"]:
		Gifts.add(csave, it)
	Gifts.add(csave, "postcard")
	csave.gift_known = {"mara": {"postcard": "love"}}
	csave.gift_favs = {"mara": ["postcard"]}
	picker = Gifts.make_picker(csave, "mara", 1.5)
	root.add_child(picker)
	picker.picked.connect(func(it): picked_log.append(it))
	ok(picker.buttons.size() == 4, "picker shows the 4 kinds in the pocket")
	ok(String(picker.buttons[1].text).contains("x2") and String(picker.buttons[1].text).contains("loves"), "picker shows count and known taste")
	page = Gifts.make_page(csave, 1.25)
	root.add_child(page)
	page.closed.connect(func(): page_closed = true)


func test_controls_after() -> void:
	picker.buttons[0].emit_signal("pressed")
	picker.keep.emit_signal("pressed")
	ok(picked_log == ["sea_glass"], "picker emits picked(item) once")
	var p2 = Gifts.make_picker(csave, "mara")
	root.add_child(p2)
	var got: Array = []
	p2.picked.connect(func(it): got.append(it))
	p2.keep.emit_signal("pressed")
	ok(got == [""], "keep emits picked(\"\")")
	p2.queue_free()
	for id in D.ORDER:
		page.select(id)
		ok(page.who_lbl.text == D.CAST[id].name, "page selects " + id)
	page.select("mara")
	ok(page.sum_lbl.text.contains("postcard"), "page lists a known love")
	ok(page.board.cell_at(Vector2(5, 5)) == "sea_glass" and page.board.cell_at(Vector2(86 * 5 + 5, 104 * 3 + 5)) == "star_sand", "board cells")
	page._hover("warm_stone")
	ok(page.hint_lbl.text.contains("Warm stone"), "hover describes a found thing")
	page._hover("yuzu")
	ok(page.hint_lbl.text.contains("haven't found"), "hover keeps unfound things a mystery")
	page.back.emit_signal("pressed")
	ok(page_closed, "page closes")
	# draw every item once on a canvas (headless still runs _draw)
	var ic = Gifts.ItemIcon.new()
	root.add_child(ic)
	for it in GD.ORDER:
		ic.it = it
		ic.queue_redraw()
	picker.queue_free()
	page.queue_free()


# --- main.gd with the gift hook lines (v1.4: now in main.gd itself) ----------

const HOOK_LINES := [
	"const Gifts := preload(\"res://scripts/features/gifts.gd\")",
	"var _gift_found := \"\"",
	"\tif _gift_offer(): return",
	"\t_gift_found = Gifts.find_after(save, act)",
	"rp.add_child(_ink(Gifts.found_text(_gift_found), 17, f_hand, C_PLUM))",
	"_button(\"What they like\", _gift_page",
	"func _gift_offer() -> bool:",
	"func _gift_page() -> void:",
]


func patched_main() -> String:
	return FileAccess.get_file_as_string("res://scripts/main.gd")


func test_hook_text() -> void:
	var src := patched_main()
	for l in HOOK_LINES:
		ok(src.contains(l), "main.gd has the gift hook: " + l)


func test_main_hooks() -> void:
	var gs := GDScript.new()
	gs.source_code = patched_main()
	var err := gs.reload()
	ok(err == OK, "main.gd with the hook lines compiles")
	if err != OK:
		return
	main = load("res://main.tscn").instantiate()
	main.set_script(gs)
	root.add_child(main)


func live_picker():
	for c in main.root.get_children():
		if c is Gifts.Picker and not c.is_queued_for_deletion():
			return c
	return null


func play_until_picker_or_end(limit := 300) -> String:
	var guard := 0
	while guard < limit:
		guard += 1
		if live_picker() != null:
			return "picker"
		if main._waiting_choice:
			var bs = main._choices.get_children().filter(func(x): return not x.is_queued_for_deletion())
			if bs.is_empty():
				return "stuck"
			bs[0].emit_signal("pressed")
			continue
		if main._box == null:
			return "end"
		main._advance()
	return "limit"


func test_main_after() -> void:
	if main == null:
		return
	var id := "aria"
	main.save = {"name": "Tester", "hearts": {}, "step": {}, "ended": {}, "evenings": 0, "dates": 0, "tones": {}, "ending": {}, "found": {}, "mg": {}, "seed": 5, "leaves": 1}
	# evening 1: empty pocket, no picker; the date finds something
	main._start_date(id, "galley")
	ok(play_until_picker_or_end() == "end", "no picker with an empty pocket")
	var pl: Array = Gifts.pocket_list(main.save)
	ok(pl.size() == 1, "a date put something in the pocket")
	close_diary()   # warm UI: their diary page comes before the result card
	var found_shown := false
	for c in main.root.find_children("*", "Label", true, false):
		if String(c.text).begins_with("Found on the way back"):
			found_shown = true
	ok(found_shown, "result card says what you found")
	# evening 2: give her something she loves
	Gifts.add(main.save, "towel_swan")
	var h0: int = main.hearts(id)
	main._start_date(id, "galley")
	ok(play_until_picker_or_end() == "picker", "the pocket opens at the end of the evening")
	var pk = live_picker()
	var idx: int = Gifts.pocket_list(main.save).find("towel_swan")
	var hearts_before_gift: int = main.hearts(id)
	pk.buttons[idx].emit_signal("pressed")
	ok(main.hearts(id) == hearts_before_gift + 1, "love gives +1 heart through _add_hearts")
	ok(main._text_lbl.text.contains("You give Aria"), "the gift plays on the date screen")
	ok(play_until_picker_or_end() == "end", "after the reaction the evening ends normally")
	ok(Gifts.known(main.save, id, "towel_swan") == "love", "taste learned through the real game")
	ok(int(main.save.evenings) == 2 and main.hearts(id) > h0, "evening counted")
	# evening 3: keep it in your pocket
	var before: Dictionary = Gifts.pocket(main.save).duplicate()
	main._start_care(id, "rest")
	var how := play_until_picker_or_end()
	ok(how == "picker", "the pocket opens after a care evening (%s, pocket %s, last %s, tonight %s)" % [how, Gifts.pocket(main.save), main.save.get("gift_last"), Gifts.tonight(main.save)])
	live_picker().keep.emit_signal("pressed")
	ok(int(main.save.evenings) == 3, "keeping it ends the evening")
	for it in before:
		ok(int(Gifts.pocket(main.save).get(it, 0)) >= int(before[it]), "keeping it costs nothing")
	# the shelf has the page
	main._shelf()
	var gb = null
	for c in main.root.find_children("*", "Button", true, false):
		if c.text == "What they like":
			gb = c
	ok(gb != null, "shelf has What they like")
	if gb:
		gb.emit_signal("pressed")
		var pg = main.root.get_node_or_null("GiftPage")
		ok(pg != null, "page opens from the shelf")


## The warm diary beat (scripts/warm/diary.gd) that plays before the result card: finish it so the card shows.
func close_diary() -> void:
	for c in main.root.get_children():
		if c.get_script() == preload("res://scripts/warm/diary.gd") and not c.is_queued_for_deletion():
			c.queue_free()
			c.finished.emit()
