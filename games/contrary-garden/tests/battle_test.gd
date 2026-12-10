extends SceneTree
## Grid auto-battle rules checks.
const B := preload("res://scripts/battle/battle_rules.gd")
var fails := 0

func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("FAIL ", what)

func _init() -> void:
	var b = B.new()
	b.setup(7, "grimgor", ["sow_daisy", "sow_daisy", "sow_daisy", "sow_daisy", "sow_daisy", "overgrow", "sow_amp_lily", "fuse"])
	ok(b.side[0].hand.size() == 5, "5 cards to start")
	ok(b.side[0].water == 4, "4 water in round 1")
	var i: int = b.side[0].hand.find("sow_daisy")
	ok(b.play(0, i, Vector2i(2, 0)) == "sow", "sow on soil")
	i = b.side[0].hand.find("sow_daisy")
	ok(b.play(0, i, Vector2i(2, 0)) == "merge", "sow on twin merges")
	ok(b.at(0, Vector2i(2, 0)).stage == 1, "merge climbs a stage")
	ok(b.play(0, 0, Vector2i(9, 9)) == "", "outside refused")
	# flowers: immortal to plants, environment cards remove them
	var c = B.new()
	c.setup(3, "vex")
	c.put(0, Vector2i(0, 0), c._new_plant("amp_lily"))
	c.put(0, Vector2i(1, 0), c._new_plant("thistle"))
	c.put(1, Vector2i(1, 0), c._new_plant("thistle"))
	ok(c.stats(0, Vector2i(1, 0)).atk > c.stats(1, Vector2i(1, 0)).atk, "amp lily buffs a neighbour")
	c.side[1].hand = ["reaper"]
	c.side[1].water = 5
	ok(c.can_play(1, "reaper", Vector2i(0, 0)), "reaper targets a rival flower")
	ok(not c.can_play(1, "reaper", Vector2i(1, 0)), "reaper does not target plants")
	c.side[0].hand.clear()
	c.side[1].hand.clear()
	c.fight()
	var hit_flower := false
	for e in c.log:
		if e.kind in ["hit", "ult_hit"] and e.to == c.at(0, Vector2i(0, 0)).get("uid", -1):
			hit_flower = true
	ok(not hit_flower, "plants never hit flowers")
	# survivors grow; the dead leave
	ok(c.round_i == 1 or c.phase == "over", "round advanced")
	# giants and Overgod
	var g = B.new()
	g.setup(5, "kettlebrand")
	var p := g._new_plant("fern")
	p.stage = 2
	g.tiles = {Vector2i(2, 1): "altar"}
	g.put(0, Vector2i(2, 1), p)
	for k in 6:
		g._climb(p, true)
	ok(p.stage == 5, "six merges past Final make a God (got %d)" % p.stage)
	g.side[1].grid[0] = g._new_plant("daisy")
	g.side[0].hand.clear()
	g.side[1].hand.clear()
	g.fight()
	ok(g.overgod == 0 and g.phase == "over" and g.winner == 0, "a God that survives a fight raises its Overgod")
	# archetype swap of banner species
	var d: Array = B.archetype_deck("doom")
	ok(not ("sow_pitcher" in d), "pitcher swapped when not owned")
	ok("sow_pitcher" in B.archetype_deck("doom", ["pitcher"]), "pitcher kept when owned")
	# a full match always ends
	for s in 30:
		var m = B.new()
		m.setup(100 + s, B.RIVALS.keys()[s % 4], B.archetype_deck(B.ARCHETYPES.keys()[s % 4]))
		var guard := 0
		while m.phase != "over" and guard < 10:
			guard += 1
			m.bot_plan(0)
			m.end_planting()
		ok(m.phase == "over", "match %d ends" % s)
	# tiles: hedge/pond can't be sown, moss on a grave starts Grown, compost grows two stages
	var h = B.new()
	h.setup(9, "vex")
	h.tiles = {Vector2i(0, 0): "pond", Vector2i(1, 0): "compost", Vector2i(4, 2): "altar"}
	h.side[0].hand = ["sow_moss", "sow_daisy"]
	h.side[0].water = 8
	ok(not h.can_play(0, "sow_moss", Vector2i(0, 0)), "no sowing on a pond")
	h.side[0].graves[Vector2i(2, 2)] = true
	h.play(0, 0, Vector2i(2, 2))
	ok(h.at(0, Vector2i(2, 2)).stage == 1, "moss on a grave starts Grown")
	h.play(0, 0, Vector2i(1, 0))
	h.side[1].hand.clear()
	h.put(1, Vector2i(4, 2), h._new_plant("hush_tulip"))
	h.fight()
	var d0 = h.at(0, Vector2i(1, 0))
	ok(d0.is_empty() or d0.stage == 2, "compost grows a survivor two stages")
	print("battle_test: %d failures" % fails)
	quit()
