extends SceneTree
## Shout-Off rules: grading, volume, verse resolution, verdict.
const GardenT := preload("res://scripts/garden.gd")
const ShowT := preload("res://scripts/showdown.gd")
const BotT := preload("res://scripts/bot.gd")
const D := preload("res://scripts/data.gd")
var fails := 0

func ok(cond: bool, what: String) -> void:
	print(("ok   " if cond else "FAIL ") + what)
	if not cond:
		fails += 1

func _init() -> void:
	# grading: perfect presses on every note -> PERFECT
	for ty in ["pit", "epic", "grim", "doom"]:
		var pr: Array = []
		for n in ShowT.note_times(ty):
			pr.append([n[0] + 0.01, n[1] + 0.01])
		var r: Dictionary = ShowT.grade(ty, pr, 0.10)
		ok(r.grade == 2, "%s: on-time presses grade PERFECT (%.2f)" % [ty, r.score])
		ok(ShowT.grade(ty, [], 0.10).grade == -1, "%s: silence cracks" % ty)
		# late by 80 ms: misses a tight window, hits a wide one
		var late: Array = []
		for n in ShowT.note_times(ty):
			late.append([n[0] + 0.08, n[1] + 0.08])
		ok(ShowT.grade(ty, late, 0.06).grade == -1, "%s: 80 ms late cracks in a tight window" % ty)
		ok(ShowT.grade(ty, late, 0.15).grade >= 0, "%s: 80 ms late holds in a wide window" % ty)
	# mashing is punished
	var mash: Array = []
	for i in 80:
		mash.append([i * 0.05, i * 0.05 + 0.02])
	ok(ShowT.grade("pit", mash, 0.15).grade <= 0, "mashing does not reach LOUD")
	# a played year
	var bot = BotT.new()
	var played := 0
	var counts := {}
	for s in 40:
		var g = GardenT.new()
		g.setup(9000 + s, D.SPECIES_ORDER, false)
		while not g.over:
			bot.play_day(g)
		var sh = ShowT.new()
		sh.setup(g)
		ok(sh.theirs.size() == sh.mine.size(), "rival brings as many as you")
		sh.best_matching()
		for i in sh.slots():
			sh.resolve(i, 0)
			if sh.decided():
				break
		counts[sh.verdict()] = counts.get(sh.verdict(), 0) + 1
		played += 1
		if s == 1:
			# the same pairing with a better grade never loses where the worse grade won
			var sh2 = ShowT.new()
			sh2.setup(g)
			var a: Dictionary = sh2.resolve(0, -1)
			sh2.verses.clear()
			var b: Dictionary = sh2.resolve(0, 2)
			ok(b.me == a.me + 3, "timing grade moves Volume by its value")
			ok(not (a.win and not b.win), "a better grade never loses a verse a worse one won")
	ok(played == 40, "40 Shout-Offs resolved")
	print("verdicts: ", counts)
	# rarity
	ok(ShowT.rarity({"form": "W", "graft": "fern"}) == 4, "wild hybrid rarity 4")
	ok(ShowT.window({"calm": 12}) == 0.15 and ShowT.window({"calm": 6}) == 0.10 and ShowT.window({}) == 0.06, "stillness widens the window")
	print("shout_test: %d failures" % fails)
	quit(fails)
