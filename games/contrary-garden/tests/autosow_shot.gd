extends SceneTree
## Auto sow: --auto=one|all|both -> /tmp/autosow_<mode>_{before,after}.png
var main
var q
var f := 0
var st := "both"
func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--auto="):
			st = a.substr(7)
	load("res://scripts/quiet/quiet_screen.gd").AUTO_SOW = st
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
		for p in [[Vector2i(1, 1), "daisy"], [Vector2i(3, 3), "thistle"]]:
			R.sow(p[0], p[1])
		R.tick(70 * 60.0, false)
		R.events.clear()
		q.evo_q.clear()
		q.shouts.clear()
		q.seed = "daisy"
	if f == 15:
		root.get_texture().get_image().save_png("/tmp/autosow_%s_before.png" % st)
		q._auto_sow(st == "all")
	if f == 22 and st != "all":
		root.get_texture().get_image().save_png("/tmp/autosow_%s_mid.png" % st)
	if f == 60:
		q.toast_t = 0.0
		root.get_texture().get_image().save_png("/tmp/autosow_%s_after.png" % st)
		quit()
	return false
