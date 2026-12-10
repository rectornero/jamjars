extends SceneTree
## Nero 14:29: Merge all, Baptise all, Lock, seeds on the bar, +N counters. Stills /tmp/qa_*.png
var main
var q
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _save(n: String) -> void:
	root.get_texture().get_image().save_png("/tmp/qa_%s.png" % n)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.erase("quiet")
		main.save.greenhouse = true
		main.show_quiet()
		q = main.quiet_root
	if f == 8:
		q.panel = ""
		var R = q.R
		R.extend(99)
		R.extend(99)
		for p in [[Vector2i(1, 0), "daisy"], [Vector2i(2, 0), "daisy"], [Vector2i(1, 1), "fern"], [Vector2i(1, 2), "fern"], [Vector2i(3, 1), "rose"], [Vector2i(4, 1), "rose"], [Vector2i(3, 3), "thistle"]]:
			R.sow(p[0], p[1])
		R.tick(3 * 3600.0, false)
		R.events.clear()
		R.toggle_lock(Vector2i(3, 3))
		R.merge_all()
		R.events.clear()
	if f == 16:
		_save("plot")
		q.ring = Vector2i(3, 3)
	if f == 22:
		_save("ring")
		quit()
	return false
