extends SceneTree
## Bot plays Our Place: godot --headless --path . -s tests/place_sim.gd
## Reports evenings until every crew member has visited Our Place, warmth per talk and Barley per evening.

const State := preload("res://scripts/place/state.gd")
const Data := preload("res://scripts/place/data.gd")

func _initialize() -> void:
	for mode in ["random", "attentive"]:
		var evs := []
		var barley := []
		for run in 200:
			var rng := RandomNumberGenerator.new(); rng.seed = run + 1
			var st = State.new()
			var b_total := 0
			while not st.all_finales() and st.evening < 200:
				var order: Array = Data.CREW_ORDER.duplicate()
				# sit with whoever has a story ready first, else whoever is furthest behind
				order.sort_custom(func(a, b): return _prio(st, a) > _prio(st, b))
				for id in order.slice(0, 3):
					st.sit(id)
					var kind: String = st.next_kind(id)
					var style: String = Data.LISTEN_ORDER[rng.randi() % 4]
					if mode == "attentive":
						style = _best(Data.CREW[id].listen)
					if kind == "story":
						st.listen(id, style)
						var q: String = Data.TALKS[id][st.talks_done[id]].ask
						st.answer(id, q, _ans(rng, mode, id, q))
						st.finish_story(id)
					elif kind == "finale":
						st.finish_finale(id)
					else:
						var q2: String = st.pick_question(id)
						st.answer(id, q2, _ans(rng, mode, id, q2))
						st.add_warmth(id, Data.SMALL_TALK_WARMTH)
				b_total += st.end_evening()
			evs.append(st.evening - 1)
			barley.append(float(b_total) / maxf(1, st.evening - 1))
		evs.sort()
		print("%s: evenings to finish all eight  median %d  min %d  max %d ; Barley per evening %.1f ; pulls per evening %.2f" % [
			mode, evs[evs.size() / 2], evs[0], evs[-1], _avg(barley), _avg(barley) / 10.0])
	quit()


func _prio(st, id: String) -> int:
	var k: String = st.next_kind(id)
	if k == "finale": return 100
	if k == "story": return 50 - st.talks_done[id]
	if st.talks_done[id] >= 5: return -100
	return -st.warmth_to_next(id)


func _best(d: Dictionary) -> String:
	var best := ""
	for k in d:
		if best == "" or d[k] > d[best]: best = k
	return best


func _ans(rng: RandomNumberGenerator, mode: String, id: String, q: String) -> int:
	if mode == "random":
		return rng.randi() % 4
	var tags: Array = Data.QUESTIONS[q].a.map(func(a): return a[0])
	return tags.find(_best(Data.CREW[id].taste))


func _avg(a: Array) -> float:
	var s := 0.0
	for x in a: s += x
	return s / a.size()
