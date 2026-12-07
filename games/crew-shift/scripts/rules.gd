extends RefCounted
## Crew Shift rules. No drawing, no clock. One night = one turn.
## resolve(placement, night) works out every room's output, the log lines and who ends up tired.
##   placement: {crew_id: room_id}  (room "bunks" or missing = resting)
##   night: {"needs": {room: int}, "twist": String, "tired": {crew_id: bool}}

const D := preload("res://scripts/data.gd")


static func room_of(placement: Dictionary, c: String) -> String:
	return placement.get(c, "bunks")


static func in_room(placement: Dictionary, room: String) -> Array:
	var out: Array = []
	for c in D.CREW_ORDER:
		if room_of(placement, c) == room:
			out.append(c)
	return out


static func can_place(placement: Dictionary, c: String, room: String) -> bool:
	if room == "bunks":
		return true
	var n := 0
	for o in in_room(placement, room):
		if o != c:
			n += 1
	return n < D.CAP


static func needs_for(night: Dictionary) -> Dictionary:
	var needs: Dictionary = night.get("needs", {}).duplicate()
	for r in D.WORK_ROOMS:
		needs[r] = int(needs.get(r, 0))
	match night.get("twist", ""):
		"fog":
			needs["bridge"] += 1
		"calm_sea":
			needs["pumphouse"] = maxi(0, needs["pumphouse"] - 1)
	match night.get("order", ""):
		"lights_out", "pillow_fort":
			needs["bridge"] += 1
		"hot_barley":
			needs["galley"] += 1
		"batten":
			needs["pumphouse"] = maxi(0, needs["pumphouse"] - 1)
			needs["hold"] += 1
		"inspection":
			needs["hold"] += 1
		"double_watch":
			needs["engine"] += 1
	match night.get("twist", ""):
		"souvenirs":
			needs["hold"] += 2
	return needs


## Two orders on offer for a night, the same every time for that night.
static func orders_for(n: int) -> Array:
	var ids: Array = D.ORDER_IDS
	var a: int = (n * 3 + 1) % ids.size()
	var b: int = (n * 3 + 4) % ids.size()
	return [ids[a], ids[b]]


## The full night. Returns:
## {out:{room:int}, need:{room:int}, met:{room:bool}, per:{crew:int}, noise:{room:true},
##  lines:[[speaker, text, kind]], laughs:int, unmet:int, stars:int, tired_next:{crew:bool}}
static func resolve(placement: Dictionary, night: Dictionary) -> Dictionary:
	var need := needs_for(night)
	var twist: String = night.get("twist", "")
	var tired: Dictionary = night.get("tired", {})
	var lines: Array = []
	var laughs := 0
	var per := {}
	var reason := {}  # crew -> short list of why their number moved, for the preview

	if night.get("order", "") == "story_hour" and room_of(placement, "nadir") != "bunks":
		placement = placement.duplicate()
		placement["nadir"] = "bunks"
	# 1. Base output from each person's skill in the room's job.
	for c in D.CREW_ORDER:
		var r := room_of(placement, c)
		if r == "bunks":
			continue
		var job: String = D.ROOM[r].job
		per[c] = int(D.CREW[c].skills.get(job, 1))
		reason[c] = []

	# 2. Noise: where it starts, then one room further.
	var sources := {}
	var mara_r := room_of(placement, "mara")
	var nadir_r := room_of(placement, "nadir")
	if mara_r == "pumphouse":
		sources["pumphouse"] = "Mara kicks the leak"
	if mara_r == "galley":
		sources["galley"] = "Mara's pans"
	if mara_r != "bunks" and mara_r == nadir_r:
		sources[mara_r] = "Mara and Nadir squabble"
	var order: String = night.get("order", "")
	if twist == "thunder":
		sources["bridge"] = "thunder"
	if twist == "fog":
		sources.erase("bridge")
	if order == "sing_along" and not in_room(placement, "galley").is_empty():
		sources["galley"] = "the sing-along"
	if twist == "band":
		sources["galley"] = "the drum"
	var martin_r := room_of(placement, "martin")
	var noise := {}
	for s in sources:
		noise[s] = true
		if s == martin_r and martin_r != "bunks":
			continue
		if order != "lights_out":
			for a in D.ADJ[s]:
				noise[a] = true
	if order == "pillow_fort":
		noise.erase("bunks")

	# 3. Tired people work one worse, unless Matilda is in the room. Aria never tires.
	for c in per:
		if tired.get(c, false) and c != "aria" and order != "hot_barley":
			if "matilda" in in_room(placement, room_of(placement, c)) and c != "matilda":
				_say(lines, night, "matilda_yawn", "matilda", "%s yawns. Matilda looks at %s. The yawn stops." % [D.CREW[c].name, D.CREW[c].name], "joke")
				laughs += 1
			else:
				per[c] -= 1
				reason[c].append("tired -1")

	# 4. Quirks.
	# Nero: naps on watch unless woken.
	if per.has("nero"):
		var nr := room_of(placement, "nero")
		var mates := in_room(placement, nr)
		if "martin" in mates and order != "inspection":
			per["nero"] = 0
			reason["nero"].append("Martin's humming: 0")
			_say(lines, night, "martin_hum", "martin", "Martin hums while he works. Nero is asleep before the second verse.", "joke")
			laughs += 1
		elif order == "inspection":
			per["nero"] = 3 - (1 if (tired.get("nero", false) and not "matilda" in mates and order != "hot_barley") else 0)
			reason["nero"].append("inspection: 3")
			_say(lines, night, "inspection", "nero", "Nero inspects the %s so hard he forgets to nap. He even helps." % D.ROOM[nr].name, "good")
		elif nr == "bridge":
			var woken := ""
			if "matilda" in mates:
				woken = "Matilda stands behind his chair all night"
			elif "laura" in mates:
				woken = "Laura reads his nap count aloud every ten minutes"
			elif noise.has("bridge"):
				woken = "the noise next door won't let him nap"
			elif twist == "meteor":
				woken = "the meteors are too pretty to sleep through"
			if woken != "":
				per["nero"] = 3 - (1 if (tired.get("nero", false) and not "matilda" in mates and order != "hot_barley") else 0)
				reason["nero"].append("awake: 3")
				_say(lines, night, "nero_awake", "nero", "Nero tries to nap, but %s. Annoyed, he spots everything (3)." % woken, "good")
			else:
				per["nero"] = 0
				reason["nero"].append("napping: 0")
				_say(lines, night, "nero_nap", "nero", "Nero 'rests his eyes' on watch. Snoring heard from the Galley.", "joke")
				laughs += 1
	# Laura beside Nero / Nadir.
	if per.has("laura"):
		var lr := room_of(placement, "laura")
		var lm := in_room(placement, lr)
		if "nero" in lm:
			per["laura"] -= 1
			reason["laura"].append("logging naps -1")
			_say(lines, night, "laura_logs_nero", "laura", "Laura logs Nero's naps instead of her own work. Naps so far: nine.", "joke")
			laughs += 1
		if "nadir" in lm:
			per["laura"] -= 2
			reason["laura"].append("Nadir moves crates -2")
			_say(lines, night, "laura_nadir", "laura", "Nadir tidies the crates Laura just counted. She starts again. Twice.", "joke")
			laughs += 1
		if noise.has(lr) and lr != "bunks":
			_say(lines, night, "laura_loud", "laura", "Laura counts louder than the noise. It works, mostly.", "flavour")
		if twist == "cat" and lr == "hold":
			_say(lines, night, "laura_cat", "laura", "Laura counts the cat. Then counts it again, in case it moved. It did.", "joke")
			laughs += 1
	# Mara.
	if per.has("mara"):
		if mara_r == "pumphouse":
			per["mara"] += 2
			reason["mara"].append("kicks the leak +2")
			_say(lines, night, "mara_kick", "mara", "Mara kicks the leak. It stops leaking, out of fear. (Loud.)", "joke")
			laughs += 1
		if mara_r == "galley":
			_say(lines, night, "mara_pans", "mara", "Mara cooks the way she fights: with every pan at once. (Loud.)", "flavour")
	if per.has("mara") and per.has("nadir"):
		if mara_r == nadir_r:
			per["mara"] -= 1
			per["nadir"] -= 1
			reason["mara"].append("squabble -1")
			reason["nadir"].append("squabble -1")
			_say(lines, night, "squabble", "nadir", "Mara and Nadir argue about whose turn it was. Nobody remembers the job. (Loud.)", "joke")
			laughs += 1
		elif nadir_r in D.ADJ[mara_r]:
			per["mara"] += 1
			per["nadir"] += 1
			reason["mara"].append("cheered on +1")
			reason["nadir"].append("cheered on +1")
			_say(lines, night, "cheer", "mara", "Mara and Nadir shout encouragement through the wall. Family.", "good")
	# Charlotte.
	if per.has("charlotte"):
		var cr := room_of(placement, "charlotte")
		if in_room(placement, cr).size() == 1:
			per["charlotte"] -= 1
			reason["charlotte"].append("alone, dozes -1")
			_say(lines, night, "charlotte_alone", "charlotte", "Charlotte, alone, sits down 'for one second'. It's a long second.", "joke")
			laughs += 1
	# The Leech drains everyone in the Engine room except Charlotte, and wakes to noise.
	var eng := in_room(placement, "engine")
	for c in eng:
		if c != "charlotte":
			per[c] -= 1
			reason[c].append("Leech drain -1")
	if not eng.is_empty() and eng.any(func(x): return x != "charlotte"):
		_say(lines, night, "leech_drain", "nadir", "The Leech sips everyone's energy in the Engine room. Rude.", "flavour")
	if noise.has("engine"):
		if "charlotte" in eng:
			_say(lines, night, "leech_copies", "charlotte", "Noise reaches the Leech. It opens one eye, sees Charlotte snoring, and copies her.", "joke")
			laughs += 1
		elif need["engine"] > 0 or not eng.is_empty():
			need["engine"] += 2
			_say(lines, night, "leech_wakes", "nadir", "The noise wakes the Leech. Keeping it asleep now takes 2 more.", "bad")
	if per.has("wilhelm") and noise.has(room_of(placement, "wilhelm")):
		per["wilhelm"] -= 1
		reason["wilhelm"].append("grumbling at the noise -1")
		_say(lines, night, "wilhelm_grumble", "wilhelm", "Wilhelm grumbles about the noise. In his day, ships were silent. (They weren't.)", "joke")
		laughs += 1
	if per.has("martin") and sources.has(martin_r):
		_say(lines, night, "martin_calm", "martin", "Martin asks for indoor voices. The noise stays in the %s." % D.ROOM[martin_r].name, "good")
	if twist == "meteor":
		for c in in_room(placement, "bridge"):
			if c != "nero":
				per[c] += 1
				reason[c].append("meteors +1")
		if not in_room(placement, "bridge").is_empty():
			_say(lines, night, "meteor_bridge", "aria", "Meteors streak past the Bridge windows. Nobody on watch blinks all night.", "good")
	if twist == "souvenirs" and room_of(placement, "laura") == "hold":
		per["laura"] += 1
		reason["laura"].append("souvenirs +1")
		_say(lines, night, "souvenir_laura", "laura", "Laura counts the souvenirs. Forty-one. She buys nothing so it can be forty.", "joke")
		laughs += 1
	if order == "double_watch" and in_room(placement, "bridge").size() == 2:
		for c in in_room(placement, "bridge"):
			per[c] += 1
			reason[c].append("double watch +1")
	# Aria's lantern.
	if per.has("aria"):
		var ar := room_of(placement, "aria")
		var helped: Array = []
		for c in in_room(placement, ar):
			if c != "aria":
				per[c] += 1
				reason[c].append("Aria's lantern +1")
				helped.append(D.CREW[c].name)
		if not helped.is_empty():
			_say(lines, night, "aria_lantern", "aria", "Aria hangs her lantern up. %s works better in the light." % " and ".join(helped), "good")
	if order == "sing_along":
		for c in in_room(placement, "galley"):
			per[c] += 1
			reason[c].append("sing-along +1")
		if not in_room(placement, "galley").is_empty():
			_say(lines, night, "sing_along", "mara", "The Galley sings while it works. Badly, loudly, happily.", "joke")
			laughs += 1
	# The cat.
	if twist == "cat":
		for c in in_room(placement, "hold"):
			per[c] += 1
			reason[c].append("the cat +1")
		if not in_room(placement, "hold").is_empty():
			_say(lines, night, "cat_hold", "", "The stowaway cat supervises the Hold. Everyone there tries harder.", "good")

	for c in per:
		per[c] = maxi(0, per[c])

	# 5. Totals, then Laura rounds, then Zephir rewinds.
	var out := {}
	for r in D.WORK_ROOMS:
		var t := 0
		for c in in_room(placement, r):
			t += per[c]
		out[r] = t
	if per.has("laura"):
		var lr2 := room_of(placement, "laura")
		if out[lr2] % 2 == 1:
			out[lr2] += 1
			per["laura"] += 1
			reason["laura"].append("rounds up +1")
			_say(lines, night, "laura_round", "laura", "Laura rounds the %s up to %d. Logged, of course." % [D.ROOM[lr2].name, out[lr2]], "joke")
			laughs += 1
	if per.has("zephir"):
		var zr := room_of(placement, "zephir")
		var near: Array = [zr] + D.ADJ[zr]
		for r in D.WORK_ROOMS:
			if r in near and need[r] > 0 and out[r] == need[r] - 1:
				out[r] += 1
				reason["zephir"].append("rewinds the %s +1" % D.ROOM[r].name)
				_say(lines, night, "zephir_rewind", "zephir", "Zephir rewinds a minute in the %s. Second try works." % D.ROOM[r].name, "good")
				break

	# 6. Jobs met?
	var met := {}
	var unmet := 0
	for r in D.WORK_ROOMS:
		met[r] = out[r] >= need[r]
		if not met[r]:
			unmet += 1
			_say(lines, night, "missed", "", "%s: %d of %d. Left over for tomorrow." % [D.ROOM[r].name, out[r], need[r]], "bad")
	var stars := 3 if unmet == 0 else (2 if unmet == 1 else 1)

	# A crew member's wish for the night (bonus Chits only, never a star).
	var wish: Dictionary = night.get("wish", {})
	var wish_met := false
	if not wish.is_empty():
		wish_met = room_of(placement, wish.crew) == wish.room
		if wish_met:
			_say(lines, night, "wish", wish.crew, wish.thanks, "good")

	# 7. Who wakes up tired? Anyone who worked, and anyone in the Bunks if noise got in (not Charlotte).
	var tired_next := {}
	for c in D.CREW_ORDER:
		var r := room_of(placement, c)
		var t := r != "bunks"
		if r == "bunks" and noise.has("bunks") and c != "charlotte" and c != "wilhelm" and night.get("order", "") != "story_hour":
			t = true
		if c == "aria":
			t = false
		tired_next[c] = t
	if noise.has("bunks"):
		var restless: Array = []
		for c in in_room(placement, "bunks"):
			if c != "charlotte" and c != "aria" and c != "wilhelm" and night.get("order", "") != "story_hour":
				restless.append(D.CREW[c].name)
		if not restless.is_empty():
			_say(lines, night, "bunks_noise", "", "Noise in the Bunks: %s sleep badly and wake up tired." % ", ".join(restless), "bad")
		if "charlotte" in in_room(placement, "bunks"):
			_say(lines, night, "charlotte_sleeps", "charlotte", "Charlotte sleeps through all of it.", "joke")
			laughs += 1

	if night.get("order", "") == "story_hour":
		_say(lines, night, "story_hour", "nadir", "Nadir reads to the Bunks. Everyone there sleeps like a book left open.", "good")
	return {"out": out, "need": need, "met": met, "per": per, "reason": reason, "noise": noise, "sources": sources,
		"lines": lines, "laughs": laughs, "unmet": unmet, "stars": stars, "tired_next": tired_next, "wish_met": wish_met}


## Adds a log line [speaker, text, kind, id]. Some lines have variants (data.gd VARIANTS), picked by night number.
static func _say(lines: Array, night: Dictionary, id: String, spk: String, text: String, kind: String) -> void:
	var pick := text
	if D.VARIANTS.has(id):
		var pool: Array = [text] + D.VARIANTS[id]
		pick = pool[absi(hash([id, int(night.get("n", 0))])) % pool.size()]
	lines.append([spk, pick, kind, id])


## Leftovers: every job missed adds 1 to that room's need next night.
static func carry(next_needs: Dictionary, result: Dictionary) -> Dictionary:
	var n := next_needs.duplicate()
	for r in D.WORK_ROOMS:
		if not result.met[r]:
			n[r] = int(n.get(r, 0)) + 1
	return n


static func chits_for(result: Dictionary) -> int:
	return D.CHIT_BASE + D.CHIT_PER_STAR * int(result.stars) + mini(4, int(result.laughs)) + (3 if result.get("wish_met", false) else 0)


## Free Shift: a random night from a seed. Total need 10..14, one twist in three.
static func free_night(seed_v: int, index: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([seed_v, index])
	var needs := {}
	for r in D.WORK_ROOMS:
		needs[r] = 0
	var total := rng.randi_range(10, 14)
	for i in total:
		var r: String = D.WORK_ROOMS[rng.randi() % D.WORK_ROOMS.size()]
		if needs[r] < 4:
			needs[r] += 1
	var twists := ["", "", "", "thunder", "cat", "fog", "calm_sea", "band", "meteor", "souvenirs"]
	var tw: String = twists[rng.randi() % twists.size()]
	var titles := ["Open water", "Night shift", "Long haul", "Quiet stretch", "Busy evening", "Wind from the east", "Moonless", "Star-bright"]
	var wish: Dictionary = D.FREE_WISHES[rng.randi() % D.FREE_WISHES.size()]
	return {"title": titles[rng.randi() % titles.size()], "needs": needs, "twist": tw, "intro": "", "wish": wish, "n": index}


## Bot: hill-climbs a placement (used by the sim and by the "Ask Laura" hint).
static func best_placement(night: Dictionary, tries := 400, seed_v := 1) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_v
	var best := {}
	var best_s := -INF
	var rooms: Array = D.ROOMS
	for t in tries:
		var p := {}
		for c in D.CREW_ORDER:
			var r: String = rooms[rng.randi() % rooms.size()]
			if can_place(p, c, r):
				p[c] = r
		# local search
		var cur_s := score(p, night)
		var improved := true
		var steps := 0
		while improved and steps < 30:
			improved = false
			steps += 1
			for c in D.CREW_ORDER:
				for r in rooms:
					if r == room_of(p, c) or not can_place(p, c, r):
						continue
					var q := p.duplicate()
					q[c] = r
					var s := score(q, night)
					if s > cur_s:
						p = q
						cur_s = s
						improved = true
		if cur_s > best_s:
			best_s = cur_s
			best = p
	return best


## Bot's value: stars first, then fewest tired tomorrow, then surplus.
static func score(p: Dictionary, night: Dictionary) -> float:
	var res := resolve(p, night)
	var s := float(res.stars) * 100.0
	var short := 0
	for r in D.WORK_ROOMS:
		short += maxi(0, res.need[r] - res.out[r])
	s -= short * 10.0
	for c in res.tired_next:
		if res.tired_next[c]:
			s -= 3.0
	s += res.laughs * 0.5
	if res.wish_met:
		s += 4.0
	return s
