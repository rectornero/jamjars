extends SceneTree
## Spine names on hand cards (21 Dec): env SS = 1 (short names) | 0 (full names squeezed) -> /tmp/spn_<SS>.png
var main
var b
var f := 0
var ss := "1"
func _initialize() -> void:
	if OS.get_environment("SS") != "":
		ss = OS.get_environment("SS")
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.save["wins_needed"] = 3
		main.save["greenhouse"] = true
		main.show_cards()
		b = main.battle_root
		b.get_script().set("SPINE_SHORT", ss == "1")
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
		b.R.side[0].hand = ["frost", "reaper", "standing_ovation", "sow_pitcher", "xp_thousand_year_seed", "sow_strangler_fig", "mosh"]
		b.info = ""
	if f - int(get_meta("t0")) == 20:
		root.get_viewport().get_texture().get_image().save_png("/tmp/spn_%s.png" % ss)
		quit()
	return false
