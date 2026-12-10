extends SceneTree
## Card Run simulator: a greedy bot plays whole runs. Args: runs=200 seed=1 bot=greedy|random
## bot=mixed plays greedy 65% of touches and random 35% (a rough stand-in for a new player).
## Prints win rate, weeks held, Fans per week and deaths, so WEEK_TARGET can be tuned.

const RunT := preload("res://scripts/cards/card_rules.gd")

func _init() -> void:
	var args := {"runs": "200", "seed": "1", "bot": "greedy"}
	for a in OS.get_cmdline_user_args():
		var kv := a.split("=")
		if kv.size() == 2:
			args[kv[0]] = kv[1]
	var runs := int(args.runs)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(args.seed)
	var held := [0, 0, 0, 0]
	var week_fans := [[], [], []]
	var deaths := 0
	var t0 := Time.get_ticks_msec()
	for n in runs:
		var r = RunT.new()
		r.setup(int(args.seed) * 100000 + n)
		var guard := 0
		var wf := 0
		while not r.over and guard < 400:
			guard += 1
			match r.phase:
				"touch":
					if args.bot == "random" or (args.bot == "mixed" and rng.randf() < 0.35):
						_random_touch(r, rng)
					else:
						greedy_touch(r)
				"offer":
					r.take(_pick_offer(r, rng))
				"gig":
					week_fans[r.week].append(r.week_fans)
					r.next_week()
		if r.phase == "done":
			week_fans[mini(r.week, 2)].append(r.week_fans)
		held[r.weeks_held] += 1
		deaths += r.deaths
	print("CARDSIM runs=%d bot=%s held0=%d held1=%d held2=%d won=%d (%.0f%%) deaths/run=%.2f ms=%d" % [
		runs, args.bot, held[0], held[1], held[2], held[3], 100.0 * held[3] / runs, float(deaths) / runs, Time.get_ticks_msec() - t0])
	for w in 3:
		var a: Array = week_fans[w]
		a.sort()
		if a.size() > 0:
			print("  week %d fans: n=%d p10=%d median=%d p90=%d target=%d" % [w + 1, a.size(), a[int(a.size() * 0.1)], a[a.size() / 2], a[int(a.size() * 0.9)], RunT.WEEK_TARGET[w]])
	quit()

static func greedy_touch(r) -> void:
	var best := -INF
	var bi := -1
	var bp := Vector2i(-1, -1)
	for i in r.hand.size():
		var id: String = r.hand[i]
		if RunT.card(id).get("target", "none") == "none":
			var s: float = r.score_play(i) + 3.0   # an Encore is a free touch
			if s > best:
				best = s; bi = i; bp = Vector2i(-1, -1)
			continue
		for p in r.targets(id):
			var s: float = r.score_play(i, p)
			if s > best:
				best = s; bi = i; bp = p
	if bi < 0:
		r.pass_touch()
	else:
		r.play(bi, bp)

func _random_touch(r, rng: RandomNumberGenerator) -> void:
	var opts: Array = []
	for i in r.hand.size():
		if r.playable(r.hand[i]):
			opts.append(i)
	if opts.is_empty():
		r.pass_touch()
		return
	var i: int = opts[rng.randi_range(0, opts.size() - 1)]
	var t: Array = r.targets(r.hand[i])
	r.play(i, t[rng.randi_range(0, t.size() - 1)] if not t.is_empty() else Vector2i(-1, -1))

func _pick_offer(r, rng: RandomNumberGenerator) -> int:
	return rng.randi_range(0, r.offer.size() - 1) if not r.offer.is_empty() else -1
