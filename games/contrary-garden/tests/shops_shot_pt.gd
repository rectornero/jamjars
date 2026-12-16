extends SceneTree
## Portrait Armoury, Wardrobe, Merch Stand, Perfect Plant, ghost year. Run with -- --portrait at 720x1280.
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _save(p: String) -> void:
	root.get_texture().get_image().save_png(p)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.greenhouse = true
		main.save["week_done"] = true
		main._start(false)
		main.g.notes = 9
		var c = main.g._new_plant("thistle"); c.form = "BF"
		main.g.cells[7] = c
		main._show_armoury()
	if f == 12:
		_save("/tmp/cg_shop_arm.png")
		main.arm_root.mode = "sell"
		main.arm_root._layout()
	if f == 18:
		_save("/tmp/cg_shop_sell.png")
		main.arm_root.visible = false
		main.show_wardrobe()
	if f == 26:
		_save("/tmp/cg_shop_ward.png")
		main.ward_root.close()
		main._show_merch()
	if f == 40:
		_save("/tmp/cg_shop_merch.png")
		main.merch_root._do_pull("mulch", 1)
	if f == 140:
		_save("/tmp/cg_shop_pull.png")
		main.merch_root.closed.emit()
		main._show_perfect()
	if f == 150:
		_save("/tmp/cg_shop_perfect.png")
		quit()
	return false
