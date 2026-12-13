extends SceneTree
## Crew days (crew_days.gd) and gentle jealousy (jealousy.gd): due every 4th day once, optional, the pick gives
## closeness only to who you pick (nobody loses any), the others mention it once, jealousy beats need two of the four,
## every reply is warm (+1), spaced, at most three each. Screen: join, pick, finish; and skip.
## Run: godot --headless --path . -s tests/crew_test.gd
const C := preload("res://scripts/features/crew_days.gd")
const J := preload("res://scripts/features/jealousy.gd")
const N := preload("res://scripts/needs.gd")
const MOODS := ["neutral", "bright", "dozing", "flustered"]

var fails := 0
var checks := 0
var _frames := 0
var _scr: Control
var _phase := 0
var _s: Dictionary


func _ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		print("FAIL ", msg)


func _clos(s: Dictionary, id: String) -> int:
	return int(((s.get("needs", {}) as Dictionary).get(id, {}) as Dictionary).get("closeness", N.START))


func _initialize() -> void:
	# due days
	var due_days: Array = []
	for ev in 30:
		if C.crew_due({"evenings": ev, "leaves": 1}):
			due_days.append(ev + 1)
	_ok(due_days == [4, 8, 12, 16, 20, 24, 28], "crew days on 4, 8 ... 28 (%s)" % str(due_days))
	var seen_outings := {}
	for d in due_days:
		var p := C.day_plan({"evenings": d - 1, "name": "Sam"})
		seen_outings[p.outing] = true
		_ok((p.lines as Array).size() >= 4, "day %d has lines" % d)
		for l in p.lines:
			_ok(not str(l[1]).contains("{"), "day %d tokens filled" % d)
	_ok(seen_outings.size() == C.OUTINGS.size(), "every outing plays")
	# apply: only the pick gains, the rest are untouched
	var s := {"evenings": 3, "leaves": 1, "name": "Sam"}
	var p := C.day_plan(s)
	var before := {}
	for id in C.FOUR:
		before[id] = _clos(s, id)
	for id in C.FOUR:
		var lines := C.after_pick(s, p, id)
		_ok(lines.size() == C.FOUR.size() + 1, "%s pick: narration, her, the others" % id)
		for l in lines:
			_ok(not str(l[1]).contains("{"), "%s pick tokens filled (%s)" % [id, str(l[1]).left(30)])
	C.day_apply(s, p, "clem")
	_ok(not C.crew_due(s), "once a day")
	_ok(_clos(s, "clem") == before.clem + C.TEAM_BONUS, "clem +%d" % C.TEAM_BONUS)
	for id in ["aria", "delia", "mara"]:
		_ok(_clos(s, id) == before[id], "%s loses nothing" % id)
	# the next evening with each: mentioned once
	var a := J.steps(s, "aria")
	_ok(a.size() == 1 and str(a[0][2]).contains("Clem"), "aria mentions Clem")
	_ok(J.steps(s, "aria").is_empty(), "only once")
	var c := J.steps(s, "clem")
	_ok(c.size() == 1 and c[0][2] == J.PICKED.clem, "clem is glad")
	# skip
	var s2 := {"evenings": 7, "leaves": 1}
	C.day_apply(s2, C.day_plan(s2), "skip")
	_ok(not C.crew_due(s2) and not s2.has("crew_noticed"), "not today: nothing noticed")
	_ok(J.steps(s2, "mara").is_empty(), "strangers, no crew day: nothing")
	# jealousy beats: need two of the four past strangers
	var s3 := {"evenings": 10, "nights": {"aria": 1}}
	_ok(J.steps(s3, "aria").is_empty(), "one date only: no jealousy")
	s3.nights["mara"] = 1
	for id in J.FOUR:
		_ok((J.BEATS[id] as Array).size() == 3, "%s has three beats" % id)
		for b in J.BEATS[id]:
			_ok(b[0] in MOODS and (b[2] as Array).size() == 3, "%s beat shape" % id)
			for r in b[2]:
				_ok(r[1] in MOODS and str(r[0]) != "" and str(r[2]) != "", "%s reply shape" % id)
	var got := 0
	for ev in range(10, 40):
		s3.evenings = ev
		var st := J.steps(s3, "aria")
		if not st.is_empty():
			got += 1
			_ok(str(st[0][2]).contains("Mara"), "aria names Mara")
			_ok(st[1][0] == "c", "a choice follows")
			for ch in st[1][1]:
				_ok(int(ch[1]) == 1, "every reply +1")
	_ok(got == 3, "three beats, spaced (%d)" % got)
	_ok(int(s3.jealous_last.aria) >= 18, "spaced by %d evenings" % J.GAP)
	# screen
	_s = {"evenings": 3, "leaves": 1, "name": "Sam"}
	_scr = C.make_day(_s)
	root.add_child(_scr)


func _process(_d: float) -> bool:
	_frames += 1
	if _frames < 3:
		return false
	match _phase:
		0:
			_ok(_btn_texts().has("Join the crew") and _btn_texts().has("Not today"), "offer: join or not today")
			_scr._join()
			for i in 10:
				_scr._show_next()
			_phase = 1
			return false
		1:
			var t := _btn_texts()
			_ok(t.has("Team up with Delia") and t.has("Stay with the crew"), "pick buttons (%s)" % str(t))
			_scr._choose("delia")
			for i in 10:
				_scr._show_next()
			_phase = 2
			return false
		2:
			_ok(_btn_texts().has("Back to the Ship's Log"), "back button")
			_scr._finish()
			_ok(str(_s.crew_last.id) == "delia" and not C.crew_due(_s), "applied")
			print("crew_test: %d checks, %d failed" % [checks, fails])
			print("PASS" if fails == 0 else "FAIL")
			quit(1 if fails > 0 else 0)
	return false


func _btn_texts() -> Array:
	var out: Array = []
	for b in _scr._btns.get_children():
		if not b.is_queued_for_deletion():
			out.append(b.text)
	return out
