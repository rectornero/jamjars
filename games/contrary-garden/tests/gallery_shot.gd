extends SceneTree
## The Year's Gallery look (scripts/fx/gallery_look.gd): entrance, idle, and a small still show.
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _save(p: String) -> void:
	root.get_texture().get_image().save_png(p)
func _fill(put: Array) -> void:
	var g = main.g
	for i in g.cells.size():
		g.cells[i] = {"type": "empty"}
	for k in put:
		var c = g._new_plant(k[1]); c.form = k[2]; c.scars = k[3]
		g.cells[g._idx(k[0])] = c
	main._refresh()
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.greenhouse = true
		main.save["skins"] = {}
		main.save["week_done"] = true
		main._start(true)
		_fill([[Vector2i(1, 1), "thistle", "AF", 2], [Vector2i(2, 1), "rose", "BF", 1], [Vector2i(1, 3), "fern", "W", 3],
			[Vector2i(4, 2), "daisy", "A", 1], [Vector2i(3, 4), "amp_lily", "BL", 0], [Vector2i(4, 4), "moss", "S", 0]])
		main._show_gallery()
	if f == 10:
		_save("/tmp/cg_gallery_0.png")
	if f == 28:
		_save("/tmp/cg_gallery_1.png")
	if f == 153:
		_save("/tmp/cg_gallery_2.png")
		main.gallery_root.visible = false
		main.reduce_motion = true
		_fill([[Vector2i(1, 1), "nightshade", "AF", 0], [Vector2i(2, 1), "hush_tulip", "S", 0]])
		main._show_gallery()
	if f == 160:
		_save("/tmp/cg_gallery_3.png")
		quit()
		return true
	return false
