extends SceneTree
## Grid auto-battle rules checks.
const B := preload("res://scripts/battle/battle_rules.gd")
var fails := 0

func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("FAIL ", what)

func _init() -> void:
	B.LONG_GAME = false   # these are the classic (0.17) rule checks; the long game has tests/long_test.gd
	B.LEADERS_ON = false
	B.DUEL20 = false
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
	ok(c.can_play(1, "reaper", Vector2i(1, 0)), "reaper also takes a rival Seedling (Blight rework 22 Dec)")
	c.at(0, Vector2i(1, 0)).stage = 1
	ok(not c.can_play(1, "reaper", Vector2i(1, 0)), "reaper does not take a Grown plant")
	c.at(0, Vector2i(1, 0)).stage = 0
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
	for k in 3:
		g._climb(p, true)
	ok(p.stage == 5, "three merges past Final make a God (got %d)" % p.stage)
	for fi in B.GOD_HOLD:
		if g.phase == "over":
			break
		g.side[1].grid[0] = g._new_plant("daisy")
		g.side[0].hand.clear()
		g.side[1].hand.clear()
		g.phase = "plant"
		g.fight()
	ok(g.overgod == 0 and g.phase == "over" and g.winner == 0, "a God that holds the Altar for GOD_HOLD fights raises its Overgod")
	# a flower God never raises an Overgod (Nero 15:25)
	var fl = B.new()
	fl.setup(6, "kettlebrand")
	var lily := fl._new_plant("amp_lily")
	lily.stage = 5
	fl.tiles = {Vector2i(2, 1): "altar"}
	fl.put(0, Vector2i(2, 1), lily)
	fl.put(0, Vector2i(1, 0), fl._new_plant("moss"))
	for fi in 3:
		if fl.phase == "over":
			break
		fl.side[1].grid[0] = fl._new_plant("daisy")
		fl.side[0].hand.clear()
		fl.side[1].hand.clear()
		fl.phase = "plant"
		fl.fight()
	ok(fl.overgod != 0, "a flower God on the Altar never raises an Overgod")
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
	# Headliner: in every hand until played, Grown, can't merge, can't grow, lifts neighbours
	var hlb = B.new()
	hlb.setup(11, "vex", ["sow_thistle", "sow_thistle", "sow_thistle", "sow_thistle", "sow_thistle", "sow_thistle", "sow_thistle"], [], {"sp": "thistle", "big": true})
	hlb.tiles.clear()
	ok("hl_thistle" in hlb.side[0].hand, "headliner card in the first hand")
	ok(hlb.play(0, hlb.side[0].hand.find("hl_thistle"), Vector2i(2, 0)) == "headliner", "headliner plays")
	var sorted_ok := true
	for hi in range(1, hlb.side[0].hand.size()):
		if int(B.card(hlb.side[0].hand[hi - 1]).cost) > int(B.card(hlb.side[0].hand[hi]).cost):
			sorted_ok = false
	ok(sorted_ok, "the player's hand is sorted by cost")
	ok(hlb.at(0, Vector2i(2, 0)).stage == 1 and hlb.at(0, Vector2i(2, 0)).hl, "headliner starts Grown")
	ok(not hlb.can_play(0, "sow_thistle", Vector2i(2, 0)) or hlb.fallback(0, "sow_thistle"), "headliner can't merge")
	ok(not hlb.direct(0, "sow_thistle", Vector2i(2, 0)), "sow on headliner is not a merge")
	hlb.put(0, Vector2i(1, 0), hlb._new_plant("thistle"))
	hlb.put(0, Vector2i(4, 2), hlb._new_plant("thistle"))
	var with_hl: Dictionary = hlb.stats(0, Vector2i(1, 0))
	hlb.at(0, Vector2i(2, 0)).hl = false
	var without: Dictionary = hlb.stats(0, Vector2i(1, 0))
	hlb.at(0, Vector2i(2, 0)).hl = true
	ok(with_hl.atk == without.atk + 1 and with_hl.hp == without.hp + 1, "headliner lifts its neighbour")
	hlb.round_i = 1
	hlb._start_round()
	ok(not ("hl_thistle" in hlb.side[0].hand), "a played headliner never comes back")
	var g2 = B.new()
	g2.setup(12, "vex", ["sow_daisy", "sow_daisy", "sow_daisy", "sow_daisy", "sow_daisy", "sow_daisy", "sow_daisy", "sow_daisy"], [], {"sp": "moss"})
	g2.round_i = 1
	g2._start_round()
	ok(g2.side[0].hand.count("hl_moss") == 1, "an unplayed headliner stays in the hand")
	# Fuse: a touching partner of another kind first, else it pulls one from the deck
	var fz = B.new()
	fz.setup(11, "vex", ["sow_thistle", "sow_thistle", "sow_thistle", "sow_thistle", "sow_thistle", "sow_rose", "fuse", "fuse"])
	fz.side[0].hand = ["fuse", "fuse"]
	fz.side[0].pile = ["sow_thistle", "sow_rose", "sow_thistle"]
	fz.side[0].discard = []
	fz.side[0].water = 8
	fz.put(0, Vector2i(2, 0), fz._new_plant("thistle"))
	ok(fz.can_play(0, "fuse", Vector2i(2, 0)), "fuse playable on a lone plant when the deck holds another kind")
	var held: int = fz.side[0].pile.count("sow_rose") + fz.side[0].discard.count("sow_rose")
	ok(fz.play(0, 0, Vector2i(2, 0)) == "fuse" and fz.at(0, Vector2i(2, 0)).sp2 == "rose", "fuse pulls the rose from the deck")
	ok(fz.side[0].pile.count("sow_rose") + fz.side[0].discard.count("sow_rose") == held - 1, "the pulled card leaves the deck")
	fz.put(0, Vector2i(0, 0), fz._new_plant("thistle"))
	ok(not fz.can_play(0, "fuse", Vector2i(0, 0)) or fz.side[0].water < 2, "no other kind left: fuse has no target")
	fz.put(0, Vector2i(1, 0), fz._new_plant("daisy"))
	ok(fz.play(0, 0, Vector2i(0, 0)) == "fuse" and fz.at(0, Vector2i(1, 0)).sp == "daisy" and fz.at(0, Vector2i(1, 0)).stage == 0, "touching partner leaves a seedling")
	print("battle_test: %d failures" % fails)
	quit()
