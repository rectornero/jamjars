extends SceneTree
## Nero 23:57: 3★ pulls pay 1-3 Merch coins; a pulled 5★ card unlocks its species for duels.
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		var fails := 0
		var g = main.gacha
		g.resources["mulch"] = 5000
		var c0: int = g.balance("coins")
		var expect := 0
		var got_card := false
		for i in 30:
			for r in g.pull("masquerade_ball", "mulch", 10):
				var it: Dictionary = g.item(r.id)
				expect += int(it.get("coins", 0))
				if it.has("unlock"):
					got_card = true
		if g.balance("coins") - c0 != expect:
			fails += 1; print("FAIL coins ", g.balance("coins") - c0, " vs ", expect)
		if got_card and not "flytrap" in main.save.unlocked:
			fails += 1; print("FAIL flytrap not unlocked")
		print("coins +", expect, " card ", got_card)
		print("coins_test: %d failures" % fails)
		quit()
	return false
