extends SceneTree
## Screens for the Wardrobe: the picker, the garden wearing skins, the Merch Stand's second banner.
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _save(p: String) -> void:
	root.get_texture().get_image().save_png(p)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.greenhouse = true
		main.gacha.greenhouse = true
		main.save["skins"] = {"thistle": "skin_chrome", "rose": "skin_spot", "daisy": "skin_bone", "fern": "skin_flame",
			"moss": "skin_tee", "nightshade": "skin_halo", "amp_lily": "skin_smoke"}
		main._start(true)
		var g = main.g
		for i in g.cells.size():
			g.cells[i] = {"type": "empty"}
		var put := [[7, "thistle", "BF"], [9, "rose", "AF"], [14, "daisy", "AF"], [16, "fern", "A"], [20, "moss", "BF"], [27, "nightshade", "W"], [22, "amp_lily", "BL"]]
		for k in put:
			var c = g._new_plant(k[1]); c.form = k[2]; c.scars = 1
			g.cells[k[0]] = c
		main._refresh()
	if f == 40:
		_save("/tmp/cg_ward_garden.png")
		main.show_wardrobe()
		main.ward_root.species = "rose"
	if f == 50:
		_save("/tmp/cg_ward_picker.png")
		main.ward_root.species = "thistle"
		main.skin_preview = "skin_collar"
	if f == 60:
		_save("/tmp/cg_ward_tryon.png")
		main.ward_root.species = "nightshade"
		main.skin_preview = ""
	if f == 66:
		_save("/tmp/cg_ward_halo.png")
		main.ward_root.species = "riot_poppy" if main.D.SPECIES.has("riot_poppy") else "moss"
		main.skin_preview = "skin_vest"
	if f == 68:
		_save("/tmp/cg_ward_vest.png")
		main.ward_root.species = "fern"
		main.skin_preview = "skin_paint"
	if f == 69:
		_save("/tmp/cg_ward_paint.png")
		main.ward_root.species = "moss"
		main.skin_preview = "skin_bandage"
	if f == 70:
		_save("/tmp/cg_ward_bandage.png")
		main.ward_root.close()
		main._show_merch()
	if f == 80:
		var p = main.get_child(main.get_child_count() - 1)
		if p.has_method("_select"):
			p._select("wardrobe")
	if f == 95:
		_save("/tmp/cg_ward_merch.png")
		quit()
		return true
	return false
