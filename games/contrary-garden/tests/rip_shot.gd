extends SceneTree
## Seed Packet Rip v2 (10 Dec): single pull (common seed), then a 10-pull grid with a 4★ and a 5★.
## Run: xvfb-run -a godot --path . --resolution 720x1280 -s tests/rip_shot.gd -- --portrait
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _save(p: String) -> void:
	root.get_texture().get_image().save_png(p)
func _find(n):
	if n.has_method("_rip_all"):
		return n
	for ch in n.get_children():
		var r = _find(ch)
		if r != null:
			return r
	return null
func _cer():
	return _find(root)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main._show_merch()
	if f == 10:
		main.merch_root._ceremony([{"id": "seed_thistle", "name": "Seed packet: Thistle", "rarity": "common", "new": true}])
	if f == 40: _save("/tmp/rip_1_ready.png")
	if f == 42: _cer()._rip(0)
	if f == 47: _save("/tmp/rip_2_burst.png")
	if f == 100: _save("/tmp/rip_3_card.png")
	if f == 104: _cer()._end()
	if f == 110:
		var r: Array = []
		var ids := ["seed_daisy","seed_fern","pen_mulch","seed_moss","gala_pitcher","seed_rose","pen_quota","seed_nightshade","bloodmoon_gala_coin2","gala_diva"]
		for id in ids:
			var it = main.merch_root.gacha.item(id)
			r.append({"id": id, "name": it.name, "rarity": it.rarity, "new": true})
		main.merch_root._ceremony(r)
	if f == 150: _save("/tmp/rip_4_ten_ready.png")
	if f == 152:
		var c = _cer()
		for i in 5: c._rip(i)
	if f == 160: _save("/tmp/rip_5_ten_row.png")
	if f == 175:
		_cer()._rip_all()
	if f == 205: _save("/tmp/rip_6_focus4.png")
	if f == 215: _cer()._leave_focus()
	if f == 250: _save("/tmp/rip_7_mid.png")
	if f == 260: _cer()._leave_focus()
	if f == 300: _save("/tmp/rip_8_focus5.png")
	if f == 330: _cer()._leave_focus()
	if f == 360: _save("/tmp/rip_9_haul.png")
	if f == 362: _cer()._end()
	if f == 370:
		_save("/tmp/rip_10_results.png")
		quit()
	return false
