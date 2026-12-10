extends SceneTree
## v0.14.4 featured banners: the stand on Bloodmoon Gala, a Gala Diva pull, the Wardrobe outfit, settings.
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _save(n: String) -> void:
	root.get_texture().get_image().save_png("/tmp/feat_%s.png" % n)
func _cer():
	var o = main.merch_root._overlay
	return o.get_child(0) if o != null and o.get_child_count() > 0 else null
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		print("ORDER ", main.gacha.banner_order)
		main._show_merch()
	if f == 15:
		_save("stand")
		var it = main.gacha.item("gala_diva")
		main.merch_root._ceremony([{"id": "gala_diva", "name": it.name, "rarity": "legend", "new": true}])
	if f == 40: _cer()._rip()
	if f == 160: _save("diva_pull")
	if f == 165:
		_cer()._end()
	if f == 170:
		main.gacha.grant_earned("gala_diva")
		main.gacha.grant_earned("gala_thistle")
		main.merch_root.closed.emit()
		main.save["skins"] = {"rose": "gala_diva"}
		main.save.greenhouse = true
		main.show_wardrobe()
		main.ward_root.species = "rose"
		main.ward_root.queue_redraw()
	if f == 185:
		_save("wardrobe")
		main.ward_root.close()
		main.save.erase("quiet")
		main.show_quiet()
		main.quiet_root.panel = "settings"
	if f == 195:
		_save("settings")
		print("SEEDS thistle ", main.quiet_root.R.seed_count("thistle"))
		main.quiet_root._act("unchain", true) if main.quiet_root.has_method("_act") else null
		print("UNCHAINED ", main.save.get("unchain_time"), " ", main.gacha.banner_order, " hl ", main.gacha.banners.bloodmoon_gala.has("highlight"))
	if f == 200:
		quit()
	return false
