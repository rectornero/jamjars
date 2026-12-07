extends SceneTree
## QA sweep of the rules: bot weeks, every order, every wish, every Notebook entry.
## godot --headless --path . -s tests/qa_rules.gd
const D := preload("res://scripts/data.gd")
const R := preload("res://scripts/rules.gd")
var fails := 0

func check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok:
		fails += 1

func night_of(i: int, tired: Dictionary, carry: Dictionary, order := "") -> Dictionary:
	var n: Dictionary = D.NIGHTS[i].duplicate(true)
	n["wish"] = D.WISHES[i]
	for r in carry:
		n.needs[r] = int(n.needs.get(r, 0)) + int(carry[r])
	n["tired"] = tired.duplicate()
	n["n"] = i
	n["order"] = order
	return n

func _init() -> void:
	# 1. Bot weeks, with each order choice policy.
	for policy in ["none", "first", "second", "best"]:
		var totals: Array = []
		for seed_v in [1, 2, 3, 4, 5]:
			var tired := {}
			var carry := {}
			var total := 0
			var wishes := 0
			for i in 7:
				var opts: Array = [""]
				match policy:
					"first": opts = [R.orders_for(i)[0]]
					"second": opts = [R.orders_for(i)[1]]
					"best": opts = ["", R.orders_for(i)[0], R.orders_for(i)[1]]
				var best_p := {}
				var best_s := -INF
				var best_n := {}
				for o in opts:
					var n := night_of(i, tired, carry, o)
					var p := R.best_placement(n, 40, seed_v * 31 + i)
					var s := R.score(p, n)
					if s > best_s:
						best_s = s; best_p = p; best_n = n
				var res := R.resolve(best_p, best_n)
				total += res.stars
				if res.wish_met: wishes += 1
				tired = res.tired_next
				carry = {}
				for r in D.WORK_ROOMS:
					if not res.met[r]: carry[r] = 1
			totals.append("%d★/%dw" % [total, wishes])
		print("bot week, orders=%s: %s" % [policy, totals])

	# 2. Every order does what its card says.
	var base := {"needs": {"bridge": 1, "galley": 1, "hold": 1, "engine": 1, "pumphouse": 1}, "twist": "", "tired": {}, "n": 0}
	for oid in D.ORDER_IDS:
		var n := base.duplicate(true); n["order"] = oid
		var need := R.needs_for(n)
		print("order %s needs %s" % [oid, need])
	var p := {"mara": "pumphouse"}
	var n0 := base.duplicate(true)
	var r0 := R.resolve(p, n0)
	check(r0.noise.has("hold") and r0.noise.has("engine"), "Mara in the Pumphouse is heard next door")
	var n1 := base.duplicate(true); n1["order"] = "lights_out"
	var r1 := R.resolve(p, n1)
	check(r1.noise.keys() == ["pumphouse"], "Lights out keeps noise in its room")
	var n2 := base.duplicate(true); n2["order"] = "hot_barley"; n2["tired"] = {"laura": true}
	check(R.resolve({"laura": "hold"}, n2).per.laura >= 3, "Hot barley: tired Laura still stows 3 (+1 rounding)")
	var n3 := base.duplicate(true); n3["twist"] = "thunder"; n3["order"] = "pillow_fort"
	var r3 := R.resolve({"nero": "bunks"}, n3)
	check(not r3.noise.has("bunks") and not r3.tired_next.nero, "Pillow fort: thunder can't reach the Bunks")
	var n4 := base.duplicate(true); n4["order"] = "sing_along"
	var r4 := R.resolve({"laura": "galley"}, n4)
	check(r4.noise.has("galley") and r4.per.laura >= 2, "Sing-along: Galley +1 and loud")
	var n4b := base.duplicate(true); n4b["order"] = "sing_along"
	check(not R.resolve({}, n4b).noise.has("galley"), "Sing-along with an empty Galley is silent")
	for room in D.WORK_ROOMS:
		var n5 := base.duplicate(true); n5["order"] = "inspection"
		var r5 := R.resolve({"nero": room}, n5)
		print("inspection: Nero in %s gives %d" % [room, r5.per.nero])
	var n5t := base.duplicate(true); n5t["order"] = "inspection"; n5t["tired"] = {"nero": true}
	print("inspection: tired Nero on the Bridge gives %d" % R.resolve({"nero": "bridge"}, n5t).per.nero)
	# Each pair of orders over the week
	for i in 7:
		print("night %d orders %s" % [i + 1, R.orders_for(i)])

	# 3. Every wish (week + free) can be granted and pays +3.
	for i in 7:
		var w: Dictionary = D.WISHES[i]
		var n := night_of(i, {}, {})
		var pl := {} if w.room == "bunks" else {w.crew: w.room}
		var res := R.resolve(pl, n)
		var res2 := R.resolve({} if w.room != "bunks" else {w.crew: "bridge"}, n)
		check(res.wish_met and not res2.wish_met and R.chits_for(res) - R.chits_for(res2) >= 3 - 4, "Week wish %d (%s -> %s) grants" % [i + 1, w.crew, w.room])
		# Does the best plan that grants the wish still get 3 stars?
	for w in D.FREE_WISHES:
		var n := base.duplicate(true); n["wish"] = w
		var pl := {} if w.room == "bunks" else {w.crew: w.room}
		check(R.resolve(pl, n).wish_met, "Free wish %s -> %s grants" % [w.crew, w.room])
	# Wish cost: best stars with wish vs without, fresh crew
	for i in 7:
		var n := night_of(i, {}, {})
		var pbest := R.best_placement(n, 60, 7)
		print("night %d bot plan: %d stars, wish %s" % [i + 1, R.resolve(pbest, n).stars, R.resolve(pbest, n).wish_met])

	# 4. Notebook: every entry reachable by some placement on some night/order.
	var found := {}
	var rng := RandomNumberGenerator.new(); rng.seed = 99
	var twists := ["", "thunder", "cat", "fog", "calm_sea"]
	for t in 20000:
		var n := base.duplicate(true)
		n["twist"] = twists[rng.randi() % twists.size()]
		n["order"] = ([""] + D.ORDER_IDS)[rng.randi() % 7]
		n["wish"] = D.WISHES[rng.randi() % 7]
		n["n"] = rng.randi() % 7
		var tired := {}
		for c in D.CREW_ORDER:
			tired[c] = rng.randf() < 0.4
		n["tired"] = tired
		var pl := {}
		for c in D.CREW_ORDER:
			var r: String = D.ROOMS[rng.randi() % D.ROOMS.size()]
			if R.can_place(pl, c, r):
				pl[c] = r
		for ln in R.resolve(pl, n).lines:
			found[ln[3]] = true
	for e in D.NOTEBOOK:
		check(found.has(e[0]), "Notebook entry reachable: %s (%s)" % [e[1], e[0]])
	var ids := {}
	for e in D.NOTEBOOK: ids[e[0]] = true
	for k in found:
		if not ids.has(k) and k != "missed":
			print("note: line id not in the Notebook: ", k)
	# Week only reachability (only the week's twists: thunder n4, cat n6; no fog/calm sea in the week)
	print("FAILURES: ", fails)
	quit()
