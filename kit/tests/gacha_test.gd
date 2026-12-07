extends SceneTree
## Headless checks of the shared gacha rules.
## Run from kit/: godot --headless --path . -s tests/gacha_test.gd

const G := preload("res://addons/jj_kit/jj_gacha.gd")
const W := preload("res://addons/jj_kit/jj_lumens_stub.gd")
const Demo := preload("res://demo/demo_banners.gd")

var fails := 0


func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL: ", what)


func _init() -> void:
	var tmp := OS.get_user_data_dir().path_join("test-lumens.json")
	if FileAccess.file_exists(tmp):
		DirAccess.remove_absolute(tmp)
	var g = G.new(1234)
	g.wallet = W.open("test", tmp)
	for b in Demo.banners():
		g.add_banner(b)
	var bid: String = g.banner_order[0]

	# Odds add up to 100% and match the printed table.
	var total := 0.0
	for p in g.odds(bid).values():
		total += p
	check(absf(total - 1.0) < 1e-9, "odds sum to 1 (got %f)" % total)
	var table_total := 0.0
	for row in g.odds_table(bid):
		table_total += row.percent
	check(absf(table_total - 100.0) < 1e-6, "odds table sums to 100%")

	# Taking directly is always cheaper than pulling for that item on average.
	for id in g.banners[bid].pool.map(func(it): return it.id):
		for c in g.currencies(bid):
			var exp_cost: float = g.expected_pulls_for(id) * g.pull_price(bid, c)
			check(g.take_price(id, c) < exp_cost, "take < expected pull cost for %s in %s" % [id, c])

	# Can't pull without paying; paying spends exactly the price.
	check(g.pull(bid, "mulch", 1).is_empty(), "no pull with 0 Mulch")
	g.add_resource("mulch", 1000)
	var res: Array = g.pull(bid, "mulch", 10)
	check(res.size() == 10, "x10 gives 10")
	check(g.balance("mulch") == 1000 - 10 * g.pull_price(bid, "mulch"), "x10 costs exactly 10x")

	# Lumens: spend only, never granted by the game.
	var before: int = g.wallet.balance
	check(before == W.START, "new wallet starts near full")
	var lr: Array = g.pull(bid, G.LUMENS, 1)
	check(lr.size() == 1 and g.wallet.balance == before - g.pull_price(bid, G.LUMENS), "Lumens pull converts out of wallet")
	check(not g.wallet.has_method("add") and not g.wallet.has_method("grant"), "wallet has no add/grant for games")
	var w2 = W.open("other-jar", tmp)
	check(w2.balance == g.wallet.balance, "wallet is shared across jars (same file)")

	# Same odds on every pull: frequencies over many pulls match the table (no pity drift).
	var g2 = G.new(99)
	for b in Demo.banners():
		g2.add_banner(b)
	g2.add_resource("mulch", 10_000_000)
	var counts := {}
	var n := 200_000
	for i in n / 10:
		for r in g2.pull(bid, "mulch", 10):
			counts[r.rarity] = counts.get(r.rarity, 0) + 1
	for row in g2.odds_table(bid):
		var seen: float = 100.0 * counts.get(row.rarity, 0) / n
		check(absf(seen - row.percent) < 0.5, "%s frequency %.2f%% vs printed %.2f%%" % [row.rarity, seen, row.percent])

	# Pulled items aren't tradeable; earned ones are.
	var some: String = res[0].id
	check(not g.is_tradeable(some), "pulled item is not tradeable")
	var unowned := ""
	for it in g.banners[bid].pool:
		if not g.owned.has(it.id):
			unowned = it.id
			break
	if unowned != "":
		g.grant_earned(unowned)
		check(g.is_tradeable(unowned), "earned item is tradeable")

	# Take is deterministic and seals the item "Taken".
	var g3 = G.new(5)
	for b in Demo.banners():
		g3.add_banner(b)
	var legend := ""
	for it in g3.banners[bid].pool:
		if it.rarity == "legend":
			legend = it.id
	g3.add_resource("mulch", g3.take_price(legend, "mulch"))
	check(g3.take(legend, "mulch") and g3.seal(legend) == "Taken" and g3.balance("mulch") == 0, "take legend exactly at price")

	# Greenhouse unlocks everything without seals.
	var g4 = G.new(6)
	for b in Demo.banners():
		g4.add_banner(b)
	g4.unlock_all()
	check(g4.complete(bid) and g4.seal(legend) == "Greenhouse" and g4.owned.is_empty(), "greenhouse unlocks all, no seals")

	# Highlight window: gag once, banner stays open.
	var hb: String = g.banner_order[1]
	var ends: float = g.banners[hb].highlight.ends_unix
	check(g.highlight_state(hb, ends - 1) == "highlighted", "highlighted before end")
	check(not g.take_ended_gag(hb, ends - 1), "no gag before end")
	check(g.take_ended_gag(hb, ends + 1), "gag after end")
	check(not g.take_ended_gag(hb, ends + 2), "gag only once")
	check(g.pull(hb, "mulch", 1).size() == 1, "ended banner still pulls")

	# Save round trip keeps RNG state, so reloading can't reroll.
	var d: Dictionary = g.to_dict()
	var g5 = G.new(1)
	for b in Demo.banners():
		g5.add_banner(b)
	g5.from_dict(JSON.parse_string(JSON.stringify(d)))
	var a: Array = g.pull(bid, "mulch", 10).map(func(r): return r.id)
	var b2: Array = g5.pull(bid, "mulch", 10).map(func(r): return r.id)
	check(a == b2, "reload gives the same next pulls")
	check(g5.owned.size() > 0 and g5.balance("mulch") == g.balance("mulch"), "save keeps owned and resources")

	# Legal switch: no pulls, Take still works.
	g4.pulls_enabled = false
	g4.add_resource("mulch", 100)
	check(g4.pull(bid, "mulch", 1).is_empty() and g4.balance("mulch") == 100, "pulls off: nothing pulled, nothing paid")

	# Every kit script compiles.
	for f in ["jj_gacha_panel.gd", "jj_settings.gd"]:
		var sc: GDScript = load("res://addons/jj_kit/" + f)
		check(sc != null and sc.can_instantiate(), f + " compiles")

	DirAccess.remove_absolute(tmp)
	print("gacha_test: ", "OK" if fails == 0 else "%d FAILED" % fails)
	quit(1 if fails > 0 else 0)
