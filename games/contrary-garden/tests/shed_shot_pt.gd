extends SceneTree
## Portrait Shed hub: games, plants (with a result), trade. Run with -- --portrait at 720x1280.
var main
var hub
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
		main._start(true)
		var g = main.g
		var put := [["thistle", "BF", 2], ["rose", "A", 1], ["fern", "W", 0], ["nightshade", "S", 0], ["daisy", "AF", 1], ["moss", "B", 0]]
		for k in put.size():
			var c = g._new_plant(put[k][0]); c.form = put[k][1]; c.scars = put[k][2]
			g.cells[k] = c
		g.seeds["thistle"] = 2
		g.seeds["rose"] = 1
		main.show_shed()
		hub = main.shed_root
	if f == 12:
		_save("/tmp/cg_shedpt_games.png")
		hub._choose(0)
		hub.last = {"grade": 2, "grade_name": "PERFECT", "mulch": 6}
		hub.last_t = 1.0
	if f == 20:
		_save("/tmp/cg_shedpt_plants.png")
		hub.step = "games"
		hub._open_trade()
		hub._give("thistle")
	if f == 28:
		_save("/tmp/cg_shedpt_trade.png")
		quit()
	return false
