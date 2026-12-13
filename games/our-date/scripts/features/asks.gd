extends RefCounted
## They ask about you: now and then, on a date, your date asks a small question about you (your favourite sound,
## your worst haircut, what you'd name a boat). Three answers, no wrong one, no hearts. The answer goes on your guest
## card (Profile answers, key "ask_<id>_<key>"), and weeks later (REMEMBER_AFTER evenings or more) the SAME person
## brings it up again in their own voice. Words: scripts/features/asks_data.gd. Wiring: DECISIONS.md "v1.5 closeness".
##
##   Asks.question(save, id, evening) -> {} or {key, text, mood, options: [[opt_id, label, reply, echo] x3]}   pure
##   Asks.steps(save, id, evening) -> Array      the question as main's steps (an "s" line and a "c" choice), marks it
##                                               posed; [] when nobody should ask tonight
##   Asks.answer(save, id, key, option) -> bool  store the answer (Profile.set_answer, then the guest card's answers)
##   Asks.remember_steps(save, id) -> Array      at most one ["s", mood, text] remember-line, marked as said
##   Asks.profile_key(id, key) -> String         "ask_<id>_<key>"
##
## Each choice carries {"ask": key, "opt": id, "feel": "tap"} as its 4th element; main's _choose passes it to answer().
## When: on a date evening (main decides which), only after the first evening with them (route step 1+), at most once
## every ASK_GAP evenings per person, never on an evening they already brought an old answer back. The next question is
## the first unanswered one in data order. A question you leave unanswered (left the date) comes back later.
## Save key "asks" = {posed: {id: "leave:evening"}, at: {"id:key": "leave:evening"}, said: ["id:key"], said_on: "leave:evening"}.
## No clock, no randomness.

const AD := preload("res://scripts/features/asks_data.gd")
const Profile := preload("res://scripts/features/profile.gd")

const KEY := "asks"
const ASK_GAP := 3            # evenings between two questions from the same person
const REMEMBER_AFTER := 6     # evenings between your answer and them bringing it up again
const MIN_STEP := 1           # their route step before the first question (not on the very first date)


static func ids() -> Array:
	return AD.QUESTIONS.keys()


static func all(id: String) -> Array:
	return AD.QUESTIONS.get(id, [])


static func profile_key(id: String, key: String) -> String:
	return "ask_%s_%s" % [id, key]


static func _state(save: Dictionary) -> Dictionary:
	var st = save.get(KEY)
	if not (st is Dictionary):
		st = {}
		save[KEY] = st
	for k in ["posed", "at"]:
		if not (st.get(k) is Dictionary):
			st[k] = {}
	if not (st.get("said") is Array):
		st["said"] = []
	return st


static func _peek(save: Dictionary, k: String, empty):
	var st = save.get(KEY)
	if st is Dictionary and typeof(st.get(k)) == typeof(empty):
		return st[k]
	return empty


static func _stamp(save: Dictionary, evening: int) -> String:
	return "%d:%d" % [int(save.get("leaves", 1)), evening]


## Evenings between a stored stamp and now; a stamp from an earlier shore leave counts as long ago.
static func _since(save: Dictionary, stamp: String, evening: int) -> int:
	var parts := stamp.split(":")
	if parts.size() != 2:
		return 9999
	if int(parts[0]) != int(save.get("leaves", 1)):
		return 9999
	return evening - int(parts[1])


static func _entry(id: String, key: String) -> Array:
	for q in all(id):
		if q[0] == key:
			return q
	return []


## The stored answer id for this person's question ("" when unanswered).
static func answer_of(save: Dictionary, id: String, key: String) -> String:
	return Profile.answer(save, profile_key(id, key))


static func answered(save: Dictionary, id: String) -> int:
	var n := 0
	for q in all(id):
		if answer_of(save, id, q[0]) != "":
			n += 1
	return n


## The question this person would ask tonight, or {}. Pure: nothing is marked.
static func question(save: Dictionary, id: String, evening: int) -> Dictionary:
	if not AD.QUESTIONS.has(id):
		return {}
	if int((save.get("step", {}) as Dictionary).get(id, 0)) < MIN_STEP:
		return {}
	var posed: Dictionary = _peek(save, "posed", {})
	if posed.has(id) and _since(save, str(posed[id]), evening) < ASK_GAP:
		return {}
	if _said_today_by(save, id, evening):
		return {}   # they already brought an old answer back tonight
	for q in all(id):
		if answer_of(save, id, q[0]) == "":
			var opts: Array = []
			for o in q[3]:
				opts.append((o as Array).duplicate())
			return {"key": q[0], "text": q[2], "mood": q[1], "options": opts}
	return {}


static func _said_today_by(save: Dictionary, id: String, evening: int) -> bool:
	return str(_peek(save, "said_by", "")) == id and str(_peek(save, "said_on", "")) == _stamp(save, evening)


## The question as steps for main's queue, marked as posed tonight. [] when nobody asks.
static func steps(save: Dictionary, id: String, evening: int) -> Array:
	var q := question(save, id, evening)
	if q.is_empty():
		return []
	_state(save).posed[id] = _stamp(save, evening)
	var choices: Array = []
	for o in q.options:
		choices.append([o[1], 0, [["s", "bright", o[2]]], {"ask": q.key, "opt": o[0], "feel": "tap"}])
	return [["s", q.mood, q.text], ["c", choices]]


## Store the answer the player picked. The evening it was given is kept so the remember-line waits its turn.
static func answer(save: Dictionary, id: String, key: String, option: String) -> bool:
	var q := _entry(id, key)
	if q.is_empty():
		return false
	var ok := false
	for o in q[3]:
		ok = ok or o[0] == option
	if not ok:
		return false
	var pk := profile_key(id, key)
	if not Profile.set_answer(save, pk, option):
		# The guest card only takes its own 40 questions; the asks live beside them in the same answers.
		Profile._state(save).a[pk] = option
	_state(save).at[id + ":" + key] = _stamp(save, int(save.get("evenings", 0)))
	return true


## The remember-lines that could play now for this person, in data order. Pure.
static func ready(save: Dictionary, id: String) -> Array:
	var out: Array = []
	var at: Dictionary = _peek(save, "at", {})
	var said: Array = _peek(save, "said", [])
	var ev := int(save.get("evenings", 0))
	for q in all(id):
		var tag: String = id + ":" + q[0]
		if not at.has(tag) or said.has(tag) or answer_of(save, id, q[0]) == "":
			continue
		if _since(save, str(at[tag]), ev) >= REMEMBER_AFTER:
			out.append(q)
	return out


## The line itself, filled in: their own words with your answer and your name and pronouns.
static func remember_text(save: Dictionary, id: String, key: String) -> String:
	var q := _entry(id, key)
	if q.is_empty():
		return ""
	var echo := ""
	for o in q[3]:
		if o[0] == answer_of(save, id, key):
			echo = o[3]
	return Profile.fill(save, str(q[5]).replace("{a}", echo))


## At most one remember-line for this person, marked as said. [] when none is due.
static func remember_steps(save: Dictionary, id: String) -> Array:
	var r := ready(save, id)
	if r.is_empty():
		return []
	var q: Array = r[0]
	var st := _state(save)
	(st.said as Array).append(id + ":" + q[0])
	st["said_on"] = _stamp(save, int(save.get("evenings", 0)))
	st["said_by"] = id
	return [["s", q[4], remember_text(save, id, q[0]), {"remembered": true}]]   # Q4: the pen mark
