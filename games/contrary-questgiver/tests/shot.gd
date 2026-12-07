extends SceneTree
## Renders the main screens to PNG: xvfb-run godot --path games/contrary-questgiver -s tests/shot.gd -- out=/tmp/qg
var main
var out := "/tmp/qg"

func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="):
			out = a.substr(4)
	DirAccess.make_dir_recursive_absolute(out)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	_run()

func _snap(name: String) -> void:
	for i in 6:
		await process_frame
	await create_timer(2.2).timeout
	var img := root.get_texture().get_image()
	img.save_png(out.path_join(name + ".png"))
	print("shot ", name)

func _run() -> void:
	await _snap("01_title")
	main._show("ledger")
	await _snap("02_ledger")
	main._start_day(3)
	await _snap("03a_morning_day4")
	main._show("desk")
	await _snap("03_desk_day4")
	var d = main.day
	main._click_adv(d.advs[0])
	await _snap("04_desk_selected")
	main._chat(d.advs[1])
	await _snap("05_desk_chat")
	# solve all but one, then one wrong
	for i in d.reqs.size():
		main._assign(d.reqs[i], d.solution[d.reqs[i]])
	await _snap("06_desk_full")
	main._show("road")
	await _snap("06a_road")
	main._show("evening")
	await _snap("07_evening")
	main._start_day(9)
	main._show("desk")
	await _snap("08_desk_day10")
	var d2 = main.day
	var advs: Array = d2.advs.duplicate()
	for i in d2.reqs.size():
		main._assign(d2.reqs[i], advs[(i + 1) % advs.size()])
	main._show("evening")
	await _snap("09_evening_muddled")
	main.gacha.add_resource("thanks", 60)
	main._show("lost")
	await _snap("10_lost_found")
	main._show("settings")
	await _snap("11_settings")
	main._start_day(13)
	main._show("desk")
	var d3 = main.day
	for i in d3.reqs.size():
		main._assign(d3.reqs[i], d3.solution[d3.reqs[i]])
	main._show("evening")
	await _snap("13_evening_last")
	main._show("farewell")
	await _snap("14_farewell")
	main._show("ledger")
	await _snap("15_ledger_after")
	main._show("title")
	await _snap("12_title_after")
	main._show("book")
	await _snap("16_book")
	main._book_page = 1
	main._show("book")
	await _snap("17_book_p2")
	main._book_page = 0
	quit()
