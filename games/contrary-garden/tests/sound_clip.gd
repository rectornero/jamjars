extends SceneTree
## 15 Dec sound pass: a short clip WITH SOUND of the two ultimate tickets (yours, then the rival's) and a
## ten-card Merch Stand dig that holds a 4-star and a 5-star. Pair it with tests/brawl_show_clip.gd.
## Run: xvfb-run -a godot --path . --resolution 720x1280 --write-movie /tmp/snd.avi --fixed-fps 30 -s tests/sound_clip.gd
var main
var b
var f := 0
var i := 0
var cer = null
var merch_at := -1
const SEQ := [["thistle", 0, "Thorn Riot"], ["rose", 1, "Crimson Encore"]]

func _initialize() -> void:
	main = load("res://main.tscn").instantiate()
	root.add_child(main)

func _find_rip(n: Node):
	if n.has_method("_tear_pack"):
		return n
	for c in n.get_children():
		var r = _find_rip(c)
		if r != null:
			return r
	return null

func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		seed(3)
		main.show_cards()
		b = main.battle_root
		b.rival_id = "kettlebrand"
		b.start("pit")
		var R = b.R
		for x in 5:
			R.put(0, Vector2i(x, 0), R._new_plant(["thistle", "rose", "moss", "cactus", "thistle"][x]))
			R.put(1, Vector2i(x, 0), R._new_plant(["moss", "thistle", "rose", "flytrap", "pitcher"][x]))
	if f == 20:
		b._tap(b.FIGHT_R.get_center())
	if merch_at < 0 and f > 24 and b.phase == "fight" and b.cut.is_empty() and f % 10 == 0:
		if i >= SEQ.size():
			merch_at = f
			b.set_process(false)
			b.visible = false
			main._show_merch()
			return false
		var s: Array = SEQ[i]
		i += 1
		b.cut = {"sp": s[0], "stage": 2, "name": s[2], "side": s[1], "t": 0.0}
		b._ult_song(s[0])
	if merch_at > 0 and f == merch_at + 30:
		# a ten with a 4-star and a 5-star in it (pulled for real, re-rolled until it has both)
		var g = main.gacha
		g.add_resource("mulch", 1000000)
		var bid: String = g.banners.keys()[0] if g.banners is Dictionary else g.banners[0].id
		var res: Array = []
		for k in 300:
			res = g.pull(bid, "mulch", 10)
			var rs := res.map(func(r): return r.rarity)
			if "rare" in rs and ("legend" in rs or "epic" in rs):
				break
		print("ten: ", res.map(func(r): return r.rarity))
		main.merch_root._ceremony(res)
	if merch_at > 0 and f > merch_at + 31:
		if cer == null:
			cer = _find_rip(main.merch_root)
			if cer != null:
				cer.pack.t = 1.0
		if cer != null and is_instance_valid(cer):
			if f == merch_at + 50:
				cer._tear_pack()
			if f > merch_at + 80 and f % 14 == 0 and cer.phase == "stack":
				cer._toss()   # the player's tap: flick the top card away, the next turns over
			if cer.moment > 3.4:
				cer.moment = -1.0
			if cer.focus >= 0 and cer.ft > 1.6 and not cer.f_back:
				cer._leave_focus()
			if cer._ended or (cer.phase == "show" and cer.pt > 2.0):
				quit()
	if f > 700:
		quit()
	return false
