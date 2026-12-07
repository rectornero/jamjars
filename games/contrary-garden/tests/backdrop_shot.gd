extends SceneTree
## The seasonal backdrop (scripts/fx/backdrop.gd): one frame per season, one at dusk, one after the Long Frost.
## Run: xvfb-run -a godot --path . -s tests/backdrop_shot.gd   -> /tmp/cg_backdrop_<name>.png
var main
var f := 0
# day, gestures today, over, name
const SHOTS := [[1, 0, false, "spring"], [11, 0, false, "summer"], [21, 0, false, "autumn"], [31, 0, false, "cold"],
	[11, 3, false, "dusk"], [40, 0, true, "frost"]]
const STEP := 14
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
	if f >= 12:
		var k := (f - 12) / STEP
		var ph := (f - 12) % STEP
		if k >= SHOTS.size():
			quit()
			return true
		var s: Array = SHOTS[k]
		if ph == 0:
			main.g.day = s[0]
			main.g.gestures_today = s[1]
			main.g.over = s[2]
			main.t_total += 7.3   # let the motes spread out between shots
			main._refresh()
		if ph == STEP - 2:
			_save("/tmp/cg_backdrop_%s.png" % s[3])
	return false
