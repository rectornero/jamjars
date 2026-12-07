extends SceneTree
## The evening page inside the real game: Clem's page through main._pick_place, then the list view with
## its "Room view" chip, then the same page at text size 1.5 with high contrast.
##   xvfb-run -a godot --path . -s tests/warm_hub_live.gd -- --shot
## Writes /tmp/hub_live_room.png, /tmp/hub_live_list.png, /tmp/hub_live_large.png.

var main
var f := 0


func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)


func _shot(p: String) -> void:
	root.get_viewport().get_texture().get_image().save_png(p)
	print("saved ", p)


func _process(_d: float) -> bool:
	f += 1
	match f:
		3:
			main.save.name = "Robin"
			main.save.hearts = {"clem": 6}
			main.save.needs = {}
			main.save["nights"] = {}
			main.save["opps"] = {}
			main.save.erase("hub_list")
			var nd: Dictionary = main.N.get_needs(main.save, "clem")
			nd["rest"] = 72
			nd["closeness"] = 48
			nd["board"] = 30
			nd["places"] = 64
			main._pick_place("clem")
		60:
			_shot("/tmp/hub_live_room.png")
			main.warm.hub_page.list_view.emit()
		90:
			_shot("/tmp/hub_live_list.png")
			main.save["hub_list"] = false
			main.settings.values["text_scale"] = 1.5
			main.settings.values["high_contrast"] = true
			main._pick_place("clem")
		150:
			for o in main.warm.hub_page.options:
				if o.kind == "help":
					o.grab_focus()
		180:
			_shot("/tmp/hub_live_large.png")
			main.settings.values["text_scale"] = 1.0
			main.settings.values["high_contrast"] = false
			return true
	return false
