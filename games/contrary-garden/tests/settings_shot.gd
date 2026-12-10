extends SceneTree
## QA 1.0: the one Settings, opened from the title. Stills /tmp/st_*.png; args: devs
var main
var f := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _save(n: String) -> void:
	root.get_texture().get_image().save_png("/tmp/st_%s.png" % n)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save["vol_music"] = 6
		if "devs" in OS.get_cmdline_user_args():
			main.save["dev_unlocked"] = true
		main.open_settings()
	if f == 12:
		_save("settings")
		main.quiet_root._act("text_size", 2)
		main.quiet_root._act("reduce_motion", true)
	if f == 18:
		_save("settings_big")
		main.quiet_root._act("close_panel", null)
	if f == 24:
		print("SCREEN AFTER CLOSE: ", main.screen, " reduce=", main.save.get("reduce_motion"), " size=", main.save.get("text_size"))
		main.quiet_root.TEXT_K = 1.18
		quit()
	return false
