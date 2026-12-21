extends SceneTree
## Mara's deep phone chats (21 Dec 2026): after evenings with her at the dating stage she sends her four dating chats in
## order, then short notes again; at the together stage ("lovers") the same with her four. Each chat is played through
## its own reply path (a different option index each evening) until it ends, and every path of every Mara chat ends.
## Run: godot --headless --path . -s tests/mara_chats_test.gd
const P := preload("res://scripts/features/pocket.gd")
const CD := preload("res://scripts/phone/chats_data.gd")
const Stages := preload("res://scripts/features/stages.gd")
const DATING := ["sitting_still", "practice_hands", "toast", "three_words"]
const LOVERS := ["nadir_wrote_back", "crab_story", "parcel", "the_sign"]
var bad := 0


func fail(m: String) -> void:
	bad += 1
	printerr("FAIL: " + m)


func _initialize() -> void:
	_run()
	print("mara_chats_test: %s" % ("OK" if bad == 0 else "%d FAILED" % bad))
	quit(1 if bad else 0)


## One evening with Mara; returns the key of the chat she sent ("" if none), after playing it to its end.
func _evening(save: Dictionary, pick: int) -> String:
	save.evenings = int(save.get("evenings", 0)) + 1
	P.after_evening(save, {"id": "mara", "act": "date", "place": "Halcyon Shore"})
	var box: Array = save.pocket_chat.inbox
	var ci := -1
	for i in box.size():
		if box[i].t == "chat" and box[i].id == "mara" and not bool(box[i].done):
			ci = i
	if ci < 0:
		return ""
	var guard := 0
	while not bool(box[ci].done) and guard < 200:
		guard += 1
		if P.chat_pop(save, ci) != null:
			continue
		var opts := P.chat_opts(save, ci)
		if opts.is_empty():
			break
		P.chat_reply(save, ci, pick % opts.size())
	if not bool(box[ci].done):
		fail("%s never ended" % box[ci].key)
	return str(box[ci].key)


func _stage_run(save: Dictionary, want: Array, stage: String) -> void:
	if Stages.stage(save, "mara") != stage:
		fail("expected stage %s, got %s" % [stage, Stages.stage(save, "mara")])
		return
	for k in want.size():
		var got := _evening(save, k)
		if got != want[k]:
			fail("%s evening %d: expected %s, got '%s'" % [stage, k + 1, want[k], got])
	var after := _evening(save, 0)
	if after != "":
		fail("%s: a fifth chat arrived (%s); expected her short notes again" % [stage, after])


func _ends(nodes: Dictionary, n: String, depth: int) -> bool:
	if depth > 40:
		return false
	var opts: Array = nodes[n].get("opts", [])
	if opts.is_empty():
		return true
	for o in opts:
		if not _ends(nodes, str(o[1]), depth + 1):
			return false
	return true


func _run() -> void:
	# every path of every Mara chat reaches an end (no loops), and no message is too long for one bubble
	var keys: Array = []
	for ch in CD.CHATS.get("mara", []):
		keys.append(ch.key)
		if not _ends(ch.nodes, "start", 0):
			fail("mara/%s: a path never ends" % ch.key)
		for k in ch.nodes:
			for m in ch.nodes[k].say:
				var t := str(m.c) if m is Dictionary else str(m)
				if t.length() > 140:
					fail("mara/%s/%s: message too long for one bubble (%d)" % [ch.key, k, t.length()])
	for k in DATING + LOVERS:
		if not keys.has(k):
			fail("missing chat " + k)
	# dating stage: the first kiss has happened, no night yet
	var save := {"evenings": 0, "leaves": 1, "seed": 5, "hearts": {"mara": 8}, "ms_leave": 1,
		"ms_done": {"mara": {"kiss": 1}}, "ms_first": {}, "ms_live": {}}
	_stage_run(save, DATING, "dating")
	# together stage: after the first night
	save["nights"] = {"mara": 1}
	_stage_run(save, LOVERS, "lovers")
