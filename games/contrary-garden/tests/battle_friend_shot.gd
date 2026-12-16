extends SceneTree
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
		main.save["quiet"] = {"cells": [{"t": "soil", "p": {"species": "thistle", "form": "F"}}]}
		main.save["headliner_i"] = 1
		b.open()
		b.friends_open = true
		b.friend = b.read_code(b.my_code())
		b.friend.g = {"outfit": 1, "skull": 3, "hat": 3, "tool": 3}
		b.friend_msg = "Loaded: a Choir band with Headliner Thistle. Pick your band to fight them."
	if f == 10:
		root.get_viewport().get_texture().get_image().save_png("/tmp/fr_over.png")
		b.friends_open = false
	if f == 14:
		root.get_viewport().get_texture().get_image().save_png("/tmp/fr_pick.png")
		quit()
	return false
