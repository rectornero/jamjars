extends SceneTree
## Seed Packet Rip frames: single pull (common seed), then a forced 10-pull with an epic+legend.
## Run: xvfb-run -a godot --path . --resolution 720x1280 -s tests/rip_shot.gd -- --portrait [--frames]
var main
var f := 0
var frames := false
var mode := 0
func _initialize() -> void:
	frames = "--frames" in OS.get_cmdline_user_args()
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _save(p: String) -> void:
	root.get_texture().get_image().save_png(p)
func _cer():
	var o = main.merch_root._overlay
	return o.get_child(0) if o != null and o.get_child_count() > 0 else null
func _process(_d: float) -> bool:
	f += 1
	if frames and f > 20:
		DirAccess.make_dir_recursive_absolute("/tmp/rip_frames")
		_save("/tmp/rip_frames/f%04d.png" % f)
	if f == 3:
		main._show_merch()
	if f == 10:
		var p = main.merch_root
		p._ceremony([{"id": "seed_thistle", "name": "Seed packet: Thistle", "rarity": "common", "new": true}])
	if f == 25: _save("/tmp/rip_1_drop.png")
	if f == 50:
		_save("/tmp/rip_2_ready.png")
		var c = _cer()
		c.tear = 0.4
	if f == 52: _save("/tmp/rip_3_swipe.png")
	if f == 60: _cer()._rip()
	if f == 66: _save("/tmp/rip_4_burst.png")
	if f == 140: _save("/tmp/rip_5_show.png")
	if f == 150:
		var r: Array = []
		var ids := ["seed_daisy","seed_fern","pen_mulch","seed_moss","pen_pit","seed_rose","pen_quota","seed_nightshade","pen_vorga","pen_bone"]
		for id in ids:
			var it = main.merch_root.gacha.item(id)
			r.append({"id": id, "name": it.name, "rarity": it.rarity, "new": true})
		main.merch_root._ceremony(r)
	if f == 195: _save("/tmp/rip_6_ten_ready.png")
	if f == 200: _cer()._rip()
	if f == 206: _save("/tmp/rip_7_ten_burst.png")
	if f == 330: _save("/tmp/rip_8_ten_show.png")
	if f == 336: _cer()._end()
	if f == 345:
		_save("/tmp/rip_9_results.png")
		quit()
	return false
