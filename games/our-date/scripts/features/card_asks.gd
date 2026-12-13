extends RefCounted
## Q4 (Nero, 13 Dec 18:06, option A): the guest card opens as six questions; the five ask the rest of it on dates,
## in their own words (card_asks_data.gd). Your pick is stored as your guest-card answer (Profile.set_answer), so the
## card in the Ship's Log fills in and the personal lines that read it pick it up later.
## Rules, like asks.gd: no hearts, no wrong answer, nothing lost by leaving a question unanswered (it comes round again).
## At most one question an evening (asks.gd goes first), every GAP evenings per person, from her second date.
##
##   CardAsks.steps(save, id, evening) -> Array   [] or her question and the card's answers as a choice
##   CardAsks.answer(save, key, option) -> bool   store it on the guest card
## Save key "card_asks" = {posed: {id: "leave:evening"}, n: {id: answers given}}. No clock: evenings only.

const CD := preload("res://scripts/features/card_asks_data.gd")
const Profile := preload("res://scripts/features/profile.gd")

const KEY := "card_asks"
const GAP := 2          # evenings between two card questions from the same person
const MIN_STEP := 1     # not on the very first date


static func _state(save: Dictionary) -> Dictionary:
	var st = save.get(KEY)
	if not (st is Dictionary):
		st = {}
		save[KEY] = st
	for k in ["posed", "n"]:
		if not (st.get(k) is Dictionary):
			st[k] = {}
	return st


static func _since(save: Dictionary, stamp: String, evening: int) -> int:
	var parts := stamp.split(":")
	if parts.size() != 2 or int(parts[0]) != int(save.get("leaves", 1)):
		return 9999
	return evening - int(parts[1])


## The next card question she would ask tonight, {} when none. Pure.
static func question(save: Dictionary, id: String, evening: int) -> Dictionary:
	if not CD.ASKS.has(id):
		return {}
	if int((save.get("step", {}) as Dictionary).get(id, 0)) < MIN_STEP:
		return {}
	var st = save.get(KEY)
	if st is Dictionary and st.get("posed") is Dictionary and st.posed.has(id) and _since(save, str(st.posed[id]), evening) < GAP:
		return {}
	var mine: Dictionary = CD.ASKS[id]
	for key in mine:
		if Profile.answer(save, key) == "" and not Profile.question(key).is_empty():
			return {"key": key, "mood": mine[key][0], "text": mine[key][1]}
	return {}


## Tonight a card question goes before her own "about you" question (asks.gd): when both could be asked, the one
## asked longer ago goes first, and a card question first of all. Pure.
static func goes_first(save: Dictionary, id: String, evening: int) -> bool:
	if question(save, id, evening).is_empty():
		return false
	var mine = save.get(KEY)
	var theirs = save.get("asks")
	var my_last := 9999
	if mine is Dictionary and mine.get("posed") is Dictionary and mine.posed.has(id):
		my_last = _since(save, str(mine.posed[id]), evening)
	var their_last := 9999
	if theirs is Dictionary and theirs.get("posed") is Dictionary and theirs.posed.has(id):
		their_last = _since(save, str(theirs.posed[id]), evening)
	return my_last >= their_last


static func steps(save: Dictionary, id: String, evening: int) -> Array:
	var q := question(save, id, evening)
	if q.is_empty():
		return []
	var st := _state(save)
	st.posed[id] = "%d:%d" % [int(save.get("leaves", 1)), evening]
	var replies: Array = CD.REPLIES[id]
	var reply := String(replies[int(st.n.get(id, 0)) % replies.size()])
	var choices: Array = []
	for o in Profile.question(String(q.key)).a:
		choices.append([o[1], 0, [["s", "bright", reply]], {"card": q.key, "opt": o[0], "feel": "tap"}])
	return [["s", q.mood, q.text], ["c", choices]]


static func answer(save: Dictionary, id: String, key: String, option: String) -> bool:
	if not Profile.set_answer(save, key, option):
		return false
	var st := _state(save)
	st.n[id] = int(st.n.get(id, 0)) + 1
	return true
