extends SceneTree
## v0.14.6 Merch Stand as a gig poster: featured banner, house stand, wardrobe, the Merch Table.
var main
var f := 0
var tag := "land"
func _initialize() -> void:
	if "--portrait" in OS.get_cmdline_user_args():
		tag = "pt"
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _save(n: String) -> void:
	root.get_texture().get_image().save_png("/tmp/poster_%s_%s.png" % [tag, n])
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.gacha.add_resource("mulch", 120)
		main.gacha.grant_earned("gala_thistle")
		if "--unchain" in OS.get_cmdline_user_args():
			tag += "_unchained"
			main.save["unchain_time"] = true
			main.sync_featured()
		main._show_merch()
	if f == 12:
		_save("gala")
		main.merch_root._screen._flip(1)
	if f == 30:
		_save("house")
		main.merch_root._screen._flip(1)
	if f == 48:
		_save("wardrobe")
		main.merch_root._screen._flip(1)
		main.merch_root._screen.table_open = true
	if f == 66:
		_save("table")
		main.merch_root._screen.table_open = false
	if f == 72:
		_save("gala2")
		quit()
	return false
