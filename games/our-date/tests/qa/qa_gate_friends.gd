extends SceneTree
## QA fork B: 18+ gate on launch, under-18 quits, keys can't skip the gate; injected friendship-only ids never reach dates.
## v1.3: Charlotte (25), Mara (26) and Delia (24) are dateable now (canon ages from Nero, 7 Dec 18:49 UTC); the friendship-only
## crew are the four below (scripts/place/data.gd CREW minus the dates).
## godot --headless --path . -s tests/qa/qa_gate_friends.gd
const D = preload("res://scripts/data.gd")
const LN = preload("res://scripts/last_night.gd")
var main
var step := 0
var out: Array = []
var fails := 0
const FRIENDS_ONLY := ["nero", "laura", "zephir", "lucene"]
const DATES := ["aria", "matilda", "wilhelm", "martin", "clem", "delia", "charlotte", "mara"]

func _ok(c: bool, s: String) -> void:
	out.append(("PASS " if c else "FAIL ") + s)
	if not c: fails += 1

func _texts(n: Node, acc: Array) -> Array:
	if n is Label or n is Button or n is RichTextLabel:
		acc.append(n.text)
	for c in n.get_children(): _texts(c, acc)
	return acc

func _initialize() -> void:
	# injected save: the friendship-only crew with hearts/steps/stays
	var sv := {"name": "Robin", "evenings": 3, "hearts": {}, "step": {}, "ended": {}, "ending": {}, "found": {}, "tones": {}}
	for id in FRIENDS_ONLY:
		sv.hearts[id] = 99; sv.step[id] = 5; sv.ended[id] = "stay"; sv.ending[id] = "stay_tender"; sv.found[id] = ["stay_tender"]
	var f := FileAccess.open("user://our_date.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(sv)); f.close()
	main = load("res://main.tscn").instantiate()
	root.add_child(main)

func _key(k: Key) -> void:
	var e := InputEventKey.new(); e.keycode = k; e.pressed = true
	Input.parse_input_event(e)

func _process(_d: float) -> bool:
	step += 1
	match step:
		3:
			var t := " | ".join(_texts(main.root, []))
			_ok(t.contains("FOR ADULTS ONLY"), "gate shows first on launch")
			_ok(not t.contains("Evenings with the crew"), "friends mode not reachable before the gate (sits behind it)")
			for k in [KEY_ESCAPE, KEY_ENTER, KEY_SPACE, KEY_1, KEY_E]: _key(k)
		6:
			var t := " | ".join(_texts(main.root, []))
			_ok(t.contains("FOR ADULTS ONLY") and not t.contains("Dates (18+"), "Esc/Enter/Space/1/E don't pass the gate")
			main._title()
		8:
			var t := " | ".join(_texts(main.root, []))
			_ok(t.contains("Evenings with the crew"), "title after 'I'm 18' shows Evenings mode")
			main._pick_date()
		10:
			var t := " | ".join(_texts(main.root, []))
			var bad := []
			for id in FRIENDS_ONLY:
				if t.to_lower().contains(id): bad.append(id)
			_ok(bad.is_empty(), "date picker with injected save shows none of the friendship-only crew (found: %s)" % [bad])
			_ok(D.ORDER == DATES, "D.ORDER is exactly the 8 verified adults")
			for id in D.ORDER: _ok(not D.CAST[id].has("age") or int(D.CAST[id].age) >= 18, "%s is an adult on their card" % id)
			for id in ["delia", "charlotte", "mara"]: _ok(int(D.CAST[id].get("age", 0)) >= 18, "%s shows a canon adult age" % id)
			var PD = load("res://scripts/place/data.gd")
			for id in PD.CREW_ORDER: _ok(id in DATES or id in FRIENDS_ONLY, "crew member %s is either a date or friendship-only" % id)
			for id in FRIENDS_ONLY: _ok(not D.CAST.has(id), "D.CAST has no %s" % id)
			var pk = LN.pick(main.save.ended, main.save.hearts, D.ORDER)
			_ok(pk[1] in D.ORDER and pk[0] == "pigeon", "last night with injected friendship-only stays: %s" % [pk])
			main._shelf()
		12:
			var t := " | ".join(_texts(main.root, []))
			var bad := []
			for id in FRIENDS_ONLY:
				if t.to_lower().contains(id): bad.append(id)
			_ok(bad.is_empty(), "shelf/endings list with injected save shows none of the friendship-only crew (found: %s)" % [bad])
			main._last_night()
		14:
			_ok(main._date_id in D.ORDER, "last night picks a dateable (%s)" % main._date_id)
			main._age_gate()
		16:
			# press under-18 button
			var btn: Button = null
			for b in main.root.find_children("*", "Button", true, false):
				if b.text.begins_with("I'm under 18"): btn = b
			_ok(btn != null, "under-18 button exists")
			print("\n".join(out))
			print("QA_GATE %s (%d fails) — now pressing under-18; quit expected" % ["PASS" if fails == 0 else "FAIL", fails])
			btn.pressed.emit()
		40:
			print("FAIL under-18 did not quit")
			quit(2)
	return false

func _finalize() -> void:
	print("tree finalized at step %d (quit happened)" % step)
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://our_date.json"))
