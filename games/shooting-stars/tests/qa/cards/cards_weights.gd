extends SceneTree
const D := preload("res://scripts/data.gd")
const C := preload("res://scripts/cards.gd")
func _initialize() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 42
	var builds := [["contrary", "nero", []], ["parcel", "charlotte", ["nap_cushion"]], ["rateup", "laura", ["gold_contract", "pocket_star"]], ["duet", "lucene", ["spare_match"]]]
	for b in builds:
		var ship = D.SHIPS[b[0]]
		var wk: String = ship.weapon.kind
		var fac: String = ship.faction
		var cat_first := {}; var cat_n := {}
		var any_cnt := {}
		var N := 60000
		var first := {}
		var appear := {}
		for i in N:
			var o = C.offer({}, wk, fac, b[1], b[2], rng)
			first[o[0]] = first.get(o[0], 0) + 1
			for x in o: appear[x] = appear.get(x, 0) + 1
		var cats := {"any": [], "wpn": [], "fac": [], "pilot": [], "gear": []}
		var offtags := 0
		for id in C.CARDS:
			var tag: String = C.CARDS[id].tag
			var cat := "any" if tag == "any" else tag.split(":")[0]
			var match_: bool = tag == "any" or tag == "wpn:" + wk or tag == "fac:" + fac or tag == "pilot:" + b[1] or (tag.begins_with("gear:") and b[2].has(tag.substr(5)))
			if match_: cats[cat].append(float(first.get(id, 0)) / N)
			elif first.get(id, 0) > 0 or appear.get(id, 0) > 0: offtags += 1
		var anyavg: float = 0.0
		for v in cats.any: anyavg += v
		anyavg /= cats.any.size()
		var line := "%s/%s/%s wpn=%s fac=%s: " % [b[0], b[1], b[2], wk, fac]
		for c in cats:
			if cats[c].is_empty(): continue
			var avg := 0.0
			for v in cats[c]: avg += v
			avg /= cats[c].size()
			line += "%s n=%d first-slot ratio x%.2f; " % [c, cats[c].size(), avg / anyavg]
		print(line, " off-build cards ever offered: ", offtags, " knock_off offered with empty hand: ", appear.get("knock_off", 0))
	# caps: offer never returns a maxed card
	var have := {}
	for id in C.CARDS: have[id] = C.CARDS[id].max
	have.erase("hot_barrels"); have["hot_barrels"] = 3
	var o = C.offer(have, "straight", "contrary", "nero", [], rng)
	print("all maxed but hot_barrels(3/4): offer=", o)
	have["hot_barrels"] = 4
	print("all maxed: offer=", C.offer(have, "straight", "contrary", "nero", [], rng))
	quit()
