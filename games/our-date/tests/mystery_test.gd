extends SceneTree
## Mysteries (scripts/features/mysteries.gd): data shape, clue order and rules, pending/commit, reveal, gallery key,
## ending beat, night-10 path, and the Clues page. All 8 dates. Run:
##   godot --headless --path . -s tests/mystery_test.gd
const D := preload("res://scripts/data.gd")
const M := preload("res://scripts/features/mysteries.gd")
const MD := preload("res://scripts/features/mysteries_data.gd")
const MOODS := ["neutral", "bright", "dozing", "flustered"]

var fails := 0


func fail(msg: String) -> void:
	fails += 1
	print("FAIL ", msg)


func check_steps(where: String, steps: Array) -> int:
	var n := 0
	for st in steps:
		n += 1
		if not (st is Array) or (st as Array).is_empty():
			fail("%s: bad step %s" % [where, st]); continue
		match String(st[0]):
			"n", "y":
				if st.size() != 2 or String(st[1]).strip_edges() == "": fail("%s: bad n/y %s" % [where, st])
			"s":
				if st.size() != 3 or not (st[1] in MOODS) or String(st[2]).strip_edges() == "": fail("%s: bad s %s" % [where, st])
			"c":
				if st.size() != 2 or (st[1] as Array).size() < 2: fail("%s: bad choice" % where)
				for o in st[1]:
					if (o as Array).size() != 3 or int(o[1]) < 0 or int(o[1]) > 2: fail("%s: bad option %s" % [where, o])
					else: check_steps(where + "/opt", o[2])
			_:
				fail("%s: unknown step type %s" % [where, st[0]])
		for part in st:
			if part is String and (String(part).find(" at a time") >= 0): fail("%s: 'at a time' phrasing" % where)
	return n


func _init() -> void:
	preload("res://scripts/data.gd").ORDER = preload("res://scripts/data.gd").ORDER_ALL.duplicate()   # content checks cover every route, the hidden ones too
	# --- data ---
	if M.ids() != D.ORDER: fail("ids %s != D.ORDER" % [M.ids()])
	var names := {}
	for id in D.ORDER:
		var m: Dictionary = MD.MYSTERIES.get(id, {})
		for k in ["title", "question", "solved", "clues", "reveal", "beat"]:
			if not m.has(k): fail("%s lacks %s" % [id, k])
		if m.is_empty(): continue
		var nc: int = (m.clues as Array).size()
		if nc < 3 or nc > 4: fail("%s has %d clues" % [id, nc])
		for i in nc:
			var c: Dictionary = m.clues[i]
			if not (String(c.ctx) in M.CONTEXTS): fail("%s clue %d ctx %s" % [id, i, c.ctx])
			if int(c.from) < 0 or int(c.from) > 8: fail("%s clue %d from %d (must be reachable before night 10)" % [id, i, c.from])
			if String(c.note) == "": fail("%s clue %d no note" % [id, i])
			check_steps("%s clue %d" % [id, i], c.steps)
			if M.rule_text(id, i) == "": fail("%s clue %d no rule text" % [id, i])
		var rn := check_steps(id + " reveal", m.reveal)
		if rn < 8 or rn > 14: fail("%s reveal has %d steps (8-14)" % [id, rn])
		var bn := check_steps(id + " beat", m.beat)
		if bn < 2 or bn > 3: fail("%s beat has %d steps" % [id, bn])
		if names.has(m.solved): fail("duplicate solved name %s" % m.solved)
		names[m.solved] = true
		if M.ending_name(id) != String(m.solved): fail("%s ending_name" % id)
		# --- play it through ---
		var save := {"found": {id: ["story_rest"]}}
		if not M.ending_beat(save, id).is_empty(): fail("%s beat while unsolved" % id)
		if M.reveal_ready(save, id): fail("%s reveal ready at start" % id)
		# wrong kind of evening: nothing
		var first: Dictionary = m.clues[0]
		var other: String = "rest" if String(first.ctx) != "rest" else "date"
		if not M.extra_steps(save, id, other, 9).is_empty(): fail("%s clue 1 on the wrong kind of evening" % id)
		if M.commit(save, id) != "": fail("%s commit with nothing pending" % id)
		# too few nights: nothing (when the rule asks for some)
		if int(first.from) > 0 and not M.extra_steps(save, id, String(first.ctx), int(first.from) - 1).is_empty(): fail("%s clue 1 too early" % id)
		# a left evening (no commit) keeps nothing; the clue comes back next time
		var s1 := M.extra_steps(save, id, String(first.ctx), int(first.from))
		if s1.is_empty(): fail("%s clue 1 did not surface" % id)
		M.extra_steps(save, "aria" if id != "aria" else "mara", "date", 0)  # someone else's evening clears the pending
		if M.commit(save, id) != "" or M.clues_found(save, id) != 0: fail("%s stale pending committed" % id)
		# a different person's commit never takes this clue
		M.extra_steps(save, id, String(first.ctx), int(first.from))
		M.commit(save, "aria" if id != "aria" else "mara")
		if M.clues_found(save, id) != 0: fail("%s clue committed for the wrong person" % id)
		# now walk the evenings in a fixed cycle, nights rising slowly, until solved
		var cycle := ["date", "help", "rest", "night"]
		var nights := 0
		var ev := 0
		var revealed_at := -1
		var last_clue_at := -1
		var reveal_seen := false
		while ev < 80 and not M.is_solved(save, id):
			var ctx: String = cycle[ev % 4]
			var before := M.clues_found(save, id)
			var ready := M.reveal_ready(save, id)
			var steps := M.extra_steps(save, id, ctx, nights)
			if ready:
				if steps != M.reveal_steps(id): fail("%s reveal not played when ready" % id)
				if M.ending_beat(save, id).is_empty(): fail("%s beat missing while reveal pending (night 10 path)" % id)
				reveal_seen = true
			elif not steps.is_empty():
				var exp := M.clue_steps(id, before)
				if steps != exp: fail("%s clue %d steps" % [id, before])
				var cc: Dictionary = m.clues[before]
				if String(cc.ctx) != ctx or nights < int(cc.from): fail("%s clue %d broke its rule" % [id, before])
			var line := M.commit(save, id)
			var after := M.clues_found(save, id)
			if after > before + 1: fail("%s two clues in one evening" % id)
			if after == before + 1:
				last_clue_at = ev
				if line == "": fail("%s no log line for a clue" % id)
			if M.is_solved(save, id):
				revealed_at = ev
				if not line.begins_with("Mystery solved"): fail("%s solve log line: %s" % [id, line])
			if ctx == "night": nights += 1
			ev += 1
		if not M.is_solved(save, id): fail("%s never solved" % id); continue
		if not reveal_seen or revealed_at != last_clue_at + 1: fail("%s reveal not at the next evening (%d vs %d)" % [id, revealed_at, last_clue_at])
		if nights > 9: fail("%s needed %d nights" % [id, nights])
		var fl: Array = save.found[id]
		if not fl.has("mystery") or not fl.has("story_rest") or fl.count("mystery") != 1: fail("%s gallery key %s" % [id, fl])
		var beat := M.ending_beat(save, id)
		if beat.size() < 3 or String(beat[0][1]).find(String(m.solved)) < 0: fail("%s ending beat" % id)
		for ctx in cycle:
			if not M.extra_steps(save, id, ctx, 10).is_empty(): fail("%s steps after solved" % id)
		M.commit(save, id)
		if (save.found[id] as Array).count("mystery") != 1: fail("%s gallery key doubled" % id)
		for k in save.keys():
			if not (String(k).begins_with("mystery_") or k == "found"): fail("%s unexpected save key %s" % [id, k])
		print("  %s: solved '%s' at evening %d after %d nights" % [id, m.solved, revealed_at + 1, nights])
	# --- the Clues page ---
	var save2 := {"found": {}, "mystery_clues": {"clem": 2, "delia": 4, "aria": 4}, "mystery_solved": {"aria": true}}
	var page := M.make_page(save2, {"fs": func(n: int) -> int: return n})
	if not (page is Control): fail("make_page is not a Control")
	root.add_child(page)
	var cards := 0
	for id in D.ORDER:
		if page.find_child("Card_" + id, true, false) != null: cards += 1
	if cards != 8: fail("page has %d cards" % cards)
	var clem_card = page.find_child("Card_clem", true, false)
	if clem_card == null or clem_card.pins.size() != 4 or clem_card.pins.filter(func(e): return e[1]).size() != 2: fail("clem card pins")
	var aria_card = page.find_child("Card_aria", true, false)
	if aria_card == null or not aria_card.solved: fail("aria card not stamped")
	if M.next_hint(save2, "delia").find("next evening") < 0: fail("delia ready hint: %s" % M.next_hint(save2, "delia"))
	if M.next_hint(save2, "mara").find("Next clue") < 0: fail("mara hint")
	await process_frame
	await process_frame
	page.queue_free()
	print("mystery_test: ", "PASS" if fails == 0 else "FAIL %d" % fails)
	quit(fails)
