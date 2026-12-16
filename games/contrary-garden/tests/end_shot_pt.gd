extends SceneTree
## Herbarium, Year's Gallery and the year's end on a portrait phone.
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _save(p: String) -> void:
	root.get_texture().get_image().save_png(p)
func _process(_d: float) -> bool:
	f += 1
	if f == 4:
		main.save["week_done"] = true
		main._start(false)
	if f == 8:
		main._show_herbarium()
	if f == 14:
		_save("/tmp/cg_end_herb.png")
		main.herb_sp = "crosses"
		main._fill_herbarium()
	if f == 18:
		_save("/tmp/cg_end_herb2.png")
		main.herb_root.visible = false
		for i in 3:
			var c = main.g._new_plant(["rose", "thistle", "daisy"][i])
			c.form = "BF"; c.water = 3; c.scars = 1
			main.g.cells[i + 6] = c
		main._show_end()
	if f == 60:
		_save("/tmp/cg_end_gallery.png")
		main.gallery_root.visible = false
	if f == 66:
		_save("/tmp/cg_end_end.png")
		quit()
	return false
