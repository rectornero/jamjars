extends SceneTree
## v0.9.2 field clarity: Cistern chip, furrows, bands, payoff labels, tonight's risk, night pop-ups.
var main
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
		main.save["skins"] = {}
		main.save["week_done"] = true
		main._start(true)
		var g = main.g
		for i in g.cells.size():
			g.cells[i] = {"type": "empty"}
		var put := [[Vector2i(1, 1), "thistle", "A", 4, 2, 0], [Vector2i(2, 1), "thistle", "S", 2, 1, 0], [Vector2i(1, 3), "fern", "B", 3, 3, 0],
			[Vector2i(2, 3), "fern", "S", 1, 2, 0], [Vector2i(4, 2), "rose", "A", 0, 1, 1], [Vector2i(4, 4), "moss", "S", 3, 1, 0], [Vector2i(3, 4), "amp_lily", "BL", 0, 2, 0], [Vector2i(5, 4), "daisy", "AF", 0, 2, 0]]
		for k in put:
			var c = g._new_plant(k[1]); c.form = k[2]; c.still = k[3]; c.water = k[4]; c.wilt = k[5]
			g.cells[g._idx(k[0])] = c
		g.cells[g._idx(Vector2i(1, 2))] = {"type": "furrow"}
		g.cells[g._idx(Vector2i(5, 5))] = {"type": "furrow"}
		g.cistern = 5
		main._refresh()
	if f == 30:
		_save("/tmp/cg_field_day.png")
		main._do_abstain()
	if f == 110:
		_save("/tmp/cg_field_night.png")
		quit()
		return true
	return false
