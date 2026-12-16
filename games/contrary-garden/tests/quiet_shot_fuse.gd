extends SceneTree
## Painted fusion models on the plot, and a fusion reveal with full art.
var main
var q
var f := 0
var tag := "land"
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	if "--portrait" in OS.get_cmdline_user_args():
		tag = "pt"
func _save(n: String) -> void:
	root.get_texture().get_image().save_png("/tmp/qfu_%s_%s.png" % [tag, n])
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.erase("quiet")
		main.save.greenhouse = true
		main.show_quiet()
		q = main.quiet_root
		q.panel = ""
		var R = q.R
		R.extend(99)
		for p in [[Vector2i(1, 0), "daisy"], [Vector2i(2, 0), "fern"], [Vector2i(1, 2), "daisy"], [Vector2i(2, 2), "thistle"], [Vector2i(3, 3), "fern"], [Vector2i(4, 3), "thistle"], [Vector2i(0, 4), "daisy"], [Vector2i(4, 1), "thistle"]]:
			R.sow(p[0], p[1])
		R.tick(70 * 60.0, false)
		R.events.clear()
		R.fuse_into(Vector2i(1, 0), Vector2i(2, 0))
		R.fuse_into(Vector2i(3, 3), Vector2i(4, 3))
		R.events.clear()
		R.fuse_into(Vector2i(1, 2), Vector2i(2, 2))
		main.save["evo_anim"] = "first"
		q._take_events()
	if f == 14:
		_save("reveal")
		q.reveal = {}
		q.reveal_q.clear()
		q.sel = Vector2i(1, 2)
	if f == 22:
		_save("plot")
		quit()
	return false
