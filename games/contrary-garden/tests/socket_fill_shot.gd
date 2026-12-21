extends SceneTree
## Spine third socket on spells/flowers (21 Dec): env SF = cap | empty | target -> /tmp/sf_<SF>_hand.png + _insp.png
var main
var b
var f := 0
var sf := "target"
func _initialize() -> void:
	if OS.get_environment("SF") != "":
		sf = OS.get_environment("SF")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save["wins_needed"] = 3
		main.show_cards()
		b = main.battle_root
		b.get_script().set("SOCKET_FILL", sf)
		b.rival_id = "kettlebrand"
		b.start("epic")
	if f < 40 or b == null:
		return false
	if b.phase != "plant":
		if f % 20 == 0:
			b._tap(Vector2(360, 640))
		return false
	if not has_meta("t0"):
		set_meta("t0", f)
		b.R.side[0].water = 10
		b.R.side[0].hand = ["anthem", "frost", "black_hail", "xp_drought", "overgrow", "sow_amp_lily", "xp_crowd_surfer"]
		b.info = ""
	var d: int = f - int(get_meta("t0"))
	if d == 20:
		root.get_viewport().get_texture().get_image().save_png("/tmp/sf_%s_hand.png" % sf)
		b._tap(b._land_rect(1, 7).get_center())
	if d == 48:
		root.get_viewport().get_texture().get_image().save_png("/tmp/sf_%s_insp.png" % sf)
		quit()
	return false
