extends SceneTree
## Drives the Shed through each of its games once and saves screenshots to /tmp/cg_shed_*.png.
var main
var step := 0
var hub
var before := ""
var mulch0 := 0
var gi := 0
const GAMES := ["thorn_duel", "rehearsal", "headbang", "thorn_toss", "crowd_surf", "glass_scream"]
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	step += 1
	if step == 3:
		main.save.greenhouse = true
		main._start(true)
		var g = main.g
		for i in g.cells.size():
			g.cells[i] = {"type": "empty"}
		var put := [["thistle", "BF", 2], ["rose", "A", 1], ["fern", "W", 0], ["nightshade", "S", 0], ["daisy", "AF", 1], ["moss", "B", 0], ["amp_lily", "BL", 0]]
		for k in put.size():
			var c = g._new_plant(put[k][0]); c.form = put[k][1]; c.scars = put[k][2]
			g.cells[k] = c
		before = _core(g.cells)
		mulch0 = main._mulch()
		main.show_shed()
		hub = main.shed_root
		hub.hover = 0
	if step == 15:
		_save("/tmp/cg_shed_games.png")
	var base := 20 + gi * 120
	if gi < GAMES.size():
		if step == base:
			hub.step = "games"
			hub._choose(gi)
			hub.hover = 0
		if step == base + 10 and gi == 0:
			_save("/tmp/cg_shed_plants.png")
		if step == base + 12:
			hub._launch(hub.plants[0] if gi != 1 else hub.plants.filter(func(c): return c.species == "amp_lily")[0])
		if step == base + 20:
			_save("/tmp/cg_shed_%s_ready.png" % GAMES[gi])
			hub.game_node.start()
		if step == base + 80:
			_save("/tmp/cg_shed_%s_play.png" % GAMES[gi])
			hub.game_node._end()
		if step == base + 95:
			_save("/tmp/cg_shed_%s_done.png" % GAMES[gi])
			var e := InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
			e.pressed = true
			hub.game_node._base_input(e)
		if step == base + 110:
			print("%s: finished, node freed %s" % [GAMES[gi], str(hub.game_node == null)])
			gi += 1
	elif step == base + 1:
		hub.step = "games"
		hub._open_trade()
		var before_seeds: int = main.g.seeds.get("rose", 0)
		main.g.seeds["rose"] = before_seeds + 1
		hub._give("rose")
		print("gave rose: ", hub.given, " seeds ", main.g.seeds.get("rose", 0) == before_seeds)
		hub.code_edit.text = hub.given
		hub._take()
		print("own code refused: ", not hub.trade_ok)
		hub.code_edit.text = load("res://scripts/trade.gd").encode("daisy+rose", 4242)
		hub._take()
		print("friend code taken: ", hub.trade_ok, " daisy+rose ", main.g.seeds.get("daisy+rose", 0))
		hub._take()
	elif step == base + 4:
		hub.code_edit.text = load("res://scripts/trade.gd").encode("daisy+rose", 4242)
		hub._take()
		print("same code twice refused: ", not hub.trade_ok)
		hub.code_edit.text = ""
	elif step == base + 8:
		_save("/tmp/cg_shed_trade.png")
		hub.visible = false
	elif step == base + 10:
		_save("/tmp/cg_shed_after.png")
		print("plot unchanged: %s" % str(_core(main.g.cells) == before))
		print("mulch %d -> %d" % [mulch0, main._mulch()])
		quit()
		return true
	return false
## The fields a run depends on (main's own refresh adds display keys like "amp" to cells).
func _core(cells: Array) -> String:
	var out := []
	for c in cells:
		var k := {}
		for f in ["type", "species", "form", "scars", "still", "calm", "water", "fury", "touched", "graft"]:
			if c.has(f):
				k[f] = c[f]
		out.append(k)
	return var_to_str(out)
func _save(p: String) -> void:
	root.get_texture().get_image().save_png(p)
