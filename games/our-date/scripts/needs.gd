extends RefCounted
## Our Place: needs and the night-together gate. Each dateable adult has 4 needs (0..100):
## two shared threads (rest, closeness) and two of their own life (see NEEDS in scripts/extra/<id>.gd).
## One evening = one activity with one person; every evening the others' needs drift a little (turns, never the real clock).
## A night together is a repeatable activity: it raises the bond, but only when the gate is open.

const D := preload("res://scripts/data.gd")

const START := 55
const NIGHT_HEARTS := 8          # bond (hearts) needed before a night together is possible
const GATE_REST := 50
const GATE_CLOSE := 60
const GATE_OWN := 45             # each of their two own needs
const NIGHT_HEARTS_GAIN := 3

## What each activity does to the person you spend the evening with. Keys "own" = both personal needs.
const EFFECTS := {
	"date": {"closeness": 20, "rest": -6},
	"game": {"closeness": 12, "rest": -4},
	"help": {"own": 30, "closeness": 6},
	"rest": {"rest": 35, "closeness": 6},
	"night": {"closeness": 30, "rest": -20, "own": 5},
	"declined": {"closeness": 5},
}
## Drift for everyone else per evening.
const DRIFT := {"rest": -5, "closeness": -4, "own": -7}


static func defs(id: String) -> Array:
	return D.EXTRA[id].NEEDS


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
			nd[n.key] = START
	save.needs[id] = nd
	return nd


static func _apply(save: Dictionary, id: String, fx: Dictionary) -> void:
	var nd := get_needs(save, id)
	for k in fx:
		var keys: Array = own_keys(id) if k == "own" else [k]
		for kk in keys:
			nd[kk] = clampi(int(nd.get(kk, START)) + int(fx[k]), 0, 100)
	save.needs[id] = nd


## Call once per finished evening: the chosen person gets the activity, everyone else drifts.
static func evening(save: Dictionary, id: String, activity: String) -> void:
	for o in D.ORDER:
		if o == id:
			_apply(save, o, EFFECTS.get(activity, {}))
		else:
			_apply(save, o, DRIFT)


static func gate(id: String, save: Dictionary) -> Dictionary:
	var nd := get_needs(save, id)
	var E = D.EXTRA[id]
	var lines: Array = []
	var h := int(save.hearts.get(id, 0))
	lines.append([("Bond: %d of %d hearts" % [h, NIGHT_HEARTS]) if h >= NIGHT_HEARTS else E.NOT_TONIGHT.get("hearts", "Not yet. Get to know each other first."), h >= NIGHT_HEARTS])
	for n in defs(id):
		var need := GATE_REST if n.key == "rest" else (GATE_CLOSE if n.key == "closeness" else GATE_OWN)
		var v := int(nd.get(n.key, START))
		var ok := v >= need
		lines.append([("%s: %d (needs %d)" % [n.label, v, need]) if ok else "%s: %s" % [n.label, E.NOT_TONIGHT.get(n.key, "Not tonight.")], ok])
	var open := true
	for l in lines:
		open = open and bool(l[1])
	return {"open": open, "lines": lines}
