extends SceneTree
## A whole match played by AUTO (env BAND, RIVAL), stills every 45 frames to /tmp/pt/<frame>.png, for a look-over.
var main
var b
var f := 0
var last_phase := ""
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
	DirAccess.make_dir_recursive_absolute("/tmp/pt")
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		var band := OS.get_environment("BAND") if OS.get_environment("BAND") != "" else "epic"
		if OS.get_environment("XP") == "1":
			# play the band's B-Sides deck (from tests/expansion_sim.gd) so the B-Sides call-outs show
			main.save["greenhouse"] = true
			var ds: Dictionary = main.save.get("decks", {})
			ds[band] = load("res://tests/expansion_sim.gd").XP_DECK[band].duplicate()
			main.save["decks"] = ds
		main.show_cards()
		b = main.battle_root
		b.rival_id = OS.get_environment("RIVAL") if OS.get_environment("RIVAL") != "" else "kettlebrand"
		b.start(band)
	if f > 6 and b != null:
		if b.phase != last_phase:
			print("f%d phase %s round %d" % [f, b.phase, b.R.round_i])
			last_phase = b.phase
		if b.phase == "plant" and not b.auto_run and f % 20 == 0:
			if b.undo_stack.is_empty() and not b.R.best_move(0, 2).is_empty():
				b.auto_run = true
			else:
				b._tap(b.FIGHT_R.get_center())
				b._tap(b.FIGHT_R.get_center())
		elif b.phase in ["round", "patch", "patches"] and f % 60 == 0:
			b._tap(Vector2(360, 640))
		if f % 45 == 0:
			root.get_viewport().get_texture().get_image().save_png("/tmp/pt/%05d.png" % f)
		if b.phase == "over" and f % 45 == 1:
			root.get_viewport().get_texture().get_image().save_png("/tmp/pt/%05d_over.png" % f)
			print("over at f%d winner %d" % [f, b.R.winner])
			quit()
	if f == 9000:
		print("timeout, phase ", b.phase)
		quit()
	return false
