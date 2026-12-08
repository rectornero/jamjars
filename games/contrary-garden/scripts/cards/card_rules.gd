extends RefCounted
## The Card Run (Nero, 8 Dec 2026, step 1 of the patch plan): the roguelike card mode, now the
## main mode. Each touch you see 3 cards from your deck and play one, mostly on a garden tile.
## A day is 3 touches; after each night you may add one new card. A week is 5 days and ends with
## the Garden Band's gig: earn enough Fans that week to hold the stage. Three weeks win the run.
##
## Rules are deliberately simpler than the classic year: no stillness, no ripples, no Struggle.
## Plants drink, grow when they had enough water, wilt when dry, and die after 2 wilts in a row.
## Grown plants earn Fans every night equal to their power, so every day a rich garden survives
## pays. Placement matters through bands (same metal type side by side), flower anthems and wells.
## Pure logic: no nodes, deterministic for a seed, used by the screen, the bot and the tests.

const D := preload("res://scripts/data.gd")

const SIZE := 6
const TOUCHES := 3            # touches (card plays) per day
const DAYS_PER_WEEK := 5
const WEEKS := 3
const HAND := 3
const MAX_WATER := 3
const SOW_WATER := 2
const STAGE_POWER := [0, 2, 5]   # seedling, grown, grand
# Fans the band must earn in a week to hold the stage (tuned with tests/card_sim.gd).
const WEEK_TARGET := [30, 180, 450]
const GIGS := ["Sister Vex's chapel steps", "Grimgor's back bar", "the Marrow Country festival"]
const STARTER_DECK := ["sow_daisy", "sow_daisy", "sow_fern", "sow_fern", "sow_thistle", "sow_thistle", "sow_amp_lily",
	"baptise", "baptise", "baptise", "well", "shovel"]

## Card-run numbers per species. Types come from data.gd (the metal ring); only bands use them here.
const SP := {
	"daisy": {"power": 1, "thirst": 1, "grow": 2, "grand": 5, "perk": "fast", "perk_help": "Grows up fast."},
	"fern": {"power": 1, "thirst": 1, "grow": 3, "grand": 6, "perk": "hardy", "perk_help": "Once grown, it drinks nothing."},
	"thistle": {"power": 2, "thirst": 1, "grow": 3, "grand": 7, "perk": "", "perk_help": "Hits hard, nothing fancy."},
	"rose": {"power": 2, "thirst": 2, "grow": 3, "grand": 6, "perk": "diva", "perk_help": "+2 power while it holds 2 or more water."},
	"moss": {"power": 0, "thirst": 0, "grow": 2, "grand": 5, "perk": "carpet", "perk_help": "Never drinks. +1 power for each plant beside it."},
	"nightshade": {"power": 3, "thirst": 1, "grow": 4, "grand": 7, "perk": "loner", "perk_help": "+2 power with no other plant beside it."},
	"amp_lily": {"power": 0, "thirst": 1, "grow": 2, "anthem": "power", "perk_help": "In bloom: plants beside it get +1 power."},
	"riot_poppy": {"power": 0, "thirst": 1, "grow": 2, "anthem": "riot", "perk_help": "In bloom: plants beside it get +2 power but drink 1 more."},
	"hush_tulip": {"power": 0, "thirst": 0, "grow": 3, "anthem": "shade", "perk_help": "In bloom: plants beside it drink 1 less."},
	"ballad_iris": {"power": 0, "thirst": 1, "grow": 3, "anthem": "grow", "perk_help": "In bloom: plants beside it grow 1 extra each night."},
	"requiem_orchid": {"power": 0, "thirst": 1, "grow": 3, "anthem": "ward", "perk_help": "In bloom: plants beside it can wilt but never die."},
}

## Every card. kind "active" goes in the deck; "passive" stays on your table for the whole run.
## target: soil, plant, grown, grave_or_plant, any, none.
const BASE_CARDS := {
	"baptise": {"kind": "active", "name": "Baptise", "target": "any", "rarity": "base",
		"text": "+2 water here, +1 to the 4 squares around it."},
	"well": {"kind": "active", "name": "Dig a Well", "target": "soil", "rarity": "base",
		"text": "A water reserve. Plants beside it are filled up every night and never go dry."},
	"shovel": {"kind": "active", "name": "Shovel", "target": "grave_or_plant", "rarity": "base",
		"text": "Clear a grave or pull up a plant. A cleared grave feeds the plants beside it: +1 growth."},
	"downpour": {"kind": "active", "name": "Downpour", "target": "any", "rarity": "common",
		"text": "+1 water to every plant in the 3 x 3 around this square."},
	"fertilise": {"kind": "active", "name": "Bone Meal", "target": "plant", "rarity": "common",
		"text": "+2 growth to one plant, and +1 water."},
	"mosh": {"kind": "active", "name": "Mosh", "target": "grown", "rarity": "rare",
		"text": "A grown plant takes a scar: +1 power for the rest of the run (up to 3)."},
	"encore": {"kind": "active", "name": "Encore!", "target": "none", "rarity": "rare",
		"text": "This touch is free: see 3 more cards and play one of them too."},
	"drip_line": {"kind": "passive", "name": "Drip Line", "rarity": "rare",
		"text": "Wells reach 2 steps instead of 1."},
	"thick_roots": {"kind": "passive", "name": "Thick Roots", "rarity": "rare",
		"text": "Grown plants drink 1 less each night."},
	"mosh_pit": {"kind": "passive", "name": "Mosh Pit", "rarity": "rare",
		"text": "Bands hit harder: +2 power for each bandmate instead of +1."},
	"roadie": {"kind": "passive", "name": "Roadie", "rarity": "rare",
		"text": "See 4 cards each touch instead of 3."},
	"fan_club": {"kind": "passive", "name": "Fan Club", "rarity": "rare",
		"text": "Grand forms earn 3 more Fans every night."},
	"compost_heap": {"kind": "passive", "name": "Compost Heap", "rarity": "common",
		"text": "When a plant dies, the plants beside it grow +2."},
	"rain_dance": {"kind": "passive", "name": "Rain Dance", "rarity": "common",
		"text": "Every night, the 2 driest plants get 1 water before they drink."},
	"grow_lamp": {"kind": "passive", "name": "Grow Lamp", "rarity": "common",
		"text": "Seedlings that had their water grow 1 extra each night."},
	"second_wind": {"kind": "passive", "name": "Second Wind", "rarity": "common",
		"text": "A plant dies after 3 wilts in a row, not 2."},
}

static var _cards := {}

static func cards() -> Dictionary:
	if _cards.is_empty():
		_cards = BASE_CARDS.duplicate(true)
		for sp in SP.keys():
			var flower: bool = D.SPECIES[sp].kind == "flower"
			_cards["sow_" + sp] = {"kind": "active", "name": "Sow " + D.SPECIES[sp].common.capitalize(), "target": "soil",
				"species": sp, "rarity": "base" if sp in D.STARTER_SPECIES else "common",
				"text": ("Plant %s %s %s (%d water). %s") % ["an" if D.SPECIES[sp].common[0] in "aeiou" else "a", D.SPECIES[sp].common,
					"bud" if flower else "seedling", SOW_WATER, SP[sp].perk_help]}
	return _cards

static func card(id: String) -> Dictionary:
	return cards().get(id, {})

# ------------------------------------------------------------------ state

var rng := RandomNumberGenerator.new()
var seed_code := 0
var grid: Array = []          # SIZE*SIZE cells: {type: soil|plant|well|grave, ...}
var deck: Array = []          # every active card you own
var draw_pile: Array = []
var discard: Array = []
var passives: Array = []
var hand: Array = []
var week := 0                 # 0-based
var day := 0                  # 0-based within the week
var touch := 0                # 0-based within the day
var week_fans := 0
var total_fans := 0
var last_night := {}          # what the last night did (for the screen)
var over := false
var won := false
var weeks_held := 0
var deaths := 0
var phase := "touch"          # touch, offer (pick a card after a night), gig (a week ended), done
var offer: Array = []         # cards on offer after a night or a gig

func setup(seed_value: int) -> void:
	seed_code = seed_value
	rng.seed = seed_value
	grid.clear()
	for i in SIZE * SIZE:
		grid.append({"type": "soil"})
	deck = STARTER_DECK.duplicate()
	draw_pile = deck.duplicate()
	_shuffle(draw_pile)
	discard.clear()
	passives.clear()
	week = 0
	day = 0
	touch = 0
	week_fans = 0
	total_fans = 0
	over = false
	won = false
	weeks_held = 0
	deaths = 0
	phase = "touch"
	offer.clear()
	deal()

func copy():
	var r = get_script().new()
	r.rng.seed = rng.seed
	r.rng.state = rng.state
	r.seed_code = seed_code
	r.grid = grid.duplicate(true)
	r.deck = deck.duplicate()
	r.draw_pile = draw_pile.duplicate()
	r.discard = discard.duplicate()
	r.passives = passives.duplicate()
	r.hand = hand.duplicate()
	r.week = week
	r.day = day
	r.touch = touch
	r.week_fans = week_fans
	r.total_fans = total_fans
	r.over = over
	r.won = won
	r.weeks_held = weeks_held
	r.deaths = deaths
	r.phase = phase
	r.offer = offer.duplicate()
	return r

func _shuffle(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var t = a[i]
		a[i] = a[j]
		a[j] = t

func has(passive: String) -> bool:
	return passive in passives

func hand_size() -> int:
	return HAND + (1 if has("roadie") else 0)

## Fill the hand from the draw pile, reshuffling the discard when it runs out.
func deal() -> void:
	hand.clear()
	for i in hand_size():
		if draw_pile.is_empty():
			draw_pile = discard.duplicate()
			discard.clear()
			_shuffle(draw_pile)
		if draw_pile.is_empty():
			break
		hand.append(draw_pile.pop_back())

# ------------------------------------------------------------------ grid helpers

func inside(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < SIZE and p.y < SIZE

func at(p: Vector2i) -> Dictionary:
	return grid[p.y * SIZE + p.x]

func put(p: Vector2i, c: Dictionary) -> void:
	grid[p.y * SIZE + p.x] = c

func around(p: Vector2i) -> Array:
	var out: Array = []
	for o: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if inside(p + o):
			out.append(p + o)
	return out

func cells() -> Array:
	var out: Array = []
	for y in SIZE:
		for x in SIZE:
			out.append(Vector2i(x, y))
	return out

static func is_plant(c: Dictionary) -> bool:
	return c.type == "plant"

static func is_flower(c: Dictionary) -> bool:
	return c.type == "plant" and D.SPECIES[c.species].kind == "flower"

static func stage(c: Dictionary) -> int:
	if c.type != "plant":
		return -1
	match c.form:
		"S": return 0
		"A", "B", "BL": return 1
	return 2

func bloomed(c: Dictionary) -> bool:
	return is_flower(c) and c.form == "BL"

func near_well(p: Vector2i) -> bool:
	var reach := 2 if has("drip_line") else 1
	for y in range(-reach, reach + 1):
		for x in range(-reach, reach + 1):
			var q := p + Vector2i(x, y)
			if (x != 0 or y != 0) and absi(x) + absi(y) <= reach and inside(q) and at(q).type == "well":
				return true
	return false

func anthems(p: Vector2i) -> Array:
	var out: Array = []
	for q in around(p):
		var c := at(q)
		if bloomed(c):
			out.append(SP[c.species].anthem)
	return out

## Plants beside p that share its metal type (its band). Flowers never band.
func bandmates(p: Vector2i) -> int:
	var c := at(p)
	if not is_plant(c) or is_flower(c):
		return 0
	var n := 0
	for q in around(p):
		var o := at(q)
		if is_plant(o) and not is_flower(o) and D.SPECIES[o.species].type == D.SPECIES[c.species].type:
			n += 1
	return n

## Power when grown (what it would earn a night). With as_grown, a seedling is scored as if grown:
## the hint uses it to see what a spot is worth before anything grows there.
func power(p: Vector2i, as_grown := false) -> int:
	var c := at(p)
	if not is_plant(c) or is_flower(c):
		return 0
	var st := stage(c)
	if st == 0 and as_grown:
		st = 1
	if st == 0:
		return 0
	var s: Dictionary = SP[c.species]
	var pw: int = s.power + STAGE_POWER[st] + mini(3, c.get("scars", 0))
	pw += bandmates(p) * (2 if has("mosh_pit") else 1)
	match s.perk:
		"diva":
			if c.get("water", 0) >= 2:
				pw += 2
		"carpet":
			for q in around(p):
				if is_plant(at(q)):
					pw += 1
		"loner":
			var alone := true
			for q in around(p):
				if is_plant(at(q)):
					alone = false
			if alone:
				pw += 2
	for a in anthems(p):
		if a == "power":
			pw += 1
		elif a == "riot":
			pw += 2
	return pw

func thirst(p: Vector2i) -> int:
	var c := at(p)
	var s: Dictionary = SP[c.species]
	var t: int = s.thirst
	if s.get("perk", "") == "hardy" and stage(c) >= 1:
		t = 0
	if has("thick_roots") and stage(c) >= 1:
		t -= 1
	for a in anthems(p):
		if a == "riot":
			t += 1
		elif a == "shade":
			t -= 1
	return maxi(0, t)

## Fans this plant earns tonight if it stays healthy.
func fans_of(p: Vector2i) -> int:
	var c := at(p)
	if not is_plant(c) or is_flower(c) or stage(c) < 1 or c.get("wilt", 0) > 0:
		return 0
	return power(p) + (3 if has("fan_club") and stage(c) == 2 else 0)

func wilt_limit() -> int:
	return 3 if has("second_wind") else 2

# ------------------------------------------------------------------ cards

func targets(id: String) -> Array:
	var cd := card(id)
	var out: Array = []
	if cd.is_empty() or cd.kind != "active":
		return out
	for p in cells():
		if can_target(id, p):
			out.append(p)
	return out

func can_target(id: String, p: Vector2i) -> bool:
	if not inside(p):
		return false
	var c := at(p)
	match card(id).get("target", "none"):
		"soil":
			return c.type == "soil"
		"plant":
			return is_plant(c)
		"grown":
			return is_plant(c) and not is_flower(c) and stage(c) >= 1 and c.get("scars", 0) < 3
		"grave_or_plant":
			return c.type == "grave" or is_plant(c)
		"any":
			return true
	return false

## A card can be played now (with some target, or none needed).
func playable(id: String) -> bool:
	var cd := card(id)
	if cd.get("target", "none") == "none":
		return true
	return not targets(id).is_empty()

func _new_plant(sp: String) -> Dictionary:
	return {"type": "plant", "species": sp, "form": "S", "growth": 0, "water": SOW_WATER, "wilt": 0, "scars": 0,
		"graft": "", "still": 0, "calm": 0, "fury": 0, "nights": 0}

func _water(p: Vector2i, n: int) -> void:
	if inside(p) and is_plant(at(p)):
		at(p).water = mini(MAX_WATER, at(p).water + n)

## Play hand[i] on p. Returns a short log line, or "" if the play is not allowed.
func play(i: int, p := Vector2i(-1, -1)) -> String:
	if phase != "touch" or i < 0 or i >= hand.size():
		return ""
	var id: String = hand[i]
	var cd := card(id)
	if cd.get("target", "none") != "none" and not can_target(id, p):
		return ""
	var line := ""
	match id:
		"baptise":
			_water(p, 2)
			for q in around(p):
				_water(q, 1)
			line = "Baptised."
		"well":
			put(p, {"type": "well"})
			line = "A well, cold and deep."
		"shovel":
			if at(p).type == "grave":
				put(p, {"type": "soil"})
				for q in around(p):
					if is_plant(at(q)):
						_grow(q, 1)
				line = "The grave feeds the soil."
			else:
				put(p, {"type": "soil"})
				line = "Pulled up."
		"downpour":
			for y in range(-1, 2):
				for x in range(-1, 2):
					_water(p + Vector2i(x, y), 1)
			line = "Downpour."
		"fertilise":
			_water(p, 1)
			_grow(p, 2)
			line = "Bone meal: it shoots up."
		"mosh":
			at(p).scars = mini(3, at(p).get("scars", 0) + 1)
			line = "Scarred and prouder for it."
		"encore":
			line = "ENCORE!"
		_:
			if cd.has("species"):
				put(p, _new_plant(cd.species))
				line = "Sown: %s." % D.SPECIES[cd.species].forms.S
	# the whole hand goes to the discard
	discard.append_array(hand)
	hand.clear()
	if id == "encore":
		deal()        # a free touch: the count does not move
		return line
	touch += 1
	if touch >= TOUCHES:
		night()
	else:
		deal()
	return line

## Nothing to play (or nothing you like): the touch passes.
func pass_touch() -> void:
	if phase != "touch":
		return
	discard.append_array(hand)
	hand.clear()
	touch += 1
	if touch >= TOUCHES:
		night()
	else:
		deal()

func _grow(p: Vector2i, n: int) -> void:
	var c := at(p)
	if not is_plant(c):
		return
	c.growth += n
	var s: Dictionary = SP[c.species]
	if is_flower(c):
		if c.form == "S" and c.growth >= s.grow:
			c.form = "BL"
		return
	var a := "A" if near_well(p) else "B"   # looks only: the A form grows beside a well
	if c.form == "S" and c.growth >= s.grow:
		c.form = a
	if stage(c) == 1 and c.growth >= s.grand:
		c.form = c.form + "F"

# ------------------------------------------------------------------ the night

func night() -> void:
	var log := {"fans": {}, "wilted": [], "died": [], "grew": [], "total": 0}
	# 1. Rain Dance: the 2 driest plants get a drink first
	if has("rain_dance"):
		var ps: Array = cells().filter(func(q): return is_plant(at(q)) and not near_well(q))
		ps.sort_custom(func(a, b): return at(a).water < at(b).water if at(a).water != at(b).water else (a.y * SIZE + a.x) < (b.y * SIZE + b.x))
		for k in mini(2, ps.size()):
			_water(ps[k], 1)
	# 2. drink, read from the evening's garden (anthems and wells as they stand at dusk)
	var plan := {}
	for p in cells():
		var c := at(p)
		if not is_plant(c):
			continue
		var t := thirst(p)
		var ok: bool
		if near_well(p):
			ok = true
		else:
			ok = c.water >= t
		var extra := 0
		for a in anthems(p):
			if a == "grow":
				extra += 1
		if has("grow_lamp") and stage(c) == 0:
			extra += 1
		plan[p] = {"t": t, "ok": ok, "extra": extra, "ward": "ward" in anthems(p)}
	var dead: Array = []
	for p in plan.keys():
		var c := at(p)
		var pl: Dictionary = plan[p]
		c.nights = c.get("nights", 0) + 1
		if near_well(p):
			c.water = MAX_WATER
		else:
			c.water = maxi(0, c.water - pl.t)
		if pl.ok:
			c.wilt = 0
			var before: String = c.form
			_grow(p, 1 + pl.extra)
			if c.form != before:
				log.grew.append(p)
		else:
			c.wilt = c.get("wilt", 0) + 1
			if c.wilt >= wilt_limit() and not pl.ward:
				dead.append(p)
			else:
				log.wilted.append(p)
	for p in dead:
		put(p, {"type": "grave", "species": at(p).species})
		deaths += 1
		log.died.append(p)
	if has("compost_heap"):
		for p in dead:
			for q in around(p):
				if is_plant(at(q)):
					_grow(q, 2)
	# 3. the crowd: every grown, healthy plant earns its power in Fans
	for p in cells():
		var f := fans_of(p)
		if f > 0:
			log.fans[p] = f
			log.total += f
	week_fans += log.total
	total_fans += log.total
	last_night = log
	# 4. the day ends: a card to add, or the week's gig
	touch = 0
	day += 1
	if day >= DAYS_PER_WEEK:
		_gig()
	else:
		phase = "offer"
		offer = _roll_offer(false)

func target() -> int:
	return WEEK_TARGET[mini(week, WEEK_TARGET.size() - 1)]

func _gig() -> void:
	phase = "gig"
	if week_fans >= target():
		weeks_held += 1
		if week + 1 >= WEEKS:
			won = true
			over = true
			phase = "done"
			return
		offer = _roll_offer(true)
	else:
		over = true
		phase = "done"

## After the gig is shown: next week starts.
func next_week() -> void:
	if phase != "gig" or over:
		return
	week += 1
	day = 0
	week_fans = 0
	phase = "offer"   # the gig's reward is a pick of passives

## The card offer: after a night, 3 cards (rarer cards less often); after a gig, 3 passives.
func _roll_offer(passive_only: bool) -> Array:
	var pool: Array = []
	for id in cards().keys():
		var cd: Dictionary = cards()[id]
		if cd.kind == "passive" and id in passives:
			continue
		if passive_only != (cd.kind == "passive"):
			continue
		var w := 6 if cd.rarity == "base" else (4 if cd.rarity == "common" else 2)
		for k in w:
			pool.append(id)
	var out: Array = []
	var guard := 0
	while out.size() < 3 and not pool.is_empty() and guard < 200:
		guard += 1
		var id: String = pool[rng.randi_range(0, pool.size() - 1)]
		if not id in out:
			out.append(id)
	return out

## Take offer[i] (or -1 to skip). Then the next day starts.
func take(i: int) -> void:
	if phase != "offer":
		return
	if i >= 0 and i < offer.size():
		var id: String = offer[i]
		if card(id).kind == "passive":
			passives.append(id)
		else:
			deck.append(id)
			discard.append(id)
	offer.clear()
	phase = "touch"
	deal()

func days_left() -> int:
	return DAYS_PER_WEEK - day

func result() -> Dictionary:
	var grown := 0
	var grand := 0
	var alive := 0
	for p in cells():
		var c := at(p)
		if is_plant(c):
			alive += 1
			if stage(c) >= 1 and not is_flower(c):
				grown += 1
			if stage(c) == 2:
				grand += 1
	return {"alive": alive, "grown": grown, "grand": grand, "deaths": deaths, "fans": total_fans, "weeks": weeks_held, "won": won}

# ------------------------------------------------------------------ the hint (placement nudge)

## How good the garden looks after tonight, for the hint and the bot. It plays tonight on a copy
## (as if the rest of the day passes), then values Fans tonight, what the plants will be worth
## once grown, water safety, wilts and graves.
func value(graves_base := -1) -> float:
	var r = copy()
	r.phase = "touch"
	if graves_base < 0:
		graves_base = graves()
	var graves_pre: int = r.graves()
	var cleared := maxi(0, graves_base - graves_pre)
	r._night_only()
	var v: float = float(r.last_night.total) * 1.5
	for p in r.cells():
		var c: Dictionary = r.at(p)
		if c.type == "grave":
			v -= 8.0
		elif c.type == "well":
			# a well is worth the plants and soil it serves
			for q in r.around(p):
				if r.at(q).type == "soil":
					v += 0.3
		elif is_plant(c):
			if is_flower(c):
				var n := 0
				for q in r.around(p):
					if is_plant(r.at(q)) and not is_flower(r.at(q)):
						n += 1
				v += 1.0 + n * (1.2 if r.bloomed(c) else 0.8)
			else:
				v += float(r.power(p, true)) * (0.7 if stage(c) == 0 else 1.0) + float(c.growth) * 0.2
			var t: int = r.thirst(p)
			if c.wilt > 0:
				v -= 5.0
			elif not r.near_well(p) and c.water < t:
				v -= 2.0  # dry tomorrow night
	# old graves are not this move's fault; a cleared one is worth a little
	return v + float(graves_pre) * 8.0 + float(cleared) * 2.0

func graves() -> int:
	var n := 0
	for c in grid:
		if c.type == "grave":
			n += 1
	return n

## Night only, no offer or gig (for the hint's look-ahead).
func _night_only() -> void:
	var keep_week := week_fans
	var keep_total := total_fans
	var keep_day := day
	night()
	week_fans = keep_week
	total_fans = keep_total
	day = keep_day
	phase = "touch"
	over = false

## Value of playing hand[i] on p, without touching this run.
func score_play(i: int, p := Vector2i(-1, -1)) -> float:
	var r = copy()
	r.touch = 0   # never let the copy start a real night inside play()
	if r.play(i, p) == "":
		return -INF
	return r.value(graves())

## The best squares for hand[i]: every target within a hair of the best score.
func best_targets(i: int) -> Array:
	if i < 0 or i >= hand.size():
		return []
	var best := -INF
	var scores := {}
	for p in targets(hand[i]):
		var s := score_play(i, p)
		scores[p] = s
		best = maxf(best, s)
	var out: Array = []
	for p in scores.keys():
		if scores[p] >= best - 0.05 and best > -INF:
			out.append(p)
	return out
