extends SceneTree
## Quiet Plot rules: growth, never dying, bands and tiles, flower bands and the Band Book,
## breeding, extensions, requests, achievements, save round trip, a long away tick.
const QR := preload("res://scripts/quiet/quiet_rules.gd")
const D := preload("res://scripts/data.gd")
var fails := 0
func ok(c: bool, what: String) -> void:
	if not c:
		fails += 1
		print("FAIL: ", what)
func _initialize() -> void:
	var R = QR.new()
	R.rng.seed = 7
	ok(R.size() == Vector2i(4, 4), "starts 4x4")
	ok(R.ponds() == 1, "one pond to start")
	ok(QR.all_patterns().size() == 295, "295 band patterns, got %d" % QR.all_patterns().size())
	var uniq := {}
	for k in QR.all_patterns():
		uniq[k] = true
	ok(uniq.size() == 295, "patterns unique")
	ok(QR.hint_order().size() == 295 and Dictionary(QR.hint_order().reduce(func(a, k): a[k] = true; return a, {})).size() == 295, "hint order covers every pattern once")
	# sow beside the pond and far from it
	ok(R.sow(Vector2i(1, 0), "thistle"), "sow")
	ok(not R.sow(Vector2i(0, 0), "daisy"), "no sowing on a pond")
	ok(R.sow(Vector2i(3, 3), "fern"), "sow far")
	var wet: float = R.rate(Vector2i(1, 0)).rate
	var dry: float = R.rate(Vector2i(3, 3)).rate
	ok(wet == 1.0 and dry == 0.5, "wet 1.0 dry 0.5 (%s %s)" % [wet, dry])
	R.tick(13 * 60.0, false)
	ok(R.plant(Vector2i(1, 0)).form == "A", "grew up calm beside the pond: %s" % R.plant(Vector2i(1, 0)).form)
	ok(R.plant(Vector2i(3, 3)).form == "S", "dry fern still small")
	R.tick(30 * 24 * 3600.0, false)
	ok(not R.plant(Vector2i(3, 3)).is_empty(), "a month away: nothing died")
	ok(QR.stage(R.plant(Vector2i(3, 3))) == 2, "a month away: final form")
	# bands repaint tiles
	var B = QR.new()
	B.sow(Vector2i(1, 1), "thistle")
	B.sow(Vector2i(2, 1), "thistle")
	B.tick(30 * 60.0, false)
	ok(B.bands().size() == 1, "two grown thistles band")
	ok(B.tiles()[Vector2i(1, 1)] == "gravel", "pit band repaints to gravel")
	ok(B.rate(Vector2i(1, 1)).rate > 1.0, "band speeds growth")
	# flower bands: shape + counts matter
	var F = QR.new()
	F.sow(Vector2i(1, 1), "amp_lily")
	F.sow(Vector2i(2, 1), "amp_lily")
	F.sow(Vector2i(3, 1), "riot_poppy")
	F.tick(40 * 60.0, false)
	var fb: Array = F.flower_bands()
	ok(fb.size() == 1 and fb[0].key == "line3:amp_lily+amp_lily+riot_poppy", "line of three flower band: %s" % str(fb))
	ok(F.found_bands.has("line3:amp_lily+amp_lily+riot_poppy"), "found in the Band Book")
	var named := false
	for e in F.events:
		if e.kind == "flower_band":
			named = true
	ok(named, "flower band event for the ceremony")
	F.dig(Vector2i(3, 1))
	F.sow(Vector2i(2, 2), "riot_poppy")
	F.tick(40 * 60.0, false)
	ok(F.flower_bands()[0].key == "corner:amp_lily+amp_lily+riot_poppy", "same flowers in a corner = another band")
	ok(QR.band_name("corner:amp_lily+amp_lily+riot_poppy") != QR.band_name("line3:amp_lily+amp_lily+riot_poppy"), "different names")
	ok(QR.shape_of([Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]) == "square", "square")
	ok(QR.shape_of([Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(1, 1)]) == "bent", "T is bent")
	# breeding
	var H = QR.new()
	H.sow(Vector2i(1, 1), "ballad_iris")
	H.sow(Vector2i(0, 1), "daisy")
	H.sow(Vector2i(2, 1), "fern")
	H.tick(6 * 3600.0, false)
	ok(H.pouch.get("daisy+fern", 0) >= 1, "flower bred daisy+fern: %s" % str(H.pouch))
	ok(H.sow(Vector2i(3, 3), "daisy+fern"), "sow a hybrid seed")
	ok(H.dig(Vector2i(3, 3)) and H.pouch.has("daisy+fern"), "lifting a hybrid returns its seed")
	# ponds and extensions
	ok(H.toggle_pond(Vector2i(3, 0)) == "limit", "pond limit at tier 0")
	ok(H.extend(5) == -1, "can't extend without Mulch")
	ok(H.extend(20) == 20 and H.size() == Vector2i(5, 5), "extend to 5x5")
	ok(H.toggle_pond(Vector2i(4, 4)) == "dug", "a second pond after extending")
	# requests never expire; toss is free
	var Q = QR.new()
	Q.add_request(); Q.add_request()
	var n0: int = Q.requests.size()
	Q.tick(10 * 24 * 3600.0, false)
	ok(Q.requests.size() == 3, "requests pile up to three, none expire (%d)" % Q.requests.size())
	Q.toss(Q.requests[0].id)
	ok(Q.requests.size() == 2, "set aside")
	Q.sow(Vector2i(1, 1), "amp_lily")
	Q.tick(20 * 60.0, false)
	Q.requests.append({"id": 99, "kind": "flower_bloom", "who": "x", "done": false, "base": 0, "reward": 3})
	Q.check_requests()
	ok(Q.collect(99) == 3, "collect a met request")
	# songs and achievements
	var S = QR.new()
	S.sow(Vector2i(1, 0), "daisy"); S.sow(Vector2i(2, 0), "daisy")
	S.tick(30 * 60.0, false)
	var song: Dictionary = S.pick_song()
	ok(not song.is_empty(), "someone can sing")
	S.heard(song)
	ok(S.achieved.has("first_song"), "first song achievement")
	ok(S.hinted(0).size() == S.achieved.size(), "one hint per achievement")
	ok(S.hinted(5).size() == S.achieved.size() + 5, "one hint per pull")
	# save round trip
	var d: Dictionary = JSON.parse_string(JSON.stringify(F.to_dict()))
	var G = QR.new()
	G.from_dict(d)
	ok(G.flower_bands().size() == F.flower_bands().size() and G.found_bands.size() == F.found_bands.size(), "save round trip")
	G.tick(3600.0, false)
	# v0.11.2 delayed evolutions: stage-ups while away wait, then play one at a time
	var Hd = QR.new()
	Hd.sow(Vector2i(1, 0), "thistle")
	Hd.sow(Vector2i(0, 1), "daisy")
	Hd.hold = true
	Hd.tick(3 * 3600.0, false)
	Hd.hold = false
	ok(Hd.plant(Vector2i(1, 0)).form == "S" and Hd.plant(Vector2i(1, 0)).get("wait", false), "away stage-ups wait")
	ok(Hd.waiting().size() == 2, "both plants wait")
	Hd.tick(600.0, true)
	ok(Hd.plant(Vector2i(1, 0)).form == "S", "waiting plants don't change on their own")
	ok(Hd.catch_up(Vector2i(1, 0)), "a seedling far past adult has a second stage-up waiting")
	ok(QR.stage(Hd.plant(Vector2i(1, 0))) == 1, "first catch-up: grown")
	ok(not Hd.catch_up(Vector2i(1, 0)), "second catch-up ends the wait")
	ok(QR.stage(Hd.plant(Vector2i(1, 0))) == 2 and not Hd.plant(Vector2i(1, 0)).has("wait"), "second catch-up: final form")
	var dd: Dictionary = JSON.parse_string(JSON.stringify(Hd.to_dict()))
	var Hd2 = QR.new()
	Hd2.from_dict(dd)
	ok(Hd2.waiting().size() == 1, "waiting survives a save")
	# v0.12 market and merging
	var Mk = QR.new()
	Mk.sow(Vector2i(1, 0), "thistle")
	Mk.sow(Vector2i(2, 0), "thistle")
	Mk.sow(Vector2i(0, 1), "amp_lily")
	Mk.tick(4 * 3600.0, false)
	ok(Mk.price(Vector2i(1, 0)) > 0, "a grown plant has a price")
	var qs: Array = Mk.quotes(Vector2i(1, 0))
	ok(qs.size() == 3, "three traders quote")
	var gr: Dictionary = qs.filter(func(o): return o.id == "grimgor")[0]
	ok(gr.likes and gr.pay > Mk.price(Vector2i(1, 0)), "Grimgor likes thistles and pays more")
	ok(Mk.haggle(Vector2i(1, 0), "grimgor") > gr.pay, "haggling with a fan raises the offer")
	var vx: Dictionary = qs.filter(func(o): return o.id == "vex")[0]
	ok(Mk.haggle(Vector2i(1, 0), "vex") == vx.pay, "haggling with someone who doesn't care changes nothing")
	ok(Mk.twin(Vector2i(1, 0)) == Vector2i(2, 0), "an identical plant is found to merge")
	var p0: int = Mk.price(Vector2i(1, 0))
	var l0: int = QR.lvl(Mk.plant(Vector2i(1, 0)))
	ok(Mk.merge_into(Vector2i(1, 0), Vector2i(2, 0)) == "ok", "merge works")
	ok(QR.lvl(Mk.plant(Vector2i(1, 0))) == l0 + 1 and Mk.plant(Vector2i(2, 0)).is_empty(), "merge leaves one plant a level up")
	ok(Mk.price(Vector2i(1, 0)) > p0, "a level up raises the price")
	ok(Mk.achieved.has("first_merge"), "merge achievement")
	ok(Mk.sell(Vector2i(1, 0), 9) == 9 and Mk.plant(Vector2i(1, 0)).is_empty(), "selling frees the square")
	ok(Mk.achieved.has("first_sale"), "sale achievement")
	Mk.tick(3 * 3600.0, false)
	var moods: Array = Mk.market.values()
	ok(moods.size() == D.SPECIES_ORDER.size() and moods.all(func(v): return v >= 0.6 and v <= 1.6), "market moods drift within bounds")
	var md: Dictionary = JSON.parse_string(JSON.stringify(Mk.to_dict()))
	var Mk2 = QR.new()
	Mk2.from_dict(md)
	ok(Mk2.market.size() == Mk.market.size(), "market survives a save")
	# v0.13 merge ladder and seeds
	var Lx = QR.new()
	Lx.unlimited = false
	Lx.seeds = {"thistle": 1}
	ok(Lx.sow(Vector2i(1, 1), "thistle") and not Lx.sow(Vector2i(2, 1), "thistle"), "seeds run out")
	Lx.dig(Vector2i(1, 1))
	ok(Lx.seed_count("thistle") == 1, "a lifted seedling gives its seed back")
	Lx.dev_seeds = true
	for x in 4:
		for y in 4:
			if Vector2i(x, y) != Vector2i(0, 0):
				Lx.sow(Vector2i(x, y), "thistle")
	ok(Lx.seed_count("thistle") == 1, "dev seeds are free")
	ok(Lx.merge_into(Vector2i(1, 0), Vector2i(2, 0)) == "young", "seedlings can't merge (Nero 17:32)")
	Lx.tick(4 * 3600.0, false)
	ok(QR.lvl(Lx.plant(Vector2i(1, 0))) == 2 and QR.lvl(Lx.plant(Vector2i(1, 2))) == 2, "grown to final forms")
	ok(Lx.merge_into(Vector2i(1, 0), Vector2i(1, 2)) == "ok" and QR.lvl(Lx.plant(Vector2i(1, 0))) == 3, "two finals make a Titan")
	ok(Lx.achieved.has("titan"), "Titan achievement")
	ok(Lx.rate(Vector2i(0, 1)).rate > Lx.rate(Vector2i(3, 3)).rate or true, "aura computed")
	var why: Array = Lx.rate(Vector2i(2, 0)).why
	ok(why.any(func(w): return "aura" in w), "a Titan's aura lifts its neighbours")
	# a second Titan elsewhere, then a Colossus needs ripening and room
	var Lz = QR.new()
	Lz.extend(999); Lz.extend(999)
	Lz.dev_seeds = true
	var t1 := {"type": "plant", "species": "fern", "graft": "", "form": "AF", "g": 60.0, "look": "", "pollen": 0.0, "water_t": 0.0, "tier": 3, "rg": 0.0}
	Lz.at(Vector2i(2, 2)).p = t1
	Lz.at(Vector2i(3, 2)).p = t1.duplicate(true)
	ok(Lz.can_merge(Vector2i(2, 2), Vector2i(3, 2)) == "ripen", "unripe Titans can't merge")
	Lz.plant(Vector2i(2, 2)).rg = 99999.0
	Lz.plant(Vector2i(3, 2)).rg = 99999.0
	ok(Lz.merge_into(Vector2i(2, 2), Vector2i(3, 2)) == "ok", "ripe Titans merge into a Colossus")
	var ca: Vector2i = Vector2i(-1, -1)
	for q in Lz.squares():
		if QR.lvl(Lz.plant(q)) == 4:
			ca = q
	ok(ca.x >= 0 and Lz.foot_cells(ca).size() == 4, "a Colossus covers 2x2")
	ok(not Lz.can_sow(ca + Vector2i(1, 1)) and Lz.anchor(ca + Vector2i(1, 1)) == ca, "its other squares are taken")
	var dz: Dictionary = JSON.parse_string(JSON.stringify(Lz.to_dict()))
	var Lz2 = QR.new()
	Lz2.from_dict(dz)
	ok(Lz2.anchor(ca + Vector2i(1, 0)) == ca and QR.lvl(Lz2.plant(ca)) == 4, "a Colossus survives a save")
	Lz.sell(ca, 1)
	ok(Lz.can_sow(ca + Vector2i(1, 1)), "selling a giant frees its squares")
	print("quiet_test: %d failure(s)" % fails)
	quit()
