extends RefCounted
## Rules and save for Our Place. No real clock anywhere: an evening is a turn the player ends.

const Data := preload("res://scripts/place/data.gd")
const SaveIO := preload("res://scripts/save_io.gd")

const SAVE_PATH := "user://our_place.json"
const SITS_PER_EVENING := 3
const AFTERNOON_VISITS := 2         # one game (Nero 10 Dec 18:58): two crew visits each afternoon of the dating days
const BARLEY_PER_EVENING := 4
const BARLEY_PER_SIT := 2
const BARLEY_NEW_ANSWER := 1

var player_name := "Passenger"
var evening := 1
var sits_left := SITS_PER_EVENING
var sat_with: Array = []            # crew ids already visited this evening
var warmth := {}                    # id -> int, only ever goes up
var talks_done := {}                # id -> number of story talks finished (0..4), 5 = finale done
var answers := {}                   # qid -> {tag, text, echo, to}
var asked := {}                     # id -> [qid] they've already asked
var heard := {}                     # id -> [gossip line ids] so the same gossip is told once
var keepsakes: Array = []           # earned keepsake ids, in order
var placed := {}                    # gacha item id -> true when shown in Our Place
var barley_total := 0
var evening_log: Array = []         # this evening: [{id, kind, warmth}]
var gacha_state := {}
var intro_seen := false
var guide_seen := false
var gathered := false
var liked := {}                   # listen style you found each person loves
var asked_them := {}              # ask-them topics each person has answered
var chatter_i := {}               # next chatter line per person
var duos_seen: Array = []           # duo scenes already shown (JJ-only)
var sits_max := SITS_PER_EVENING
var host = null                     # one game: the dating save this crew state lives in (save["crew"]), else null


func _init() -> void:
	for id in Data.CREW_ORDER:
		warmth[id] = 0
		talks_done[id] = 0
		asked[id] = []
		heard[id] = []


# --- Where people are ---------------------------------------------------------

func room_of(id: String) -> String:
	var s: Array = Data.SCHEDULE[id]
	return s[(evening - 1) % s.size()]


func people_in(room: String) -> Array:
	var out := []
	for id in Data.CREW_ORDER:
		if room_of(id) == room:
			out.append(id)
	return out


# --- Bonds -----------------------------------------------------------------------

func lanterns(id: String) -> int:
	## Lanterns lit = story talks finished, plus one for the last visit. Never goes down.
	return mini(talks_done[id], Data.LANTERNS)


func next_kind(id: String) -> String:
	## "story", "finale", "small" (no talk open yet) or "done" (finale seen; small talk forever).
	var n: int = talks_done[id]
	if n < 4:
		return "story" if warmth[id] >= Data.THRESHOLDS[n] else "small"
	if n == 4:
		return "finale" if warmth[id] >= Data.THRESHOLDS[4] else "small"
	return "small"


func warmth_to_next(id: String) -> int:
	var n: int = talks_done[id]
	if n > 4:
		return 0
	return maxi(0, Data.THRESHOLDS[n] - warmth[id])


func pick_question(id: String) -> String:
	## Prefer a question nobody's answered yet, then one this person hasn't asked.
	for q in Data.QUESTION_ORDER:
		if not answers.has(q) and not asked[id].has(q):
			return q
	for q in Data.QUESTION_ORDER:
		if not asked[id].has(q):
			return q
	return Data.QUESTION_ORDER[(evening + Data.CREW_ORDER.find(id)) % Data.QUESTION_ORDER.size()]


func answer(id: String, qid: String, idx: int) -> Dictionary:
	var a: Array = Data.QUESTIONS[qid].a[idx]
	var tag: String = a[0]
	var is_new := not answers.has(qid)
	answers[qid] = {"tag": tag, "text": a[1], "echo": a[2], "to": id}
	if not asked[id].has(qid):
		asked[id].append(qid)
	var w: int = Data.CREW[id].taste[tag]
	add_warmth(id, w)
	var line: String = Data.CREW[id].react[tag]
	if asked[id].size() % 2 == 0 and Data.REACT2.has(id):
		line = Data.REACT2[id][tag]
	return {"warmth": w, "line": line, "new": is_new, "mood": _mood(w)}


func listen(id: String, style: String) -> int:
	var w: int = Data.CREW[id].listen[style]
	add_warmth(id, w)
	var best: int = 0
	for k in Data.CREW[id].listen:
		best = maxi(best, int(Data.CREW[id].listen[k]))
	if w == best:
		liked[id] = style
	return w


func add_warmth(id: String, w: int) -> void:
	warmth[id] += maxi(0, w)


func _mood(w: int) -> String:
	return "happy" if w >= 3 else ("neutral" if w == 2 else "shy")


func recall_line(id: String) -> String:
	## Something you told THIS person before, or "" if nothing.
	var mine := []
	for q in answers:
		if answers[q].to == id:
			mine.append(q)
	if mine.is_empty():
		return ""
	var q: String = mine[(evening + talks_done[id]) % mine.size()]
	return Data.CREW[id].recall % answers[q].echo


func gossip_line(id: String) -> String:
	## Something you told SOMEONE ELSE, passed along once per pair of (listener, answer).
	for q in Data.QUESTION_ORDER:
		if answers.has(q) and answers[q].to != id and not heard[id].has(q):
			heard[id].append(q)
			var teller: String = answers[q].to
			return Data.CREW[teller].gossip % answers[q].echo
	return ""


## One thing for this person to toast: something told to them, else anything the crew know.
func toast_echo(id: String) -> String:
	var mine := []
	var any := []
	for q in Data.QUESTION_ORDER:
		if answers.has(q) and q != "fear":  # nobody raises a cup to a fear
			any.append(answers[q].echo)
			if answers[q].to == id:
				mine.append(answers[q].echo)
	var i: int = Data.CREW_ORDER.find(id)
	if not mine.is_empty():
		return mine[i % mine.size()]
	if not any.is_empty():
		return any[i % any.size()]
	return Data.TOAST_FALLBACK


func finish_story(id: String) -> void:
	talks_done[id] += 1


func finish_finale(id: String) -> void:
	talks_done[id] = 5
	var k: String = Data.CREW[id].keepsake.id
	if not keepsakes.has(k):
		keepsakes.append(k)


## The duo scene for the two people in a room, if there is one they haven't shown you yet.
func duo_key(room: String) -> String:
	var ppl: Array = people_in(room)
	if ppl.size() != 2:
		return ""
	var k := "%s+%s" % [ppl[0], ppl[1]]
	if not Data.DUOS.has(k) or duos_seen.has(k):
		return ""
	return k


## Sitting with both: one seat, a little warmth each, and both can still be sat with alone.
func sit_duo(k: String) -> void:
	duos_seen.append(k)
	sits_left -= 1
	evening_log.append({"duo": true})
	for id in k.split("+"):
		add_warmth(id, Data.SMALL_TALK_WARMTH + 1)


## Topics you haven't asked this person yet (at most three offered at a time).
func ask_topics(id: String) -> Array:
	var done: Array = asked_them.get(id, [])
	var out := []
	for t in Data.ASK_ORDER:
		if not done.has(t) and Data.ASK_ANSWERS.get(id, {}).has(t):
			out.append(t)
	return out.slice(0, 3)


func ask_them(id: String, topic: String) -> Array:
	var done: Array = asked_them.get(id, [])
	if not done.has(topic):
		done.append(topic)
		add_warmth(id, 1)
	asked_them[id] = done
	return Data.ASK_ANSWERS[id][topic]


## The next little thing this person mentions on an ordinary visit.
func next_chatter(id: String) -> Array:
	var lines: Array = Data.CHATTER.get(id, [])
	if lines.is_empty():
		return []
	var i: int = int(chatter_i.get(id, 0))
	chatter_i[id] = i + 1
	return lines[i % lines.size()]


func sit(id: String) -> void:
	sat_with.append(id)
	sits_left -= 1


func end_evening() -> int:
	## Barley for a finished evening: per play, never per day or streak.
	var b := BARLEY_PER_EVENING + BARLEY_PER_SIT * sat_with.size()
	for e in evening_log:
		if e.get("new_answer", false):
			b += BARLEY_NEW_ANSWER
		if e.get("duo", false):
			b += BARLEY_PER_SIT
	barley_total += b
	evening += 1
	sits_left = sits_max
	sat_with = []
	evening_log = []
	return b


func all_finales() -> bool:
	for id in Data.CREW_ORDER:
		if talks_done[id] < 5:
			return false
	return true


# --- Save ------------------------------------------------------------------------

func to_dict() -> Dictionary:
	return {"v": 1, "player_name": player_name, "evening": evening, "sits_left": sits_left, "sat_with": sat_with,
		"warmth": warmth, "talks_done": talks_done, "answers": answers, "asked": asked, "heard": heard,
		"keepsakes": keepsakes, "placed": placed, "barley_total": barley_total, "evening_log": evening_log,
		"gacha": gacha_state, "intro_seen": intro_seen, "guide_seen": guide_seen, "gathered": gathered, "duos_seen": duos_seen, "chatter_i": chatter_i, "asked_them": asked_them, "liked": liked}


func from_dict(d: Dictionary) -> void:
	player_name = d.get("player_name", player_name)
	evening = int(d.get("evening", 1))
	sits_left = int(d.get("sits_left", SITS_PER_EVENING))
	sat_with = d.get("sat_with", [])
	for id in Data.CREW_ORDER:
		warmth[id] = int(d.get("warmth", {}).get(id, 0))
		talks_done[id] = int(d.get("talks_done", {}).get(id, 0))
		asked[id] = d.get("asked", {}).get(id, [])
		heard[id] = d.get("heard", {}).get(id, [])
	answers = d.get("answers", {})
	keepsakes = d.get("keepsakes", [])
	placed = d.get("placed", {})
	barley_total = int(d.get("barley_total", 0))
	evening_log = d.get("evening_log", [])
	gacha_state = d.get("gacha", {})
	intro_seen = d.get("intro_seen", false)
	guide_seen = d.get("guide_seen", false)
	gathered = d.get("gathered", false)
	duos_seen = d.get("duos_seen", [])
	chatter_i = d.get("chatter_i", {})
	asked_them = d.get("asked_them", {})
	liked = d.get("liked", {})


## One game: keep this crew state inside the dating save. The first time, an old Evenings-with-the-crew save
## (our_place.json) is copied in once; the old file is left where it is.
func attach(dating_save: Dictionary) -> void:
	host = dating_save
	sits_max = AFTERNOON_VISITS
	var d = dating_save.get("crew")
	if typeof(d) != TYPE_DICTIONARY:
		d = SaveIO.read_json(SAVE_PATH)
		if typeof(d) == TYPE_DICTIONARY:
			dating_save["crew_imported"] = true
	if typeof(d) == TYPE_DICTIONARY:
		from_dict(d)
	player_name = str(dating_save.get("name", player_name))
	dating_save["crew"] = to_dict()


## A new afternoon on day `day`: the crew's schedule follows the dating day, and the visits refill.
## Returns false when this day's afternoon has already started (coming back to it keeps the visits used).
func start_afternoon(day: int) -> bool:
	if host != null and evening == day and int(host.get("crew_day", -1)) == day:
		return false
	evening = day
	sits_left = sits_max
	sat_with = []
	evening_log = []
	if host != null:
		host["crew_day"] = day
	return true


## The afternoon ends: Barley for it (the same rule as an evening), without moving the day on.
func end_afternoon() -> int:
	var day := evening
	var b := end_evening()
	evening = day
	sits_left = 0
	return b


func save() -> void:
	if host != null:
		host["crew"] = to_dict()   # the dating game writes it with its own save
		return
	var d := to_dict()
	d["save_version"] = SaveIO.VERSION
	SaveIO.write_json(SAVE_PATH, d)   # .tmp, then rename; the old save stays as .bak


func load_save() -> bool:
	var d = SaveIO.read_json(SAVE_PATH)   # falls back to the .bak if the save is broken
	if typeof(d) != TYPE_DICTIONARY:
		return false
	from_dict(d)
	return true


func wipe() -> void:
	SaveIO.wipe(SAVE_PATH)
