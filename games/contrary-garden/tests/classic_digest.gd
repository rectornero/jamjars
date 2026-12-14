extends SceneTree
## Classic Card Run, bot vs bot, 160 fixed seeds: a digest per match, so two builds can be compared
## (14 Dec: identical to 0.17.12 after the lane clash was turned off; WINS 76/160).
const B := preload("res://scripts/battle/battle_rules.gd")
func _init() -> void:
	B.SHOWDOWN = false
	B.LONG_GAME = false
	var bands := ["doom", "pit", "epic", "grim"]
	var rivals := ["grimgor", "vex", "kettlebrand", "mildew"]
	var all := PackedStringArray()
	var wins := 0
	for sd in 160:
		var R = B.new()
		R.level = sd % 3
		R.player_arch = bands[sd % 4]
		R.setup(7000 + sd, rivals[(sd / 4) % 4], B.archetype_deck(bands[sd % 4], B.SWAP.keys()))
		var g := 0
		while R.phase != "over" and g < 40:
			g += 1
			R.bot_plan(0)
			R.end_planting()
		if R.winner == 0:
			wins += 1
		var txt: String = R.match_log("x")
		all.append("%d %d %s %s" % [sd, R.winner, str(R.score), str(txt.hash())])
	print("\n".join(all))
	print("WINS %d/160" % wins)
	quit()
