extends SceneTree
## Patches switch: a placing phase before round 1 (Nero 22:52).
const B := preload("res://scripts/battle/battle_rules.gd")
func _init() -> void:
	var fails := 0
	B.SHOWDOWN = false
	B.LONG_GAME = false
	B.PATCHES = true
	B.FIRST_TO_5 = true
	for lv in 3:
		var R = B.new()
		R.level = lv
		R.player_arch = "pit"
		R.setup(77 + lv, "mildew", B.archetype_deck("pit", B.SWAP.keys()))
		if R.phase != "patches":
			fails += 1; print("FAIL phase ", R.phase)
		if R.side[0].hand.size() != 3:
			fails += 1; print("FAIL patch hand ", R.side[0].hand)
		if R.side[1].get("patches", {}).size() != 3:
			fails += 1; print("FAIL rival placed ", R.side[1].get("patches", {}))
		R.play(0, 0, Vector2i(0, 0))
		R.play(0, 0, Vector2i(1, 0))
		if R.side[0].patches.size() != 2:
			fails += 1; print("FAIL placed ", R.side[0].patches)
		R.end_patches()
		if R.phase != "plant" or R.side[0].hand.has("pt_spike_pit") or R.side[0].hand.size() < 5:
			fails += 1; print("FAIL after ", R.phase, R.side[0].hand)
		var g := 0
		while R.phase != "over" and g < 40:
			g += 1
			R.bot_plan(0)
			R.end_planting()
		if B.rounds() != 9 or B.to_win() != 5 or (R.score[0] < 5 and R.score[1] < 5 and R.round_i < 9 and R.overgod < 0):
			fails += 1; print("FAIL five ", R.score, R.round_i)
	B.PATCHES = false
	B.FIRST_TO_5 = false
	print("patch_phase_test: %d failures" % fails)
	quit()
