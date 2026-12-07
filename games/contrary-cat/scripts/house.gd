extends RefCounted
## Contrary Cat: the rules. One day in the house, turn by turn. No real clock anywhere.
## The cat acts, Wants progress, then Ines acts (routine, chase, investigate, answer a meow).

const D := preload("res://scripts/data.gd")

var s := {}            # all day state (deep-copied for undo)
var week := {}         # persists across days: day, level {want: times done}, smug, results
var events: Array = [] # this step's events for the screen: {type, at?, text?}
var ines_steps: Array = []  # the tiles Ines walked through this step (the screen animates along them)


func _init() -> void:
	new_week()


# ------------------------------------------------------------------ week and day

func new_week() -> void:
	week = {"day": 0, "level": {}, "smug": 0, "results": []}
	start_day()


func start_day() -> void:
	var plan: Dictionary = D.WEEK[week.day]
	s = {
		"turn": 0, "cat": D.CAT_START, "ines": D.INES_BED, "mode": "routine", "target": Vector2i(-1, -1),
		"stops": plan.stops.duplicate(), "stop": 0, "arrived": false, "waypoint": Vector2i(-1, -1), "wait": 0, "stay": 0,
		"wants": plan.wants.duplicate(), "progress": {}, "done": {}, "defiant": {},
		"opened": {}, "swats": {}, "cup": false, "cup_down": false, "plant_down": false,
		"basket": false, "warm_until": -1, "lamps_broken": {}, "door_open_until": -1,
		"meow_ignore_until": -1, "psst_seen": false, "psst_started": false, "door_call": false,
		"scoops": 0, "seen": false, "last_seen": Vector2i(-1, -1), "bubble": "", "log": [], "over": false,
		"meow_at": Vector2i(-1, -1), "goal": Vector2i(-1, -1), "chair_warm_until": -1, "vac_i": 0, "blocked": 0,
	}
	for w in s.wants:
		s.progress[w] = 0
	_say(D.STOPS[s.stops[0]].bubble)
	_log("Day %d. %s" % [week.day + 1, "Ines is waking up."])


func snapshot() -> Dictionary:
	return {"s": s.duplicate(true), "week": week.duplicate(true)}


func restore(snap: Dictionary) -> void:
	s = snap.s.duplicate(true)
	week = snap.week.duplicate(true)


func level(want_id: String) -> int:
	return mini(int(week.level.get(want_id, 0)), D.WANTS[want_id].twists.size())


func twists(want_id: String) -> Array:
	return D.WANTS[want_id].twists.slice(0, level(want_id))


func has_twist(want_id: String, t: String) -> bool:
	return s.wants.has(want_id) and twists(want_id).has(t)


func need(want_id: String) -> int:
	var n: int = D.WANTS[want_id].get("need", 1)
	for t in twists(want_id):
		if t == "need":
			n += 1
	return n


func swats_needed(target: String) -> int:
	var w := "cup" if target == "cup" else "plant"
	return 2 if has_twist(w, "slide") else 1


# ------------------------------------------------------------------ map helpers

static func ch(p: Vector2i) -> String:
	if p.x < 0 or p.y < 0 or p.x >= D.W or p.y >= D.H:
		return "#"
	return D.MAP[p.y][p.x]


static func room_of(p: Vector2i) -> String:
	for r in D.ROOMS:
		if D.ROOMS[r].has_point(p):
			return r
	return ""


static func man(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


func door_closed() -> bool:
	return has_twist_any("pillow", "door") and s.door_open_until < s.turn


## The bedroom door twist stays all day once the house has learned it (even if pillow isn't a Want today).
func has_twist_any(want_id: String, t: String) -> bool:
	return twists(want_id).has(t)


func cat_can(p: Vector2i) -> bool:
	var c := ch(p)
	if D.CAT_BLOCK.contains(c):
		return false
	if c == "d" and door_closed():
		return false
	return p != s.ines


func ines_can(p: Vector2i) -> bool:
	return D.INES_WALK.contains(ch(p)) and p != s.cat


func forbidden(p: Vector2i) -> bool:
	var c := ch(p)
	if c == "X":
		return s.basket
	return D.FORBIDDEN.contains(c)


func shadow(p: Vector2i) -> bool:
	return D.SHADOW.contains(ch(p))


func evening() -> bool:
	return s.turn >= D.EVENING


func lit(room: String) -> bool:
	if room == "":
		return false
	if not evening():
		return true
	return room_of(s.ines) == room and not s.lamps_broken.get(room, false)


## Does Ines see the cat right now?
func sees() -> bool:
	if man(s.cat, s.ines) <= 1:
		return true
	var r := room_of(s.ines)
	if r == "" or room_of(s.cat) != r or not lit(r):
		return false
	return not shadow(s.cat)


func stop_id() -> String:
	return s.stops[s.stop]


func stop_at() -> Vector2i:
	return D.STOPS[stop_id()].at


func at_stop(id: String) -> bool:
	return stop_id() == id and s.arrived and s.ines == stop_at() and s.mode == "routine"


# ------------------------------------------------------------------ conditions

func cond_ok(want_id: String) -> bool:
	var c: String = D.WANTS[want_id].get("cond", "")
	match c:
		"":
			return true
		"sun":
			var end := D.BLINDS_END if has_twist("sun", "blinds") else D.SUN.y
			return s.turn >= D.SUN.x and s.turn <= end
		"warm":
			return s.turn <= s.warm_until or at_stop("work") or at_stop("call")
		"cup":
			return s.cup and not s.cup_down
		"basket":
			return s.basket
		"call":
			return stop_id() == "call" and s.arrived and s.mode == "routine"
		"psst":
			return stop_id() == "dinner"
		"chair":
			return s.turn <= s.chair_warm_until and s.ines != Vector2i(11, 8)
		"lap":
			return (stop_id() == "read" or stop_id() == "tv") and s.arrived and s.mode == "routine"
		"vacuum":
			return stop_id() == "vacuum" and s.arrived and s.mode == "routine"
		"dark":
			return evening() and not lit(room_of(D.STARE_TILE))
	return true


func needs_open(want_id: String) -> bool:
	for t in ["lid", "tap_off"]:
		if has_twist(want_id, t):
			return not s.opened.get(want_id, false)
	return false


func rude(want_id: String) -> bool:
	var w: Dictionary = D.WANTS[want_id]
	if w.kind == "swat":
		return true
	if w.kind == "sit":
		for t in w.tiles:
			if D.FORBIDDEN.contains(ch(t)):
				return true
	return false


func want_state(want_id: String) -> String:
	if s.done.get(want_id, false):
		return "done"
	if not cond_ok(want_id):
		return "wait"
	if needs_open(want_id):
		return "closed"
	return "open"


# ------------------------------------------------------------------ cat actions
# Each returns true when a turn passed.

func act(action: String, dir := Vector2i.ZERO) -> bool:
	events = []
	ines_steps = []
	if s.over:
		return false
	match action:
		"move":
			var to: Vector2i = s.cat + dir
			if not cat_can(to):
				if ch(to) == "d":
					_log("The bedroom door is shut.")
				return false
			s.cat = to
		"loaf":
			pass
		"swat":
			if not _swat():
				_log("Nothing in reach to swat.")
				return false
		"meow":
			_meow()
		_:
			return false
	_progress()
	_ines_turn()
	_end_turn()
	return true


func swat_targets() -> Array:
	var out: Array = []
	if s.cup and not s.cup_down and man(s.cat, D.CUP_TILE) <= 1:
		out.append("cup")
	if not s.plant_down and man(s.cat, D.PLANT_TILE) <= 1:
		out.append("plant")
	for w in s.wants:
		if needs_open(w) and not s.done.get(w, false):
			for t in D.WANTS[w].get("tiles", []):
				if man(s.cat, t) <= 1:
					out.append("open:" + w)
					break
	for r in D.LAMPS:
		if not s.lamps_broken.get(r, false) and man(s.cat, D.LAMPS[r]) <= 1:
			out.append("lamp:" + r)
	if door_closed() and man(s.cat, D.BEDROOM_DOOR) == 1:
		out.append("scratch")
	return out


func _swat() -> bool:
	var t := swat_targets()
	if t.is_empty():
		return false
	var what: String = t[0]
	if what == "cup" or what == "plant":
		var n: int = s.swats.get(what, 0) + 1
		s.swats[what] = n
		var tile: Vector2i = D.CUP_TILE if what == "cup" else D.PLANT_TILE
		if n < swats_needed(what):
			_log("You nudge the %s. It moves an inch closer to the edge." % what)
			events.append({"type": "nudge", "at": tile})
			return true
		if what == "cup":
			s.cup_down = true
			_log("CRASH. The cup is now on the floor, where it belongs.")
		else:
			s.plant_down = true
			_log("THUD. The spiky plant lies down. It looks relieved.")
		events.append({"type": "crash", "at": tile})
		if s.wants.has(what):
			_complete(what)
		_noise(tile)
	elif what.begins_with("open:"):
		var w := what.substr(5)
		s.opened[w] = true
		var tile: Vector2i = D.WANTS[w].tiles[0]
		_log({"laptop": "You flip the laptop open. It chimes. Loudly.", "laundry": "You knock the lid off the basket.",
			"tap": "You swat the tap on. It gurgles like a drain.", }.get(w, "You open it."))
		events.append({"type": "crash", "at": tile})
		_noise(tile)
	elif what == "scratch":
		_log("You scratch the bedroom door. Scritch. Scritch. SCRITCH.")
		events.append({"type": "nudge", "at": D.BEDROOM_DOOR})
		_noise(D.BEDROOM_DOOR)
	elif what.begins_with("lamp:"):
		var r := what.substr(5)
		s.lamps_broken[r] = true
		_log("The %s lamp tips over and goes out. You are now a shadow." % D.ROOM_NAMES[r].to_lower())
		events.append({"type": "crash", "at": D.LAMPS[r]})
		_noise(D.LAMPS[r])
	return true


func _meow() -> void:
	events.append({"type": "meow", "at": s.cat})
	if stop_id() == "bed" and s.arrived:
		_log("Meow. Ines is asleep. She mumbles \"no\" anyway.")
		return
	if stop_id() == "call" and s.arrived and s.mode == "routine":
		_log("Meow. Ines waves you off: she's on a call.")
		return
	if s.turn <= s.meow_ignore_until:   # ignored for the 8 turns after she came
		_log("Meow. Ines: \"I just came. Not again.\"")
		return
	if s.mode == "chase":
		_log("Meow. It doesn't help your case.")
		return
	var near_door := man(s.cat, D.DOOR_TILE) <= 1
	s.mode = "answer"
	s.meow_at = s.cat
	s.door_call = near_door
	s.target = Vector2i(20, 9) if near_door else s.cat
	_say("Coming! Out?" if near_door else "Coming, Pumpkin.")
	_log("Meow. Ines drops what she's doing.")


func _noise(at: Vector2i) -> void:
	if s.mode == "chase":
		return
	if stop_id() == "bed" and s.arrived:
		_say("...mmh? ...no.")
		return
	s.mode = "investigate"
	s.target = at
	s.goal = _floor_near(at)
	if at == D.BEDROOM_DOOR:
		for g in [Vector2i(1, 5), Vector2i(2, 4), Vector2i(1, 4), Vector2i(2, 7)]:
			if ines_can(g):
				s.goal = g
				break
	_say("What was THAT?")


## The nearest floor tile Ines can stand on, next to a noise.
func _floor_near(at: Vector2i) -> Vector2i:
	var seen := {at: true}
	var q: Array = [at]
	while not q.is_empty():
		var p: Vector2i = q.pop_front()
		if p != at and ines_can(p):
			return p
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n: Vector2i = p + d
			if seen.has(n) or ch(n) == "#":
				continue
			seen[n] = true
			q.append(n)
	return s.ines


func _progress() -> void:
	for w in s.wants:
		if s.done.get(w, false):
			continue
		var d: Dictionary = D.WANTS[w]
		if d.kind in ["shadow", "lap", "vacuum"]:
			var ok := false
			match d.kind:
				"shadow":
					ok = shadow(s.cat) and room_of(s.cat) != "" and room_of(s.cat) == room_of(s.ines) and s.arrived and s.mode == "routine"
				"lap":
					ok = cond_ok(w) and man(s.cat, s.ines) <= 1
				"vacuum":
					ok = cond_ok(w) and man(s.cat, s.ines) <= 2
			if ok:
				s.progress[w] = int(s.progress.get(w, 0)) + 1
				events.append({"type": "progress", "at": s.cat, "want": w})
				if s.progress[w] >= need(w):
					_complete(w)
					if d.kind == "lap":
						_say("Oh. Oh, okay. I live here now. I can't move.")
					elif d.kind == "vacuum":
						_say("Did... did you just win against the vacuum?")
			else:
				s.progress[w] = 0
			continue
		if d.kind != "sit":
			continue
		if d.tiles.has(s.cat) and cond_ok(w) and not needs_open(w):
			s.progress[w] = int(s.progress.get(w, 0)) + 1
			events.append({"type": "progress", "at": s.cat, "want": w})
			if s.progress[w] >= need(w):
				_complete(w)
		else:
			s.progress[w] = 0


func _complete(w: String) -> void:
	if s.done.get(w, false):
		return
	s.done[w] = true
	var defiant: bool = s.mode == "chase" or sees()
	if defiant and rude(w):
		s.defiant[w] = true
	var lines: Array = D.WANT_LINES.get(w, ["", ""])
	if sees() and not (stop_id() == "bed" and s.arrived) and lines[0] != "":
		_say(lines[0])
	_log("WANT: %s. %s%s" % [D.WANTS[w].name, lines[1], "  She saw. You held eye contact." if s.defiant.get(w, false) else ""])
	events.append({"type": "done", "want": w, "at": s.cat, "defiant": s.defiant.get(w, false)})


# ------------------------------------------------------------------ Ines

func _ines_turn() -> void:
	var saw := sees()
	s.seen = saw
	if saw:
		s.last_seen = s.cat
	# Psst: at dinner she calls; seeing you near spoils "ignore her".
	if stop_id() == "dinner" and s.arrived:
		s.psst_started = true
		if saw or man(s.cat, s.ines) <= 3:
			s.psst_seen = true
	if saw and forbidden(s.cat) and not (stop_id() == "bed" and s.arrived and s.mode == "routine"):
		if s.mode != "chase":
			s.mode = "chase"
			_say(_pick(["No. NO.", "Off. Now.", "Pumpkin, we've talked about this.", "Don't you look at me like that."]))
			events.append({"type": "no", "at": s.ines})
			_log("Ines saw you. She's coming.")
		if _try_scoop():
			return
	if s.wait > 0:
		s.wait -= 1
		return
	match s.mode:
		"chase":
			if not forbidden(s.cat):
				s.mode = "routine"
				s.wait = 1
				_say("Good. Stay off.")
				_log("You hopped down. Ines lets it go.")
				return
			var goal: Vector2i = s.cat if saw else s.last_seen
			# she can't stand on a forbidden tile, so "next to where she saw you" is as close as she gets
			if not saw and (s.ines == s.last_seen or _near(s.last_seen)):
				s.mode = "routine"
				_say("Where did you go?")
				return
			_step_toward(goal, 1)
			if sees():
				_try_scoop()
		"investigate":
			if s.ines != s.goal and not _near(s.target):
				_step_toward(s.goal, D.INES_PACE, true)
			if s.ines == s.goal or _near(s.target):
				_tidy(s.target)
				s.mode = "routine"
				s.wait = 1
		"answer":
			if s.door_call:
				if man(s.ines, s.target) <= 1:
					_door_open()
					return
				_step_toward(s.target, D.INES_PACE)
				if man(s.ines, s.target) <= 1:
					_door_open()
				return
			if man(s.ines, s.cat) <= 1:
				_say(_pick(["Who's a good— oh. You walked off.", "Yes? Yes? What do you want?", "I'm here. Now what?"]))
				_log("Ines pets you. You allow it, briefly.")
				s.mode = "routine"
				s.meow_ignore_until = s.turn + 8
				s.wait = 1
			elif s.ines == s.meow_at or not _step_toward(s.meow_at):
				_say("Pumpkin? ...Fine.")
				s.mode = "routine"
				s.meow_ignore_until = s.turn + 8
		_:
			_routine()


func _try_scoop() -> bool:
	if man(s.cat, s.ines) > 1 or not forbidden(s.cat):
		return false
	s.scoops += 1
	for w in s.progress:
		s.progress[w] = 0
	s.cat = D.CAT_BED
	var spot := Vector2i(15, 6)
	s.ines = spot if spot != s.cat else Vector2i(17, 6)
	s.mode = "routine"
	s.wait = 1
	s.arrived = false
	_say(_pick(["In YOUR bed. The nice one.", "This is the bed I bought you.", "There. Comfy. Right?"]))
	_log("SCOOPED. Ines carries you to the bed she bought. You do not stay grateful.")
	events.append({"type": "scoop", "at": s.cat})
	return true


func _tidy(at: Vector2i) -> void:
	if at == D.BEDROOM_DOOR:
		s.door_open_until = s.turn + 6
		_say("In or out? ...In. Of course. Fine.")
		_log("Ines opens the bedroom door for you. It stays open a little while.")
		return
	if at == D.CUP_TILE and s.cup_down:
		_say("My cup. My favourite cup.")
		s.cup = false
	elif at == D.PLANT_TILE and s.plant_down:
		_say("Sorry, little guy. She didn't mean it. She meant it.")
	else:
		_say(_pick(["Who did this. Who.", "I'm not even surprised.", "Okay. Okay."]))
	for w in ["laptop", "laundry", "tap"]:
		if s.opened.get(w, false) and D.WANTS[w].tiles[0] == at and not s.done.get(w, false):
			s.opened[w] = false
	_log("Ines tidies up and sighs.")


func _door_open() -> void:
	s.mode = "routine"
	s.meow_ignore_until = s.turn + 8
	s.wait = 1
	events.append({"type": "door", "at": D.DOOR_TILE})
	if man(s.cat, D.DOOR_TILE) >= 3:
		_say("You wanted out. ...You don't want out.")
		_log("Ines holds the door open for nobody.")
		if s.wants.has("door"):
			_complete("door")
	else:
		_say("Well? Out? ...No? Okay.")
		_log("Ines opens the door. You look outside. You decide against it, right in front of her.")


func _routine() -> void:
	# Her rounds: each stop lasts its turns after she gets there, then she moves on.
	var nxt: int = s.stop + 1
	if s.arrived and (s.ines == stop_at() or stop_id() == "vacuum"):
		s.stay += 1
		# she mutters while busy (every third turn at a stop)
		if s.stay % 3 == 2 and not s.seen and D.STOP_LINES.has(stop_id()) and stop_id() != "vacuum":
			var pool: Array = D.STOP_LINES[stop_id()].duplicate()
			if week.day >= D.WEEK_LEN:
				pool.append_array(D.STOP_LINES_2)
			_say(_pick(pool))
	# She moves on when the next stop's time comes, but only after a few turns at this one
	# (an interrupted morning still gets its coffee and her call), unless the stop after that is due too.
	var due: bool = nxt < s.stops.size() and s.turn >= D.STOP_TIMES[nxt]
	var min_stay: int = mini(5, int(D.STOPS[stop_id()].turns))
	var skip_ok: bool = nxt + 1 < s.stops.size() and s.turn >= D.STOP_TIMES[nxt + 1]
	if due and not (s.arrived and s.stay >= min_stay) and not skip_ok and stop_id() != "wake":
		due = false
	if due:
		_leave_stop()
		s.stop = nxt
		s.arrived = false
		s.stay = 0
		# every "checks more often" twist counts: she checks the first room not on her way,
		# but only when she's on time (a late Ines skips the check)
		var watches: Array = []
		for w in ["cup", "plant"]:
			for t in twists(w):
				if t.begins_with("watch_") and not watches.has(t.substr(6)):
					watches.append(t.substr(6))
		var on_time: bool = s.turn <= D.STOP_TIMES[s.stop] + 1
		var check_n: int = s.get("checks", 0)
		var rooms: Array = watches.filter(func(r): return room_of(stop_at()) != r)
		if not rooms.is_empty() and on_time:
			s.waypoint = D.CHECK_TILES[rooms[check_n % rooms.size()]]
			s.checks = check_n + 1   # two watch twists: she alternates rooms stop by stop
		_say(D.STOPS[stop_id()].bubble)
	if s.waypoint.x >= 0:
		if s.ines == s.waypoint:
			s.waypoint = Vector2i(-1, -1)
			_say("Just checking.")
			return
		if not _step_toward(s.waypoint, D.INES_PACE, true):
			s.waypoint = Vector2i(-1, -1)
		return
	if stop_id() == "vacuum" and s.arrived:
		var loop: Array = D.STOPS.vacuum.loop
		var tgt: Vector2i = loop[s.vac_i % loop.size()]
		_step_toward(tgt, 1, true)
		if s.ines == tgt:
			s.vac_i += 1
		if not s.seen:
			_say(_pick(["VRRRRRRRRR.", "VRRRR. (humming)", "VRRRRRR. Where's all this hair from."]))
		return
	if s.ines != stop_at():
		_step_toward(stop_at(), D.INES_PACE, true)
		if s.ines == stop_at():
			_arrive()
		return
	if not s.arrived:
		_arrive()


func _arrive() -> void:
	s.arrived = true
	match stop_id():
		"coffee":
			s.cup = true
			s.cup_down = false
			s.swats.erase("cup")
		"laundry":
			s.basket = true
	_log("Ines: %s." % D.STOPS[stop_id()].say.to_lower())


func _leave_stop() -> void:
	match stop_id():
		"work", "call":
			s.warm_until = s.turn + D.WARM_AFTER
			s.chair_warm_until = s.turn + 8
		"dinner":
			if s.wants.has("psst") and s.psst_started and not s.psst_seen:
				_complete("psst")
				_say("Fine. FINE. It's in the bowl.")
	for w in ["laptop"]:
		if has_twist(w, "lid") and not s.done.get(w, false) and stop_id() in ["work", "call"]:
			s.opened[w] = false


func _near(t: Vector2i) -> bool:
	return s.ines == t or man(s.ines, t) <= 1


## Steps along the shortest floor path to `goal` (exact) or next to it. False if no path.
func _step_toward(goal: Vector2i, steps := D.INES_PACE, exact := false) -> bool:
	var moved := false
	for i in steps:
		var path := ines_path(goal, exact)
		if path.is_empty():
			# Only the cat is in the way (a doorway sit-in): after a moment she steps over you.
			var over := ines_path_ignoring_cat(goal) if exact else []
			if not exact:
				var keep: Vector2i = s.cat
				s.cat = Vector2i(-9, -9)
				over = ines_path(goal, false)
				s.cat = keep
			if over.size() >= 2 and over[0] == s.cat and s.blocked >= 1:
				s.ines = over[1]
				ines_steps.append(s.ines)
				s.blocked = 0
				_say("Excuse me. Stepping over you. Like a normal person.")
				moved = true
				break
			elif over.size() == 1 and over[0] == s.cat and s.blocked >= 1:
				# you're sitting on the very spot she needs: she swaps places with you
				var spot: Vector2i = s.ines
				s.ines = s.cat
				s.cat = spot
				ines_steps.append(s.ines)
				s.blocked = 0
				for w in s.progress:
					s.progress[w] = 0
				_say(_pick(["Shoo. My spot.", "Up you get. Down you go. There.", "That's where I stand. You know that's where I stand."]))
				moved = true
				break
			elif over.size() >= 1 and over[0] == s.cat:
				s.blocked += 1
				break
			elif over.size() >= 1:
				if ch(over[0]) == "d":
					s.door_open_until = s.turn + D.DOOR_LINGER
				s.ines = over[0]
				ines_steps.append(s.ines)
				moved = true
				continue
			break
		var nx: Vector2i = path[0]
		s.blocked = 0
		if ch(nx) == "d":
			s.door_open_until = s.turn + D.DOOR_LINGER
		s.ines = nx
		ines_steps.append(s.ines)
		moved = true
	return moved


func ines_path(goal: Vector2i, exact := false) -> Array:
	var goals := {}
	if ines_can(goal) or goal == s.ines:
		goals[goal] = true
	if not exact:
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var g: Vector2i = goal + d
			if ines_can(g) or g == s.ines:
				goals[g] = true
	if goals.has(s.ines):
		return []
	var prev := {s.ines: s.ines}
	var q: Array = [s.ines]
	var found := Vector2i(-1, -1)
	while not q.is_empty():
		var p: Vector2i = q.pop_front()
		if goals.has(p):
			found = p
			break
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n: Vector2i = p + d
			if prev.has(n) or not ines_can(n):
				continue
			prev[n] = p
			q.append(n)
	if found.x < 0:
		return []
	var out: Array = []
	var c := found
	while c != s.ines:
		out.push_front(c)
		c = prev[c]
	return out


func ines_path_ignoring_cat(goal: Vector2i) -> Array:
	var keep: Vector2i = s.cat
	s.cat = Vector2i(-9, -9)
	var p := ines_path(goal, true)
	s.cat = keep
	return p


## Where she's heading next, for the footprints on screen.
func ines_goal() -> Vector2i:
	match s.mode:
		"chase":
			return s.cat if s.seen else s.last_seen
		"investigate":
			return s.goal
		"answer":
			return s.target if s.door_call else s.meow_at
	if s.waypoint.x >= 0:
		return s.waypoint
	if stop_id() == "vacuum" and s.arrived:
		var loop: Array = D.STOPS.vacuum.loop
		return loop[s.vac_i % loop.size()]
	var nxt: int = s.stop + 1
	if nxt < s.stops.size() and s.turn + 1 >= D.STOP_TIMES[nxt]:
		return D.STOPS[s.stops[nxt]].at
	return stop_at()


func preview(n := 6) -> Array:
	var exact: bool = s.mode == "routine"
	var p := ines_path(ines_goal(), exact)
	return p.slice(0, n)


func ines_doing() -> String:
	match s.mode:
		"chase":
			return "Coming to get you off there"
		"investigate":
			return "Investigating a noise"
		"answer":
			return "Answering your meow"
	if s.waypoint.x >= 0:
		return "Checking on things"
	if s.ines != stop_at() and not (stop_id() == "vacuum" and s.arrived):
		return "Heading off: " + D.STOPS[stop_id()].say.to_lower()
	return D.STOPS[stop_id()].say


func next_stop_text() -> String:
	var nxt: int = s.stop + 1
	if nxt >= s.stops.size():
		return ""
	if D.STOP_TIMES[nxt] <= s.turn:
		return "Running late. Next: %s (was due %s)" % [D.STOPS[s.stops[nxt]].say.to_lower(), clock(D.STOP_TIMES[nxt])]
	return "Then at %s: %s" % [clock(D.STOP_TIMES[nxt]), D.STOPS[s.stops[nxt]].say.to_lower()]


# ------------------------------------------------------------------ end of turn / day

func _end_turn() -> void:
	# Doorway: you sit in the doorway she's walking to.
	if s.wants.has("doorway") and not s.done.get("doorway", false):
		var c := ch(s.cat)
		if (c == "=" or c == "d") and man(s.cat, s.ines) <= 2 and s.mode == "routine" and not (s.arrived and s.ines == stop_at()):
			var p := ines_path(ines_goal(), true)
			var direct := ines_path_ignoring_cat(ines_goal())
			if direct.has(s.cat) and (p.is_empty() or p.size() > direct.size()):
				_say(_pick(["Excuse me? EXCUSE me.", "I live here too, you know.", "Are you... a door now?"]))
				_complete("doorway")
	s.turn += 1
	if s.turn >= D.DAY_TURNS or _all_done():
		_end_day()


func _all_done() -> bool:
	for w in s.wants:
		if not s.done.get(w, false):
			return false
	return true


func _end_day() -> void:
	if s.over:
		return
	# Leaving dinner after the day ends still counts the psst.
	s.over = true
	var r := day_result()
	week.smug += r.smug
	for w in s.done:
		week.level[w] = int(week.level.get(w, 0)) + 1
	week.results.append(r)
	events.append({"type": "day_over"})


func day_result() -> Dictionary:
	var lines: Array = []
	var smug := 0
	var n := 0
	for w in s.wants:
		if s.done.get(w, false):
			n += 1
			var pts := 3 if rude(w) else 2
			var why := "%s (+%d%s)" % [D.WANTS[w].name, pts, ", rude" if rude(w) else ""]
			if s.defiant.get(w, false):
				pts += 1
				why += " +1 she watched"
			smug += pts
			lines.append(why)
	if n > 0 and s.scoops == 0:
		smug += 1
		lines.append("Never scooped (+1)")
	smug = maxi(smug, 2)  # a cat is always at least a little smug
	return {"day": week.day + 1, "done": n, "of": s.wants.size(), "smug": smug, "lines": lines,
		"scoops": s.scoops, "stamp": D.STAMPS[n], "defiant": s.defiant.size()}


func chapter() -> int:
	return week.day / D.WEEK_LEN


func next_day() -> bool:
	if week.day + 1 >= D.DAYS:
		return false
	week.day += 1
	start_day()
	return true


func week_over() -> bool:
	return (week.day + 1) % D.WEEK_LEN == 0 and s.over


func game_over() -> bool:
	return week.day + 1 >= D.DAYS and s.over


func week_total() -> Dictionary:
	var done := 0
	var of := 0
	var smug := 0
	var first: int = chapter() * D.WEEK_LEN + 1
	for r in week.results:
		if int(r.day) < first:
			continue
		done += r.done
		of += r.of
		smug += int(r.smug)
	var key := "high" if done >= of * 0.7 else ("mid" if done >= of * 0.4 else "low")
	var verdict := "THE HOUSE IS YOURS" if key == "high" else ("CONTRARY, MOSTLY" if key == "mid" else "SUSPICIOUSLY GOOD CAT")
	return {"done": done, "of": of, "smug": smug, "key": key, "verdict": verdict, "note": (D.END_NOTES if chapter() == 0 else D.END_NOTES_2)[key], "week": chapter() + 1}


static func clock(turn: int) -> String:
	var mins := 8 * 60 + turn * 15
	return "%02d:%02d" % [(mins / 60) % 24, mins % 60]


func _say(t: String) -> void:
	s.bubble = t


func _log(t: String) -> void:
	s.log.append(t)
	if s.log.size() > 40:
		s.log.pop_front()


func _pick(a: Array) -> String:
	return a[(s.turn * 7 + week.day * 3 + s.scoops) % a.size()]


func to_dict() -> Dictionary:
	return {"week": week.duplicate(true), "s": s.duplicate(true)}
