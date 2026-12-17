extends SceneTree
## B-Sides cards come from the gacha (Nero 17 Dec 06:52): own banner, odds sum to 100%, a card leaves
## the pool once owned, coins keep the banner paying when the set is complete, every card can be taken
## for coins, and the deck builder only lets owned B-Sides cards into a deck.
const B := preload("res://scripts/battle/battle_rules.gd")
const DB := preload("res://scripts/ui/deck_builder.gd")
const BS := preload("res://scripts/bsides_banner.gd")
const FeatT := preload("res://scripts/featured.gd")
var fails := 0
func ok(c: bool, w: String) -> void:
	print(("ok   " if c else "FAIL ") + w)
	if not c:
		fails += 1
func _init() -> void:
	var b: Dictionary = BS.banner()
	ok(b.pool.size() == 25, "24 cards + 1 coin item (%d)" % b.pool.size())
	var stars := {"common": 0, "rare": 0, "legend": 0}
	for it in b.pool:
		if it.has("card"):
			stars[it.rarity] += 1
			ok(ResourceLoader.exists(it.art), "art for " + it.card)
			ok(ResourceLoader.exists("res://assets/merch/thumbs/%s.png" % it.id), "mini card for " + it.card)
	ok(stars.rare == 4 and stars.legend == 4 and stars.common == 16, "16 x 3★, 4 Gold 4★, 4 Thorn 5★")
	var g = load("res://addons/jj_kit/jj_gacha.gd").new(7)
	g.add_banner(b)
	var tt: Dictionary = FeatT.TAKE_COINS.duplicate()
	tt["common"] = BS.TAKE_COMMON
	g.take_table = {"coins": tt}
	var sum := 0.0
	for v in g.odds(BS.ID).values():
		sum += v
	ok(absf(sum - 1.0) < 0.0001, "odds sum to 100%")
	# take every card directly for coins
	g.resources["coins"] = 1000
	for cid in BS.all_cards():
		ok(g.take_price(BS.item_id(cid), "coins") > 0, "%s costs coins on the table" % cid)
	ok(g.take(BS.item_id("xp_ivy_creep"), "coins") and g.resources.coins == 1000 - 25, "Thorn taken for 25 coins")
	ok(BS.owned_cards(g) == ["xp_ivy_creep"], "owned list")
	# deck builder follows save.bsides
	var save := {"bsides": BS.owned_cards(g)}
	ok(DB.owns(save, "xp_ivy_creep") and not DB.owns(save, "xp_hex_mirror"), "deck builder: only owned B-Sides")
	ok(DB.owns({}, "sow_moss") or DB.owns({}, B.archetype_deck("grim", B.SWAP.keys())[0]), "starter cards still owned")
	var d: Array = B.archetype_deck("grim", B.SWAP.keys()).slice(0, 17)
	ok(DB.valid({}, "grim", d + ["xp_hex_mirror"]) != "", "unowned B-Side refused in a deck")
	ok(DB.valid({"bsides": ["xp_hex_mirror"]}, "grim", d + ["xp_hex_mirror"]) == "", "owned B-Side accepted")
	ok(DB.owns({"greenhouse": true}, "xp_bridge"), "greenhouse owns all")
	# pull until the set is complete: no repeats, then coins only
	g.resources["mulch"] = 100000
	var pulls := 0
	while BS.owned_cards(g).size() < 24 and pulls < 3000:
		g.pull(BS.ID, "mulch", 1)
		pulls += 1
	ok(BS.owned_cards(g).size() == 24, "whole set by pulling (%d pulls)" % pulls)
	var dup := false
	for cid in BS.all_cards():
		if int(g.owned[BS.item_id(cid)].count) > 1:
			dup = true
	ok(not dup, "no card pulled twice")
	var r: Array = g.pull(BS.ID, "mulch", 10)
	ok(r.size() == 10 and r.all(func(x): return x.id == "b_sides_coin2"), "complete set: pulls pay coins")
	# average pulls for the whole set over many seeds
	var tot := 0
	for s in 200:
		var h = load("res://addons/jj_kit/jj_gacha.gd").new(s + 1)
		h.add_banner(BS.banner())
		h.resources["mulch"] = 100000
		var n := 0
		while BS.owned_cards(h).size() < 24:
			h.pull(BS.ID, "mulch", 1)
			n += 1
		tot += n
	print("avg pulls for the whole set by chance alone: %.1f" % (tot / 200.0))
	print("bsides_gacha_test: %s (%d fails)" % ["OK" if fails == 0 else "FAILED", fails])
	quit(1 if fails else 0)
