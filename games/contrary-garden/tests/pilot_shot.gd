extends SceneTree
## Cel style pilot (Nero 23:59 "A with background"): the Thistle's new card + models in a battle -> /tmp/pilot.png
var main
var b
var f := 0
const P := "/mnt/project-files/jamjars/contrary-garden/quiet-art/style-pilot/"
func _img(n: String) -> Texture2D:
	var im := Image.load_from_file(P + n)
	return ImageTexture.create_from_image(im)
func _process(_d: float) -> bool:
	f += 1
	if f == 1:
		main = load("res://main.tscn").instantiate()
		root.add_child(main)
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.rival_id = "grimgor"
		b.tex["merch/cards/thistle.jpg"] = _img("thistle_card.png")
		b.tex["models/thistle_S.png"] = _img("thistle_model_S.png")
		b.tex["models/thistle_B.png"] = _img("thistle_model_B.png")
		b.tex["models/thistle_BF.png"] = _img("thistle_model_BF.png")
		b.start("pit")
		var R = b.R
		R.side[0].hand = ["sow_thistle", "sow_rose", "mosh", "sow_riot_poppy", "fuse"]
		R.side[0].water = 6
		for i in 3:
			var c = R._new_plant("thistle")
			c.stage = i
			R.put(0, Vector2i(1 + i, 0), c)
		var c2 = R._new_plant("rose")
		c2.stage = 2
		R.put(0, Vector2i(0, 1), c2)
		b.info = ""
	if f == 14:
		root.get_viewport().get_texture().get_image().save_png("/tmp/pilot.png")
		b.peek_card = "sow_thistle"
	if f == 18:
		root.get_viewport().get_texture().get_image().save_png("/tmp/pilot_peek.png")
		quit()
	return false
