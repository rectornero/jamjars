extends SceneTree
## QA pass shared by the Jam Jars (thread "Test and polish Nonna, Puzzled and Questgiver").
## Run: godot --headless --path . -s tests/qa_test.gd -- mash=4000 seed=1
## 1. Gacha: odds sum, printed rarity rates, Take always cheaper than pulling,
##    200k-pull empirical rates within 4 sigma, refusals when broke, pulls switch.
## 2. Save/load: the game's gacha state survives a save and a fresh scene.
## 3. Key and mouse mash: random keys and clicks on the live scene; Godot prints any script error.
const G := preload("res://addons/jj_kit/jj_gacha.gd")

var fails := 0
var args := {}


func _fail(msg: String) -> void:
	fails += 1
	print("FAIL: ", msg)


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		if kv.size() == 2:
			args[kv[0]] = kv[1]
	_run.call_deferred()


func _main() -> Node:
	var path: String = ProjectSettings.get_setting("application/run/main_scene")
	var m: Node = load(path).instantiate()
	root.add_child(m)
	current_scene = m
	return m


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _save_of(m: Node) -> void:
	for f in ["_save", "_write_save", "save_game"]:
		if m.has_method(f):
			m.call(f)
			return
	_fail("no save method found")


func _run() -> void:
	var m := _main()
	await _frames(5)
	var g = m.get("gacha")
	if g == null:
		_fail("main has no gacha")
		quit(1)
		return
	print("banners: ", g.banner_order)
	for bid in g.banner_order:
		_check_banner(g, bid)
	_check_save(m)
	await _frames(2)
	# fresh scene reads the save
	var saved_owned: Dictionary = g.owned.duplicate(true)
	var saved_res: Dictionary = g.resources.duplicate()
	m.queue_free()
	await _frames(3)
	var m2 := _main()
	await _frames(5)
	var g2 = m2.get("gacha")
	for k in saved_owned:
		if not g2.owned.has(k) or int(g2.owned[k].count) != int(saved_owned[k].count) or g2.owned[k].source != saved_owned[k].source:
			_fail("owned item %s lost or changed on reload" % k)
	for k in saved_res:
		if int(g2.resources.get(k, -1)) != int(saved_res[k]):
			_fail("resource %s changed on reload: %s vs %s" % [k, g2.resources.get(k), saved_res[k]])
	print("save/load: owned %d items, resources %s" % [g2.owned.size(), g2.resources])
	await _mash(m2, int(args.get("mash", "3000")), int(args.get("seed", "1")))
	print("QA %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(1 if fails else 0)


func _check_banner(g, bid: String) -> void:
	var b: Dictionary = g.banners[bid]
	var odds: Dictionary = g.odds(bid)
	var total := 0.0
	for k in odds:
		total += odds[k]
	if absf(total - 1.0) > 1e-9:
		_fail("%s odds sum to %f" % [bid, total])
	var share := {}
	for it in b.pool:
		share[it.rarity] = share.get(it.rarity, 0.0) + odds[it.id]
	var line := ""
	for row in g.odds_table(bid):
		line += "%s %.2f%% (%d items, %.3f%% each)  " % [row.word, row.percent, row.items, row.each_percent]
	print("%s cost %s | %s" % [bid, b.cost, line])
	# Take must be cheaper than the expected pull cost for that exact item
	for cur in g.currencies(bid):
		for it in b.pool:
			var take: int = g.take_price(it.id, cur)
			var expect: float = g.expected_pulls_for(it.id) * g.pull_price(bid, cur)
			if float(take) > expect:
				_fail("%s/%s take %d > expected pull cost %.1f (%s)" % [bid, it.id, take, expect, cur])
	# Empirical rates on a private copy
	var cur0: String = ""
	for c in g.currencies(bid):
		if c != G.LUMENS:
			cur0 = c
	if cur0 == "":
		_fail("%s has no game currency" % bid)
		return
	var t = G.new(12345)
	t.add_banner(b.duplicate(true))
	var n := 200000
	t.add_resource(cur0, t.pull_price(bid, cur0) * n)
	var seen := {}
	for i in n / 10:
		for r in t.pull(bid, cur0, 10):
			seen[r.rarity] = seen.get(r.rarity, 0) + 1
	for r in share:
		var p: float = share[r]
		var got: float = float(seen.get(r, 0)) / n
		var sigma := sqrt(p * (1.0 - p) / n)
		if absf(got - p) > 4.0 * sigma + 1e-6:
			_fail("%s %s observed %.4f vs printed %.4f" % [bid, r, got, p])
	if t.balance(cur0) != 0:
		_fail("%s pulls charged wrong: left %d" % [bid, t.balance(cur0)])
	# Refusals and Take
	var u = G.new(7)
	u.add_banner(b.duplicate(true))
	var it0: Dictionary = b.pool[b.pool.size() - 1]
	var price: int = u.take_price(it0.id, cur0)
	u.add_resource(cur0, price - 1)
	if u.take(it0.id, cur0) or u.owns(it0.id) or u.balance(cur0) != price - 1:
		_fail("%s take went through without enough %s" % [bid, cur0])
	if u.pull_price(bid, cur0) > price - 1 and u.pull(bid, cur0, 1).size() > 0:
		_fail("%s pull went through without enough" % bid)
	u.add_resource(cur0, 1)
	if not u.take(it0.id, cur0) or u.balance(cur0) != 0 or u.seal(it0.id) != "Taken":
		_fail("%s take with exact money failed" % bid)
	u.pulls_enabled = false
	u.add_resource(cur0, 1000)
	if u.pull(bid, cur0, 1).size() > 0:
		_fail("%s pull worked with pulls switched off" % bid)
	if not u.take(b.pool[0].id, cur0):
		_fail("%s take blocked when pulls are off" % bid)
	if G.LUMENS in g.currencies(bid) and u.pull(bid, G.LUMENS, 1).size() > 0:
		_fail("%s lumens pull with empty wallet" % bid)
	# to_dict / from_dict through JSON
	var d = JSON.parse_string(JSON.stringify(t.to_dict()))
	var t2 = G.new(1)
	t2.add_banner(b.duplicate(true))
	t2.from_dict(d)
	if t2.pulls_total != t.pulls_total or t2.owned.size() != t.owned.size():
		_fail("%s gacha JSON roundtrip lost data" % bid)
	t.add_resource(cur0, 10 * t.pull_price(bid, cur0))
	t2.add_resource(cur0, 10 * t.pull_price(bid, cur0))
	var ra: Array = t.pull(bid, cur0, 10).map(func(x): return x.id)
	var rb: Array = t2.pull(bid, cur0, 10).map(func(x): return x.id)
	if ra != rb:
		_fail("%s rng state not restored by save" % bid)


func _check_save(m: Node) -> void:
	var g = m.get("gacha")
	var bid: String = g.banner_order[0]
	var cur := ""
	for c in g.currencies(bid):
		if c != G.LUMENS:
			cur = c
	g.add_resource(cur, g.pull_price(bid, cur) * 13)
	g.pull(bid, cur, 10)
	var it0: Dictionary = g.banners[bid].pool[0]
	if not g.owns(it0.id):
		g.add_resource(cur, g.take_price(it0.id, cur))
		g.take(it0.id, cur)
	_save_of(m)


func _mash(m: Node, steps: int, seed_v: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var keys := [KEY_ESCAPE, KEY_ENTER, KEY_SPACE, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_W, KEY_A, KEY_S, KEY_D,
		KEY_Z, KEY_R, KEY_H, KEY_G, KEY_N, KEY_T, KEY_I, KEY_F1, KEY_TAB, KEY_BACKSPACE, KEY_1, KEY_2, KEY_3, KEY_4,
		KEY_5, KEY_PERIOD, KEY_M, KEY_P, KEY_Q, KEY_E, KEY_C, KEY_B, KEY_L, KEY_U, KEY_Y]
	var size: Vector2 = root.get_visible_rect().size
	for i in steps:
		var ev: InputEvent
		if rng.randf() < 0.5:
			var k := InputEventKey.new()
			k.keycode = keys[rng.randi() % keys.size()]
			k.physical_keycode = k.keycode
			k.pressed = true
			ev = k
			Input.parse_input_event(ev)
			var up := k.duplicate()
			up.pressed = false
			Input.parse_input_event(up)
		else:
			var pos := Vector2(rng.randf() * size.x, rng.randf() * size.y)
			var mb := InputEventMouseButton.new()
			mb.button_index = MOUSE_BUTTON_LEFT
			mb.position = pos
			mb.global_position = pos
			mb.pressed = true
			Input.parse_input_event(mb)
			var mu := mb.duplicate()
			mu.pressed = false
			Input.parse_input_event(mu)
		await process_frame
		if i % 500 == 0:
			print("mash %d screen=%s" % [i, str(m.get("screen"))])
