extends SceneTree
## 14 Dec feel pass: water vial + one still per card activation kind (/tmp/cast_<kind>.png).
var main
var b
var f := 0
const KINDS := ["flight", "column", "column_big", "orbit", "rain", "frost", "vines", "slash", "waves", "seed", "dirt", "ring"]
var ki := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("grim")
		var R = b.R
		R.side[0].hand = ["sow_moss", "sow_nightshade", "frost", "weeds", "uproot", "reaper"]
		R.side[0].water = 6
		R.put(0, Vector2i(1, 0), R._new_plant("moss"))
		R.put(0, Vector2i(2, 1), R._new_plant("rose"))
		R.put(1, Vector2i(2, 0), R._new_plant("thistle"))
	if f >= 12 and (f - 12) % 4 == 0:
		if ki > 0:
			root.get_viewport().get_texture().get_image().save_png("/tmp/cast_%s.png" % KINDS[ki - 1])
		if ki >= KINDS.size():
			quit()
			return false
		var kd: String = KINDS[ki]
		var to: Vector2 = b._cell(0, Vector2i(2, 1)).get_center()
		var c := {"what": "sow", "s": 0, "p": Vector2i(2, 1), "id": "sow_rose", "t": 0.28, "fired": true, "from": Vector2(360, 1100), "to": to, "kind": kd}
		if kd == "flight":
			c.t = -0.12; c.kind = "seed"; c.fired = false
			b.sel = 2
		else:
			b.sel = -1
		b.casts = [c]
		ki += 1
	return false
