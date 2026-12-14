extends SceneTree
## Rival personalities vs the level targets (balance thread 14 Dec: greedy player wins Easy 68 %,
## Normal 49 %, Hard 35 %). Greedy player = bot_plan(0); every player band vs every rival.
## Run: godot --headless --path . -s tests/rival_ai_sim.gd -- [matches per pair] [off]
const B := preload("res://scripts/battle/battle_rules.gd")
const BANDS := ["doom", "pit", "epic", "grim"]
const RIVALS := ["grimgor", "vex", "kettlebrand", "mildew"]

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var n := int(args[0]) if args.size() > 0 else 50
	B.SHOWDOWN = true
	B.RIVAL_AI = not ("off" in args)
	print("rival AI %s, %d matches per pair" % ["ON" if B.RIVAL_AI else "OFF (plain greedy bot)", n])
	var t0 := Time.get_ticks_msec()
	for lv in 3:
		var tot := [0, 0, 0]
		var line := PackedStringArray()
		for rv in RIVALS:
			var w := [0, 0, 0]
			var gods := 0
			for b in BANDS.size():
				for k in n:
					var R = B.new()
					R.level = lv
					R.player_arch = BANDS[b]
					R.setup(90000 + lv * 100003 + b * 7919 + k * 31 + RIVALS.find(rv) * 1009, rv)
					var guard := 0
					while R.phase == "plant" and guard < 12:
						guard += 1
						R.bot_plan(0)
						R.end_planting()
					w[clampi(R.winner, 0, 2)] += 1
					if R.overgod == 1:
						gods += 1
			var m: int = w[0] + w[1] + w[2]
			for i in 3:
				tot[i] += w[i]
			line.append("%s %d/%d (og %d)" % [rv, roundi(100.0 * w[0] / m), roundi(100.0 * w[1] / m), roundi(100.0 * gods / m)])
		var all: int = tot[0] + tot[1] + tot[2]
		print("%s player %.1f%% rival %.1f%% draw %.1f%% | %s" % [["EASY  ", "NORMAL", "HARD  "][lv], 100.0 * tot[0] / all, 100.0 * tot[1] / all, 100.0 * tot[2] / all, " | ".join(line)])
	print("time %d ms" % (Time.get_ticks_msec() - t0))
	quit(0)
