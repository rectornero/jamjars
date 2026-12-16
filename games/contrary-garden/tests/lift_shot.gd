extends SceneTree
## 13 Dec: painted lift poses while dragging. Stills /tmp/lift_<n>.png
var main
var q
var f := 0
var k := 0
const SP := ["daisy", "thistle", "pitcher", "riot_poppy"]
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.erase("quiet")
		main.save["qtut"] = 99
		main.save.greenhouse = true
		main.show_quiet()
		q = main.quiet_root
		q.panel = ""
		q.R.dev_seeds = true
		for i in SP.size():
			q.R.sow(Vector2i(1 + i % 2, 1 + i / 2), SP[i])
		q.R.tick(4 * 3600.0, true)
		q.R.events.clear()
	if f >= 8 and f % 6 == 2 and k < SP.size():
		var p := Vector2i(1 + k % 2, 1 + k / 2)
		q.drag_from = p
		q.drag_pos = q._cell_center(p) + Vector2(60, -40)
		q.queue_redraw()
	if f >= 8 and f % 6 == 5 and k < SP.size():
		root.get_texture().get_image().save_png("/tmp/lift_%d.png" % k)
		k += 1
		if k >= SP.size():
			quit()
	return false
