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
	B.feat.bands = true
	B.sow(Vector2i(1, 1), "thistle")
	B.sow(Vector2i(2, 1), "thistle")
	B.tick(30 * 60.0, false)
	ok(B.bands().size() == 1, "two grown thistles band")
	ok(B.tiles()[Vector2i(1, 1)] == "gravel", "pit band repaints to gravel")
	ok(B.rate(Vector2i(1, 1)).rate > 1.0, "band speeds growth")
	# flower bands: shape + counts matter
	var F = QR.new()
	F.feat.bands = true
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
	ok(H.extend(20) == 20 and H.size() == QR.SIZES[1], "extend one size up")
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
	G.feat.bands = true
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
	Mk.feat.market = true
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
	ok(Mk.merge_into(Vector2i(1, 0), Vector2i(2, 0)) == "ok", "merge works")
	ok(QR.lvl(Mk.plant(Vector2i(1, 0))) == 0 and int(Mk.plant(Vector2i(1, 0)).plus) == 6 and Mk.plant(Vector2i(2, 0)).is_empty(), "two finals make a +6 bud (Nero 17:43)")
	ok(Mk.achieved.has("first_merge"), "merge achievement")
	Mk.tick(3600.0, false)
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
	Lx.extend(999); Lx.extend(999)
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
	ok(Lx.merge_into(Vector2i(1, 0), Vector2i(2, 0)) == "ok" and int(Lx.plant(Vector2i(1, 0)).plus) == 2, "quick merge: two seedlings make a +2 bud")
	Lx.sow(Vector2i(2, 0), "thistle")
	Lx.tick(4 * 3600.0, false)
	ok(QR.lvl(Lx.plant(Vector2i(1, 0))) == 2 and QR.lvl(Lx.plant(Vector2i(1, 2))) == 2, "grown to final forms")
	Lx.plant(Vector2i(1, 0)).plus = 20
	Lx.plant(Vector2i(1, 2))["plus"] = 20
	for q in Lx.squares():
		if not (q in [Vector2i(1, 0), Vector2i(1, 2)]) and not Lx.plant(q).is_empty():
			Lx.dig(q)
	ok(Lx.merge_into(Vector2i(1, 0), Vector2i(1, 2)) == "ok" and QR.lvl(Lx.plant(Lx.anchor(Vector2i(1, 0)))) == 3, "past +40 the merge makes a Titan")
	var ta: Vector2i = Lx.anchor(Vector2i(1, 0))
	ok(Lx.foot_cells(ta).size() == 16, "a Titan stands on 4x4 (Nero 14:29)")
	Lx.feat.aura = true
	ok(Lx.achieved.has("titan"), "Titan achievement")
	var nb := ta + Vector2i(4, 0)
	Lx.sow(nb, "thistle")
	var why: Array = Lx.rate(nb).why
	ok(why.any(func(w): return "aura" in w), "a Titan's aura lifts its neighbours")
	# a second Titan elsewhere, then a Colossus needs ripening and room
	var Lz = QR.new()
	Lz.extend(999); Lz.extend(999)
	Lz.dev_seeds = true
	var t1 := {"type": "plant", "species": "fern", "graft": "", "form": "AF", "g": 60.0, "look": "", "pollen": 0.0, "water_t": 0.0, "tier": 3, "rg": 0.0, "fk": 1}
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
	ok(ca.x >= 0 and Lz.foot_cells(ca).size() == QR.TIER_FOOT[4] * QR.TIER_FOOT[4], "a Colossus covers its block")
	ok(not Lz.can_sow(ca + Vector2i(1, 1)) and Lz.anchor(ca + Vector2i(1, 1)) == ca, "its other squares are taken")
	var dz: Dictionary = JSON.parse_string(JSON.stringify(Lz.to_dict()))
	var Lz2 = QR.new()
	Lz2.from_dict(dz)
	ok(Lz2.anchor(ca + Vector2i(1, 0)) == ca and QR.lvl(Lz2.plant(ca)) == 4, "a Colossus survives a save")
	Lz.sell(ca, 1)
	ok(Lz.can_sow(ca + Vector2i(1, 1)), "selling a giant frees its squares")
	# v0.14: the +9 bud, fusions, songs, gifts, stories, Mulch from time and tending
	var V = QR.new()
	V.dev_seeds = true
	V.sow(Vector2i(1, 1), "daisy")
	V.sow(Vector2i(2, 1), "daisy")
	V.tick(40 * 60.0, false)
	V.at(Vector2i(1, 1)).p = QR.new_plant("daisy")
	V.plant(Vector2i(1, 1))["plus"] = 6
	ok(QR.stage(V.plant(Vector2i(2, 1))) == 1, "a grown daisy")
	ok(V.merge_into(Vector2i(1, 1), Vector2i(2, 1)) == "ok" and int(V.plant(Vector2i(1, 1)).plus) == 9, "a +6 bud with a grown plant makes a +9 bud (Nero 17:44)")
	ok(not V.bands().size() and V.flower_bands().is_empty(), "bands are off in this version")
	var Fu = QR.new()
	Fu.extend(999); Fu.extend(999)
	Fu.dev_seeds = true
	Fu.sow(Vector2i(1, 1), "daisy")
	Fu.sow(Vector2i(2, 1), "rose")
	Fu.sow(Vector2i(3, 1), "fern")
	Fu.sow(Vector2i(3, 2), "moss")
	Fu.sow(Vector2i(1, 2), "amp_lily")
	ok(Fu.can_fuse(Vector2i(1, 1), Vector2i(2, 1)) == "young", "seedlings don't fuse")
	Fu.tick(60 * 60.0, false)
	ok(Fu.can_fuse(Vector2i(1, 1), Vector2i(1, 2)) == "flower", "flowers don't fuse")
	ok(Fu.fuse_partner(Vector2i(1, 1)).x >= 0, "a fusion partner is found")
	ok(Fu.fuse_into(Vector2i(1, 1), Vector2i(2, 1)) == "ok" and Fu.plant(Fu.anchor(Vector2i(1, 1))).get("graft", "") == "rose", "daisy + rose fuse into their hybrid")
	ok(Fu.fuse_into(Vector2i(3, 1), Vector2i(3, 2)) == "ok", "fern + moss fuse")
	ok(Fu.can_fuse(Vector2i(1, 1), Vector2i(3, 1)) == "ok", "the right two hybrids fuse further")
	ok(Fu.fuse_into(Vector2i(1, 1), Vector2i(3, 1)) == "ok" and Fu.plant(Fu.anchor(Vector2i(1, 1))).get("fusion", "") == "choir", "they make The Choir Invasive")
	ok(Fu.fusions_found.size() == 3 and Fu.achieved.has("first_fusion"), "found in the tree")
	ok(Fu.song_open("fuse_choir") and Fu.song_open("fuse_daisy_rose") and not Fu.song_open("fuse_hymn"), "fusion songs unlock")
	ok(Fu.fusion_hint("hymn") != "" and "Sealed" in Fu.fusion_hint("ruin"), "hints open once a parent is found")
	Fu.sow(Vector2i(0, 3), "thistle")
	Fu.sow(Vector2i(1, 3), "nightshade")
	Fu.tick(60 * 60.0, false)
	Fu.fuse_into(Vector2i(0, 3), Vector2i(1, 3))
	ok(Fu.can_fuse(Vector2i(1, 1), Vector2i(0, 3)) == "nomatch", "a fusion only matches its specific partner")
	ok(QR.all_song_slots().size() == 61 + 24, "85 song slots: species tiers and fusions")
	ok(Fu.song_open("song_daisy_s") and Fu.song_open("song_daisy_g") and not Fu.song_open("song_daisy_t3"), "species songs unlock by stage")
	var Gf = QR.new()
	Gf.unlimited = false
	Gf.seeds = {"fern": 3}
	var code: String = Gf.make_gift("fern")
	ok(code.length() == 9 and Gf.seed_count("fern") == 1, "a gift code takes 2 seeds: %s" % code)
	ok(Gf.make_gift("fern") == "", "not enough seeds, no code")
	var Gt = QR.new()
	ok(Gt.take_gift(code).ok and Gt.seed_count("fern") == 2, "a friend opens it")
	ok(not Gt.take_gift(code).ok, "a code opens once per garden")
	ok(Gt.stories.has("gift") and Gf.stories.has("gift"), "the gift story unlocks for both")
	Gt.tick(7 * 3600.0, false)
	ok(Gt.mulch_due == 2, "time passing pays Mulch: %d" % Gt.mulch_due)
	var gd: Dictionary = JSON.parse_string(JSON.stringify(Fu.to_dict()))
	var Fu2 = QR.new()
	Fu2.from_dict(gd)
	ok(Fu2.fusions_found.size() == Fu.fusions_found.size() and Fu2.plant(Fu2.anchor(Vector2i(1, 1))).get("fusion", "") == "choir", "fusions survive a save")
	ok(Fu.path_rank("collector") >= 1 and V.path_rank("merger") >= 1, "path ranks count")
	# Nero 14:29: Merge all, Baptise all with holy water, Lock
	var La = QR.new()
	La.extend(999); La.extend(999)
	La.dev_seeds = true
	var free: Array = []
	for q in La.squares():
		if La.is_free(q) and free.size() < 5:
			free.append(q)
	for q in free:
		La.sow(q, "daisy")
	var lq: Vector2i = free[4]
	La.toggle_lock(lq)
	ok(QR.locked(La.plant(lq)), "lock sets the flag")
	var mn: int = La.merge_all()
	ok(mn == 2, "merge all pairs four seedlings into two merges (got %d)" % mn)
	ok(La.plant(lq).get("plus", 0) == 0 and not La.plant(lq).is_empty(), "the locked one is left alone")
	La.holy = 1
	var bn: int = La.baptise_all()
	ok(bn == 2 and La.holy == 0, "baptise all spends one holy water on the unlocked plants (got %d)" % bn)
	ok(float(La.plant(lq).water_t) <= 0.0, "the locked plant isn't baptised")
	ok(La.baptise_all() == -1, "no holy water, no baptism")
	La.tick(QR.HOLY_EVERY * 3.0, true)
	ok(La.holy == 0, "holy water does not tick while you play (got %d)" % La.holy)
	La.tick(QR.HOLY_EVERY * 2.0 + 5.0, false)
	ok(La.holy == 2, "time away refills holy water (got %d)" % La.holy)
	var hd: Dictionary = JSON.parse_string(JSON.stringify(La.to_dict()))
	var Lb = QR.new()
	Lb.extend(999); Lb.extend(999)
	Lb.from_dict(hd)
	ok(Lb.holy == 2 and QR.locked(Lb.plant(lq)), "holy water and locks survive a save")
	# Auto fuse: unlocked pairs that make something fuse, locked ones stay
	var Af = QR.new()
	Af.extend(999); Af.extend(999)
	Af.dev_seeds = true
	Af.sow(Vector2i(1, 1), "daisy")
	Af.sow(Vector2i(2, 1), "rose")
	Af.sow(Vector2i(5, 5), "fern")
	Af.sow(Vector2i(6, 5), "moss")
	Af.tick(60 * 60.0, false)
	Af.toggle_lock(Vector2i(6, 5))
	ok(Af.fuse_all() == 1, "auto fuse fuses the unlocked pair only")
	ok(Af.plant(Af.anchor(Vector2i(1, 1))).get("graft", "") != "" and QR.foot(Af.plant(Af.anchor(Vector2i(1, 1)))) == 2, "the hybrid stands on 2x2")
	ok(Af.plant(Vector2i(5, 5)).species == "fern" and Af.plant(Vector2i(6, 5)).species == "moss", "the locked pair stays")
	# saves from before the bigger plot were 7 squares wide; their giants keep the size they had
	var oldc: Array = []
	for k in 56:
		oldc.append({"t": "soil", "p": {}})
	oldc[2 * 7 + 3] = {"t": "soil", "p": {"type": "plant", "species": "fern", "graft": "", "form": "AF", "g": 60.0, "look": "", "pollen": 0.0, "water_t": 0.0, "tier": 3, "rg": 0.0}}
	var Old = QR.new()
	Old.from_dict({"tier": 4, "cells": oldc})
	ok(QR.lvl(Old.plant(Vector2i(3, 2))) == 3 and QR.foot(Old.plant(Vector2i(3, 2))) == 1, "an old 7-wide save loads in place, its Titan keeps 1x1")
	print("quiet_test: %d failure(s)" % fails)
	quit()
