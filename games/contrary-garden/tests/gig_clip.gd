extends SceneTree
## 15 Dec (Nero 06:36): the after-show gig at the end of a match. Plays a quick match on Easy to its end.
## Run: xvfb-run -a godot --path . --resolution 720x1280 --write-movie /tmp/gig.avi --fixed-fps 30 -s tests/gig_clip.gd
var main
var b
var f := 0
var gig_f := -1
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		seed(5)
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("pit")
	if b == null:
		return false
	if b.phase == "plant" and f % 10 == 0:
		# plant the cheapest cards we can, then fight
		var R = b.R
		var done := false
		for i in R.side[0].hand.size():
			var id: String = R.side[0].hand[i]
			if R.side[0].water >= b.B.cost(id) and id.begins_with("sow_"):
				var tg: Array = R.targets(0, id)
				if not tg.is_empty():
					R.play(0, i, tg[randi() % tg.size()])
					done = true
					break
		if not done:
			b._tap(b.FIGHT_R.get_center())
	if b.phase in ["fight", "round"] and gig_f < 0:
		b.t_phase += 0.0
	if b.phase == "fight":
		b.clock += 0.2   # fast-forward fights for the clip
	if b.phase == "gig" and gig_f < 0:
		gig_f = f
		print("gig at ", f, " cast ", b.gig_cast.size())
	if gig_f > 0 and f - gig_f in [20, 60, 120, 180]:
		root.get_viewport().get_texture().get_image().save_png("/tmp/gig_%d.png" % (f - gig_f))
	if b.phase == "over" or f > 9000:
		print("end phase ", b.phase, " at ", f)
		quit()
	return false
