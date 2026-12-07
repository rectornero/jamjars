extends SceneTree
var main
func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/ss-shots/")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	_run()
func _run() -> void:
	await create_timer(0.3).timeout
	main.sel.stage = int(OS.get_environment("SS_STAGE") if OS.get_environment("SS_STAGE") != "" else "0")
	main._launch()
	await create_timer(1.0).timeout
	main.sortie.sparks = 42
	main.sortie.pw = {"hot_barrels": 2, "bigger_fire": 1, "magnet": 1}
	main.sortie._end(true)
	await create_timer(1.2).timeout
	await process_frame
	root.get_viewport().get_texture().get_image().save_png("/tmp/ss-shots/result.png")
	main._hangar()
	await create_timer(0.3).timeout
	await process_frame
	root.get_viewport().get_texture().get_image().save_png("/tmp/ss-shots/hangar_gear.png")
	quit()
