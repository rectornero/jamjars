extends SceneTree
## Card Run rules (scripts/cards/card_rules.gd). Run: godot --headless --path . -s tests/card_test.gd
const RunT := preload("res://scripts/cards/card_rules.gd")
const CardSim := preload("res://tests/card_sim.gd")
var fails := 0
func ok(cond: bool, what: String) -> void:
	if cond:
		print("ok   " + what)
	else:
		fails += 1
		print("FAIL " + what)
func _run(hand: Array) -> Variant:
	var r = RunT.new()
	r.setup(7)
	r.hand = hand.duplicate()
	return r
func _init() -> void:
	var r = RunT.new()
	r.setup(1)
	ok(r.deck.size() == RunT.STARTER_DECK.size() and r.hand.size() == 3, "starts with the starter deck and a hand of 3")
	ok(r.draw_pile.size() + r.hand.size() == r.deck.size(), "hand comes out of the draw pile")
	# sowing carries its own seed
	r = _run(["sow_daisy", "baptise", "well"])
	ok(r.play(0, Vector2i(2, 2)) != "", "Sow Daisy plays on soil")
	ok(r.at(Vector2i(2, 2)).type == "plant" and r.at(Vector2i(2, 2)).species == "daisy" and r.at(Vector2i(2, 2)).water == RunT.SOW_WATER, "a daisy seedling with 2 water")
	ok(r.touch == 1 and r.hand.size() == 3 and r.discard.size() == 3, "touch 2: the old hand is discarded, a new one dealt")
	r.hand = ["sow_fern", "baptise", "well"]
	ok(r.play(0, Vector2i(2, 2)) == "", "Sow can't go on a plant of another kind")
	ok(r.play(2, Vector2i(2, 3)) != "", "a well goes on soil")
	ok(r.near_well(Vector2i(2, 2)) and not r.near_well(Vector2i(4, 4)), "well reach is 1 step")
	# third touch brings the night
	r.hand = ["baptise", "sow_fern", "well"]
	r.play(1, Vector2i(5, 5))
	ok(r.phase == "offer" and r.day == 1 and r.touch == 0, "the third touch brings the night, then a card offer")
	ok(r.at(Vector2i(2, 2)).water == RunT.SOW_WATER - 1 and r.at(Vector2i(2, 3)).water == RunT.WELL_START + RunT.WELL_REFILL, "a well only pours for a plant short of a drink; +1 a night")
	ok(r.at(Vector2i(5, 5)).water == RunT.SOW_WATER - 1 and r.at(Vector2i(5, 5)).growth == 1, "a watered fern drinks 1 and grows")
	ok(r.offer.size() == 3, "3 cards on offer after a night")
	var n_deck: int = r.deck.size()
	r.take(0)
	ok(r.deck.size() == n_deck + (1 if RunT.card(r.deck[-1]).kind == "active" else 0) and r.phase == "touch", "taking a card adds it and starts the day")
	# growth and fans
	r = _run([])
	var d = r._new_plant("daisy")
	d.water = 3
	r.put(Vector2i(0, 0), d)
	r._grow(Vector2i(0, 0), 1)
	ok(r.at(Vector2i(0, 0)).form == "B", "daisy grows up after 1 growth (B form)")
	ok(r.fans_of(Vector2i(0, 0)) == 1 + 2, "a grown daisy earns base 1 + stage 2 Fans")
	var d2 = r._new_plant("rose")
	d2.water = 1
	r.put(Vector2i(1, 0), d2)
	r._grow(Vector2i(1, 0), 3)
	ok(r.bandmates(Vector2i(0, 0)) == 1, "daisy and rose (both Epic) band")
	ok(r.fans_of(Vector2i(0, 0)) == 4, "band +1")
	var lily = r._new_plant("amp_lily")
	r.put(Vector2i(0, 1), lily)
	r._grow(Vector2i(0, 1), 2)
	ok(r.at(Vector2i(0, 1)).form == "BL" and r.fans_of(Vector2i(0, 0)) == 5, "a blooming Amp Lily adds +1 power beside it")
	ok(r.fans_of(Vector2i(0, 1)) == 0, "flowers earn no Fans themselves")
	# plant roles (8 Dec): each plant changes where you sow it
	r = _run([])
	var th = r._new_plant("thistle"); th.form = "B"; th.growth = 3
	r.put(Vector2i(2, 2), th)
	var nb = r._new_plant("fern")
	r.put(Vector2i(2, 3), nb)
	ok(r.thirst(Vector2i(2, 3)) == 2, "thistle: the plant beside it drinks 1 more")
	ok(r.power(Vector2i(2, 2)) == 6, "thistle: base 4 + grown 2")
	var ns = r._new_plant("nightshade"); ns.form = "B"; ns.growth = 4
	r.put(Vector2i(5, 5), ns)
	ok(r.power(Vector2i(5, 5)) == 2 + 2 + 3, "nightshade: +3 alone")
	var vic = r._new_plant("fern"); vic.water = 3
	r.put(Vector2i(5, 4), vic)
	ok(r.power(Vector2i(5, 5)) == 4, "nightshade: no bonus with a neighbour")
	r._night_only()
	ok(r.at(Vector2i(5, 4)).water == 1, "nightshade poison: its neighbour loses 1 water, then drinks 1")
	r = _run([])
	var fe = r._new_plant("fern"); fe.form = "B"; fe.growth = 4; fe.water = 0
	r.put(Vector2i(0, 0), fe)
	r._night_only(); r._night_only()
	ok(r.at(Vector2i(0, 0)).type == "plant" and r.at(Vector2i(0, 0)).held == 2 and r.power(Vector2i(0, 0)) == 1 + 2 + 2, "fern: grown, drinks nothing, +1 power a night grown")
	r = _run(["sow_moss", "baptise", "well"])
	r.put(Vector2i(1, 1), {"type": "grave", "species": "daisy"})
	ok(r.can_target("sow_moss", Vector2i(1, 1)) and not r.can_target("sow_daisy", Vector2i(1, 1)), "only moss sows on a grave")
	r = _run([])
	var da = r._new_plant("daisy"); da.water = 0; da.wilt = 1
	r.put(Vector2i(3, 3), da)
	var th2 = r._new_plant("thistle"); th2.water = 3
	r.put(Vector2i(4, 3), th2)
	var dying = r._new_plant("fern"); dying.water = 0; dying.wilt = 1
	r.put(Vector2i(0, 0), dying)
	var ro = r._new_plant("rose"); ro.form = "B"; ro.growth = 3; ro.water = 3
	r.put(Vector2i(1, 0), ro)
	r._night_only()
	ok(r.at(Vector2i(3, 3)).type == "grave" and r.at(Vector2i(4, 3)).scars == 1, "daisy martyr: the plant beside it takes a scar")
	ok(r.at(Vector2i(0, 0)).type == "grave" and r.at(Vector2i(1, 0)).scars == 1, "rose: a death beside it is a scar")
	# typed bands
	r = _run([])
	var t1 = r._new_plant("thistle"); t1.form = "B"; t1.growth = 3
	var t2 = r._new_plant("thistle"); t2.form = "B"; t2.growth = 3
	r.put(Vector2i(0, 0), t1); r.put(Vector2i(1, 0), t2)
	ok(r.power(Vector2i(0, 0)) == 4 + 2 + 2, "Pit band: +2 per bandmate")
	var f1 = r._new_plant("fern"); f1.water = 1
	var f2 = r._new_plant("fern"); f2.water = 1
	r.put(Vector2i(4, 4), f1); r.put(Vector2i(4, 5), f2)
	ok(r.thirst(Vector2i(4, 4)) == 0, "Doom band: drinks 1 less")
	var m1 = r._new_plant("moss"); var m2 = r._new_plant("moss")
	r.put(Vector2i(0, 4), m1); r.put(Vector2i(0, 5), m2)
	var e1 = r._new_plant("rose"); e1.water = 0
	var e2 = r._new_plant("daisy"); e2.water = 3
	r.put(Vector2i(3, 0), e1); r.put(Vector2i(3, 1), e2)
	r._night_only()
	ok(r.at(Vector2i(0, 4)).growth == 2, "Grim band: grows 1 extra")
	ok(r.at(Vector2i(3, 0)).wilt == 0, "Epic band: the dry rose drinks from the wet daisy")
	r = _run([])
	for x in 4:
		var e = r._new_plant("daisy"); e.form = "B"; e.growth = 1; e.water = 3
		r.put(Vector2i(x, 0), e)
	ok(r.bandmates(Vector2i(0, 0)) == 3 and r.power(Vector2i(0, 0)) == 1 + 2 + 3, "Epic choir: the end of a 4-chain counts all 3 others")
	# wilting and death
	r = _run([])
	var t = r._new_plant("thistle")
	t.water = 0
	r.put(Vector2i(3, 3), t)
	r._night_only()
	ok(r.at(Vector2i(3, 3)).wilt == 1, "a dry plant wilts")
	r._night_only()
	ok(r.at(Vector2i(3, 3)).type == "grave" and r.deaths == 1, "two wilts in a row and it dies")
	r = _run([])
	t = r._new_plant("thistle")
	t.water = 0
	r.put(Vector2i(3, 3), t)
	var o = r._new_plant("requiem_orchid")
	o.form = "BL"
	o.water = 3
	r.put(Vector2i(3, 2), o)
	r._night_only()
	r._night_only()
	ok(r.at(Vector2i(3, 3)).type == "plant", "a blooming Requiem Orchid keeps the plant beside it alive")
	r.passives.append("second_wind")
	ok(r.wilt_limit() == 3, "Second Wind: 3 wilts to die")
	# shovel feeds
	r = _run(["shovel", "baptise", "well"])
	r.put(Vector2i(1, 1), {"type": "grave", "species": "daisy"})
	var f = r._new_plant("fern")
	r.put(Vector2i(1, 2), f)
	r.play(0, Vector2i(1, 1))
	ok(r.at(Vector2i(1, 1)).type == "soil" and r.at(Vector2i(1, 2)).growth == 1 and r.at(Vector2i(1, 2)).water == RunT.SOW_WATER + 1, "Shovel clears a grave and feeds the plant beside it (+1 grow, +1 drop)")
	# shovel harvests a grown plant
	r = _run(["shovel", "baptise", "well"])
	var hv = r._new_plant("thistle"); hv.form = "B"; hv.growth = 3; hv.water = 3
	r.put(Vector2i(0, 0), hv)
	var pay: int = 2 * r.fans_of(Vector2i(0, 0))
	r.play(0, Vector2i(0, 0))
	ok(pay > 0 and r.week_fans == pay and r.at(Vector2i(0, 0)).type == "soil", "Shovel harvests a grown plant: 2 nights of Fans now (%d)" % pay)
	# sow cards graft onto their own species
	r = _run(["sow_fern", "baptise", "well"])
	var gf = r._new_plant("fern"); gf.water = 1
	r.put(Vector2i(3, 3), gf)
	ok(r.play(0, Vector2i(3, 3)) != "" and r.at(Vector2i(3, 3)).growth == 1 and r.at(Vector2i(3, 3)).water == 2, "Sow Fern on a fern grafts: +1 growth, +1 drop")
	# wells are tanks
	r = _run(["well", "baptise", "baptise"])
	r.put(Vector2i(2, 2), {"type": "grave", "species": "daisy"})
	ok(r.play(0, Vector2i(2, 2)) != "" and r.at(Vector2i(2, 2)).water == RunT.WELL_START, "a well can go on a grave and starts with 4 drops")
	r.play(0, Vector2i(2, 2))
	ok(r.at(Vector2i(2, 2)).water == RunT.WELL_MAX, "Baptise fills a well (max 6)")
	r = _run([])
	r.put(Vector2i(2, 2), {"type": "well", "water": 2})
	for q in [Vector2i(1, 2), Vector2i(3, 2), Vector2i(2, 1)]:
		var dz = r._new_plant("daisy"); dz.water = 0
		r.put(q, dz)
	r._night_only()
	var fed := 0
	for q in [Vector2i(1, 2), Vector2i(3, 2), Vector2i(2, 1)]:
		if r.at(q).get("wilt", 0) == 0:
			fed += 1
	ok(fed == 2 and r.at(Vector2i(2, 2)).water == RunT.WELL_REFILL, "a 2-drop well waters 2 dry daisies, the third wilts")
	# encore is a free touch
	r = _run(["encore", "baptise", "well"])
	r.play(0)
	ok(r.touch == 0 and r.hand.size() == 3, "Encore: the touch count does not move, a new hand is dealt")
	# passives
	r = _run([])
	r.passives.append("roadie")
	r.deal()
	ok(r.hand.size() == 4, "Roadie: 4 cards a touch")
	r.passives.append("drip_line")
	r.put(Vector2i(0, 0), {"type": "well", "water": 4})
	ok(r.near_well(Vector2i(2, 0)) and not r.near_well(Vector2i(2, 1)), "Drip Line: wells reach 2 steps (diamond)")
	# the hint
	r = _run(["sow_thistle", "baptise", "well"])
	var a = r._new_plant("thistle"); a.form = "B"; a.growth = 3; a.water = 3
	r.put(Vector2i(2, 2), a)
	var best: Array = r.best_targets(0)
	var by_band := false
	for p in best:
		if p in [Vector2i(1, 2), Vector2i(3, 2), Vector2i(2, 1), Vector2i(2, 3)]:
			by_band = true
	ok(by_band and best.size() <= 8, "the hint puts a second thistle beside the first (band): %s" % str(best))
	ok(r.hand == ["sow_thistle", "baptise", "well"] and r.at(Vector2i(1, 2)).type == "soil", "the hint never changes the run")
	# a whole run with the greedy bot ends, deterministic per seed
	var fans: Array = []
	for k in 2:
		r = RunT.new()
		r.setup(99)
		var guard := 0
		while not r.over and guard < 400:
			guard += 1
			match r.phase:
				"touch": CardSim.greedy_touch(r)
				"offer": r.take(0)
				"gig": r.next_week()
		fans.append(r.total_fans)
		ok(r.over and guard < 400, "a greedy run ends (%s, %d Fans, %d gigs)" % ["won" if r.won else "lost", r.total_fans, r.weeks_held])
	ok(fans[0] == fans[1], "same seed, same run")
	# a lost gig ends the run
	r = RunT.new()
	r.setup(3)
	r.day = RunT.DAYS_PER_WEEK - 1
	r.touch = RunT.TOUCHES - 1
	r.pass_touch()
	ok(r.over and not r.won and r.phase == "done", "0 Fans at the first gig: the crowd walks out")
	print("card_test: %d failure(s)" % fails)
	quit(1 if fails > 0 else 0)
