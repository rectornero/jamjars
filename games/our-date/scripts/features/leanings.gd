extends RefCounted
## Your guest card steers the evenings (next work after Q4; built 21 Dec). The answers on your card, whether you gave
## them at check-in or to one of the girls on a date (card_asks.gd), now change what happens, not only what is said:
##
##   Places: the answers point at places ("you'd be the one rowing" -> the dock and the pier). The open place they
##     point at most (two answers or more) is "your sort of place": her board marks it (Leanings.mark_mode), a date
##     there grows closeness a little more (CLOSE_BONUS, never hearts), and the first time this leave she says why
##     she thought of you there.
##   Finds: on the way back you are a little likelier to find the kind of thing you said you keep (gifts.gd).
##   Flirting: how she flirts follows your "tease", "compliment" and "touch" answers: one line every FLIRT_GAP
##     evenings, each once a leave. Touch, and the closer tease lines, only after your first kiss.
##   Her gift: once a leave, after you've given her GIVE_AFTER things and kissed, she gives you something back, in
##     the shape your "gift" answer asked for (handmade, food, a note, a thing with a story).
## Same studio rules as asks.gd: no wrong answer, nothing lost, nothing on a clock, no randomness. Her lines carry the
## pink-pen "she remembered" mark ({"remembered": true}). Words: leanings_data.gd.
##
## API (wiring: main._start_date, warm.hub_ctx, hub.gd, gifts.find_after; DECISIONS.md "21 Dec: the card steers"):
##   Leanings.open_places(save) -> Array          tonight's place ids in board order
##   Leanings.yours(save, pids := []) -> String   your sort of place among pids (default: open places), "" if none
##   Leanings.why(save, pid) -> String            the clause after "You said " for that place, "" if none
##   Leanings.hello(save, id) -> String           board mode B: her suggestion, "" if none
##   Leanings.place_steps(save, id, pid) -> Array on a date: closeness bonus + her line the first time (writes save)
##   Leanings.steps(save, id, evening) -> Array   on a date: her gift back, else a flirt line, else [] (writes save)
##   Leanings.prefer(save, items) -> Array        the items among `items` your answers lean to (finds)
## Save key "leanings" = {leave, said: {id: [pid]}, flirt: {id: [line keys]}, last: {id: evening}, gave: {id: kind}}.

const LD := preload("res://scripts/features/leanings_data.gd")
const Profile := preload("res://scripts/features/profile.gd")
const Stages := preload("res://scripts/features/stages.gd")
const Resort := preload("res://scripts/features/resort.gd")
const D := preload("res://scripts/data.gd")
const N := preload("res://scripts/needs.gd")

const KEY := "leanings"
const MIN_SCORE := 2        # answers that must point at a place before it is "yours"
const CLOSE_BONUS := 3      # closeness on top of the date's own, at your sort of place
const FLIRT_GAP := 2        # evenings between two flirt lines from the same person
const FLIRT_FROM := 1       # not on the very first date
const GIVE_AFTER := 2       # things you've given her before she gives one back
const SHORE_IDS := ["seaside", "springs"]   # scripts/warm/shore.gd IDS (not preloaded: it is a UI-side script)
const DIMS := ["tease", "compliment", "touch"]

## How her board shows your sort of place. "A" a pink pen star on its postcard (recommended), "B" she suggests it
## when you come in, "" (C) nothing on the board: you find out when you get there. The date itself is the same in all.
static var mark_mode := "A"


static func _state(save: Dictionary) -> Dictionary:
	var st = save.get(KEY)
	if not (st is Dictionary):
		st = {}
		save[KEY] = st
	var leave := int(save.get("leaves", 1))
	if int(st.get("leave", -1)) != leave:   # a new shore leave: everything can come round again
		st.clear()
		st["leave"] = leave
	for k in ["said", "flirt", "last", "gave"]:
		if not (st.get(k) is Dictionary):
			st[k] = {}
	return st


# --- Places ----------------------------------------------------------------------

static func open_places(save: Dictionary) -> Array:
	return D.PLACE_ORDER + SHORE_IDS + Resort.open_places(save)


## {pid: score} from your answers. Pure.
static func scores(save: Dictionary) -> Dictionary:
	var out := {}
	for e in LD.PLACES:
		if Profile.answer(save, String(e[0])) == String(e[1]):
			for pid in e[2]:
				out[pid] = int(out.get(pid, 0)) + 1
	return out


static func yours(save: Dictionary, pids: Array = []) -> String:
	if pids.is_empty():
		pids = open_places(save)
	var sc := scores(save)
	var best := ""
	var top := MIN_SCORE - 1
	for pid in pids:   # ties go to the first on her board
		if int(sc.get(pid, 0)) > top:
			top = int(sc.get(pid, 0))
			best = String(pid)
	return best


static func why(save: Dictionary, pid: String) -> String:
	for e in LD.PLACES:
		if (e[2] as Array).has(pid) and Profile.answer(save, String(e[0])) == String(e[1]):
			return String(e[3])
	return ""


static func hello(save: Dictionary, id: String, place_name := "") -> String:
	var pid := yours(save)
	if pid == "" or not LD.HELLO.has(id):
		return ""
	var nm := place_name if place_name != "" else _place_name(pid)
	var line := String(LD.HELLO[id])
	if not line.begins_with("{place}") and nm.begins_with("The "):   # mid-sentence: "May I suggest the Night Pier?"
		nm = "t" + nm.substr(1)
	return Profile.fill(save, line.replace("{place}", nm).replace("{why}", why(save, pid)))


static func _place_name(pid: String) -> String:
	if D.PLACES.has(pid):
		return String(D.PLACES[pid].name)
	if Resort.is_resort(pid):
		return String(Resort.place(pid).name)
	return {"seaside": "your corner of the shore", "springs": "the hot spring"}.get(pid, pid)


static func place_steps(save: Dictionary, id: String, pid: String) -> Array:
	if pid == "" or pid != yours(save):
		return []
	N.nudge(save, id, "closeness", CLOSE_BONUS)
	var st := _state(save)
	var said: Array = st.said.get(id, [])
	if said.has(pid) or not LD.SAY.has(id):
		return []
	said.append(pid)
	st.said[id] = said
	var w := why(save, pid)
	var say: Array = LD.SAY[id]
	return [["s", String(say[0]), Profile.fill(save, String(say[1]).replace("{why}", w)), {"remembered": true}]]


# --- Finds -----------------------------------------------------------------------

static func prefer(save: Dictionary, items: Array) -> Array:
	var want := {}
	for key in LD.FINDS:
		var a := Profile.answer(save, String(key))
		for it in (LD.FINDS[key] as Dictionary).get(a, []):
			want[it] = true
	var out: Array = []
	for it in items:
		if want.has(it):
			out.append(it)
	return out


# --- Her gift back and her flirting -------------------------------------------------

static func _given(save: Dictionary, id: String) -> int:
	var g = save.get("gift_given")
	if g is Dictionary and g.get(id) is Array:
		return (g[id] as Array).size()
	return 0


## Her gift tonight, [] if not due. Pure.
static func gift_due(save: Dictionary, id: String) -> bool:
	if not LD.GIVE.has(id) or Stages.stage(save, id) == "strangers" or _given(save, id) < GIVE_AFTER:
		return false
	var kind := Profile.answer(save, "gift")
	if not (LD.GIVE[id] as Dictionary).has(kind):
		return false
	var st = save.get(KEY)
	return not (st is Dictionary and int(st.get("leave", -1)) == int(save.get("leaves", 1)) and st.get("gave") is Dictionary and st.gave.has(id))


## The flirt line she'd say tonight: {key, steps} or {}. Pure.
static func flirt(save: Dictionary, id: String, evening: int) -> Dictionary:
	if not LD.FLIRT.has(id) or int((save.get("step", {}) as Dictionary).get(id, 0)) < FLIRT_FROM:
		return {}
	var played: Array = []
	var st = save.get(KEY)
	if st is Dictionary and int(st.get("leave", -1)) == int(save.get("leaves", 1)):
		if st.get("last") is Dictionary and st.last.has(id) and evening - int(st.last[id]) < FLIRT_GAP:
			return {}
		if st.get("flirt") is Dictionary:
			played = st.flirt.get(id, [])
	var close := Stages.stage(save, id) != "strangers"
	var mine: Dictionary = LD.FLIRT[id]
	var start := played.size() % DIMS.size()
	for i in DIMS.size():
		var dim: String = DIMS[(start + i) % DIMS.size()]
		var a := Profile.answer(save, dim)
		var d: Dictionary = mine.get(dim, {})
		if a == "" or not d.has(a):
			continue
		var lk := "%s:%s" % [dim, a]
		var e = d[a]
		if dim == "tease":
			lk += ":close" if close else ":early"
			e = (e as Dictionary).get("close" if close else "early", [])
		if played.has(lk) or (dim == "touch" and not close):
			continue
		var steps: Array = []
		if dim == "touch":
			steps.append(["n", Profile.fill(save, String(e[0]))])
			steps.append(["s", String(e[1]), Profile.fill(save, String(e[2])), {"remembered": true}])
		else:
			steps.append(["s", String(e[0]), Profile.fill(save, String(e[1])), {"remembered": true}])
		return {"key": lk, "steps": steps}
	return {}


static func steps(save: Dictionary, id: String, evening: int) -> Array:
	if gift_due(save, id):
		var st := _state(save)
		var kind := Profile.answer(save, "gift")
		st.gave[id] = kind
		st.last[id] = evening   # her gift is tonight's moment; the next flirt line waits its turn
		var g: Array = LD.GIVE[id][kind]
		return [["n", Profile.fill(save, String(g[0]))], ["s", String(g[1]), Profile.fill(save, String(g[2])), {"remembered": true}]]
	var f := flirt(save, id, evening)
	if f.is_empty():
		return []
	var st2 := _state(save)
	var played: Array = st2.flirt.get(id, [])
	played.append(f.key)
	st2.flirt[id] = played
	st2.last[id] = evening
	return f.steps
