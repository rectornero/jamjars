extends SceneTree
## Checks the new mechanics one by one on hand-built gardens.
const GardenT := preload("res://scripts/garden.gd")
const D := preload("res://scripts/data.gd")
const ArmT := preload("res://scripts/armoury.gd")

var fails := 0

func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", what)
	else:
		print("ok   ", what)

func blank():
	var g = GardenT.new()
	g.setup(1, D.SPECIES_ORDER)
	for i in g.cells.size():
		g.cells[i] = {"type": "empty"}
	for n in g.neighbours:
		n.plan = {}
	return g

func put(g, p: Vector2i, sp: String, form: String = "S"):
	var c = g._new_plant(sp)
	c.form = form
	c.water = 4
	g.cells[g._idx(p)] = c
	return c

func _init() -> void:
	# pollination: amp lily in bloom between a daisy and a fern adult
	var g = blank()
	put(g, Vector2i(2, 2), "amp_lily", "BL")
	put(g, Vector2i(1, 2), "daisy", "B")
	put(g, Vector2i(3, 2), "fern", "B")
	g.end_day() if g.act("stone", Vector2i(5, 5)) else null
	check(g.seeds.get("daisy+fern", 0) == 1, "flower breeds daisy x fern into a Dawncurl seed")
	check(g.crosses.size() == 1 and g.crosses[0].name == "Dawncurl", "cross is named Dawncurl")
	# anthem: amp gives +1 power to neighbours
	g._anthems()
	check(g.at(Vector2i(1, 2)).amp == 1, "Wall of Sound gives +1 power")
	# a touched flower is silenced
	g.act("sever", Vector2i(2, 2))
	g._anthems()
	check(g.at(Vector2i(1, 2)).amp == 0, "a touched flower is silenced")
	# hybrid sowing
	var g2 = blank()
	g2.seeds["daisy+fern"] = 1
	g2.act("sow", Vector2i(0, 0), "daisy+fern")
	var h = g2.at(Vector2i(0, 0))
	check(h.species == "daisy" and h.graft == "fern", "hybrid seed grows as daisy grafted with fern")
	check(GardenT.form_name(h) == "Daisy Sprout (Dawncurl)", "hybrid form name")
	check("martyr" in GardenT.traits(h) and "shade" in GardenT.traits(h), "hybrid has both traits")
	# wild: lonely thistle, unscarred, at its final stillness
	var g3 = blank()
	var t = put(g3, Vector2i(3, 3), "thistle", "B")
	t.still = D.SPECIES.thistle.final - 1
	g3.act("stone", Vector2i(0, 0))
	g3.end_day()
	check(g3.at(Vector2i(3, 3)).form == "W", "lonely unscarred thistle turns wild")
	check(g3.stones_beside(Vector2i(3, 2)) == 1, "The Thistle Alone counts as a stone")
	# scarred plants take the grand form, not the wild one
	var g4 = blank()
	var t2 = put(g4, Vector2i(3, 3), "thistle", "B")
	t2.still = D.SPECIES.thistle.final - 1
	t2.scars = 1
	g4.act("stone", Vector2i(0, 0))
	g4.end_day()
	check(g4.at(Vector2i(3, 3)).form == "BF", "scarred thistle takes the grand form")
	# requiem orchid wards a seedling from the frost
	var g5 = blank()
	put(g5, Vector2i(2, 2), "requiem_orchid", "BL")
	put(g5, Vector2i(2, 3), "daisy", "S")
	put(g5, Vector2i(5, 5), "daisy", "S")
	g5.day = D.YEAR_DAYS
	g5.abstains = 1
	g5.abstain()
	check(g5.at(Vector2i(2, 3)).type == "plant", "orchid wards the seedling beside it")
	check(g5.at(Vector2i(5, 5)).type == "grave", "unwarded seedling dies in the frost")
	# Encores: three gestures, then no more
	var g6 = blank()
	for i in 3:
		g6.act("stone", Vector2i(i, 0))
	check(g6.can_do("stone", Vector2i(4, 4)) != "", "no fourth gesture")
	check(g6.touches == 3, "touches counted")
	# venom: a plant that loses to nightshade wilts
	var g7 = blank()
	put(g7, Vector2i(2, 2), "nightshade", "B")
	var d = put(g7, Vector2i(3, 2), "moss", "S")
	g7.act("stone", Vector2i(5, 5))
	g7.end_day()
	check(g7.at(Vector2i(3, 2)).type == "plant" and g7.at(Vector2i(3, 2)).wilt >= 1, "venom wilts the loser (soft moss skips the margin wilt only)")
	# plant talk exists for every species
	var g8 = blank()
	var all_ok := true
	for sp in D.SPECIES_ORDER:
		put(g8, Vector2i(0, 0), sp)
		if g8.plant_talk(Vector2i(0, 0), 1) == "":
			all_ok = false
	check(all_ok, "every species can talk")
	# the Armoury: an adult sells for 4 as a gesture and a touch, ripples the diagonals; seedlings don't sell
	var g9 = blank()
	put(g9, Vector2i(2, 2), "rose", "B")
	var nb = put(g9, Vector2i(3, 3), "fern", "A")
	nb.still = 5
	var sd = put(g9, Vector2i(0, 0), "daisy", "S")
	check(ArmT.sale_price(sd) == 0, "a seedling is not a weapon")
	var got: int = g9.sell(Vector2i(2, 2), ArmT.sale_price(g9.at(Vector2i(2, 2))))
	check(got == 4 and g9.at(Vector2i(2, 2)).type == "empty", "an adult rose sells for 4 Mulch")
	check(g9.gestures_today == 1 and g9.touches == 1, "a sale uses a gesture and counts as a touch")
	check(nb.still == 0, "the sale ripples the diagonals like Uproot")
	check(ArmT.sale_price({"type": "plant", "species": "rose", "form": "W", "graft": "fern"}) == 17, "a wild hybrid sells for 17")
	g9.unlocked = ["daisy"]
	check(ArmT.seed_price("rose", g9.unlocked) == 12 and ArmT.seed_price("daisy", g9.unlocked) == 6, "contraband seeds cost 6 more")
	check(g9.notes == 4, "the sale pays 4 requisition notes")
	check(not g9.buy_seed("rose", 12), "4 notes can't buy a 12-note crate")
	g9.notes = 12
	check(g9.buy_seed("rose", 12) and g9.notes == 0, "a crate spends notes")
	check(g9.seeds.get("rose", 0) >= 1 and "rose" in g9.unlocked, "a crate gives a seed and unlocks it for the year")
	# evolution drops a seed
	var g10 = blank()
	var ev = put(g10, Vector2i(2, 2), "daisy", "S")
	ev.still = 50
	var before: int = g10.seeds.get("daisy", 0)
	g10.end_day() if g10.act("stone", Vector2i(5, 5)) else null
	check(g10.seeds.get("daisy", 0) == before + 1, "an evolution shakes out a seed of its kind")
	# night preview matches the night
	var g11 = blank()
	var w1 = put(g11, Vector2i(2, 2), "thistle", "B")
	put(g11, Vector2i(3, 2), "daisy", "S")
	var dry = put(g11, Vector2i(0, 5), "rose", "S")
	dry.water = 0
	dry.wilt = 1
	g11.act("stone", Vector2i(5, 0))
	var pv: Dictionary = g11.night_preview()
	check(pv.fights.size() == 1 and pv.fights[0][2] == Vector2i(2, 2), "preview: the thistle is favoured in its fight")
	check(Vector2i(0, 5) in pv.thirsty, "preview: the dry rose dies of thirst")
	check(g11.at(Vector2i(0, 5)).type == "plant", "preview changes nothing")
	g11.end_day()
	check(g11.at(Vector2i(0, 5)).type == "grave", "and the night agrees")
	print("feature failures: %d" % fails)
	quit(1 if fails > 0 else 0)
