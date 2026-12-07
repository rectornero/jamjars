extends SceneTree
## Grimgor's Back-Room Wardrobe: 11 skins (5/3/2/1), printed odds, owned-only, yours only,
## species-only skins, looks never touch a run, choice saved.
var main
var f := 0
var fails := 0
func _ok(cond: bool, what: String) -> void:
	if not cond:
		fails += 1
		print("FAIL: ", what)
func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)
func _process(_d: float) -> bool:
	f += 1
	if f != 3:
		return false
	var W = load("res://scripts/skins.gd")
	var pool: Array = W.BANNER.pool
	_ok(pool.size() == 11, "11 skins")
	var n := {}
	for it in pool:
		n[it.rarity] = n.get(it.rarity, 0) + 1
	_ok(n == {"common": 5, "rare": 3, "epic": 2, "legend": 1}, "rarity split 5/3/2/1: %s" % str(n))
	var gch = main.gacha
	_ok(gch.banners.has("wardrobe"), "wardrobe banner on the Merch Stand")
	var tot := 0.0
	for v in gch.odds("wardrobe").values():
		tot += v
	_ok(absf(tot - 1.0) < 0.0001, "odds sum to 1")
	var keep_gh: bool = gch.greenhouse
	gch.greenhouse = false
	var keep_owned: Dictionary = gch.owned.duplicate(true)
	gch.owned.erase("skin_tee")
	main.save["skins"] = {"thistle": "skin_tee"}
	var c := {"type": "plant", "species": "thistle", "form": "AF", "scars": 0}
	_ok(main.skin_for(c) == "", "unowned skin not worn")
	gch.owned["skin_tee"] = {"count": 1, "source": "pulled", "first_banner": "wardrobe"}
	_ok(main.skin_for(c) == "skin_tee", "owned skin worn")
	main.skin_off = true
	_ok(main.skin_for(c) == "", "Neighbour plants never wear skins")
	main.skin_off = false
	main.sil = true
	_ok(main.skin_for(c) == "", "silhouettes never wear skins")
	main.sil = false
	_ok(W.fits("skin_chrome", "thistle") and not W.fits("skin_chrome", "rose"), "Chrome Thistle is thistle only")
	_ok(W.fits("skin_halo", "rose") and W.fits("skin_halo", "amp_lily"), "Gods' Favourite fits any plant")
	# the wardrobe screen: wear, refuse unowned, refuse misfit, saved
	main.show_wardrobe()
	var ws = main.ward_root
	_ok(ws != null and ws.visible, "wardrobe opens")
	ws.species = "rose"
	gch.owned.erase("skin_spot")
	ws._wear("skin_spot")
	_ok(main.save.skins.get("rose", "") == "", "can't wear an unowned skin")
	ws._wear("skin_chrome")
	_ok(main.save.skins.get("rose", "") == "", "can't wear a thistle-only skin on a rose")
	gch.owned["skin_spot"] = {"count": 1, "source": "pulled", "first_banner": "wardrobe"}
	ws._wear("skin_spot")
	_ok(main.save.skins.get("rose", "") == "skin_spot", "wears an owned, fitting skin")
	var cf := ConfigFile.new()
	cf.load("user://contrary_garden.test.cfg")
	_ok(cf.get_value("save", "skins", {}).get("rose", "") == "skin_spot", "choice saved")
	# hover try-on works for unowned skins, only inside the wardrobe
	gch.owned.erase("skin_halo")
	main.skin_preview = "skin_halo"
	_ok(main.skin_for({"species": "rose"}) == "skin_halo", "try-on shows inside the wardrobe")
	ws.close()
	_ok(main.skin_for({"species": "rose"}) == "skin_spot", "try-on gone when the wardrobe closes")
	# recolour keeps alpha
	var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.9, 0.3, 0.5, 1.0))
	img.set_pixel(0, 0, Color(0, 0, 0, 0))
	for kind in ["chrome", "bone"]:
		var o: Image = W.recolour(img, kind)
		_ok(o.get_pixel(0, 0).a < 0.01 and o.get_pixel(1, 1).a > 0.99, "%s recolour keeps alpha" % kind)
	# skins never change a run: same seed, same play, with and without skins
	var keep_skins: Dictionary = main.save.skins.duplicate()
	var res := []
	for pass_i in 2:
		main.save["skins"] = {} if pass_i == 0 else {"thistle": "skin_halo", "rose": "skin_spot", "daisy": "skin_bone", "fern": "skin_flame"}
		seed(4242)
		var G = load("res://scripts/garden.gd").new()
		G.setup(777, ["daisy", "rose", "thistle", "fern"], false)
		var guard := 0
		while not G.over and guard < 200:
			G.end_day()
			guard += 1
		res.append(str(G.result()))
	_ok(res[0] == res[1], "skins never change a run")
	main.save["skins"] = keep_skins
	gch.greenhouse = keep_gh
	gch.owned = keep_owned
	# v0.9 review: W works on the year's end; the Shout-Off hides the Wardrobe and clears a try-on
	main._start(false)
	main.g._frost()
	main._show_end()
	main.screen = "end"
	var ek := InputEventKey.new()
	ek.keycode = KEY_W
	ek.pressed = true
	main._unhandled_key_input(ek)
	_ok(main.ward_root.visible, "W opens the Wardrobe on the year's end")
	main.skin_preview = "skin_halo"
	main._start_shout()
	_ok(not main.ward_root.visible and main.skin_preview == "", "Shout-Off closes the Wardrobe and its try-on")
	print("wardrobe_test: %d failures" % fails)
	quit()
	return true
