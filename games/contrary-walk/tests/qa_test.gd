extends SceneTree
## QA pass: godot --headless --path . -s tests/qa_test.gd
## Three endings, every truth and reaction, hints, diary page, save and load, keys.

const S := preload("res://scripts/story.gd")
const WS := preload("res://scripts/walk_state.gd")

var main
var step := 0
var fails := 0
var passes := 0
var heard: Array = []   # every [speaker, text] line shown in talk


func _initialize() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://contrary_walk.json"))
	main = load("res://main.tscn").instantiate()
	root.add_child(main)


func _key(k: int) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	main._unhandled_input(e)


func _check(ok: bool, what: String) -> void:
	if ok:
		passes += 1
	else:
		fails += 1
		print("FAIL ", what)


func _texts(node: Node) -> String:
	var out := ""
	for c in node.find_children("*", "Label", true, false):
		out += c.text + "\n"
	for c in node.find_children("*", "Button", true, false):
		out += "[" + c.text + "]\n"
	return out


func _goto(id: String) -> void:
	main.street.ned_x = main.street.x_of(id)
	main.street.update(0.016, 0.0)


func _talk_through(id: String) -> void:
	_goto(id)
	_check(main.street.near == id, "near %s (got %s)" % [id, main.street.near])
	_key(KEY_E)
	if main.mode != "talk":
		_check(false, "talk opens " + id)
		return
	var n := 0
	while main.mode == "talk" and n < 40:
		heard.append(main._talk.lines[main._talk.i])
		main._talk.label.visible_ratio = 1.0
		_key(KEY_SPACE)
		n += 1
	_check(main.mode == "walk", "talk closes " + id)


func _day_of_rounds(tie_all := true) -> void:
	for id in ["pell", "rafi", "okafor", "board", "fairweather", "bea", "constance", "no9", "bench"]:
		_talk_through(id)
	if tie_all:
		_key(KEY_N)
		_check(main.mode == "notebook", "N opens notebook")
		for t in S.TRUTHS:
			for p in t.pairs:
				if main.state.pieces.has(p[0]) and main.state.pieces.has(p[1]) and not main.state.knows(t.id):
					var h: String = main.state.hint()
					_check(h.contains(S.PIECES[p[0]].who) or h.contains(S.PIECES[p[1]].who), "hint names a holder for " + t.id + ": " + h)
					main._pick(p[0])
					main._pick(p[1])
					main._tie()
					_check(main.state.knows(t.id), "tie " + t.id)
					_check(main.mode == "truth", "truth card " + t.id)
					_key(KEY_E)
					_check(main.mode == "notebook", "E back to notebook from truth")
		_key(KEY_TAB)
		_check(main.mode == "walk", "Tab closes notebook")


func _go_home_and_sleep() -> String:
	_goto("home")
	_key(KEY_E)
	_check(main.mode == "card", "home card")
	_key(KEY_ESCAPE)
	_check(main.mode == "walk", "Esc keeps walking")
	_key(KEY_E)
	_key(KEY_ENTER)
	var diary := _texts(main.overlay)
	_check(diary.contains("Evening, day"), "Enter goes in")
	_key(KEY_SPACE)
	_check(main.mode == "card" and _texts(main.overlay).contains("Day %d" % main.state.day), "Space sleeps to the morning")
	_key(KEY_E)
	_check(main.mode == "walk", "E goes out")
	return diary


func _play_to_hedge() -> void:
	main._new_run()
	main._close_to_walk()
	var guard := 0
	while not main.state.all_known() and guard < 20:
		guard += 1
		_day_of_rounds()
		if main.state.all_known():
			break
		var d := _go_home_and_sleep()
		_check(d.contains("Evening, day"), "diary page title")


func _ending(which: String) -> void:
	heard.clear()
	_play_to_hedge()
	print("ending ", which, ": truths on day ", main.state.day)
	# one more round so every reaction fires
	for tg in main.street.targets():
		if tg.kind == "person":
			_talk_through(tg.id)
	var react_total := 0
	for who in S.REACTIONS:
		react_total += S.REACTIONS[who].size()
	_check(main.state.reacted.size() == react_total, "all %d reactions fired (got %d)" % [react_total, main.state.reacted.size()])
	for who in S.REACTIONS:
		for t in S.REACTIONS[who]:
			var line: Array = S.REACTIONS[who][t][0]
			var count := 0
			for h in heard:
				if h[1] == line[1]:
					count += 1
			_check(count == 1, "reaction %s/%s heard once (got %d)" % [who, t, count])
	_check(main.state.hint().begins_with("I know enough"), "final hint")
	_goto("hedge")
	_check(main.street.near == "hedge", "hedge in reach")
	_key(KEY_E)
	_check(main.mode == "card" and _texts(main.overlay).contains("What does he do"), "hedge choice")
	_key(KEY_E)
	_check(main.state.ending == "" and main.mode == "card", "E never picks an ending")
	_key(KEY_ESCAPE)
	_check(main.mode == "walk", "Esc is Not yet")
	_key(KEY_E)
	var bal: int = main.gacha.balance("pebbles")
	main._end(which)
	_check(_texts(main.overlay).contains(S.ENDINGS[which].stamp), "stamp " + which)
	_check(is_equal_approx(main.dk_target, 0.0 if which == "walk" else 0.35), "palette after " + which)
	var exp: int = main.state.pebbles_earned().amount
	_key(KEY_ENTER)
	_check(_texts(main.overlay).contains("threads cut"), "Enter shows the result")
	if which == "pin":
		_check(not _texts(main.overlay).contains("for telling"), "pin result doesn't say 'telling'")
	_check(main.gacha.balance("pebbles") == bal + exp, "pebbles +%d for %s" % [exp, which])
	_check(not main.save.has("run"), "run cleared after " + which)
	_check(main.save.has("best"), "best saved")
	_key(KEY_E)
	_check(main.mode == "title", "E back to title")


func _process(_d: float) -> bool:
	step += 1
	if step != 3:
		return false
	# --- Fresh state and first hints
	main._new_run()
	_check(main.mode == "card", "morning card")
	_check(_texts(main.overlay).contains("Day 1"), "day 1 card")
	_check(main.state.hint().begins_with("Nothing ties yet"), "first hint")
	# keys on cards
	_key(KEY_ESCAPE)
	_check(main.mode == "card", "Esc does nothing on the morning card")
	_key(KEY_E)
	_check(main.mode == "walk", "E leaves the morning card")
	main._notebook()
	_check(_texts(main.overlay).contains("Nothing yet."), "empty notebook text")
	main._close_to_walk()
	# hedge not reachable before its truth
	main.street.ned_x = 3000.0
	main.street.update(0.016, 0.0)
	_check(main.street.near != "hedge", "hedge locked early")
	# Esc pause round trip
	_key(KEY_ESCAPE)
	_check(main.mode == "pause", "Esc pauses")
	_key(KEY_ESCAPE)
	_check(main.mode == "walk", "Esc resumes")
	# Enter and Space also talk
	_goto("pell")
	_key(KEY_ENTER)
	_check(main.mode == "talk", "Enter talks")
	while main.mode == "talk":
		main._talk.label.visible_ratio = 1.0
		_key(KEY_E)
	_check(main.state.pieces.has("sister_moved"), "first piece")
	_check(main._toast and main._toast.text.contains("Press N"), "first-piece toast")
	_talk_through("pell")
	_check(main.state.pieces.size() == 1, "one new line per person a day")
	# held key walking
	var x0: float = main.street.ned_x
	Input.action_press("ui_right")
	main._process(0.25)
	Input.action_release("ui_right")
	_check(main.street.ned_x > x0, "right arrow walks")
	# wrong tie
	_talk_through("okafor")
	main._notebook()
	main._pick("sister_moved")
	main._pick("gerald")
	main._tie()
	_check(main.state.wrong_ties == 1 and main.mode == "notebook", "wrong tie counted, stays in notebook")
	main._tie()
	_check(main.state.wrong_ties == 1, "same wrong pair counted once")
	main._close_to_walk()
	# diary: a full first day has 7 pieces; the diary must not drop any silently
	for id in ["rafi", "fairweather", "bea", "constance", "bench"]:
		_talk_through(id)
	var d := _go_home_and_sleep()
	_check(d.contains("Mrs. Pell:") and d.contains("Mr. Okafor:") and d.contains("Constance:"), "diary lists today's pieces, none dropped (got: %s)" % d.replace("\n", " | "))
	_check(main.state.day == 2, "day 2")
	# --- Save and load mid-day
	_talk_through("fairweather")
	var before: Dictionary = main.state.to_dict()
	_key(KEY_ESCAPE)
	main._save_run()
	main._title()
	_check(_texts(main.overlay).contains("Continue the walk (day 2)"), "continue button")
	var m2 = load("res://main.tscn").instantiate()
	root.add_child(m2)
	m2._continue()
	_check(JSON.stringify(m2.state.to_dict()) == JSON.stringify(before), "save round trip identical")
	_check(m2.state.talked_today.has("fairweather"), "talked today kept")
	m2.queue_free()
	# corrupt save file
	var f := FileAccess.open("user://contrary_walk.json", FileAccess.WRITE)
	f.store_string("{not json")
	f.close()
	var m3 = load("res://main.tscn").instantiate()
	root.add_child(m3)
	_check(m3.mode == "title", "corrupt save still opens title")
	m3.queue_free()
	main._save()
	# old-shape save (no reacted/tried keys)
	var ws := WS.new()
	ws.from_dict({"day": 3, "pieces": ["gerald"], "truths": []})
	_check(ws.day == 3 and ws.reacted.is_empty(), "old save shape loads")
	# --- Three endings
	for which in ["tell", "pin", "walk"]:
		_ending(which)
	# --- Not yet at the hedge keeps the run
	_play_to_hedge()
	_goto("hedge")
	_key(KEY_E)
	main._close_to_walk()
	_check(main.mode == "walk" and main.state.ending == "", "Not yet returns to the walk")
	# --- Ghost walk doesn't touch the run
	main._save_run()
	var saved_run: String = JSON.stringify(main.save.run)
	main._title()
	main._ghost()
	for i in 600:
		main._process(0.05)
	_check(main.mode == "title", "ghost walk returns to title")
	_check(JSON.stringify(main.save.run) == saved_run, "ghost walk leaves the run alone")
	print("PASSES ", passes, " FAILS ", fails)
	return true
