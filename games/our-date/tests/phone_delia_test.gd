extends SceneTree
## Delia's deep phone chats (21 Dec 2026): at the dating and together stages she sends her chats one evening at a time,
## in order, each plays to its end on any path, a photo whose painting is not in yet is left out (and one that is
## there still plays), and no node goes silent because of that. Run: godot --headless --path . -s tests/phone_delia_test.gd
const P := preload("res://scripts/features/pocket.gd")
const CD := preload("res://scripts/phone/chats_data.gd")
var bad := 0


func fail(m: String) -> void:
	bad += 1
	printerr("FAIL: " + m)


func _initialize() -> void:
	var dating := {"evenings": 0, "leaves": 1, "seed": 5, "ms_leave": 1, "ms_done": {"delia": {"kiss": 1}}}
	_stage_run(dating, ["first_loaves", "gallery_piano", "page_fifteen", "four_bars"], 0)
	var lovers := {"evenings": 0, "leaves": 1, "seed": 6, "ms_leave": 1, "ms_done": {"delia": {"kiss": 1}}, "nights": {"delia": 1}}
	_stage_run(lovers, ["late_to_the_fountain", "good_morning_sea", "chalk_scores", "postcard_home"], 1)
	_every_path()
	print("phone_delia_test: %s" % ["OK" if bad == 0 else "%d FAILED" % bad])
	quit(1 if bad else 0)


## Evenings with Delia: each brings the next chat of the stage; play it through (reply k rotates), then the next.
func _stage_run(save: Dictionary, want: Array, pick: int) -> void:
	var got: Array = []
	for ev in range(1, want.size() + 3):
		save.evenings = ev
		P.after_evening(save, {"id": "delia", "act": "date", "place": "The Night Pier"})
		var box: Array = save.pocket_chat.inbox
		var ci := -1
		for i in box.size():
			if box[i].t == "chat" and not bool(box[i].done):
				ci = i
		if ci < 0:
			continue
		got.append(str(box[ci].key))
		var guard := 0
		while not bool(box[ci].done) and guard < 200:
			guard += 1
			if P.chat_pop(save, ci) != null:
				continue
			var opts := P.chat_opts(save, ci)
			if opts.is_empty():
				break
			P.chat_reply(save, ci, (pick + guard) % opts.size())
		if not bool(box[ci].done):
			fail("%s never ended" % box[ci].key)
		for l in box[ci].log:
			if l.has("p") and not ResourceLoader.exists(P.photo_path("delia", str(l.p))):
				fail("%s: photo %s played before its painting exists" % [box[ci].key, l.p])
	if got != want:
		fail("stage chats came as %s, expected %s" % [got, want])


## Every path through every Delia chat ends, and every node still says something once missing photos are left out.
func _every_path() -> void:
	var paths := 0
	for ch in CD.CHATS.delia:
		for k in ch.nodes:
			var say: Array = ch.nodes[k].say
			var shown := 0
			for m in say:
				if m is String and m != "~":
					shown += 1
				elif m is Dictionary and ResourceLoader.exists(P.photo_path("delia", str(m.p))):
					shown += 1
			if shown == 0:
				fail("%s/%s says nothing without its photo" % [ch.key, k])
			for m in say:
				if m is String and m.length() > 220:
					fail("%s/%s: message over 220 characters" % [ch.key, k])
			for o in ch.nodes[k].get("opts", []):
				if str(o[0]).length() > 60:
					fail("%s/%s: reply over 60 characters: %s" % [ch.key, k, o[0]])
		paths += _walk(ch, "start", 0)
	if paths < 60:
		fail("only %d paths through Delia's chats" % paths)
	print("  %d chats, %d paths" % [CD.CHATS.delia.size(), paths])


func _walk(ch: Dictionary, node: String, depth: int) -> int:
	if depth > 30:
		fail("%s: a loop at %s" % [ch.key, node])
		return 0
	var opts: Array = ch.nodes[node].get("opts", [])
	if opts.is_empty():
		return 1
	var n := 0
	for o in opts:
		n += _walk(ch, str(o[1]), depth + 1)
	return n
