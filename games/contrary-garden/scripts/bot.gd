extends RefCounted
class_name GardenBot
## A careful gardener used by the simulator and the in-game Ghost Year.
## It plays one whole day per call to play_day(): sow the commission early,
## water only what would die, otherwise Abstain or make the cheapest touch.

const D := preload("res://scripts/data.gd")

var greedy := false   # true: also uses Encores to sow flowers and stones

## Plays one day. Returns a list of {g, p, sp} gestures it made (empty = Abstain).
var furrows := true  # v0.9.2: set false to measure the garden without furrows

func play_day(g) -> Array:
	var done: Array = []
	if g.over:
		return done
	var sp: String = g.commission.species
	var want_a: bool = g.commission.key == "AF"
	# 0. v0.9.2: dig one furrow beside each commission plant (free; never next to a stone it wants)
	if furrows:
		for y in D.SIZE:
			for x in D.SIZE:
				var cp := Vector2i(x, y)
				if g.at(cp).type != "plant" or g.at(cp).species != sp or g.furrows_beside(cp) > 0:
					continue
				for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var q: Vector2i = cp + o
					if g.inside(q) and g.at(q).type == "empty":
						g.dig(q)
						break
	# 1. sow the commission species (twice) and one flower beside it
	var mine := _count(g, sp)
	if mine < 2 and g.seeds.get(sp, 0) > 0:
		var p := _spot(g, sp, want_a)
		if p.x >= 0 and g.act("sow", p, sp):
			done.append({"g": "sow", "p": p, "sp": sp})
	elif g.day < 12 and _flowers(g) == 0:
		var fl := _any_flower_seed(g)
		if fl != "":
			var p := _flower_spot(g, sp)
			if p.x >= 0 and g.act("sow", p, fl):
				done.append({"g": "sow", "p": p, "sp": fl})
	# 2. water anything that would wilt to death, commission first
	if done.is_empty() or greedy:
		var w := _worst(g, sp)
		if w.x >= 0 and g.can_do("baptise", w) == "" and g.act("baptise", w):
			done.append({"g": "baptise", "p": w, "sp": ""})
	# 3. greedy: one Encore for a stone that shelters the commission
	if greedy and done.size() > 0 and g.gestures_today < g.MAX_GESTURES:
		var s := _shelter_spot(g, sp)
		if s.x >= 0 and g.act("stone", s):
			done.append({"g": "stone", "p": s, "sp": ""})
	if not done.is_empty():
		g.end_day()
		return done
	if g.abstain():
		return done
	# 4. no Abstain left: the cheapest touch, a baptism that disturbs the least
	var best := Vector2i(-1, -1)
	var best_cost := 999
	var best_k := "baptise"
	for y in D.SIZE:
		for x in D.SIZE:
			var p := Vector2i(x, y)
			for k in ["baptise", "uproot", "stone"]:
				if g.can_do(k, p) != "":
					continue
				if k == "uproot" and g.at(p).type != "grave":
					continue
				if k == "stone" and _near(g, p, sp):
					continue
				var cost := _ripple_cost(g, k, p) + (0 if k == "baptise" else 1)
				if cost < best_cost:
					best_cost = cost
					best = p
					best_k = k
	if best.x < 0:
		g._night()
		return done
	g.act(best_k, best)
	done.append({"g": best_k, "p": best, "sp": ""})
	g.end_day()
	return done

func _near(g, p: Vector2i, sp: String) -> bool:
	for o in g.ORTHO:
		if g.inside(p + o) and g.at(p + o).type == "plant" and g.at(p + o).species == sp:
			return true
	return false

func _count(g, sp: String) -> int:
	var n := 0
	for c in g.cells:
		if c.type == "plant" and c.species == sp:
			n += 1
	return n

func _flowers(g) -> int:
	var n := 0
	for c in g.cells:
		if c.type == "plant" and D.is_flower(c.species):
			n += 1
	return n

func _any_flower_seed(g) -> String:
	for f in D.FLOWERS:
		if g.seeds.get(f, 0) > 0:
			return f
	return ""

func _plant_neighbours(g, p: Vector2i) -> int:
	var n := 0
	for o in g.ORTHO:
		if g.inside(p + o) and g.at(p + o).type == "plant":
			n += 1
	return n

func _spot(g, sp: String, want_a: bool) -> Vector2i:
	var best := Vector2i(-1, -1)
	var score := -999
	for y in D.SIZE:
		for x in D.SIZE:
			var p := Vector2i(x, y)
			if g.can_do("sow", p, sp) != "":
				continue
			var s := 0
			if (g.stones_beside(p) >= 1) == want_a:
				s += 10
			s += g.stones_beside(p) * 2
			s -= _ripple_cost(g, "sow", p) * 3
			s += _plant_neighbours(g, p) * 4  # wants a fight for a scar
			if x == D.SIZE - 1 or y == 0:
				s -= 2  # neighbours' border
			if s > score:
				score = s
				best = p
	return best

func _flower_spot(g, sp: String) -> Vector2i:
	for y in D.SIZE:
		for x in D.SIZE:
			var p := Vector2i(x, y)
			if g.can_do("sow", p, "amp_lily") != "":
				continue
			for o in g.ORTHO:
				if g.inside(p + o) and g.at(p + o).type == "plant" and g.at(p + o).species == sp and _ripple_cost(g, "sow", p) <= 2:
					return p
	return Vector2i(-1, -1)

func _shelter_spot(g, sp: String) -> Vector2i:
	for y in D.SIZE:
		for x in D.SIZE:
			var p := Vector2i(x, y)
			var c = g.at(p)
			if c.type == "plant" and c.species == sp and g.stones_beside(p) == 1:
				for o in g.ORTHO:
					var q: Vector2i = p + o
					if g.inside(q) and g.can_do("stone", q) == "" and _ripple_cost(g, "stone", q) <= 1:
						return q
	return Vector2i(-1, -1)

func _worst(g, sp: String) -> Vector2i:
	var worst := Vector2i(-1, -1)
	var worst_v := 99
	for y in D.SIZE:
		for x in D.SIZE:
			var p := Vector2i(x, y)
			var c = g.at(p)
			if c.type == "plant":
				var margin: int = c.water - g.thirst(c) - c.wilt * 2
				if c.species == sp:
					margin -= 1
				if margin < worst_v:
					worst_v = margin
					worst = p
	return worst if worst_v <= 0 else Vector2i(-1, -1)

## Stillness thrown away by a gesture, summed over the plants it would reset.
func _ripple_cost(g, k: String, p: Vector2i) -> int:
	var cost := 0
	for q in g.ripple_squares(k, p):
		var c = g.at(q)
		if c.type == "plant" and not (q != p and g.sheltered(q)) and not (k == "baptise" and q == p):
			cost += 1 + c.still
	return cost
