extends SceneTree
## QA: the eight games together, driven through main.gd. timeout 90 godot --headless --path . -s tests/qa/minigames_qa.gd -- --shot
var main
var frames := 0
var fails := 0

func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)

func ok(cond: bool, msg: String) -> void:
	print(("PASS " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _game() -> Control:
	var found: Control = null
	for c in main.root.get_children():
		if c.has_signal("finished") and not c.is_queued_for_deletion():
			found = c
	return found

func _fresh() -> void:
	main.save = {"name": "Tester", "hearts": {}, "step": {}, "ended": {}, "evenings": 0, "dates": 0, "tones": {}, "ending": {}, "found": {}, "mg": {}, "leaves": 1, "unchained": false, "leave_found": [], "seed": 3, "log": []}

func _step_frames(g: Node, secs: float) -> void:
	# advance a game's _process manually
	var dt := 1.0 / 60.0
	var n := int(secs / dt)
	for i in n:
		if not is_instance_valid(g):
			return
		g._process(dt)

func _play(id: String, best: bool) -> int:
	main._minigame(id)
	var g := _game()
	ok(g != null, "%s game node appears" % id)
	if g == null:
		return -1
	var got := [-1]
	g.finished.connect(func(s): got[0] = s)
	match id:
		"aria":
			g._start()
			for i in g.BEATS:
				if best:
					g.t = g._beat_time(i)
					g._tap()
				else:
					g.t = g._beat_time(i) + g.WIN_LATE + 0.01
					g._process(0.0)
			g._show_results()
			g._finish(g._score())
		"matilda":
			g._on_start()
			if best:
				for li in g.LOCKS.size():
					for p in g.LOCKS[li]:
						g._set_pin()
					g._next_lock()
				if g.state != g.S_RESULTS:
					g._show_results()
			else:
				_step_frames(g, 1.0)
				g._on_enough()
			g._on_done()
		"wilhelm":
			g._on_start()
			if best:
				for i in 3:
					g._cup_pts.append(3)
				g._show_results()
			else:
				_step_frames(g, 1.0)
				g._on_enough()
			g._on_done()
		"martin":
			g._start()
			var guard := 0
			while g.phase == "play" and guard < 50:
				guard += 1
				var cur: int = g.deck[g.pos]
				var nxt: int = g.deck[g.pos + 1]
				var hi := nxt >= cur
				g.reduced = true
				g._guess(hi if best else not (nxt == cur) and not hi)
				g._advance()
			if g.phase != "results":
				g._show_results()
			g._done()
		"clem":
			g._start()
			for i in g.orders.size():
				g.level = float(g.orders[i][2]) if best else 0.0
				g._serve()
			g._show_results()
			g._finish(g._score())
		"delia":
			g._start()
			for i in g.folds.size():
				g.beat = float(g.folds[i][1]) if best else 0.0
				g._fold()
			g._show_results()
			g._finish(g._score())
		"charlotte":
			g._start()
			for i in g.wicks.size():
				g.level = float(g.wicks[i][2]) if best else 0.0
				g._light()
			g._show_results()
			g._finish(g._score())
		"mara":
			g._start()
			for i in g.beats.size():
				if String(g.beats[i][0]) == "hit":
					g._strike_at(0.0 if best else 9.0)
				else:
					g._keep_still(0 if best else 3)
			g._show_results()
			g._finish(g._score())
	return got[0]

## "blocked", "open" or "missing": the game-together option on her evening screen. The warm hub draws it as a
## hub option of kind "mini" (scripts/warm/hub.gd); the list view as a Button (main.gd).
func _mini_state(id: String, list_view: bool) -> String:
	main.save["hub_list"] = list_view
	if not (main.save.get("hub_scene") is Dictionary):
		main.save["hub_scene"] = {}
	main.save.hub_scene[id] = "life"   # the game together sits in her life place (WARM-UI.md, three places)
	main._pick_place(id)
	var out := "missing"
	if list_view:
		for b in main.root.find_children("*", "Button", true, false):
			if b.is_queued_for_deletion():
				continue
			if b.disabled and String(b.text).begins_with("Already played"):
				out = "blocked"
			elif not b.disabled and String(b.text).begins_with("Do something together"):
				out = "open"
	elif main.warm.hub_page and is_instance_valid(main.warm.hub_page):
		for o in main.warm.hub_page.options:
			if o.kind == "mini":
				out = "blocked" if o.blocked else "open"
	main.save["hub_list"] = false
	return out


func _process(_d: float) -> bool:
	frames += 1
	if frames != 3:
		return false
	for id in ["aria", "matilda", "wilhelm", "martin", "clem", "delia", "charlotte", "mara"]:
		for best in [true, false]:
			_fresh()
			var pc0: int = main.gacha.balance("postcards")
			var h0: int = main.hearts(id)
			var st0: int = main.step(id)
			var s := _play(id, best)
			var gained: int = main.hearts(id) - h0
			var pc: int = main.gacha.balance("postcards") - pc0
			print("%s %s: score %d, hearts +%d, postcards +%d, evenings %d, step %d->%d, mg %s" % [id, "best" if best else "worst", s, gained, pc, int(main.save.evenings), st0, main.step(id), str(main.save.mg)])
			ok(s >= 0 and s <= 3, "%s score in 0..3" % id)
			ok(gained == clampi(s, 0, 3), "%s hearts = score" % id)
			ok(pc == 2 + gained, "%s postcards = 2 + hearts" % id)
			ok(int(main.save.evenings) == 1, "%s counts as one evening" % id)
			ok(main.step(id) == st0, "%s does not advance route" % id)
			if best:
				ok(s == 3, "%s best play scores 3" % id)
			else:
				ok(s == 0, "%s worst play scores 0" % id)
			# once per route step: her room (the warm hub, what players see) and the list view both block the game together
			ok(_mini_state(id, false) == "blocked", "%s together-button disabled after playing this step" % id)
			ok(_mini_state(id, true) == "blocked", "%s list view: together-button disabled after playing this step" % id)
			# after a date (step+1) it's available again
			main.save.step[id] = st0 + 1
			ok(_mini_state(id, false) == "open", "%s together-button re-enabled after next date" % id)
			ok(_mini_state(id, true) == "open", "%s list view: together-button re-enabled after next date" % id)
			# but nothing stops calling _minigame twice on the same step directly (UI guard only)
	# edge: a game at evening 14 (the last allowed) then the picker should send to the last night
	_fresh()
	main.save.evenings = 29   # leave is 30 evenings since v1.2
	_play("aria", true)
	ok(int(main.save.evenings) == 30, "game on evening 30 counted")
	main._pick_date()
	var over := false
	for l in main.root.find_children("*", "Label", true, false):
		if "One night left" in String(l.text) or "evenings gone" in String(l.text):
			over = true
	ok(over, "after 30 evenings incl. a game, picker shows the last-night screen")
	# edge: a game when the route is finished (friends ended): is the button still offered?
	_fresh()
	main.save.ended["aria"] = "friends"
	main.save.step["aria"] = 9
	main._pick_place("aria")
	var offered := false
	for b in main.root.find_children("*", "Button", true, false):
		if String(b.text).begins_with("Do something together") and not b.disabled:
			offered = true
	print("INFO together offered after the route ended friends: %s" % offered)
	print("minigames_qa: %s (%d fails)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0)
	return true
