extends SceneTree
## Headless check of the rules: plays many random years and asserts invariants.
## Run: godot --headless --path . -s tests/rules_test.gd

const GardenT := preload("res://scripts/garden.gd")
const D := preload("res://scripts/data.gd")

func _init() -> void:
	var fails := 0
	var wins := 0
	var evolutions := 0
	var deaths := 0
	for run in 200:
		var g = GardenT.new()
		g.setup(1000 + run, D.STARTER_SPECIES)
		var guard := 0
		while not g.over and guard < 500:
			guard += 1
			var gs: Array = D.GESTURE_ORDER
			var done := false
			for t in 30:
				var gest: String = gs[g.rng.randi_range(0, gs.size() - 1)]
				var p := Vector2i(g.rng.randi_range(0, 5), g.rng.randi_range(0, 5))
				var sp: String = D.STARTER_SPECIES[g.rng.randi_range(0, 2)]
				if g.can_do(gest, p, sp) == "":
					g.act(gest, p, sp)
					g.end_day()
					done = true
					break
			if not done:
				if not g.abstain():
					(g.act("stone", Vector2i(0, 0)) and g.end_day()) if g.can_do("stone", Vector2i(0, 0)) == "" else g._night()
			evolutions += g.events.size()
			deaths += g.deaths.size()
			for c in g.cells:
				if c.type == "plant":
					if c.water < 0 or c.water > D.MAX_WATER or c.scars > D.MAX_SCARS or c.wilt >= 2:
						fails += 1
		if not g.over:
			fails += 1
			print("run %d did not end" % run)
		if g.won:
			wins += 1
		if g.day != D.YEAR_DAYS + 1:
			fails += 1
	print("runs 200, wins %d, evolutions %d, deaths %d, failures %d" % [wins, evolutions, deaths, fails])
	quit(1 if fails > 0 else 0)
