extends SceneTree
## Screens to PNG: xvfb-run godot --path . -s tests/shot.gd -- [title|hangar|rescue|sortie|all]
## Writes to user:// ... no: to res://../../../shots-ss/ (outside the project).

var main
var out := "/tmp/ss-shots/"

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(out)
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	_run()

func _snap(n: String) -> void:
	await process_frame
	await process_frame
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(out + n + ".png")
	print("shot ", n)

func _wait(s: float) -> void:
	await create_timer(s).timeout

func _run() -> void:
	await _wait(0.5)
	await _snap("title")
	main._yards()
	await _wait(0.4)
	await _snap("yards")
	main._hangar()
	await _wait(0.4)
	await _snap("hangar")
	main.gacha.add_resource("terasparks", 400)
	main._rescue()
	await _wait(0.4)
	await _snap("rescue")
	var panel = main.root.get_child(main.root.get_child_count() - 1)
	panel._do_pull("terasparks", 10)
	await _wait(2.5)
	await _snap("pull_mid")
	panel._skip()
	await _wait(1.5)
	await _snap("pull_done")
	if panel._overlay != null:
		panel._close_overlay()
	await _wait(0.5)
	await _snap("rescue_after")
	main._hangar()
	await _wait(0.4)
	await _snap("hangar_after")
	if OS.get_environment("SS_ONLY_MENUS") != "":
		quit()
		return
	main._clear()
	main.sel.stage = int(OS.get_environment("SS_STAGE") if OS.get_environment("SS_STAGE") != "" else "0")
	main.sel.pilot = OS.get_environment("SS_PILOT") if OS.get_environment("SS_PILOT") != "" else "charlotte"
	main.sel.ship = OS.get_environment("SS_SHIP") if OS.get_environment("SS_SHIP") != "" else "contrary"
	main._launch()
	main.sortie.bot = true
	await _wait(6.0)
	await _snap("sortie_a")
	main.sortie.bot = false
	main.sortie.pw = {"hot_barrels": 2, "thrusters": 1, "patch": 1}
	main.sortie._offer_cards()
	await _wait(0.4)
	await _snap("cards")
	main.sortie._take(main.sortie.offer[0])
	main.sortie.bot = true
	if OS.get_environment("SS_NAP") != "":
		main.sortie.t = float(main.sortie.stage.len) * 0.45
		await _wait(3.5)
		await _snap("sortie_nap")
	main.sortie.charge = 100.0
	main.sortie._special()
	await _wait(0.35)
	await _snap("cutin")
	main.sortie.t = float(main.sortie.stage.len) - 0.5
	await _wait(6.0)
	await _snap("sortie_boss")
	await _wait(4.0)
	await _snap("sortie_boss2")
	quit()
