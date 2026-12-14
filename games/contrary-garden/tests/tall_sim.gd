extends SceneTree
## "Tall" player (balance thread, 14 Dec): pours every merge, Overgrow and Ripen into ONE plant,
## the way Nero plays Overgrowth. Leftover water only sows when the garden has no fighter.
## Run: godot --headless --path . -s tests/tall_sim.gd -- [n=80] [rules=res://...] [arch=doom] [mode=tall|greedy]
var B
var args := {"n": "80", "rules": "res://scripts/battle/battle_rules.gd", "arch": "doom", "mode": "tall"}

func _init() -> void:
	for a in OS.get_cmdline_user_args():
		var kv: PackedStringArray = a.split("=", true, 1)
		if kv.size() == 2:
			args[kv[0]] = kv[1]
	B = load(args.rules)
	var n := int(args.n)
	var line := "%s %s:" % [args.arch, args.mode]
	var fsum := 0.0
	var fr := 0
	var god := 0
	var og := 0
	var tot := 0
	for rv in B.RIVALS:
		var w := 0
		for k in n:
			var b = B.new()
			b.player_arch = args.arch
			b.setup(5000 + k * 13, rv, B.archetype_deck(args.arch, B.SWAP.keys()))
			var guard := 0
			var reached := false
			while b.phase != "over" and guard < 10:
				guard += 1
				if args.mode == "tall":
					_tall(b)
				elif args.mode == "wide":
					_wide(b)
					b.bot_plan(0)
				else:
					b.bot_plan(0)
				var nf := 0
				for p in b.plants(0):
					if not B.is_flower(b.at(0, p).sp):
						nf += 1
						if int(b.at(0, p).stage) >= 5:
							reached = true
				fsum += nf
				fr += 1
				b.end_planting()
			if b.winner == 0:
				w += 1
			if reached:
				god += 1
			if b.overgod == 0:
				og += 1
			tot += 1
		line += "  %s %3d%%" % [rv, w * 100 / n]
	print(line, "  | fighters/round %.1f  God %d%%  Overgod %d%%" % [fsum / fr, god * 100 / tot, og * 100 / tot])
	quit()

func _focus(b) -> Vector2i:
	var best := Vector2i(-1, -1)
	var bs := -1
	for p in b.plants(0):
		var c: Dictionary = b.at(0, p)
		if B.is_flower(c.sp) or c.sp2 != "":
			continue
		var sc: int = int(c.stage) * 10 + (5 if b.tile(p) == "altar" else 0)
		if sc > bs:
			bs = sc
			best = p
	return best

func _tall(b) -> void:
	var guard := 0
	while guard < 20:
		guard += 1
		var f := _focus(b)
		var sd: Dictionary = b.side[0]
		var done := false
		if f.x < 0:
			# no fighter: sow the first plant card, on the altar if possible
			for i in sd.hand.size():
				var id: String = sd.hand[i]
				if id.begins_with("sow_") and not B.is_flower(id.substr(4)):
					var ts: Array = b.targets(0, id).filter(func(q): return b.direct(0, id, q))
					if ts.is_empty():
						continue
					ts.sort_custom(func(x, y): return (b.tile(x) == "altar") and not (b.tile(y) == "altar"))
					if b.play(0, i, ts[0]) != "":
						done = true
						break
		else:
			for i in sd.hand.size():
				var id: String = sd.hand[i]
				if (id.begins_with("sow_") or id in ["overgrow", "ripen", "baptise"]) and b.can_play(0, id, f) and b.direct(0, id, f):
					if b.play(0, i, f) != "":
						done = true
						break
		if not done:
			break
	# leftover water: sow other plant cards on empty soil, front row first
	guard = 0
	while guard < 10:
		guard += 1
		var sd: Dictionary = b.side[0]
		var done2 := false
		for i in sd.hand.size():
			var id: String = sd.hand[i]
			if not id.begins_with("sow_"):
				continue
			var ts: Array = b.targets(0, id).filter(func(q): return b.direct(0, id, q) and b.at(0, q).is_empty())
			if ts.is_empty():
				continue
			ts.sort_custom(func(x, y): return x.y < y.y if x.y != y.y else absi(x.x - 2) < absi(y.x - 2))
			if b.play(0, i, ts[0]) != "":
				done2 = true
				break
		if not done2:
			return

## Wide: every plant card on its own empty square, front row first, then the bot plays the spells.
func _wide(b) -> void:
	var guard := 0
	while guard < 10:
		guard += 1
		var sd: Dictionary = b.side[0]
		var done := false
		for i in sd.hand.size():
			var id: String = sd.hand[i]
			if not id.begins_with("sow_") or B.is_flower(id.substr(4)):
				continue
			var ts: Array = b.targets(0, id).filter(func(q): return b.direct(0, id, q) and b.at(0, q).is_empty())
			if ts.is_empty():
				continue
			ts.sort_custom(func(x, y): return x.y < y.y if x.y != y.y else absi(x.x - 2) < absi(y.x - 2))
			if b.play(0, i, ts[0]) != "":
				done = true
				break
		if not done:
			return
