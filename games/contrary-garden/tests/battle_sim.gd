extends SceneTree
## Bot vs bot balance: every archetype (as a greedy player) against every rival.
const B := preload("res://scripts/battle/battle_rules.gd")

func _init() -> void:
	var n := 120
	var tot_god := 0
	var doom_god := 0
	var tot_games := 0
	for arch in B.ARCHETYPES:
		var maxst := 0
		var line := "%-6s" % arch
		for rv in B.RIVALS:
			var w := 0
			var rounds := 0
			var ticks := 0
			var fights := 0
			for k in n:
				var b = B.new()
				b.setup(1000 + k * 7, rv, B.archetype_deck(arch, ["pitcher", "dandelion"]))
				var guard := 0
				while b.phase != "over" and guard < 10:
					guard += 1
					b.bot_plan(0)
					b.end_planting()
					ticks += int(b.last_round.ticks)
					fights += 1
				if b.winner == 0:
					w += 1
				for p in b.plants(0):
					maxst = maxi(maxst, b.at(0, p).stage)
				if b.overgod == 0 and arch == "doom":
					doom_god += 1
				if b.overgod >= 0:
					tot_god += 1
				rounds += b.round_i + 1
				tot_games += 1
			line += "  vs %-11s %3d%% (r %.1f, t %.0f)" % [rv, w * 100 / n, float(rounds) / n, float(ticks) / max(fights, 1)]
		print(line, "  max stage ", maxst)
	print("overgod wins: %d of %d; by a Doom player: %d of 480" % [tot_god, tot_games, doom_god])
	quit()
