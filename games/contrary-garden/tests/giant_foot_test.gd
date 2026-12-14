extends SceneTree
## Giants take room (Nero 22:52): Colossus 2 squares, God 2x2, plants under go back to hand + water.
const B := preload("res://scripts/battle/battle_rules.gd")
func _init() -> void:
	var fails := 0
	B.SHOWDOWN = false
	B.LONG_GAME = false
	var R = B.new()
	R.level = 1
	R.player_arch = "doom"
	R.setup(5, "mildew", B.archetype_deck("doom", B.SWAP.keys()))
	for q in R.plants(0): R.put(0, q, {})
	R.tiles = {}
	var g = R._new_plant("fern"); g.stage = 3; g.pts = B.giant_need(g) - 1
	R.put(0, Vector2i(1, 1), g)
	R.put(0, Vector2i(2, 1), R._new_plant("thistle"))
	R.put(0, Vector2i(0, 1), R._new_plant("rose"))
	R.side[0].hand = ["overgrow", "sow_daisy"]
	R.side[0].water = 5
	var w0: int = R.side[0].water
	var what: String = R.play(0, 0, Vector2i(1, 1))
	if what != "colossus":
		fails += 1; print("FAIL grow ", what, " stage ", g.stage)
	if g.get("foot", []).size() != 2:
		fails += 1; print("FAIL foot ", g.get("foot", []))
	var kicked: Array = R.side[0].get("kicked", [])
	if kicked.size() != 1:
		fails += 1; print("FAIL kicked ", kicked)
	else:
		var k: Dictionary = kicked[0]
		if not (("sow_" + k.sp) in R.side[0].hand):
			fails += 1; print("FAIL not in hand ", R.side[0].hand)
		var spent: int = B.card("overgrow").cost
		if R.side[0].water != w0 - spent + int(k.water) or int(k.water) <= 0:
			fails += 1; print("FAIL water ", R.side[0].water, " ", w0, " ", k)
		var cov: Vector2i = k.from
		if R.plantable(0, cov) or R.anchor(0, cov) != Vector2i(1, 1):
			fails += 1; print("FAIL cover ", cov)
		if R.direct(0, "sow_daisy", cov):
			fails += 1; print("FAIL can sow under giant")
	# God: 2x2
	g.pts = B.giant_need(g) - 1
	R.put(0, Vector2i(1, 2), R._new_plant("daisy"))
	R.side[0].hand = ["overgrow"]
	R.side[0].water = 5
	what = R.play(0, 0, Vector2i(1, 1))
	if what != "god" or g.get("foot", []).size() != 4:
		fails += 1; print("FAIL god ", what, " ", g.get("foot", []))
	for o in g.get("foot", []):
		var q: Vector2i = Vector2i(1, 1) + o
		if q != Vector2i(1, 1) and not R.at(0, q).is_empty():
			fails += 1; print("FAIL god square not cleared ", q)
	if R.free_soil(0).size() != 15 - 4 - R.plants(0).size() + 1:
		fails += 1; print("FAIL free soil ", R.free_soil(0).size(), " plants ", R.plants(0).size())
	# whole matches still finish
	for sd in 8:
		var M = B.new()
		M.setup(100 + sd, ["mildew", "kettlebrand", "vex", "grimgor"][sd % 4], B.archetype_deck(["doom", "pit", "epic", "grim"][sd % 4], B.SWAP.keys()))
		var n := 0
		while M.phase != "over" and n < 40:
			n += 1
			M.bot_plan(0)
			M.end_planting()
		if M.phase != "over":
			fails += 1; print("FAIL match stuck ", sd)
		for s in 2:
			for p in M.plants(s):
				for q in M.foot(s, p):
					if q != p and not M.at(s, q).is_empty():
						fails += 1; print("FAIL overlap ", s, p, q)
	print("giant_foot_test: %d failures" % fails)
	quit()
