extends SceneTree
## Deck builder stills -> /tmp/db_{pick,band,borrow}.png
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/db_%s.png" % n)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save["battle_arch"] = "pit"
		main.show_cards()
	if f == 10:
		_shot("pick")
		main.show_decks("pit")
		var d = main.decks_root
		d.deck.erase("death_wall")
		d.deck.erase("death_wall")
		d.deck.append("frost")
		d.deck.append("anthem")
	if f == 14:
		_shot("band")
		main.decks_root.tab = "borrow"
		main.decks_root.queue_redraw()
	if f == 18:
		_shot("borrow")
		quit()
	return false
