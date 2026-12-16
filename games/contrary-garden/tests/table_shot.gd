extends SceneTree
## Nero 23:57: Merch Table in coins -> /tmp/table.png, /tmp/stand.png
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.gacha.resources["coins"] = 14
		main.gacha.resources["mulch"] = 40
		main._show_merch()
	if f == 14:
		root.get_viewport().get_texture().get_image().save_png("/tmp/stand.png")
		for c in main.get_children():
			if c.get("table_open") != null:
				c.table_open = true
			for c2 in c.get_children():
				if c2.get("table_open") != null:
					c2.table_open = true
	if f == 20:
		root.get_viewport().get_texture().get_image().save_png("/tmp/table.png")
		quit()
	return false
