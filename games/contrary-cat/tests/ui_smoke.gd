extends SceneTree
## Drives the real screen: the Lazy Day bot plays two weeks through main.gd, then the menus open and close.
var main
func _init() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	_run.call_deferred()

func _run() -> void:
	await process_frame
	main._start_ghost()
	var days := 0
	var last_day := -1
	for i in 20000:
		main._process(0.25)
		if main.house.week.day != last_day:
			last_day = main.house.week.day
			days += 1
		if days > 15:
			break
	print("ghost played days: ", days)
	main.ghost = false
	main._new_week()
	main._close_overlay()
	for d in [Vector2i.LEFT, Vector2i.UP, Vector2i.UP, Vector2i.LEFT]:
		main._do("move", d)
	main._do("meow"); main._do("swat"); main._do("loaf"); main._undo()
	main.show_help(); main.show_settings(); main.show_closet(); main.show_credits(); main._show_parcel()
	await process_frame
	main.show_title()
	await process_frame
	print("ui_smoke: OK")
	quit()
