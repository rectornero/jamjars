extends SceneTree
## Pillow talk (pillow.gd): five each for the four, odd nights only, each once; the door night holds on the black
## until the talk is done, then the morning comes.
const PL := preload("res://scripts/features/pillow.gd")
const DN := preload("res://scripts/door_night.gd")
var fails := 0
var checks := 0
var f := 0
var dn
var pv
var shot := ""

func _ok(c: bool, m: String) -> void:
	checks += 1
	if not c:
		fails += 1
		print("FAIL ", m)

func _initialize() -> void:
	shot = OS.get_environment("PILLOW_SHOT")
	for id in ["aria", "delia", "clem", "mara", "charlotte"]:
		_ok((PL.TALKS[id] as Array).size() == 5, "%s: five talks" % id)
		for tk in PL.TALKS[id]:
			_ok(String(tk[0]) != "" and (tk[1] as Array).size() == 3, "%s: a question and three answers" % id)
		var s := {}
		var got := 0
		for n in range(1, 11):
			var t := PL.talk_for(s, id, n)
			if not t.is_empty():
				got += 1
				_ok(n % 2 == 1, "%s: only odd nights" % id)
			_ok(PL.talk_for(s, id, n).is_empty(), "%s: once" % id)
		_ok(got == 5, "%s: five over ten nights (%d)" % [id, got])
	_ok(PL.talk_for({}, "matilda", 1).is_empty(), "paused dates: none yet")
	dn = DN.new()
	dn.who_id = "delia"; dn.who = "Delia"; dn.place = "rest"; dn.fullness = 0.5; dn.reduced = true
	dn.font_title = load("res://assets/fonts/Cinzel.ttf"); dn.font_body = load("res://assets/fonts/Nunito.ttf"); dn.font_hand = load("res://assets/fonts/Caveat.ttf")
	dn.size = Vector2(1280, 720)
	dn.hold_morning = true
	dn.before_morning.connect(func():
		pv = PL.make(PL.talk_for({}, "delia", 3), "delia")
		dn.add_child(pv))
	root.add_child(dn)

func _process(_d: float) -> bool:
	f += 1
	if pv == null:
		dn.t += 0.5   # run the night on quickly
		return false
	if f % 2 == 0 and not shot.is_empty() and f < 400:
		pass
	if not dn._paused:
		_ok(false, "the night holds while she talks")
	var row = pv.get_node_or_null("_box/Answers")
	if pv._box.get_node_or_null("Answers") != null:
		if shot != "":
			root.get_texture().get_image().save_png(shot + "_ask.png")
		pv._box.get_node("Answers").get_child(1).pressed.emit()
		return false
	var go = pv._box.get_node_or_null("SleepNow")
	if go != null:
		if shot != "":
			root.get_texture().get_image().save_png(shot + "_answer.png")
		_ok(dn.t < dn._morning, "still before the morning")
		go.pressed.emit()
		dn.resume()
		_ok(not dn._paused, "the morning comes after")
		print("pillow_test: %d checks, %d failed" % [checks, fails])
		print("PASS" if fails == 0 else "FAIL")
		quit(1 if fails > 0 else 0)
	return false
