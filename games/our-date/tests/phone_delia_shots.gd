extends SceneTree
## Screenshots of one of Delia's together-stage chats (21 Dec), for a look, not a test:
## xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --resolution 1280x720 -s tests/phone_delia_shots.gd -- OUTDIR [chat_key]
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
	var args := OS.get_cmdline_user_args()
	var want: String = args[1] if args.size() > 1 else "good_morning_sea"
	var save := {"evenings": 0, "leaves": 1, "seed": 4, "voice_blips": false, "ms_leave": 1,
		"ms_done": {"delia": {"kiss": 1}}, "nights": {"delia": 1}, "hearts": {"delia": 9}}
	for ev in range(1, 6):   # earlier chats of the stage are marked read until the wanted one arrives
		save.evenings = ev
		P.after_evening(save, {"id": "delia", "act": "date", "place": "the Dock"})
		var box: Array = save.pocket_chat.inbox
		var last: Dictionary = box[box.size() - 1]
		if last.t == "chat" and last.key == want:
			break
		for e in box:
			if e.t == "chat":
				e.done = true
				e.read = true
	var ph: Control = Phone.make(save, {})
	root.add_child(ph)
	ph._open("delia")
	await create_timer(12.0).timeout
	await shot("delia-%s-1" % want)
	for k in 4:
		ph._picked.emit(k % 2)
		await create_timer(11.0).timeout
		await shot("delia-%s-%d" % [want, k + 2])
	quit()
