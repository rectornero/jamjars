extends SceneTree
## UI spec 4: the Duels band pick -> /tmp/pick_v2.png (env OLD=1 for the old panels)
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		var BS = load("res://scripts/battle/battle_screen.gd")
		BS.PICK_V2 = OS.get_environment("OLD") == ""
		main.save["battle_arch"] = "pit"
		main.save["decks"] = {"pit": DeckFill.deck()}
		main.show_cards()
	if f == 14:
		root.get_viewport().get_texture().get_image().save_png("/tmp/pick_v2.png")
		quit()
	return false
class DeckFill:
	static func deck() -> Array:
		var DB = load("res://scripts/ui/deck_builder.gd")
		var d: Array = DB.deck_for({}, "pit")
		d.pop_back()
		d.pop_back()
		return d
