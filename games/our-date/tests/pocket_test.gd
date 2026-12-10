extends SceneTree
## Messages between evenings (scripts/features/pocket.gd): the words (60+ crew beats, 6+ threads per date, 2-3 replies,
## real guest-card answers, recalls that point backwards, nothing heavy or explicit, no clock), a whole shore leave
## of evenings (1-2 private threads, no repeats, nothing expires, nothing doubles, replies never punish, memory and
## Callbacks), the Pier Post reacting to the day, and the slate screen driven by hand.
## Run: godot --headless --path . -s tests/pocket_test.gd
const D := preload("res://scripts/data.gd")
const N := preload("res://scripts/needs.gd")
const P := preload("res://scripts/features/pocket.gd")
const PD := preload("res://scripts/features/pocket_data.gd")
const Profile := preload("res://scripts/features/profile.gd")
const Callbacks := preload("res://scripts/features/callbacks.gd")
const HEAVY := ["trauma", "therapy", "illness", "sick", "hospital", "funeral", "died", "death", "dead", "grief", "diet", "weight", "drunk", "abuse", "panic", "anxiety", "depress", "lonely", "hurt yourself", "cry"]
const EXPLICIT := ["naked", "nude", "undress", "sex", "bed with", "kiss me all", "strip", "lingerie", "breast"]
const CLOCK := ["o'clock", "a.m.", "p.m.", "minutes ago", "hours ago", "yesterday at", "timestamp", "seen at", "typing"]
const TOKENS := ["{you}", "{who}", "{b}", "{o}", "{place}", "{game}", "{name}", "{nickname}", "{fav_food}", "{place_missed}",
	"{they}", "{them}", "{their}", "{theirs}", "{themself}", "{they're}", "{they've}", "{are}", "{were}", "{have}", "{s}"]

var fails := 0
var checks := 0
var _texts: Array = []


func ok(c: bool, msg: String) -> void:
	checks += 1
	if not c:
		fails += 1
		print("FAIL ", msg)


func fresh() -> Dictionary:
	return {"name": "Robin", "hearts": {}, "step": {}, "ended": {}, "evenings": 0, "ending": {}, "found": {}, "leaves": 1, "seed": 4242}


func valid_who(w: String, group := true) -> bool:
	return D.CAST.has(w) or (group and (PD.FRIENDS.has(w) or w in ["n", "@who", "@b", "@o"]))


func text_ok(t: String, where: String) -> void:
	_texts.append(t)
	var low := t.to_lower()
	ok(t.strip_edges() != "", "%s: not empty" % where)
	ok(not t.contains("[") and not t.contains("]"), "%s: no markup brackets" % where)
	for h in HEAVY:
		ok(not RegEx.create_from_string("\\b" + h).search(low), "%s: nothing heavy ('%s')" % [where, h])
	for x in EXPLICIT:
		ok(not RegEx.create_from_string("\\b" + x).search(low), "%s: nothing explicit ('%s')" % [where, x])
	for c in CLOCK:
		ok(not low.contains(c), "%s: no real clock ('%s')" % [where, c])
	ok(not RegEx.create_from_string("(?i)\\bone [a-z]+ at a time\\b").search(t), "%s: avoids 'one X at a time'" % where)
	var rx := RegEx.create_from_string("\\{[^}]*\\}")
	for m in rx.search_all(t):
		ok(TOKENS.has(m.get_string()), "%s: known token %s" % [where, m.get_string()])


func _initialize() -> void:
	preload("res://scripts/data.gd").ORDER = preload("res://scripts/data.gd").ORDER_ALL.duplicate()   # content checks cover every route, the hidden ones too
	_data()
	_leave()
	_reacts()
	_screen.call_deferred()


# --- the words --------------------------------------------------------------------------------------------------------

func _data() -> void:
	var ids := {}
	for b in PD.GROUP:
		ok(not ids.has(b.id), "group beat %s is unique" % b.id)
		ids[b.id] = true
		ok((b.lines as Array).size() >= 2 and (b.lines as Array).size() <= 5, "beat %s is short (2-5 lines)" % b.id)
		for l in b.lines:
			ok(valid_who(l[0]) and not l[0].begins_with("@"), "beat %s: speaker %s" % [b.id, l[0]])
			text_ok(l[1], "beat %s" % b.id)
			if str(b.get("if", "")) == "nights":
				ok(PD.ADULTS.has(l[0]), "night beat %s: only the verified adults speak (%s)" % [b.id, l[0]])
	ok(PD.GROUP.size() >= 60, "60+ crew beats (%d)" % PD.GROUP.size())
	for act in PD.WHERE:
		for l in PD.WHERE[act]:
			ok(valid_who(l[0], true), "where %s speaker" % act)
			text_ok(l[1], "where %s" % act)
			if act == "night":
				ok(PD.ADULTS.has(l[0]), "night lines only from the verified adults (%s)" % l[0])
	for id in D.ORDER:
		ok((PD.CAUGHT.get(id, []) as Array).size() == 2, "%s has two caught replies" % id)
		ok(PD.NIGHT_CAUGHT.has(id) and PD.BIRTHDAY_THANKS.has(id), "%s has a night and a birthday line" % id)
		for t in PD.CAUGHT.get(id, []):
			text_ok(t, "caught %s" % id)
		text_ok(str(PD.NIGHT_CAUGHT.get(id, "x")), "night caught %s" % id)
		text_ok(str(PD.BIRTHDAY_THANKS.get(id, "x")), "birthday %s" % id)
		for act in ["date", "help", "rest", "night", "game"]:
			ok(PD.ACT.get(id, {}).has(act), "%s has an opener after a %s" % [id, act])
			text_ok(str(PD.ACT.get(id, {}).get(act, "x")), "act %s %s" % [id, act])
	for grp in PD.ENDINGS:
		for l in PD.ENDINGS[grp]:
			text_ok(l[1], "ending %s" % grp)
	for fz in PD.FARCE:
		for l in fz:
			ok(valid_who(l[0]), "farce speaker")
			text_ok(l[1], "farce")
	var BD = load("res://scripts/features/breakfast_data.gd")
	var beat_ids := {}
	for b in BD.BEATS:
		beat_ids[b.id] = true
	for k in PD.BREAKFAST:
		ok(beat_ids.has(k), "breakfast follow-up %s matches a real breakfast beat" % k)
		ok(valid_who(PD.BREAKFAST[k][0]), "breakfast follow-up speaker")
		text_ok(PD.BREAKFAST[k][1], "breakfast %s" % k)
	var CD = load("res://scripts/features/calendar_data.gd")
	for b in CD.BEATS:
		ok(b.kind == "birthday" or PD.CAL.has(b.key), "calendar beat %s has a Pier Post line" % b.key)
	# private threads
	var total := 0
	var profile_threads := 0
	var qkeys := Profile.keys()
	for id in D.ORDER:
		var ts: Array = PD.THREADS.get(id, [])
		total += ts.size()
		ok(ts.size() >= 6, "%s has 6+ private threads (%d)" % [id, ts.size()])
		var keys := {}
		var whens := {}
		for t in ts:
			var w := "%s %s" % [id, t.key]
			ok(not keys.has(t.key), "%s: unique key" % w)
			ok(t.when in ["after", "missed", "any"], "%s: when" % w)
			whens[t.when] = true
			ok((t.open as Array).size() >= 1 and (t.open as Array).size() <= 3, "%s: 1-3 opening slips" % w)
			for s in t.open:
				text_ok(s, w)
			var nr: int = (t.replies as Array).size()
			ok(nr >= 2 and nr <= 3, "%s: 2-3 replies (%d)" % [w, nr])
			for r in t.replies:
				ok(r.size() == 4 and (r[1] as Array).size() >= 1, "%s: reply shape" % w)
				ok(P.NEEDS.has(r[2]) and int(r[3]) >= 0 and int(r[3]) <= 5, "%s: small, never negative nudge" % w)
				text_ok(r[0], w + " (your reply)")
				ok(String(r[0]).length() <= 60, "%s: reply fits a chip" % w)
				for s in r[1]:
					text_ok(s, w + " (answer)")
			var uses_profile := false
			if t.has("pa"):
				uses_profile = true
				ok(qkeys.has(t.pa.q), "%s: guest-card question %s exists" % [w, t.pa.q])
				for a in t.pa.by:
					ok(not Profile.option(t.pa.q, a).is_empty(), "%s: answer %s is a real option of %s" % [w, a, t.pa.q])
					text_ok(t.pa.by[a], w + " (card)")
			if t.has("need_q"):
				ok(qkeys.has(t.need_q), "%s: need_q exists" % w)
			for s in t.open:
				if s.contains("{fav_food}") or s.contains("{nickname}") or s.contains("{place_missed}"):
					uses_profile = true
					for q in ["fav_food", "place_missed"]:
						if s.contains("{%s}" % q):
							ok(str(t.get("need_q", "")) == q, "%s: a thread quoting {%s} waits for that answer" % [w, q])
			if uses_profile:
				profile_threads += 1
			if t.has("recall"):
				ok(keys.has(t.recall.from), "%s: recalls an earlier thread of theirs (%s)" % [w, t.recall.from])
				var src := P.thread(id, t.recall.from)
				ok((t.recall.by as Array).size() == (src.get("replies", []) as Array).size(), "%s: one recall per reply" % w)
				for s in t.recall.by:
					text_ok(s, w + " (recall)")
			keys[t.key] = true
		ok(whens.has("after") and whens.has("missed") and whens.has("any"), "%s: after, missed and any threads" % id)
	ok(total >= 48, "48+ private threads (%d)" % total)
	ok(profile_threads >= 16, "guest-card answers in 16+ threads (%d)" % profile_threads)
	# no two slips the same anywhere
	var seen := {}
	var dup := 0
	for t in _texts:
		if seen.has(t):
			dup += 1
		seen[t] = true
	ok(dup <= 2, "almost no repeated lines (%d)" % dup)


# --- a shore leave ----------------------------------------------------------------------------------------------------

func _evening(s: Dictionary, id: String, act: String) -> Dictionary:
	s.evenings = int(s.evenings) + 1
	s.hearts[id] = int(s.hearts.get(id, 0)) + 2
	return P.after_evening(s, {"id": id, "act": act, "place": "Halcyon Shore", "game": "Two Cups"})


func _leave() -> void:
	var s := fresh()
	for k in Profile.keys():
		var q := Profile.question(k)
		Profile.set_answer(s, k, "pea soup" if q.kind == "text" else str(q.a[0][0]))
	Profile.set_answer(s, "nickname", "Bean")
	ok(not P.has_any(s) and not P.has_new(s), "an empty slate")
	var acts := ["date", "help", "rest", "night", "game", "date"]
	var beats := {}
	var per_ev_max := 0
	var first := {}
	for ev in 30:
		var id: String = D.ORDER[(ev / 2) % 4] if ev < 16 else D.ORDER[4 + ev % 4]
		var before := P._inbox(s).size()
		var r := _evening(s, id, acts[ev % acts.size()])
		var again := P.after_evening(s, {"id": id, "act": "date"})
		ok(not again.group and (again.dms as Array).is_empty() and P._inbox(s).size() == before + int(r.group) + (r.dms as Array).size(), "evening %d: a second call adds nothing" % (ev + 1))
		ok((r.dms as Array).size() <= 2, "evening %d: at most two private threads" % (ev + 1))
		per_ev_max = maxi(per_ev_max, (r.dms as Array).size())
		if ev == 0:
			ok(r.group and (r.dms as Array) == [id], "first evening: the Pier Post and a note from tonight's date")
			for e0 in P._inbox(s):   # tonight's date: a phone chat now replaces her short note (phone, 9 Dec)
				if e0.t in ["dm", "chat"] and str(e0.get("id", "")) == id:
					first = e0
		# read and reply to everything every third evening; otherwise leave it waiting
		if ev % 3 == 2:
			var box := P._inbox(s)
			for i in box.size():
				var e: Dictionary = box[i]
				if e.t == "dm" and int(e.pick) < 0:
					var who: String = e.id
					var cl := int(N.get_needs(s, who).closeness)
					var rs := int(N.get_needs(s, who).rest)
					var back := P.reply(s, i, (i + ev) % (e.opts as Array).size())
					ok(not back.is_empty(), "a reply gets an answer back (%s)" % e.key)
					ok(int(N.get_needs(s, who).closeness) >= cl and int(N.get_needs(s, who).rest) >= rs, "a reply never takes anything (%s)" % e.key)
					ok(P.reply(s, i, 0).is_empty(), "a thread is answered once")
					ok(Callbacks.picked(s, who, "pocket:" + str(e.key), str(e.opts[int(e.pick)])), "the reply reaches Callbacks (%s)" % e.key)
			P.mark_read(s, "crew")
			for id2 in D.ORDER:
				P.mark_read(s, id2)
			ok(not P.has_new(s), "all read")
		ok(P._unread(s, "dm") <= P.MAX_WAIT_DM, "never more than %d private threads waiting" % P.MAX_WAIT_DM)
		ok(P._unread(s, "group") <= P.MAX_WAIT_GROUP, "never more than %d Pier Post evenings waiting" % P.MAX_WAIT_GROUP)
	for e in P._inbox(s):
		if e.t == "group" and e.beat != "":
			beats[e.beat] = int(beats.get(e.beat, 0)) + 1
	ok(per_ev_max >= 2, "some evenings bring two private threads")
	var rep := 0
	for b in beats:
		if int(beats[b]) > 1:
			rep += 1
	ok(rep == 0, "no Pier Post beat repeats within a shore leave")
	# memory: a later thread brings back what you replied
	var st: Dictionary = s.pocket_chat
	var recalled := 0
	for e in P._inbox(s):
		if e.t == "dm":
			var t := P.thread(e.id, e.key)
			if t.has("recall") and (st.mem.get(e.id, {}) as Dictionary).has(t.recall.from):
				var k := int(st.mem[e.id][t.recall.from])
				if (e.open as Array).has(t.recall.by[k]):
					recalled += 1
	ok(recalled >= 1, "a thread remembered an earlier reply (%d)" % recalled)
	# the guest card comes through
	var card := 0
	for e in P._inbox(s):
		if e.t == "dm":
			for x in e.open:
				if x.contains("Your card says") or x.contains("pea soup") or x.contains("Bean"):
					card += 1
	ok(card >= 2, "guest-card answers turn up in private threads (%d)" % card)
	if not first.is_empty() and first.t == "chat":
		ok(not (first.pend as Array).is_empty(), "tonight's date opens a phone chat")
	else:
		ok(not first.is_empty() and str(first.open[0]) == PD.ACT[D.ORDER[0]].date, "tonight's date opens with a line about tonight")
	for e in P._inbox(s):
		if not (e.t == "dm" or e.has("lines")):
			continue   # phone chats (t "chat") are checked in phone_test
		for x in (e.open if e.t == "dm" else e.lines.map(func(l): return l[1])):
			ok(not str(x).contains("{"), "every token filled (%s)" % str(x).left(40))
	# unread waits: nothing is ever dropped while unread
	var s2 := fresh()
	for ev in 12:
		_evening(s2, D.ORDER[ev % 8], "date")
	var waiting := P.new_count(s2)
	for ev in 20:
		_evening(s2, D.ORDER[ev % 8], "date")
	ok(P.new_count(s2) >= waiting, "unread messages never expire")
	ok(P._unread(s2, "group") == P.MAX_WAIT_GROUP and P._unread(s2, "dm") <= P.MAX_WAIT_DM, "the slate waits instead of piling up")
	# a new shore leave: threads start over, old messages stay
	var n_before := P._inbox(s).size()
	s.leaves = 2
	s.evenings = 0
	s.hearts = {}
	P.after_evening(s, {"id": "aria", "act": "date"})
	ok((s.pocket_chat.done.get("aria", []) as Array).size() == 1, "a new shore leave: threads start over")
	ok(P._inbox(s).size() >= mini(n_before, P.KEEP), "a new shore leave keeps old messages")
	ok(not s.has("pocket") or s.pocket is Dictionary, "save.pocket (night keepsakes) untouched")


# --- the Pier Post reacts --------------------------------------------------------------------------------------------

func _lines_text(g: Dictionary) -> String:
	var out := ""
	for l in g.lines:
		out += "%s: %s\n" % [l[0], l[1]]
	return out


func _reacts() -> void:
	var s := fresh()
	s.evenings = 6
	s["breakfast_farce_day"] = "1:5"
	s["breakfast_farce_pair"] = "martin+clem"
	s["breakfast_beside"] = "clem"
	s["cal_live"] = {"key": "bday_matilda", "round": 0, "evening": 6}
	var g := P.group_plan(s, {"id": "wilhelm", "act": "date", "place": "The Dock"})
	var tx := _lines_text(g)
	ok(tx.contains("Matilda") and tx.contains("matilda: " + PD.BIRTHDAY_THANKS.matilda), "a birthday tonight is on the Pier Post")
	ok(tx.contains("clem:") or tx.contains("Clem") , "this morning's breakfast seat comes up")
	ok(tx.contains("The Dock") or tx.contains("Wilhelm"), "where tonight went comes up")
	ok(not tx.contains("{"), "all filled")
	ok(g.beat != "", "and a rotating beat")
	for l in g.lines:
		ok(valid_who(l[0]) and not l[0].begins_with("@"), "speakers resolved (%s)" % l[0])
	# a night: only adults hint at it, the person themselves replies with their night line
	s = fresh()
	s.evenings = 3
	s["nights"] = {"mara": 1}
	g = P.group_plan(s, {"id": "mara", "act": "night"})
	ok(_lines_text(g).contains(PD.NIGHT_CAUGHT.mara), "after a night, a gentle line from them")
	ok(g.lines[0][0] != "mara" and PD.ADULTS.has(g.lines[0][0]), "a night is hinted at by another verified adult")
	# breakfast beat follow-up
	s = fresh()
	s.evenings = 4
	s["breakfast_day"] = "1:3"
	s["breakfast_seen"] = ["eggs", "seal"]
	g = P.group_plan(s, {"id": "aria", "act": "rest"})
	ok(_lines_text(g).contains(PD.BREAKFAST.seal[1]), "this morning's breakfast beat gets a follow-up")
	# an ending tonight
	g = P.group_plan(s, {"id": "aria", "act": "date", "finale": "friends"})
	ok(_lines_text(g).contains("friends"), "an ending tonight is on the Pier Post")
	# missed kindly: someone you've seen before, three evenings on
	s = fresh()
	s.evenings = 1
	P.after_evening(s, {"id": "delia", "act": "date"})
	for ev in 3:
		P.mark_read(s, "crew")
		for id2 in D.ORDER:
			P.mark_read(s, id2)
		s.evenings = int(s.evenings) + 1
		P.after_evening(s, {"id": "aria", "act": "date"})
	var missed := 0
	for e in P._inbox(s):
		if e.t == "dm" and e.id == "delia" and P.thread("delia", e.key).when == "missed":
			missed += 1
	ok(missed == 1, "a kind note from someone you haven't seen for a few evenings")
	ok(P.lit_text(s) != "", "the result card can say the slate lit up")
	# need_q threads wait for the answer
	var s3 := fresh()
	for ev in 30:
		s3.evenings = ev + 1
		P.after_evening(s3, {"id": "delia", "act": "date"})
		P.mark_read(s3, "delia")
	for e in P._inbox(s3):
		if e.t == "dm":
			ok(not P.thread(e.id, e.key).has("need_q"), "no fav_food thread without a guest-card answer")


# --- the screen -------------------------------------------------------------------------------------------------------

func _screen() -> void:
	await process_frame
	var s := fresh()
	Profile.set_answer(s, "fav_food", "plum cake")
	for ev in 4:
		_evening(s, ["aria", "clem", "aria", "mara"][ev], "date")
	ok(P.has_new(s), "new messages before the slate opens")
	var b := P.button(s, 1.0)
	ok(b.text.contains("new"), "the picker button says what's new")
	b.free()
	b = P.button(s, 1.5)
	ok(b.text.begins_with("Phone · "), "a short label at large text")
	b.free()
	var scr: Control = P.make(s, {"text_scale": 1.25, "reduced": true, "slate": true})
	var got := {"fin": 0}
	scr.finished.connect(func(): got.fin += 1)
	root.add_child(scr)
	await process_frame
	ok(scr._rows.get_child_count() >= 3, "conversations listed (%d)" % scr._rows.get_child_count())
	ok(scr.selected != "", "something open at once")
	scr._open("crew")
	await process_frame
	ok(scr._conv.get_child_count() >= 4, "the Pier Post shows")
	var dm_i := -1
	var box := P._inbox(s)
	for i in box.size():
		if box[i].t == "dm" and box[i].id == "aria" and int(box[i].pick) < 0:
			dm_i = i
			break
	ok(dm_i >= 0, "a waiting thread from Aria")
	scr._open("aria")
	await process_frame
	var chips := 0
	for row in scr._conv.get_children():
		for c in row.get_children():
			if c is Button:
				chips += 1
	ok(chips >= 2, "reply chips under the waiting thread (%d)" % chips)
	var cl := int(N.get_needs(s, "aria").closeness)
	scr._reply(dm_i, 1)
	await process_frame
	ok(int(box[dm_i].pick) == 1 and not (box[dm_i].back as Array).is_empty(), "the screen sends the reply and shows the answer")
	ok(int(N.get_needs(s, "aria").closeness) >= cl, "replying never costs")
	scr._open("mara")
	ok(not P.has_new(s) or P.new_count(s) < 4, "opening conversations marks them read")
	scr._finish()
	scr._finish()
	ok(got.fin == 1, "finished once")
	scr.queue_free()
	# an empty slate opens without trouble
	var e: Control = P.make(fresh(), {"slate": true})
	root.add_child(e)
	await process_frame
	ok(e._conv.get_child_count() == 1, "an empty slate says nothing yet")
	e.queue_free()
	await process_frame
	print("pocket_test: %d checks, " % checks, "PASS" if fails == 0 else "FAIL %d" % fails)
	quit(fails)
