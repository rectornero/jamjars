extends SceneTree
## Renders scripted screens to PNG for checking: godot --path . -s tests/shot.gd
var main
var step := 0
var stg
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	step += 1
	if step == 10:
		_save("/tmp/cg_title.png")
		main.save.greenhouse = true
		main.gacha.unlock_all(true)
		main._start(false)
	if step == 14:
		var g = main.g
		for i in g.cells.size():
			g.cells[i] = {"type": "empty"}
		var put = func(p: Vector2i, sp: String, form: String, extra: Dictionary = {}):
			var c = g._new_plant(sp)
			c.form = form
			c.water = 3
			c.merge(extra, true)
			g.cells[g._idx(p)] = c
		put.call(Vector2i(1, 1), "amp_lily", "BL")
		put.call(Vector2i(0, 1), "daisy", "B", {"scars": 1})
		put.call(Vector2i(2, 1), "fern", "A", {"fury": 2})
		put.call(Vector2i(1, 2), "rose", "BF", {"scars": 2})
		put.call(Vector2i(4, 1), "riot_poppy", "BL")
		put.call(Vector2i(4, 2), "thistle", "W")
		put.call(Vector2i(3, 3), "hush_tulip", "BL")
		put.call(Vector2i(4, 4), "ballad_iris", "BL")
		put.call(Vector2i(1, 4), "requiem_orchid", "BL")
		put.call(Vector2i(2, 4), "nightshade", "S")
		put.call(Vector2i(0, 4), "moss", "AF", {"graft": "rose"})
		put.call(Vector2i(5, 5), "ballad_iris", "S")
		put.call(Vector2i(0, 0), "daisy", "S")
		put.call(Vector2i(1, 0), "thistle", "S")
		put.call(Vector2i(2, 0), "nightshade", "B")
		put.call(Vector2i(0, 2), "fern", "W")
		put.call(Vector2i(2, 5), "moss", "B")
		put.call(Vector2i(3, 5), "rose", "A")
		put.call(Vector2i(4, 5), "daisy", "W")
		put.call(Vector2i(0, 5), "nightshade", "BF", {"scars": 2})
		g.cells[g._idx(Vector2i(3, 1))] = {"type": "stone"}
		g.cells[g._idx(Vector2i(5, 3))] = {"type": "grave", "name": "Rose Bud", "epitaph": "x", "species": "rose"}
		g.seeds["daisy+fern"] = 1
		g.act("stone", Vector2i(5, 0))
		main.marks[Vector2i(2, 2)] = 1
		main.hover = Vector2i(2, 1)
		main.lunges[Vector2i(1, 2)] = {"t": 0.2, "dir": Vector2(1, 0)}
		main.gesture = "baptise"
		main._refresh()
	if step == 40:
		_save("/tmp/cg_play.png")
		main.anim_queue.append({"pos": Vector2i(4, 2), "species": "thistle", "form": "W", "name": "The Thistle Alone", "before": "Wandering Thistle", "first": true, "wild": true})
		main.anim_t = 0.0
	if step == 60:
		main.gacha.resources["mulch"] = 23
		main._show_armoury()
		main.arm_root.hover = 2
	if step == 75:
		_save("/tmp/cg_armoury.png")
		main.arm_root.mode = "sell"
		main.arm_root.stamp_t = 0.5
		main.arm_root._layout()
	if step == 85:
		_save("/tmp/cg_armoury_sell.png")
		main.arm_root.visible = false
	if step == 100:
		main.anim_t = 1.4
	if step == 110:
		_save("/tmp/cg_evolve.png")
		main.anim_queue.clear()
		main.herb_sp = "riot_poppy"
		main._show_herbarium()
	if step == 125:
		_save("/tmp/cg_herb.png")
		main.herb_sp = "rose"
		main.save.greenhouse = true
		main._fill_herbarium()
	if step == 135:
		_save("/tmp/cg_herb2.png")
		main.herb_root.visible = false
		main.save.tends = 2345678
		main._show_perfect()
	if step == 150:
		_save("/tmp/cg_perfect.png")
		main.perfect_root.visible = false
		main.g._frost()
		main._show_end()
	if step == 165:
		_save("/tmp/cg_end.png")
		main.end_root.visible = false
		for c in main.g.cells:
			if c.type == "plant":
				c["calm"] = 7
		main._start_shout()
		stg = main.get_child(main.get_child_count() - 1)
	if step == 180:
		stg.sel = 1
		stg.hover_slot = 1
		_save("/tmp/cg_shout_lineup.png")
		stg._begin()
		stg._enter("call")
	if step > 180 and step < 200:
		stg.t0_us = Time.get_ticks_usec() - 1700000
	if step == 200:
		_save("/tmp/cg_shout_call.png")
		stg._enter("response")
		stg.presses = [[1.33, 1.4], [1.66, 1.7]]
		stg.words = [["ROOTS", 0.2, 0]]
		stg.bang = 1.0
	if step > 200 and step < 220:
		stg.t0_us = Time.get_ticks_usec() - 1800000
	if step == 220:
		_save("/tmp/cg_shout_response.png")
		stg.presses = []
		for n in stg.ShowT.note_times(stg.ShowT.song_type(stg.sh.mine[0])):
			stg.presses.append([n[0] + 0.02, n[1] + 0.02])
		stg._enter("result")
	if step == 235:
		_save("/tmp/cg_shout_result.png")
		stg.sh.verses.clear()
		stg.sh.resolve(0, 2)
		stg.sh.resolve(1, 2)
		stg._enter("verdict")
	if step == 250:
		_save("/tmp/cg_shout_verdict.png")
		main.gacha.unlock_all(false)
		main.gacha.add_resource("mulch", 30)
		main._show_merch()
	if step == 270:
		_save("/tmp/cg_merch.png")
		quit()
		return true
	return false
func _save(p: String) -> void:
	root.get_texture().get_image().save_png(p)
