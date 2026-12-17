extends SceneTree
## Deck builder card plate (Nero 17 Dec 19:32): hover/hold shows what a card does. /tmp/dbh_{plant,spell}.png
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/dbh_%s.png" % n)
func _hover(i: int) -> void:
	var d = main.decks_root
	var k := 0
	for bt in d.btns:
		if str(bt[1]).begins_with("card:"):
			if k == i:
				d.hover_id = str(bt[1]).substr(5)
				d.hover_r = bt[0]
				d.queue_redraw()
				return
			k += 1
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save["battle_arch"] = "pit"
		main.show_cards()
	if f == 8:
		main.show_decks("pit")
	if f == 12:
		_hover(0)
	if f == 16:
		_shot("plant")
		_hover(6)
	if f == 20:
		_shot("spell")
		quit()
	return false
