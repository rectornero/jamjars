extends Control
## Messages between evenings (Nero approved, 8 Dec). The resort lends every guest a pocket slate: after each evening
## it lights up with the crew's Pier Post (whole-crew banter about the day: who went where, breakfast fallout,
## calendar beats, kind teasing) and, now and then, a private message from one of the eight dates, with two or three
## replies to pick from. They remember what you replied, answer back, and later threads bring it up again.
## Drawn in code in our own look: a sea-glass slate with a brass rim, wax-seal dots, paper slips, messages dated by
## evening. No real clock anywhere, no timestamps, nothing expires, nothing is lost for not reading, and a reply only
## ever nudges a need up a little (N.nudge). Words: pocket_data.gd. Wiring: DECISIONS.md "v1.5 closeness".
##
## API (static):
##   Pocket.after_evening(save, ctx) -> Dictionary   call once when an evening ends (after save.evenings went up).
##       ctx: id (who the evening was with), act (date/help/rest/night/game/declined), place (its name),
##            game (a game together's title), finale (""/stay/door/friends), story (a story ending's key or "").
##       Returns {"group": bool, "dms": [ids]}. A second call for the same evening does nothing.
##   Pocket.has_new(save) -> bool                    something unread is waiting
##   Pocket.new_count(save) -> int, Pocket.has_any(save) -> bool
##   Pocket.make(save, opts) -> Control              full-rect slate screen, signal finished(). opts: text_scale, reduced
##   Pocket.button(save, text_scale) -> Button       "Pocket slate · 2 new" for the date picker (wire pressed yourself);
##                                                   "Slate · 2" at large text sizes
##   Pocket.lit_text(save) -> String                 one handwritten line for the result card ("" if nothing tonight)
##   Pocket.reply(save, index, k) -> Array           pick reply k in inbox entry index; returns their answer slips
##   Pocket.mark_read(save, who)                     who: "crew" or a date id
## Save key "pocket_chat" (save["pocket"] is the night keepsake and is never touched):
##   {leave, last, inbox: [entries], group_seen: [beat ids], done: {id: [thread keys]}, mem: {id: {thread: k}},
##    seen_at: {id: evening}, replies: int}
##   group entry: {t: "group", ev, beat, lines: [[who, text]], read}
##   dm entry:    {t: "dm", id, key, ev, open: [text], opts: [label], pick: -1|k, back: [text], read}
## Every text is filled in when it arrives, so a later rename in the data never breaks an old message.

signal finished

const D := preload("res://scripts/data.gd")
const N := preload("res://scripts/needs.gd")
const PD := preload("res://scripts/features/pocket_data.gd")
const Profile := preload("res://scripts/features/profile.gd")
const Callbacks := preload("res://scripts/features/callbacks.gd")
const CD := preload("res://scripts/phone/chats_data.gd")   # deep phone chats (stages thread, 9 Dec)
const Stages := preload("res://scripts/features/stages.gd")

const KEY := "pocket_chat"
const MAX_WAIT_GROUP := 5     # unread Pier Post evenings at most; past that the crew's pool simply waits (no beat is used up)
const MAX_WAIT_DM := 4        # unread private threads at most; one waiting thread per person
const MISSED_AFTER := 3       # evenings without them before a kind "haven't seen you" thread
const MAX_DMS := 2            # private threads per evening
const KEEP := 80              # entries kept; only read ones are ever trimmed
const NEEDS := ["closeness", "rest", "own", "intimacy"]

const C_INK := Color("#2b1d2e")
const C_PLUM := Color("#3a2450")
const C_PAPER := Color("#f5e9d4")
const C_SLIP := Color("#fbf4e6")
const C_ROSE := Color("#e46b8a")
const C_GOLD := Color("#e8b45a")
const C_BRASS := Color("#c8a25a")
const C_GLASS := Color("#1f3d46")
const C_GLASS_HI := Color("#2c5560")
const C_SEA := Color("#4f93a8")

var save: Dictionary = {}
var text_scale := 1.0
var reduced := false
var selected := ""   # "crew" or a date id

var f_title: Font = preload("res://assets/fonts/Cinzel.ttf")
var f_body: Font = preload("res://assets/fonts/Nunito.ttf")
var f_hand: Font = preload("res://assets/fonts/Caveat.ttf")

var _rows: VBoxContainer
var _conv: VBoxContainer
var _scroll: ScrollContainer
var _head: Label
var _done := false
var _glow := 0.0


# --- The save --------------------------------------------------------------------------------------------------------

static func _state(save: Dictionary) -> Dictionary:
	var st = save.get(KEY)
	if not (st is Dictionary):
		st = {}
		save[KEY] = st
	for k in ["done", "mem", "seen_at", "chats_done"]:
		if not (st.get(k) is Dictionary):
			st[k] = {}
	for k in ["inbox", "group_seen"]:
		if not (st.get(k) is Array):
			st[k] = []
	if not st.has("leave"):
		st["leave"] = int(save.get("leaves", 1))
	if not st.has("last"):
		st["last"] = ""
	if not st.has("replies"):
		st["replies"] = 0
	return st


static func _inbox(save: Dictionary) -> Array:
	var st = save.get(KEY)
	if st is Dictionary and st.get("inbox") is Array:
		return st.inbox
	return []


static func has_any(save: Dictionary) -> bool:
	return not _inbox(save).is_empty()


static func new_count(save: Dictionary) -> int:
	var n := 0
	for e in _inbox(save):
		if not bool(e.get("read", false)):
			n += 1
	return n


static func has_new(save: Dictionary) -> bool:
	return new_count(save) > 0


static func _unread(save: Dictionary, kind: String, who := "") -> int:
	var n := 0
	for e in _inbox(save):
		if e.t == kind and not bool(e.get("read", false)) and (who == "" or str(e.get("id", "")) == who):
			n += 1
	return n


# --- Words -----------------------------------------------------------------------------------------------------------

static func person_name(id: String) -> String:
	if D.CAST.has(id):
		return D.CAST[id].name
	if PD.FRIENDS.has(id):
		return PD.FRIENDS[id].name
	return ""


static func person_color(id: String) -> Color:
	if D.CAST.has(id):
		return Color(D.CAST[id].color)
	if PD.FRIENDS.has(id):
		return Color(PD.FRIENDS[id].color)
	return C_PLUM


static func _fill(save: Dictionary, t: String, tok := {}) -> String:
	var s := t.replace("{you}", Profile.pname(save))
	for k in tok:
		s = s.replace("{%s}" % k, str(tok[k]))
	# guest-card tokens only when there are any left: Profile.fill capitalises, and Wilhelm's small "hello" is on purpose
	return Profile.fill(save, s) if s.contains("{") else s


static func threads(id: String) -> Array:
	return PD.THREADS.get(id, [])


static func thread(id: String, key: String) -> Dictionary:
	for t in threads(id):
		if t.key == key:
			return t
	return {}


static func _total_nights(save: Dictionary) -> int:
	var t := 0
	var nn = save.get("nights", {})
	if nn is Dictionary:
		for k in nn:
			t += int(nn[k])
	return t


static func _hearts(save: Dictionary, id: String) -> int:
	var h = save.get("hearts", {})
	return int(h.get(id, 0)) if h is Dictionary else 0


# --- The Pier Post -----------------------------------------------------------------------------------------------------

## Tonight's Pier Post. Pure: reads the save, changes nothing. {"beat": id or "", "lines": [[who, text]]}
static func group_plan(save: Dictionary, ctx := {}) -> Dictionary:
	var ev := int(save.get("evenings", 0))
	var leave := int(save.get("leaves", 1))
	var r := absi(int(save.get("seed", 1))) + ev
	var lines: Array = []
	var id := str(ctx.get("id", ""))
	var act := str(ctx.get("act", ""))
	var tok := {"who": person_name(id), "place": str(ctx.get("place", "")), "game": str(ctx.get("game", ""))}
	if tok.place == "" and D.CAST.has(id):
		tok.place = D.PLACES.get(D.CAST[id].fav, {}).get("name", "the resort")
	if tok.game == "":
		tok.game = "a game"
	# 1. this morning's breakfast, followed up
	var morning := "%d:%d" % [leave, ev - 1]
	if str(save.get("breakfast_farce_day", "")) == morning:
		var pair := str(save.get("breakfast_farce_pair", "")).split("+")
		var b := str(save.get("breakfast_beside", ""))
		if pair.size() == 2 and b in pair:
			var o: String = pair[1] if b == pair[0] else pair[0]
			var fz: Array = PD.FARCE[r % PD.FARCE.size()]
			var ft := {"b": person_name(b), "o": person_name(o)}
			for l in fz:
				var who: String = {"@b": b, "@o": o}.get(l[0], l[0])
				lines.append([who, _fill(save, l[1], ft)])
	elif str(save.get("breakfast_day", "")) == morning:
		var seen: Array = save.get("breakfast_seen", []) if save.get("breakfast_seen") is Array else []
		if not seen.is_empty() and PD.BREAKFAST.has(str(seen[-1])):
			var bl: Array = PD.BREAKFAST[str(seen[-1])]
			lines.append([bl[0], _fill(save, bl[1])])
	# 2. a calendar beat played tonight
	var cl = save.get("cal_live", {})
	if cl is Dictionary and int(cl.get("evening", -1)) == ev and str(cl.get("key", "")) != "":
		var ck := str(cl.key)
		if ck.begins_with("bday_"):
			var bw := ck.substr(5)
			if D.CAST.has(bw):
				lines.append([PD.CAL.birthday[0], _fill(save, PD.CAL.birthday[1], {"who": person_name(bw)})])
				lines.append([bw, _fill(save, PD.BIRTHDAY_THANKS[bw])])
		elif PD.CAL.has(ck):
			for l in PD.CAL[ck]:
				lines.append([l[0], _fill(save, l[1])])
	# 3. where tonight went, and what they say back
	if D.CAST.has(id) and PD.WHERE.has(act):
		var pool: Array = []
		for l in PD.WHERE[act]:
			if l[0] != id:
				pool.append(l)
		if not pool.is_empty():
			var w: Array = pool[r % pool.size()]
			lines.append([w[0], _fill(save, w[1], tok)])
			if act == "night":
				lines.append([id, _fill(save, PD.NIGHT_CAUGHT[id])])
			elif act != "declined":
				lines.append([id, _fill(save, PD.CAUGHT[id][r % 2])])
	# 4. an ending tonight
	var fin := str(ctx.get("finale", ""))
	var grp := "story" if str(ctx.get("story", "")) != "" else fin
	if D.CAST.has(id) and PD.ENDINGS.has(grp):
		for l in PD.ENDINGS[grp]:
			if l[0] != id:
				lines.append([l[0], _fill(save, l[1], tok)])
				break
	# 5. the rotating pool
	var beat := _next_beat(save, r)
	if not beat.is_empty():
		for l in beat.lines:
			lines.append([l[0], _fill(save, l[1], tok)])
	return {"beat": beat.get("id", ""), "lines": lines}


static func _next_beat(save: Dictionary, r: int) -> Dictionary:
	var st = save.get(KEY, {})
	var seen: Array = st.get("group_seen", []) if st is Dictionary else []
	var nights := _total_nights(save) > 0
	var ok: Array = []
	for b in PD.GROUP:
		if str(b.get("if", "")) == "nights" and not nights:
			continue
		if not seen.has(b.id):
			ok.append(b)
	if ok.is_empty():
		return {}
	return ok[r % ok.size()]


# --- Private threads -----------------------------------------------------------------------------------------------

static func _thread_ok(save: Dictionary, st: Dictionary, id: String, t: Dictionary, whens: Array) -> bool:
	if not whens.has(str(t.when)) or (st.done.get(id, []) as Array).has(t.key):
		return false
	if t.has("need_q") and Profile.answer(save, str(t.need_q)) == "":
		return false
	return true


static func _pick_thread(save: Dictionary, st: Dictionary, id: String, whens: Array) -> Dictionary:
	for t in threads(id):
		if _thread_ok(save, st, id, t, whens):
			return t
	return {}


## Who writes tonight: [{"id", "thread"}], at most MAX_DMS, never past MAX_WAIT_DM waiting. Changes nothing but
## making sure the save has its "pocket_chat" entry.
static func dm_plan(save: Dictionary, ctx := {}) -> Array:
	var st := _state(save)
	var ev := int(save.get("evenings", 0))
	var id := str(ctx.get("id", ""))
	var out: Array = []
	var room := MAX_WAIT_DM - _unread(save, "dm")
	if room <= 0:
		return out
	# tonight's date, about tonight
	if D.CAST.has(id) and _unread(save, "dm", id) == 0:
		var t := _pick_thread(save, st, id, ["after", "any"])
		if not t.is_empty():
			out.append({"id": id, "thread": t})
	# someone you've spent time with but not lately: a kind word, no guilt
	if out.size() < mini(MAX_DMS, room):
		var n := D.ORDER.size()
		var any_from := ""
		for k in n:
			var o: String = D.ORDER[(k + ev) % n]
			if o == id or _unread(save, "dm", o) > 0:
				continue
			var known: bool = st.seen_at.has(o) or _hearts(save, o) > 0
			if not known:
				continue
			var gap := ev - int(st.seen_at.get(o, -1000))
			if gap >= MISSED_AFTER:
				var t := _pick_thread(save, st, o, ["missed"])
				if not t.is_empty():
					out.append({"id": o, "thread": t})
					any_from = ""
					break
			if any_from == "" and not _pick_thread(save, st, o, ["any"]).is_empty():
				any_from = o
		# nobody missed: on even evenings someone you know writes anyway
		if out.size() < mini(MAX_DMS, room) and any_from != "" and ev % 2 == 0 and (out.is_empty() or out[-1].id != any_from):
			out.append({"id": any_from, "thread": _pick_thread(save, st, any_from, ["any"])})
	return out


static func _render_open(save: Dictionary, st: Dictionary, id: String, t: Dictionary, act: String, tonight: bool) -> Array:
	var out: Array = []
	if tonight and str(t.when) != "missed" and PD.ACT.get(id, {}).has(act):
		out.append(_fill(save, PD.ACT[id][act]))
	if t.has("recall"):
		var mem: Dictionary = st.mem.get(id, {})
		var from := str(t.recall.from)
		if mem.has(from):
			var by: Array = t.recall.by
			var k := int(mem[from])
			if k >= 0 and k < by.size():
				out.append(_fill(save, by[k]))
	for s in t.open:
		out.append(_fill(save, s))
	if t.has("pa"):
		var a := Profile.answer(save, str(t.pa.q))
		if a != "" and (t.pa.by as Dictionary).has(a):
			out.append(_fill(save, t.pa.by[a]))
	return out


# --- After an evening ------------------------------------------------------------------------------------------------

static func after_evening(save: Dictionary, ctx := {}) -> Dictionary:
	var st := _state(save)
	var leave := int(save.get("leaves", 1))
	var ev := int(save.get("evenings", 0))
	var out := {"group": false, "dms": []}
	if int(st.leave) != leave:   # a new shore leave: threads and their memories start over; old messages stay readable
		st.leave = leave
		st.done = {}
		st.mem = {}
		st.seen_at = {}
		st.chats_done = {}
	var key := "%d:%d" % [leave, ev]
	if str(st.last) == key:
		return out
	st.last = key
	var id := str(ctx.get("id", ""))
	var act := str(ctx.get("act", "date"))
	# 1. the Pier Post
	if _unread(save, "group") < MAX_WAIT_GROUP:
		var g := group_plan(save, ctx)
		if not (g.lines as Array).is_empty():
			st.inbox.append({"t": "group", "ev": ev, "beat": g.beat, "lines": g.lines, "read": false})
			out.group = true
			if g.beat != "":
				var seen: Array = st.group_seen
				seen.append(g.beat)
				if seen.size() >= PD.GROUP.size():
					seen = [g.beat]   # the whole pool has played: round again, never starting on the beat just read
				st.group_seen = seen
	# 2. a deep phone chat from tonight's date, for the stage you are at (phone, 9 Dec): it replaces her short note
	var chat_from := ""
	if D.CAST.has(id) and act != "declined":
		var ch := chat_pick(save, id)
		if not ch.is_empty():
			st.inbox.append({"t": "chat", "id": id, "key": ch.key, "ev": ev, "node": "start", "log": [],
				"pend": _fill_say(save, ch.nodes.start.say, id), "read": false, "done": false})
			var cdn: Array = st.chats_done.get(id, [])
			cdn.append(ch.key)
			st.chats_done[id] = cdn
			chat_from = id
			(out.dms as Array).append(id)
	# 3. private threads (seen_at is updated after, so tonight's date isn't "missed")
	for p in dm_plan(save, ctx):
		var who: String = p.id
		if who == chat_from:
			continue
		var t: Dictionary = p.thread
		var opts: Array = []
		for r in t.replies:
			opts.append(_fill(save, r[0]))
		st.inbox.append({"t": "dm", "id": who, "key": t.key, "ev": ev, "act": act if who == id else "",
			"open": _render_open(save, st, who, t, act, who == id), "opts": opts, "pick": -1, "back": [], "read": false})
		var dn: Array = st.done.get(who, [])
		dn.append(t.key)
		st.done[who] = dn
		(out.dms as Array).append(who)
	if D.CAST.has(id):
		st.seen_at[id] = ev
	_trim(st)
	return out


static func _trim(st: Dictionary) -> void:
	var box: Array = st.inbox
	var i := 0
	while box.size() > KEEP and i < box.size():
		var e: Dictionary = box[i]
		if bool(e.get("read", false)) and (e.t == "group" or int(e.get("pick", -1)) >= 0 or bool(e.get("done", false))):
			box.remove_at(i)
		else:
			i += 1


## Reply k to the private thread at inbox index i. Their answer slips (also stored), or [] if already answered.
static func reply(save: Dictionary, i: int, k: int) -> Array:
	var st := _state(save)
	if i < 0 or i >= st.inbox.size():
		return []
	var e: Dictionary = st.inbox[i]
	if e.t != "dm" or int(e.get("pick", -1)) >= 0 or k < 0 or k >= (e.opts as Array).size():
		return []
	var id: String = e.id
	e.pick = k
	e.read = true
	var t := thread(id, str(e.key))
	var back: Array = []
	if e.has("backs") and k < (e.backs as Array).size():   # an answer to your note (your_notes.gd): her words come with it
		back = (e.backs[k] as Array).duplicate()
	elif not t.is_empty() and k < (t.replies as Array).size():
		var r: Array = t.replies[k]
		for s in r[1]:
			back.append(_fill(save, s))
		var need: String = str(r[2])
		var amt := maxi(0, int(r[3]))   # never below zero: a reply can only help
		if amt > 0 and NEEDS.has(need) and D.CAST.has(id):
			N.nudge(save, id, need, amt)
	e.back = back
	var mem: Dictionary = st.mem.get(id, {})
	mem[str(e.key)] = k
	st.mem[id] = mem
	st.replies = int(st.replies) + 1
	Callbacks.record(save, id, "pocket:" + str(e.key), str(e.opts[k]))   # callbacks_data may quote it later
	return back


static func mark_read(save: Dictionary, who: String) -> void:
	for e in _inbox(save):
		if (who == "crew" and e.t == "group") or (e.t in ["dm", "chat"] and str(e.get("id", "")) == who):
			e.read = true


## The conversations on the slate, most recent first: [{"who", "ev", "unread", "waiting"}]. "crew" is the Pier Post.
static func conversations(save: Dictionary) -> Array:
	var by := {}
	for e in _inbox(save):
		var who: String = "crew" if e.t == "group" else str(e.id)
		var c: Dictionary = by.get(who, {"who": who, "ev": -1, "unread": 0, "waiting": 0})
		c.ev = maxi(int(c.ev), int(e.ev))
		if not bool(e.get("read", false)):
			c.unread += 1
		if (e.t == "dm" and int(e.get("pick", -1)) < 0) or (e.t == "chat" and not bool(e.get("done", false))):
			c.waiting += 1
		by[who] = c
	var out: Array = by.values()
	out.sort_custom(func(a, b): return int(a.ev) > int(b.ev) or (int(a.ev) == int(b.ev) and a.who == "crew" and b.who != "crew"))
	return out


static func lit_text(save: Dictionary) -> String:
	var ev := int(save.get("evenings", 0))
	var crew := false
	var names: Array = []
	for e in _inbox(save):
		if int(e.ev) != ev or bool(e.get("read", false)):
			continue
		if e.t == "group":
			crew = true
		elif not names.has(person_name(e.id)):
			names.append(person_name(e.id))
	if not crew and names.is_empty():
		return ""
	var parts: Array = []
	if crew:
		parts.append("the crew's %s" % PD.GROUP_NAME)
	if not names.is_empty():
		parts.append("a message from " + " and ".join(names))
	return "Your phone lit up: %s. It'll keep." % " and ".join(parts)


# --- Deep phone chats (scripts/phone/, 9 Dec) ------------------------------------------------------------------------
## A chat is a tree (chats_data.gd): each node's "say" plays as messages with typing, then you pick a reply.
## Inbox entry: {t: "chat", id, key, ev, node, log: [{f: id|"me", m: text} | {f, p, c}], pend: [say items], read, done}

static func chat_pick(save: Dictionary, id: String) -> Dictionary:
	var st := _state(save)
	for e in st.inbox:
		if e.t == "chat" and str(e.id) == id and not bool(e.get("done", false)):
			return {}   # one open chat per person
	var stage := Stages.stage(save, id)
	var done: Array = st.chats_done.get(id, [])
	for ch in CD.CHATS.get(id, []):
		if str(ch.stage) == stage and not done.has(ch.key):
			return ch
	return {}


static func photo_path(id: String, key: String) -> String:
	return "res://assets/phone/photos/%s_%s.png" % [id, key]


static func chat_data(id: String, key: String) -> Dictionary:
	for ch in CD.CHATS.get(id, []):
		if ch.key == key:
			return ch
	return {}


## A photo plays only once its painting is in assets/phone/photos/<id>_<key>.png (21 Dec): chats are written so the
## lines around a photo still read well without it, and the photo appears by itself when the art desk delivers it.
static func _fill_say(save: Dictionary, say: Array, id := "") -> Array:
	var out: Array = []
	for m in say:
		if m is Dictionary:
			if id != "" and not ResourceLoader.exists(photo_path(id, str(m.p))):
				continue
			out.append({"p": str(m.p), "c": _fill(save, str(m.c))})
		else:
			out.append(_fill(save, str(m)))
	return out


## The next message of chat entry i, moved into its log ("~" = typing that stops; not logged). {} when nothing waits.
static func chat_pop(save: Dictionary, i: int) -> Variant:
	var st := _state(save)
	if i < 0 or i >= st.inbox.size() or st.inbox[i].t != "chat":
		return null
	var e: Dictionary = st.inbox[i]
	var pend: Array = e.pend
	if pend.is_empty():
		return null
	var m = pend.pop_front()
	if m is Dictionary:
		(e.log as Array).append({"f": e.id, "p": m.p, "c": m.c})
	elif str(m) != "~":
		(e.log as Array).append({"f": e.id, "m": str(m)})
	if pend.is_empty() and chat_opts(save, i).is_empty():
		e.done = true
	return m


## The replies open now in chat entry i (only once everything she sent has played).
static func chat_opts(save: Dictionary, i: int) -> Array:
	var st := _state(save)
	if i < 0 or i >= st.inbox.size() or st.inbox[i].t != "chat":
		return []
	var e: Dictionary = st.inbox[i]
	if not (e.pend as Array).is_empty() or bool(e.get("done", false)):
		return []
	var ch := chat_data(str(e.id), str(e.key))
	var nd: Dictionary = ch.get("nodes", {}).get(str(e.node), {})
	var out: Array = []
	for o in nd.get("opts", []):
		out.append(_fill(save, str(o[0])))
	return out


## Send reply k in chat entry i: it goes in the log, and her answer waits in pend. Each reply is a small kindness.
static func chat_reply(save: Dictionary, i: int, k: int) -> bool:
	var opts := chat_opts(save, i)
	if k < 0 or k >= opts.size():
		return false
	var e: Dictionary = _state(save).inbox[i]
	var ch := chat_data(str(e.id), str(e.key))
	var o: Array = ch.nodes[str(e.node)].opts[k]
	(e.log as Array).append({"f": "me", "m": opts[k]})
	e.node = str(o[1])
	e.pend = _fill_say(save, ch.nodes[e.node].say, str(e.id))
	if (e.pend as Array).is_empty() and (ch.nodes[e.node].get("opts", []) as Array).is_empty():
		e.done = true   # a last node that was only a photo still waiting for its painting
	if D.CAST.has(str(e.id)):
		N.nudge(save, str(e.id), "closeness", 1)
	Callbacks.record(save, str(e.id), "chat:%s:%s" % [e.key, e.node], opts[k])
	return true


# --- The screen ------------------------------------------------------------------------------------------------------

static func make(save: Dictionary, opts := {}) -> Control:
	if not bool(opts.get("slate", false)):   # 9 Dec: the phone (scripts/phone/phone.gd) replaces the slate screen
		return load("res://scripts/phone/phone.gd").make(save, opts)
	var s: Control = load("res://scripts/features/pocket.gd").new()
	s.save = save
	s.text_scale = float(opts.get("text_scale", 1.0))
	s.reduced = bool(opts.get("reduced", false))
	s.selected = str(opts.get("open", ""))
	return s


static func button(save: Dictionary, scale := 1.0) -> Button:
	var b := Button.new()
	var n := new_count(save)
	if scale > 1.1:   # large text: the bottom bar is crowded, so the short form (the tooltip keeps the long one)
		b.text = ("Phone · %d" % n) if n > 0 else "Phone"
	else:
		b.text = ("Phone · %d new" % n) if n > 0 else "Phone"
	b.tooltip_text = "Messages between evenings: the crew's %s and private notes. They wait for you; nothing expires." % PD.GROUP_NAME
	b.add_theme_font_override("font", load("res://assets/fonts/Nunito.ttf"))
	b.add_theme_font_size_override("font_size", int(round(15 * scale)))
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = (C_GLASS_HI if st in ["hover", "focus"] else C_GLASS)
		sb.set_corner_radius_all(10)
		sb.border_color = C_GOLD if (n > 0 or st != "normal") else C_BRASS.darkened(0.2)
		sb.set_border_width_all(2)
		sb.content_margin_left = 14; sb.content_margin_right = 14
		sb.content_margin_top = 5; sb.content_margin_bottom = 5
		b.add_theme_stylebox_override(st, sb)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, C_GOLD.lightened(0.3) if n > 0 else C_PAPER)
	return b


func _fs(n: int) -> int:
	return int(round(n * text_scale))


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_state(save)
	var title := _label("Halcyon Springs · your pocket slate", 24, f_title, C_GOLD)
	title.position = Vector2(196, 50)
	title.autowrap_mode = TextServer.AUTOWRAP_OFF
	add_child(title)
	var sub := _label("Messages between evenings. They keep: read them whenever you like.", 17, f_hand, C_PAPER.darkened(0.1))
	sub.position = Vector2(198, 84)
	sub.size = Vector2(520, 30)
	add_child(sub)
	var ls := ScrollContainer.new()
	ls.position = Vector2(168, 124)
	ls.size = Vector2(284, 500)
	ls.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(ls)
	_rows = VBoxContainer.new()
	_rows.custom_minimum_size = Vector2(270, 0)
	_rows.add_theme_constant_override("separation", 8)
	ls.add_child(_rows)
	_head = _label("", 20, f_title, C_PLUM)
	_head.position = Vector2(492, 120)
	_head.size = Vector2(600, 32)
	_head.autowrap_mode = TextServer.AUTOWRAP_OFF
	add_child(_head)
	_scroll = ScrollContainer.new()
	_scroll.position = Vector2(484, 160)
	_scroll.size = Vector2(620, 464)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_scroll)
	_conv = VBoxContainer.new()
	_conv.custom_minimum_size = Vector2(600, 0)
	_conv.add_theme_constant_override("separation", 8)
	_scroll.add_child(_conv)
	var away := _button("Put the slate away", _finish, true)
	away.position = Vector2(168, 636)
	add_child(away)
	if selected == "" or not _has_conv(selected):
		selected = _first_selection()
	_open(selected)


func _has_conv(who: String) -> bool:
	for c in conversations(save):
		if c.who == who:
			return true
	return false


func _first_selection() -> String:
	var cs := conversations(save)
	for c in cs:
		if int(c.unread) > 0:
			return c.who
	return cs[0].who if not cs.is_empty() else "crew"


func _process(delta: float) -> void:
	if reduced:
		return
	_glow = fmod(_glow + delta * 0.6, 1.0)   # the lantern dots breathe, gently; reduce motion keeps them still
	if _rows == null:
		return
	for r in _rows.get_children():
		if r is RowBtn and r.unread > 0:
			r.glow = _glow
			r.queue_redraw()


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_finish()


## Dusk over the bay behind the slate: sea, a pier with lanterns, and the slate itself (sea glass in a brass rim).
func _draw() -> void:
	for i in 24:
		draw_rect(Rect2(0, i * 30.0, 1280, 31), Color("#2a2f55").lerp(Color("#d98a6a"), clampf(i / 14.0, 0.0, 1.0)) if i < 15 else Color("#2c5670").lerp(Color("#1c3346"), (i - 15) / 8.0))
	for i in 7:
		draw_line(Vector2(0, 470 + i * 34), Vector2(1280, 470 + i * 34), Color(1, 1, 1, 0.05), 1.0)
	# the pier on the right, lanterns on posts
	draw_rect(Rect2(1150, 430, 130, 12), Color("#3a2a24"))
	for x in [1166.0, 1214.0, 1262.0]:
		draw_rect(Rect2(x, 442, 7, 120), Color("#2b1f1b"))
		draw_rect(Rect2(x - 1, 400, 9, 30), Color("#2b1f1b"))
		draw_circle(Vector2(x + 3.5, 396), 7.0, Color(C_GOLD, 0.9))
		draw_circle(Vector2(x + 3.5, 396), 16.0, Color(C_GOLD, 0.15))
	# the slate
	var rim := StyleBoxFlat.new()
	rim.bg_color = C_GLASS
	rim.set_corner_radius_all(30)
	rim.border_color = C_BRASS
	rim.set_border_width_all(7)
	rim.shadow_color = Color(0, 0, 0, 0.35)
	rim.shadow_size = 18
	draw_style_box(rim, Rect2(140, 30, 1000, 662))
	# a fan shell engraved in the top corner
	var c := Vector2(168, 64)
	for k in 7:
		var a := PI + k * PI / 6.0
		draw_line(c, c + Vector2(cos(a), sin(a)) * -18.0, Color(C_BRASS, 0.8), 2.0)
	draw_arc(c, 18.0, 0.0, PI, 12, Color(C_BRASS, 0.8), 2.0)
	# the list well and the paper for the open conversation
	var well := StyleBoxFlat.new()
	well.bg_color = Color(C_GLASS_HI, 0.55)
	well.set_corner_radius_all(14)
	draw_style_box(well, Rect2(160, 116, 300, 512))
	var paper := StyleBoxFlat.new()
	paper.bg_color = C_PAPER
	paper.set_corner_radius_all(14)
	paper.border_color = Color(C_BRASS, 0.7)
	paper.set_border_width_all(2)
	draw_style_box(paper, Rect2(476, 110, 640, 522))
	for y in range(196, 620, 30):
		draw_line(Vector2(496, y), Vector2(1096, y), Color("#c9b48d", 0.25), 1.0)


func _label(t: String, size: int, font: Font, col: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", _fs(size))
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _button(t: String, cb: Callable, primary := false) -> Button:
	var b := Button.new()
	b.text = t
	b.add_theme_font_override("font", f_title if primary else f_body)
	b.add_theme_font_size_override("font_size", _fs(17 if primary else 15))
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		var base := C_ROSE if primary else C_PAPER
		sb.bg_color = base.lightened(0.12) if st in ["hover", "focus"] else (base.darkened(0.12) if st == "pressed" else base)
		sb.set_corner_radius_all(18)
		sb.border_color = C_GOLD if st != "normal" else (C_ROSE.darkened(0.25) if primary else C_ROSE)
		sb.set_border_width_all(2)
		sb.content_margin_left = 16; sb.content_margin_right = 16
		sb.content_margin_top = 6; sb.content_margin_bottom = 6
		b.add_theme_stylebox_override(st, sb)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(k, C_PAPER if primary else C_INK)
	b.pressed.connect(cb)
	return b


func _build_rows() -> void:
	for c in _rows.get_children():
		c.queue_free()
	for c in conversations(save):
		var who: String = c.who
		var rb := RowBtn.new()
		rb.who = who
		rb.col = C_SEA if who == "crew" else person_color(who)
		rb.unread = int(c.unread)
		rb.on = who == selected
		rb.font_hand = f_hand
		var nm := ("%s (%s)" % [PD.GROUP_NAME, PD.GROUP_SUB]) if who == "crew" else person_name(who)
		var note := ("%d new" % int(c.unread)) if int(c.unread) > 0 else (("waiting for your reply" if int(c.waiting) > 0 else "after evening %d" % int(c.ev)))
		rb.text = "%s\n%s" % [nm, note]
		rb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		rb.custom_minimum_size = Vector2(264, _fs(58))
		rb.add_theme_font_override("font", f_body)
		rb.add_theme_font_size_override("font_size", _fs(15))
		for st in ["normal", "hover", "pressed", "focus"]:
			var sb := StyleBoxFlat.new()
			sb.bg_color = C_PAPER if rb.on else (C_GLASS_HI.lightened(0.08) if st in ["hover", "focus"] else C_GLASS_HI)
			sb.set_corner_radius_all(10)
			sb.border_color = C_GOLD if (st != "normal" or rb.on) else Color(C_BRASS, 0.4)
			sb.set_border_width_all(2 if (st != "normal" or rb.on) else 1)
			sb.content_margin_left = 44; sb.content_margin_right = 10
			sb.content_margin_top = 6; sb.content_margin_bottom = 6
			rb.add_theme_stylebox_override(st, sb)
		for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			rb.add_theme_color_override(k, C_INK if rb.on else C_PAPER)
		rb.pressed.connect(_open.bind(who))
		_rows.add_child(rb)


func _open(who: String) -> void:
	selected = who
	mark_read(save, who)
	_build_rows()
	_build_conv()


func _build_conv() -> void:
	for c in _conv.get_children():
		c.queue_free()
	var box := _inbox(save)
	if box.is_empty():
		_head.text = "Nothing yet"
		_conv.add_child(_margin_note("Nothing yet. After your next evening, the crew will have something to say."))
		return
	_head.text = ("%s · %s" % [PD.GROUP_NAME, PD.GROUP_SUB]) if selected == "crew" else person_name(selected)
	_head.add_theme_color_override("font_color", C_PLUM if selected == "crew" else person_color(selected).darkened(0.35))
	for i in box.size():
		var e: Dictionary = box[i]
		if selected == "crew":
			if e.t != "group":
				continue
			_conv.add_child(_divider("after evening %d" % int(e.ev)))
			for l in e.lines:
				_conv.add_child(_note(l[1]) if l[0] == "n" else _slip(l[0], l[1], false))
		else:
			if e.t != "dm" or str(e.id) != selected:
				continue
			_conv.add_child(_divider("after evening %d" % int(e.ev)))
			for s in e.open:
				_conv.add_child(_slip(selected, s, false))
			if int(e.pick) >= 0:
				_conv.add_child(_slip("you", e.opts[int(e.pick)], true))
				for s in e.back:
					_conv.add_child(_slip(selected, s, false))
			else:
				_conv.add_child(_margin_note("Reply when you like. There's no wrong answer."))
				for k in (e.opts as Array).size():
					_conv.add_child(_reply_chip(e.opts[k], i, k))
	if _scroll.is_inside_tree():
		_scroll_down.call_deferred()


func _scroll_down() -> void:
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if is_instance_valid(_scroll):
		_scroll.scroll_vertical = int(_scroll.get_v_scroll_bar().max_value)


func _divider(t: String) -> Control:
	var l := _label("~ %s ~" % t, 15, f_body, Color(C_INK, 0.55))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size = Vector2(600, 0)
	return l


func _note(t: String) -> Control:
	var l := _label(t, 15, f_body, Color(C_INK, 0.65))
	l.custom_minimum_size = Vector2(560, 0)
	return l


func _margin_note(t: String) -> Control:
	var l := _label(t, 17, f_hand, Color(C_PLUM, 0.8))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	l.custom_minimum_size = Vector2(600, 0)
	return l


## A paper slip pinned to the page: theirs on the left with a wax-coloured edge, yours on the right in rose.
func _slip(who: String, text: String, mine: bool) -> Control:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(600, 0)
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	var col: Color = C_ROSE if mine else person_color(who)
	sb.bg_color = C_ROSE.lerp(C_SLIP, 0.82) if mine else C_SLIP
	sb.set_corner_radius_all(4)
	sb.border_color = col
	if mine:
		sb.border_width_right = 5
	else:
		sb.border_width_left = 5
	sb.shadow_color = Color(0, 0, 0, 0.08)
	sb.shadow_size = 3
	sb.shadow_offset = Vector2(1, 2)
	sb.content_margin_left = 14; sb.content_margin_right = 14
	sb.content_margin_top = 6; sb.content_margin_bottom = 8
	pc.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	pc.add_child(v)
	if not mine:
		v.add_child(_label(person_name(who).to_upper(), 12, f_title, col.darkened(0.35)))
	var body := _label(text, 21, f_hand, C_INK)
	body.custom_minimum_size = Vector2(440, 0)
	v.add_child(body)
	if mine:
		var sp := Control.new()
		sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(sp)
		row.add_child(pc)
	else:
		row.add_child(pc)
	return row


func _reply_chip(t: String, i: int, k: int) -> Control:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(600, 0)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sp)
	var b := _button(t, _reply.bind(i, k))
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size = Vector2(minf(460.0, f_body.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, _fs(15)).x + 40.0), 0)
	row.add_child(b)
	return row


## Public so tests can drive it.
func _reply(i: int, k: int) -> void:
	reply(save, i, k)
	_build_rows()
	_build_conv()


func _finish() -> void:
	if _done:
		return
	_done = true
	finished.emit()


## A conversation in the list: a wax seal in their colour on the left, and a lantern dot while something's unread.
class RowBtn extends Button:
	var who := ""
	var col := Color.WHITE
	var unread := 0
	var on := false
	var glow := 0.0
	var font_hand: Font

	func _draw() -> void:
		var c := Vector2(22, size.y / 2.0)
		draw_circle(c, 12.0, col.darkened(0.15))
		draw_circle(c, 9.0, col)
		draw_arc(c, 9.0, 0.0, TAU, 20, col.darkened(0.35), 1.5)
		if unread > 0:
			var p := Vector2(size.x - 16, 14)
			var a := 0.55 + 0.35 * sin(glow * TAU)
			draw_circle(p, 9.0, Color(C_GOLD, a * 0.35))
			draw_circle(p, 5.0, Color(C_GOLD, 0.95))
