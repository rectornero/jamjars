extends SceneTree
## Screenshots of the phone for a look (not a test): xvfb-run godot --path . -s tests/phone_shots.gd -- OUTDIR
const P := preload("res://scripts/features/pocket.gd")
const Phone := preload("res://scripts/phone/phone.gd")


func _initialize() -> void:
	_run.call_deferred()


func shot(name: String) -> void:
	await process_frame
	await process_frame
	var dir: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "/tmp"
	root.get_viewport().get_texture().get_image().save_png(dir + "/" + name + ".png")


func _run() -> void:
	var save := {"evenings": 3, "leaves": 1, "seed": 3, "hearts": {"mara": 2, "aria": 3}, "voice_blips": false}
	P.after_evening(save, {"id": "mara", "act": "date", "place": "the Dock"})
	save.evenings = 4
	P.after_evening(save, {"id": "aria", "act": "date", "place": "Halcyon Shore"})
	var ph: Control = Phone.make(save, {})
	root.add_child(ph)
	await create_timer(0.5).timeout
	await shot("phone-list")
	ph._open("aria")
	await create_timer(3.0).timeout
	await shot("phone-typing")
	await create_timer(9.0).timeout
	await shot("phone-replies")
	ph._picked.emit(0)
	await create_timer(0.9).timeout
	await shot("phone-sending")
	await create_timer(7.0).timeout
	await shot("phone-answer")
	ph._open("mara")
	await create_timer(14.0).timeout
	await shot("phone-mara")
	ph._open("crew")
	await create_timer(12.0).timeout
	await shot("phone-crew")
	quit()
