extends RefCounted
## Rules of one run of Contrary Walk. No drawing here, so the sim bot can play it headless.
## A day is a turn: it ends when Ned goes home. Nothing reads the real clock.

const S := preload("res://scripts/story.gd")

var day := 1
var pieces: Array = []          # piece ids in the order Ned noted them
var truths: Array = []          # truth ids in the order found
var said := {}                  # "who:index" -> true (lines already said)
var talked_today := {}          # who/spot -> true
var wrong_ties := 0
var tried := {}                 # "a|b" -> true (pairs already tried)
var ending := ""                # "", "tell", "pin" or "walk"
var reacted := {}               # "who:truth" -> true


func darkness() -> float:
	return float(truths.size()) / float(S.TRUTHS.size())


func knows(t: String) -> bool:
	return truths.has(t)


func spot_open(id: String) -> bool:
	for t in S.SPOTS[id].get("after", []):
		if not knows(t):
			return false
	return true


func _eligible(entry: Dictionary) -> bool:
	if day < int(entry.get("day", 1)):
		return false
	for t in entry.get("after", []):
		if not knows(t):
			return false
	return true


func _mood() -> int:
	return clampi(int(truths.size() / 2), 0, 2)


## What happens when Ned talks to a person or looks at a spot.
## Returns {say: [[speaker, text]...], piece: id or "", new: bool}
func meet(who: String) -> Dictionary:
	var pre: Array = []
	for t in truths:
		var r: Array = S.REACTIONS.get(who, {}).get(t, [])
		if not r.is_empty() and not reacted.has(who + ":" + t):
			reacted[who + ":" + t] = true
			pre += r
	var res := _meet(who)
	if not pre.is_empty():
		res.say = pre + res.say
	return res


func _meet(who: String) -> Dictionary:
	if who == "event":
		var key := "event:%d" % day
		if S.EVENTS.has(day) and not said.has(key):
			said[key] = true
			talked_today[who] = true
			var ev: Dictionary = S.EVENTS[day]
			var ep: String = ev.get("piece", "")
			if ep != "" and not pieces.has(ep):
				pieces.append(ep)
			return {"say": ev.say, "piece": ep, "new": true}
		return {"say": [["ned", "Nothing more to see. I looked twice."]], "piece": "", "new": false}
	var table: Dictionary = S.LINES if S.LINES.has(who) else S.SPOT_LINES
	var lines: Array = table.get(who, [])
	if not talked_today.has(who):
		for i in lines.size():
			var key := "%s:%d" % [who, i]
			if said.has(key) or not _eligible(lines[i]):
				continue
			said[key] = true
			talked_today[who] = true
			var p: String = lines[i].get("piece", "")
			if p != "" and not pieces.has(p):
				pieces.append(p)
			return {"say": lines[i].say, "piece": p, "new": true}
	talked_today[who] = true
	return {"say": _filler(who), "piece": "", "new": false}


func _filler(who: String) -> Array:
	if who == "hedge":
		return [["ned", "The hedge. Freshly dug earth under the chicken wire. Pudding was right."]]
	if who == "home":
		return [["ned", "Home."]]
	var pool: Dictionary = S.FILLERS if S.FILLERS.has(who) else S.SPOT_FILLERS
	var opts: Array = pool[who][_mood()]
	var line: String = opts[(day + said.size()) % opts.size()]
	return [[who if S.FILLERS.has(who) else "ned", line]]


## Has this person/spot got something new for Ned today? (Used for the little "!" mark.)
func has_new(who: String) -> bool:
	if talked_today.has(who):
		return false
	if who == "event":
		return S.EVENTS.has(day) and not said.has("event:%d" % day)
	var table: Dictionary = S.LINES if S.LINES.has(who) else S.SPOT_LINES
	var lines: Array = table.get(who, [])
	for i in lines.size():
		if not said.has("%s:%d" % [who, i]) and _eligible(lines[i]):
			return true
	return false


## Tie two pieces with red string. Returns the truth dictionary, or {} when they don't fit.
func tie(a: String, b: String) -> Dictionary:
	if a == b or not pieces.has(a) or not pieces.has(b):
		return {}
	var key := "|".join([a, b] if a < b else [b, a])
	for t in S.TRUTHS:
		if knows(t.id):
			continue
		for p in t.pairs:
			if (p[0] == a and p[1] == b) or (p[0] == b and p[1] == a):
				truths.append(t.id)
				return t
	if not tried.has(key):
		wrong_ties += 1
	tried[key] = true
	return {}


## A gentle nudge: names a pair Ned already holds that ties, or says what to look for.
func hint() -> String:
	for t in S.TRUTHS:
		if knows(t.id):
			continue
		for p in t.pairs:
			if pieces.has(p[0]) and pieces.has(p[1]):
				return "Something in what %s said... and what %s said." % [S.PIECES[p[0]].who, S.PIECES[p[1]].who]
	if truths.size() == S.TRUTHS.size():
		return "I know enough. No. 9's back hedge."
	return "Nothing ties yet. Tomorrow's walk, then. Talk to everyone; read the board; look at No. 9."


## True when Ned holds two pieces that tie into a truth he hasn't found yet.
func can_tie() -> bool:
	for t in S.TRUTHS:
		if knows(t.id):
			continue
		for p in t.pairs:
			if pieces.has(p[0]) and pieces.has(p[1]):
				return true
	return false


func all_known() -> bool:
	return truths.size() == S.TRUTHS.size()


func end_day() -> void:
	day += 1
	talked_today.clear()


func pebbles_earned() -> Dictionary:
	var n := 12 + 3 * truths.size()
	var why := ["12 for the walk", "%d for %d truths" % [3 * truths.size(), truths.size()]]
	if ending == "tell" or ending == "pin":
		n += 6
		why.append("6 for speaking up")
	var quick := clampi(14 - day, 0, 6)
	if quick > 0:
		n += quick
		why.append("%d for %d days" % [quick, day])
	return {"amount": n, "why": ", ".join(why)}


func to_dict() -> Dictionary:
	return {"day": day, "pieces": pieces, "truths": truths, "said": said.keys(), "today": talked_today.keys(),
		"wrong": wrong_ties, "tried": tried.keys(), "ending": ending, "reacted": reacted.keys()}


func from_dict(d: Dictionary) -> void:
	day = int(d.get("day", 1))
	pieces = Array(d.get("pieces", []))
	truths = Array(d.get("truths", []))
	said = {}
	for k in d.get("said", []):
		said[k] = true
	talked_today = {}
	for k in d.get("today", []):
		talked_today[k] = true
	wrong_ties = int(d.get("wrong", 0))
	tried = {}
	for k in d.get("tried", []):
		tried[k] = true
	ending = str(d.get("ending", ""))
	reacted = {}
	for k in d.get("reacted", []):
		reacted[k] = true
