extends SceneTree
## Renders screens to PNG for review: godot --path . -s tests/place_shot.gd -- <outdir>

var out := "/tmp/op_shots"

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	_run.call_deferred()


func _snap(name: String) -> void:
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(out.path_join(name + ".png"))
	print("shot ", name)


func _run() -> void:
	var m = load("res://scripts/place/place_root.gd").new()
	m.shot_mode = true
	root.add_child(m)
	m.st.wipe()
	m.st = preload("res://scripts/place/state.gd").new()
	m.st.player_name = "Sam"
	m.st.intro_seen = true
	await _snap("01_title")
	m.show_name()
	await _snap("02_name")
	m.room = "bridge"
	m.show_ship()
	await _snap("03a_guide")
	m.st.guide_seen = true
	m.show_ship()
	await _snap("03_bridge")
	m.st.guide_seen = true
	m.show_ship()
	await _snap("03b_duo_button")
	var dl := []
	for g in preload("res://scripts/place/data.gd").DUOS["nero+zephir"]:
		dl.append(["sline", g[0], g[1], g[2]])
	m.play_scene(dl, func(): pass, ["nero", "zephir"])
	m._next_step()
	await _snap("03c_duo_scene")
	m.st.sits_left = 3
	m.st.duos_seen = []
	m.show_ship()
	m.start_talk("nero")
	for i in 3:
		m._next_step()
	await _snap("04_talk_line")
	while not m._steps.is_empty() and m._steps[0][0] != "listen":
		m._next_step()
	m._next_step()
	await _snap("05_listen")
	m.st.listen("nero", "tease")
	m._next_step()
	await _snap("06_question")
	m._steps = [["ask_them"], ["question", "drink"]]
	m._next_step()
	await _snap("06b_ask_them")
	m.st.answer("nero", "drink", 0)
	m._steps = [["end_story"]]
	m._next_step()
	await _snap("07_end")
	# give the room some decor and keepsakes
	m.gacha.add_resource("barley", 300)
	m.gacha.pull("little_contract", "barley", 10)
	m.gacha.pull("sonnet_post", "barley", 10)
	m.st.keepsakes = ["ks_aria", "ks_zephir", "ks_laura"]
	m.room = "ourplace"
	m.show_ship()
	await _snap("08_ourplace")
	m.gacha.add_resource("barley", 20000)
	for b in m.gacha.banner_order:
		for it in m.gacha.banners[b].pool:
			if not m.gacha.owns(it.id):
				m.gacha.take(it.id, "barley")
	m.st.keepsakes = ["ks_nero", "ks_laura", "ks_charlotte", "ks_aria", "ks_zephir"]
	m.st.gathered = true
	m.show_ship()
	await _snap("08d_ourplace_full")
	m.st.gathered = false
	for id in m.st.talks_done.keys():
		m.st.talks_done[id] = 5
	m.show_ship()
	await _snap("08b_gather_button")
	var lines := []
	for g in preload("res://scripts/place/data.gd").GATHERING:
		lines.append(["sline", g[0], g[1], g[2]])
	m.play_scene(lines, func(): pass, true)
	m._next_step()
	await _snap("08c_gathering")
	m.st.gathered = true
	m.room = "ourplace"
	m.show_ship()
	for b in m.layer_ui.get_children():
		if b is Button and b.text.begins_with("Gather everyone for a toast"):
			b.pressed.emit()
	for i in 6:
		m._talk_text.visible_ratio = 1.0
		m._next_step()
	await _snap("08e_toast")
	m.st.gathered = false
	m.st.talks_done["nero"] = 1; m.st.talks_done["laura"] = 2; m.st.talks_done["charlotte"] = 0
	m.st.talks_done["laura"] = 2; m.st.talks_done["mara"] = 5; m.st.warmth["mara"] = 30; m.st.answer("laura", "wish", 1); m.st.answer("aria", "rain", 2); m.st.answer("mara", "song", 3); for q in ["home", "sleep", "friend", "proud", "fear", "keep"]: m.st.answer("zephir", q, 0)
	m.show_bonds()
	await _snap("09_bonds")
	m.st.ask_them("aria", "day"); m.st.ask_them("aria", "miss")
	m.st.liked["aria"] = "share"
	m.show_memories("aria")
	await _snap("09b_memories")
	m.show_evening_end()
	await _snap("10_evening")
	m.show_gacha(func(): pass)
	await _snap("11_gacha")
	m.show_settings(func(): pass)
	await _snap("12_settings")
	m.show_credits()
	await _snap("13_credits")
	m.st.wipe()
	quit()
