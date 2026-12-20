extends SceneTree
## 20 Dec (Nero "a God ... still a 1-space plant"): giants of species with no painted ladder
## (strangler fig, elder oak, nettle) next to a painted one. Writes /tmp/godsize.png.
var main
var b
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("doom")
		var R = b.R
		R.tiles = {}
		for s in 2:
			for q in R.plants(s): R.put(s, q, {})
		var last: int = R.ROWS - 1
		var g = R._new_plant("strangler_fig"); g.stage = 5
		R.put(0, Vector2i(0, last), g)
		var c = R._new_plant("elder_oak"); c.stage = 4
		R.put(0, Vector2i(3, last), c)
		var t = R._new_plant("nettle"); t.stage = 3
		R.put(0, Vector2i(2, 0), t)
		var m = R._new_plant("moss"); m.stage = 5
		R.put(1, Vector2i(3, last), m)
		R._giant_room(0)
		R._giant_room(1)
		b.info = ""
	if f == 14:
		root.get_texture().get_image().save_png("/tmp/godsize.png")
		quit()
	return false
