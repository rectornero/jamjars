extends SceneTree
## A simple careful bot, to check that a year can be won.
const GardenT := preload("res://scripts/garden.gd")
const D := preload("res://scripts/data.gd")

func _init() -> void:
	var wins := 0
	var grand := 0
	var runs := 100
	for run in runs:
		var g = GardenT.new()
		g.setup(5000 + run, D.STARTER_SPECIES)
		var sp: String = g.commission.species
		var wantA: bool = g.commission.key == "AF"
		# sow two of the commission species at good spots
		var sown := 0
		for y in 6:
			for x in 6:
				var p := Vector2i(x, y)
				if sown < 2 and g.at(p).type == "empty" and ((g.stones_beside(p) >= 1) == wantA) and g.can_do("sow", p, sp) == "":
					g.act("sow", p, sp)
					g.end_day()
					sown += 1
		while not g.over:
			# find the plant most at risk of thirst
			var worst := Vector2i(-1, -1)
			var worst_v := 99
			for y in 6:
				for x in 6:
					var p := Vector2i(x, y)
					var c = g.at(p)
					if c.type == "plant":
						var margin: int = c.water - g.thirst(c) - c.wilt * 2
						if c.species == sp:
							margin -= 1
						if margin < worst_v:
							worst_v = margin
							worst = p
			if worst_v <= 0 and worst.x >= 0:
				g.act("baptise", worst)
				g.end_day()
			elif g.abstains > 0:
				g.abstain()
			else:
				# touch the least valuable square: raise a stone in a corner far from plants, or water the worst
				if worst.x >= 0:
					g.act("baptise", worst)
					g.end_day()
				else:
					g.abstain() if g.abstains > 0 else g._night()
		if g.won:
			wins += 1
		for c in g.cells:
			if c.type == "plant" and GardenT.stage(c) == 2:
				grand += 1
	print("bot: %d/%d wins, grand forms %d" % [wins, runs, grand])
	quit()
