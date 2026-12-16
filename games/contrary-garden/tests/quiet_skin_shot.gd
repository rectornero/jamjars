extends SceneTree
## Plant skins from the plot (Nero 15:04). Stills /tmp/qsk_*.png
var main
var q
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.erase("quiet")
		main.save.greenhouse = true
		main.show_quiet()
		q = main.quiet_root
	if f == 8:
		q.panel = ""
		q.R.sow(Vector2i(2, 2), "thistle")
		q.R.tick(3600.0, false)
		q.R.events.clear()
		q.ring = Vector2i(2, 2)
	if f == 14:
		root.get_texture().get_image().save_png("/tmp/qsk_ring.png")
		q._ring_act("skin")
	if f == 22:
		root.get_texture().get_image().save_png("/tmp/qsk_ward.png")
		main.ward_root.close()
		q.panel = "more"
	if f == 28:
		root.get_texture().get_image().save_png("/tmp/qsk_more.png")
		quit()
	return false
