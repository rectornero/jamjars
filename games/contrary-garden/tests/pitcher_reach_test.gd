extends SceneTree
## Nero 14:33: "Pitcher was targetless for a while, only back row enemies". Count how many ticks a
## pitcher stands idle while fighters are still alive on the rival side.
const B := preload("res://scripts/battle/battle_rules.gd")
func _init() -> void:
	for setup in [["nightshade", "daisy"], ["snowdrop", "fern"], ["thistle", "requiem_orchid"], ["dandelion", "amp_lily"]]:
		for w in ["clear", "fog"]:
			var b = B.new()
			b.setup(11, "vex")
			b.tiles = {}
			b.weather = w
			for s in 2:
				for p in b.plants(s):
					b.put(s, p, {})
			var pc = b._new_plant("pitcher")
			b.put(0, Vector2i(2, 0), pc)
			b.put(1, Vector2i(0, 2), b._new_plant(setup[0]))
			b.put(1, Vector2i(4, 2), b._new_plant(setup[1]))
			b.fight()
			var hits := 0
			var last := 0
			var ticks := 0
			for e in b.log:
				ticks = maxi(ticks, int(e.get("t", 0)))
				if e.get("from", -1) == pc.uid and e.kind in ["hit", "ult_hit", "snap", "ult"]:
					hits += 1
					last = int(e.t)
			print(setup, " ", w, " pitcher acts=", hits, " last=", last, " fight ticks=", b.last_round.ticks, " winner=", b.last_round.winner)
	quit()
