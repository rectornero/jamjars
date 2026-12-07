extends SceneTree
const DuelT := preload("res://scripts/duel.gd")
var fails := 0
func ok(c: bool, w: String) -> void:
	print(("ok   " if c else "FAIL ") + w)
	if not c:
		fails += 1
func _init() -> void:
	for ty in ["pit", "epic", "grim", "doom"]:
		var pr: Array = []
		for a in DuelT.attacks(ty):
			pr.append([a.t + 0.01, a.side])
		ok(DuelT.grade(ty, pr, 0.1).grade == 2, ty + ": every block on time is PERFECT")
		var wrong: Array = []
		for a in DuelT.attacks(ty):
			wrong.append([a.t, "low" if a.side == "high" else "high"])
		ok(DuelT.grade(ty, wrong, 0.1).grade == -1, ty + ": wrong side every time cracks")
	var g := DuelT.attacks("grim")
	ok(DuelT.shown_side(g[1], g[1].t - 0.5, "grim") != g[1].side and DuelT.shown_side(g[1], g[1].t - 0.05, "grim") == g[1].side, "grim feints flip on the last half-beat")
	print("duel_test: %d failures" % fails)
	quit(fails)
