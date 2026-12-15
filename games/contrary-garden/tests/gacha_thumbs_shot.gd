extends SceneTree
## Nero 00:42 "the gacha doesn't have small arts for cards": stills of a ten-pull haul and the Merch Table
## -> /tmp/gt_haul.png, /tmp/gt_table.png
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _cer():
	var o = main.merch_root._overlay
	return o.get_child(0) if o != null and o.get_child_count() > 0 else null
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main._show_merch()
	if f == 10:
		var res := []
		for id in ["stadium_anthem_coin1", "stadium_anthem_coin2", "stadium_anthem_coin3", "daisy_anthem", "anthem_dandelion", "stadium_anthem_coin1", "stadium_anthem_coin2", "stadium_anthem_coin1", "stadium_anthem_coin3", "stadium_anthem_coin2"]:
			var it = main.gacha.item(id)
			res.append({"id": id, "name": it.get("name", id), "rarity": it.get("rarity", "common"), "new": true})
		main.merch_root._ceremony(res)
	if f > 14 and f < 400 and f % 6 == 0 and _cer() != null:
		_cer()._rip_all()
		if "moment" in _cer():
			_cer().moment = -1.0
	if f == 420:
		root.get_texture().get_image().save_png("/tmp/gt_haul.png")
		if _cer() != null:
			_cer()._end()
	if f == 440:
		for c in main.merch_root.get_children():
			if "table_open" in c:
				c.table_open = true
				c.queue_redraw()
	if f == 460:
		root.get_texture().get_image().save_png("/tmp/gt_table.png")
		quit()
	return false
