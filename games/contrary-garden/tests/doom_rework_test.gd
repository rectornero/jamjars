extends SceneTree
## Overgrowth card rework (22 Dec, Nero "A: Rework them, then rebalance"): every reworked card does what its new
## text says, on the sideways board (8 lanes x 2 rows, shared middle row). Worth numbers: tests/card_value_sim.gd.
## Run: godot --headless --path . -s tests/doom_rework_test.gd
var B
var fails := 0
func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("FAIL %s" % what)

func fresh() -> Object:
	var R = B.new()
	R.level = 1
	R.player_arch = "doom"
	R.setup(777, "grimgor", B.archetype_deck("doom", B.SWAP.keys()))
	for s in 2:
		for q in R.plants(s):
			R.put(s, q, {})
		R.side[s].water = 20
		R.side[s].graves.clear()
		R.side[s].weeds.clear()
	R.side[0].hand = []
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

func _init() -> void:
	B = load("res://scripts/battle/battle_rules.gd")
	B.SHOWDOWN = false
	B.LONG_GAME = false
	B.DUEL20 = true
	B.ROWS = 2
	B.COLS = 8
	B.SHARED = true
	var back: int = B.ROWS - 1
	var R
	# costs
	ok(B.cost("sow_amp_lily") == 0, "amp lily costs 0")
	ok(B.cost("graft") == 1, "graft costs 1")
	ok(B.cost("xp_seed_vault") == 0 and B.cost("xp_rain_barrel") == 0, "seed vault + rain barrel cost 0")
	ok(B.cost("dc_rootstock") == 0 and B.cost("dc_transplant") == 0 and B.cost("dc_deep_well") == 0, "rootstock, transplant, deep well cost 0")
	ok(B.cost("dc_heartroot") == 1, "heartroot costs 1")
	ok(str(B.RARITY.get("xp_sun_gap", "")) == "silver", "sun gap stays silver")
	# Amp Lily: +2 attack to its lane and the lanes beside it (the diagonal front squares too), not 2 lanes away
	R = fresh()
	plant(R, 0, Vector2i(3, back), "amp_lily")
	var diag := plant(R, 0, Vector2i(4, 0), "fern")
	var far := plant(R, 0, Vector2i(5, 0), "fern")
	var a_diag: int = int(R.stats(0, Vector2i(4, 0)).atk)
	var a_far: int = int(R.stats(0, Vector2i(5, 0)).atk)
	R.put(0, Vector2i(3, back), {})
	ok(a_diag - int(R.stats(0, Vector2i(4, 0)).atk) == 2, "amp lily +2 attack on the diagonal (%d)" % (a_diag - int(R.stats(0, Vector2i(4, 0)).atk)))
	ok(a_far == int(R.stats(0, Vector2i(5, 0)).atk), "amp lily doesn't reach two lanes away")
	# Requiem Orchid unchanged: touching squares only
	ok(not ("ward" in B.LANE_FLOWERS), "requiem orchid keeps its touching reach")
	# Graft: the deck keeps its copy
	R = fresh()
	var g := plant(R, 0, Vector2i(2, 0), "fern")
	var n0: int = (R.side[0].pile + R.side[0].discard).count("sow_fern")
	ok(n0 > 0, "a fern is left in the deck")
	ok(playc(R, "graft", Vector2i(2, 0)) != "", "graft plays")
	ok(int(g.stage) == 1, "graft climbs one stage")
	ok((R.side[0].pile + R.side[0].discard).count("sow_fern") == n0, "graft leaves the copy in the deck")
	# Seed Vault: a plant into the hand, no water back
	R = fresh()
	plant(R, 0, Vector2i(2, 0), "fern")
	var w0: int = int(R.side[0].water)
	var h0: int = R.side[0].hand.size()
	ok(playc(R, "xp_seed_vault", Vector2i(0, back)) == "search", "seed vault searches")
	ok(R.side[0].hand.size() == h0 + 1 and int(R.side[0].water) == w0, "seed vault: +1 card, water unchanged")
	# Transplant: swaps with a flower, climbs a stage (Final at most), +3 health for the match
	R = fresh()
	var t := plant(R, 0, Vector2i(1, 0), "fern")
	plant(R, 0, Vector2i(1, back), "requiem_orchid")
	ok(playc(R, "dc_transplant", Vector2i(1, 0)) == "move", "transplant swaps with a flower")
	ok(R.at(0, Vector2i(1, back)) == t and int(t.stage) == 1 and int(t.get("perm_hp", 0)) == 3, "transplant: moved, Grown, +3 health")
	var t2 := plant(R, 0, Vector2i(2, 0), "fern", 2)
	playc(R, "dc_transplant", Vector2i(2, 0))
	ok(int(t2.stage) == 2, "transplant never lifts past Final")
	# Rootstock: +3 a stage, growing with the plant
	R = fresh()
	var r := plant(R, 0, Vector2i(1, 0), "fern")
	var hp0: int = int(R.stats(0, Vector2i(1, 0)).hp)
	playc(R, "dc_rootstock", Vector2i(1, 0))
	ok(int(R.stats(0, Vector2i(1, 0)).hp) == hp0 + 3, "rootstock +3 on a seedling")
	# Heartroot works on a seedling now
	R = fresh()
	plant(R, 0, Vector2i(1, 0), "fern")
	ok(playc(R, "dc_heartroot", Vector2i(1, 0)) != "", "heartroot on a seedling")
	# Patches reach: Deep Roots its lane, Root Bed / Twin Bed the lanes beside it
	B.PATCHES = true
	R = fresh()
	R.side[0]["patches"] = {Vector2i(3, back): "pt_deep_roots", Vector2i(6, back): "pt_root_bed"}
	ok(R.patch_reach(0, Vector2i(3, 0), "pt_deep_roots") and not R.patch_reach(0, Vector2i(4, 0), "pt_deep_roots"), "deep roots holds its lane only")
	ok(R.patch_reach(0, Vector2i(7, 0), "pt_root_bed") and not R.patch_reach(0, Vector2i(4, 0), "pt_root_bed"), "root bed reaches the lanes beside it")
	ok(not R.patch_reach(1, Vector2i(6, 0), "pt_root_bed"), "a patch only helps its owner")
	B.PATCHES = false
	print("doom_rework_test: %s (%d fails)" % ["OK" if fails == 0 else "FAILED", fails])
	quit()
