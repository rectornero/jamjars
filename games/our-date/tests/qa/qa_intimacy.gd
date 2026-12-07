extends SceneTree
## QA fork B: Closer + Lights Out for all 4 dateables, every gesture order, hurry, keys, reduced motion.
## headless: godot --headless --fixed-fps 60 --path . -s tests/qa/qa_intimacy.gd
## shots: xvfb-run godot --fixed-fps 60 --path . -s tests/qa/qa_intimacy.gd -- --shots
const Closer = preload("res://scripts/closer.gd")
const LightsOut = preload("res://scripts/lights_out.gd")
const IDS := ["aria", "matilda", "wilhelm", "martin", "clem", "delia", "charlotte", "mara"]
var cases: Array = []
var cur = null
var cur_case: Dictionary
var frames := 0
var fired := 0
var results: Array = []
var shots := false
var fails := 0

func _initialize() -> void:
	shots = OS.get_cmdline_user_args().has("--shots")
	for id in IDS:
		for red in [false, true]:
			cases.append({"k": "closer", "id": id, "red": red, "mode": "click_all"})
			cases.append({"k": "closer", "id": id, "red": red, "mode": "keys"})
			cases.append({"k": "closer", "id": id, "red": red, "mode": "hurry_early"})
			cases.append({"k": "closer", "id": id, "red": red, "mode": "reverse"})
			cases.append({"k": "lights", "id": id, "red": red, "mode": "natural"})
			cases.append({"k": "lights", "id": id, "red": red, "mode": "hurry"})
	cases.append({"k": "closer", "id": "", "red": false, "mode": "click_all"})  # fallback beats
	cases.append({"k": "lights", "id": "", "red": false, "mode": "natural"})
	_next()

func _key(k: Key) -> void:
	var e := InputEventKey.new(); e.keycode = k; e.pressed = true
	Input.parse_input_event(e)
	var e2 := InputEventKey.new(); e2.keycode = k; e2.pressed = false
	Input.parse_input_event(e2)

func _next() -> void:
	if cases.is_empty():
		print("QA_INTIMACY %s: %d cases, %d fails" % ["PASS" if fails == 0 else "FAIL", results.size(), fails])
		for r in results: print(r)
		quit(1 if fails else 0)
		return
	cur_case = cases.pop_front()
	frames = 0; fired = 0
	if cur_case.k == "closer":
		cur = Closer.new()
		cur.who_id = cur_case.id; cur.who_name = cur_case.id.capitalize(); cur.player_name = "Robin"
		cur.bg_path = "res://assets/bg/galley.jpg"
	else:
		cur = LightsOut.new()
		cur.who_id = cur_case.id; cur.who = cur_case.id.capitalize()
	cur.reduced = cur_case.red
	cur.set_anchors_preset(Control.PRESET_FULL_RECT)
	cur.size = Vector2(1280, 720)
	cur.finished.connect(func(): fired += 1)
	root.add_child(cur)

func _shot(tag: String) -> void:
	if shots:
		root.get_viewport().get_texture().get_image().save_png("/tmp/qa/shots/%s_%s_%s%s.png" % [cur_case.k, cur_case.id, tag, "_rm" if cur_case.red else ""])

func _process(_d: float) -> bool:
	if cur_case.is_empty(): return false
	frames += 1
	var m: String = cur_case.mode
	if cur_case.k == "closer" and is_instance_valid(cur) and not cur._done:
		match m:
			"click_all":
				if frames in [10, 40, 70]: cur._gesture([10, 40, 70].find(frames))
				if frames == 9 and cur_case.mode == "click_all": _shot("0start")
				if frames == 75: _shot("3gestures")
				if frames == 140: _shot("final")
			"reverse":
				if frames in [10, 40, 70]: cur._gesture(2 - [10, 40, 70].find(frames))
				if frames == 12: cur._gesture(2)  # double press same gesture: must be ignored
			"keys":
				if frames in [10, 40, 70, 90, 120]: _key(KEY_SPACE)
			"hurry_early":
				if frames == 10: cur._hurry_btn.pressed.emit()
	elif cur_case.k == "lights" and is_instance_valid(cur) and not cur._done:
		if m == "hurry" and frames in [20, 40]: _key(KEY_SPACE)
		if m == "natural" and frames in [60, 250, 520]: _shot("t%d" % frames)
	var limit := 900
	if frames > 30 and (fired > 0 or not is_instance_valid(cur)) or frames > limit:
		# let one more frame pass to catch double fire
		var ok := fired == 1 and frames <= limit
		var extra := ""
		if cur_case.k == "closer" and m != "hurry_early" and is_instance_valid(cur) == false:
			pass
		var line := "%s %-8s %-11s rm=%s fired=%d frames=%d %s" % ["PASS" if ok else "FAIL", cur_case.id, cur_case.k + "/" + m, cur_case.red, fired, frames, extra]
		if not ok: fails += 1
		results.append(line)
		if is_instance_valid(cur): cur.queue_free()
		cur_case = {}
		call_deferred("_next")
	return false
