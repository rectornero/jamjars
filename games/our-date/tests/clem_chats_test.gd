extends SceneTree
## Clem's phone deep chats (21 Dec 2026, provisional writing): five at the dating stage and five once you are together.
## Evenings with Clem bring them one by one in order, each plays to its end, and when a stage's chats are used up she
## goes back to short notes. Every path through every one of her chats ends without looping.
## Run: godot --headless --path . -s tests/clem_chats_test.gd
const P := preload("res://scripts/features/pocket.gd")
const CD := preload("res://scripts/phone/chats_data.gd")
const St := preload("res://scripts/features/stages.gd")

const DATING := ["the_specials", "lost_property", "pouring_lessons", "laura_frowned", "same_thing_said_early"]
const LOVERS := ["off_the_record", "read_the_mirror", "the_silver_pin", "your_bell", "day_off"]
var bad := 0


func fail(m: String) -> void:
	bad += 1
	printerr("FAIL: " + m)


func _initialize() -> void:
	var save := {"evenings": 0, "leaves": 1, "seed": 5, "hearts": {"clem": 9},
		"ms_leave": 1, "ms_done": {"clem": {"kiss": 2}}, "ms_first": {}, "ms_live": {}}
	if St.stage(save, "clem") != "dating":
		fail("setup: not dating")
	_stage_run(save, DATING, "dating")
	save["nights"] = {"clem": 1}
	if St.stage(save, "clem") != "lovers":
		fail("setup: not together")
	_stage_run(save, LOVERS, "lovers")
	var paths := _walk_all()
	print("clem_chats_test: %d chats, %d paths, %s" % [DATING.size() + LOVERS.size(), paths,
		"OK" if bad == 0 else "%d FAILED" % bad])
	quit(1 if bad else 0)


## One evening with Clem per chat: the right chat arrives, plays to its end (a different reply each evening), and
## after the last one the next evening brings no chat.
func _stage_run(save: Dictionary, want: Array, stage: String) -> void:
	for n in want.size() + 1:
		save.evenings = int(save.evenings) + 1
		P.after_evening(save, {"id": "clem", "act": "date", "place": "Galley"})
		var box: Array = save.pocket_chat.inbox
		var ci := -1
		for i in box.size():
			if box[i].t == "chat" and box[i].id == "clem" and int(box[i].ev) == int(save.evenings):
				ci = i
		if n == want.size():
			if ci >= 0:
				fail("%s: a sixth chat arrived (%s)" % [stage, box[ci].key])
			continue
		if ci < 0:
			fail("%s evening %d: no chat from Clem" % [stage, n + 1])
			continue
		if box[ci].key != want[n]:
			fail("%s evening %d: expected %s, got %s" % [stage, n + 1, want[n], box[ci].key])
		var guard := 0
		var replies := 0
		while not bool(box[ci].get("done", false)) and guard < 200:
			guard += 1
			if P.chat_pop(save, ci) != null:
				continue
			var opts := P.chat_opts(save, ci)
			if opts.is_empty():
				break
			P.chat_reply(save, ci, (n + replies) % opts.size())
			replies += 1
		if not bool(box[ci].get("done", false)):
			fail("%s/%s never ended" % [stage, box[ci].key])
		if replies < 3:
			fail("%s/%s: only %d replies on this path" % [stage, box[ci].key, replies])
		for l in box[ci].log:
			if l.has("m") and str(l.m).contains("{you}"):
				fail("%s/%s: {you} not filled" % [stage, box[ci].key])


## Every path through every Clem chat: ends, never visits a node twice, nothing explicit, messages short enough for a
## bubble. Photo keys without painted art yet are listed (the phone draws a captioned card until they land).
func _walk_all() -> int:
	var paths := 0
	var missing: Array = []
	for ch in CD.CHATS.clem:
		if not ch.stage in ["strangers", "dating", "lovers"]:
			fail("%s: stage %s" % [ch.key, ch.stage])
		var stack: Array = [["start", ["start"]]]
		while not stack.is_empty():
			var top: Array = stack.pop_back()
			var nd: Dictionary = ch.nodes[top[0]]
			for m in nd.say:
				var t := str(m.c) if m is Dictionary else str(m)
				for bw in ["naked", "nude", "underwear", "lingerie", "undress"]:
					if t.to_lower().contains(bw):
						fail("%s/%s: %s" % [ch.key, top[0], bw])
				if t.length() > 140:
					fail("%s/%s: message too long for one bubble (%d)" % [ch.key, top[0], t.length()])
				if m is Dictionary and not ResourceLoader.exists("res://assets/phone/photos/clem_%s.png" % m.p):
					if not missing.has(m.p):
						missing.append(m.p)
			var opts: Array = nd.get("opts", [])
			if opts.is_empty():
				paths += 1
				if (top[1] as Array).size() < 3:
					fail("%s: a path ends after %d nodes" % [ch.key, (top[1] as Array).size()])
				continue
			for o in opts:
				if (top[1] as Array).has(o[1]):
					fail("%s: loops back to %s" % [ch.key, o[1]])
					continue
				var seen: Array = (top[1] as Array).duplicate()
				seen.append(o[1])
				stack.append([o[1], seen])
	if not missing.is_empty():
		print("clem_chats_test: photos still drawn in code until painted: %s" % ", ".join(missing))
	return paths
