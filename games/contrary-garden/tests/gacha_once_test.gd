extends SceneTree
## Nero 23:43-23:46: 5★ new cards, 4★ skins, 3★ garden goods; cards and skins never repeat.
const G := preload("res://addons/jj_kit/jj_gacha.gd")
const F := preload("res://scripts/featured.gd")
func _initialize() -> void:
	var fails := 0
	for b in F.BANNERS:
		for it in b.pool:
			if it.has("unlock") and (it.rarity != "legend" or not it.get("once", false)):
				fails += 1; print("FAIL species not 5★ once: ", it.id)
			if it.get("skin", false) and (it.rarity != "rare" or not it.get("once", false)):
				fails += 1; print("FAIL skin not 4★ once: ", it.id)
			if not it.has("unlock") and not it.get("skin", false) and (it.rarity != "common" or not it.has("coins")):
				fails += 1; print("FAIL 3★ not coins: ", it.id)
	var g = G.new(7)
	for b in F.BANNERS:
		g.add_banner(b)
	g.add_resource("mulch", 100000)
	var seen := {}
	for i in 60:
		for r in g.pull("masquerade_ball", "mulch", 10):
			var it: Dictionary = g.item(r.id)
			if it.get("once", false):
				if seen.has(r.id):
					fails += 1; print("FAIL repeat: ", r.id)
				seen[r.id] = true
	var tot := 0.0
	for row in g.odds_table("masquerade_ball"):
		tot += row.percent
	if absf(tot - 100.0) > 0.01:
		fails += 1; print("FAIL odds sum ", tot)
	print("once seen: ", seen.keys())
	g.take_table = {"coins": F.TAKE_COINS}
	g.resources["coins"] = 30
	if g.take_price("frost_prima", "coins") != 10 or g.take_price("frost_snowdrop", "coins") != 25:
		fails += 1; print("FAIL coin prices")
	if not g.take("frost_snowdrop", "coins") or g.balance("coins") != 5:
		fails += 1; print("FAIL take with coins")
	print("gacha_once_test: %d failures" % fails)
	quit()
