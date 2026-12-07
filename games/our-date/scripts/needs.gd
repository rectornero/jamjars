extends RefCounted
## Our Place: needs, opportunities and the ten-night story. Each dateable adult has needs (0..100):
## three shared threads (Rest, Closeness, Intimacy) and two of their own life (NEEDS in scripts/extra/<id>.gd).
## One evening = one activity with one person; everyone else drifts a little (turns, never the real clock).
## OPPORTUNITIES REFILL (Nero 17:27): when the three conditions (Rest, Closeness, Their life) are all met at the end of an
## evening, you earn one opportunity for a night together (hold at most one). A night spends it and drains their rest and
## their own life, so you look after them again before the next. Each opportunity opens its own special conversation;
## the 10th leads to the story's ending, chosen by the need you focused on most (rest, closeness, their life or intimacy).

const D := preload("res://scripts/data.gd")

const START := 55
const START_INTIMACY := 10
const NIGHT_HEARTS := 8          # bond (hearts) needed with Closeness before the first opportunity
const GATE_REST := 50
const GATE_CLOSE := 60
const GATE_OWN := 45             # each of their two own needs
const NIGHT_HEARTS_GAIN := 3
const STORY_NIGHTS := 10         # opportunities in a romance story before its ending

const INTIMACY := {"key": "intimacy", "label": "Intimacy", "shared": true,
	"blurb": "Nights together. It grows when you share one and fades a little when you don't."}

## What each activity does to the person you spend the evening with. "own" = both personal needs.
const EFFECTS := {
	"date": {"closeness": 20, "rest": -6},
	"game": {"closeness": 12, "rest": -4},
	"help": {"own": 30, "closeness": 6},
	"rest": {"rest": 35, "closeness": 6},
	"night": {"intimacy": 25, "closeness": 10, "rest": -40, "own": -40},
	"declined": {"closeness": 5},
}
## Drift for everyone else per evening.
const DRIFT := {"rest": -5, "closeness": -4, "own": -7, "intimacy": -3}
## Which need an activity counts toward for the story's ending (nights count half: they are the arc itself).
const FOCUS := {"date": ["closeness", 1.0], "game": ["closeness", 1.0], "help": ["own", 1.0], "rest": ["rest", 1.0], "night": ["intimacy", 0.5]}


static func defs(id: String) -> Array:
	var out: Array = (D.EXTRA[id].NEEDS as Array).duplicate()
	out.append(INTIMACY)
	return out


static func own_keys(id: String) -> Array:
	var out: Array = []
	for n in defs(id):
		if not n.shared:
			out.append(n.key)
	return out


static func get_needs(save: Dictionary, id: String) -> Dictionary:
	if not save.has("needs") or not (save.needs is Dictionary):
		save["needs"] = {}
	var nd: Dictionary = save.needs.get(id, {})
	for n in defs(id):
		if not nd.has(n.key):
			nd[n.key] = START_INTIMACY if n.key == "intimacy" else START
	save.needs[id] = nd
	return nd


static func _apply(save: Dictionary, id: String, fx: Dictionary) -> void:
	var nd := get_needs(save, id)
	for k in fx:
		var keys: Array = own_keys(id) if k == "own" else [k]
		for kk in keys:
			nd[kk] = clampi(int(nd.get(kk, START)) + int(fx[k]), 0, 100)
	save.needs[id] = nd


static func _dict(save: Dictionary, key: String) -> Dictionary:
	if not save.has(key) or not (save[key] is Dictionary):
		save[key] = {}
	return save[key]


static func nights(save: Dictionary, id: String) -> int:
	return int(_dict(save, "nights").get(id, 0))


static func opps(save: Dictionary, id: String) -> int:
	return int(_dict(save, "opps").get(id, 0))


## The three conditions, as [label, met, hint] each.
static func conditions(id: String, save: Dictionary) -> Array:
	var nd := get_needs(save, id)
	var E = D.EXTRA[id]
	var h := int(save.hearts.get(id, 0))
	var rest_ok := int(nd.get("rest", START)) >= GATE_REST
	var close_ok := int(nd.get("closeness", START)) >= GATE_CLOSE and h >= NIGHT_HEARTS
	var own_ok := true
	var own_hint := ""
	for k in own_keys(id):
		if int(nd.get(k, START)) < GATE_OWN:
			own_ok = false
			own_hint = E.NOT_TONIGHT.get(k, "Their own life needs you first.")
	var close_hint: String = E.NOT_TONIGHT.get("hearts", "Get to know each other first.") if h < NIGHT_HEARTS else E.NOT_TONIGHT.get("closeness", "Spend some time together first.")
	return [
		["Rest", rest_ok, E.NOT_TONIGHT.get("rest", "They need rest first.")],
		["Closeness", close_ok, close_hint],
		["Their life", own_ok, own_hint],
	]


## Call once per finished evening: the chosen person gets the activity, everyone else drifts; then opportunities refill.
## Returns the ids that earned a new opportunity tonight.
static func evening(save: Dictionary, id: String, activity: String) -> Array:
	for o in D.ORDER:
		if o == id:
			_apply(save, o, EFFECTS.get(activity, {}))
		else:
			_apply(save, o, DRIFT)
	var fc := _dict(save, "focus")
	if FOCUS.has(activity):
		var f: Dictionary = fc.get(id, {})
		var fk: String = FOCUS[activity][0]
		f[fk] = float(f.get(fk, 0.0)) + float(FOCUS[activity][1])
		fc[id] = f
	var earned: Array = []
	var op := _dict(save, "opps")
	for o in D.ORDER:
		if o == id and activity == "night":
			continue   # a night never refills itself
		if int(op.get(o, 0)) >= 1 or nights(save, o) >= STORY_NIGHTS:
			continue
		var all_met := true
		for c in conditions(o, save):
			all_met = all_met and bool(c[1])
		if all_met:
			op[o] = 1
			earned.append(o)
	return earned


## The need you focused on most with this person (ties: intimacy, closeness, own, rest).
static func focus(save: Dictionary, id: String) -> String:
	var f: Dictionary = _dict(save, "focus").get(id, {})
	var best := "intimacy"
	var bv := -1.0
	for k in ["intimacy", "closeness", "own", "rest"]:
		var v := float(f.get(k, 0.0))
		if v > bv:
			bv = v
			best = k
	return best


static func gate(id: String, save: Dictionary) -> Dictionary:
	var lines: Array = []
	for c in conditions(id, save):
		lines.append([("%s: ready" % c[0]) if c[1] else "%s: %s" % [c[0], c[2]], c[1]])
	var n := nights(save, id)
	var has := opps(save, id) >= 1
	lines.append([("Opportunity %d of %d is ready" % [n + 1, STORY_NIGHTS]) if has else ("Meet all three to earn opportunity %d of %d" % [n + 1, STORY_NIGHTS]) if n < STORY_NIGHTS else "Your story together has reached its ending", has])
	return {"open": has and n < STORY_NIGHTS, "lines": lines}
