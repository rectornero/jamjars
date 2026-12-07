extends RefCounted
class_name Garden
## Pure game state and rules for one run of Contrary Garden. No drawing here,
## so the rules can be tested headless.

const D := preload("res://scripts/data.gd")
const L := preload("res://scripts/lines.gd")

signal changed

var rng := RandomNumberGenerator.new()
var seed_code: int = 0
var day: int = 1                       # 1..40
var abstains: int = D.ABSTAINS_PER_SEASON
var cells: Array = []                  # SIZE*SIZE dictionaries
var seeds: Dictionary = {}             # species -> count
var commission: Dictionary = {}        # {species, key, name}
var over: bool = false
var won: bool = false
var log_lines: Array = []
var events: Array = []                 # evolution events from the last night
var deaths: Array = []                 # deaths from the last night
var neighbours: Array = []             # two neighbour dictionaries
var offer: Dictionary = {}             # Vex's current offer, or {}
var discovered: Dictionary = {}        # form name -> true, filled by the caller from the save
var unlocked: Array = []
var gestures_today: int = 0           # 0..MAX_GESTURES (Encores, Nero 2026-12-07)
const MAX_GESTURES := 1  # Encores (up to 3) are on hold pending research (Nero, 2026-12-07)
const MAX_FURY := 3

func setup(code: int, unlocked_species: Array) -> void:
	seed_code = code
	rng.seed = code
	unlocked = unlocked_species.duplicate()
	day = 1
	abstains = D.ABSTAINS_PER_SEASON
	over = false
	won = false
	log_lines.clear()
	cells.clear()
	for i in D.SIZE * D.SIZE:
		cells.append(_empty())
	# a few stones and starting seedlings
	for i in 3:
		var p := _random_empty()
		cells[_idx(p)] = {"type": "stone"}
	for sp in ["daisy", "fern"]:
		var p := _random_empty()
		cells[_idx(p)] = _new_plant(sp)
	seeds.clear()
	for sp in unlocked:
		seeds[sp] = 2
	seeds["daisy"] = seeds.get("daisy", 0) + 1
	_pick_commission()
	_setup_neighbours()
	offer = {}
	say("Day 1. The Skulled Ones wish you a year of beautiful suffering.")
	say("Commission: %s, alive after the Long Frost." % commission.name)

# ---------------------------------------------------------------- helpers

func _empty() -> Dictionary:
	return {"type": "empty"}

func _new_plant(sp: String) -> Dictionary:
	return {"type": "plant", "species": sp, "form": "S", "still": 0, "water": 2,
		"wilt": 0, "scars": 0, "trim": 0, "coax": false, "touched": false, "lost": false, "fury": 0}

func _idx(p: Vector2i) -> int:
	return p.y * D.SIZE + p.x

func inside(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < D.SIZE and p.y < D.SIZE

func at(p: Vector2i) -> Dictionary:
	return cells[_idx(p)]

func _random_empty() -> Vector2i:
	for tries in 200:
		var p := Vector2i(rng.randi_range(0, D.SIZE - 1), rng.randi_range(0, D.SIZE - 1))
		if at(p).type == "empty":
			return p
	return Vector2i(0, 0)

func season() -> int:
	return clampi((day - 1) / D.DAYS_PER_SEASON, 0, 3)

func season_name() -> String:
	return D.SEASONS[season()]

func day_in_season() -> int:
	return (day - 1) % D.DAYS_PER_SEASON + 1

func say(t: String) -> void:
	log_lines.append(t)
	if log_lines.size() > 60:
		log_lines.pop_front()

static func form_name(c: Dictionary) -> String:
	return D.SPECIES[c.species].forms[c.form]

static func stage(c: Dictionary) -> int:
	match c.form:
		"S": return 0
		"A", "B": return 1
	return 2

func power(c: Dictionary) -> int:
	if c.get("passive", false):
		return 0
	var sp: Dictionary = D.SPECIES[c.species]
	var p: int = sp.base + stage(c) * 2 + mini(c.scars, 2) + c.get("fury", 0)
	if c.water >= 2:
		p += 1
	return p

func thirst(c: Dictionary) -> int:
	return maxi(0, D.SPECIES[c.species].thirst + D.SEASON_THIRST[season()])

func stones_beside(p: Vector2i) -> int:
	var n := 0
	for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var q: Vector2i = p + o
		if inside(q) and at(q).type == "stone":
			n += 1
	return n

func sheltered(p: Vector2i) -> bool:
	return stones_beside(p) >= 2

func still_needed(c: Dictionary) -> int:
	var sp: Dictionary = D.SPECIES[c.species]
	return sp.adult if stage(c) == 0 else sp.final

func adult_branch(p: Vector2i) -> String:
	var c := at(p)
	var b := "A" if stones_beside(p) >= 1 else "B"
	if c.coax:
		b = "B" if b == "A" else "A"
	return b

# ---------------------------------------------------------------- the day

func ripple_squares(g: String, target: Vector2i) -> Array:
	var out: Array = []
	for o in D.GESTURES[g].ripple:
		var q: Vector2i = target + o
		if inside(q):
			out.append(q)
	return out

## Returns "" if allowed, or the reason it is not.
func can_do(g: String, p: Vector2i, sp: String = "") -> String:
	if over:
		return "The year is over."
	if gestures_today >= MAX_GESTURES:
		return "No gestures left today. End the day."
	if not inside(p):
		return "Outside the garden."
	var c := at(p)
	match g:
		"baptise", "sever":
			if c.type != "plant":
				return "Choose a plant."
		"coax":
			if c.type != "plant" or stage(c) != 0:
				return "Only seedlings can be coaxed."
		"sow":
			if c.type != "empty":
				return "Choose an empty square."
			if seeds.get(sp, 0) <= 0:
				return "No %s seeds left." % sp
		"stone":
			if c.type != "empty":
				return "Choose an empty square."
		"uproot":
			if c.type == "empty":
				return "Nothing to dig up."
	return ""

func act(g: String, p: Vector2i, sp: String = "") -> bool:
	if can_do(g, p, sp) != "":
		return false
	var c := at(p)
	match g:
		"baptise":
			c.water = mini(D.MAX_WATER, c.water + 3)
			for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = p + o
				if inside(q) and at(q).type == "plant":
					at(q).water = mini(D.MAX_WATER, at(q).water + 1)
			say("You baptised the %s." % form_name(c))
		"sever":
			c.trim = 2
			c.still = c.still / 2
			say("You severed the %s. It will not fight for two nights." % form_name(c))
		"sow":
			seeds[sp] -= 1
			cells[_idx(p)] = _new_plant(sp)
			say("You sowed a %s." % D.SPECIES[sp].common)
		"stone":
			cells[_idx(p)] = {"type": "stone"}
			say("You raised a stone.")
		"uproot":
			var what := "stone" if c.type == "stone" else ("grave" if c.type == "grave" else form_name(c))
			cells[_idx(p)] = _empty()
			say("You uprooted the %s." % what)
		"coax":
			c.coax = not c.coax
			c.still = 0
			say("You coaxed the %s. It will take the %s form." % [form_name(c), D.SPECIES[c.species].forms[adult_branch(p)]])
	_ripple(g, p)
	gestures_today += 1
	emit_signal("changed")
	return true

## Ends the day after at least one gesture. Abstain ends a day with none.
func end_day() -> bool:
	if over or gestures_today == 0:
		return false
	_night()
	return true

func abstain() -> bool:
	if over or abstains <= 0 or gestures_today > 0:
		return false
	abstains -= 1
	say("You abstained. The garden held its breath. (%d left this season)" % abstains)
	_night()
	return true

func _ripple(g: String, target: Vector2i) -> void:
	for q in ripple_squares(g, target):
		var c := at(q)
		if c.type != "plant":
			continue
		if q != target and sheltered(q):
			continue
		if g == "sever" and q == target:
			c.touched = true  # keeps its halved stillness but does not grow tonight
			c.fury = mini(MAX_FURY, c.get("fury", 0) + 1)
			continue
		c.still = 0
		c.touched = true
		c.fury = mini(MAX_FURY, c.get("fury", 0) + 1)

# ---------------------------------------------------------------- the night

## Pairs of touching plants that will contest tonight, for the telegraph.
## Each entry: {a: Vector2i, b: Vector2i or border key, winner: 0 a, 1 b, -1 tie}
func contests() -> Array:
	var out: Array = []
	for y in D.SIZE:
		for x in D.SIZE:
			var p := Vector2i(x, y)
			var c := at(p)
			if not _fights(c):
				continue
			for o in [Vector2i(1, 0), Vector2i(0, 1)]:
				var q: Vector2i = p + o
				if inside(q) and _fights(at(q)):
					out.append(_contest(p, c, q, at(q)))
	# border with neighbours: east neighbour touches column SIZE-1, north touches row 0
	for n in neighbours:
		for i in D.SIZE:
			var nc: Dictionary = n.border[i]
			if nc.type != "plant" or nc.get("passive", false):
				continue
			var p: Vector2i = Vector2i(D.SIZE - 1, i) if n.side == "east" else Vector2i(i, 0)
			if _fights(at(p)):
				var e := _contest(p, at(p), Vector2i(-1, -1), nc)
				e["border"] = n.id
				e["bi"] = i
				out.append(e)
	return out

func _fights(c: Dictionary) -> bool:
	return c.type == "plant" and c.trim <= 0

func _contest(p: Vector2i, a: Dictionary, q: Vector2i, b: Dictionary) -> Dictionary:
	var pa := power(a)
	var pb := power(b)
	var w := -1
	if pa > pb:
		w = 0
	elif pb > pa:
		w = 1
	return {"a": p, "b": q, "winner": w, "diff": absi(pa - pb)}

func _night() -> void:
	events.clear()
	deaths.clear()
	# neighbours act first, as announced yesterday
	for n in neighbours:
		_neighbour_turn(n)
	# the Struggle
	for e in contests():
		if e.winner == -1:
			continue
		var winner_c: Dictionary
		if e.winner == 0:
			winner_c = at(e.a)
		elif e.has("border"):
			winner_c = _neighbour(e.border).border[e.bi]
		else:
			winner_c = at(e.b)
		if winner_c.get("fury", 0) > 0 and winner_c.type == "plant":
			winner_c["fury_win"] = true
		var loser: Dictionary
		if e.winner == 1:
			loser = at(e.a)
		elif e.has("border"):
			loser = _neighbour(e.border).border[e.bi]
		else:
			loser = at(e.b)
		loser.water = maxi(0, loser.water - 1)
		loser.lost = true
		if e.diff >= 3:
			loser.wilt += 1
	# thirst, wilting, scars, stillness, evolution
	for y in D.SIZE:
		for x in D.SIZE:
			var p := Vector2i(x, y)
			var c := at(p)
			if c.type != "plant":
				continue
			c.water -= thirst(c)
			if c.water < 0:
				c.water = 0
				c.wilt += 1
				c["cause"] = "thirst"
			elif c.water >= 2 and not c.lost:
				c.wilt = 0
			if c.lost and not c.has("cause"):
				c["cause"] = "struggle"
			if c.wilt >= 2:
				_bury(p, c.get("cause", "thirst"))
				continue
			c.erase("cause")
			if c.lost or c.get("fury_win", false):
				c.scars = mini(D.MAX_SCARS, c.scars + 1)
			c.erase("fury_win")
			c.fury = 0  # Fury is spent in tonight's Struggle
			if not c.touched:
				c.still += 1
			c.touched = false
			c.lost = false
			if c.trim > 0:
				c.trim -= 1
			_try_evolve(p, c)
	for n in neighbours:
		for nc in n.border:
			if nc.type == "plant":
				nc.lost = false
	# offers from Vex
	if day % 5 == 3 and offer.is_empty():
		var choices: Array = []
		for sp in D.SPECIES_ORDER:
			if not sp in unlocked:
				choices.append(sp)
		if choices.is_empty():
			choices = unlocked.duplicate()
		offer = {"species": choices[rng.randi_range(0, choices.size() - 1)], "cost": "one Abstain"}
	day += 1
	gestures_today = 0
	if day > D.YEAR_DAYS:
		_frost()
		return
	if day_in_season() == 1:
		abstains = D.ABSTAINS_PER_SEASON
		say("%s begins. Your Abstains are restored." % season_name())
		say(season_line())
		if season() == 3:
			say("Winter. The Long Frost comes on the last night: every seedling still unevolved will die.")
	emit_signal("changed")

func _try_evolve(p: Vector2i, c: Dictionary) -> void:
	var st := stage(c)
	if st == 2:
		return
	if c.still < still_needed(c):
		return
	var before := form_name(c)
	if st == 0:
		c.form = adult_branch(p)
	else:
		if c.scars < 1:
			return  # the grand forms only come to those who struggled
		c.form = c.form + "F"
	c.still = 0
	var name := form_name(c)
	var first := not discovered.has(name)
	discovered[name] = true
	events.append({"pos": p, "species": c.species, "form": c.form, "name": name, "before": before, "first": first})
	say("%s became %s!" % [before, name])

func _bury(p: Vector2i, cause: String) -> void:
	var c := at(p)
	var lines: Array = D.EPITAPHS[cause] + L.EPITAPHS_EXTRA.get(cause, [])
	var ep: String = lines[rng.randi_range(0, lines.size() - 1)]
	cells[_idx(p)] = {"type": "grave", "name": form_name(c), "epitaph": ep, "species": c.species}
	deaths.append({"pos": p, "name": form_name(c), "epitaph": ep})
	say("Here lies the %s. %s" % [form_name(c), ep])

func _frost() -> void:
	var fl: Array = L.SEASON_LINES.get("frost_night", ["The Long Frost falls."])
	say(fl[seed_code % fl.size()])
	for y in D.SIZE:
		for x in D.SIZE:
			var p := Vector2i(x, y)
			var c := at(p)
			if c.type == "plant" and stage(c) == 0:
				_bury(p, "frost")
	over = true
	won = false
	var alive := 0
	var grand := 0
	for c in cells:
		if c.type == "plant":
			alive += 1
			if stage(c) == 2:
				grand += 1
			if c.species == commission.species and c.form == commission.key:
				won = true
	if won:
		say("The commission stands: %s survived the Frost. The Gods of Death nod, slowly." % commission.name)
	else:
		say("The commission failed. The Gods of Death are not angry. Only disappointed.")
	say("Survivors: %d. Grand forms: %d." % [alive, grand])
	emit_signal("changed")

func _pick_commission() -> void:
	var sp: String = unlocked[rng.randi_range(0, unlocked.size() - 1)]
	var key: String = ["AF", "BF"][rng.randi_range(0, 1)]
	commission = {"species": sp, "key": key, "name": D.SPECIES[sp].forms[key]}

func take_offer() -> bool:
	if offer.is_empty() or abstains <= 0:
		return false
	abstains -= 1
	seeds[offer.species] = seeds.get(offer.species, 0) + 2
	if not offer.species in unlocked:
		unlocked.append(offer.species)
	say("You took Sister Vex's %s seeds. It cost you an Abstain." % D.SPECIES[offer.species].common)
	offer = {}
	emit_signal("changed")
	return true

func decline_offer() -> void:
	offer = {}
	say("You declined. Sister Vex seems relieved, which is worse.")
	emit_signal("changed")

# ---------------------------------------------------------------- neighbours

func _setup_neighbours() -> void:
	neighbours = [
		{"id": "grimgor", "name": "Grimgor the Hoarder", "side": "east", "border": [], "plan": {}},
		{"id": "vex", "name": "Sister Vex", "side": "north", "border": [], "plan": {}},
	]
	for n in neighbours:
		for i in D.SIZE:
			n.border.append({"type": "empty"})
		_plan(n)

func _neighbour(id: String) -> Dictionary:
	for n in neighbours:
		if n.id == id:
			return n
	return {}

## Each neighbour announces tomorrow's move one day ahead, so nothing is hidden.
func _plan(n: Dictionary) -> void:
	var i := rng.randi_range(0, D.SIZE - 1)
	if n.id == "grimgor":
		var c: Dictionary = n.border[i]
		if c.type == "plant" and stage(c) < 2 and rng.randf() < 0.5:
			n.plan = {"kind": "feed", "i": i}
		else:
			n.plan = {"kind": "sow", "i": i, "species": "thistle" if rng.randf() < 0.7 else "rose"}
	else:
		n.plan = {"kind": "sow", "i": i, "species": "moss"}

func plan_text(n: Dictionary) -> String:
	var row := "row" if n.side == "east" else "column"
	match n.plan.get("kind", ""):
		"sow":
			return "Tomorrow %s sows a %s by your %s %d." % [n.name, n.plan.species, row, n.plan.i + 1]
		"feed":
			return "Tomorrow %s feeds the plant by your %s %d." % [n.name, row, n.plan.i + 1]
	return ""

func _neighbour_turn(n: Dictionary) -> void:
	var pl: Dictionary = n.plan
	var i: int = pl.get("i", 0)
	match pl.get("kind", ""):
		"sow":
			if n.border[i].type != "plant":
				var c := _new_plant(pl.species)
				if n.id == "vex":
					c["passive"] = true
				n.border[i] = c
		"feed":
			var c: Dictionary = n.border[i]
			if c.type == "plant":
				c.water = D.MAX_WATER
				c.still += 3
	# neighbour plants grow on their own, every few days
	for c in n.border:
		if c.type == "plant":
			c.still += 1
			if stage(c) == 0 and c.still >= 6:
				c.form = "B"
				c.still = 0
			elif stage(c) == 1 and c.still >= 10:
				c.form = "BF"
				c.still = 0
	_plan(n)

func neighbour_line(n: Dictionary) -> String:
	var lines: Array = L.NEIGHBOUR_LINES[n.id]
	return lines[(day + (3 if n.id == "vex" else 0)) % lines.size()]

func plant_count() -> int:
	var k := 0
	for c in cells:
		if c.type == "plant":
			k += 1
	return k

## Today's dispatch from over the fence: [speaker id, line].
func dispatch() -> Array:
	return L.DISPATCHES[clampi(day - 1, 0, L.DISPATCHES.size() - 1)]

func neighbour_name(id: String) -> String:
	return L.SPEAKERS.get(id, {}).get("name", id)

## A neighbour's reaction to what just happened: [speaker id, line] or [].
func reaction(event: String) -> Array:
	var who: Array = []
	for id in ["grimgor", "vex"]:
		if L.NEIGHBOUR_EVENT_LINES.get(id, {}).has(event):
			who.append(id)
	if who.is_empty():
		return []
	var id: String = who[(day + event.length()) % who.size()]
	var lines: Array = L.NEIGHBOUR_EVENT_LINES[id][event]
	return [id, lines[(day * 7 + event.length()) % lines.size()]]

func season_line() -> String:
	var key: String = season_name().to_lower()
	var lines: Array = L.SEASON_LINES.get(key, [""])
	return lines[seed_code % lines.size()]

# ---------------------------------------------------------------- undo (Gentle mode)

func snapshot() -> Dictionary:
	return {
		"day": day, "abstains": abstains, "cells": cells.duplicate(true), "seeds": seeds.duplicate(true),
		"neighbours": neighbours.duplicate(true), "offer": offer.duplicate(true), "over": over, "won": won,
		"rng": rng.state, "gestures": gestures_today, "log": log_lines.duplicate(), "unlocked": unlocked.duplicate(),
	}

func restore(s: Dictionary) -> void:
	day = s.day
	abstains = s.abstains
	cells = s.cells.duplicate(true)
	seeds = s.seeds.duplicate(true)
	neighbours = s.neighbours.duplicate(true)
	offer = s.offer.duplicate(true)
	over = s.over
	won = s.won
	rng.state = s.rng
	gestures_today = s.gestures
	log_lines = s.log.duplicate()
	unlocked = s.unlocked.duplicate()
	events.clear()
	deaths.clear()
	emit_signal("changed")

## What tonight would bring if the day ended after this gesture: used for the
## grave forecast. Runs the real rules on a copy, so preview and result agree.
func forecast(g: String, p: Vector2i, sp: String = "") -> Dictionary:
	var copy = get_script().new()
	copy.restore(snapshot())
	copy.commission = commission
	copy.discovered = discovered.duplicate()
	if g != "" and copy.can_do(g, p, sp) == "":
		copy.act(g, p, sp)
	copy._night()
	return {"deaths": copy.deaths.duplicate(true), "events": copy.events.duplicate(true)}
