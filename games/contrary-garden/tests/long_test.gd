extends SceneTree
## Long game + garden war + combos (Nero 14 Dec 18:10-18:36): rule checks.
const B := preload("res://scripts/battle/battle_rules.gd")
var fails := 0
func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("FAIL ", what)
func _init() -> void:
	B.SHOWDOWN = false
	B.LONG_GAME = true
	B.WAR = true
	for band in ["doom", "pit", "epic", "grim"]:
		var d: Array = B.archetype_deck(band, [])
		var d2: Array = B.archetype_deck(band, B.SWAP.keys())
		ok(d2.size() == 25, "%s full deck" % band)
		ok(d.size() == 25, "%s deck has 25 cards (%d)" % [band, d.size()])
		var n := {}
		for id in d:
			n[id] = int(n.get(id, 0)) + 1
		for id in n:
			ok(int(n[id]) <= 2, "%s: at most 2 of %s" % [band, id])
	ok(B.rounds() == 7 and B.to_win() == 4, "best of 7")
	var R = B.new()
	R.level = 1
	R.player_arch = "pit"
	R.setup(11, "kettlebrand", B.archetype_deck("pit", []))
	ok(R.side[0].water == 3, "3 water in round 1 (%d)" % R.side[0].water)
	ok("ld_pit" in R.side[0].hand, "leader in the opening hand")
	ok(R.skull == [B.SKULL_HP, B.SKULL_HP], "Skulled Ones start full")
	# play the leader, fight, next round it is back and the hand grew by the draw
	var h0: int = R.side[0].hand.size()
	R.end_planting()
	if R.phase != "over":
		ok("ld_pit" in R.side[0].hand, "leader back in hand next round")
		ok(R.side[0].hand.size() >= mini(h0 + 3, B.hand_max()) - 1, "hand kept + 3 drawn (%d -> %d)" % [h0, R.side[0].hand.size()])
		ok(R.water_for(1) == 4 and R.water_for(6) == 10, "water ramps 3 -> 10")
	# combos
	var C = B.new()
	C.level = 1
	C.setup(3, "kettlebrand", B.archetype_deck("pit", []))
	for p in C.plants(0):
		C.put(0, p, {})
	C.put(0, Vector2i(1, 0), C._new_plant("thistle"))
	C.put(0, Vector2i(1, 1), C._new_plant("nightshade"))
	C.put(0, Vector2i(1, 2), C._new_plant("sunflower"))
	ok(C.trio(0, 1), "wrestler + shooter + supporter is THE LINE")
	ok(C.combo_bonus(0, Vector2i(1, 0)).line, "the line lights the wrestler")
	C.put(0, Vector2i(4, 0), C._new_plant("moss"))
	ok(C.combo_bonus(0, Vector2i(4, 0)).blight, "a lone grim plant is lit")
	C.put(0, Vector2i(3, 0), C._new_plant("fern"))
	ok(not C.combo_bonus(0, Vector2i(4, 0)).blight, "a touched grim plant is not lone")
	C.put(0, Vector2i(0, 0), C._new_plant("fern"))
	ok(C.paired(0, Vector2i(3, 0)), "two ferns are twins")
	# rot patch
	C.side[1].grid = C.side[1].grid
	for p in C.plants(1):
		C.put(1, p, {})
	C.put(1, Vector2i(2, 1), C._new_plant("thistle"))
	C.side[0].hand = ["rot_patch"]
	C.side[0].water = 5
	ok(C.can_play(0, "rot_patch", Vector2i(2, 0)), "rot patch on empty rival soil")
	C.play(0, 0, Vector2i(2, 0))
	ok(C.side[1].weeds.has(Vector2i(2, 0)), "rotted square blocks sowing")
	ok(C._rot_poison(1, Vector2i(2, 1)) == B.ROT_POISON, "rival plant in the rotted column is poisoned")
	# mosh fuse from hand
	var M = B.new()
	M.level = 1
	M.setup(5, "kettlebrand", B.archetype_deck("pit", []))
	for p in M.plants(0):
		M.put(0, p, {})
	var th := M._new_plant("thistle")
	th.stage = maxi(B.FUSE_MIN, 1)
	M.put(0, Vector2i(2, 0), th)
	M.side[0].hand = ["fuse", "sow_rose"]
	M.side[0].water = 9
	ok(M.mosh_ready(0), "fuse + rose in hand is a mosh combo")
	M.play(0, 0, Vector2i(2, 0))
	var f: Dictionary = M.at(0, Vector2i(2, 0))
	ok(f.sp2 == "rose" and f.get("fh", false), "fused with the rose from the hand (%s)" % f.sp2)
	ok(not ("sow_rose" in M.side[0].hand), "the rose card left the hand")
	# second defeat: leaves, no grave
	var G = B.new()
	G.level = 1
	G.setup(9, "kettlebrand", B.archetype_deck("pit", []))
	for s in 2:
		for p in G.plants(s):
			G.put(s, p, {})
	var weak := G._new_plant("thistle")
	weak["downs"] = 1
	G.put(0, Vector2i(0, 0), weak)
	var big := G._new_plant("moss")
	big.stage = 4
	G.put(1, Vector2i(0, 0), big)
	G.side[0].hand = []
	G.side[1].hand = []
	G.fight()
	ok(G.at(0, Vector2i(0, 0)).is_empty(), "a twice-beaten plant leaves")
	ok(not G.side[0].graves.has(Vector2i(0, 0)), "no grave in the garden war (Nero 18:36)")
	ok(G.last_round.gone.size() == 1, "it walks off after the fight")
	print("long_test: %d failures" % fails)
	quit()
