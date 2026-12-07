extends SceneTree
## QA fork A: drives every route ending through the real date screens.
var main
var f := 0
var fails := 0
var log_lines := []
var E_SKIP := false

func ok(c: bool, m: String) -> void:
	if not c:
		fails += 1
		print("FAIL ", m)

func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)

func fresh() -> void:
	main.save = {"name": "Tester", "hearts": {}, "step": {}, "ended": {}, "evenings": 0, "dates": 0, "tones": {}, "ending": {}, "found": {}, "mg": {}, "leaves": 1, "unchained": false, "leave_found": [], "seed": 3, "log": [], "notes_read": []}

func find_opt(steps: Array, label: String) -> Variant:
	for st in steps:
		if st[0] == "c":
			for o in st[1]:
				if main._txt(o[0]) == label:
					return o
				var r: Variant = find_opt(o[2], label)
				if r != null:
					return r
	return null

func stay_step(steps: Array) -> Variant:
	for st in steps:
		if st[0] == "stay":
			return st
	return null

## policy: {"want": "max"|"min", "tone": "", "finale": "stay"|"door"}
func play_evening(id: String, place: String, pol: Dictionary) -> void:
	main._start_date(id, place)
	var guard := 0
	while guard < 600:
		guard += 1
		if main._box == null:
			var found := false
			for c in main.root.get_children():
				if c.has_method("_finish") and not c._done:
					c._finish()
					found = true
			if found:
				continue
			# result card reached (or nothing)
			break
		if main._waiting_choice:
			var bs = main._choices.get_children().filter(func(b): return not b.is_queued_for_deletion())
			var ss: Variant = stay_step(main._scene.get("steps", []))
			if ss != null and bs.size() == 2 and bs[0].text == ss[1] and bs[1].text == ss[2]:
				bs[0 if pol.finale == "stay" else 1].emit_signal("pressed")
				continue
			var best: Variant = null
			var bscore := -999
			for b in bs:
				var o: Variant = find_opt(main._scene.get("steps", []), b.text)
				if o == null:
					print("WARN no option data for ", b.text)
					continue
				var h := int(o[1])
				var sc := h if pol.want == "max" else -h
				var tn: String = main.D.EXTRA[id].TONES.get(o[0], "")
				if pol.tone != "" and h > 0 and tn == pol.tone:
					sc += 10
				elif pol.get("strict", false) and h > 0 and tn != "" and tn != pol.tone:
					sc -= 3
				if sc > bscore:
					bscore = sc
					best = b
			if best == null:
				best = bs[0]
			best.emit_signal("pressed")
			continue
		main._advance()
	ok(guard < 600, "%s evening did not finish" % id)

func run_route(id: String, pol: Dictionary) -> String:
	fresh()
	var D = main.D
	var r: Array = D.route(id)
	var fav: String = D.CAST[id].fav
	var other := ""
	for p in D.PLACE_ORDER:
		if p != fav:
			other = p
			break
	var place: String = fav if pol.want == "max" else other
	var n := 0
	while main.step(id) < r.size() and n < 20:
		n += 1
		var st: int = main.step(id)
		if pol.get("games", false) and r[st].get("finale", false) == false and int(main.save.mg.get(id, -1)) != st:
			main._mini_done(id, 3)
		play_evening(id, place, pol)
	return "%s want=%s tone=%s finale=%s -> ended=%s ending=%s (%s) hearts=%d evenings=%d tone()=%s tones=%s" % [id, pol.want, pol.tone, pol.finale, main.save.ended.get(id, "-"), main.save.ending.get(id, "-"), main.ending_name(id, main.save.ending.get(id, "")), main.hearts(id), int(main.save.evenings), main.tone(id), str(main.save.tones.get(id, {}))]

func _process(_d: float) -> bool:
	if main == null or E_SKIP: return false
	f += 1
	if f != 3:
		return false
	var allfound := {}
	for id in ["aria", "matilda", "wilhelm", "martin", "clem", "delia", "charlotte", "mara"]:
		var got := []
		var pols := [
			{"want": "min", "tone": "", "finale": "stay"},
			{"want": "max", "tone": "", "finale": "door"},
			{"want": "max", "tone": "tender", "finale": "stay", "games": true},
			{"want": "max", "tone": "playful", "finale": "stay", "games": true},
			{"want": "max", "tone": "bold", "finale": "stay", "games": true},
			{"want": "max", "tone": "bold", "finale": "stay", "games": true, "strict": true},
		]
		for pol in pols:
			var line := run_route(id, pol)
			print(line)
			got.append(main.save.ending.get(id, "-"))
		allfound[id] = got
		for k in ["friends", "door", "stay_tender", "stay_playful", "stay_bold"]:
			ok(got.has(k), "%s ending %s reached by a natural policy" % [id, k])
	print("ENDINGS ", allfound)
	print("a_endings: %s" % ("PASS" if fails == 0 else "%d FAIL" % fails))
	return true
