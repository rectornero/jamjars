extends SceneTree
## QA 1.0: the Quiet Plot's first five minutes. Plays each step through the real rules and checks
## that it advances; saves stills /tmp/tt_<n>.png. Ends with "TUT ALL PASS" or "FAIL ...".
var main
var q
var f := 0
var fails := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: int) -> void:
	var im := root.get_texture().get_image()
	if im != null:   # headless runs have no image
		im.save_png("/tmp/tt_%d.png" % n)
func _want(step: int, what: String) -> void:
	if q.tut.step != step:
		fails += 1
		print("FAIL %s: step is %d, wanted %d" % [what, q.tut.step, step])
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.erase("quiet")
		main.save.erase("qtut")
		main.show_quiet()
		q = main.quiet_root
		if q.panel != "":
			fails += 1
			print("FAIL fresh plot opened panel ", q.panel)
	if f == 8:
		_want(0, "start")
		_shot(0)
		q.R.sow(Vector2i(1, 0), "daisy")
	if f == 12:
		_want(1, "after sow")
		_shot(1)
		q.R.sow(Vector2i(2, 0), "daisy")
		q._do_merge(Vector2i(1, 0), Vector2i(2, 0))
	if f == 16:
		_want(2, "after merge")
	if f == 18:
		_shot(2)
		var ps: Array = []
		var sz: Vector2i = q.R.size()
		for y in sz.y:
			for x in sz.x:
				var c: Dictionary = q.R.plant(Vector2i(x, y))
				if not c.is_empty() and c.form == "A":
					ps.append(Vector2i(x, y))
		if ps.size() != 2:
			fails += 1
			print("FAIL cuttings: ", ps)
		else:
			print("fuse says ", q.R.can_fuse(ps[0], ps[1]))
			q._do_fuse(ps[0], ps[1])
	if f == 24:
		_want(3, "after fuse")
		q.panel = "more"
	if f == 28:
		_shot(3)
		q.panel = ""
		if main.gacha.balance("mulch") < 5:
			fails += 1
			print("FAIL no mulch gift")
		main.gacha.pulls_total += 1
	if f == 32:
		_want(4, "after pull")
		_shot(4)
		main.save["battles_opened"] = int(main.save.get("battles_opened", 0)) + 1
	if f == 36:
		_want(5, "after battle")
		_shot(5)
		q._act("tut_ok", null)
	if f == 40:
		_want(99, "done")
		q._act("tut_again", null)
		_want(0, "replay")
		print("TUT ALL PASS" if fails == 0 else "TUT FAILURES %d" % fails)
		quit()
	return false
