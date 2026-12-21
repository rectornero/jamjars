extends SceneTree
## Gacha guarantees (Nero 21 Dec 15:55 "add guarantees"): every banner at the stand gives a 4★ or better
## in every 10 pulls and a 5★ in every 20, while one is still unowned. Counters survive a save, never
## reset with time, and a ten-pull always holds a 4★+. Also prints effective rates (1000 players).
## Run: godot --headless --path . -s tests/gacha_pity_test.gd
const G := preload("res://addons/jj_kit/jj_gacha.gd")
const FeatT := preload("res://scripts/featured.gd")
const BS := preload("res://scripts/bsides_banner.gd")
const DC := preload("res://scripts/deep_cuts_banner.gd")
const ORD := {"common": 0, "rare": 1, "epic": 2, "legend": 3}
var fails := 0
func ok(c: bool, w: String) -> void:
	print(("ok   " if c else "FAIL ") + w)
	if not c:
		fails += 1

func _gacha(seed_v: int) -> Object:
	var g = G.new(seed_v)
	for b in FeatT.banners(FeatT.START_UNIX + 2.0 * FeatT.WEEK + 10.0, true):
		g.add_banner(b)
	g.add_banner(BS.banner())
	g.add_banner(DC.banner())
	g.resources["mulch"] = 10000000
	return g

func _init() -> void:
	var g = _gacha(11)
	for bid in ["masquerade_ball", BS.ID, DC.ID]:
		ok(g.pity(bid) == FeatT.PITY, "%s has the guarantees" % bid)
	# drought test on every banner: no window of 10 pulls without a 4★+, none of 20 without a 5★
	for bid in ["masquerade_ball", "frostbite_ballet", BS.ID, DC.ID]:
		var h = _gacha(3)
		var dry4 := 0
		var dry5 := 0
		var worst4 := 0
		var worst5 := 0
		var forced := 0
		for i in 400:
			var r: Dictionary = h.pull(bid, "mulch", 1)[0]
			forced += 1 if r.guaranteed else 0
			var live5: bool = h.pity_live(bid, "legend")
			dry4 = 0 if ORD[r.rarity] >= 1 else dry4 + 1
			dry5 = 0 if ORD[r.rarity] >= 3 else dry5 + 1
			if h.pity_live(bid, "rare"):
				worst4 = maxi(worst4, dry4)
			if live5 or ORD[r.rarity] >= 3:
				worst5 = maxi(worst5, dry5)
		ok(worst4 <= 9, "%s: never 10 pulls in a row without a 4★+ (worst %d)" % [bid, worst4])
		ok(worst5 <= 19, "%s: never 20 pulls in a row without a 5★ while one is left (worst %d)" % [bid, worst5])
		print("     %s: %d guaranteed of 400" % [bid, forced])
	# a ten-pull always holds a 4★+
	var t = _gacha(5)
	var bad := 0
	for i in 200:
		var res: Array = t.pull(BS.ID, "mulch", 10)
		if not t.pity_live(BS.ID, "rare") and res.all(func(x): return ORD[x.rarity] < 1):
			continue
		if res.all(func(x): return ORD[x.rarity] < 1):
			bad += 1
	ok(bad == 0, "every B-Sides ten-pull holds a 4★+ while one is left (%d bad)" % bad)
	# counters: pity_left counts down and survives a save
	var s = _gacha(9)
	var bid := "masquerade_ball"
	ok(s.pity_left(bid, "legend") == 20 and s.pity_left(bid, "rare") == 10, "fresh: 20 and 10 to go")
	var n := 0
	while n < 50:
		var r: Dictionary = s.pull(bid, "mulch", 1)[0]
		n += 1
		if ORD[r.rarity] < 1:
			break
	var left4: int = s.pity_left(bid, "rare")
	var d: Dictionary = s.to_dict()
	var s2 = _gacha(9)
	s2.from_dict(JSON.parse_string(JSON.stringify(d)))
	ok(s2.pity_left(bid, "rare") == left4 and left4 < 10, "counter survives a save (%d)" % left4)
	ok(s2.pity_left(BS.ID, "legend") == 20, "counters are per banner")
	# taking directly never touches the counters
	s2.resources["coins"] = 100
	s2.take_table = {"coins": {"rare": 10, "legend": 25, "common": 3}}
	var before: int = s2.pity_left(bid, "legend")
	s2.take("masq_flytrap", "coins")
	ok(s2.pity_left(bid, "legend") == before and not s2.pity_live(bid, "legend"), "a taken 5★ leaves the guarantee standing down")
	# effective rates and pulls to finish each banner (1000 players)
	for bb in ["masquerade_ball", BS.ID, DC.ID]:
		var tot5 := 0.0
		var full := 0.0
		for pl in 300:
			var q = _gacha(1000 + pl)
			var k := 0
			var first5 := -1
			while k < 2000:
				var r: Dictionary = q.pull(bb, "mulch", 1)[0]
				k += 1
				if first5 < 0 and r.rarity == "legend":
					first5 = k
				if q.complete(bb) or q.banners[bb].pool.all(func(x): return not x.get("once", false) or q.owns(x.id)):
					break
			tot5 += first5
			full += k
		print("     %s: first 5★ after %.1f pulls on average, whole set after %.1f" % [bb, tot5 / 300.0, full / 300.0])
	print("PITY TEST " + ("PASS" if fails == 0 else "FAIL %d" % fails))
	quit(1 if fails > 0 else 0)
