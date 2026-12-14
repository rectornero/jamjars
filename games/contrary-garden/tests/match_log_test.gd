extends SceneTree
## Nero 15:14: every match saves its log by itself; Export joins them all.
const B := preload("res://scripts/battle/battle_rules.gd")
const L := preload("res://scripts/battle/match_logs.gd")
func _init() -> void:
	var fails := 0
	for k in 2:
		var b = B.new()
		b.setup(40 + k, "vex", B.archetype_deck("doom", B.SWAP.keys()))
		while b.phase != "over":
			b.bot_plan(0)
			b.end_planting()
		L.save("test_%d" % k, b.match_log("test"))
	var txt: String = L.all_text()
	if L.count() < 2 or txt.count("===== test_") < 2 or not ("RESULT" in txt) or not ("FIGHT" in txt):
		fails += 1
		print("FAIL export text")
	print("match_log_test: %d failures (%d logs, %d chars)" % [fails, L.count(), txt.length()])
	quit()
