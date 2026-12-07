extends SceneTree
## The Shed's minigames: pure rules (no screen).
const DuelT := preload("res://scripts/duel.gd")
const HB := preload("res://scripts/minigames/headbang.gd")
const Hub := preload("res://scripts/minigames/shed_hub.gd")
var fails := 0
func ok(c: bool, w: String) -> void:
	print(("ok   " if c else "FAIL ") + w)
	if not c:
		fails += 1
func _init() -> void:
	for ty in ["pit", "epic", "grim", "doom"]:
		ok(DuelT.attacks(ty).size() == 8, ty + ": the duel has 8 exchanges")
		var b: Array = HB.make_beats(ty, false)
		var last: float = b[-1].t - b[0].t
		ok(last > 18.0 and last < 20.5, ty + ": headbang lasts about 20 s (%.1f)" % last)
		var gaps_first: float = b[1].t - b[0].t
		var gaps_last: float = b[-1].t - b[-2].t
		if ty != "grim":
			ok(gaps_last < gaps_first, ty + ": the tempo climbs")
		var w: Array = HB.make_beats(ty, true)
		ok(w.filter(func(x): return x.free).size() == w.size() / 8, ty + ": wild frees every 8th beat")
	ok(HB.make_beats("grim", false).filter(func(x): return x.off).size() > 0, "grim slips in off-beats")
	ok(HB.make_beats("pit", false).filter(func(x): return x.off).size() == 0, "pit stays on the beat")
	ok(HB.grade_marks(["perfect", "perfect", "free", "perfect"], 0).grade == 2, "free beats don't count against you")
	ok(HB.grade_marks(["miss", "miss", "hit", "miss"], 0).grade == -1, "mostly misses crack")
	ok(DuelT.grade_marks(["counter", "counter", "stagger", "counter", "counter", "counter", "counter", "counter"], 0).grade == 2, "a stagger counts as a block")
	ok(DuelT.grade_marks(["counter", "counter", "counter", "counter", "counter", "counter", "counter", "counter"], 8).grade == 0, "whiffs cost points")
	ok(Hub.available("thorn_duel") and Hub.available("rehearsal") and Hub.available("headbang"), "the build thread's three games exist")
	ok(Hub.lives_of({"form": "S"}) == 1 and Hub.lives_of({"form": "A"}) == 2 and Hub.lives_of({"form": "BF"}) == 3 and Hub.lives_of({"form": "W"}) == 3, "stage sets lives")
	ok(Hub.window_ms({"scars": 0}) == 100 and Hub.window_ms({"scars": 5}) == 130, "scars widen the window, max 2")
	print("shed_test: %d failures" % fails)
	quit(fails)
