extends RefCounted
class_name Garden
## Pure game state and rules for one run of Contrary Garden. No drawing here,
## so the rules can be tested and simulated headless.

const D := preload("res://scripts/data.gd")
const L := preload("res://scripts/lines.gd")
const PL := preload("res://scripts/plant_lines.gd")

signal changed

var rng := RandomNumberGenerator.new()
var seed_code: int = 0
var day: int = 1                       # 1..40
var abstains: int = D.ABSTAINS_PER_SEASON
var cells: Array = []                  # SIZE*SIZE dictionaries
var seeds: Dictionary = {}             # species or "host+partner" -> count
var commission: Dictionary = {}        # {species, key, name}
var over: bool = false
var won: bool = false
var log_lines: Array = []
var events: Array = []                 # evolutions from the last night
var deaths: Array = []                 # deaths from the last night
var crosses: Array = []                # pollinations from the last night
var cross_diagonals := false           # tuning switch (tests/sim.gd diag=1): crosses also count diagonal partners
var cross_buds := false                # tuning switch (tests/sim.gd buds=1): an untouched bud flower can cross too (option B)
var cross_cap := 1                     # tuning switch (tests/sim.gd cap=N): crosses per flower per season (option E)
var cross_reach := 2                   # Nero 7 Dec 18:47 ("Reach 2 steps, once a year"): partners up to 2 steps away. Sim: reach=1 is the old rule
var cross_diamond := true              # Nero 7 Dec: 2 steps counted along rows and columns (12 cells), not the full 5x5 square (sim diamond=0)
var cross_yearly := true               # Nero 7 Dec: a flower seeds one cross a year, not one a season (sim yearly=0 is the old rule)
var pit_truce := false                 # tuning switch (tests/sim.gd truce=1): Pit band mates do not Struggle each other (option D)
var anthems: Array = []                # flowers that played last night: {pos, species}
var synergies: Array = []              # v0.9: what helped or hurt whom last night: {pos, text, good}
var neighbours: Array = []             # two neighbour dictionaries
var offer: Dictionary = {}             # Vex's current offer, or {}
var discovered: Dictionary = {}        # form or cross name -> true, filled by the caller from the save
var unlocked: Array = []
var gestures_today: int = 0
var touches: int = 0                   # every gesture of the year, Encores included (the brag)
var abstained: int = 0
var notes: int = 0                     # requisition notes from Armoury sales, this year only
var oath: bool = false                 # Oath of Hurt: 2 Abstains a season, harsher summer and winter
var cistern: int = 2                   # v0.9.2: shared rain water, poured by furrows (Nero's pick 16:45)
const CISTERN_MAX := 8
const RAIN := [2, 0, 1, 1]             # rain into the Cistern each night, by season
const MAX_FURROWS := 4                 # v0.9.3: the testers farmed free furrows; four is all the garden feeds
const GRAVE_WATER := 2                 # every grave drains into the Cistern (Nero 16:45: reward destruction)
const MAX_GESTURES := 3  # 1 required + 2 Encores (Nero 7 Dec; research thread 12:24)
const MAX_FURY := 3
const ORTHO := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

func max_abstains() -> int:
	return D.ABSTAINS_PER_SEASON - (1 if oath else 0)

func setup(code: int, unlocked_species: Array, oath_of_hurt: bool = false) -> void:
	seed_code = code
	rng.seed = code
	oath = oath_of_hurt
	unlocked = unlocked_species.duplicate()
	day = 1
	abstains = max_abstains()
	over = false
	won = false
	touches = 0
	notes = 0
	abstained = 0
	gestures_today = 0
	log_lines.clear()
	cells.clear()
	for i in D.SIZE * D.SIZE:
		cells.append(_empty())
	for i in 3:
		var p := _random_empty()
		cells[_idx(p)] = {"type": "stone"}
	for sp in ["daisy", "fern"]:
		var p := _random_empty()
		cells[_idx(p)] = _new_plant(sp)
	seeds.clear()
	for sp in unlocked:
		seeds[sp] = 1 if D.is_flower(sp) else 2
	seeds["daisy"] = seeds.get("daisy", 0) + 1
	_pick_commission()
	_setup_neighbours()
	offer = {}
	say("Day 1. The Skulled Ones wish you a year of beautiful suffering.")
	say("Commission: %s, alive after the Long Frost." % commission.name)

# ---------------------------------------------------------------- helpers

func _empty() -> Dictionary:
	return {"type": "empty"}

## seed is a species id or a hybrid key "host+partner".
func _new_plant(seed: String) -> Dictionary:
	var sp := seed
	var graft := ""
	if "+" in seed:
		var p := seed.split("+")
		sp = p[0]
		graft = p[1]
	return {"type": "plant", "species": sp, "graft": graft, "form": "S", "still": 0, "water": 2,
		"wilt": 0, "scars": 0, "trim": 0, "coax": false, "touched": false, "lost": false, "fury": 0,
		"wins": 0, "warded": false, "pollen": -1}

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
	if log_lines.size() > 80:
		log_lines.pop_front()

static func is_flower(c: Dictionary) -> bool:
	return c.type == "plant" and D.SPECIES[c.species].kind == "flower"

static func form_name(c: Dictionary) -> String:
	var n: String = D.SPECIES[c.species].forms[c.form]
	if c.get("graft", "") != "":
		n += " (%s)" % D.cross_name(c.species + "+" + c.graft)
	return n

static func stage(c: Dictionary) -> int:
	match c.form:
		"S": return 0
		"A", "B", "BL": return 1
	return 2

static func traits(c: Dictionary) -> Array:
	var t: Array = []
	if D.SPECIES[c.species].has("trait"):
		t.append(D.SPECIES[c.species].trait)
	if c.get("graft", "") != "":
		t.append(D.SPECIES[c.graft].trait)
	return t

func _base(c: Dictionary) -> int:
	var b: int = D.SPECIES[c.species].base
	if c.get("graft", "") != "":
		b = maxi(b, D.SPECIES[c.graft].base)
	return b

func power(c: Dictionary) -> int:
	if c.get("passive", false) or is_flower(c):
		return 0
	var p: int = _base(c) + stage(c) * 2 + mini(c.scars, 2) + c.get("fury", 0) + c.get("riot", 0) + c.get("amp", 0)
	if c.get("band", "") == "pit":
		p += 1
	if c.water >= 2:
		p += 1
	return p

func thirst(c: Dictionary) -> int:
	var t: int = D.SPECIES[c.species].thirst
	if c.get("graft", "") != "":
		t = mini(t, D.SPECIES[c.graft].thirst)
	t += D.SEASON_THIRST[season()] - c.get("veil", 0)
	if oath and season() in [1, 3]:
		t += 1
	if "shade" in traits(c) and c.get("by_stone", false):
		t = 0
	# v0.9.2 (Nero's pick: grown plants need you less): adults drink 1 less, final and wild forms
	# drink nothing beside a furrow; a Doom band drinks 1 less
	if not is_flower(c) and stage(c) >= 1:
		t -= 1
		if stage(c) == 2 and c.get("by_furrow", false):
			t = 0
	if c.get("band", "") == "doom":
		t -= 1
	return maxi(0, t)

func furrows_beside(p: Vector2i) -> int:
	var n := 0
	for o in ORTHO:
		if inside(p + o) and at(p + o).type == "furrow":
			n += 1
	return n

## Free (not a gesture, not a touch): dig a furrow on an empty square, or fill one back in.
func can_dig(p: Vector2i) -> String:
	if over:
		return "The year is over."
	if not inside(p):
		return "Outside the garden."
	if not at(p).type in ["empty", "furrow"]:
		return "Furrows go on empty soil."
	if at(p).type == "empty" and furrow_count() >= MAX_FURROWS:
		return "%d furrows is all this garden can feed. Fill one in first (click it)." % MAX_FURROWS
	return ""

func furrow_count() -> int:
	var n := 0
	for c in cells:
		if c.type == "furrow":
			n += 1
	return n

func dig(p: Vector2i) -> bool:
	if can_dig(p) != "":
		return false
	if at(p).type == "furrow":
		cells[_idx(p)] = _empty()
		say("You filled the furrow back in.")
	else:
		cells[_idx(p)] = {"type": "furrow"}
		say("You dug a furrow. Tonight it pours the Cistern into the plants beside it.")
	_anthems()  # refresh who stands beside a furrow, so thirst and the plant card are right at once
	emit_signal("changed")
	return true

## The furrows pour, in reading order, 1 water to each plant beside them that isn't full,
## while the Cistern lasts. Returns p -> water given (also used by the forecast, on a copy).
func _irrigation(pool: int) -> Dictionary:
	var got := {}
	for y in D.SIZE:
		for x in D.SIZE:
			var f := Vector2i(x, y)
			if at(f).type != "furrow":
				continue
			for o in ORTHO:
				var q: Vector2i = f + o
				if pool <= 0 or not inside(q) or at(q).type != "plant":
					continue
				if at(q).water + got.get(q, 0) >= D.MAX_WATER:
					continue
				got[q] = got.get(q, 0) + 1
				pool -= 1
	return got

## Bands (Nero's pick: same-type plants touching): Pit +1 power, Doom -1 thirst,
## Grim +1 stillness a still night, Epic share water. Flowers never join a band.
func band_mates(p: Vector2i) -> Array:
	var out: Array = []
	var c := at(p)
	if c.type != "plant" or is_flower(c):
		return out
	for o in ORTHO:
		var q: Vector2i = p + o
		if inside(q) and at(q).type == "plant" and not is_flower(at(q)):
			for t in types_of(c):
				if t in types_of(at(q)):
					out.append(q)
					break
	return out

func _band_type(p: Vector2i) -> String:
	var m := band_mates(p)
	if m.is_empty():
		return ""
	for t in types_of(at(p)):
		if t in types_of(at(m[0])):
			return t
	return ""

func _is_stoneish(c: Dictionary) -> bool:
	return c.type == "stone" or (c.type == "plant" and c.species == "thistle" and c.form == "W")

func stones_beside(p: Vector2i) -> int:
	var n := 0
	for o in ORTHO:
		var q: Vector2i = p + o
		if inside(q) and _is_stoneish(at(q)):
			n += 1
	return n

func sheltered(p: Vector2i) -> bool:
	return stones_beside(p) >= 2

func still_needed(c: Dictionary) -> int:
	var sp: Dictionary = D.SPECIES[c.species]
	return sp.adult if stage(c) == 0 else sp.final

func adult_branch(p: Vector2i) -> String:
	var c := at(p)
	if is_flower(c):
		return "BL"
	var b := "A" if stones_beside(p) >= 1 else "B"
	if c.coax:
		b = "B" if b == "A" else "A"
	return b

## Text for the wild condition, used by the Herbarium and hover info.
func wild_ready(p: Vector2i, c: Dictionary) -> bool:
	match D.SPECIES[c.species].get("wild", ""):
		"grave":
			for o in ORTHO:
				if inside(p + o) and at(p + o).type == "grave":
					return true
			return false
		"fury3":
			return c.get("fury_night", c.get("fury", 0) + c.get("riot", 0)) >= 3
		"alone":
			for o in ORTHO:
				if inside(p + o) and at(p + o).type == "plant":
					return false
			return true
		"wins3":
			return c.get("wins", 0) >= 3
		"hemmed":
			for o in ORTHO:
				if inside(p + o) and at(p + o).type in ["empty", "furrow"]:  # v0.9.3: free furrows don't hem it in
					return false
			return true
		"dry":
			return c.water <= 0
	return false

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
		return "Three gestures today. The garden has had enough of you. End the day."
	if not inside(p):
		return "Outside the garden."
	var c := at(p)
	match g:
		"baptise", "sever":
			if c.type != "plant":
				return "Choose a plant."
		"coax":
			if c.type != "plant" or stage(c) != 0 or is_flower(c):
				return "Only plant seedlings can be coaxed."
		"sow":
			if c.type != "empty":
				return "Choose an empty square."
			if seeds.get(sp, 0) <= 0:
				return "No %s seeds left." % D.seed_label(sp)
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
			for o in ORTHO:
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
			say("You sowed a %s." % D.seed_label(sp))
		"stone":
			cells[_idx(p)] = {"type": "stone"}
			say("You raised a stone.")
		"uproot":
			var what: String = c.type if c.type in ["stone", "grave", "furrow"] else form_name(c)
			cells[_idx(p)] = _empty()
			say("You uprooted the %s." % what)
		"coax":
			c.coax = not c.coax
			c.still = 0
			say("You coaxed the %s. It will take the %s form." % [form_name(c), D.SPECIES[c.species].forms[adult_branch(p)]])
	_ripple(g, p)
	gestures_today += 1
	touches += 1
	emit_signal("changed")
	return true

## Sell an evolved plant at the Armoury: it counts as a gesture and a touch, and the collector
## digs it out like an Uproot (ripples the four diagonals). Returns the price, or 0 if refused.
func sell(p: Vector2i, price: int) -> int:
	if price <= 0 or can_do("uproot", p) != "":
		return 0
	var c := at(p)
	var what := form_name(c)
	cells[_idx(p)] = _empty()
	notes += price
	say("You sold the %s to a collector as a weapon: %d requisition notes." % [what, price])
	_ripple("uproot", p)
	gestures_today += 1
	touches += 1
	emit_signal("changed")
	return price

## A crate of ammunition: one seed, paid in requisition notes. A species you haven't unlocked
## joins this year's bag only. Returns false if you can't pay.
func buy_seed(sp: String, price: int) -> bool:
	if price > notes:
		return false
	notes -= price
	seeds[sp] = seeds.get(sp, 0) + 1
	if not sp in unlocked:
		unlocked.append(sp)
	say("You bought a crate of %s seeds, stamped AMMUNITION." % D.SPECIES[sp].common)
	emit_signal("changed")
	return true

## Neighbour trade (trade.gd): a seed leaves over the fence, or arrives from a friend's code.
## Neither is a gesture and neither touches the plot.
func give_seed(sp: String) -> bool:
	if seeds.get(sp, 0) <= 0:
		return false
	seeds[sp] -= 1
	say("You passed a %s seed over the fence to a friend." % D.seed_label(sp))
	emit_signal("changed")
	return true

func take_seed(sp: String) -> void:
	seeds[sp] = seeds.get(sp, 0) + 1
	if not "+" in sp and not sp in unlocked:
		unlocked.append(sp)
	say("A friend's %s seed came over the fence." % D.seed_label(sp))
	emit_signal("changed")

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
	abstained += 1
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
		if not is_flower(c):
			c.fury = mini(MAX_FURY, c.get("fury", 0) + 1)

# ---------------------------------------------------------------- flowers

## A blooming flower that was not touched today plays its anthem tonight.
func playing(c: Dictionary) -> bool:
	return is_flower(c) and c.form == "BL" and not c.touched

## Sets the anthem buffs (amp, riot, veil, ballad) and stone contact on every plant.
## Called before anything reads power or thirst, so forecasts and telegraphs agree.
func _anthems() -> void:
	for y in D.SIZE:
		for x in D.SIZE:
			var c := at(Vector2i(x, y))
			if c.type == "plant":
				c["amp"] = 0
				c["riot"] = 0
				c["veil"] = 0
				c["ballad"] = 0
				c["requiem"] = false
				c["by_stone"] = stones_beside(Vector2i(x, y)) >= 1
				c["by_furrow"] = furrows_beside(Vector2i(x, y)) >= 1
				c["band"] = _band_type(Vector2i(x, y))
	for y in D.SIZE:
		for x in D.SIZE:
			var p := Vector2i(x, y)
			var f := at(p)
			if not playing(f):
				continue
			for o in ORTHO:
				var q: Vector2i = p + o
				if not inside(q) or at(q).type != "plant":
					continue
				var c := at(q)
				match D.SPECIES[f.species].anthem:
					"power": c.amp = 1
					"fury": c.riot = 1
					"shade": c.veil = 1
					"still": c.ballad = 1
					"ward": c.requiem = true

func anthem_targets(p: Vector2i) -> Array:
	var out: Array = []
	for o in ORTHO:
		if inside(p + o) and at(p + o).type == "plant" and not is_flower(at(p + o)):
			out.append(p + o)
	return out

# ---------------------------------------------------------------- the night

## Pairs of touching plants that will contest tonight, for the telegraph.
## Each entry: {a: Vector2i, b: Vector2i or border key, winner: 0 a, 1 b, -1 tie}
func contests() -> Array:
	_anthems()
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
					if pit_truce and "pit" in types_of(c) and "pit" in types_of(at(q)):
						continue  # option D: Pit band mates keep a truce
					out.append(_contest(p, c, q, at(q)))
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

## v0.9.2: tonight's risk for every plant of yours, by playing the night on a copy (exact, like
## the grave forecast): p -> {wilt: wilts gained tonight, dies: buried tonight}.
func risk_forecast() -> Dictionary:
	var out := {}
	if over:
		return out
	var copy = get_script().new()
	_copy_switches(copy)
	copy.restore(snapshot())
	copy.seed_code = seed_code
	copy.commission = commission
	copy.discovered = discovered.duplicate()
	copy._night()
	for y in D.SIZE:
		for x in D.SIZE:
			var p := Vector2i(x, y)
			var c := at(p)
			if c.type != "plant":
				continue
			var n: Dictionary = copy.at(p)
			if n.type != "plant":
				out[p] = {"wilt": 1, "dies": true}
			elif n.get("wilt", 0) > c.get("wilt", 0):
				out[p] = {"wilt": n.wilt - c.wilt, "dies": false}
	return out

## The Struggle as the night will really play it: the Neighbours make their announced moves
## first (sow, feed, border growth), so their new or fed border plants are counted. Runs on a copy.
func tonight_contests() -> Array:
	var copy = get_script().new()
	_copy_switches(copy)
	copy.restore(snapshot())
	copy.seed_code = seed_code
	for n in copy.neighbours:
		copy._neighbour_turn(n)
	return copy.contests()

func _fights(c: Dictionary) -> bool:
	return c.type == "plant" and c.trim <= 0 and not is_flower(c)

static func types_of(c: Dictionary) -> Array:
	var t: Array = [D.SPECIES[c.species].type]
	if c.get("graft", "") != "" and D.SPECIES[c.graft].type != t[0]:
		t.append(D.SPECIES[c.graft].type)
	return t

## Metal type matchup (metal-genres.json v3): +1 if a's type beats b's, -1 if it falls to it,
## else 0. Hybrids take the best of their types. Both phases share this one rule.
static func matchup(a: Dictionary, b: Dictionary) -> int:
	var best := -99
	for ta in types_of(a):
		for tb in types_of(b):
			var m := 0
			if D.BEATS[ta] == tb:
				m = 1
			elif D.BEATS[tb] == ta:
				m = -1
			best = maxi(best, m)
	return best

func _contest(p: Vector2i, a: Dictionary, q: Vector2i, b: Dictionary) -> Dictionary:
	var pa := power(a)
	var pb := power(b)
	var ba := matchup(a, b)
	var bb := matchup(b, a)
	pa += ba
	pb += bb
	var w := -1
	if pa > pb:
		w = 0
	elif pb > pa:
		w = 1
	return {"a": p, "b": q, "winner": w, "diff": absi(pa - pb), "ta": ba, "tb": bb}

func _cell_of(e: Dictionary, side: int) -> Dictionary:
	if side == 0:
		return at(e.a)
	if e.has("border"):
		return _neighbour(e.border).border[e.bi]
	return at(e.b)

func _night() -> void:
	events.clear()
	deaths.clear()
	crosses.clear()
	anthems.clear()
	synergies.clear()
	for n in neighbours:
		_neighbour_turn(n)
	_anthems()
	for y in D.SIZE:
		for x in D.SIZE:
			var c := at(Vector2i(x, y))
			if playing(c):
				anthems.append({"pos": Vector2i(x, y), "species": c.species})
			if c.type == "plant" and not is_flower(c):
				var q := Vector2i(x, y)
				if c.get("amp", 0) > 0:
					synergies.append({"pos": q, "text": "+1 POWER (anthem)", "good": true})
				if c.get("riot", 0) > 0:
					synergies.append({"pos": q, "text": "+1 FURY (anthem)", "good": true})
				if c.get("veil", 0) > 0:
					synergies.append({"pos": q, "text": "-1 THIRST (anthem)", "good": true})
				if c.get("ballad", 0) > 0:
					synergies.append({"pos": q, "text": "+1 STILL (anthem)", "good": true})
				if "shade" in traits(c) and c.get("by_stone", false):
					synergies.append({"pos": q, "text": "SHADE: DRINKS NOTHING", "good": true})
				match c.get("band", ""):
					"pit": synergies.append({"pos": q, "text": "PIT BAND: +1 POWER", "good": true})
					"doom": synergies.append({"pos": q, "text": "DOOM BAND: -1 THIRST", "good": true})
					"grim":
						if not c.touched:
							synergies.append({"pos": q, "text": "GRIM BAND: +1 STILL", "good": true})
			if c.type == "plant":
				c["fury_night"] = c.get("fury", 0) + c.get("riot", 0)
	# the Struggle
	for e in contests():
		if e.winner == -1:
			continue
		var winner_c := _cell_of(e, e.winner)
		var loser := _cell_of(e, 1 - e.winner)
		if winner_c.type == "plant" and winner_c.get("fury", 0) + winner_c.get("riot", 0) > 0:
			winner_c["fury_win"] = true
		winner_c["wins"] = winner_c.get("wins", 0) + 1
		loser.water = maxi(0, loser.water - 1)
		loser.lost = true
		var lt := traits(loser)
		var wt := traits(winner_c)
		var wpos: Vector2i = e.a if e.winner == 0 else e.b
		var lpos: Vector2i = e.b if e.winner == 0 else e.a
		var tb: int = e.ta if e.winner == 0 else e.tb
		if tb > 0 and inside(wpos):
			synergies.append({"pos": wpos, "text": "TYPE EDGE +1", "good": true})
		if e.diff >= 3 and not "soft" in lt:
			loser.wilt += 1
		elif e.diff >= 3 and inside(lpos):
			synergies.append({"pos": lpos, "text": "SOFT: NO WILT", "good": true})
		if "venom" in wt:
			loser.wilt += 1
			if inside(lpos):
				synergies.append({"pos": lpos, "text": "VENOM: WILTS", "good": false})
		if "spite" in lt:
			winner_c.water = maxi(0, winner_c.water - 1)
			if inside(wpos):
				synergies.append({"pos": wpos, "text": "SPITE: -1 WATER", "good": false})
		if "bloodthirst" in wt:
			winner_c.water = mini(D.MAX_WATER, winner_c.water + 1)
			if inside(wpos):
				synergies.append({"pos": wpos, "text": "BLOODTHIRST: +1 WATER", "good": true})
	# v0.9.2: the furrows pour the Cistern, then Epic bands share water
	var poured := _irrigation(cistern)
	for q in poured:
		at(q).water += poured[q]
		cistern -= poured[q]
		synergies.append({"pos": q, "text": "+%d WATER (furrow)" % poured[q], "good": true})
	for y in D.SIZE:
		for x in D.SIZE:
			var p := Vector2i(x, y)
			var c := at(p)
			if c.get("band", "") != "epic" or c.water < 3:
				continue
			for q in band_mates(p):
				if at(q).water < 2 and c.water >= 3:
					c.water -= 1
					at(q).water += 1
					synergies.append({"pos": q, "text": "EPIC BAND: +1 WATER", "good": true})
	# thirst, wilting, scars, stillness, evolution
	var martyrs: Array = []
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
				if "martyr" in traits(c):
					martyrs.append(p)
				_bury(p, c.get("cause", "thirst"))
				continue
			c.erase("cause")
			if c.lost or c.get("fury_win", false):
				c.scars = mini(D.MAX_SCARS, c.scars + 1)
			c.erase("fury_win")
			if not c.touched:
				c.still += 1 + c.get("ballad", 0) + (1 if c.get("band", "") == "grim" else 0)
				c["calm"] = c.get("calm", 0) + 1  # untouched nights, ever (the Shout-Off timing window)
			_try_evolve(p, c)
			c.fury = 0  # Fury is spent in tonight's Struggle
			c.lost = false
			if c.trim > 0:
				c.trim -= 1
	for p in martyrs:
		for o in ORTHO:
			if inside(p + o) and at(p + o).type == "plant" and not is_flower(at(p + o)):
				at(p + o).scars = mini(D.MAX_SCARS, at(p + o).scars + 1)
				synergies.append({"pos": p + o, "text": "MARTYR: +1 SCAR", "good": true})
		say("A daisy died a martyr. Everything beside it is scarred with grief.")
	_pollinate()
	for c in cells:
		if c.type == "plant":
			c["touched_last"] = c.touched  # v0.9.5: the Frost still knows who was disturbed on the last day
			c.touched = false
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
	var rain: int = RAIN[season()] - (1 if oath and season() == 1 else 0)
	cistern = mini(CISTERN_MAX, cistern + maxi(0, rain))
	day += 1
	gestures_today = 0
	if day > D.YEAR_DAYS:
		_frost()
		return
	if day_in_season() == 1:
		abstains = max_abstains()
		say("%s begins. Your Abstains are restored." % season_name())
		say(season_line())
		if season() == 3:
			say("Winter. The Long Frost comes on the last night: every seedling and bud still unevolved will die.")
	emit_signal("changed")

## Untouched blooming flowers breed two different adult plants within 2 steps of them
## (the 12 squares a 2-step walk reaches, diagonals included), once per flower per year
## (Nero 7 Dec 18:47; before, the 4 squares beside it, once a season). The hybrid seed goes to your bag.
## v0.9.5: the hybrid this flower would seed tonight ("" if none): the test _pollinate runs, shown on the field.
func cross_preview(p: Vector2i) -> String:
	var f := at(p)
	if f.type != "plant" or not _can_cross(f):
		return ""
	var adults: Array = []
	for q in _cross_cells(p):
		if stage(at(q)) >= 1 and not at(q).species in adults:
			adults.append(at(q).species)
	if adults.size() < 2:
		return ""
	adults.sort_custom(func(a, b): return D.PLANTS.find(a) < D.PLANTS.find(b))
	return D.cross_name(D.cross_key(adults[0], adults[1]))

## Tuning switches ride along to the night copies, so forecasts match the rule being tested.
func _copy_switches(copy) -> void:
	copy.cross_diagonals = cross_diagonals
	copy.cross_buds = cross_buds
	copy.cross_cap = cross_cap
	copy.pit_truce = pit_truce
	copy.cross_reach = cross_reach
	copy.cross_yearly = cross_yearly
	copy.cross_diamond = cross_diamond

## A flower that can still seed a cross tonight: blooming and untouched (or an untouched bud
## when cross_buds is on), and under its cross cap for this season.
func _can_cross(f: Dictionary) -> bool:
	if not (playing(f) or (cross_buds and is_flower(f) and f.form == "S" and not f.touched)):
		return false
	if cross_yearly and f.get("pollen", -1) != -1:
		return false
	return f.get("pollen", -1) != season() or f.get("pollen_n", 1) < cross_cap

## The cells a flower can breed from: every square within cross_reach steps (the diamond),
## or with cross_reach 1 the four beside it, plus the diagonals when cross_diagonals is on.
func _cross_cells(p: Vector2i) -> Array:
	if cross_reach >= 2:
		var far: Array = []
		for dy in range(-cross_reach, cross_reach + 1):
			for dx in range(-cross_reach, cross_reach + 1):
				var r: Vector2i = p + Vector2i(dx, dy)
				if cross_diamond and absi(dx) + absi(dy) > cross_reach:
					continue  # option H: a diamond, 2 steps away counted along the rows, not the full square
				if r != p and inside(r) and at(r).type == "plant" and not is_flower(at(r)):
					far.append(r)
		return far
	var out: Array = anthem_targets(p).duplicate()
	if cross_diagonals:
		for d in [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(1, 1)]:
			var q: Vector2i = p + d
			if inside(q) and at(q).type == "plant" and not is_flower(at(q)):
				out.append(q)
	return out

func _pollinate() -> void:
	for y in D.SIZE:
		for x in D.SIZE:
			var p := Vector2i(x, y)
			var f := at(p)
			if not _can_cross(f):
				continue
			var adults: Array = []
			for q in _cross_cells(p):
				if stage(at(q)) >= 1 and not at(q).species in adults:
					adults.append(at(q).species)
			if adults.size() < 2:
				continue
			adults.sort_custom(func(a, b): return D.PLANTS.find(a) < D.PLANTS.find(b))
			var key := D.cross_key(adults[0], adults[1])
			seeds[key] = seeds.get(key, 0) + 1
			if f.get("pollen", -1) != season():
				f["pollen_n"] = 0
			f.pollen = season()
			f["pollen_n"] = f.get("pollen_n", 0) + 1
			var name := D.cross_name(key)
			var first := not discovered.has(name)
			discovered[name] = true
			crosses.append({"pos": p, "flower": f.species, "key": key, "name": name, "first": first, "bud": f.form == "S"})
			say("The %s sang the %s and the %s together: one %s seed." % [form_name(f), D.SPECIES[adults[0]].common, D.SPECIES[adults[1]].common, name])

func _try_evolve(p: Vector2i, c: Dictionary) -> void:
	var st := stage(c)
	if st == 2 or (is_flower(c) and st == 1):
		return
	if c.still < still_needed(c):
		return
	var before := form_name(c)
	var wild := false
	if st == 0:
		c.form = adult_branch(p)
	elif c.scars >= 1:
		c.form = c.form + "F"  # the grand forms come to those who struggled
	elif wild_ready(p, c):
		c.form = "W"  # the wild ones come to the unscarred who find something strange
		wild = true
	else:
		return
	c.still = 0
	var name := form_name(c)
	var first := not discovered.has(name)
	discovered[name] = true
	# every evolution shakes out one seed of its own kind (hybrids drop their hybrid seed)
	var sk: String = c.species + ("+" + c.graft if c.get("graft", "") != "" else "")
	seeds[sk] = seeds.get(sk, 0) + 1
	events.append({"pos": p, "species": c.species, "graft": c.get("graft", ""), "form": c.form, "name": name, "before": before, "first": first, "wild": wild, "seed": sk})
	say("%s became %s! It shook out a seed." % [before, name])
	if wild:
		_arrive(p, c)

## Wild forms change the garden when they arrive.
func _arrive(p: Vector2i, c: Dictionary) -> void:
	var a: String = D.SPECIES[c.species].get("arrive", "")
	for o in ORTHO:
		var q: Vector2i = p + o
		if not inside(q):
			continue
		var n := at(q)
		match a:
			"graves_to_stones":
				if n.type == "grave":
					cells[_idx(q)] = {"type": "stone"}
			"scar_around":
				if n.type == "plant" and not is_flower(n):
					n.scars = mini(D.MAX_SCARS, n.scars + 1)
			"drink_around":
				if n.type == "plant" and n.water > 0:
					n.water -= 1
					c.water = mini(D.MAX_WATER, c.water + 1)
			"calm_around":
				if n.type == "plant":
					n.still += 2
			"ward_around":
				if n.type == "plant":
					n.warded = true
	say(D.SPECIES[c.species].get("arrive_help", ""))

func _bury(p: Vector2i, cause: String) -> void:
	var c := at(p)
	var lines: Array = D.EPITAPHS[cause] + L.EPITAPHS_EXTRA.get(cause, [])
	var ep: String = lines[rng.randi_range(0, lines.size() - 1)]
	cells[_idx(p)] = {"type": "grave", "name": form_name(c), "epitaph": ep, "species": c.species}
	cistern = mini(CISTERN_MAX, cistern + GRAVE_WATER)
	synergies.append({"pos": p, "text": "+%d CISTERN (the dead drain)" % GRAVE_WATER, "good": true})
	deaths.append({"pos": p, "name": form_name(c), "epitaph": ep, "species": c.species, "cause": cause})
	say("Here lies the %s. %s" % [form_name(c), ep])

func _frost() -> void:
	var fl: Array = L.SEASON_LINES.get("frost_night", ["The Long Frost falls."])
	say(fl[seed_code % fl.size()])
	# v0.9.5: a flower disturbed on the last day stays silent through the Frost, so its Requiem wards nothing
	var hushed: Array = []
	for c in cells:
		if c.type == "plant" and is_flower(c) and c.get("touched_last", false):
			c.touched = true
			hushed.append(c)
	_anthems()
	for y in D.SIZE:
		for x in D.SIZE:
			var p := Vector2i(x, y)
			var c := at(p)
			if c.type == "plant" and stage(c) == 0:
				if c.get("warded", false) or c.get("requiem", false):
					say("The %s was warded. It survives the Frost, shivering." % form_name(c))
					continue
				_bury(p, "frost")
	for c in hushed:
		c.touched = false
	_anthems()  # recount bands and anthems without the frozen dead (the Shout-Off reads power())
	over = true
	won = false
	for c in cells:
		if c.type == "plant" and c.species == commission.species and c.form == commission.key:
			won = true
	var r := result()
	if won:
		say("The commission stands: %s survived the Frost. The Gods of Death nod, slowly." % commission.name)
	else:
		say("The commission failed. The Gods of Death are not angry. Only disappointed.")
	say("Survivors: %d. Grand forms: %d. Touches: %d." % [r.alive, r.grand, touches])
	emit_signal("changed")

## End-of-year numbers, for the result card and the judges.
func result() -> Dictionary:
	var r := {"alive": 0, "grand": 0, "wild": 0, "graves": 0, "scars": 0, "unbeaten": 0, "rarest": "", "touches": touches}
	var best := -1
	for c in cells:
		if c.type == "grave":
			r.graves += 1
		elif c.type == "plant":
			r.alive += 1
			r.scars += c.scars
			if stage(c) == 2:
				r.grand += 1
			if c.form == "W":
				r.wild += 1
			if not is_flower(c) and c.get("wins", 0) >= 3 and c.scars == 0:
				r.unbeaten += 1
			var rar: int = {"S": 0, "BL": 1, "A": 1, "B": 1, "AF": 3, "BF": 3, "W": 5}.get(c.form, 0) + (2 if c.get("graft", "") != "" else 0)
			if rar > best:
				best = rar
				r.rarest = form_name(c)
	return r

func _pick_commission() -> void:
	var pool: Array = []
	for sp in unlocked:
		if not D.is_flower(sp):
			pool.append(sp)
	if pool.is_empty():  # nothing non-flower unlocked: draw from every species rather than crash
		for k in D.SPECIES_ORDER:
			if not D.is_flower(k):
				pool.append(k)
	var sp: String = pool[rng.randi_range(0, pool.size() - 1)]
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
		if _event_lines(id, event).size() > 0:
			who.append(id)
	if who.is_empty():
		return []
	var id: String = who[(day + touches + event.length()) % who.size()]
	var lines: Array = _event_lines(id, event)
	return [id, lines[(day * 7 + touches + event.length()) % lines.size()]]

func _event_lines(id: String, event: String) -> Array:
	var a: Array = L.NEIGHBOUR_EVENT_LINES.get(id, {}).get(event, [])
	return a + PL.NEIGHBOUR_EVENT_LINES_EXTRA.get(id, {}).get(event, [])

## What a plant says when you Listen to it (free, unlimited). Varies with its state and the day.
func plant_talk(p: Vector2i, k: int) -> String:
	var c := at(p)
	if c.type != "plant":
		return ""
	var talk: Dictionary = PL.PLANT_TALK.get(c.species, {})
	var st := "seedling"
	if is_flower(c):
		st = "bud" if c.form == "S" else ("silenced" if c.touched else "bloom")
	elif c.water - thirst(c) < 0:
		st = "thirsty"
	elif c.get("fury", 0) >= 2:
		st = "furious"
	elif c.form == "W":
		st = "wild"
	elif stage(c) == 2:
		st = "final"
	elif c.scars > 0 and k % 2 == 1:
		st = "scarred"
	elif stage(c) == 1:
		st = "adult"
	var lines: Array = talk.get(st, talk.get("seedling", [""]))
	return lines[(k + day) % lines.size()]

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
		"touches": touches, "abstained": abstained, "oath": oath, "notes": notes, "cistern": cistern,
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
	cistern = s.get("cistern", cistern)
	log_lines = s.log.duplicate()
	unlocked = s.unlocked.duplicate()
	touches = s.get("touches", 0)
	abstained = s.get("abstained", 0)
	oath = s.get("oath", false)
	notes = s.get("notes", 0)
	events.clear()
	deaths.clear()
	crosses.clear()
	emit_signal("changed")

## What tonight would bring if the day ended after this gesture: used for the
## grave forecast. Runs the real rules on a copy, so preview and result agree.
## Read-only preview of tonight if you end the day now (for the Dusk panel and plant cards).
## fights: [cell_a, cell_b, favoured cell or (-1,-1) on a tie, border id or ""] (border fights have
## cell_b (-1,-1)); evolve: cells that evolve; thirsty: cells that die of thirst; deaths: every death
## as {pos, cause}; anthems: flower cells that will play.
func night_preview() -> Dictionary:
	var fights: Array = []
	for e in tonight_contests():
		var fav := Vector2i(-1, -1)
		if e.winner == 0:
			fav = e.a
		elif e.winner == 1:
			fav = e.b
		fights.append([e.a, e.b, fav, e.get("border", "")])
	var anth: Array = []
	for y in D.SIZE:
		for x in D.SIZE:
			if playing(at(Vector2i(x, y))):
				anth.append(Vector2i(x, y))
	var f := forecast("", Vector2i(-1, -1))
	var evolve: Array = []
	for ev in f.events:
		evolve.append(ev.pos)
	var thirsty: Array = []
	var died: Array = []
	for d in f.deaths:
		died.append({"pos": d.pos, "cause": d.get("cause", "")})
		if d.get("cause", "") == "thirst":
			thirsty.append(d.pos)
	return {"fights": fights, "evolve": evolve, "thirsty": thirsty, "deaths": died, "anthems": anth}

func forecast(g: String, p: Vector2i, sp: String = "") -> Dictionary:
	var copy = get_script().new()
	_copy_switches(copy)
	copy.restore(snapshot())
	copy.seed_code = seed_code
	copy.commission = commission
	copy.discovered = discovered.duplicate()
	if g != "" and copy.can_do(g, p, sp) == "":
		copy.act(g, p, sp)
	copy._night()
	return {"deaths": copy.deaths.duplicate(true), "events": copy.events.duplicate(true)}
