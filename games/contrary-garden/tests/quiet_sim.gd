extends SceneTree
## Quiet Plot pacing: a casual bot visits 3 times a day for 10 minutes over two weeks. While there it
## sows empty squares (flowers next to flowers, plants next to their own type), hears songs, collects
## requests and extends the plot. Prints progress per day, and checks no plant ever vanished on its own.
const QR := preload("res://scripts/quiet/quiet_rules.gd")
const D := preload("res://scripts/data.gd")
var fails := 0
func _initialize() -> void:
	for seed in [1, 2, 3]:
		_run(seed)
	print("quiet_sim: %d failure(s)" % fails)
	quit()
func _run(seed: int) -> void:
	var R = QR.new()
	R.rng.seed = seed
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var mulch := 0
	var earned := 0
	for day in 14:
		for visit in 3:
			# away 8 hours
			var before := _count(R)
			R.tick(8 * 3600.0 - 600.0, false)
			if _count(R) < before:
				fails += 1
				print("FAIL: plants vanished while away")
			R.events.clear()
			# a 10 minute visit
			for t in range(0, 600, 30):
				R.tick(30.0, true)
				if t % 60 == 0:
					var s: Dictionary = R.pick_song()
					if not s.is_empty():
						R.heard(s)
						mulch += s.pay
						earned += s.pay
				R.events.clear()
			for q in R.requests.duplicate():
				if q.done:
					var p: int = R.collect(q.id)
					mulch += p
					earned += p
			var c: int = R.next_cost()
			if c > 0 and mulch >= c + 10:
				R.extend(mulch)
				mulch -= c
			_sow(R, rng)
		if day in [0, 2, 6, 13]:
			print("seed %d day %d: tier %d, band book %d/295, achievements %d/14, hybrids %d, songs %d, Mulch earned %d, finals %s" % [seed, day + 1, R.tier, R.found_bands.size(), R.achieved.size(), R.stats.hybrids, R.stats.songs, earned, str(R.stats.finals)])
func _count(R) -> int:
	var n := 0
	for q in R.squares():
		if not R.plant(q).is_empty():
			n += 1
	return n
func _sow(R, rng: RandomNumberGenerator) -> void:
	var seeds: Array = D.SPECIES_ORDER.duplicate()
	for q in R.squares():
		if not R.can_sow(q):
			continue
		# copy a neighbour's kind half the time (bands), otherwise something random
		var pick: String = seeds[rng.randi() % seeds.size()]
		if rng.randf() < 0.5:
			for d in QR.N4:
				var nb: Dictionary = R.plant(q + d)
				if not nb.is_empty():
					pick = nb.species if not QR.is_flower(nb) else D.FLOWERS[rng.randi() % D.FLOWERS.size()]
		if not R.pouch.is_empty() and rng.randf() < 0.3:
			pick = R.pouch.keys()[0]
		R.sow(q, pick)
