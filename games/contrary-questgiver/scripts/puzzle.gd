extends RefCounted
## Rules of the Errand Desk. Pure functions: tests/puzzle_test.gd and tests/sim.gd use them headless.
## A match is right when the adventurer has every talent the request needs and is not scared of its place.
## Every generated day has exactly one way to match everybody right.

const D := preload("res://scripts/data.gd")


static func adv(id: String) -> Dictionary:
	for a in D.ADVENTURERS:
		if a.id == id:
			return a
	return {}


static func req(id: String) -> Dictionary:
	for r in D.REQUESTS:
		if r.id == id:
			return r
	return {}


static func fits(a: Dictionary, r: Dictionary) -> bool:
	if r.place != "" and r.place == a.fear:
		return false
	if r.get("avoid", "") != "" and a.talents.has(r.avoid):
		return false
	for n in r.needs:
		if not a.talents.has(n):
			return false
	return true


## "right", "fear" or "missing:<talent>".
static func grade(a: Dictionary, r: Dictionary) -> String:
	if r.place != "" and r.place == a.fear:
		return "fear"
	if r.get("avoid", "") != "" and a.talents.has(r.avoid):
		return "avoid:" + r.avoid
	for n in r.needs:
		if not a.talents.has(n):
			return "missing:" + n
	return "right"


static func _perms(items: Array) -> Array:
	if items.size() <= 1:
		return [items.duplicate()]
	var out: Array = []
	for i in items.size():
		var rest := items.duplicate()
		var x = rest.pop_at(i)
		for p in _perms(rest):
			p.push_front(x)
			out.append(p)
	return out


## Full matchings where every pair is right (reqs[i] goes to result[i]). Stops after `limit`.
static func solutions(advs: Array, reqs: Array, limit := 99) -> Array:
	var out: Array = []
	_bt(advs, reqs, 0, [], {}, out, limit)
	return out


static func _bt(advs: Array, reqs: Array, i: int, cur: Array, used: Dictionary, out: Array, limit: int) -> void:
	if out.size() >= limit:
		return
	if i == reqs.size():
		out.append(cur.duplicate())
		return
	var r := req(reqs[i])
	for a in advs:
		if used.has(a) or not fits(adv(a), r):
			continue
		used[a] = true
		cur.append(a)
		_bt(advs, reqs, i + 1, cur, used, out, limit)
		cur.pop_back()
		used.erase(a)


static func fit_pairs(advs: Array, reqs: Array) -> int:
	var c := 0
	for a in advs:
		for r in reqs:
			if fits(adv(a), req(r)):
				c += 1
	return c


## A day: {advs, reqs, hidden {adv_id: [fact]}, solution {req_id: adv_id}, seed}.
static func generate(seed_value: int, n: int, hidden_per: int, exclude: Dictionary = {}, plain := false) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var all_a: Array = D.ADVENTURERS.map(func(a): return a.id)
	var all_r: Array = D.REQUESTS.filter(func(r): return not exclude.has(r.id) and not (plain and r.get("avoid", "") != "")).map(func(r): return r.id)
	var best := {}
	for attempt in 4000:
		var aa := _pick(rng, all_a, n)
		var rr := _pick(rng, all_r, n)
		if not _distinct_givers(rr):
			continue
		var sols := solutions(aa, rr, 2)
		if sols.size() != 1:
			continue
		var fp := fit_pairs(aa, rr)
		# Decoys: at least a couple of tempting wrong pairs, so it is a puzzle and not a lookup.
		if fp < n + maxi(1, n - 2):
			continue
		# From four requests up, taking the first adventurer who fits, in order, must not solve the day.
		if n >= 4 and greedy_rights(aa, rr) == n:
			continue
		best = {"advs": aa, "reqs": rr, "solution": {}, "seed": seed_value, "hidden": {}}
		for i in rr.size():
			best.solution[rr[i]] = sols[0][i]
		break
	if best.is_empty():
		if not exclude.is_empty():
			return generate(seed_value, n, hidden_per, {}, plain)
		return generate(seed_value + 1, n, hidden_per, {}, plain)
	for a in best.advs:
		var ad := adv(a)
		var facts: Array = []
		for k in ad.chat:
			facts.append("fear" if k == ad.fear else k)
		var hid: Array = []
		for k in hidden_per:
			var f = facts[rng.randi() % facts.size()]
			facts.erase(f)
			hid.append(f)
		best.hidden[a] = hid
	return best


## Rights scored by a player who gives each request, in order, the first free adventurer who fits.
static func greedy_rights(advs: Array, reqs: Array) -> int:
	var used := {}
	var rights := 0
	for rid in reqs:
		var r := req(rid)
		for aid in advs:
			if not used.has(aid) and fits(adv(aid), r):
				used[aid] = true
				rights += 1
				break
	return rights


static func _pick(rng: RandomNumberGenerator, from: Array, n: int) -> Array:
	var pool := from.duplicate()
	var out: Array = []
	for i in n:
		out.append(pool.pop_at(rng.randi() % pool.size()))
	return out


static func _distinct_givers(rr: Array) -> bool:
	var seen := {}
	for r in rr:
		var g: String = req(r).giver
		if seen.has(g):
			return false
		seen[g] = true
	return true


static var _campaign: Array = []


## Ledger days are made in order, each avoiding requests already used (when a unique day still exists),
## so fourteen days show as many different requests as possible. Days 1-2 have no crossed-out requests.
static func campaign_day(i: int) -> Dictionary:
	while _campaign.size() <= i:
		var k := _campaign.size()
		var used := {}
		for d in _campaign:
			for r in d.reqs:
				used[r] = true
		var spec: Array = D.DAYS[k]
		_campaign.append(generate(1009 + k * 7919, spec[0], spec[1], used, k < 2))
	return _campaign[i].duplicate(true)


static func free_day(n: int, seed_value: int) -> Dictionary:
	return generate(seed_value, n, 1)


## The request text with talents and place filled in; talents wrapped in [u] for the board.
static func request_text(r: Dictionary, bb := true) -> String:
	var t: String = r.text
	for k in D.TALENTS:
		var w: String = D.TALENTS[k][0]
		t = t.replace("{" + k + "}", ("[u]%s[/u]" % w) if bb else w)
		t = t.replace("{!" + k + "}", ("[color=#9e2a3a][s]%s[/s][/color]" % w) if bb else w)
	var p: String = D.PLACES[r.place][0] if r.place != "" else "somewhere calm"
	t = t.replace("{place}", ("[i]%s[/i]" % p) if bb else p)
	return t


## The evening letter for one pair.
static func outcome(a: Dictionary, r: Dictionary, salt: int) -> String:
	var g := grade(a, r)
	var name: String = a.name
	if g == "right":
		return r.thanks
	var v = null
	if g == "fear":
		v = D.FEAR_MISHAP[a.fear]
	elif g.begins_with("avoid:"):
		v = D.AVOID.get(g.substr(6), D.AVOID["brave"])
	else:
		v = D.MISSING[g.substr(8)]
	# some letters have two versions; pick one by the adventurer and request, so a replay reads the same
	var line: String = v[absi(hash(a.id + r.id)) % v.size()] if v is Array else v
	line = line.replace("{a}", name).replace("{g}", r.giver)
	return line + " " + D.MISMATCH_END[salt % D.MISMATCH_END.size()].replace("{g}", r.giver)


## Thank-you notes for a finished day: 3 per right match, 1 per other, +3 when every match is right.
static func notes_for(rights: int, total: int) -> int:
	return rights * 3 + (total - rights) + (3 if rights == total else 0)


static func verdict(rights: int, total: int) -> String:
	if rights == total:
		return "KINDLY MATCHED"
	if rights * 2 >= total:
		return "MOSTLY MATCHED"
	return "MUDDLED (but everyone got tea)"
