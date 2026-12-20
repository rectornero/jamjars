extends SceneTree
## 20 Dec (Nero): "a God reverted to a 1-space plant as still a God", "a legendary twice in a game".
## Bot vs bot on the upright board and on the sideways shared-row board; counts giants without their
## squares, giants overlapping the other side on the shared row, and Thorns drawn more than once.
const B := preload("res://scripts/battle/battle_rules.gd")

func _init() -> void:
	var n := int(OS.get_environment("N")) if OS.get_environment("N") != "" else 40
	for mode in ["tall", "side"]:
		B.ROWS = 2 if mode == "side" else 3
		B.SHARED = mode == "side"
		var small := 0
		var overlap := 0
		var thorn2 := 0
		var games := 0
		var ex := ""
		for arch in B.ARCHETYPES:
			for rv in B.RIVALS:
				for k in n:
					var b = B.new()
					b.player_arch = arch
					b.setup(500 + k * 13, rv, B.archetype_deck(arch, B.SWAP.keys()))
					games += 1
					var seen := [{}, {}]
					var guard := 0
					while b.phase != "over" and guard < 12:
						guard += 1
						for s in 2:
							for id in b.side[s].hand:
								if str(B.RARITY.get(id, "")) == "thorn":
									seen[s][id] = true
						b.bot_plan(0)
						b.end_planting()
						for s in 2:
							for p in b.plants(s):
								var c: Dictionary = b.at(s, p)
								var st := int(c.stage)
								if st >= 4 and not B.is_flower(c.sp) and not b.SHOWDOWN:
									var want := 2 if st == 4 else 4
									if c.get("foot", []).size() < want:
										small += 1
										if ex == "":
											ex = "%s %s vs %s seed %d side %d %s stage %d foot %s" % [mode, arch, rv, 500 + k * 13, s, c.sp, st, c.get("foot", [])]
								if B.SHARED:
									for q in b.foot(s, p):
										if q.y == 0 and (not b.at(1 - s, q).is_empty() or b.cover_of(1 - s, q).x >= 0):
											overlap += 1
					for s in 2:
						var sp: Array = b.side[s].get("spent", [])
						for id in sp:
							if sp.count(id) > 1:
								thorn2 += 1
								break
		print("%s: %d games, giants short of squares %d, shared-row overlaps %d, a Thorn played twice %d" % [mode, games, small, overlap, thorn2])
		if ex != "":
			print("  e.g. ", ex)
	quit()
