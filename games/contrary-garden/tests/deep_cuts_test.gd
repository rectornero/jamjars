extends SceneTree
## DEEP CUTS expansion (21 Dec): every new card does what its text says, on the upright board (5x3) and on the
## sideways board with the shared middle row (8 lanes x 2 rows).
## Run: godot --headless --path . -s tests/deep_cuts_test.gd
var B
var fails := 0
var lay := ""
func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("FAIL [%s] %s" % [lay, what])

func fresh(band := "doom", hand: Array = []) -> Object:
	var R = B.new()
	R.level = 1
	R.player_arch = band
	R.setup(777, "grimgor", B.archetype_deck(band, B.SWAP.keys()))
	for s in 2:
		for q in R.plants(s):
			R.put(s, q, {})
		R.side[s].water = 20
		R.side[s].graves.clear()
		R.side[s].weeds.clear()
	R.side[0].hand = hand.duplicate()
	R.side[1].hand.clear()
	R.tiles.clear()
	R.tiles[Vector2i(B.COLS / 2, B.ROWS - 1)] = "altar"
	return R

func playc(R, id: String, p: Vector2i, s := 0) -> String:
	if not (id in R.side[s].hand):
		R.side[s].hand.append(id)
	return R.play(s, R.side[s].hand.find(id), p)

func plant(R, s: int, p: Vector2i, sp: String, stage := 0) -> Dictionary:
	var c: Dictionary = R._new_plant(sp)
	c.stage = stage
	R.put(s, p, c)
	return c

## Fight once; the round that follows starts with an empty rival hand (no bot moves in tests).
func fight(R) -> void:
	R.side[1].hand.clear()
	R.fight()

func tags(R) -> Array:
	var out: Array = []
	for e in R.log:
		if str(e.get("kind", "")) == "tag":
			out.append(str(e.txt))
	return out

func run_layout(wide: bool) -> void:
	lay = "wide" if wide else "tall"
	B.ROWS = 2 if wide else 3
	B.COLS = 8 if wide else 5
	B.SHARED = wide
	var back: int = B.ROWS - 1
	var R
	var c: Dictionary
	for b in B.DC.CARDS:
		for id in B.DC.CARDS[b]:
			ok(not B.card(id).is_empty() and str(B.card(id).get("text", "")) != "", "card %s" % id)
	# Late Bloom: next round +1 stage (card rework 22 Dec: no water loan)
	R = fresh()
	c = plant(R, 0, Vector2i(1, 0), "fern")
	plant(R, 1, Vector2i(1, back), "thistle")
	ok(playc(R, "dc_late_bloom", Vector2i(1, 0)) != "", "late bloom plays")
	var st0: int = int(c.stage)
	fight(R)
	var c2: Dictionary = R.at(0, Vector2i(1, 0))
	if not c2.is_empty():
		ok(int(c2.stage) >= st0 + 1, "late bloom climbs (%d -> %d)" % [st0, c2.stage])
	var wexp: int = R.water_for(R.round_i) + (3 if R.underdog == 0 else 0)
	ok(int(R.side[0].water) == wexp, "late bloom costs no water next round (%d vs %d)" % [R.side[0].water, wexp])
	# Rootstock: +3 health, +3 more per stage, for good
	R = fresh()
	c = plant(R, 0, Vector2i(1, 0), "fern", 1)
	var h0 = int(R.stats(0, Vector2i(1, 0)).hp)
	playc(R, "dc_rootstock", Vector2i(1, 0))
	ok(int(R.stats(0, Vector2i(1, 0)).hp) == h0 + 6, "rootstock +6 on Grown (%d -> %d)" % [h0, R.stats(0, Vector2i(1, 0)).hp])
	R._climb(c, true)
	ok(int(R.stats(0, Vector2i(1, 0)).hp) >= h0 + 9, "rootstock grows with the plant (%d)" % R.stats(0, Vector2i(1, 0)).hp)
	# Transplant: front <-> back
	R = fresh()
	c = plant(R, 0, Vector2i(2, 0), "daisy")
	var cb = plant(R, 0, Vector2i(2, back), "thistle")
	ok(playc(R, "dc_transplant", Vector2i(2, 0)) == "move", "transplant plays")
	ok(R.at(0, Vector2i(2, back)) == c and R.at(0, Vector2i(2, 0)) == cb, "transplant swapped")
	# Deep Well: +1 health +1 attack for the match per water you had as you played it
	R = fresh()
	c = plant(R, 0, Vector2i(1, 0), "thistle")
	R.side[0].water = 4
	var s0: Dictionary = R.stats(0, Vector2i(1, 0))
	playc(R, "dc_deep_well", Vector2i(1, 0))
	var s1: Dictionary = R.stats(0, Vector2i(1, 0))
	ok(int(s1.hp) == int(s0.hp) + 4 and int(s1.atk) == int(s0.atk) + 4, "deep well with 4 water -> +4/+4 (%s -> %s)" % [s0, s1])
	# Heartroot: gets back up (every fight since the card rework)
	R = fresh()
	c = plant(R, 0, Vector2i(1, 0), "fern", 1)
	playc(R, "dc_heartroot", Vector2i(1, 0))
	for x in 3:
		plant(R, 1, Vector2i(x, back), "thistle", 2)
	fight(R)
	ok("HEARTROOT: BACK UP!" in tags(R), "heartroot rises: %s" % [tags(R)])
	ok(int(c.get("heart", 0)) == 1, "heartroot stays for the next fight")
	# Pilgrimage: walks onto the Altar, +2 stages
	R = fresh()
	c = plant(R, 0, Vector2i(0, 0), "fern")
	var al: Vector2i = Vector2i(B.COLS / 2, back)
	ok(playc(R, "dc_pilgrimage", Vector2i(0, 0)) != "", "pilgrimage plays")
	ok(R.at(0, al) == c and int(c.stage) == 2, "pilgrimage on the altar, Final (%d)" % c.stage)
	# Shove: rival plant one row back, frees the front square (shared square on the wide board)
	R = fresh("pit")
	var f = plant(R, 1, Vector2i(3, 0), "moss")
	ok(playc(R, "dc_shove", Vector2i(3, 0)) == "uproot", "shove plays")
	ok(R.at(1, Vector2i(3, 1)) == f and R.at(1, Vector2i(3, 0)).is_empty() and int(f.frost) >= 2, "shoved back + late")
	if wide:
		ok(R.can_play(0, "sow_thistle", Vector2i(3, 0)) or R.direct(0, "sow_thistle", Vector2i(3, 0)), "shared square free after shove")
	# Headbang + Trophy Belt: knockouts
	R = fresh("pit")
	c = plant(R, 0, Vector2i(1, 0), "thistle", 2)
	ok(playc(R, "dc_headbang", Vector2i(1, 0)) != "", "headbang plays")
	ok(playc(R, "dc_trophy_belt", Vector2i(1, 0)) != "", "belt plays")
	plant(R, 1, Vector2i(1, back), "fern")
	plant(R, 1, Vector2i(2, back), "fern")
	var sc0 = int(c.scars)
	fight(R)
	ok("HEADBANG +3" in tags(R), "headbang tag: %s" % [tags(R)])
	ok(int(R.at(0, Vector2i(1, 0)).get("scars", 0)) > sc0 or int(c.scars) > sc0, "trophy belt scar")
	# Pit Call: draws one per earlier card
	R = fresh("pit")
	plant(R, 0, Vector2i(1, 0), "thistle")
	playc(R, "mosh", Vector2i(1, 0))
	playc(R, "mosh", Vector2i(1, 0))
	var hs: int = R.side[0].hand.size()
	playc(R, "dc_pit_call", Vector2i(0, back))
	ok(R.side[0].hand.size() == hs + 2, "pit call draws 2 (%d -> %d)" % [hs, R.side[0].hand.size()])
	# Pit Opener: front row hits across
	R = fresh("pit")
	plant(R, 0, Vector2i(1, 0), "thistle", 1)
	plant(R, 1, Vector2i(1, back), "moss")
	ok(playc(R, "dc_pit_opener", Vector2i(0, back)) == "mosh", "pit opener plays")
	fight(R)
	ok("PIT OPENER!" in tags(R), "pit opener hits")
	# King of the Pit
	R = fresh("pit")
	c = plant(R, 0, Vector2i(1, 0), "thistle", 1)
	playc(R, "dc_king_of_the_pit", Vector2i(1, 0))
	plant(R, 1, Vector2i(1, back), "nightshade", 1)
	fight(R)
	ok("KING OF THE PIT" in tags(R), "king tag")
	var poisoned := false
	for e in R.log:
		if str(e.kind) == "poisoned" and int(e.to) == int(c.uid):
			poisoned = true
	ok(not poisoned, "king shrugs off poison")
	# Reprise + Reunion Tour: Pots of Shame
	R = fresh("epic")
	R.side[0].graves[Vector2i(1, 0)] = "rose"
	R.side[0].graves[Vector2i(2, back)] = "flytrap"
	playc(R, "dc_reprise", Vector2i(0, back))
	ok(str(R.at(0, Vector2i(1, 0)).get("sp", "")) == "daisy" and str(R.at(0, Vector2i(2, back)).get("sp", "")) == "daisy", "reprise daisies")
	R = fresh("epic")
	R.side[0].graves[Vector2i(1, 0)] = "rose"
	R.side[0].graves[Vector2i(2, back)] = "flytrap"
	plant(R, 0, Vector2i(3, back), "daisy")
	playc(R, "dc_reunion_tour", Vector2i(0, back))
	ok(str(R.at(0, Vector2i(1, 0)).get("sp", "")) == "rose" and str(R.at(0, Vector2i(2, back)).get("sp", "")) == "flytrap", "reunion tour brings the fallen")
	ok(int(R.at(0, Vector2i(3, back)).charge0) >= 50, "reunion tour charge")
	ok(int(R.at(0, Vector2i(1, 0)).get("stage", 0)) == 1, "reunion tour: back Grown")
	# graves remember who fell
	R = fresh("epic")
	plant(R, 0, Vector2i(1, 0), "rose")
	plant(R, 1, Vector2i(1, back), "thistle", 2)
	fight(R)
	ok(str(R.side[0].graves.get(Vector2i(1, 0), "")) == "rose", "grave keeps the species: %s" % [R.side[0].graves])
	# Last Note: a fall charges everyone
	R = fresh("epic")
	plant(R, 0, Vector2i(1, 0), "daisy")
	plant(R, 0, Vector2i(2, back), "rose", 1)
	playc(R, "dc_last_note", Vector2i(1, 0))
	plant(R, 1, Vector2i(1, back), "thistle", 2)
	fight(R)
	ok("LAST NOTE" in tags(R), "last note")
	# Cover Version
	R = fresh("epic")
	c = plant(R, 0, Vector2i(1, 0), "daisy", 1)
	plant(R, 1, Vector2i(1, back), "moss")
	ok(playc(R, "dc_cover_version", Vector2i(1, 0)) == "fuse", "cover plays")
	ok(str(c.sp) == "moss" and int(c.stage) == 2, "cover -> moss, Final")
	# Backing Vocals: flowers count twice
	R = fresh("epic")
	plant(R, 0, Vector2i(1, 0), "rose")
	plant(R, 0, Vector2i(2, 0), "hush_tulip")
	var hv0 = int(R.stats(0, Vector2i(1, 0)).hp)
	plant(R, 0, Vector2i(0, 0), "thistle")
	hv0 = int(R.stats(0, Vector2i(1, 0)).hp)
	playc(R, "dc_backing_vocals", Vector2i(1, 0))
	ok(int(R.stats(0, Vector2i(1, 0)).hp) == hv0 + 3 + 3, "vocals doubles the tulip (%d -> %d)" % [hv0, R.stats(0, Vector2i(1, 0)).hp])
	# Bellflower tolls
	R = fresh("epic")
	plant(R, 0, Vector2i(1, back), "bellflower")
	plant(R, 0, Vector2i(2, 0), "daisy")
	plant(R, 0, Vector2i(3, 0), "rose")
	plant(R, 1, Vector2i(2, back), "thistle", 2)
	fight(R)
	ok("THE BELL TOLLS" in tags(R), "bellflower tolls")
	# Bad Review / Bootleg Tape
	R = fresh("grim")
	plant(R, 0, Vector2i(1, 0), "moss")
	plant(R, 1, Vector2i(1, back), "moss")
	playc(R, "dc_bad_review", Vector2i(0, back))
	fight(R)
	var lead: int = 1 if R.leader_of(1) != "" else 0
	if R.phase != "over":
		ok(R.side[1].hand.size() == B.HAND_START + lead - 2, "bad review: rival hand %d" % R.side[1].hand.size())
	R = fresh("grim")
	R.side[1].hand = ["ld_doom", "overgrow", "ripen"]
	playc(R, "dc_bootleg_tape", Vector2i(0, back))
	ok("ripen" in R.side[0].hand and R.side[1].hand == ["ld_doom", "overgrow"], "bootleg steals the costliest")
	# Unplugged
	R = fresh("grim")
	f = plant(R, 1, Vector2i(1, 0), "thistle", 1)
	f.scars = 2
	f["xatk"] = 3
	f.boost_hp = 4
	playc(R, "dc_unplugged", Vector2i(1, 0))
	ok(int(f.scars) == 1 and int(f.get("xatk", 0)) == 0 and int(f.get("sour", 0)) == 2 and int(f.boost_hp) == 0 and int(f.frost) >= 1, "unplugged")
	R.round_i += 1
	R._start_round()
	ok(int(f.get("sour", 0)) == 2, "unplugged: -2 attack lasts the match (Blight rework 22 Dec)")
	# Seed of Rot spreads
	R = fresh("grim")
	plant(R, 1, Vector2i(1, 0), "dandelion")
	plant(R, 1, Vector2i(2, 0), "moss")
	plant(R, 0, Vector2i(1, back), "thistle", 2)
	playc(R, "dc_seed_of_rot", Vector2i(1, 0))
	fight(R)
	ok("SEED OF ROT" in tags(R), "seed of rot tag")
	# Mandrake screams
	R = fresh("grim")
	plant(R, 0, Vector2i(2, back), "mandrake")
	plant(R, 1, Vector2i(2, 0), "thistle")
	fight(R)
	ok("MANDRAKE SCREAM" in tags(R), "mandrake")
	# Drop Tuning
	R = fresh("grim")
	plant(R, 1, Vector2i(1, 0), "thistle")
	var w2 = plant(R, 1, Vector2i(2, back), "moss", 2)
	var g = plant(R, 1, Vector2i(4, back), "fern", 3)
	ok(playc(R, "dc_drop_tuning", Vector2i(0, back)) == "uproot", "drop tuning plays")
	ok(R.at(1, Vector2i(1, 0)).is_empty() and int(w2.stage) == 1 and int(g.stage) == 3, "drop tuning: seedling up, final -1, titan holds")
	ok(int(w2.frost) == 2 and int(g.frost) == 0, "drop tuning: dropped plants start late")
	fight(R)
	var chilled := 0
	for e in R.log:
		if str(e.kind) == "chill" and int(e.get("from", 0)) == -1:
			chilled += 1
	ok(chilled >= 1, "drop tuning: the late start shows in the fight (%d)" % chilled)
	# a full match with every Deep Cuts card in both decks runs clean
	for band in ["doom", "pit", "epic", "grim"]:
		for k in 6:
			var M = B.new()
			M.level = 1
			M.player_arch = band
			var d: Array = B.archetype_deck(band, B.SWAP.keys()).slice(0, 12) + B.DC.CARDS[band] + B.DC.CARDS[band]
			var rb: String = ["grim", "epic", "pit", "doom"][["doom", "pit", "epic", "grim"].find(band)]
			var rd: Array = B.archetype_deck(rb, B.SWAP.keys()).slice(0, 12) + B.DC.CARDS[rb] + B.DC.CARDS[rb]
			M.setup(900 + k, ["kettlebrand", "grimgor", "vex", "mildew"][k % 4], d, rd)
			var guard := 0
			while M.phase != "over" and guard < 40:
				guard += 1
				M.bot_plan(0)
				M.end_planting()
			ok(M.phase == "over", "%s match %d ends" % [band, k])

func _init() -> void:
	B = load("res://scripts/battle/battle_rules.gd")
	B.SHOWDOWN = false
	B.LONG_GAME = false
	B.DUEL20 = true
	run_layout(false)
	run_layout(true)
	print("DEEP CUTS TEST: %s (%d fails)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit()
