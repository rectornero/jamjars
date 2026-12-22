extends SceneTree
## SHOWDOWN rules against the grey-box (lane-clash-greybox.html, 14 Dec tuning): base stats, no row or
## neighbour bonuses, lane flowers, spell effects and the exchange-by-exchange lane fight.
const B := preload("res://scripts/battle/battle_rules.gd")
var fails := 0
func ok(c: bool, w: String) -> void:
	if not c:
		print("FAIL " + w)
		fails += 1

func fresh():
	var R = B.new()
	R.player_arch = "doom"
	R.setup(3, "grimgor")
	for s in 2:
		R.side[s].hand = []
		R.side[s].water = 20
		R.side[s]["played"] = ["overgrow", "ripen", "mosh", "fuse", "seed_burst", "sow_ballad_iris", "sow_nightshade", "spore_cloud"]
		for y in R.ROWS:
			for x in R.COLS:
				R.put(s, Vector2i(x, y), {})
	return R

func put(R, s: int, p: Vector2i, sp: String, stage := 0) -> Dictionary:
	var c: Dictionary = R._new_plant(sp)
	c.stage = stage
	R.put(s, p, c)
	return c

func st(R, s: int, p: Vector2i) -> String:
	var d: Dictionary = R.stats(s, p)
	return "%d/%d" % [int(d.atk), int(d.hp)]

func play(R, s: int, id: String, p: Vector2i) -> String:
	R.side[s].hand = [id]
	return R.play(s, 0, p)

func _init() -> void:
	B.SHOWDOWN = true
	var gb := {"fern": "2/4", "pitcher": "1/7", "sunflower": "1/5", "moss": "2/8", "cactus": "1/5", "thistle": "2/4", "dandelion": "2/2",
		"rose": "2/3", "flytrap": "3/2", "daisy": "1/5", "nightshade": "3/3", "snowdrop": "1/3"}
	# base stats in every row (no row bonus, no back-row health), alone and with a neighbour in the next lane
	for sp in gb:
		for y in 3:
			var R = fresh()
			put(R, 0, Vector2i(2, y), sp)
			put(R, 0, Vector2i(1, y), "amp_lily")
			put(R, 0, Vector2i(3, y), sp)
			ok(st(R, 0, Vector2i(2, y)) == gb[sp], "%s row %d: %s, grey-box %s" % [sp, y, st(R, 0, Vector2i(2, y)), gb[sp]])
		var b: Dictionary = B.base_stats(sp)
		ok("%d/%d" % [b.atk, b.hp] == gb[sp], "base_stats %s" % sp)
	# stage multiplier: a Final Fern is round(2*2.3)/round(4*2.3)
	var R0 = fresh()
	put(R0, 0, Vector2i(0, 0), "fern", 2)
	ok(st(R0, 0, Vector2i(0, 0)) == "5/9", "Final fern 5/9, got %s" % st(R0, 0, Vector2i(0, 0)))
	# lane flowers lift every fighter in their lane, wherever they stand
	var R1 = fresh()
	put(R1, 0, Vector2i(1, 0), "thistle")
	put(R1, 0, Vector2i(1, 2), "riot_poppy")
	put(R1, 0, Vector2i(1, 1), "hush_tulip")
	ok(st(R1, 0, Vector2i(1, 0)) == "4/5", "riot + hush on thistle 4/5, got %s" % st(R1, 0, Vector2i(1, 0)))
	# Rose: +1 per other plant of yours in its lane, flowers included
	put(R1, 0, Vector2i(1, 1), "rose")
	ok(st(R1, 0, Vector2i(1, 1)) == "6/2", "rose with thistle + poppy 2+2+2/3-1, got %s" % st(R1, 0, Vector2i(1, 1)))
	# spells
	var R2 = fresh()
	var p := Vector2i(2, 1)
	put(R2, 0, p, "thistle")
	put(R2, 1, p, "thistle")
	play(R2, 0, "anthem", p)
	ok(st(R2, 0, p) == "4/4", "anthem +2 attack, got %s" % st(R2, 0, p))
	play(R2, 0, "baptise", p)
	ok(st(R2, 0, p) == "4/8", "baptise +4 health, got %s" % st(R2, 0, p))
	play(R2, 0, "frost", p)
	ok(st(R2, 1, p) == "0/4", "frost -2 attack, got %s" % st(R2, 1, p))
	play(R2, 0, "mosh", p)
	ok(st(R2, 0, p) == "6/8" and int(R2.at(0, p).scars) == 1, "mosh +2 attack and a scar, got %s" % st(R2, 0, p))
	ok(B.card("ripen").name == "Ripen", "Ripen name in the showdown: %s" % B.card("ripen").name)
	# Fuse: absorbs the fighter behind it in its lane
	var R3 = fresh()
	put(R3, 0, Vector2i(0, 0), "thistle")
	put(R3, 0, Vector2i(0, 2), "moss")
	ok(play(R3, 0, "fuse", Vector2i(0, 0)) == "fuse", "fuse plays")
	ok(st(R3, 0, Vector2i(0, 0)) == "4/12" and R3.at(0, Vector2i(0, 2)).is_empty(), "fuse adds the moss 2/8, got %s" % st(R3, 0, Vector2i(0, 0)))
	play(R3, 0, "fuse", Vector2i(0, 0))
	ok(st(R3, 0, Vector2i(0, 0)) == "6/16", "fuse from nowhere +2/+4, got %s" % st(R3, 0, Vector2i(0, 0)))
	# when sown: Sunflower +2 health in its lane, Snowdrop -1 on the rival front, Nightshade poisons the lane
	var R4 = fresh()
	put(R4, 0, Vector2i(3, 0), "moss")
	put(R4, 1, Vector2i(3, 1), "fern")
	put(R4, 1, Vector2i(3, 2), "pitcher")
	play(R4, 0, "sow_sunflower", Vector2i(3, 1))
	ok(st(R4, 0, Vector2i(3, 0)) == "2/10" and st(R4, 0, Vector2i(3, 1)) == "1/7", "sunflower +2 health in lane")
	play(R4, 0, "sow_snowdrop", Vector2i(3, 2))
	ok(st(R4, 1, Vector2i(3, 1)) == "1/4", "snowdrop -1 on the rival front fern, got %s" % st(R4, 1, Vector2i(3, 1)))
	ok(play(R4, 0, "sow_nightshade", Vector2i(4, 0)) == "sow", "nightshade sows")
	play(R4, 1, "sow_nightshade", Vector2i(4, 0))
	ok(int(R4.at(0, Vector2i(4, 0)).get("spore", 0)) > 0, "nightshade poisons the rival lane")
	# uproot takes a Final, not a Titan; no card is ever buried
	var R5 = fresh()
	put(R5, 1, Vector2i(1, 0), "moss", 2)
	put(R5, 1, Vector2i(2, 0), "moss", 3)
	ok(play(R5, 0, "uproot", Vector2i(1, 0)) == "uproot" and R5.at(1, Vector2i(1, 0)).is_empty(), "uproot removes a Final")
	R5.side[0].hand = ["uproot"]
	ok(not R5.can_play(0, "uproot", Vector2i(2, 0)) and not R5.can_play(0, "uproot", Vector2i(0, 0)), "uproot can't take a Titan or be buried")
	# Weeds last the whole match
	var R6 = B.new()
	R6.player_arch = "grim"
	R6.setup(11, "vex")
	R6.side[0].hand = ["weeds"]
	R6.side[0].water = 9
	# an empty rival square (the rival's opening guest daisy can stand on 0,0)
	var wp := Vector2i(-1, -1)
	for q in R6.free_soil(1):
		if R6.tile(q) != "altar":
			wp = q
			break
	R6.play(0, 0, wp)
	for k in 3:
		R6.next_turn()
	ok(R6.side[1].weeds.has(wp) and not R6.can_play(1, "sow_daisy", wp), "weeds still there on turn 4")
	var alt_ok := false
	for q in R6.tiles:
		alt_ok = R6.tiles.size() == 1 and R6.tiles[q] == "altar" and q.y == 2
	ok(alt_ok, "one tile, the Altar, in the back row: %s" % str(R6.tiles))
	# lane fight: Flytrap 3/2 strikes first and kills a Dandelion 2/2 before it swings
	var F = fresh()
	put(F, 0, Vector2i(0, 0), "flytrap")
	put(F, 1, Vector2i(0, 0), "dandelion")
	F.fight()
	ok(F.last_round.lanes[0] == 0 and F.winner == 0, "flytrap first strike wins lane 0: %s" % str(F.last_round.lanes))
	# Dandelion hits twice and takes thorns twice: 2/2 vs Thistle 2/4 -> thistle dead, dandelion 2-2=0 dead too: tie
	var F2 = fresh()
	put(F2, 0, Vector2i(1, 0), "dandelion")
	put(F2, 1, Vector2i(1, 0), "thistle")
	F2.fight()
	ok(F2.last_round.lanes[1] == 2, "dandelion vs thistle trade: %s" % str(F2.last_round.lanes))
	# Fern grows: 2/4 vs Moss 2/8. Exchanges: fern 2,3,4 dmg (moss 8->6->3->0 after 3rd? 2+3+4=9) fern 4-2-2=0 dies on exchange 2
	# so moss wins; with a Requiem Orchid the fern comes back at 1 and lands the third blow: both fall
	var F3 = fresh()
	put(F3, 0, Vector2i(2, 0), "fern")
	put(F3, 1, Vector2i(2, 0), "moss")
	F3.fight()
	ok(F3.last_round.lanes[2] == 1, "moss beats fern: %s" % str(F3.last_round.lanes))
	var F4 = fresh()
	put(F4, 0, Vector2i(2, 0), "fern")
	put(F4, 0, Vector2i(2, 2), "requiem_orchid")
	put(F4, 1, Vector2i(2, 0), "moss")
	F4.fight()
	var warded := false
	for e in F4.log:
		if e.kind == "ward":
			warded = true
	ok(warded and F4.last_round.lanes[2] == 2, "requiem keeps the fern up: %s" % str(F4.last_round.lanes))
	# Pitcher heals 1 after every exchange: 1/7 vs Daisy 1/5 -> pitcher wins with 7-5+5... alive
	var F5 = fresh()
	put(F5, 0, Vector2i(3, 0), "pitcher")
	put(F5, 1, Vector2i(3, 0), "daisy")
	F5.fight()
	ok(F5.last_round.lanes[3] == 0, "pitcher outlasts daisy: %s" % str(F5.last_round.lanes))
	# both alive after 14 exchanges: more health wins (Moss 2/8 x2 heal... use two walls with 0 attack)
	var F6 = fresh()
	var m0 := put(F6, 0, Vector2i(4, 0), "moss")
	var m1 := put(F6, 1, Vector2i(4, 0), "moss")
	m0["boost_atk"] = -2
	m1["boost_atk"] = -2
	m0.boost_hp = 1
	F6.fight()
	ok(F6.last_round.lanes[4] == 0, "stalemate: more health wins: %s" % str(F6.last_round.lanes))
	# Circle Pit doubles scarred attack; Rot Bloom halves poisoned rivals and takes 1 attack from the rest
	var F7 = fresh()
	var t0 := put(F7, 0, Vector2i(0, 0), "thistle")
	t0.scars = 1
	F7.side[0]["circle"] = true
	put(F7, 0, Vector2i(1, 0), "thistle")
	var r0 := put(F7, 1, Vector2i(0, 0), "moss")
	r0["spore"] = 1
	put(F7, 1, Vector2i(1, 0), "moss")
	F7.side[0]["rot"] = true
	F7.fight()
	var su := {}
	for u in F7.start_units:
		su[u.pos.x * 10 + u.side] = u
	ok(int(su[0].atk) == 4 and int(su[10].atk) == 3, "circle pit 2x scarred, +1 the rest: %d %d" % [int(su[0].atk), int(su[10].atk)])
	var cut := false
	for e in F7.log:
		if e.kind == "poisoned" and e.to == r0.uid and int(e.hp) == 4:
			cut = true
	ok(cut, "rot bloom halves the poisoned moss")
	# a God on the Altar that falls does not win its lane
	var G = fresh()
	var aq := Vector2i(-1, -1)
	for q in G.tiles:
		aq = q
	var god := put(G, 0, aq, "moss", 5)
	god["boost_atk"] = -20
	god.boost_hp = -100
	put(G, 1, Vector2i(aq.x, 0), "flytrap", 4)
	G.fight()
	ok(G.overgod == -1 and G.last_round.lanes[aq.x] == 1, "a fallen God loses its lane: %s og %d" % [str(G.last_round.lanes), G.overgod])
	# classic is untouched: Long Ripening and the row bonus come back with SHOWDOWN off
	B.SHOWDOWN = false
	ok(B.card("ripen").name == "Long Ripening", "classic name")
	var C = B.new()
	C.setup(3, "grimgor")
	for s in 2:
		for y in C.ROWS:
			for x in C.COLS:
				C.put(s, Vector2i(x, y), {})
	C.tiles = {}
	put(C, 0, Vector2i(2, 0), "thistle")
	ok(st(C, 0, Vector2i(2, 0)) == "3/7", "classic front thistle 3/7, got %s" % st(C, 0, Vector2i(2, 0)))
	print("showdown_rules_test: %d failures" % fails)
	quit(fails)
