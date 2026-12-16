extends SceneTree
## v0.9.5 fixes: Riot Poppy Fury stays out of Shout-Off Volume; a Requiem Orchid disturbed on the last day wards nothing.
## Run: godot --headless --path . -s tests/fixes_test.gd
const GardenT := preload("res://scripts/garden.gd")
const ShowT := preload("res://scripts/showdown.gd")
const D := preload("res://scripts/data.gd")
var fails := 0
func ok(cond: bool, what: String) -> void:
	if cond:
		print("ok   " + what)
	else:
		fails += 1
		print("FAIL " + what)
func _garden() -> Variant:
	var g = GardenT.new()
	g.setup(4242, D.SPECIES_ORDER)
	for i in g.cells.size():
		g.cells[i] = {"type": "empty"}
	return g
func _init() -> void:
	# 1. Riot Poppy: the lent Fury is not Volume
	var g = _garden()
	var t = g._new_plant("thistle"); t.form = "A"
	g.cells[0] = t
	var sh = ShowT.new()
	sh.setup(g)
	var plain: int = sh.volume(t)
	t["riot"] = 1
	ok(sh.volume(t) == plain, "Riot Poppy Fury does not raise Shout-Off Volume (%d vs %d)" % [sh.volume(t), plain])
	t["riot"] = 0
	t["fury"] = 2
	ok(sh.volume(t) == plain, "own Fury does not raise Volume either")
	# 2. Requiem Orchid: untouched wards the seedling beside it
	g = _garden()
	var o = g._new_plant("requiem_orchid"); o.form = "BL"
	var s = g._new_plant("daisy")
	g.cells[0] = o
	g.cells[1] = s
	g._frost()
	ok(g.cells[1].type == "plant", "an untouched Requiem Orchid wards the seedling beside it")
	# touched on the last day: silent through the Frost
	g = _garden()
	o = g._new_plant("requiem_orchid"); o.form = "BL"; o["touched_last"] = true
	s = g._new_plant("daisy")
	g.cells[0] = o
	g.cells[1] = s
	g._frost()
	ok(g.cells[1].type != "plant", "an Orchid disturbed on the last day wards nothing (seedling is %s)" % g.cells[1].type)
	ok(g.cells[0].type == "plant" and not g.cells[0].touched, "the Orchid itself is left as it was")
	# the flag is set by the night itself
	g = _garden()
	o = g._new_plant("requiem_orchid"); o.form = "BL"; o.water = 3
	g.cells[0] = o
	g.cells[0].touched = true
	g._night()
	ok(g.cells[0].get("touched_last", false) and not g.cells[0].touched, "the night remembers who was disturbed that day")
	# 3. the field can tell when a flower will cross tonight
	g = _garden()
	o = g._new_plant("amp_lily"); o.form = "BL"
	var a1 = g._new_plant("thistle"); a1.form = "A"
	var a2 = g._new_plant("fern"); a2.form = "A"
	g.cells[1] = o
	g.cells[0] = a1
	ok(g.cross_preview(Vector2i(1, 0)) == "", "one adult beside a flower: no cross")
	g.cells[2] = a2
	ok(g.cross_preview(Vector2i(1, 0)) != "", "two different adults beside a singing flower: cross tonight (%s)" % g.cross_preview(Vector2i(1, 0)))
	g.cells[1].touched = true
	ok(g.cross_preview(Vector2i(1, 0)) == "", "a disturbed flower crosses nothing")
	# 4. Nero 7 Dec 18:47: reach 2 steps (diamond), once a year
	g = _garden()
	o = g._new_plant("amp_lily"); o.form = "BL"
	g.cells[g._idx(Vector2i(2, 2))] = o
	var b1 = g._new_plant("thistle"); b1.form = "A"
	var b2 = g._new_plant("fern"); b2.form = "A"
	g.cells[g._idx(Vector2i(4, 2))] = b1  # 2 steps along the row
	g.cells[g._idx(Vector2i(3, 3))] = b2  # diagonal
	ok(g.cross_preview(Vector2i(2, 2)) != "", "adults 2 steps away and on the diagonal cross")
	g.cells[g._idx(Vector2i(3, 3))] = {"type": "empty"}
	g.cells[g._idx(Vector2i(3, 4))] = b2  # a knight's move: 3 steps
	ok(g.cross_preview(Vector2i(2, 2)) == "", "an adult 3 steps away does not count")
	g.cells[g._idx(Vector2i(3, 4))] = {"type": "empty"}
	g.cells[g._idx(Vector2i(2, 0))] = b2  # 2 steps up the column
	g._pollinate()
	ok(g.crosses.size() == 1, "the flower crosses once")
	g.crosses.clear()
	g.day = 15  # next season
	g._pollinate()
	ok(g.crosses.size() == 0 and g.cross_preview(Vector2i(2, 2)) == "", "and not again the same year")
	print("fixes_test: %d failures" % fails)
	quit(1 if fails > 0 else 0)
