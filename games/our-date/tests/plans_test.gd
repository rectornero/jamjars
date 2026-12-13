extends SceneTree
## Dates she plans (scripts/features/plans.gd): only once together (after a night), four each, spaced, never in a
## place she avoids, every reply +1; the room board shows her plan on top and going takes you to her place.
## Run: godot --headless --path . -s tests/plans_test.gd
const P := preload("res://scripts/features/plans.gd")
const Resort := preload("res://scripts/features/resort.gd")
const Shore := preload("res://scripts/warm/shore.gd")
const MOODS := ["neutral", "bright", "dozing", "flustered"]
const FOUR := ["aria", "delia", "clem", "mara", "charlotte"]

var fails := 0
var checks := 0
var main
var f := 0


func _ok(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		print("FAIL ", msg)


func _initialize() -> void:
	for id in FOUR:
		_ok((P.PLANS[id] as Array).size() == 4, "%s plans four" % id)
		for p in P.PLANS[id]:
			var pid := String(p.place)
			_ok(Resort.is_resort(pid) or not Shore.place(id, pid).is_empty(), "%s: %s is a real place" % [id, pid])
			_ok(not Resort.avoids(id, pid), "%s: never where she avoids (%s)" % [id, pid])
			_ok(String(p.invite) != "" and String(p.open) != "", "%s: invite and opening" % id)
			for l in p.say:
				_ok(l[0] in MOODS, "%s mood" % id)
			_ok((p.reply as Array).size() == 3, "%s: three replies" % id)
			for r in p.reply:
				_ok(r[1] in MOODS and String(r[0]) != "" and String(r[2]) != "", "%s reply shape" % id)
		var s := {"evenings": 5, "nights": {}}
		_ok(not P.ready(s, id) and P.invite(s, id).is_empty(), "%s: not before your first night" % id)
		s.nights[id] = 1
		var got := 0
		for ev in range(5, 40):
			s.evenings = ev
			if P.ready(s, id):
				var t := P.take(s, id)
				got += 1
				_ok(not t.is_empty() and (t.steps as Array)[-1][0] == "c", "%s: plan ends on a choice" % id)
				for ch in t.steps[-1][1]:
					_ok(int(ch[1]) == 1, "%s: every reply +1" % id)
				_ok(not P.ready(s, id), "%s: once an evening" % id)
		_ok(got == 4, "%s: four plans in a leave (%d)" % [id, got])
	_ok(not P.ready({"nights": {"matilda": 2}}, "matilda"), "paused dates plan nothing yet")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)


func _process(_d: float) -> bool:
	f += 1
	if f == 4:
		main.save.evenings = 6
		main.save["nights"] = {"aria": 1}
		var ctx: Dictionary = main.warm.hub_ctx("aria")
		_ok(String(ctx.places[0].id) == P.ID and String(ctx.places[0].name) == "Aria's plan", "her plan tops the board")
		main._pick_place("aria")
	if f == 8:
		main._start_date("aria", P.ID)
		_ok(String(main._place) == "cliff", "going takes you to her place (%s)" % main._place)
		var has_open := false
		for st in main._queue:
			if st[0] == "n" and String(st[1]).begins_with("At the top of the cliff path"):
				has_open = true
		_ok(has_open, "her plan plays on the date")
		_ok(not P.ready(main.save, "aria"), "used")
		print("plans_test: %d checks, %d failed" % [checks, fails])
		print("PASS" if fails == 0 else "FAIL")
		quit(1 if fails > 0 else 0)
	return false
