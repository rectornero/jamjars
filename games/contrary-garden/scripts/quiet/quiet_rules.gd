extends RefCounted
## The Quiet Plot (v0.11, Nero 8 Dec 13:16-13:18): a slow, real-time garden with no hurry.
## Plants grow by the minute, also while you are away; nothing ever dies or wilts. Touching plants
## of one type form a band and repaint the tiles under them; the tiles help their neighbours.
## Bands and grown plants sing on their own (the screen schedules songs while it is open; a heard
## song pays a little Mulch). Flowers between two grown plants breed hybrid seeds. The plot grows
## in extensions bought with Mulch. Requests over the fence wait until you get to them: they never
## expire, keep no streak and punish nothing. Pure rules, no drawing: the screen is quiet_screen.gd.

const D := preload("res://scripts/data.gd")

## Nero 14:29: "Titans need to occupy a titanic space: 4x4. Scale the rest accordingly. Fusions
## should also occupy a 2x2." The plot grows to fit. Statics so the size options can be compared.
const MAXW := 12
const MAXH := 16
## Plot sizes by extension tier, and the Mulch each extension costs.
static var SIZES: Array = [Vector2i(4, 4), Vector2i(6, 6), Vector2i(8, 8), Vector2i(12, 12), Vector2i(12, 16)]
const EXT_COST := [0, 20, 60, 150, 300]
## Growth points (1 a minute at the base rate) to grow up and to reach the final form.
const ADULT_G := 12.0
const FINAL_G := 60.0
const POLLEN_G := 180.0        # a flower's growth points per hybrid seed (about 3 hours)
const POUCH_MAX := 5           # hybrid seeds kept of one kind; past that the flower just rests
const TYPE_TILE := {"pit": "gravel", "doom": "moss", "grim": "fog", "epic": "stage"}
const TILE_NAME := {"gravel": "Mosh gravel", "moss": "Overgrowth moss", "fog": "Blight fog", "stage": "Choir stage", "soil": "Soil", "pond": "Pond"}
const TILE_HELP := {
	"gravel": "Mosh band ground: plants on it or beside it grow a quarter faster.",
	"moss": "Overgrowth band ground: holds water, so plants on it or beside it never go dry.",
	"fog": "Blight band ground: weather marks plants on it twice as often.",
	"stage": "Choir band ground: songs sung here pay double, and the band shares its water.",
	"soil": "Plain soil. Plants beside a pond (or in the rain) grow at full speed, dry ones at half.",
	"pond": "Water. Every plant within one step grows at full speed.",
}
const WEATHERS := ["clear", "rain", "frost", "thunder", "blood_moon"]
const WEATHER_W := [40, 25, 15, 10, 10]
const WEATHER_NAME := {"clear": "Clear sky", "rain": "Rain", "frost": "Frost", "thunder": "Thunder", "blood_moon": "Blood Moon"}
const WEATHER_HELP := {
	"clear": "Nothing special. A good day to do nothing.",
	"rain": "Every plant counts as watered.",
	"frost": "A plant that grows a stage now may keep a frosted look.",
	"thunder": "A plant reaching its final form now may turn wild.",
	"blood_moon": "A plant reaching its final form now may turn wild, or keep a blood-red look.",
}

var tier := 0
var cells: Array = []           # MAXW * MAXH: {"t": "soil"/"pond", "p": plant or {}}
var weather := "clear"
var weather_left := 300.0       # seconds of open play until the weather turns
var pouch := {}                 # hybrid seeds: key -> count (plain seeds are free and endless)
var requests: Array = []        # {id, kind, arg, n, reward, done}
var req_clock := 0.0            # seconds toward the next request (open or away)
var req_serial := 0
var stats := {"songs": 0, "band_songs": 0, "stage_songs": 0, "hybrids": 0, "finals": {}, "wild": 0, "looks": 0}
var seen_forms := {}            # "species:form" -> true (first time shows big)
var found_bands := {}           # flower band pattern key -> true (the Band Book)
var achieved := {}              # achievement id -> true (each one unlocks a Band Book hint)
var collected := 0              # requests collected, for the achievements
var rng := RandomNumberGenerator.new()
var events: Array = []          # filled by tick(): {"kind": "grow"/"final"/"wild"/"look"/"hybrid"/"request", ...}
## v0.11.2 (Nero 15:47 "delayed evolutions"): while hold is on (time away, dev skips) a plant that
## reaches a new stage does not change yet: it is marked "wait" and keeps growing. The screen plays
## the waiting stage-ups one by one after you come back (catch_up), spread out over a minute or two.
var hold := false
## v0.12 market day (Nero 15:47 "grown plants must be sold or combined"): every species has a price
## mood that drifts a little every 10 minutes (open or away) and leans back toward normal. Three
## traders quote for a grown plant, each with tastes. Selling pays Mulch; nothing is bought on chance.
var market := {}                # species -> price mood 0.6..1.6
var market_prev := {}           # the mood before the last drift (for the up/down arrows)
var market_clock := 0.0
## v0.12 deeper gardening: compost comes from pruning, weeding and lifting grown plants; feeding a
## plant with it gives a burst of growth. Free to make, never needed.
var compost := 0
## v0.13 (Nero 17:16): seeds are limited outside dev mode. They come as 3★ seed packets from the
## Merch Stand (3 seeds each), from requests (2), from selling grown plants (1), and a lifted
## seedling gives its seed back. unlimited = dev mode or "Open the greenhouse".
var seeds := {}                 # species -> seeds in the bag
var packets := {}               # species -> seed packets already counted from the gacha
var unlimited := true           # the screen sets it (dev mode or the greenhouse); rules-only tests keep seeds free
var dev_seeds := false
## Nero 17:35 (first Quiet Plot version = grow + merge + fusion): the later systems stay in the code
## behind these switches, off. Tests turn them on to keep them honest.
var feat := {"market": false, "bands": false, "aura": false}
var fusions_found := {}         # fusion id -> true (the Fusion Tree book)
var mulch_due := 0              # Mulch earned in the plot (merge bonus, time, tending); the screen pays it out
var trickle := 0.0              # seconds of plot time toward the next Mulch from time passing
var tended := 0                 # thirsty plants watered, toward the next Mulch from tending
var stories := {}               # Skulled Ones vignette id -> true (unlocked)
var gifts_in := {}              # friend codes already taken (code -> true)
var gift_serial := 0
const TRICKLE_S := 3.0 * 3600.0 # one Mulch per three hours of plot time, open or away, never capped
const TEND_N := 5               # five thirsty plants watered = one Mulch
const STARTER := {"daisy": 3, "thistle": 3, "fern": 2, "amp_lily": 2, "riot_poppy": 2}
const PACKET := 3
## v0.13 merge ladder (Nero 17:16-17:17 "bigger and bigger and BIGGER... up to PLANT GODS OF
## DESTRUCTION"): drag a plant onto an identical one (same species, same level) and they become one
## at the next level. Levels: 0 seedling, 1 grown, 2 final (a flower's bloom counts as 2), then
## 3 Titan (1 tile, drawn big), 4 Colossus (2x2 tiles), 5 Plant God of Destruction (3x3 tiles).
## Big ones lift the plants around them (aura) and sell for a fortune.
const TIER_NAME := {3: "Titan", 4: "Colossus", 5: "Plant God of Destruction"}
static var TIER_FOOT: Dictionary = {3: 4, 4: 6, 5: 8}   # DECIDED Nero 14:53 (option A)
## Hybrids and fusions (anything with two parents) stand on 2x2.
static var FUSION_FOOT := 2
const TIER_AURA := {3: [1, 0.25], 4: [2, 0.5], 5: [3, 1.0]}
const LVL_PRICE := [0, 4, 10, 30, 90, 300]
## Nero 17:18: reaching a God "must take years". A Titan must ripen 14 days of growth and a Colossus
## a full year of growth before they can merge again (growth points: 1 a minute at full speed, so
## care and auras shorten it; nothing is lost if you stop). A God needs 2 Colossi = 4 Titans = 8
## final forms, and 9 free squares. Time away counts, so it's patience, never pressure.
const TITAN_AT := 40
const RIPE_G := {3: 14.0 * 1440.0, 4: 365.0 * 1440.0}
const COMPOST_MAX := 30
const FEED_G := 8.0

func _init() -> void:
	rng.randomize()
	cells.clear()
	for i in MAXW * MAXH:
		cells.append({"t": "soil", "p": {}})
	cells[_i(Vector2i(0, 0))].t = "pond"

# ------------------------------------------------------------------ geometry

func size() -> Vector2i:
	return SIZES[tier]

func _i(p: Vector2i) -> int:
	return p.y * MAXW + p.x

func inside(p: Vector2i) -> bool:
	var s := size()
	return p.x >= 0 and p.y >= 0 and p.x < s.x and p.y < s.y

func at(p: Vector2i) -> Dictionary:
	return cells[_i(p)]

func plant(p: Vector2i) -> Dictionary:
	return cells[_i(p)].p if inside(p) else {}

func squares() -> Array:
	var out: Array = []
	var s := size()
	for y in s.y:
		for x in s.x:
			out.append(Vector2i(x, y))
	return out

const N4 := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const N8 := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(-1, -1)]

# ------------------------------------------------------------------ plants

static func new_plant(seed: String) -> Dictionary:
	var sp := seed
	var graft := ""
	if "+" in seed:
		var parts := seed.split("+")
		sp = parts[0]
		graft = parts[1]
	return {"type": "plant", "species": sp, "graft": graft, "form": "S", "g": 0.0, "look": "", "pollen": 0.0,
		"water_t": 0.0, "scars": 0, "still": 0, "calm": 0, "water": 1}

static func is_flower(c: Dictionary) -> bool:
	return D.is_flower(c.get("species", ""))

static func stage(c: Dictionary) -> int:
	match c.get("form", "S"):
		"S": return 0
		"A", "B", "BL": return 1
	return 2

static func form_name(c: Dictionary) -> String:
	if c.has("fusion"):
		return str(FUSIONS[c.fusion].name)
	if c.get("graft", "") != "":
		return D.cross_name(c.species + "+" + c.graft) + ("" if stage(c) < 2 else " (final)")
	var nm: String = D.SPECIES[c.species].forms.get(c.form, c.species)
	return nm

func ptype(c: Dictionary) -> String:
	return D.SPECIES[c.species].type

## Growth points still to go before the next stage (0 when it is done growing).
func to_next(c: Dictionary) -> float:
	if is_flower(c):
		return maxf(0.0, ADULT_G - c.g) if c.form == "S" else 0.0
	match stage(c):
		0: return maxf(0.0, ADULT_G - c.g)
		1: return maxf(0.0, FINAL_G - c.g)
	return 0.0

# ------------------------------------------------------------------ actions (all free, all undoable by hand)

func can_sow(p: Vector2i) -> bool:
	return inside(p) and at(p).t == "soil" and at(p).p.is_empty() and not at(p).has("under")

## True while a plain seed of this species is in the bag (always, in dev mode or the greenhouse).
func has_seed(seed: String) -> bool:
	if "+" in seed:
		return pouch.get(seed, 0) > 0
	return unlimited or dev_seeds or int(seeds.get(seed, 0)) > 0

func seed_count(seed: String) -> int:
	if "+" in seed:
		return int(pouch.get(seed, 0))
	return int(seeds.get(seed, 0))

func add_seeds(sp: String, n: int) -> void:
	seeds[sp] = int(seeds.get(sp, 0)) + n

func sow(p: Vector2i, seed: String) -> bool:
	if not can_sow(p) or not has_seed(seed):
		return false
	var np := new_plant(seed)
	if new_foot(np) > 1 and _room(p, new_foot(np), []).x < 0:
		return false
	if "+" in seed:
		fusions_found[seed] = true
		pouch[seed] -= 1
		if pouch[seed] <= 0:
			pouch.erase(seed)
	elif not (unlimited or dev_seeds):
		seeds[seed] = int(seeds.get(seed, 0)) - 1
	place(p, np)
	var sw: Dictionary = stats.get("sown", {})
	sw[seed] = true
	stats["sown"] = sw
	return true

## Lift a plant out. A hybrid goes back in the pouch as a seed; nothing else is lost or paid.
func dig(p: Vector2i) -> bool:
	p = anchor(p)
	if not inside(p) or at(p).p.is_empty():
		return false
	var c: Dictionary = at(p).p
	if c.graft != "":
		var k: String = c.species + "+" + c.graft
		pouch[k] = pouch.get(k, 0) + 1
	if stage(c) >= 1:
		add_compost(2)
	elif c.graft == "":
		add_seeds(c.species, 1)
	_clear_foot(p)
	at(p).p = {}
	return true

func add_compost(n: int) -> void:
	compost = clampi(compost + n, 0, COMPOST_MAX)

## Feeds a growing plant one compost: FEED_G growth points at once (the stage-up follows as usual).
func feed(p: Vector2i) -> bool:
	var c := plant(p)
	if c.is_empty() or compost <= 0 or to_next(c) <= 0.0 or c.get("wait", false):
		return false
	compost -= 1
	c.g += FEED_G
	stats["fed"] = int(stats.get("fed", 0)) + 1
	return true

## Growth points from a garden event (a mosh, a pruning), same as feeding but free.
func boost(p: Vector2i, pts: float) -> void:
	var c := plant(p)
	if not c.is_empty() and to_next(c) > 0.0 and not c.get("wait", false):
		c.g += pts

## A splash from the can: full speed for 20 minutes, wherever it stands.
func water(p: Vector2i) -> bool:
	var c := plant(p)
	if c.is_empty():
		return false
	if c.water_t <= 0.0 and not _wet(p, tiles(), {}):
		tended += 1
		if tended >= TEND_N:
			tended = 0
			mulch_due += 1
	c.water_t = maxf(c.water_t, 20.0 * 60.0)
	return true

func ponds() -> int:
	var n := 0
	for q in squares():
		if at(q).t == "pond":
			n += 1
	return n

func pond_limit() -> int:
	return 1 + tier

func toggle_pond(p: Vector2i) -> String:
	if inside(p) and at(p).has("under"):
		return "occupied"
	if not inside(p):
		return "outside"
	var cl: Dictionary = at(p)
	if cl.t == "pond":
		if ponds() <= 1:
			return "last"
		cl.t = "soil"
		return "filled"
	if not cl.p.is_empty():
		return "occupied"
	if ponds() >= pond_limit():
		return "limit"
	cl.t = "pond"
	return "dug"

func next_cost() -> int:
	return EXT_COST[tier + 1] if tier + 1 < SIZES.size() else -1

func extend(mulch: int) -> int:
	var c := next_cost()
	if c < 0 or mulch < c:
		return -1
	tier += 1
	return c

# ------------------------------------------------------------------ the garden's own logic

## Bands: grown non-flower plants of one type touching edge to edge, two or more.
func bands() -> Array:
	if not feat.bands:
		return []
	var seen := {}
	var out: Array = []
	for q in squares():
		var c := plant(q)
		if c.is_empty() or is_flower(c) or stage(c) < 1 or seen.has(q):
			continue
		var ty := ptype(c)
		var group: Array = []
		var stack: Array = [q]
		seen[q] = true
		while not stack.is_empty():
			var a: Vector2i = stack.pop_back()
			group.append(a)
			for d in N4:
				var b: Vector2i = a + d
				var cb := plant(b)
				if not seen.has(b) and not cb.is_empty() and not is_flower(cb) and stage(cb) >= 1 and ptype(cb) == ty:
					seen[b] = true
					stack.append(b)
		if group.size() >= 2:
			out.append({"type": ty, "cells": group})
	return out

## The ground each square shows: a band repaints the squares under its members.
func tiles() -> Dictionary:
	var out := {}
	for q in squares():
		out[q] = at(q).t
	for b in bands():
		for q in b.cells:
			out[q] = TYPE_TILE[b.type]
	return out

func _wet(q: Vector2i, tl: Dictionary, epic_wet: Dictionary) -> bool:
	var c := plant(q)
	if weather == "rain" or (not c.is_empty() and c.water_t > 0.0) or epic_wet.has(q):
		return true
	if tl.get(q, "") == "moss":
		return true
	for d in N8:
		var t: String = tl.get(q + d, "")
		if t == "pond" or (t == "moss" and d in N4):
			return true
	return false

## Growth points a minute for the plant at q right now, with the reasons (for the info card).
func rate(q: Vector2i, tl: Dictionary = {}, epic_wet: Dictionary = {}, band_of: Dictionary = {}) -> Dictionary:
	if tl.is_empty():
		tl = tiles()
		var info := _band_info()
		epic_wet = info.epic_wet
		band_of = info.band_of
	var c := plant(q)
	var r := 1.0
	var why: Array = []
	if _wet(q, tl, epic_wet):
		why.append("watered")
	else:
		r *= 0.5
		why.append("dry: half speed (a pond within one step fixes it)")
	if band_of.has(q):
		r *= 1.5
		why.append("in a band: +50%")
	var gravel: bool = tl.get(q, "") == "gravel"
	for d in N4:
		if tl.get(q + d, "") == "gravel":
			gravel = true
	if gravel:
		r *= 1.25
		why.append("mosh gravel: +25%")
	var fb_boost := 0
	for fb in _fb_cache:
		if q in fb.cells:
			continue
		for d in N4:
			if (q + d) in fb.cells:
				fb_boost = maxi(fb_boost, fb.cells.size())
	if fb_boost > 0:
		r *= 1.0 + 0.25 * fb_boost
		why.append("beside a flower band: +%d%%" % (25 * fb_boost))
	var aura := 0.0
	for a in squares():
		var big := plant(a)
		if big.is_empty() or lvl(big) < 3 or a == q:
			continue
		var ar: Array = TIER_AURA[lvl(big)]
		var k := foot(big)
		var dx := maxi(0, maxi(a.x - q.x, q.x - (a.x + k - 1)))
		var dy := maxi(0, maxi(a.y - q.y, q.y - (a.y + k - 1)))
		if maxi(dx, dy) <= int(ar[0]):
			aura = maxf(aura, float(ar[1]))
	if aura > 0.0 and feat.aura:
		r *= 1.0 + aura
		why.append("a giant's aura: +%d%%" % roundi(aura * 100.0))
	if not c.is_empty() and is_flower(c) and c.form == "BL":
		why.append("in bloom")
	return {"rate": r, "why": why}

var _fb_cache: Array = []

func _band_info() -> Dictionary:
	_fb_cache = flower_bands()
	var band_of := {}
	var epic_wet := {}
	var tl := tiles()
	for b in bands():
		for q in b.cells:
			band_of[q] = b
		if b.type == "epic":
			var any := false
			for q in b.cells:
				if _wet(q, tl, {}):
					any = true
			if any:
				for q in b.cells:
					epic_wet[q] = true
	return {"band_of": band_of, "epic_wet": epic_wet, "tiles": tl}

## Moves time on by dt seconds. live = the screen is open (weather turns only then).
func tick(dt: float, live := true) -> void:
	# long absences move in coarser steps: growth is smooth and nothing can die, so it's safe
	var left := dt
	while left > 0.0:
		var step := left
		if left > 600.0:
			step = 60.0 if left < 6 * 3600.0 else (300.0 if left < 2 * 86400.0 else 1200.0)
		_step(minf(step, left), live)
		left -= step

func _step(dt: float, live: bool) -> void:
	var info := _band_info()
	var tl: Dictionary = info.tiles
	for q in squares():
		var c := plant(q)
		if c.is_empty():
			continue
		var r: float = rate(q, tl, info.epic_wet, info.band_of).rate
		var before := stage(c)
		c.g += r * dt / 60.0
		if lvl(c) >= 3:
			c["rg"] = float(c.get("rg", 0.0)) + r * dt / 60.0
		c.water_t = maxf(0.0, c.water_t - dt)
		if hold and due(c) > 0:
			c["wait"] = true
		if not c.get("wait", false):
			_grow_up(q, c, before, tl)
		if is_flower(c) and c.form == "BL":
			_pollinate(q, c, r * dt / 60.0)
	if not live:   # Nero 18:51: only time away fills it (the rested bonus), no clock while you play
		holy_clock += dt
	while holy_clock >= HOLY_EVERY:
		holy_clock -= HOLY_EVERY
		add_holy(1)
	if live:
		weather_left -= dt
		if weather_left <= 0.0:
			_turn_weather()
	_check_flower_bands()
	check_achievements()
	check_stories()
	market_clock += dt
	while market_clock >= 600.0:
		market_clock -= 600.0
		_drift_market()
	trickle += dt
	while trickle >= TRICKLE_S:
		trickle -= TRICKLE_S
		mulch_due += 1
	req_clock += dt
	if req_clock >= 360.0:
		req_clock = 0.0
		if requests.size() < 3:
			add_request()
	check_requests()

## How many stage-ups this plant has earned but not shown yet (0, 1 or 2).
static func due(c: Dictionary) -> int:
	if c.is_empty():
		return 0
	if D.is_flower(c.get("species", "")):
		return 1 if c.form == "S" and c.g >= ADULT_G else 0
	match stage(c):
		0: return (1 if c.g >= ADULT_G else 0) + (1 if c.g >= FINAL_G else 0)
		1: return 1 if c.g >= FINAL_G else 0
	return 0

## The squares whose plants wait to show a stage-up.
func waiting() -> Array:
	var out: Array = []
	for q in squares():
		if plant(q).get("wait", false):
			out.append(q)
	return out

## Plays one waiting stage-up now (the screen calls it on its own schedule). Returns true while
## the plant still has another one waiting (a seedling that went straight past adult while away).
func catch_up(q: Vector2i) -> bool:
	var c := plant(q)
	if c.is_empty():
		return false
	var tl := tiles()
	if due(c) > 0:
		_grow_up(q, c, stage(c), tl)
	if due(c) > 0:
		c["wait"] = true
		return true
	c.erase("wait")
	_check_flower_bands()
	check_achievements()
	return false

func _grow_up(q: Vector2i, c: Dictionary, before: int, tl: Dictionary) -> void:
	if is_flower(c):
		if c.form == "S" and c.g >= ADULT_G:
			c.form = "BL"
			stats["blooms"] = int(stats.get("blooms", 0)) + 1
			_reached(q, c, "grow", tl)
		return
	if before == 0 and c.g >= ADULT_G:
		# a plant that grows up beside water takes the calm line (A), anything else the loud one (B)
		var calm := false
		for d in N8:
			if tl.get(q + d, "") == "pond":
				calm = true
		c.form = "A" if calm else "B"
		_reached(q, c, "grow", tl)
	elif before == 1 and c.g >= FINAL_G:
		var wild_odds := 0.35 if weather in ["thunder", "blood_moon"] else 0.0
		if tl.get(q, "") == "fog":
			wild_odds *= 2.0
		if rng.randf() < wild_odds:
			c.form = "W"
			stats.wild += 1
			events.append({"kind": "wild", "at": q})
		else:
			c.form = c.form + "F"
		var fin: Dictionary = stats.finals
		fin[c.species] = fin.get(c.species, 0) + 1
		_reached(q, c, "final", tl)

func _reached(q: Vector2i, c: Dictionary, kind: String, tl: Dictionary) -> void:
	var odds := 0.0
	if weather == "frost":
		odds = 0.3
	elif weather == "blood_moon":
		odds = 0.25
	if tl.get(q, "") == "fog":
		odds *= 2.0
	if c.look == "" and rng.randf() < odds:
		c.look = "frost" if weather == "frost" else "blood"
		stats.looks += 1
		events.append({"kind": "look", "at": q, "look": c.look})
	var key := "%s:%s" % [c.species, c.form]
	events.append({"kind": kind, "at": q, "first": not seen_forms.has(key)})
	seen_forms[key] = true

## A flower in bloom between two different grown plant species slowly seeds their hybrid.
func _pollinate(q: Vector2i, c: Dictionary, g: float) -> void:
	var pair := cross_pair(q)
	if pair.is_empty() or pouch.get(D.cross_key(pair[0], pair[1]), 0) >= POUCH_MAX:
		return
	c.pollen += g
	if c.pollen >= POLLEN_G:
		c.pollen = 0.0
		var k := D.cross_key(pair[0], pair[1])
		pouch[k] = pouch.get(k, 0) + 1
		stats.hybrids += 1
		events.append({"kind": "hybrid", "at": q, "seed": k})

func cross_pair(q: Vector2i) -> Array:
	var sp: Array = []
	for d in N4:
		var b := plant(q + d)
		if not b.is_empty() and not is_flower(b) and stage(b) >= 1 and b.graft == "" and not b.species in sp:
			sp.append(b.species)
	return [sp[0], sp[1]] if sp.size() >= 2 else []

func _turn_weather() -> void:
	var tot := 0
	for w in WEATHER_W:
		tot += w
	var r := rng.randi_range(1, tot)
	var pick := "clear"
	for i in WEATHERS.size():
		r -= WEATHER_W[i]
		if r <= 0:
			pick = WEATHERS[i]
			break
	weather = pick
	weather_left = rng.randf_range(240.0, 420.0)
	events.append({"kind": "weather", "weather": weather})

# ------------------------------------------------------------------ flower bands and the Band Book
## Nero 13:21: flower bands are special arts that cover several tiles. Blooming flowers touching edge
## to edge in one of the Band Book's patterns become a band: the first time, the screen plays the
## merge (they move together, the band's full-screen art, then the joined small version).
## Nero 13:23: the same flowers in another shape, or in other numbers, make a different band. So a
## pattern is a SHAPE plus HOW MANY OF EACH FLOWER: duo (2), line or corner (3), line, square or
## bent (4), with any mix of the five flowers. That is 15 + 70 + 210 = 295 bands in the book.
const FLOWER_ADJ := {"amp_lily": "Droning", "riot_poppy": "Rioting", "hush_tulip": "Veiled", "ballad_iris": "Glamorous", "requiem_orchid": "Funereal"}
const FLOWER_NOUN := {"amp_lily": "Amplifiers", "riot_poppy": "Rioters", "hush_tulip": "Widows", "ballad_iris": "Heartbreakers", "requiem_orchid": "Mourners"}
const SHAPE_WORD := {"duo": "Duo", "line3": "Procession", "corner": "Huddle", "line4": "Lineup", "square": "Coven", "bent": "Mosh"}
const SHAPE_NAME := {"duo": "two side by side", "line3": "three in a line", "corner": "three in a corner", "line4": "four in a line", "square": "four in a square", "bent": "four in a bend (L, T or S)"}
const SHAPES_BY_SIZE := {2: ["duo"], 3: ["line3", "corner"], 4: ["line4", "square", "bent"]}

static func shape_of(cells: Array) -> String:
	var xs := {}
	var ys := {}
	for c in cells:
		xs[c.x] = true
		ys[c.y] = true
	match cells.size():
		2: return "duo"
		3: return "line3" if xs.size() == 1 or ys.size() == 1 else "corner"
		4:
			if xs.size() == 1 or ys.size() == 1:
				return "line4"
			return "square" if xs.size() == 2 and ys.size() == 2 else "bent"
	return ""

static func band_key(shape: String, species: Array) -> String:
	var a := species.duplicate()
	a.sort()
	return shape + ":" + "+".join(a)

static func _multisets(n: int, from: int) -> Array:
	if n == 0:
		return [[]]
	var out: Array = []
	for i in range(from, D.FLOWERS.size()):
		for rest in _multisets(n - 1, i):
			out.append([D.FLOWERS[i]] + rest)
	return out

static var _all_cache: Array = []

## Every pattern in the Band Book, in book order (by size, then shape, then flowers).
static func all_patterns() -> Array:
	if not _all_cache.is_empty():
		return _all_cache
	for n in [2, 3, 4]:
		for sh in SHAPES_BY_SIZE[n]:
			for ms in _multisets(n, 0):
				_all_cache.append(band_key(sh, ms))
	return _all_cache

static func key_species(key: String) -> Array:
	return Array(key.split(":")[1].split("+"))

static func key_shape(key: String) -> String:
	return key.split(":")[0]

static func band_name(key: String) -> String:
	var sp := key_species(key)
	var count := {}
	for x in sp:
		count[x] = count.get(x, 0) + 1
	var lead: String = sp[0]
	for x in count:
		if count[x] > count[lead]:
			lead = x
	var other: String = lead
	for x in sp:
		if x != lead:
			other = x
	var num := ""
	if count.size() == 1:
		num = ["", "", "Twin ", "Triple ", "Quadruple "][sp.size()]
	return "The %s%s %s %s" % [num, FLOWER_ADJ[other], FLOWER_NOUN[lead], SHAPE_WORD[key_shape(key)]]

static func band_genre(key: String) -> String:
	var g: Array = []
	for x in key_species(key):
		var gn: String = D.SPECIES[x].genre.split(" (")[0]
		if not gn in g:
			g.append(gn)
	return " meets ".join(g)

static func band_members(key: String) -> String:
	var count := {}
	for x in key_species(key):
		count[x] = count.get(x, 0) + 1
	var parts: Array = []
	for x in count:
		parts.append(("%d %s" % [count[x], D.SPECIES[x].common]) if count[x] > 1 else D.SPECIES[x].common)
	return "%s, %s" % [" + ".join(parts), SHAPE_NAME[key_shape(key)]]

## What a flower band does for the plot (by size): it sings more often and helps the plants around it.
static func band_help(key: String) -> String:
	var n := key_species(key).size()
	return "Plants touching it grow %d%% faster. It sings often and pays %d Mulch a song." % [25 * n, 2 * n]

## Flower bands standing now: [{key, cells}]. A group outside the book's patterns is just flowers.
func flower_bands() -> Array:
	if not feat.bands:
		return []
	var seen := {}
	var out: Array = []
	for q in squares():
		var c := plant(q)
		if c.is_empty() or not is_flower(c) or c.form != "BL" or seen.has(q):
			continue
		var group: Array = []
		var stack: Array = [q]
		seen[q] = true
		while not stack.is_empty():
			var a: Vector2i = stack.pop_back()
			group.append(a)
			for d in N4:
				var b: Vector2i = a + d
				var cb := plant(b)
				if not seen.has(b) and not cb.is_empty() and is_flower(cb) and cb.form == "BL":
					seen[b] = true
					stack.append(b)
		if group.size() < 2 or group.size() > 4:
			continue
		var sp: Array = []
		for g in group:
			sp.append(plant(g).species)
		out.append({"key": band_key(shape_of(group), sp), "cells": group})
	return out

func _check_flower_bands() -> void:
	for fb in flower_bands():
		if not found_bands.has(fb.key):
			found_bands[fb.key] = true
			events.append({"kind": "flower_band", "key": fb.key, "cells": fb.cells})

## Achievements: plain milestones. Each one reached unlocks one Band Book hint. No dates, no streaks.
const ACHIEVEMENTS := [
	["first_song", "First song", "Hear a plant sing."],
	["first_band", "Garage band", "Hear a band sing."],
	["first_final", "All grown up", "Grow any plant to its final form."],
	["first_bloom", "Opening night", "Get a flower to bloom."],
	["first_hybrid", "Over the fence", "Breed a hybrid seed."],
	["first_flower_band", "Flower power chord", "Form a flower band."],
	["extend", "More room", "Extend the plot once."],
	["songs_25", "Regulars", "Hear 25 songs."],
	["wild", "Something in the storm", "See a final form turn wild."],
	["look", "Weathered", "Get a frosted or blood-red look."],
	["requests_3", "Good neighbour", "Collect 3 requests."],
	["four_types", "Full lineup", "Hear a band of each of the four types."],
	["flower_bands_5", "Festival", "Find 5 flower bands."],
	["full_size", "Estate", "Extend the plot to full size."],
	["first_sale", "Market day", "Sell a grown plant over the fence."],
	["first_merge", "Supergroup", "Merge two grown plants of one kind."],
	["titan", "Titan", "Merge two final forms into a Titan."],
	["god", "Plant God of Destruction", "Merge your way to the top of the ladder. (A long, long road.)"],
	["god_legend", "Legend Among Gods", "Raise a plant to Plant God of Destruction while it wears a Legend skin from the Wardrobe."],
	["encore", "Encore", "Watch a plant sing on stage."],
	["first_fusion", "Crossover", "Fuse two different grown plants."],
	["fusions_5", "Family tree", "Find 5 fusions."],
	["second_ring", "Concept album", "Find a fusion of the second ring."],
	["plus_20", "Heavy bud", "Grow a bud that carries +20 or more."],
]
const LATER_ACH := ["first_band", "first_flower_band", "four_types", "flower_bands_5", "first_sale"]

## The achievements this version can reach (band and market ones wait with their systems).
func achievements_live() -> Array:
	return ACHIEVEMENTS.filter(func(a): return feat.bands or not a[0] in LATER_ACH)

func check_achievements() -> void:
	var bt: Dictionary = stats.get("band_types", {})
	var bloom := false
	for q in squares():
		var c := plant(q)
		if not c.is_empty() and is_flower(c) and c.form == "BL":
			bloom = true
	var finals := 0
	for k in stats.finals:
		finals += int(stats.finals[k])
	var met := {
		"first_song": stats.songs >= 1, "first_band": stats.band_songs >= 1, "first_final": finals >= 1,
		"first_bloom": bloom or stats.get("blooms", 0) > 0, "first_hybrid": stats.hybrids >= 1,
		"first_flower_band": found_bands.size() >= 1, "extend": tier >= 1, "songs_25": stats.songs >= 25,
		"wild": stats.wild >= 1, "look": stats.looks >= 1, "requests_3": collected >= 3,
		"four_types": bt.size() >= 4, "flower_bands_5": found_bands.size() >= 5, "full_size": tier >= SIZES.size() - 1,
		"first_sale": int(stats.get("sold", 0)) >= 1, "first_merge": int(stats.get("merges", 0)) >= 1,
		"titan": int(stats.get("top_tier", 0)) >= 3, "god": int(stats.get("top_tier", 0)) >= 5, "god_legend": bool(stats.get("god_legend", false)), "encore": int(stats.get("performs", 0)) >= 1,
		"first_fusion": int(stats.get("fusions", 0)) >= 1, "fusions_5": fusions_found.size() >= 5,
		"second_ring": path_rank("collector") >= 4, "plus_20": _max_plus() >= 20,
	}
	for a in ACHIEVEMENTS:
		if met.get(a[0], false) and not achieved.has(a[0]):
			achieved[a[0]] = true
			events.append({"kind": "achievement", "id": a[0], "name": a[1]})

## How many Band Book hints are open: one per Merch Stand pull and one per achievement.
func hints_open(pulls: int) -> int:
	return pulls + achieved.size()

## The patterns not found yet, in the order their hints open (a fixed shuffle, so hints feel varied).
static var _hint_cache: Array = []

static func hint_order() -> Array:
	if not _hint_cache.is_empty():
		return _hint_cache
	var all := all_patterns()
	var out: Array = _hint_cache
	var i := 0
	for n in all.size():
		i = (i + 37) % all.size()      # 37 and 295 share no factor, so every pattern comes up once
		out.append(all[i])
	return out

## The patterns whose hint is open now (not found yet, first N in hint order).
func hinted(pulls: int) -> Dictionary:
	var out := {}
	var n := hints_open(pulls)
	for p in hint_order():
		if out.size() >= n:
			break
		if not found_bands.has(p):
			out[p] = true
	return out

# ------------------------------------------------------------------ songs

## Somebody sings, if anybody can: a band (likelier), or one grown plant on its own.
## Returns {} when the garden is all seedlings. The screen calls heard() when it plays it.
func pick_song() -> Dictionary:
	var bs := bands()
	var solos: Array = []
	for q in squares():
		var c := plant(q)
		if not c.is_empty() and stage(c) >= 1:
			solos.append(q)
	var fbs := flower_bands()
	if not fbs.is_empty() and rng.randf() < 0.45:
		var fb: Dictionary = fbs[rng.randi() % fbs.size()]
		var sp0: String = key_species(fb.key)[0]
		return {"kind": "flower_band", "type": D.SPECIES[sp0].type, "key": fb.key, "cells": fb.cells, "pay": 2 * fb.cells.size(), "stage": false}
	if bs.is_empty() and solos.is_empty():
		return {}
	var tl := tiles()
	if not bs.is_empty() and (solos.is_empty() or rng.randf() < 0.6):
		var b: Dictionary = bs[rng.randi() % bs.size()]
		var on_stage: bool = tl.get(b.cells[0], "") == "stage"
		return {"kind": "band", "type": b.type, "cells": b.cells, "pay": (2 + b.cells.size() / 2) * (2 if on_stage else 1), "stage": on_stage}
	var q: Vector2i = solos[rng.randi() % solos.size()]
	var c := plant(q)
	var ty := ptype(c)
	return {"kind": "solo", "type": ty, "cells": [q], "pay": 1 * (2 if tl.get(q, "") == "stage" else 1), "stage": tl.get(q, "") == "stage"}

func heard(song: Dictionary) -> void:
	stats.songs += 1
	if song.kind == "band":
		stats.band_songs += 1
		var bt: Dictionary = stats.get("band_types", {})
		bt[song.type] = bt.get(song.type, 0) + 1
		stats["band_types"] = bt
	if song.get("stage", false):
		stats.stage_songs += 1
	check_requests()
	check_achievements()

# ------------------------------------------------------------------ the merge ladder (v0.13)

## A plant's level on the merge ladder.
static func lvl(c: Dictionary) -> int:
	if c.is_empty():
		return -1
	if c.has("tier"):
		return int(c.tier)
	if D.is_flower(c.get("species", "")):
		return 2 if c.form == "BL" else 0
	return stage(c)

static func foot(c: Dictionary) -> int:
	if c.is_empty():
		return 1
	if c.has("fk"):
		return int(c.fk)     # the size it was placed at (older saves keep their old sizes)
	return new_foot(c)

## The size a plant takes when it is placed now.
static func new_foot(c: Dictionary) -> int:
	if lvl(c) >= 3:
		return int(TIER_FOOT.get(lvl(c), 1))
	if not D.is_flower(str(c.get("species", ""))) and ("+" in ident(c) or ident(c).begins_with("F:")):
		return FUSION_FOOT
	return 1

## Puts c down on a k x k block that holds a (k from new_foot), using a's own squares, the squares in
## also_free and free soil. Marks the other squares as under it. Returns the corner, or (-1,-1).
func place(a: Vector2i, c: Dictionary, also_free: Array = []) -> Vector2i:
	var k := new_foot(c)
	c.erase("fk")
	if k == 1:
		at(a).p = c
		return a
	var c0 := _room(a, k, also_free)
	if c0.x < 0:
		return c0
	at(c0).p = c
	c["fk"] = k
	for y in k:
		for x in k:
			if Vector2i(x, y) != Vector2i.ZERO:
				at(c0 + Vector2i(x, y))["under"] = c0
	return c0

## The square that holds the plant covering p (p itself, or the corner of a big one).
func anchor(p: Vector2i) -> Vector2i:
	if inside(p) and at(p).has("under"):
		var u = at(p).under
		return u if u is Vector2i else Vector2i(int(u[0]), int(u[1]))
	return p

## Every square a plant at anchor a covers.
func foot_cells(a: Vector2i) -> Array:
	var k := foot(plant(a))
	var out: Array = []
	for y in k:
		for x in k:
			out.append(a + Vector2i(x, y))
	return out

func _clear_foot(a: Vector2i) -> void:
	for q in squares():
		if at(q).has("under") and anchor(q) == a:
			at(q).erase("under")

func is_free(p: Vector2i) -> bool:
	return inside(p) and at(p).t == "soil" and at(p).p.is_empty() and not at(p).has("under")

## Has this giant ripened enough to merge again? (Seedlings to finals always can.)
static func ripe(c: Dictionary) -> bool:
	return float(c.get("rg", 0.0)) >= float(RIPE_G.get(lvl(c), 0.0))

## Growth points still to ripen (0 when ready).
static func to_ripe(c: Dictionary) -> float:
	return maxf(0.0, float(RIPE_G.get(lvl(c), 0.0)) - float(c.get("rg", 0.0)))

static func ladder_name(c: Dictionary) -> String:
	var l := lvl(c)
	if l < 3:
		return form_name(c)
	var common: String = D.SPECIES[c.species].common
	if c.has("fusion"):
		common = str(FUSIONS[c.fusion].name)
	elif c.get("graft", "") != "":
		common = D.cross_name(c.species + "+" + c.graft)
	match l:
		3: return "%s Titan" % common.capitalize()
		4: return "Colossal %s" % common.capitalize()
	return "%s, Plant God of Destruction" % common.to_upper()

## Where the plant at a could stand at size k: a k x k block containing a whose squares are a's own
## or free soil (no pond, no other plant). Returns the block's corner, or (-1,-1).
func _room(a: Vector2i, k: int, also_free: Array) -> Vector2i:
	var mine: Array = foot_cells(a) if not plant(a).is_empty() else []
	for oy in range(k - 1, -1, -1):
		for ox in range(k - 1, -1, -1):
			var c0 := a - Vector2i(ox, oy)
			var ok := true
			for y in k:
				for x in k:
					var q := c0 + Vector2i(x, y)
					if not (q in mine or q in also_free or is_free(q)):
						ok = false
			if ok:
				return c0
	return Vector2i(-1, -1)

## Can the plant at b be merged into the one at a? "ok", "room" (needs space to grow), or "no".
func can_merge(a: Vector2i, b: Vector2i) -> String:
	a = anchor(a)
	b = anchor(b)
	var c := plant(a)
	var o := plant(b)
	if a == b or c.is_empty() or o.is_empty() or ident(c) != ident(o) or lvl(c) >= 5:
		return "no"
	# Nero 17:38/17:43: quick merge at any stage below the giants; the two make a fresh bud that
	# carries both stages plus what they carried ("3 + 3" = two finals give a +6 bud), and once
	# that passes TITAN_AT the merge makes a Titan instead
	if (lvl(c) >= 3 or lvl(o) >= 3) and lvl(c) != lvl(o):
		return "no"
	if c.get("wait", false) or o.get("wait", false):
		return "no"
	if not ripe(c) or not ripe(o):
		return "ripen"
	var nl := lvl(c) + 1 if lvl(c) >= 3 else (3 if merge_plus(c, o) >= TITAN_AT else 0)
	var k: int = TIER_FOOT.get(nl, 1) if nl >= 3 else new_foot(c)
	if k > 1 and _room(a, k, foot_cells(b)).x < 0:
		return "room"
	return "ok"

## Merges b into a: one plant at the next level, bigger. Returns can_merge's answer.
func merge_into(a: Vector2i, b: Vector2i) -> String:
	a = anchor(a)
	b = anchor(b)
	var res := can_merge(a, b)
	if res != "ok":
		return res
	var c := plant(a)
	var o := plant(b)
	var l := lvl(c)
	var b_foot := foot_cells(b)
	_clear_foot(b)
	at(b).p = {}
	var bonus := 0
	if l < 3:
		var tot := merge_plus(c, o)
		bonus = tot
		if tot >= TITAN_AT:
			c.tier = 3
			c["rg"] = 0.0
			c.g = maxf(c.g, FINAL_G)
			if is_flower(c):
				c.form = "BL"
			elif not c.form in ["AF", "BF", "W"]:
				c.form = ("A" if c.form.begins_with("A") else "B") + "F"
		else:
			c.form = "S"
			c.g = 0.0
			c.pollen = 0.0
		c["plus"] = tot
		c.erase("wait")
	else:
		c.tier = l + 1
		c["rg"] = 0.0
		if o.form == "W":
			c.form = "W"
	if c.look == "":
		c.look = o.look
	c.erase("stars")
	var nl := lvl(c)
	var at_q := a
	if new_foot(c) > 1 or foot(c) > 1:
		var mine := foot_cells(a)
		_clear_foot(a)
		at(a).p = {}
		at_q = place(a, c, b_foot + mine)
	stats["merges"] = int(stats.get("merges", 0)) + 1
	stats["top_tier"] = maxi(int(stats.get("top_tier", 0)), nl)
	var first := false
	if nl >= 3:
		var key := "%s:L%d" % [c.species, nl]
		first = not seen_forms.has(key)
		seen_forms[key] = true
	events.append({"kind": "merge", "at": at_q, "lvl": nl, "first": first, "bonus": bonus})
	_check_flower_bands()
	check_achievements()
	return "ok"

## The closest identical plant (same species and level) to merge into the one at a, or (-1,-1).
func twin(a: Vector2i) -> Vector2i:
	a = anchor(a)
	var c := plant(a)
	var best := Vector2i(-1, -1)
	var bd := 9999
	for q in squares():
		if q == a or at(q).has("under"):
			continue
		var o := plant(q)
		if o.is_empty() or ident(o) != ident(c) or (lvl(o) != lvl(c) and (lvl(o) >= 3 or lvl(c) >= 3)):
			continue
		var d := absi(q.x - a.x) + absi(q.y - a.y)
		if d < bd and can_merge(a, q) in ["ok", "room", "ripen"]:
			bd = d
			best = q
	return best

# ------------------------------------------------------------------ "all" commands (Nero 14:29)
## Locked plants are never touched by Merge all or Baptise all.
static func locked(c: Dictionary) -> bool:
	return bool(c.get("locked", false))

func toggle_lock(p: Vector2i) -> bool:
	var c := plant(anchor(p))
	if c.is_empty():
		return false
	if locked(c):
		c.erase("locked")
	else:
		c["locked"] = true
	return locked(c)

## One pass of Merge all: unlocked plants of the same kind AND the same stage pair up, nearest first,
## and each pair merges once (press again for the next step). Returns how many merges happened.
func merge_all() -> int:
	var n := 0
	var used := {}
	var qs: Array = []
	for q in squares():
		if not at(q).has("under") and not plant(q).is_empty():
			qs.append(q)
	for a in qs:
		if used.has(a) or plant(a).is_empty() or locked(plant(a)):
			continue
		var c := plant(a)
		var best := Vector2i(-1, -1)
		var bd := 9999
		for b in qs:
			if b == a or used.has(b) or plant(b).is_empty() or locked(plant(b)):
				continue
			var o := plant(b)
			if ident(o) != ident(c) or lvl(o) != lvl(c) or stage(o) != stage(c):
				continue
			var d := absi(b.x - a.x) + absi(b.y - a.y)
			if d < bd and can_merge(a, b) == "ok":
				bd = d
				best = b
		if best.x >= 0:
			used[a] = true
			used[best] = true
			if merge_into(a, best) == "ok":
				n += 1
	return n

## Auto fuse (Nero 14:35): one pass, every unlocked plant fuses with its nearest unlocked partner
## that makes something (hybrids, then the fusion tree). Returns how many fusions happened.
func fuse_all() -> int:
	var n := 0
	var used := {}
	for a in squares():
		a = anchor(a)
		if used.has(a) or plant(a).is_empty() or locked(plant(a)):
			continue
		var best := Vector2i(-1, -1)
		var bd := 9999
		for b in squares():
			if at(b).has("under") or b == a or used.has(b) or plant(b).is_empty() or locked(plant(b)):
				continue
			var d := absi(b.x - a.x) + absi(b.y - a.y)
			if d < bd and can_fuse(a, b) == "ok":
				bd = d
				best = b
		if best.x >= 0:
			used[best] = true
			if fuse_into(a, best) == "ok":
				n += 1
				used[anchor(a)] = true
				for e in events:
					if e.kind == "fusion":
						used[e.at] = true
	return n

## Holy water for Baptise all. Nero 18:51 (QA 1.0): no 30-minute refill. It is part of the rested
## bonus: time AWAY fills it like Night Dew (8 hours away = full, capped at HOLY_MAX, never lost),
## and nothing ticks while you play. Plus 1 for every 3★ seed packet from the Merch Stand.
## Never needed: plain watering stays free.
const HOLY_MAX := 10
const HOLY_EVERY := 2880.0   # 8 h / HOLY_MAX, counted only while away
const BAPTISE_S := 3600.0
var holy := 3
var holy_clock := 0.0

func add_holy(n: int) -> void:
	holy = mini(HOLY_MAX, holy + n)

## Baptise all: one holy water, and every unlocked plant runs at full speed for an hour.
func baptise_all() -> int:
	if holy <= 0:
		return -1
	var n := 0
	for q in squares():
		if at(q).has("under"):
			continue
		var c := plant(q)
		if c.is_empty() or locked(c):
			continue
		c.water_t = maxf(float(c.water_t), BAPTISE_S)
		n += 1
	if n > 0:
		holy -= 1
	return n

## Moves a plant (up to Titan size) to free soil. Bands and bonuses follow where it stands.
func move(a: Vector2i, to: Vector2i) -> bool:
	a = anchor(a)
	var c := plant(a)
	if c.is_empty() or foot(c) > 1 or not is_free(to):
		return false
	at(to).p = c
	at(a).p = {}
	return true

# ------------------------------------------------------------------ market day and merging (v0.12)

const TRADERS := {
	"grimgor": {"name": "Grimgor the Hoarder", "likes": ["pit", "grim"], "bonus": 0.25, "col": "#8a6a4a",
		"hi": ["Bring me the loud ones. I keep them in a shed. For reasons.", "Hmm. Thorny. I like thorny.", "Everything is worth something to a hoarder. Some things more."],
		"haggle_yes": "Fine! FINE. You drive a hard bargain for a weed.", "haggle_no": "That one? Not my kind of noise. Price stands."},
	"vex": {"name": "Sister Vex", "likes": ["flower", "hybrid"], "bonus": 0.3, "col": "#b08ad0",
		"hi": ["A bloom! Don't tell the Inquiry I said it's pretty.", "I pay well for what grows from two parents.", "Flowers first, questions never."],
		"haggle_yes": "Oh, go on then. For the petals.", "haggle_no": "I like you, but not THAT much. Price stands."},
	"kettlebrand": {"name": "Madam Kettlebrand", "likes": ["final", "wild"], "bonus": 0.2, "col": "#7fb89a",
		"hi": ["Stamp, stamp. Final forms only fetch the full requisition.", "The Armoury needs specimens. Properly grown ones.", "Form B-7, a plant, fully grown. Sign here."],
		"haggle_yes": "Irregular. Highly irregular. Approved.", "haggle_no": "The form does not have a box for that. Price stands."},
}

func _drift_market() -> void:
	for sp in D.SPECIES_ORDER:
		var mood: float = market.get(sp, 1.0)
		market_prev[sp] = mood
		mood += rng.randf_range(-0.09, 0.09) + (1.0 - mood) * 0.08
		market[sp] = clampf(mood, 0.6, 1.6)

## The plain price of a grown plant: its stage, form, stars, look and hybrid, times the species' mood.
func price(q: Vector2i) -> int:
	var c := plant(q)
	if c.is_empty() or stage(c) == 0:
		return 0
	var l := lvl(c)
	var base := float(LVL_PRICE[l])
	if is_flower(c) and l == 2:
		base = 6.0
	elif c.form == "W" and l == 2:
		base = 16.0
	if c.get("graft", "") != "":
		base *= 1.5
	if c.look != "":
		base += 3.0
	return maxi(1, roundi(base * float(market.get(c.species, 1.0))))

func _likes(tr: String, c: Dictionary) -> bool:
	if lvl(c) >= 3 and "final" in TRADERS[tr].likes:
		return true
	var likes: Array = TRADERS[tr].likes
	return (D.SPECIES[c.species].type in likes) or (is_flower(c) and "flower" in likes) \
		or (c.get("graft", "") != "" and "hybrid" in likes) or (stage(c) == 2 and "final" in likes) or (c.form == "W" and "wild" in likes)

## Each trader's offer for the plant at q: {id, name, pay, likes}.
func quotes(q: Vector2i) -> Array:
	var c := plant(q)
	var out: Array = []
	if c.is_empty() or stage(c) == 0:
		return out
	var p := price(q)
	for tr in TRADERS:
		var lk := _likes(tr, c)
		out.append({"id": tr, "name": TRADERS[tr].name, "pay": maxi(1, roundi(p * (1.0 + (TRADERS[tr].bonus if lk else 0.0)))), "likes": lk})
	return out

## Haggling is never a gamble: a trader who likes the plant adds 20% once; one who doesn't says no
## and the offer stays. Returns the new offer.
func haggle(q: Vector2i, tr: String) -> int:
	for o in quotes(q):
		if o.id == tr:
			return roundi(o.pay * 1.2) if o.likes else o.pay
	return 0

## Sells the plant at q to a trader for pay Mulch (the screen passes the quote it showed). Returns pay.
func sell(q: Vector2i, pay: int) -> int:
	var c := plant(q)
	if c.is_empty() or stage(c) == 0:
		return 0
	if c.get("graft", "") == "":
		add_seeds(c.species, 1)
	_clear_foot(q)
	cells[_i(q)].p = {}
	stats["sold"] = int(stats.get("sold", 0)) + 1
	market[c.species] = clampf(float(market.get(c.species, 1.0)) - 0.05, 0.6, 1.6)
	check_requests()
	check_achievements()
	return pay

# ------------------------------------------------------------------ requests over the fence

const ASKERS := ["Grimgor the Hoarder", "Sister Vex", "Madam Kettlebrand", "Mother Vorga"]
const KINDS := ["band_song", "final", "grown", "hybrid", "stage_song", "flower_bloom", "pond_plants"]

func add_request() -> void:
	req_serial += 1
	var kinds: Array = []
	for k in KINDS:
		if feat.bands or not k in ["band_song", "stage_song"]:
			kinds.append(k)
	var kind: String = kinds[rng.randi() % kinds.size()]
	var r := {"id": req_serial, "kind": kind, "who": ASKERS[rng.randi() % ASKERS.size()], "done": false, "base": 0}
	match kind:
		"band_song":
			r.arg = ["pit", "doom", "grim", "epic"][rng.randi() % 4]
			r.base = stats.get("band_types", {}).get(r.arg, 0)
			r.reward = 6
		"final":
			r.arg = D.PLANTS[rng.randi() % 4]       # the starter-friendly four first
			r.base = stats.finals.get(r.arg, 0)
			r.reward = 8
		"grown":
			r.n = 3 + tier
			r.reward = 4
		"hybrid":
			r.base = stats.hybrids
			r.reward = 7
		"stage_song":
			r.base = stats.stage_songs
			r.reward = 6
		"flower_bloom":
			r.reward = 3
		"pond_plants":
			r.n = 3
			r.reward = 4
	requests.append(r)
	events.append({"kind": "request", "id": r.id})

static func request_text(r: Dictionary) -> String:
	match r.kind:
		"band_song": return "Let a %s band sing for me. Any size. I'll be listening from behind the fence." % D.TYPES[r.arg].name
		"final": return "Grow a %s all the way to its final form. I want to see what the fuss is about." % D.SPECIES[r.arg].common
		"grown": return "Have %d grown plants standing at once. Grown, mind. Not sprouts." % r.n
		"hybrid": return "Breed me a hybrid seed. A flower between two different grown plants does it, given time."
		"stage_song": return "Somebody sing on a Choir stage. Two Choir plants touching make one."
		"flower_bloom": return "Get a flower to bloom. Any flower. I need to see one opening, for science."
		"pond_plants": return "Grow %d plants around one pond, within a step of it. A little scene." % r.n
	return "..."

func _met(r: Dictionary) -> bool:
	match r.kind:
		"band_song": return stats.get("band_types", {}).get(r.arg, 0) > r.base
		"final": return stats.finals.get(r.arg, 0) > r.base
		"hybrid": return stats.hybrids > r.base
		"stage_song": return stats.stage_songs > r.base
		"grown":
			var n := 0
			for q in squares():
				var c := plant(q)
				if not c.is_empty() and stage(c) >= 1:
					n += 1
			return n >= r.n
		"flower_bloom":
			for q in squares():
				var c := plant(q)
				if not c.is_empty() and is_flower(c) and c.form == "BL":
					return true
			return false
		"pond_plants":
			for q in squares():
				if at(q).t != "pond":
					continue
				var n := 0
				for d in N8:
					if not plant(q + d).is_empty():
						n += 1
				if n >= r.n:
					return true
			return false
	return false

func check_requests() -> void:
	for r in requests:
		if not r.done and _met(r):
			r.done = true
			events.append({"kind": "request_done", "id": r.id})

## Collect a met request: returns its Mulch and makes room for another one later.
func collect(id: int) -> int:
	for i in requests.size():
		if requests[i].id == id and requests[i].done:
			var pay: int = requests[i].reward
			add_seeds(D.SPECIES_ORDER[requests[i].id % D.SPECIES_ORDER.size()], 2)
			requests.remove_at(i)
			collected += 1
			check_achievements()
			return pay
	return 0

## Set a request aside. No cost, no mark against you, nobody sulks.
func toss(id: int) -> void:
	for i in requests.size():
		if requests[i].id == id:
			requests.remove_at(i)
			return

# ------------------------------------------------------------------ save

func to_dict() -> Dictionary:
	var cs: Array = []
	for c in cells:
		var e := {"t": c.t, "p": c.p.duplicate(true)}
		if c.has("under"):
			e["under"] = [c.under.x, c.under.y]
		cs.append(e)
	return {"v": 1, "w": MAXW, "tier": tier, "cells": cs, "weather": weather, "weather_left": weather_left, "pouch": pouch.duplicate(),
		"requests": requests.duplicate(true), "req_clock": req_clock, "req_serial": req_serial, "stats": stats.duplicate(true),
		"seen": seen_forms.duplicate(), "found_bands": found_bands.duplicate(), "achieved": achieved.duplicate(), "collected": collected,
		"market": market.duplicate(), "market_prev": market_prev.duplicate(), "market_clock": market_clock, "compost": compost,
		"seeds": seeds.duplicate(), "packets": packets.duplicate(), "dev_seeds": dev_seeds,
		"fusions_found": fusions_found.duplicate(), "mulch_due": mulch_due, "trickle": trickle, "tended": tended, "holy": holy, "holy_clock": holy_clock,
		"stories": stories.duplicate(), "gifts_in": gifts_in.duplicate(), "gift_serial": gift_serial}

func from_dict(d: Dictionary) -> void:
	tier = int(d.get("tier", 0))
	var cs: Array = d.get("cells", [])
	var ow := int(d.get("w", 7))         # saves before 10 Dec 14:40 were 7 squares wide
	var legacy := not d.has("w")
	for j in cs.size():
		var op := Vector2i(j % ow, j / ow)
		if op.x >= MAXW or op.y >= MAXH:
			continue
		var i := _i(op)
		cells[i] = {"t": str(cs[j].get("t", "soil")), "p": cs[j].get("p", {})}
		if cs[j].has("under"):
			cells[i]["under"] = cs[j].under
		var c: Dictionary = cells[i].p
		if legacy and not c.is_empty() and not c.has("fk"):
			# keep what was already planted at the size it was planted (Titans 1, Colossi 2, Gods 3)
			c["fk"] = int({3: 1, 4: 2, 5: 3}.get(lvl(c), 1))
		if not c.is_empty():
			for k in ["g", "pollen", "water_t"]:
				c[k] = float(c.get(k, 0.0))
	weather = str(d.get("weather", "clear"))
	weather_left = float(d.get("weather_left", 300.0))
	pouch = {}
	var pp: Dictionary = d.get("pouch", {})
	for k in pp:
		pouch[k] = int(pp[k])
	requests = d.get("requests", [])
	for r in requests:
		for k in ["id", "reward", "base", "n"]:
			if r.has(k):
				r[k] = int(r[k])
	req_clock = float(d.get("req_clock", 0.0))
	req_serial = int(d.get("req_serial", 0))
	var st: Dictionary = d.get("stats", {})
	for k in st:
		stats[k] = st[k]
	for k in ["songs", "band_songs", "stage_songs", "hybrids", "wild", "looks"]:
		stats[k] = int(stats.get(k, 0))
	seen_forms = d.get("seen", {})
	found_bands = d.get("found_bands", {})
	achieved = d.get("achieved", {})
	collected = int(d.get("collected", 0))
	market = {}
	var mk: Dictionary = d.get("market", {})
	for k in mk:
		market[k] = float(mk[k])
	market_prev = {}
	var mp: Dictionary = d.get("market_prev", {})
	for k in mp:
		market_prev[k] = float(mp[k])
	market_clock = float(d.get("market_clock", 0.0))
	compost = int(d.get("compost", 0))
	seeds = {}
	var sd: Dictionary = d.get("seeds", STARTER)
	for k in sd:
		seeds[k] = int(sd[k])
	packets = {}
	var pk: Dictionary = d.get("packets", {})
	for k in pk:
		packets[k] = int(pk[k])
	dev_seeds = bool(d.get("dev_seeds", false))
	fusions_found = d.get("fusions_found", {})
	mulch_due = int(d.get("mulch_due", 0))
	trickle = float(d.get("trickle", 0.0))
	holy = int(d.get("holy", 3))
	holy_clock = float(d.get("holy_clock", 0.0))
	tended = int(d.get("tended", 0))
	stories = d.get("stories", {})
	gifts_in = d.get("gifts_in", {})
	gift_serial = int(d.get("gift_serial", 0))
	for i in cells.size():
		var cl: Dictionary = cells[i]
		if not cl.p.is_empty() and cl.p.has("rg"):
			cl.p["rg"] = float(cl.p.rg)
		if cl.has("under") and not (cl.under is Vector2i):
			var u = cl.under
			if u is String:
				u = str_to_var("Vector2i" + u) if not u.begins_with("Vector2i") else str_to_var(u)
			elif u is Array:
				u = Vector2i(int(u[0]), int(u[1]))
			cl["under"] = u
		var pc: Dictionary = cl.p
		if pc.has("stars"):
			if int(pc.stars) > 0 and stage(pc) >= 1:
				pc["form"] = pc.form if stage(pc) == 2 or is_flower(pc) else pc.form + "F"
				pc["tier"] = 3
			pc.erase("stars")
		if pc.has("tier"):
			pc["tier"] = int(pc.tier)

# ------------------------------------------------------------------ quick merge bonus, fusion tree (v0.14)

## Which plants count as identical twins: the species, plus the hybrid or fusion it carries.
static func ident(c: Dictionary) -> String:
	if c.is_empty():
		return ""
	if c.has("fusion"):
		return "F:" + str(c.fusion)
	if c.get("graft", "") != "":
		return c.species + "+" + c.graft
	return c.species

## Nero 17:43: "a stage 3 plant merged with a stage 3 plant of the same type gives you a +6 bud of
## the same plant. They transform via merge when a threshold is hit." Two finals: +6; two +6
## finals: +18; two +18 finals: +42, past TITAN_AT, so eight finals (or 32 seedlings) make a Titan.
## Stage points: seedling 1, grown 2, final (or a flower in bloom) 3.
static func stage_pts(c: Dictionary) -> int:
	return clampi(lvl(c), 0, 2) + 1

## What a merge of these two below the giants carries: both stages plus both carried bonuses.
static func merge_plus(c: Dictionary, o: Dictionary) -> int:
	return stage_pts(c) + stage_pts(o) + int(c.get("plus", 0)) + int(o.get("plus", 0))

## The fusion tree past the 15 hybrids (two different grown plants fuse into their hybrid; see
## can_fuse). Each later fusion takes two SPECIFIC fusions. Hosts pick the painted model it wears.
const FUSIONS := {
	"choir": {"name": "The Choir Invasive", "gen": 2, "of": ["daisy+rose", "fern+moss"], "host": "rose",
		"hint": "A hybrid with a daisy's cheer and a rose's ego, fused with one that is half fern, half moss."},
	"lullaby": {"name": "Iron Lullaby", "gen": 2, "of": ["thistle+nightshade", "daisy+fern"], "host": "thistle",
		"hint": "Something thorny crossed with something poisonous, fused with the gentlest hybrid on the plot."},
	"splinter": {"name": "Saint Splinter", "gen": 2, "of": ["thistle+rose", "moss+nightshade"], "host": "nightshade",
		"hint": "Two prickly show-offs in one hybrid, fused with the hybrid that grows in the dark and the damp."},
	"weeping_amp": {"name": "The Weeping Amp", "gen": 2, "of": ["fern+thistle", "daisy+nightshade"], "host": "fern",
		"hint": "A slow fern crossed with a fast thistle, fused with a daisy that went somewhere dark."},
	"bramble": {"name": "Bramble Requiem", "gen": 2, "of": ["rose+moss", "fern+nightshade"], "host": "moss",
		"hint": "A rose sunk in moss, fused with a fern that met the nightshade."},
	"hymn": {"name": "Hymn of the Whole Plot", "gen": 3, "of": ["choir", "lullaby"], "host": "daisy",
		"hint": "The Choir Invasive and Iron Lullaby, on one square."},
	"ruin": {"name": "The Gentle Ruin", "gen": 3, "of": ["splinter", "bramble"], "host": "nightshade",
		"hint": "Saint Splinter and Bramble Requiem, on one square."},
	"feedback": {"name": "Feedback Saint", "gen": 3, "of": ["weeping_amp", "splinter"], "host": "thistle",
		"hint": "The Weeping Amp and Saint Splinter, on one square."},
	"first_garden": {"name": "The First Garden", "gen": 4, "of": ["hymn", "ruin"], "host": "fern",
		"hint": "The Hymn and the Ruin. Nobody has seen it. The Gods of Destruction have a word for it and won't say it."},
}

## Every entry of the tree, in book order: the 15 hybrids, then the later fusions.
static func fusion_ids() -> Array:
	var out: Array = []
	for i in D.PLANTS.size():
		for j in range(i + 1, D.PLANTS.size()):
			out.append(D.cross_key(D.PLANTS[i], D.PLANTS[j]))
	for k in FUSIONS:
		out.append(k)
	return out

static func fusion_name(id: String) -> String:
	return str(FUSIONS[id].name) if FUSIONS.has(id) else D.cross_name(id)

static func fusion_parents(id: String) -> Array:
	return FUSIONS[id].of if FUSIONS.has(id) else id.split("+")

static func fusion_gen(id: String) -> int:
	return int(FUSIONS[id].gen) if FUSIONS.has(id) else 1

## What two plants make together, or "" when nothing.
static func fuse_result(c: Dictionary, o: Dictionary) -> String:
	var a := ident(c)
	var b := ident(o)
	if a == b:
		return ""
	if not ("+" in a or a.begins_with("F:")) and not ("+" in b or b.begins_with("F:")):
		if D.is_flower(a) or D.is_flower(b):
			return ""
		return D.cross_key(a, b)
	a = a.trim_prefix("F:")
	b = b.trim_prefix("F:")
	for k in FUSIONS:
		var of: Array = FUSIONS[k].of
		if (of[0] == a and of[1] == b) or (of[0] == b and of[1] == a):
			return k
	return ""

## Can the plant at b fuse into the one at a? "ok", "young" (both must be grown), "giant",
## "flower", "nomatch" (these two make nothing), or "no".
func can_fuse(a: Vector2i, b: Vector2i) -> String:
	a = anchor(a)
	b = anchor(b)
	var c := plant(a)
	var o := plant(b)
	if a == b or c.is_empty() or o.is_empty() or ident(c) == ident(o):
		return "no"
	if is_flower(c) or is_flower(o):
		return "flower"
	if c.get("wait", false) or o.get("wait", false):
		return "no"
	if lvl(c) < 1 or lvl(o) < 1:
		return "young"
	if lvl(c) > 2 or lvl(o) > 2:
		return "giant"
	var id := fuse_result(c, o)
	if id == "":
		return "nomatch"
	var probe := new_plant(str(FUSIONS[id].host)) if FUSIONS.has(id) else new_plant(id)
	if FUSIONS.has(id):
		probe["fusion"] = id
	if new_foot(probe) > 1 and _room(a, new_foot(probe), foot_cells(b)).x < 0:
		return "room"
	return "ok"

## Fuses b into a. The new plant stands on a, as grown as the younger of the two.
func fuse_into(a: Vector2i, b: Vector2i) -> String:
	a = anchor(a)
	b = anchor(b)
	var res := can_fuse(a, b)
	if res != "ok":
		return res
	var c := plant(a)
	var o := plant(b)
	var id := fuse_result(c, o)
	var l := mini(lvl(c), lvl(o))
	var line := "A" if c.form.begins_with("A") else "B"
	var n := {}
	if FUSIONS.has(id):
		n = new_plant(str(FUSIONS[id].host))
		n["fusion"] = id
	else:
		n = new_plant(id)
	n.form = line + ("F" if l >= 2 else "")
	n.g = FINAL_G if l >= 2 else ADULT_G
	n.look = c.look if c.look != "" else o.look
	var free: Array = foot_cells(a) + foot_cells(b)
	_clear_foot(b)
	at(b).p = {}
	_clear_foot(a)
	at(a).p = {}
	a = place(a, n, free)
	var first := not fusions_found.has(id)
	fusions_found[id] = true
	stats["fusions"] = int(stats.get("fusions", 0)) + 1
	seen_forms["%s:%s" % [ident(n), n.form]] = true
	events.append({"kind": "fusion", "at": a, "id": id, "first": first, "gen": fusion_gen(id)})
	check_achievements()
	return "ok"

## The book's line for an entry not found yet: the hint once a parent is known, else sealed.
func fusion_hint(id: String) -> String:
	if fusions_found.has(id):
		return ""
	if not FUSIONS.has(id):
		var p := id.split("+")
		return "Fuse a grown %s with a grown %s." % [D.SPECIES[p[0]].common, D.SPECIES[p[1]].common] \
			if seen_forms.has(p[0] + ":A") or seen_forms.has(p[0] + ":B") or seen_forms.has(p[1] + ":A") or seen_forms.has(p[1] + ":B") \
			else "Two different grown plants. Which two? Grow more and find out."
	for par in FUSIONS[id].of:
		if fusions_found.has(par):
			return str(FUSIONS[id].hint)
	return "Sealed. Find one of the fusions it is made from first."

# ------------------------------------------------------------------ paths: Merger and Collector (v0.14)

## Nero 17:36: two play styles in the first version. Ranks are plain milestones; nothing expires.
const PATHS := {
	"merger": {"name": "Merger", "titles": ["Greenhorn", "Twin-Toucher", "Stacker", "Titan-Maker", "Colossus Keeper", "God-Raiser"],
		"how": ["", "Merge once.", "Merge 10 times.", "Raise a Titan.", "Raise a Colossus.", "Raise a Plant God of Destruction."]},
	"collector": {"name": "Collector", "titles": ["Greenhorn", "Seed Hoarder", "Pressed-Flower Clerk", "Herbarium Warden", "Keeper of the Tree", "Archivist of Everything"],
		"how": ["", "See 5 forms.", "See 15 forms.", "Find 5 fusions.", "Find a fusion of the second ring.", "Find The First Garden."]},
}

func forms_seen() -> int:
	return seen_forms.size()

## Is step j (1..5) of a path met?
func path_met(id: String, j: int) -> bool:
	if id == "merger":
		var m := int(stats.get("merges", 0))
		var t := int(stats.get("top_tier", 0))
		return [false, m >= 1, m >= 10, t >= 3, t >= 4, t >= 5][j]
	var best := 0
	for k in fusions_found:
		best = maxi(best, fusion_gen(k))
	return [false, forms_seen() >= 5, forms_seen() >= 15, fusions_found.size() >= 5, best >= 2, fusions_found.has("first_garden")][j]

## The rank: the highest step met (steps can be met out of order).
func path_rank(id: String) -> int:
	var r := 0
	for j in range(1, 6):
		if path_met(id, j):
			r = j
	return r

func path_title(id: String) -> String:
	return str(PATHS[id].titles[path_rank(id)])

# ------------------------------------------------------------------ Skulled Ones vignettes (v0.14)

## Unlock rules for the story pieces (texts in quiet_stories.gd). Checked with the achievements.
func check_stories() -> void:
	var met := {
		"vorga_ladle": int(stats.get("merges", 0)) >= 1,
		"hush_name": stats.finals.size() >= 1,
		"grimgor_tarp": int(stats.get("fusions", 0)) >= 1,
		"vex_quince": tier >= 1,
		"seldom_titan": int(stats.get("top_tier", 0)) >= 3,
		"kettlebrand_ledger": forms_seen() >= 15,
		"vigil": fusions_found.size() >= 5,
		"gift": gifts_in.size() + int(stats.get("gifts_out", 0)) >= 1,
		"second_ring": path_rank("collector") >= 4,
		"gods_letter": int(stats.get("top_tier", 0)) >= 4,
	}
	for k in met:
		if met[k] and not stories.has(k):
			stories[k] = true
			events.append({"kind": "story", "id": k})

# ------------------------------------------------------------------ songs per form (Nero 17:41: "Everything")

## Song slot of a plant: song_<species>_<s|g|f|t3|t4|t5>, fuse_<id> for a fusion of any ring.
static func song_slot(c: Dictionary) -> String:
	if c.has("fusion"):
		return "fuse_" + str(c.fusion)
	if c.get("graft", "") != "":
		return "fuse_" + c.species + "_" + c.graft
	return "song_%s_%s" % [c.species, tier_code(lvl(c), D.is_flower(c.species))]

static func tier_code(l: int, flower: bool) -> String:
	if l >= 3:
		return "t%d" % l
	if flower:
		return "s" if l <= 0 else "f"
	return ["s", "g", "f"][maxi(0, l)]

## Every song slot in the game (species tiers, then fusions), for the Songbook.
static func all_song_slots() -> Array:
	var out: Array = []
	for sp in D.SPECIES_ORDER:
		var tiers: Array = ["s", "f", "t3", "t4", "t5"] if D.is_flower(sp) else ["s", "g", "f", "t3", "t4", "t5"]
		for t in tiers:
			out.append("song_%s_%s" % [sp, t])
	for id in fusion_ids():
		out.append("fuse_" + str(id).replace("+", "_"))
	return out

## Has the player earned this song (reached the plant it belongs to)?
func song_open(slot: String) -> bool:
	if slot.begins_with("fuse_"):
		var id := slot.trim_prefix("fuse_")
		if FUSIONS.has(id):
			return fusions_found.has(id)
		for k in fusion_ids():
			if str(k).replace("+", "_") == id:
				return fusions_found.has(k)
		return false
	var parts := slot.trim_prefix("song_").rsplit("_", true, 1)
	var sp: String = parts[0]
	var t: String = parts[1]
	match t:
		"s": return seen_forms.has(sp + ":S") or _ever_sown(sp)
		"g": return seen_forms.has(sp + ":A") or seen_forms.has(sp + ":B")
		"f":
			if D.is_flower(sp):
				return seen_forms.has(sp + ":BL")
			return seen_forms.has(sp + ":AF") or seen_forms.has(sp + ":BF") or seen_forms.has(sp + ":W")
	return seen_forms.has("%s:L%s" % [sp, t.trim_prefix("t")])

func _ever_sown(sp: String) -> bool:
	return stats.get("sown", {}).has(sp)

# ------------------------------------------------------------------ friends: gift codes (v0.14)

const TR := preload("res://scripts/trade.gd")
const GIFT_N := 2               # a plain gift is two seeds; a hybrid gift is one hybrid seed

## Wraps seeds of one kind into an offline code for a friend (no server, no accounts). The seeds
## leave your bag. Returns the code, or "" when you don't have enough.
func make_gift(seed: String) -> String:
	if "+" in seed:
		if int(pouch.get(seed, 0)) < 1:
			return ""
		pouch[seed] -= 1
		if pouch[seed] <= 0:
			pouch.erase(seed)
	elif not (unlimited or dev_seeds):
		if int(seeds.get(seed, 0)) < GIFT_N:
			return ""
		seeds[seed] = int(seeds[seed]) - GIFT_N
	gift_serial += 1
	stats["gifts_out"] = int(stats.get("gifts_out", 0)) + 1
	check_stories()
	return TR.encode(seed, (gift_serial * 7919 + int(Time.get_unix_time_from_system())) & 0xfffff)

## Opens a friend's code once. {ok, seed, n, why}.
func take_gift(code: String) -> Dictionary:
	var d := TR.decode(code)
	if not d.ok:
		return d
	if gifts_in.has(d.key):
		return {"ok": false, "why": "This garden already opened that code."}
	gifts_in[d.key] = true
	var n := 1 if "+" in d.seed else GIFT_N
	if "+" in d.seed:
		pouch[d.seed] = int(pouch.get(d.seed, 0)) + 1
	else:
		add_seeds(d.seed, n)
	check_stories()
	return {"ok": true, "seed": d.seed, "n": n, "why": ""}

## The closest plant the one at a can fuse with right now, or (-1,-1).
func fuse_partner(a: Vector2i) -> Vector2i:
	a = anchor(a)
	var best := Vector2i(-1, -1)
	var bd := 9999
	for q in squares():
		if q == a or at(q).has("under") or plant(q).is_empty():
			continue
		var d := absi(q.x - a.x) + absi(q.y - a.y)
		if d < bd and can_fuse(a, q) == "ok":
			bd = d
			best = q
	return best

func _max_plus() -> int:
	var best := 0
	for q in squares():
		best = maxi(best, int(plant(q).get("plus", 0)))
	return best
