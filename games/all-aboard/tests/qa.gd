extends SceneTree
## QA checks on rules, the Leech, Shore leave and the stall: godot --headless --path . -s tests/qa.gd
const R := preload("res://scripts/rules.gd")
const D := preload("res://scripts/data.gd")
const G := preload("res://addons/jj_kit/jj_gacha.gd")
const W := preload("res://addons/jj_kit/jj_lumens_stub.gd")
const B := preload("res://scripts/banners.gd")

var fails := 0
var passes := 0

func ok(cond: bool, what: String) -> void:
	if cond:
		passes += 1
	else:
		fails += 1
		print("FAIL ", what)

func _init() -> void:
	_maps()
	_leech()
	_shore()
	_stall()
	_misc()
	print("QA: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)

func _maps() -> void:
	for i in range(D.MAPS.size()):
		var m = D.MAPS[i]
		ok(m.path[0].x > 1280, "map %d path starts off the right edge" % i)
		for p in m.path:
			ok(p.y >= D.PLAY_TOP and p.y <= D.PLAY_BOTTOM, "map %d path point %s inside the play band" % [i, p])
		ok(ResourceLoader.exists(m.bg), "map %d background exists" % i)
		for w in m.waves:
			for g in w:
				ok(D.FAUNA.has(g[0]), "map %d fauna %s known" % [i, g[0]])
		# every crew member can find at least one legal spot that reaches the route
		var g2 = R.new("standard", 1, i)
		var spots := 0
		for x in range(40, 1250, 20):
			for y in range(100, 620, 20):
				if g2.valid_spot(Vector2(x, y)) and g2.dist_to_path(Vector2(x, y)) < 100: spots += 1
		ok(spots > 100, "map %d has room to place crew (%d spots)" % [i, spots])

func _leech() -> void:
	# Leech only on the last wave of the Hollow
	var where := []
	for mi in range(D.MAPS.size()):
		for wi in range(D.MAPS[mi].waves.size()):
			for g in D.MAPS[mi].waves[wi]:
				if g[0] == "leech": where.append([mi, wi])
	ok(where == [[3, 2]], "Leech only in Hollow wave 3 (%s)" % str(where))
	for diff in ["calm", "standard", "double"]:
		var g = R.new(diff, 3, 3)
		g.wave_i = 1
		g.start_wave()
		g.queue = [{"t": 0.0, "kind": "leech"}]
		g.tick(0.01)
		var lv = g.leech()
		ok(not lv.is_empty(), "%s: Leech spawns" % diff)
		ok(is_equal_approx(lv.shine, round(D.FAUNA.leech.shine * sqrt(D.DIFFICULTY[diff].shine))), "%s: Leech shine %d" % [diff, lv.shine])
		ok(g.leech_met, "%s: leech_met set" % diff)
	# drain: everyone near it but Charlotte at half speed
	var g = R.new("standard", 5, 3)
	g.favours = 9999
	g.start_wave()
	g.queue = [{"t": 0.0, "kind": "leech"}]
	g.tick(0.01)
	var lv = g.leech()
	var near: Vector2 = lv.pos + Vector2(-60, -60)
	ok(g.place("laura", near), "place Laura near the Leech")
	ok(g.place("charlotte", near + Vector2(0, -60)), "place Charlotte near the Leech")
	g.tick(0.01)
	ok(g.crew.laura.drained, "Laura drained near the Leech")
	ok(not g.crew.charlotte.drained, "Charlotte not drained")
	# Zephir rewinds a third, goats refuse
	var lv_d: float = lv.d
	lv.d = 300.0; lv.pos = g.pos_at(300.0)
	ok(g.place("zephir", g.pos_at(300.0) + Vector2(0, 60)) or g.place("zephir", g.pos_at(300.0) + Vector2(0, -60)), "place Zephir")
	g.crew.zephir.cd = 0.0
	g.tick(0.01)
	ok(lv.d < 300.0 and lv.d > 300.0 - 90.0, "Zephir rewinds the Leech only a third (%.1f)" % lv.d)
	# barge: Leech arriving shining ends the run
	var g3 = R.new("standard", 7, 3)
	g3.start_wave()
	g3.queue = [{"t": 0.0, "kind": "leech"}]
	g3.tick(0.01)
	g3.leech().d = g3.total_len - 0.1
	g3.tick(0.1)
	ok(g3.over and not g3.won and g3.mess == D.MESS_MAX, "Leech barging in closes the doors")
	# calm: Leech calmed gives the ending flag and +5 notes
	var g4 = R.new("standard", 9, 3)
	g4.start_wave()
	g4.queue = [{"t": 0.0, "kind": "leech"}]
	g4.tick(0.01)
	g4.calm_hit(g4.leech(), 99999.0, "nero")
	ok(g4.leech_calmed, "Leech calm sets leech_calmed")
	ok(g4.notes_earned().n >= 5, "Leech gives +5 notes")
	var lc := false
	for e in g4.events:
		if e.type == "leech_calm": lc = true
	ok(lc, "leech_calm event fires")

func _shore() -> void:
	for i in range(D.MAPS.size()):
		var g = R.new("standard", 11, i)
		ok(g.map_i == i, "shore %d starts on its map" % i)
		ok(g.favours == D.START_FAVOURS + (int(D.SHORE_FAVOURS[i]) if i > 0 else 0), "shore %d start favours %d" % [i, g.favours])
		# finish the map by force: settle every wave
		for w in range(D.MAPS[i].waves.size()):
			g.start_wave()
			g.queue.clear()
			g.fauna.clear()
			g.tick(0.01)
		ok(g.over and g.won, "shore %d ends the run after its last wave" % i)
		# doors closed early: remaining counts only this map
		var g2 = R.new("standard", 12, i)
		g2.start_wave()
		g2.over = true; g2.won = false
		var n := 0
		for w in D.MAPS[i].waves:
			for gg in w: n += int(gg[1])
		ok(g2._remaining() == n, "shore %d remaining counts only its own map (%d vs %d)" % [i, g2._remaining(), n])

func _stall() -> void:
	var tmp := OS.get_user_data_dir().path_join("qa_lumens.json")
	if FileAccess.file_exists(tmp): DirAccess.remove_absolute(tmp)
	var g = G.new(42)
	g.wallet = W.open("all-aboard", tmp)
	for b in B.banners(): g.add_banner(b)
	var odds: Dictionary = g.odds("rate_up")
	var s := 0.0
	for k in odds: s += odds[k]
	ok(abs(s - 1.0) < 1e-6, "stall odds sum to 100%% (%.6f)" % s)
	var tbl: Array = g.odds_table("rate_up")
	var ts := 0.0
	for r in tbl: ts += r.percent
	ok(abs(ts - 100.0) < 1e-4, "odds table sums to 100")
	for it in B.banners()[0].pool:
		ok(g.take_price(it.id, "notes") <= g.expected_pulls_for(it.id) * g.pull_price("rate_up", "notes"), "take %s cheaper than pulling on average" % it.id)
	ok(g.pull("rate_up", "notes", 1).is_empty(), "no pull without notes")
	g.add_resource("notes", 25)
	var res: Array = g.pull("rate_up", "notes", 10)
	ok(res.size() == 10 and g.balance("notes") == 15, "10-pull costs 10 notes")
	ok(g.take("tricorne", "notes") and g.balance("notes") == 12, "take a rare for 3 notes")
	ok(g.owns("tricorne"), "taken hat owned")
	ok(not g.take("tiny_contrary", "notes"), "cannot take legend with 12 notes")
	var lum0: int = g.balance("lumens")
	ok(lum0 == W.START, "fresh wallet starts at %d (%d)" % [W.START, lum0])
	ok(g.pull("rate_up", "lumens", 1).size() == 1 and g.balance("lumens") == lum0 - 1, "pull with Lumens spends one")
	# save round trip keeps the rng stream
	var d: Dictionary = g.to_dict()
	var j = JSON.parse_string(JSON.stringify(d))
	var g2 = G.new(1)
	for b in B.banners(): g2.add_banner(b)
	g2.from_dict(j)
	g.add_resource("notes", 50); g2.add_resource("notes", 50)
	var a: Array = g.pull("rate_up", "notes", 10)
	var b2: Array = g2.pull("rate_up", "notes", 10)
	var same := true
	for k in range(10): if a[k].id != b2[k].id: same = false
	ok(same, "save/load keeps the same pull sequence")
	ok(g2.owns("tricorne") and g2.balance("notes") == g.balance("notes"), "save/load keeps hats and notes")
	# distribution check over many pulls
	var g3 = G.new(7)
	for b in B.banners(): g3.add_banner(b)
	g3.add_resource("notes", 100000)
	var counts := {}
	for i in range(10000):
		for r in g3.pull("rate_up", "notes", 1): counts[r.rarity] = counts.get(r.rarity, 0) + 1
	ok(abs(counts.get("common", 0) / 10000.0 - 0.70) < 0.02 and abs(counts.get("legend", 0) / 10000.0 - 0.01) < 0.005, "pull rates match the sign (%s)" % str(counts))
	DirAccess.remove_absolute(tmp)

func _misc() -> void:
	# habits
	var g = R.new("standard", 21, -1)
	g.favours = 9999
	g.place("aria", Vector2(700, 200))
	g.upgrade("aria"); g.upgrade("aria", "reach")
	ok(g.crew.aria.habit == "reach" and is_equal_approx(g.crew_range("aria"), D.CREW.aria.range[2] * 1.2), "reach habit adds 20% range")
	ok(not g.upgrade("aria"), "no fourth coax")
	# a run that gave up early: ratio counts the creatures not met
	var g2 = R.new("standard", 22, -1)
	g2.over = true; g2.won = false
	ok(g2.ratio() == 0.0, "gave-up ratio 0")
	# total creature count
	var n := 0
	for m in D.MAPS:
		for w in m.waves:
			for gg in w: n += int(gg[1])
	print("creatures in a full run: ", n, ", waves ", g.total_waves())
