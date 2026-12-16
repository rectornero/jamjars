extends SceneTree
## Limit-case stills (Nero 12:21 "check that limit cases don't make the game look bad").
## Cases: empty (nobody planted), flowers (only flowers vs a plant), full (15 v 15 with giants), stall (two tanks).
var main
var b
var f := 0
var cases := ["empty", "flowers", "full", "stall"]
var ci := 0
var t0 := 0
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _shot(n: String) -> void:
	root.get_viewport().get_texture().get_image().save_png("/tmp/lim_%s.png" % n)
func _setup(c: String) -> void:
	main.show_cards()
	b = main.battle_root
	b.rival_id = "vex"
	b.start("doom")
	var R = b.R
	for s in 2:
		for p in R.plants(s):
			R.put(s, p, {})
	match c:
		"flowers":
			for x in 3:
				R.put(0, Vector2i(x, 0), R._new_plant(["amp_lily", "requiem_orchid", "riot_poppy"][x]))
			R.put(1, Vector2i(2, 0), R._new_plant("thistle"))
		"full":
			var sps := ["daisy", "fern", "thistle", "rose", "moss", "nightshade", "dandelion"]
			for s in 2:
				for y in 3:
					for x in 5:
						var u = R._new_plant(sps[(x + y * 2 + s) % sps.size()])
						u.stage = (x + y) % 3
						R.put(s, Vector2i(x, y), u)
			R.at(0, Vector2i(2, 1)).stage = 5
			R.at(1, Vector2i(1, 1)).stage = 4
		"stall":
			var a = R._new_plant("moss"); a.stage = 2
			R.put(0, Vector2i(2, 0), a)
			var d = R._new_plant("moss"); d.stage = 2
			R.put(1, Vector2i(2, 0), d)
func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		_setup(cases[ci])
		t0 = f
	if ci < cases.size() and f == t0 + 8:
		_shot(cases[ci] + "_plant")
		b._begin_fight()
	if ci < cases.size() and f == t0 + 8 + 70:
		_shot(cases[ci] + "_fight")
	if ci < cases.size() and f > t0 + 8 and b.phase == "round":
		_shot(cases[ci] + "_round")
		print("%s: fight ended at frame %d, clock %.1f" % [cases[ci], f - t0, b.clock])
		ci += 1
		if ci >= cases.size():
			quit()
			return false
		b.close()
		_setup(cases[ci])
		t0 = f
	if f > 6000:
		print("TIMEOUT")
		quit()
	return false
