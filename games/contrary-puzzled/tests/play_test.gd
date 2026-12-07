extends SceneTree
## Plays every room through the real screen code with the solver's moves, then checks Nerve, save,
## Wardrobe and gacha. godot --headless --path . -s tests/play_test.gd
const SV := preload("res://scripts/solver.gd")
var main

func _init() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://puzzled.save"))
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	_run()

func _run() -> void:
	await process_frame
	var fails := 0
	main.save.seen_opening = true
	for i in main.LV.ROOMS.size():
		main.start_room(i, false)
		var s: Dictionary = SV.solve(main.board)
		for ch in s.path:
			main.act(SV.ACTS[ch])
		if main.board.state != "won":
			print("FAIL room %d not won" % (i + 1)); fails += 1
		main._room_won()
		await process_frame
	main.hint()  # on a result screen: must do nothing
	print("nerve after all rooms at par: ", main._nerve())
	if main._nerve() != main.LV.ROOMS.size() * 7:
		print("FAIL nerve"); fails += 1
	var got: Array = main.gacha.pull("brave_face", "nerve", 3)
	print("pulled ", got.map(func(r): return r.id))
	var id: String = got[0].id
	var sl: Array = main.BN.slot_of(id)
	main._equip(sl[0], sl[1])
	main.start_room(0, false)
	await process_frame
	main.show_gacha()
	await process_frame
	main.show_settings(); main.show_credits(); main.show_ending(); main.show_title(); main.show_road()
	main.start_room(0, false)
	main._on_cell(main.board.hero + Vector2i(0, -3))
	print("click moved to ", main.board.hero)
	await process_frame
	# undo and restart
	main.start_room(1, false)
	main.act(Vector2i(0, -1)); main.act(Vector2i(1, 0)); main.do_undo(); main.restart(); main.hint()
	print("hint moved: ", main.board.moves)
	var before: int = main._nerve()
	main.start_room(0, false)
	main.ghost_walk()
	for k in 600:
		await process_frame
		if main._ghost == "": break
	await create_timer(1.0).timeout
	print("ghost: state=%s moves=%d nerve %d->%d screen=%s" % [main.board.state, main.board.moves, before, main._nerve(), main.screen])
	if main.board.state != "won" or main._nerve() != before or main.screen != "play":
		print("FAIL ghost"); fails += 1
	# Bad Dreams: a code becomes a room, the solver wins it, waking pays 1 Nerve
	main.show_dreams("NERO1")
	main._start_dream("NERO1")
	for k in 200:
		await process_frame
		if main.screen == "play": break
	if main.screen != "play" or main.room_i != main.DREAM:
		print("FAIL dream did not start"); fails += 1
	else:
		var n0: int = main._nerve()
		var ds: Dictionary = SV.solve(main.board)
		for ch in ds.path:
			main.act(SV.ACTS[ch])
		main._room_won()
		print("dream %s par %d won=%s nerve %d->%d" % [main._dream.code, main._dream.par, main.board.state, n0, main._nerve()])
		if main._nerve() != n0 + 1 or main.screen != "result":
			print("FAIL dream reward"); fails += 1
	print("FAILS: %d" % fails if fails else "PLAY TEST OK")
	quit(fails)
