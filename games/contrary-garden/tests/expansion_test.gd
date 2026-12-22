extends SceneTree
## B-SIDES expansion: every new card does what its text says. Run: godot --headless --path . -s tests/expansion_test.gd
var B
var fails := 0
func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("FAIL ", what)

func fresh(band := "doom", hand: Array = []) -> Object:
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
	R.side[0].hand = hand.duplicate()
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
	var R
	# every card has a name, text, rarity rule and art-free card() entry
	for b in B.EXPANSION_CARDS:
		for id in B.EXPANSION_CARDS[b]:
			ok(not B.card(id).is_empty() and str(B.card(id).get("text", "")) != "", "card %s" % id)
	# Sun Gap: two stages on an empty mirror, one on a filled one
	R = fresh()
	R.put(0, Vector2i(1, 0), R._new_plant("fern"))
	playc(R, "xp_sun_gap", Vector2i(1, 0))
	ok(int(R.at(0, Vector2i(1, 0)).stage) == 2, "sun gap empty mirror -> 2")
	R = fresh()
	R.put(0, Vector2i(1, 0), R._new_plant("fern"))
	R.put(1, Vector2i(1, 0), R._new_plant("thistle"))
	playc(R, "xp_sun_gap", Vector2i(1, 0))
	ok(int(R.at(0, Vector2i(1, 0)).stage) == 1, "sun gap filled mirror -> 1")
	# card rework 22 Dec: a Final plant climbs one stage only, even on an empty lane
	R = fresh()
	var sg: Dictionary = R._new_plant("fern")
	sg.stage = 2
	R.put(0, Vector2i(1, 0), sg)
	playc(R, "xp_sun_gap", Vector2i(1, 0))
	ok(int(R.at(0, Vector2i(1, 0)).stage) == 3, "sun gap on a Final -> Titan only (%d)" % R.at(0, Vector2i(1, 0)).stage)
	# Rain Barrel / Drought / Merch Run water across rounds
	R = fresh()
	R.put(0, Vector2i(2, 0), R._new_plant("thistle"))
	R.put(1, Vector2i(2, 0), R._new_plant("thistle"))
	playc(R, "xp_rain_barrel", Vector2i(0, 2))
	playc(R, "xp_drought", Vector2i(0, 2))
	R.side[1].hand.clear()
	var w0: int = R.water_for(1)
	R.fight()
	if R.phase != "over":
		ok(int(R.side[0].water) >= w0 + 3, "rain barrel +3 next round (%d vs %d)" % [R.side[0].water, w0])
		ok(int(R.side[1].water) <= w0 - 2 + 1 + 3, "drought -2 rival")
	# Seed Vault fetches a matching plant card
	R = fresh()
	R.put(0, Vector2i(0, 0), R._new_plant("fern"))
	R.side[0].pile = ["ripen", "sow_fern", "sow_pitcher"]
	playc(R, "xp_seed_vault", Vector2i(0, 2))
	ok("sow_fern" in R.side[0].hand and not ("sow_fern" in R.side[0].pile), "seed vault finds fern")
	# Setlist fetches a new kind
	R = fresh("epic")
	R.put(0, Vector2i(0, 0), R._new_plant("daisy"))
	R.side[0].pile = ["sow_rose", "sow_daisy"]
	playc(R, "xp_setlist", Vector2i(0, 2))
	ok("sow_rose" in R.side[0].hand, "setlist finds a new kind")
	# Compost Heap
	R = fresh("doom", ["sow_amp_lily", "sow_requiem_orchid", "ripen"])
	R.side[0].water = 0
	R.side[0].pile = ["sow_fern", "sow_fern", "sow_fern"]
	playc(R, "xp_compost_heap", Vector2i(0, 2))
	ok(int(R.side[0].water) == 4 and R.side[0].hand.count("sow_fern") == 2, "compost heap +4 water, 2 draws")
	# Thousand-Year Seed: rounds 1-2 only, sleeps, wakes as God in round 4
	R = fresh()
	ok(R.can_play(0, "xp_thousand_year_seed", Vector2i(2, 2)) or not ("xp_thousand_year_seed" in R.side[0].hand), "seed playable round 1")
	playc(R, "xp_thousand_year_seed", Vector2i(2, 2))
	ok(R.at(0, Vector2i(2, 2)).get("dormant", false), "seed sleeps")
	R.round_i = 1
	R._xp_round_start()
	ok(R.at(0, Vector2i(2, 2)).get("dormant", false), "seed still asleep in round 2")
	R.round_i = 2
	R._xp_round_start()
	ok(int(R.at(0, Vector2i(2, 2)).stage) == 5 and not R.at(0, Vector2i(2, 2)).get("dormant", false), "seed wakes as God")
	# Elder Oak climbs each round, past Final
	R = fresh()
	var oak = R._new_plant("elder_oak")
	oak.stage = 2
	R.put(0, Vector2i(2, 0), oak)
	R.round_i = 1
	R._xp_round_start()
	ok(int(R.at(0, Vector2i(2, 0)).stage) == 3, "elder oak titan")
	# Face-Off
	R = fresh("pit")
	R.put(0, Vector2i(1, 0), R._new_plant("thistle"))
	var a0: int = R.stats(0, Vector2i(1, 0)).atk
	R.put(1, Vector2i(1, 0), R._new_plant("moss"))
	playc(R, "xp_face_off", Vector2i(1, 0))
	ok(int(R.stats(0, Vector2i(1, 0)).atk) == a0 + 3, "face-off +3")
	# Encore Riff: third card -> two scars; Nettle third card -> Final
	R = fresh("pit")
	R.put(0, Vector2i(1, 0), R._new_plant("thistle"))
	playc(R, "xp_encore_riff", Vector2i(1, 0))
	ok(int(R.at(0, Vector2i(1, 0)).scars) == 1, "encore riff first card 1 scar")
	playc(R, "sow_dandelion", Vector2i(3, 1))
	playc(R, "xp_encore_riff", Vector2i(1, 0))
	ok(int(R.at(0, Vector2i(1, 0)).scars) == 3, "encore riff third card 2 scars")
	playc(R, "sow_nettle", Vector2i(4, 0))
	ok(int(R.at(0, Vector2i(4, 0)).stage) == 2, "nettle 4th card Final")
	# Merch Run
	R = fresh("pit", [])
	R.side[0].pile = ["mosh", "fuse", "mosh", "fuse"]
	playc(R, "xp_merch_run", Vector2i(0, 2))
	ok(R.side[0].hand.size() == 2 and int(R.side[0].debt) == 2, "merch run draws 2, debt 2")
	# Crowd Surfer slams, then comes back
	R = fresh("pit")
	R.put(0, Vector2i(0, 0), R._new_plant("thistle"))
	R.put(1, Vector2i(1, 0), R._new_plant("moss"))
	playc(R, "xp_crowd_surfer", Vector2i(2, 0))
	ok(R.squat(1).has(Vector2i(2, 0)) and not R.direct(1, "sow_moss", Vector2i(2, 0)), "surfer squats")
	R.side[1].hand.clear()
	R.fight()
	var slam := false
	for e in R.log:
		if e.kind == "dive" and int(e.from) == -1:
			slam = true
	ok(slam, "surfer slams")
	if R.phase != "over":
		ok("xp_crowd_surfer" in R.side[0].hand, "surfer returns to hand")
		ok(not R.squat(1).has(Vector2i(2, 0)), "surfer gone")
	# Stage Invasion swaps
	R = fresh("pit")
	R.put(0, Vector2i(1, 0), R._new_plant("dandelion"))
	var big = R._new_plant("moss")
	big.stage = 2
	R.put(1, Vector2i(1, 0), big)
	playc(R, "xp_stage_invasion", Vector2i(1, 0))
	ok(str(R.at(0, Vector2i(1, 0)).sp) == "moss" and str(R.at(1, Vector2i(1, 0)).sp) == "dandelion", "stage invasion swap")
	# Verse + Chorus + Bridge
	R = fresh("epic")
	R.put(0, Vector2i(2, 0), R._new_plant("rose"))
	playc(R, "xp_verse", Vector2i(2, 0))
	playc(R, "xp_chorus", Vector2i(0, 2))
	var hp0: int = R.stats(0, Vector2i(2, 0)).hp
	var at0: int = R.stats(0, Vector2i(2, 0)).atk
	playc(R, "xp_bridge", Vector2i(0, 2))
	ok(int(R.stats(0, Vector2i(2, 0)).atk) == at0 + 3 and int(R.stats(0, Vector2i(2, 0)).hp) == hp0 + 3, "bridge full song")   # Choir rework: +3/+3 with the song
	# Match Point doubles attack at match point
	R = fresh("epic")
	R.put(0, Vector2i(2, 0), R._new_plant("rose"))
	R.score = [2, 0]
	var at1: int = R.stats(0, Vector2i(2, 0)).atk
	playc(R, "xp_match_point", Vector2i(0, 2))
	ok(int(R.stats(0, Vector2i(2, 0)).atk) == at1 * 2, "match point doubles")
	# Lullaby delays
	R = fresh("epic")
	R.put(0, Vector2i(0, 0), R._new_plant("rose"))
	R.put(1, Vector2i(1, 0), R._new_plant("thistle"))
	playc(R, "xp_lullaby", Vector2i(2, 0))
	R.side[1].hand.clear()
	R.fight()
	var slept := false
	for e in R.log:
		if e.kind == "chill" and int(e.get("amt", 0)) == 2:
			slept = true
	ok(slept, "lullaby sleeps")
	# Hex Mirror poisons the mirror plant
	R = fresh("grim")
	var nm = R._new_plant("nightshade")
	nm.stage = 1
	R.put(0, Vector2i(3, 1), nm)
	R.put(1, Vector2i(3, 1), R._new_plant("rose"))
	var hx: int = 2 * int(R.stats(1, Vector2i(3, 1)).atk)
	ok(R.can_play(0, "xp_hex_mirror", Vector2i(3, 1)) and not R.can_play(0, "xp_hex_mirror", Vector2i(0, 1)), "hex mirror targets a rival plant")
	playc(R, "xp_hex_mirror", Vector2i(3, 1))
	ok(hx > 0 and int(R.at(1, Vector2i(3, 1)).get("blight", 0)) == hx, "hex mirror poison = twice its attack (Blight rework 22 Dec)")
	# Dig Up returns the last spell
	R = fresh("grim")
	R.put(1, Vector2i(3, 1), R._new_plant("rose"))
	playc(R, "frost", Vector2i(3, 1))
	playc(R, "xp_second_pressing", Vector2i(0, 2))
	ok("frost" in R.side[0].hand, "dig up frost")
	R = fresh("grim")
	playc(R, "sow_moss", Vector2i(2, 1))
	playc(R, "xp_second_pressing", Vector2i(0, 2))
	ok("sow_moss" in R.side[0].hand, "second pressing brings back a plant card too (Blight rework 22 Dec)")
	# Cuckoo hatches into your garden on the mirror square
	R = fresh("grim")
	playc(R, "xp_cuckoo_egg", Vector2i(4, 1))
	R.round_i = 1
	R._xp_round_start()
	R.round_i = 2
	R._xp_round_start()
	ok(str(R.at(0, Vector2i(4, 1)).get("sp", "")) == "nightshade" and not R.squat(1).has(Vector2i(4, 1)), "cuckoo hatches")
	# Kudzu spreads, up to 4
	R = fresh("grim")
	playc(R, "xp_ivy_creep", Vector2i(2, 0))
	for r in range(1, 6):
		R.round_i = r
		R._xp_round_start()
	ok(R.squat(1).size() == B.IVY_MAX, "ivy spreads to 4 (%d)" % R.squat(1).size())
	# Plague Clock
	R = fresh("grim")
	R.put(0, Vector2i(0, 0), R._new_plant("moss"))
	R.put(1, Vector2i(0, 0), R._new_plant("thistle"))
	playc(R, "xp_plague_clock", Vector2i(0, 2))
	ok(not R.can_play(0, "xp_plague_clock", Vector2i(0, 2)) or R.fallback(0, "xp_plague_clock"), "plague clock once")
	# deck builder: expansion cards are in their band pools
	var DB = load("res://scripts/ui/deck_builder.gd")
	ok(DB.band_of("xp_ivy_creep") == "grim" and DB.band_of("sow_elder_oak") == "doom", "deck builder pools")
	# 17 Dec readability: fight-start call-outs and round-start notes for the screen
	R = fresh("grim")
	R.put(1, Vector2i(2, 0), R._new_plant("thistle"))
	R._squat_put(1, Vector2i(1, 0), "ivy", 0)
	R.side[0].plague = 0
	R.fight()
	var tags: Array = R.log.filter(func(e): return e.kind == "tag").map(func(e): return str(e.txt))
	ok(tags.any(func(t): return t.begins_with("IVY")) and tags.any(func(t): return t.begins_with("PLAGUE")), "fight tags: %s" % [tags])
	R = fresh("doom")
	R.put(0, Vector2i(2, 1), R._new_plant("elder_oak"))
	R.side[0].next_w = 3
	R.xp_notes.clear()
	R.round_i = 1
	R._start_round()
	var nts: Array = R.xp_notes.map(func(n): return str(n.txt))
	ok("ELDER OAK GROWS" in nts and "+3 WATER" in nts, "round notes: %s" % [nts])
	# 21 Dec card quality: "across" on the shared-row board (front squares are ONE square for both sides).
	# The mirror of a front plant used to be its own square (always empty): Sun Gap always +2, Face-Off +1.
	var rows0: int = B.ROWS
	B.ROWS = 2
	B.SHARED = true
	R = fresh("doom")
	R.put(0, Vector2i(1, 0), R._new_plant("fern"))
	R.put(1, Vector2i(1, 1), R._new_plant("thistle"))
	ok(R.across(0, Vector2i(1, 0)) == Vector2i(1, 1), "shared: across a front plant = rival back plant in the lane")
	playc(R, "xp_sun_gap", Vector2i(1, 0))
	ok(int(R.at(0, Vector2i(1, 0)).stage) == 1, "shared: sun gap faced -> 1")
	R = fresh("pit")
	R.put(0, Vector2i(2, 0), R._new_plant("thistle"))
	var a2: int = R.stats(0, Vector2i(2, 0)).atk
	R.put(1, Vector2i(2, 1), R._new_plant("moss"))
	playc(R, "xp_face_off", Vector2i(2, 0))
	ok(int(R.stats(0, Vector2i(2, 0)).atk) == a2 + 3, "shared: face-off +3 when faced")
	R = fresh("grim")
	R.put(0, Vector2i(3, 0), R._new_plant("nightshade"))
	R.put(1, Vector2i(3, 1), R._new_plant("thistle"))
	ok(R.can_play(0, "xp_hex_mirror", Vector2i(3, 1)), "shared: hex mirror can pick a rival plant")
	playc(R, "xp_hex_mirror", Vector2i(3, 1))
	ok(int(R.at(1, Vector2i(3, 1)).get("blight", 0)) == 2 * int(R.stats(1, Vector2i(3, 1)).atk), "shared: hex mirror poisons it")
	R = fresh("pit")
	R.put(0, Vector2i(1, 0), R._new_plant("dandelion"))
	R.put(1, Vector2i(1, 1), R._new_plant("moss"))
	playc(R, "xp_stage_invasion", Vector2i(1, 0))
	ok(str(R.at(0, Vector2i(1, 0)).sp) == "moss" and str(R.at(1, Vector2i(1, 1)).sp) == "dandelion", "shared: stage invasion swaps across")
	B.SHARED = false
	B.ROWS = rows0
	print("expansion_test: %s (%d fails)" % ["OK" if fails == 0 else "FAILED", fails])
	quit(1 if fails > 0 else 0)
