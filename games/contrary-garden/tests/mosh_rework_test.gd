extends SceneTree
## Mosh card rework (22 Dec, Nero "A: Rework them, then rebalance"): the reworked cards do what their text says,
## on the wide board (2 rows, 8 lanes, shared front row). Run: godot --headless --path . -s tests/mosh_rework_test.gd
var B
var fails := 0
func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("FAIL ", what)

func fresh(band := "pit") -> Object:
	var R = B.new()
	R.level = 1
	R.player_arch = band
	R.setup(777, "grimgor", B.archetype_deck(band, B.SWAP.keys()))
	if R.phase == "patches":
		R.end_patches()
	for s in 2:
		for q in R.plants(s):
			R.put(s, q, {})
		R.side[s].water = 20
		R.side[s].hand = []
	return R

func playc(R, id: String, p: Vector2i, s := 0) -> String:
	if not (id in R.side[s].hand):
		R.side[s].hand.append(id)
	return R.play(s, R.side[s].hand.find(id), p)

func _init() -> void:
	B = load("res://scripts/battle/battle_rules.gd")
	B.SHOWDOWN = false
	B.LONG_GAME = false
	B.DUEL20 = true
	B.ROWS = 2
	B.COLS = 8
	B.SHARED = true
	B.WINS = 3
	# water costs
	var costs := {"mosh": 0, "ld_pit": 1, "death_wall": 1, "stage_dive": 0, "sow_riot_poppy": 0, "xp_face_off": 0,
		"xp_crowd_surfer": 1, "xp_stage_invasion": 2, "sow_nettle": 3, "dc_shove": 0, "dc_headbang": 0, "dc_trophy_belt": 0, "dc_pit_opener": 0}
	for id in costs:
		ok(B.cost(id) == int(costs[id]), "%s costs %d (is %d)" % [id, costs[id], B.cost(id)])
	ok(int(B.UNIT.nettle.hp) == 6, "nettle 6 health")
	var R
	# Riot Poppy: +1 attack, no health lost
	R = fresh()
	R.put(0, Vector2i(2, 1), R._new_plant("thistle"))
	var st0: Dictionary = R.stats(0, Vector2i(2, 1))
	R.put(0, Vector2i(3, 1), R._new_plant("riot_poppy"))
	var st1: Dictionary = R.stats(0, Vector2i(2, 1))
	ok(int(st1.atk) >= int(st0.atk) + 1, "poppy +1 attack (%d -> %d; Mosh bandmates count too)" % [st0.atk, st1.atk])
	ok(int(st1.hp) == int(st0.hp) - 1, "poppy -1 health")
	# Wall of Death: every fighter of yours (front and back) takes a scar; flowers don't
	R = fresh()
	R.put(0, Vector2i(1, 0), R._new_plant("thistle"))
	R.put(0, Vector2i(5, 1), R._new_plant("rose"))
	R.put(0, Vector2i(6, 1), R._new_plant("riot_poppy"))
	playc(R, "death_wall", Vector2i(1, 0))
	ok(int(R.at(0, Vector2i(1, 0)).scars) == 1 and int(R.at(0, Vector2i(5, 1)).scars) == 1, "wall of death scars every fighter")
	ok(int(R.at(0, Vector2i(6, 1)).scars) == 0, "wall of death skips flowers")
	# Face-Off: +3 attack and +3 health while a rival stands across, for the match
	R = fresh()
	R.put(0, Vector2i(2, 1), R._new_plant("thistle"))
	var f0: Dictionary = R.stats(0, Vector2i(2, 1))
	playc(R, "xp_face_off", Vector2i(2, 1))
	var f1: Dictionary = R.stats(0, Vector2i(2, 1))
	ok(int(f1.atk) == int(f0.atk) and int(f1.hp) == int(f0.hp), "face-off: nothing with nobody across")
	R.put(1, Vector2i(2, 1), R._new_plant("rose"))
	var f2: Dictionary = R.stats(0, Vector2i(2, 1))
	ok(int(f2.atk) == int(f0.atk) + 3 and int(f2.hp) == int(f0.hp) + 3, "face-off +3/+3 while faced")
	ok(not R.direct(0, "xp_face_off", Vector2i(2, 1)), "face-off once per plant")
	# Stage Invasion: swaps with the rival's biggest fighter, even outside the lane
	R = fresh()
	R.put(0, Vector2i(1, 1), R._new_plant("thistle"))
	R.put(1, Vector2i(1, 1), R._new_plant("rose"))
	var big: Dictionary = R._new_plant("burdock")
	big.stage = 3
	R.put(1, Vector2i(6, 1), big)
	playc(R, "xp_stage_invasion", Vector2i(1, 1))
	ok(str(R.at(0, Vector2i(1, 1)).get("sp", "")) == "burdock", "invasion brings back the biggest rival")
	ok(str(R.at(1, Vector2i(6, 1)).get("sp", "")) == "thistle", "invader lands where the biggest stood")
	ok(str(R.at(1, Vector2i(1, 1)).get("sp", "")) == "rose", "the plant across stays")
	# Pit Opener: lasts the match (still on after a round), once per match
	R = fresh()
	R.put(0, Vector2i(2, 1), R._new_plant("thistle"))
	R.put(1, Vector2i(2, 1), R._new_plant("thistle"))
	playc(R, "dc_pit_opener", Vector2i(0, 1))
	ok(bool(R.side[0].get("opener", false)), "pit opener on")
	R.side[1].hand.clear()
	R.fight()
	if R.phase != "over":
		ok(bool(R.side[0].get("opener", false)), "pit opener still on next round")
		ok(not R.direct(0, "dc_pit_opener", Vector2i(0, 1)), "pit opener once per match")
	# Headbang: a knockout gives a scar as well
	R = fresh()
	R.put(0, Vector2i(2, 1), R._new_plant("thistle"))
	playc(R, "dc_headbang", Vector2i(2, 1))
	var c: Dictionary = R.at(0, Vector2i(2, 1))
	ok(int(c.scars) == 1, "headbang scars at once")
	var src := {"uid": c.uid, "side": 0, "pos": Vector2i(2, 1), "hp": 5, "max_hp": 10, "atk": 3, "bang": true}
	R.DC.on_ko(R, [src], src, {"uid": -5, "side": 1}, 1)
	ok(int(c.scars) == 2 and int(src.atk) == 6, "headbang knockout: +3 now and another scar")
	# Pit Boss: a scar and +5 health this round
	R = fresh()
	R.put(0, Vector2i(2, 1), R._new_plant("thistle"))
	playc(R, "ld_pit", Vector2i(2, 1))
	ok(int(R.at(0, Vector2i(2, 1)).scars) == 1 and int(R.at(0, Vector2i(2, 1)).boost_hp) == 5, "pit boss: scar, +5 health")
	# Shove: the shoved plant starts 4 ticks late
	R = fresh()
	R.put(1, Vector2i(4, 0), R._new_plant("thistle"))
	playc(R, "dc_shove", Vector2i(4, 0))
	ok(int(R.at(1, Vector2i(4, 1)).frost) >= 4, "shove: 4 ticks late")
	print("mosh_rework_test: %d failures" % fails)
	quit(1 if fails > 0 else 0)
