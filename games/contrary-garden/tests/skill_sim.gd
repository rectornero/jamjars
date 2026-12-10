extends SceneTree
## How much each archetype depends on skill: the player seat plays greedy (bot), or
## naive (random affordable card, random legal square, burying only when nothing else fits).
const B := preload("res://scripts/battle/battle_rules.gd")

var dead := {}
var seen := {}

func _naive(b, rng: RandomNumberGenerator) -> void:
	for id in b.side[0].hand:
		seen[id] = seen.get(id, 0) + 1
		var ok := false
		for p in b.targets(0, id):
			if b.direct(0, id, p):
				ok = true
		if not ok:
			dead[id] = dead.get(id, 0) + 1
	var guard := 0
	while guard < 30:
		guard += 1
		var opts: Array = []
		var bury: Array = []
		var sd: Dictionary = b.side[0]
		for i in sd.hand.size():
			var id: String = sd.hand[i]
			if B.cost(id) > sd.water:
				continue
			for p in b.targets(0, id):
				if b.direct(0, id, p):
					opts.append([i, p])
				else:
					bury.append([i, p])
		var pool: Array = opts if not opts.is_empty() else bury
		if pool.is_empty():
			return
		var pick: Array = pool[rng.randi() % pool.size()]
		b.play(0, pick[0], pick[1])

func _init() -> void:
	var n := 100
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var pit_deck: Array = []
	for a in OS.get_cmdline_user_args():
		if a.begins_with("fuse_min="):
			B.FUSE_MIN = int(a.substr(9))
		if a == "fuse_banner":
			B.FUSE_BANNER = true
		if a.begins_with("pit="):
			pit_deck = Array(a.substr(4).split(","))
	for arch in B.ARCHETYPES:
		var line := "%-6s" % arch
		for pol in ["greedy", "naive"]:
			var w := 0
			var tot := 0
			for rv in B.RIVALS:
				for k in n:
					var b = B.new()
					b.player_arch = arch
					b.setup(1000 + k * 7, rv, pit_deck if arch == "pit" and not pit_deck.is_empty() else B.archetype_deck(arch, ["pitcher", "dandelion"]))
					var guard := 0
					while b.phase != "over" and guard < 10:
						guard += 1
						if pol == "greedy":
							b.bot_plan(0)
						else:
							_naive(b, rng)
						b.end_planting()
					if b.winner == 0:
						w += 1
					tot += 1
			line += "  %s %3d%%" % [pol, w * 100 / tot]
		print(line)
	for id in seen:
		if dead.get(id, 0) * 5 > seen[id]:
			print("  dead in hand (no real target) %-16s %3d%%" % [id, dead.get(id, 0) * 100 / seen[id]])
	quit()
