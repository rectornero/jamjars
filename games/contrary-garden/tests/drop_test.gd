extends SceneTree
## 14 Dec (Nero 14:08): dragging a plant card onto a square plants it in one go (no tap-again stop).
var main
var f := 0
var fails := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save["battle_view"] = "tall"   # this test checks the upright 3-row board (20 Dec: sideways = 2 shared rows)
		main.show_cards()
		var b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("grim")
		var R = b.R
		R.side[0].hand = ["sow_moss", "sow_nightshade", "frost"]
		R.side[0].water = 8
		R.tiles = {}
		var p := Vector2i(2, 0)
		b._drop_card(0, b._cell(0, p).get_center())
		if R.at(0, p).is_empty():
			print("FAIL: dragged moss did not plant"); fails += 1
		else:
			print("ok: dragged plant landed")
		# a tap still previews first
		b.sel = 0
		var q := Vector2i(3, 0)
		b._tap(b._cell(0, q).get_center())
		if not R.at(0, q).is_empty():
			print("FAIL: tap planted without the preview"); fails += 1
		else:
			print("ok: tap previews first")
		# a refused square says why (Nero 14:29)
		R.tiles = {Vector2i(0, 2): "amp"}
		b.sel = 0
		# back row under the popped-up card: a tap plants (preview then plant), never toggles the card off
		var bp := Vector2i(4, 2)
		b._tap(b._cell(0, bp).get_center())
		b._tap(b._cell(0, bp).get_center())
		if R.at(0, bp).is_empty():
			print("FAIL: back row tap-tap did not plant (sel ", b.sel, ")"); fails += 1
		else:
			print("ok: back row tap-tap planted")
		R.side[0].hand = ["sow_moss", "frost"]
		b.sel = 0
		print("cells ", b._cell(0, Vector2i(0, 2)), b._cell(0, Vector2i(0, 0)), " tiles ", R.tiles, " direct ", R.direct(0, "sow_nightshade", Vector2i(0, 2)))
		b.info = "-"
		b._tap(b._cell(0, Vector2i(0, 2)).get_center())
		print("after sel ", b.sel, " pmode ", b.pmode, " info ", b.info)
		if not str(b.info).to_upper().contains("AMP STACK"):
			print("FAIL: no reason on the Amp Stack: ", b.info); fails += 1
		else:
			print("ok: ", b.info)
		print("drop_test: %d failures" % fails)
		quit()
	return false
