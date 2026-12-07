extends SceneTree
## Renders the main screens to PNG. xvfb-run godot --path . -s tests/shot.gd -- out=/tmp/cs
var out := "/tmp/cs"
var m

func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
	DirAccess.make_dir_recursive_absolute(out)
	m = load("res://main.tscn").instantiate()
	m.shot_mode = true
	root.add_child(m)
	_run()

func _snap(name: String) -> void:
	for i in 4:
		await process_frame
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(out + "/" + name + ".png")
	print("saved ", name)

func _run() -> void:
	await process_frame
	await _snap("01-title")
	m.st.seen_help = true
	m.start_week(true)
	await _snap("02-night1-empty")
	m.placement = {"nero": "bridge", "matilda": "bridge", "charlotte": "galley", "aria": "galley", "mara": "pumphouse", "zephir": "pumphouse"}
	m.selected = "laura"
	m._refresh()
	await _snap("03-night1-placed")
	m.ring()
	await _snap("04-log")
	m.st.index = 3
	m.st.tired = {"mara": true, "nero": true}
	m.st.carry = {"hold": 1}
	m._begin_night()
	m.st.order = "pillow_fort"
	m.night["order"] = "pillow_fort"
	m._ask_laura()
	m.selected = ""
	m.hovered = "mara"
	m._refresh()
	await _snap("05-night4-squall")
	m.show_gacha(m.show_title)
	await _snap("06-stall")
	m.st.stars = [3, 3, 2, 3, 3, 2, 3]
	m.st.laughs = 21
	m.show_end(19)
	await _snap("07-end")
	m.show_title()
	m.show_settings()
	await _snap("08-settings")
	m.st.notebook = {"nero_nap": true, "mara_kick": true, "laura_round": true, "wish": true}
	m.show_notebook()
	await _snap("09-notebook")
	quit()
