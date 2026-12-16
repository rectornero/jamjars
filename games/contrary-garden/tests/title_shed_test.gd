extends SceneTree
## The Shed opened from the title (no year in progress): games work, trade says to start a year.
var main
var f := 0
var hub
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save["dev_classic"] = true   # the Shed is hidden from players since Nero 18:55
		var e := InputEventKey.new()
		e.keycode = KEY_T
		e.pressed = true
		main._unhandled_key_input(e)
		hub = main.shed_root
		print("shed open from title: ", hub != null and hub.visible)
		hub._choose(0)
		print("plants offered: ", hub.plants.size())
		hub._launch(hub.plants[0])
	if f == 8:
		hub.game_node.start()
	if f == 12:
		hub.game_node._end()
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = true
		hub.game_node._base_input(e)
	if f == 16:
		print("game freed: ", hub.game_node == null)
		hub._back()
		hub._open_trade()
		print("trade blocked without a year: ", not hub._can_trade(), " · ", hub.trade_msg)
		quit()
		return true
	return false
