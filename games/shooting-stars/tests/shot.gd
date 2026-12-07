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
	main._hangar()
	await _wait(0.4)
	await _snap("hangar")
	main.gacha.add_resource("terasparks", 200)
	main._rescue()
	await _wait(0.4)
	await _snap("rescue")
	main._clear()
	main.sel.stage = int(OS.get_environment("SS_STAGE") if OS.get_environment("SS_STAGE") != "" else "0")
	main.sel.ship = OS.get_environment("SS_SHIP") if OS.get_environment("SS_SHIP") != "" else "contrary"
	main._launch()
	main.sortie.bot = true
	await _wait(6.0)
	await _snap("sortie_a")
	main.sortie.t = float(main.sortie.stage.len) - 0.5
	await _wait(6.0)
	await _snap("sortie_boss")
	await _wait(4.0)
	await _snap("sortie_boss2")
	quit()
