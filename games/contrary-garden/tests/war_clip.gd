extends SceneTree
## 14 Dec (Nero 18:33-18:37): garden war fight feel. Wrestlers grapple at the fence and throw plant parts,
## shooters aim and snipe confetti seeds, the sunflower calls light from the sky, shouts and curses, then the
## buds that leave walk off sulking. --shots saves stills to /tmp/war_*.png instead of a movie.
## Run: xvfb-run -a godot --path . --resolution 720x1280 --write-movie /tmp/war.avi --fixed-fps 30 -s tests/war_clip.gd -- --portrait
var main
var b
var f := 0
var shots_mode := false
func _initialize() -> void:
	shots_mode = "--shots" in OS.get_cmdline_user_args()
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		seed(7)
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("pit")
		var R = b.R
		for x in 5:
			R.put(0, Vector2i(x, 0), R._new_plant(["thistle", "rose", "moss", "cactus", "thistle"][x]))
			R.put(1, Vector2i(x, 0), R._new_plant(["moss", "thistle", "rose", "flytrap", "pitcher"][x]))
		R.put(0, Vector2i(1, 1), R._new_plant("nightshade"))
		R.put(0, Vector2i(2, 1), R._new_plant("dandelion"))
		R.put(0, Vector2i(2, 2), R._new_plant("sunflower"))
		R.put(1, Vector2i(2, 1), R._new_plant("snowdrop"))
		R.put(1, Vector2i(3, 2), R._new_plant("sunflower"))
		R.at(1, Vector2i(4, 0)).downs = 1
		R.at(1, Vector2i(0, 0)).downs = 1
		R.weather = "clear"
		b.shown_weather = "clear"
	if f == 20:
		b._tap(b.FIGHT_R.get_center())
	if shots_mode and b != null and f in [60, 95, 130, 170, 220]:
		root.get_viewport().get_texture().get_image().save_png("/tmp/war_%d.png" % f)
	if shots_mode and b != null and b.phase == "round" and b.walkers.is_empty() and b.t_phase < 0.1:
		# make sure a sulking bud shows up in the still
		var wk := {"side": 0, "pos": Vector2i(4, 1), "sp": "thistle", "t": 0.0, "dx": 1.0, "uid": 99}
		b.walkers.append(wk)
		b.shouts.append({"uid": -1, "wk": wk, "p": Vector2.ZERO, "text": "You'll miss my riffs!", "t": 0.0, "life": 2.6, "side": 0, "small": true, "shown": 0})
	if shots_mode and b != null and b.phase == "round" and b.t_phase > 1.2 and b.t_phase < 1.25:
		root.get_viewport().get_texture().get_image().save_png("/tmp/war_after.png")
		print("walkers ", b.walkers.size(), " gone ", b.R.last_round.get("gone", []).size(), " shouts ", b.shouts.size())
	if f > 20 and b.phase == "over" or f > 1800:
		quit()
	if f > 30 and b.phase == "round" and b.t_phase > 3.5:
		quit()
	return false
