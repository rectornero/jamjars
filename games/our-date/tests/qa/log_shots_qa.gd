extends SceneTree
## QA: Ship's Log screens at 100% and 150% text with 0/1/40/60 log entries.
## xvfb-run -a timeout 90 godot --path . -s tests/qa/log_shots_qa.gd -- --shot   (PNGs in /tmp/qa/shots)
var main
var frame := 0
var jobs: Array = []
var cur := -1
var wait := 0
var issues: Array = []

const ENTRY := "Evening %d. Stargazer and Wilhelm, Halcyon Shore: The Lantern Walk Nobody Planned. A Lovely Evening"

func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	for ts in [1.0, 1.5]:
		for n in [0, 1, 40, 60]:
			for scr in ["picker", "result", "mini_result", "shelf"]:
				jobs.append([ts, n, scr])
	jobs.append([1.5, 40, "picker_unchained"])
	jobs.append([1.5, 40, "result_ending"])
	jobs.append([1.5, 40, "gacha"])

func _fresh(n: int) -> void:
	main.save = {"name": "Maximiliana-Rosalind", "hearts": {"aria": 12, "wilhelm": 20, "matilda": 3, "martin": 30}, "step": {"aria": 3, "wilhelm": 6, "matilda": 1, "martin": 7}, "ended": {"martin": "stay"}, "evenings": 13, "dates": 12, "tones": {}, "ending": {"martin": "stay_bold"}, "found": {"martin": ["stay_bold", "friends"]}, "mg": {}, "leaves": 3, "unchained": false, "leave_found": ["together"], "seed": 3, "log": []}
	for i in n:
		main._log_add(ENTRY % (i + 1))

func _setup(j: Array) -> void:
	main.settings.values["text_scale"] = j[0]
	_fresh(j[1])
	main._gained = 0
	main._finale_choice = ""
	main._mini_title = ""
	match j[2]:
		"picker":
			main._pick_date()
		"picker_unchained":
			main.save.unchained = true
			main.save.evenings = 30
			main._pick_date()
		"result":
			main._date_id = "wilhelm"; main._place = "shore"; main._scene = {"title": "The Lantern Walk Nobody Planned"}; main._gained = 4
			main._result_card("wilhelm", 6)
		"result_ending":
			main._date_id = "martin"; main._place = "dock"; main._scene = {"title": "Stay a while?"}; main._gained = 5; main._finale_choice = "stay"
			main._result_card("martin", 7)
		"mini_result":
			main._date_id = "matilda"; main._place = D_fav("matilda"); main._mini_title = "Hold Still"; main._gained = 3
			main._result_card("matilda", 5)
			main._mini_title = ""
		"shelf":
			main._shelf()
		"gacha":
			main.gacha.add_resource("postcards", 3)
			main._open_gacha()

func D_fav(id: String) -> String:
	return main.D.CAST[id].fav

func _check(name: String) -> void:
	var bad := []
	for c in main.root.find_children("*", "Control", true, false):
		if not (c is Label or c is Button or c is RichTextLabel):
			continue
		if not c.is_visible_in_tree() or c.is_queued_for_deletion():
			continue
		var r: Rect2 = c.get_global_rect()
		var txt := String(c.text).substr(0, 40)
		if txt.strip_edges() == "":
			continue
		var in_scroll := false
		var p = c.get_parent()
		while p != null:
			if p is ScrollContainer:
				in_scroll = true
			p = p.get_parent()
		if in_scroll:
			continue
		if r.end.x > 1281 or r.end.y > 721 or r.position.x < -1 or r.position.y < -1:
			bad.append("offscreen %s @ %s: '%s'" % [c.get_class(), r, txt])
		elif name.find("result") >= 0 or name.find("picker") >= 0 or name.find("shelf") >= 0:
			# book page bottom is y 670; page content below it spills off the paper
			if r.end.y > 672 and r.position.y < 672 and not (c is Button and r.position.y > 660):
				bad.append("past page bottom %s @ %s: '%s'" % [c.get_class(), r, txt])
	# overlaps among page labels/buttons (siblings in different containers)
	var nodes := []
	for c in main.root.find_children("*", "Control", true, false):
		if (c is Label or c is Button) and c.is_visible_in_tree() and not c.is_queued_for_deletion() and String(c.text).strip_edges() != "":
			nodes.append(c)
	for a in nodes.size():
		for b in range(a + 1, nodes.size()):
			var ra: Rect2 = nodes[a].get_global_rect().grow(-2)
			var rb: Rect2 = nodes[b].get_global_rect().grow(-2)
			if ra.intersects(rb) and not nodes[a].is_ancestor_of(nodes[b]) and not nodes[b].is_ancestor_of(nodes[a]):
				bad.append("overlap '%s' x '%s'" % [String(nodes[a].text).substr(0, 30), String(nodes[b].text).substr(0, 30)])
	if bad.is_empty():
		print("OK   " + name)
	else:
		print("ISSUE " + name + ": " + str(bad.size()))
		for x in bad.slice(0, 6):
			print("      " + x)
		issues.append(name)

func _process(_d: float) -> bool:
	frame += 1
	if frame < 4:
		return false
	if wait > 0:
		wait -= 1
		if wait == 0:
			var j: Array = jobs[cur]
			var name := "%s_ts%d_log%d" % [j[2], int(j[0] * 100), j[1]]
			root.get_viewport().get_texture().get_image().save_png("/tmp/qa/shots/%s.png" % name)
			_check(name)
			if j[2] == "result" or j[2] == "picker":
				pass
		return false
	cur += 1
	if cur >= jobs.size():
		# cap check
		_fresh(60)
		print("log size after 60 adds: %d (cap 40), first: %s" % [main.save.log.size(), main.save.log[0].substr(0, 12)])
		print("log_shots_qa: %d screens with issues: %s" % [issues.size(), str(issues)])
		return true
	_setup(jobs[cur])
	wait = 6
	return false
