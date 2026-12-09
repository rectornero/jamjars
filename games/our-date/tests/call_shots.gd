extends SceneTree
## Screenshots of a late call on the phone (not a test): xvfb-run godot --path . -s tests/call_shots.gd -- OUTDIR
const C := preload("res://scripts/features/calls.gd")


func _initialize() -> void:
	_run.call_deferred()


func shot(name: String) -> void:
	await process_frame
	await process_frame
	var dir: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "/tmp"
	root.get_viewport().get_texture().get_image().save_png(dir + "/" + name + ".png")


func _run() -> void:
	var save := {"evenings": 4, "leaves": 1, "seed": 3, "hearts": {"aria": 6}, "voice_blips": false}
	var c: Control = C.make(save, "aria", {})
	root.add_child(c)
	await create_timer(0.7).timeout
	await shot("call-ringing")
	c.pick_up()
	for k in 3:
		await create_timer(2.5).timeout
		c.next_line()
	await create_timer(2.5).timeout
	c.next_line()
	await create_timer(1.0).timeout
	await shot("call-ask")
	c.choose(2)
	await create_timer(2.0).timeout
	await shot("call-talk")
	quit()
