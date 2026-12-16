extends SceneTree
## The Overgod rising (Nero 22:52). Clip:
## xvfb-run -a godot --path . --resolution 720x1280 --write-movie /tmp/og.avi --fixed-fps 30 -s tests/overgod_clip.gd -- --portrait
## Stills without --write-movie: /tmp/og_<sec>.png
var main
var b
var f := 0
var movie := false
func _initialize() -> void:
	movie = OS.get_cmdline_args().has("--write-movie") or OS.get_environment("OGMOVIE") != ""
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("doom")
		var R = b.R
		for q in R.plants(0): R.put(0, q, {})
		var g = R._new_plant(OS.get_environment("OGSP") if OS.get_environment("OGSP") != "" else "fern"); g.stage = 5
		R.put(0, Vector2i(2, 1), g)
		R._giant_room(0)
		R.put(0, Vector2i(0, 1), R._new_plant("thistle"))
		R.put(1, Vector2i(1, 1), R._new_plant("moss"))
		R.overgod = 0
		R.winner = 0
		R.phase = "over"
		R.last_round = {"winner": 0, "grew": [], "hp": [40, 0], "ticks": 30, "skull_hit": [0, 0], "skull": [70, 70], "gone": []}
		b.info = ""
	if f == 20:
		b.phase = "round"
		b.t_phase = 0.0
		b._start_overgod()
	if f > 20:
		var tt := (f - 20) / 30.0
		for sec in [0.5, 1.0, 1.6, 2.4, 3.2, 4.0, 5.2, 6.6]:
			if absf(tt - sec) < 0.017:
				root.get_texture().get_image().save_png("/tmp/og_%s.png" % str(sec))
	if f > 20 + 30 * 8:
		quit()
	return false
