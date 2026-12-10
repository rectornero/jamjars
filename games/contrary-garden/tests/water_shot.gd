extends SceneTree
## Water look: --water=water|blood|ichor -> /tmp/water_<style>.png a moment after watering
var main
var q
var f := 0
var st := "water"
func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--water="):
			st = a.substr(8)
	load("res://scripts/quiet/quiet_screen.gd").WATER_STYLE = st
	seed(4)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save.erase("quiet")
		main.save.greenhouse = true
		main.show_quiet()
		q = main.quiet_root
		q.panel = ""
		var R = q.R
		R.extend(99)
		R.extend(99)
		for p in [[Vector2i(1, 1), "daisy"], [Vector2i(2, 2), "rose"], [Vector2i(3, 1), "thistle"]]:
			R.sow(p[0], p[1])
		R.tick(70 * 60.0, false)
		R.events.clear()
		q.evo_q.clear()
		q.shouts.clear()
	if f == 20:
		seed(4)
		q._tap(Vector2i(2, 2))
		q._ring_act("water")
		if st != "water" and q.splats.is_empty():
			q._splat(q.WATER_COLS[st], 1)
	if f == 36:
		root.get_texture().get_image().save_png("/tmp/water_%s.png" % st)
		quit()
	return false
