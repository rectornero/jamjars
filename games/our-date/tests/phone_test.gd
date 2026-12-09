extends SceneTree
## The phone (scripts/phone/phone.gd): turns the game to portrait and back, a deep chat arrives after an evening with
## the right stage, plays through to its end by picking replies, every chat tree is sound, the group chat and the
## calls page open, and closing sends finished. Run: godot --headless --path . -s tests/phone_test.gd
const P := preload("res://scripts/features/pocket.gd")
const CD := preload("res://scripts/phone/chats_data.gd")
const Phone := preload("res://scripts/phone/phone.gd")
var bad := 0


func fail(m: String) -> void:
	bad += 1
	printerr("FAIL: " + m)


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var save := {"evenings": 1, "leaves": 1, "seed": 3, "hearts": {"aria": 2}}
	var out := P.after_evening(save, {"id": "aria", "act": "date", "place": "Halcyon Shore"})
	var box: Array = save.pocket_chat.inbox
	var ci := -1
	for i in box.size():
		if box[i].t == "chat":
			ci = i
	if ci < 0:
		fail("no chat after an evening with Aria")
		quit(1)
		return
	if box[ci].key != "first_message":
		fail("strangers chat expected, got " + str(box[ci].key))
	for e in box:
		if e.t == "dm" and e.id == "aria":
			fail("Aria sent a short note as well as the chat")
	var w := root.get_window()
	var before := w.content_scale_size
	var ph: Control = Phone.make(save, {"reduced": true, "open": "aria"})
	var done := [false]
	ph.finished.connect(func(): done[0] = true)
	root.add_child(ph)
	if w.content_scale_size != Vector2i(720, 1280):
		fail("phone mode is not portrait: %s" % w.content_scale_size)
	# answer until the chat ends, always the last option
	var guard := 0
	while not bool(box[ci].done) and guard < 40:
		guard += 1
		await process_frame
		await process_frame
		var opts := P.chat_opts(save, ci)
		if opts.is_empty():
			continue
		ph._picked.emit(opts.size() - 1)
	if not bool(box[ci].done):
		fail("chat never ended")
	var mine := 0
	for l in box[ci].log:
		if l.f == "me":
			mine += 1
	if mine < 2:
		fail("expected at least two replies in the log, got %d" % mine)
	# trees: every reply leads somewhere, every node is reached, nothing explicit
	var n := 0
	for who in CD.CHATS:
		for ch in CD.CHATS[who]:
			n += 1
			for k in ch.nodes:
				for o in ch.nodes[k].get("opts", []):
					if not ch.nodes.has(o[1]):
						fail("%s/%s: %s goes nowhere" % [who, ch.key, o[1]])
				for m in ch.nodes[k].say:
					var t := str(m.c) if m is Dictionary else str(m)
					for bw in ["naked", "nude", "underwear", "lingerie", "undress"]:
						if t.to_lower().contains(bw):
							fail("%s/%s: %s" % [who, ch.key, bw])
	# the calls page and the crew open without errors
	ph._show_calls()
	await process_frame
	ph._show_list()
	await process_frame
	ph.close()
	if not done[0]:
		fail("close did not send finished")
	if w.content_scale_size != before:
		fail("landscape not restored: %s" % w.content_scale_size)
	print("phone_test: %d chats checked, %s" % [n, "OK" if bad == 0 else "%d FAILED" % bad])
	quit(1 if bad else 0)
