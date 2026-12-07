extends SceneTree
## Renders screens to PNG: xvfb-run godot --path . -s tests/shot.gd -- out=/tmp/cc
var main
var out := "/tmp/cc"

func _init() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.substr(4)
	DirAccess.make_dir_recursive_absolute(out)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	_run.call_deferred()

func _snap(name: String) -> void:
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_viewport().get_texture().get_image().save_png(out + "/" + name + ".png")
	print("shot ", name)

func _run() -> void:
	await _snap("01_title")
	main._new_week()
	await _snap("02_day_intro")
	main._close_overlay()
	for d in [Vector2i.RIGHT, Vector2i.RIGHT, Vector2i.UP, Vector2i.UP]:
		main._do("move", d)
	for i in 4:
		main._do("loaf")
	await _snap("03_house_morning")
	# jump to evening with the bot
	var Bot = load("res://scripts/bot.gd")
	while main.house.s.turn < 46 and not main.house.s.over:
		var c: Array = Bot.choose(main.house)
		if not main.house.act(c[0], c[1] if c.size() > 1 else Vector2i.ZERO):
			main.house.act("loaf")
	main._snap_draw()
	await _snap("04_house_evening")
	while not main.house.s.over:
		main.house.act("loaf")
	main.show_day_result()
	await _snap("05_result")
	# week 2, day 1: the vacuum
	main.house.week.day = 7
	main.house.start_day()
	main._snap_draw()
	while not (main.house.stop_id() == "vacuum" and main.house.s.arrived) and main.house.s.turn < 60:
		main.house.act("loaf")
	main.house.s.cat = main.house.s.ines + Vector2i.DOWN
	main.house.act("loaf")
	main._close_overlay()
	main._snap_draw()
	await _snap("07_week2_vacuum")
	# end of week 2
	main.house.week.day = 13
	main.house.start_day()
	while not main.house.s.over:
		main.house.act("loaf")
	main.show_week_end()
	await _snap("08_week_end")
	main.gacha.add_resource("smug", 40)
	main._show_parcel()
	await _snap("06_parcel")
	quit()
