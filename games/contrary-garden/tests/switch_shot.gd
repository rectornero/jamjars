extends SceneTree
## 14 Dec: the Try switches (Sticky / Keep + draw 2 / Patches) and the new band cards on the board.
var main
var b
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/sw%s_%s.png" % [OS.get_environment("SWTAG"), n])
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save["sw_sticky"] = true
		main.save["sw_draw2"] = true
		main.save["sw_patches"] = true
		main.show_cards()
		b = main.battle_root
		b.rival_id = "mildew"
		b.start("pit")
		var R = b.R
		R.side[0].water = 8
		R.play(0, R.side[0].hand.find("pt_spike_pit"), Vector2i(1, 0))
		R.play(0, R.side[0].hand.find("pt_mosh_floor"), Vector2i(2, 0))
		R.put(0, Vector2i(1, 0), R._new_plant("burdock"))
		R.put(0, Vector2i(2, 0), R._new_plant("thistle"))
		R.put(1, Vector2i(2, 0), R._new_plant("bindweed"))
		R.put(1, Vector2i(1, 1), R._new_plant("strangler_fig"))
		R.put(1, Vector2i(3, 0), R._new_plant("clover"))
		R.side[0].hand = ["stage_dive", "death_wall", "sow_burdock", "pt_crowd_surf", "fuse"]
		R.sort_hand(0)
	if f == 14:
		_shot("board")
		b.sel = 0
		b.focus_a = 1.0
	if f == 18:
		_shot("chosen")
		quit()
	return false
