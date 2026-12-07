extends SceneTree
## QA (meta): gacha odds, costs, take, wallet, save/seed. Run with XDG_DATA_HOME pointed at a scratch dir.
## timeout 300 godot --headless --path . -s tests/qa/meta_gacha.gd -- n=100000

const D := preload("res://scripts/data.gd")
const G := preload("res://addons/jj_kit/jj_gacha.gd")
const Wallet := preload("res://addons/jj_kit/jj_lumens_stub.gd")

var fails := 0

func ok(c: bool, msg: String) -> void:
	print(("PASS " if c else "FAIL ") + msg)
	if not c: fails += 1

func make(seed_v: int, wpath := "") -> RefCounted:
	var g = G.new(seed_v)
	if wpath != "":
		g.wallet = Wallet.open("shooting-stars", wpath)
	var pool := []
	for id in D.SHIPS:
		var s: Dictionary = D.SHIPS[id]
		if s.rarity == "": continue
		pool.append({"id": id, "name": s.name, "rarity": s.rarity})
	g.add_banner({"id": "rescue", "title": "RESCUE CALL", "cost": {D.SPARK: D.PULL_COST, "lumens": 1}, "pool": pool})
	return g

func _initialize() -> void:
	var args := {}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		if kv.size() == 2: args[kv[0]] = kv[1]
	var N := int(args.get("n", "100000"))
	var g = make(12345)
	# --- odds table vs weights
	var odds: Dictionary = g.odds("rescue")
	var tot := 0.0
	for k in odds: tot += odds[k]
	ok(absf(tot - 1.0) < 1e-9, "odds sum to 1 (%.12f)" % tot)
	print("ODDS TABLE (printed):")
	for r in g.odds_table("rescue"):
		print("  %s %s %.2f%%  %d items, %.2f%% each" % [r.shape, r.word, r.percent, r.items, r.each_percent])
	# --- pulls
	g.add_resource(D.SPARK, N * D.PULL_COST)
	var counts := {}
	var rc := {}
	var news := 0
	for i in N / 10:
		var res: Array = g.pull("rescue", D.SPARK, 10)
		if res.size() != 10: ok(false, "x10 pull returned %d" % res.size()); break
		for x in res:
			counts[x.id] = counts.get(x.id, 0) + 1
			rc[x.rarity] = rc.get(x.rarity, 0) + 1
			if x.new: news += 1
	ok(g.balance(D.SPARK) == 0, "spent exactly 15/pull: balance %d after %d pulls" % [g.balance(D.SPARK), N])
	ok(news == 15, "15 'new' results total (got %d)" % news)
	print("RARITY  expected%%  observed%%  z")
	for r in ["common", "rare", "epic", "legend"]:
		var p := 0.0
		for row in g.odds_table("rescue"):
			if row.rarity == r: p = row.percent / 100.0
		var o := float(rc.get(r, 0)) / N
		var z := (o - p) / sqrt(p * (1 - p) / N)
		print("  %-7s %7.3f  %7.3f  %+.2f" % [r, p * 100, o * 100, z])
		ok(absf(z) < 4.0, "rarity %s within 4 sigma" % r)
	print("SHIP    expected%%  observed%%  z")
	for id in odds:
		var p: float = odds[id]
		var o := float(counts.get(id, 0)) / N
		var z := (o - p) / sqrt(p * (1 - p) / N)
		print("  %-12s %7.3f  %7.3f  %+.2f" % [id, p * 100, o * 100, z])
		ok(absf(z) < 4.0, "ship %s within 4 sigma" % id)
	ok(not odds.has("contrary"), "Contrary (starter) not in pool")
	# duplicates
	var dup_ok := true
	for id in counts:
		if int(g.owned[id].count) != int(counts[id]): dup_ok = false
	ok(dup_ok, "duplicates only add to owned count")
	ok(g.resources.size() == 1, "no dupe currency created: resources=%s" % str(g.resources))
	# --- too few sparks
	var g2 = make(1)
	g2.add_resource(D.SPARK, 14)
	ok(g2.pull("rescue", D.SPARK, 1).is_empty() and g2.balance(D.SPARK) == 14, "can't pull with 14 sparks, balance unchanged")
	g2.add_resource(D.SPARK, 1)
	ok(g2.pull("rescue", D.SPARK, 10).is_empty() and g2.balance(D.SPARK) == 15, "can't x10 with 15 sparks")
	ok(g2.pull("rescue", D.SPARK, 1).size() == 1 and g2.balance(D.SPARK) == 0, "one pull at exactly 15 -> 0")
	ok(g2.pull("rescue", D.SPARK, 1).is_empty() and g2.balance(D.SPARK) == 0, "no negative balance")
	# --- take prices
	var expect := {"common": 15, "rare": 45, "epic": 150, "legend": 450}
	var lexpect := {"common": 1, "rare": 3, "epic": 10, "legend": 30}
	for id in odds:
		var r: String = D.SHIPS[id].rarity
		ok(g2.take_price(id, D.SPARK) == expect[r], "take price %s (%s) = %d sparks" % [id, r, g2.take_price(id, D.SPARK)])
		ok(g2.take_price(id, "lumens") == lexpect[r], "take price %s = %d lumens" % [id, g2.take_price(id, "lumens")])
		ok(float(g2.take_price(id, D.SPARK)) / D.PULL_COST < g2.expected_pulls_for(id), "take %s cheaper than expected pulls (%.1f)" % [id, g2.expected_pulls_for(id)])
	# take every ship from fresh
	var g3 = make(2)
	g3.add_resource(D.SPARK, 449)
	ok(not g3.take("jackpot", D.SPARK) and g3.balance(D.SPARK) == 449, "can't take legend with 449")
	g3.add_resource(D.SPARK, 5000)
	var all_taken := true
	for id in odds:
		if not g3.take(id, D.SPARK): all_taken = false
	ok(all_taken and g3.complete("rescue"), "every pool ship takeable; banner complete")
	var before: int = g3.balance(D.SPARK)
	var again: bool = g3.take("cutter", D.SPARK)
	print("NOTE kit take() of an owned ship: returned %s, charged %d, count now %d (UI hides the button, kit API does not refuse)" % [again, before - g3.balance(D.SPARK), g3.owned.cutter.count])
	# unlock_all
	var g4 = make(3)
	g4.unlock_all(true)
	var all_own := true
	for id in odds: if not g4.owns(id): all_own = false
	ok(all_own and g4.owned.is_empty(), "Open the hangar: owns all, no seals")
	# no pity: legend gaps
	# --- lumens stub
	var wp := "/tmp/qa/meta_xdg/wallet_test.json"
	if FileAccess.file_exists(wp): DirAccess.remove_absolute(wp)
	var g5 = make(4, wp)
	ok(g5.balance("lumens") == 40, "new stub wallet starts at 40")
	var r5: Array = g5.pull("rescue", "lumens", 1)
	ok(r5.size() == 1 and g5.balance("lumens") == 39, "lumens pull costs 1")
	r5 = g5.pull("rescue", "lumens", 10)
	ok(r5.size() == 10 and g5.balance("lumens") == 29, "lumens x10 costs 10")
	ok(not g5.take("jackpot", "lumens") and g5.balance("lumens") == 29, "can't take 30-lumen legend with 29")
	var w2 = Wallet.open("x", wp)
	ok(w2.balance == 29, "wallet persisted to disk (%d)" % w2.balance)
	ok(not w2.has_method("add") and not w2.has_method("grant") and not w2.convert_into_game(-5), "wallet has no add API; negative convert refused")
	# --- seed / save-scum
	var g6 = make(777)
	g6.add_resource(D.SPARK, 300)
	var d: Dictionary = JSON.parse_string(JSON.stringify(g6.to_dict()))
	var a1: Array = g6.pull("rescue", D.SPARK, 10)
	var g7 = make(999)  # a different seed; state from save must win
	g7.from_dict(d)
	var a2: Array = g7.pull("rescue", D.SPARK, 10)
	ok(str(a1.map(func(x): return x.id)) == str(a2.map(func(x): return x.id)), "reload from save before pulling gives identical 10 results (not re-rollable)")
	var d2: Dictionary = JSON.parse_string(JSON.stringify(g6.to_dict()))
	var g8 = make(5); g8.from_dict(d2)
	ok(g8.rng.state == g6.rng.state and g8.balance(D.SPARK) == g6.balance(D.SPARK) and g8.owned.size() == g6.owned.size(), "to_dict/from_dict round-trip keeps rng state, balance, owned")
	# old save without rng_seed
	var g9 = make(5)
	g9.from_dict({"resources": {"terasparks": 30}})
	ok(g9.balance(D.SPARK) == 30, "old gacha dict without rng keys loads")
	print("RESULT meta_gacha fails=%d" % fails)
	quit()
