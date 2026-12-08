extends SceneTree
## The first prototype of "the screen is the place" (Nero OK'd Claude's picks, 7 Dec 23:02 UTC): things near them that
## open a memory, the diary (writing at the end of the day and after a night, sneaking, being seen, the handover),
## their seaside spot and hot spring, and choosing where the night happens.
## Run: godot --headless --path . -s tests/warm_prototype_test.gd
## Pictures: xvfb-run godot --path . -s tests/warm_prototype_test.gd -- --shot   (/tmp/proto_*.png)

const Keep := preload("res://scripts/warm/keepsakes.gd")
const Diary := preload("res://scripts/warm/diary.gd")
const DT := preload("res://scripts/warm/diary_text.gd")
const Shore := preload("res://scripts/warm/shore.gd")
const Talk := preload("res://scripts/warm/talk_card.gd")

var main
var f := 0
var fails := 0
var stage := 0
var wait_until := 0
var shots := false
var called := [0]


func _initialize() -> void:
	shots = "--shot" in OS.get_cmdline_user_args()
	main = load("res://main.tscn").instantiate()
	root.add_child(main)


func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", what)


func _page() -> Control:
	var h = main.warm.hub_page
	return h if h != null and is_instance_valid(h) and not h.is_queued_for_deletion() and h.is_inside_tree() else null


func _opt(hub: Control, kind: String, key := "") -> Control:
	for o in hub.options:
		if o.kind == kind and (key == "" or o.key == key):
			return o
	return null


func _child(of: Node, script: Script) -> Node:
	for c in of.get_children():
		if c.get_script() == script and not c.is_queued_for_deletion():
			return c
	return null


func _shot(name: String) -> void:
	if shots:
		root.get_viewport().get_texture().get_image().save_png("/tmp/proto_%s.png" % name)


func _fresh(id: String, open: bool, scene := "together") -> void:
	main.settings.values["text_scale"] = 1.0
	main.save["hub_scene"] = {id: scene}
	main.save.name = "Robin"
	main.save.hearts = {id: 9 if open else 3}
	main.save.needs = {}
	main.save["nights"] = {}
	main.save["opps"] = {id: 1 if open else 0}
	main.save["diary"] = {}
	main.save["keepsakes_seen"] = {}
	main.save["overflow"] = {}
	main.save["fray"] = {}
	main.save.mg = {}
	main.save.evenings = 4
	main.save.erase("hub_list")
	var nd: Dictionary = main.N.get_needs(main.save, id)
	for k in nd:
		nd[k] = 70 if open else 50


func _data_checks() -> void:
	for id in Keep.ITEMS:
		check(main.D.CAST.has(id), "%s: a real date" % id)
		for sc in ["life", "together", "rest"]:
			var it: Dictionary = Keep.item(id, sc)
			check(not it.is_empty() and String(it.name) != "", "%s/%s: a thing to ask about" % [id, sc])
			check((it.steps as Array).size() >= 4, "%s/%s: a real talk" % [id, sc])
			var theirs := 0
			for st in it.steps:
				check(String(st[0]) in ["n", "s", "y"] and (st.size() == 3 if st[0] == "s" else st.size() == 2), "%s/%s: step shape %s" % [id, sc, st])
				if st[0] == "s":
					theirs += 1
			check(theirs >= 2, "%s/%s: they do the talking" % [id, sc])
	for id in DT.DIARY:
		var d: Dictionary = DT.of(id)
		for k in ["help", "rest", "date", "game", "fray", "overflow", "coping"] + ([] if id in Shore.NOT_FOR else ["night"]):
			check(String(d.entries.get(k, "")) != "", "%s: a diary entry for %s" % [id, k])
		check((d.handover as Array).size() >= 2 and (d.caught as Array).size() >= 2, "%s: handover and caught talks" % id)
		check((DT.DISTRACT.get(id, []) as Array).size() == 3, "%s: three distractions" % id)
	for id in main.D.ORDER:
		for sid in Shore.IDS:
			var p: Dictionary = Shore.place(id, sid)
			if id in Shore.NOT_FOR:
				check(p.is_empty(), "%s/%s: no beach or hot spring scenes for her (Starchasers brief)" % [id, sid])
				continue
			check(not p.is_empty() and ResourceLoader.exists(String(p.bg)), "%s/%s: a place with a picture" % [id, sid])
			check(String(main.warm.place_line(id, sid)) != "", "%s/%s: their first line there" % [id, sid])
		check(main.warm.place(id, "galley").name == main.D.PLACES.galley.name, "%s: the game's own places are unchanged" % id)


func _diary_rules() -> void:
	_fresh("mara", false)
	check(Diary.mode_of(main.save, "mara") == "empty", "diary: nothing to read before she has written")
	check(Diary.mode_of(main.save, "wilhelm") == "none", "diary: the men's diaries come later")
	var es: Array = Diary.write(main.save, "mara", "help")
	check(es.size() == 1 and String(es[0].k) == "help", "diary: a help evening writes a help entry")
	es = Diary.write(main.save, "mara", "night")
	check(es.size() == 2 and String(es[1].k) == "night", "diary: after a night, the day and the night are both written")
	check(Diary.mode_of(main.save, "mara") == "sneak", "diary: then it can be sneaked")
	var nd: Dictionary = main.N.get_needs(main.save, "mara")
	nd.rest = 10
	check(String(Diary.write(main.save, "mara", "date")[0].k) == "fray", "diary: a frayed need sounds worried")
	main.save.fray = {"mara": {"rest": 3}}
	check(String(Diary.write(main.save, "mara", "date")[0].k) == "coping", "diary: after three evenings she copes her own way")
	main.save.fray = {}
	nd.rest = 60
	nd.closeness = 95
	check(String(Diary.write(main.save, "mara", "date")[0].k) == "overflow", "diary: a need running over is a happy entry")
	check(String(Diary.write(main.save, "mara", "date")[0].k) == "date", "diary: ...once per need")
	nd.closeness = 85
	main.save.hearts.mara = 9
	check(Diary.mode_of(main.save, "mara") == "handover", "diary: close enough, she hands it over")


func _process(_d: float) -> bool:
	f += 1
	if f < wait_until or f < 3:
		return false
	match stage:
		0:
			_data_checks()
			_diary_rules()
			_fresh("mara", false, "life")
			main._pick_place("mara")
			stage = 1
			wait_until = f + 2
		1:
			# a thing near her opens a talk; it is remembered as heard
			var hub := _page()
			check(hub != null, "mara: page shown")
			if hub == null:
				return _done()
			var it := _opt(hub, "item")
			check(it != null and it.title == Keep.item("mara", "life").name, "mara: the letters are there to ask about")
			it.choose()
			var tc: Node = _child(hub, Talk)
			check(tc != null, "mara: the talk opens")
			stage = 2
			wait_until = f + 3
		2:
			_shot("talk")
			var hub := _page()
			var tc: Node = _child(hub, Talk) if hub != null else null
			if tc != null:
				for i in 12:
					if is_instance_valid(tc) and not tc.is_queued_for_deletion():
						tc.next()
			check(((main.save.keepsakes_seen as Dictionary).get("mara", []) as Array).has("life"), "mara: the talk is remembered as heard")
			# the diary: her rest place, empty at first
			hub.go_to("rest")
			var di := _opt(hub, "diary")
			check(di != null and di.blocked, "mara: the diary is closed before she has written in it")
			# the end of the day: she writes
			called[0] = 0
			check(main.warm.diary_beat("mara", "help", func(): called[0] += 1), "mara: the day ends with her diary")
			stage = 3
			wait_until = f + 40
		3:
			_shot("beat")
			var d: Node = _child(main.root, Diary)
			check(d != null and d.mode == "beat", "mara: the writing beat is shown")
			if d != null:
				d._t = 1.0
				d._beat_next()
			check(called[0] == 1, "mara: then the evening goes on")
			# sneaking a read, and being seen
			main._pick_place("mara")
			stage = 4
			wait_until = f + 2
		4:
			var hub := _page()
			var di := _opt(hub, "diary")
			check(di != null and not di.blocked, "mara: now it can be read")
			di.choose()
			stage = 5
			wait_until = f + 20
		5:
			var d: Node = _child(main.root, Diary)
			check(d != null and d.mode == "read", "mara: a sneaked read")
			if d == null:
				return _done()
			_shot("sneak")
			var g0: float = d._gauge
			check(g0 > 0.0, "mara: her footsteps are already coming")
			d._distract(0)
			check(d._gauge < g0 or d._gauge == 0.0, "mara: a distraction buys time")
			var before := int(main.N.get_needs(main.save, "mara").closeness)
			d._gauge = 0.999
			d._process(0.1)
			check(int(main.N.get_needs(main.save, "mara").closeness) == before - DT.CAUGHT_CLOSENESS, "mara: seen, closeness drops by 10")
			check(Diary.mode_of(main.save, "mara") == "locked", "mara: and the diary is locked for a while")
			stage = 6
			wait_until = f + 3
		6:
			_shot("caught")
			var d: Node = _child(main.root, Diary)
			var tc: Node = _child(d, Talk) if d != null else null
			check(tc != null, "mara: a short honest talk")
			if tc != null:
				for i in 6:
					if is_instance_valid(tc) and not tc.is_queued_for_deletion():
						tc.next()
			main.save.evenings = int(main.save.evenings) + DT.LOCK_EVENINGS
			check(Diary.mode_of(main.save, "mara") == "sneak", "mara: the lock lifts after three evenings")
			# their seaside spot: a date there, with its own picture and lines
			_fresh("mara", false)
			main._pick_place("mara")
			stage = 7
			wait_until = f + 2
		7:
			var hub := _page()
			var sea := _opt(hub, "go", "seaside")
			check(sea != null and _opt(hub, "go", "springs") != null, "mara: her seaside spot and hot spring are on the board")
			if sea != null:
				sea.choose()
			stage = 8
			wait_until = f + 3
		8:
			check(main._place == "seaside", "mara: a date at her seaside spot (%s)" % main._place)
			_shot("seaside")
			# an open night: choose where it happens
			_fresh("mara", true)
			main._pick_place("mara")
			stage = 9
			wait_until = f + 2
		9:
			var hub := _page()
			var here := _opt(hub, "night", "together")
			var spring := _opt(hub, "night", "springs")
			check(here != null and spring != null and _opt(hub, "night", "seaside") != null, "mara: the night can be here, by the sea or at the springs")
			_shot("night_choice")
			if spring != null:
				spring.choose()
			check(String((main.save.get("night_place", {}) as Dictionary).get("mara", "")) == "springs", "mara: the place is kept for the night")
			check(main._kind == "night", "mara: and the night starts")
			hub = null
			_fresh("aria", false, "rest")
			main._pick_place("aria")
			stage = 10
			wait_until = f + 2
		10:
			_shot("aria_rest")
			return _done()
	return false


func _done() -> bool:
	print("warm_prototype_test: ", "PASS" if fails == 0 else "FAIL %d" % fails)
	quit(fails)
	return true
