extends SceneTree
## Rules checks. godot --headless --path . -s tests/rules_test.gd
const D := preload("res://scripts/data.gd")
const R := preload("res://scripts/rules.gd")
var fails := 0

func check(ok: bool, what: String) -> void:
	if ok:
		print("ok   ", what)
	else:
		fails += 1
		print("FAIL ", what)

func n(needs := {}, twist := "", tired := {}) -> Dictionary:
	var base := {"bridge": 0, "galley": 0, "hold": 0, "engine": 0, "pumphouse": 0}
	for k in needs:
		base[k] = needs[k]
	return {"needs": base, "twist": twist, "tired": tired}

func _init() -> void:
	var r := R.resolve({"nero": "bridge"}, n({"bridge": 1}))
	check(r.per.nero == 0 and not r.met.bridge, "Nero alone on the Bridge naps (0)")
	r = R.resolve({"nero": "bridge", "matilda": "bridge"}, n({"bridge": 5}))
	check(r.per.nero == 3 and r.out.bridge == 5, "Matilda keeps Nero awake (3 + 2)")
	r = R.resolve({"nero": "bridge", "mara": "galley"}, n({"bridge": 3}))
	check(r.per.nero == 3, "Mara's pans next door wake Nero")
	r = R.resolve({"mara": "pumphouse", "nadir": "engine"}, n({"engine": 1, "pumphouse": 1}))
	check(r.noise.has("engine") and r.need.engine == 3, "Mara's kick wakes the Leech (+2 need)")
	check(r.per.mara == 5, "Mara kicks (2+2) and is cheered from next door (+1)")
	r = R.resolve({"mara": "pumphouse", "charlotte": "engine", "nadir": "engine"}, n({"engine": 1}))
	check(r.need.engine == 1 and r.per.charlotte == 2 and r.per.nadir == 2, "Charlotte keeps the Leech asleep; drain spares her only (Nadir 2-1, +1 cheer)")
	r = R.resolve({"laura": "hold", "matilda": "hold"}, n({"hold": 5}))
	check(r.out.hold == 6, "Laura rounds 5 up to 6")
	r = R.resolve({"laura": "hold", "nadir": "hold"}, n({"hold": 1}))
	check(r.per.laura == 1 and r.out.hold == 2, "Nadir moves Laura's crates (3-2=1, plus Nadir 1 = 2, already even)")
	r = R.resolve({"zephir": "pumphouse", "mara": "engine"}, n({"engine": 1}))
	check(r.out.engine == 1, "Zephir rewinds the Engine next door when one short")
	r = R.resolve({"mara": "galley", "nadir": "galley"}, n({"galley": 1}))
	check(r.noise.has("bunks") and r.tired_next.laura and not r.tired_next.charlotte, "Squabble noise spoils rest in the Bunks, but not Charlotte's")
	check(not r.tired_next.aria, "Aria never wakes tired")
	r = R.resolve({"mara": "pumphouse"}, n({"pumphouse": 3}, "", {"mara": true}))
	check(r.per.mara == 3, "Tired is -1")
	r = R.resolve({"mara": "pumphouse", "matilda": "pumphouse"}, n({"pumphouse": 3}, "", {"mara": true}))
	check(r.per.mara == 4, "Matilda cancels tiredness in her room")
	r = R.resolve({"aria": "galley", "charlotte": "galley"}, n({"galley": 4}))
	check(r.per.charlotte == 4, "Aria's lantern +1")
	r = R.resolve({"charlotte": "galley"}, n({"galley": 3}))
	check(r.per.charlotte == 2, "Charlotte alone dozes")
	r = R.resolve({}, n({}, "thunder"))
	check(r.noise.has("bunks") and r.noise.has("hold"), "Thunder reaches the Bunks and the Hold")
	r = R.resolve({"laura": "hold"}, n({"hold": 1}, "cat"))
	check(r.per.laura == 4, "The cat helps in the Hold (3+1, already even)")
	var p := {}
	check(R.can_place(p, "nero", "bridge"), "Room has space")
	p = {"nero": "bridge", "aria": "bridge"}
	check(not R.can_place(p, "laura", "bridge") and R.can_place(p, "laura", "bunks"), "Two per room; the Bunks take everyone")
	var c := R.carry({"hold": 1}, {"met": {"bridge": true, "galley": false, "hold": false, "engine": true, "pumphouse": true}})
	check(c.galley == 1 and c.hold == 2, "Missed jobs come back +1")
	for i in D.NIGHTS.size():
		var night: Dictionary = D.NIGHTS[i].duplicate(true)
		night["tired"] = {}
		var res := R.resolve(R.best_placement(night, 120, i + 1), night)
		check(res.stars == 3, "Night %d can be done in full when everyone is fresh" % (i + 1))
	for i in D.NIGHTS_HOME.size():
		var night2: Dictionary = D.NIGHTS_HOME[i].duplicate(true)
		night2["tired"] = {}
		var res2 := R.resolve(R.best_placement(night2, 120, i + 1), night2)
		check(res2.stars == 3, "Week Home night %d can be done in full when everyone is fresh" % (i + 1))
	r = R.resolve({"nero": "bridge", "martin": "bridge", "matilda": "galley"}, n({"bridge": 1}))
	check(r.per.nero == 0, "Martin hums Nero to sleep")
	r = R.resolve({"mara": "pumphouse", "martin": "pumphouse", "nadir": "engine"}, n({"engine": 1}))
	check(not r.noise.has("engine"), "Martin keeps Mara's kick in the Pumphouse")
	r = R.resolve({"mara": "galley", "wilhelm": "bunks", "laura": "bunks"}, n({}))
	check(not r.tired_next.wilhelm and r.tired_next.laura, "Wilhelm sleeps through Bunks noise, Laura doesn't")
	r = R.resolve({"mara": "galley", "laura": "bunks"}, {"needs": {}, "twist": "", "tired": {}, "order": "story_hour"})
	check(not r.tired_next.laura, "Story hour keeps the Bunks restful")
	print("%d failures" % fails)
	quit(1 if fails > 0 else 0)
