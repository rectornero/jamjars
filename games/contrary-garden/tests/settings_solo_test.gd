extends SceneTree
## Settings from the title is its own screen (Nero 21 Dec 15:55 "from settings, I can still get to the old
## garden"): no route into the Quiet Plot. Run: godot --headless -s tests/settings_solo_test.gd
## Also saves /tmp/ux/settings_help.png when run with a window (How it works, Duels pages only).
var main
var f := 0
var fails := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("FAIL: ", what)
func _process(_d: float) -> bool:
	f += 1
	var q = main.quiet_root
	match f:
		5:
			main.save["dev_classic"] = false
			main._show_title()
			main.open_settings()
		10:
			_ok(q.solo_settings, "solo on")
			_ok(q.panel == "settings", "settings panel open")
			# a tap outside the panel does nothing (it used to drop you on the plot)
			q._act("panel", "help")
		14:
			_ok(q.panel == "help", "How it works opens")
			_ok(q._manual_pages().size() == q.MANUAL.size() - 3, "only the duel + story pages")
			if DisplayServer.get_name() != "headless":
				DirAccess.make_dir_recursive_absolute("/tmp/ux")
				root.get_viewport().get_texture().get_image().save_png("/tmp/ux/settings_help.png")
			q._act("close_panel", null)
		18:
			_ok(q.panel == "settings", "Done on How it works goes back to Settings")
			q._act("close_panel", null)
		22:
			_ok(not q.visible, "Back to the title closes the screen")
			_ok(main.screen == "title", "on the title (was %s)" % main.screen)
			_ok(not q.solo_settings, "solo off after closing")
			# the classic garden (dev) still gets the old Settings over the plot
			main.save["dev_classic"] = true
			main.open_settings()
		26:
			_ok(not q.solo_settings, "dev_classic: old Settings over the plot")
			q._act("close_panel", null)
			main.save["dev_classic"] = false
			main._write_save()   # leave the test save as it was (the classic flag off)
			print("settings_solo_test: ", "ALL PASS" if fails == 0 else "%d FAIL" % fails)
			quit(fails)
	return false
