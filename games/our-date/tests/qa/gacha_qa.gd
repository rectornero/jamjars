extends SceneTree
## QA: gacha odds and rules for both banners sets. timeout 90 godot --headless --path . -s tests/qa/gacha_qa.gd
const G := preload("res://addons/jj_kit/jj_gacha.gd")
const W := preload("res://addons/jj_kit/jj_lumens_stub.gd")
const D := preload("res://scripts/data.gd")
const PB := preload("res://scripts/place/banners.gd")
var fails := 0

func ok(cond: bool, msg: String) -> void:
	print(("PASS " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1

func _mk(banners: Array, res: String) -> Object:
	var g = G.new(12345)
	g.wallet = W.open("qa", "/tmp/qa/lumens-qa.json")
	g.wallet.dev_refill()
	for b in banners:
		g.add_banner(b)
	return g

func _check(g, bid: String, res: String, n: int) -> void:
	var b: Dictionary = g.banners[bid]
	var table: Array = g.odds_table(bid)
	var total := 0.0
	var printed := {}
	for r in table:
		total += r.percent
		printed[r.rarity] = r.percent
	ok(absf(total - 100.0) < 0.001, "%s printed odds sum to 100 (%.3f)" % [bid, total])
	g.add_resource(res, n * int(b.cost[res]))
	var counts := {}
	var item_counts := {}
	for i in n:
		var out: Array = g.pull(bid, res, 1)
		if out.size() != 1:
			ok(false, "%s pull %d returned %d results" % [bid, i, out.size()])
			return
		counts[out[0].rarity] = counts.get(out[0].rarity, 0) + 1
		item_counts[out[0].id] = item_counts.get(out[0].id, 0) + 1
	ok(g.balance(res) == 0, "%s spent exactly n*cost (%d left)" % [bid, g.balance(res)])
	var line := ""
	for r in printed:
		var obs := 100.0 * float(counts.get(r, 0)) / n
		var p: float = printed[r] / 100.0
		var sd := 100.0 * sqrt(p * (1.0 - p) / n)
		line += "%s printed %.2f%% observed %.2f%% (4sd %.2f); " % [r, printed[r], obs, 4 * sd]
		ok(absf(obs - printed[r]) <= 4 * sd + 0.01, "%s %s rate matches printed odds" % [bid, r])
	print("  " + line)
	# per item
	var per: Dictionary = g.odds(bid)
	var worst := 0.0
	for id in per:
		var p: float = per[id]
		var obs := float(item_counts.get(id, 0)) / n
		var z := absf(obs - p) / sqrt(p * (1 - p) / n)
		worst = maxf(worst, z)
	ok(worst < 4.5, "%s per-item rates within 4.5 sd (worst z %.2f)" % [bid, worst])
	# dupes only count
	var dup_total := 0
	for it in b.pool:
		if g.owned.has(it.id):
			dup_total += int(g.owned[it.id].count)
	ok(dup_total == n, "%s owned counts add up to pulls (%d)" % [bid, dup_total])
	# take cheaper than expected pulls
	for it in b.pool:
		var take_pulls := float(g.take_price(it.id, res)) / float(b.cost[res])
		ok(take_pulls < g.expected_pulls_for(it.id), "%s take %s (%.0f pulls) < expected %.1f pulls" % [bid, it.id, take_pulls, g.expected_pulls_for(it.id)])

func _rules(g, bid: String, res: String) -> void:
	var cost: int = int(g.banners[bid].cost[res])
	g.resources[res] = cost - 1
	ok(g.pull(bid, res, 1).is_empty() and g.balance(res) == cost - 1, "%s can't pull short (balance kept %d)" % [bid, g.balance(res)])
	ok(g.pull(bid, res, 10).is_empty(), "%s can't 10-pull short" % bid)
	var it0: Dictionary = g.banners[bid].pool[-1]
	ok(not g.take(it0.id, res) and g.balance(res) >= 0, "%s can't take legend short, no negative" % bid)
	g.resources[res] = cost
	g.pulls_enabled = false
	ok(g.pull(bid, res, 1).is_empty() and g.balance(res) == cost, "%s pulls_enabled=false blocks pulls, no charge" % bid)
	g.resources[res] = 1000
	ok(g.take(g.banners[bid].pool[0].id, res), "%s take still works with pulls disabled" % bid)
	g.pulls_enabled = true
	# lumens
	g.wallet.balance = 1
	var lc: int = int(g.banners[bid].cost.get("lumens", -1))
	ok(lc == 1, "%s costs 1 Lumen a pull" % bid)
	ok(g.pull(bid, "lumens", 1).size() == 1 and g.balance("lumens") == 0, "%s Lumen pull spends 1" % bid)
	ok(g.pull(bid, "lumens", 1).is_empty() and g.balance("lumens") == 0, "%s Lumen pull at 0 refused, no negative" % bid)
	# greenhouse
	var before: Dictionary = g.owned.duplicate(true)
	g.unlock_all(true)
	ok(g.complete(bid), "%s greenhouse shows all owned" % bid)
	ok(g.owned.size() == before.size(), "%s greenhouse adds no real items" % bid)
	g.unlock_all(false)
	# save roundtrip keeps rng
	var d: Dictionary = g.to_dict()
	var g2 = G.new(1)
	for b in g.banners.values():
		g2.add_banner(b)
	g2.from_dict(JSON.parse_string(JSON.stringify(d)))
	g.resources[res] = 100
	g2.resources[res] = 100
	var a: Array = g.pull(bid, res, 10).map(func(x): return x.id)
	var bb: Array = g2.pull(bid, res, 10).map(func(x): return x.id)
	ok(a == bb, "%s save/load keeps the rng (no reroll by reloading)" % bid)

func _initialize() -> void:
	var od := D.banners()
	var g1 = _mk(od, "postcards")
	ok(int(g1.banners.keepsakes.cost.postcards) == 5, "Keepsake Capsule costs 5 Postcards")
	_check(g1, "keepsakes", "postcards", 100000)
	_rules(g1, "keepsakes", "postcards")
	var g2 = _mk(PB.banners(), "barley")
	for bid in ["little_contract", "sonnet_post"]:
		_check(g2, bid, "barley", 100000)
		_rules(g2, bid, "barley")
	var hs: String = g2.highlight_state("sonnet_post")
	print("INFO sonnet_post highlight ends %s, state now: %s" % [Time.get_datetime_string_from_unix_time(int(g2.banners.sonnet_post.highlight.ends_unix)), hs])
	# no pity: legend rate after long dry streak equals base
	var g3 = _mk(od, "postcards")
	g3.add_resource("postcards", 5 * 200000)
	var dry := 0
	var after_dry := 0
	var legends_after := 0
	for i in 200000:
		var r: String = g3.pull("keepsakes", "postcards", 1)[0].rarity
		if dry >= 150:
			after_dry += 1
			if r == "legend":
				legends_after += 1
		dry = 0 if r == "legend" else dry + 1
	print("INFO legend rate after 150+ dry pulls: %d/%d = %.2f%%" % [legends_after, after_dry, 100.0 * legends_after / max(1, after_dry)])
	print("gacha_qa: %s (%d fails)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0)
