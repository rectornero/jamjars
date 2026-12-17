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
const WELL_START := 4         # a new well holds 4 drops
const WELL_MAX := 6           # and at most 6 (9 with Drip Line)
const WELL_REFILL := 1        # groundwater: +1 drop every night
const STAGE_POWER := [0, 2, 5]   # seedling, grown, grand
# Fans the band must earn in a week to hold the stage (tuned with tests/card_sim.gd).
const WEEK_TARGET := [60, 280, 650]
const GIGS := ["Sister Vex's chapel steps", "Grimgor's back bar", "the Marrow Country festival"]
const STARTER_DECK := ["sow_daisy", "sow_daisy", "sow_fern", "sow_fern", "sow_thistle", "sow_thistle", "sow_amp_lily",
	"baptise", "baptise", "baptise", "well", "shovel"]

## Card-run numbers per species. Types come from data.gd (the metal ring); only bands use them here.
const SP := {
	# Roles (Nero 8 Dec 10:54: "make them as distinct as possible"): each plant changes where you sow it.
	"daisy": {"power": 1, "thirst": 1, "grow": 1, "grand": 4, "perk": "martyr", "role": "The Sacrifice",
		"tag": "Grows in 1 night. Dies for its friends.", "perk_help": "Grows up after 1 night. When it dies, each plant touching it earns +1 Fan a night for good."},
	"fern": {"power": 1, "thirst": 1, "grow": 4, "grand": 8, "perk": "slow", "role": "The Slow Burn",
		"tag": "Slow to grow, then never thirsty.", "perk_help": "Takes 4 nights to grow. Once grown it never drinks, and earns +1 more Fan for every night it stays grown (up to +5)."},
	"thistle": {"power": 4, "thirst": 1, "grow": 3, "grand": 7, "perk": "sweaty", "role": "The Bruiser",
		"tag": "The biggest earner. Makes neighbours thirsty.", "perk_help": "Earns the most Fans. Plants touching it drink 1 extra drop a night."},
	"rose": {"power": 2, "thirst": 2, "grow": 3, "grand": 6, "perk": "diva", "role": "The Diva",
		"tag": "Thirsty star. Loves water.", "perk_help": "Drinks 2 drops a night. Earns +2 Fans while it holds 2 or more drops. Gets stronger when a plant touching it dies."},
	"moss": {"power": 0, "thirst": 0, "grow": 2, "grand": 5, "perk": "carpet", "role": "The Floor",
		"tag": "Never drinks. Loves company. Grows on graves.", "perk_help": "Never drinks. Earns +1 Fan for each plant touching it. The only seed you can sow on a grave."},
	"nightshade": {"power": 2, "thirst": 1, "grow": 4, "grand": 7, "perk": "loner", "role": "The Loner",
		"tag": "Strong alone. Steals water.", "perk_help": "Earns +3 Fans when no plant touches it. Steals 1 drop a night from each plant touching it."},
	"amp_lily": {"power": 0, "thirst": 1, "grow": 2, "anthem": "power", "tag": "Flower: boosts its neighbours.", "perk_help": "Earns nothing itself. In bloom, plants touching it earn +1 Fan a night."},
	"riot_poppy": {"power": 0, "thirst": 1, "grow": 2, "anthem": "riot", "tag": "Flower: big boost, thirsty crowd.", "perk_help": "Earns nothing itself. In bloom, plants touching it earn +2 Fans a night but drink 1 extra drop."},
	"hush_tulip": {"power": 0, "thirst": 0, "grow": 3, "anthem": "shade", "tag": "Flower: saves water.", "perk_help": "Earns nothing itself. In bloom, plants touching it drink 1 drop less."},
	"ballad_iris": {"power": 0, "thirst": 1, "grow": 3, "anthem": "grow", "tag": "Flower: speeds up growing.", "perk_help": "Earns nothing itself. In bloom, plants touching it grow 1 extra night each night."},
	"requiem_orchid": {"power": 0, "thirst": 1, "grow": 3, "anthem": "ward", "tag": "Flower: nobody dies here.", "perk_help": "Earns nothing itself. In bloom, plants touching it can wilt but never die."},
}

## Typed bands (Nero's classic pick "Bands of the same type", 7 Dec): every bandmate gives +1 power,
## and each metal type adds its own bonus.
const BAND_HELP := {
	"pit": "Mosh band: +1 more power for each bandmate.",
	"doom": "Overgrowth band: drinks 1 less.",
	"grim": "Blight band: grows 1 extra each night.",
	"epic": "Choir: every Choir plant in the whole linked chain counts as a bandmate, and they share water.",
}

## Every card. kind "active" goes in the deck; "passive" stays on your table for the whole run.
## target: soil, plant, grown, grave_or_plant, any, none.
const BASE_CARDS := {
	"baptise": {"kind": "active", "name": "Baptise", "target": "any", "rarity": "base",
		"short": "Water: +2 here, +1 on each side",
		"text": "The square you pick gets +2 drops, and the 4 squares touching it get +1. A plant holds up to 3 drops."},
	"well": {"kind": "active", "name": "Dig a Well", "target": "soil_or_grave", "rarity": "base",
		"short": "A water tank for its neighbours",
		"text": "Empty soil or a grave becomes a well holding 4 drops (max 6, +1 every night). At night, plants touching it that are short of a drink take it from the well while it lasts. Water cards played on a well fill it."},
	"shovel": {"kind": "active", "name": "Shovel", "target": "grave_or_plant", "rarity": "base",
		"short": "Harvest a plant, or clear a grave",
		"text": "Pull up a grown plant and cash it in: 2 nights of its Fans right now. A seedling just comes out. A cleared grave feeds the 4 plants touching it: +1 night of growth and +1 drop each."},
	"downpour": {"kind": "active", "name": "Downpour", "target": "any", "rarity": "common",
		"short": "Rain: +1 drop on a 3 x 3",
		"text": "Every plant in the 3 x 3 around the square you pick gets +1 drop."},
	"fertilise": {"kind": "active", "name": "Bone Meal", "target": "plant", "rarity": "common",
		"short": "Grow one plant 2 nights faster",
		"text": "One plant grows 2 nights' worth right now, and gets +1 drop."},
	"mosh": {"kind": "active", "name": "Mosh", "target": "grown", "rarity": "rare",
		"short": "+1 Fan a night, for good",
		"text": "A grown plant takes a scar. Each scar makes it earn +1 Fan every night (up to 3 scars)."},
	"encore": {"kind": "active", "name": "Encore!", "target": "none", "rarity": "rare",
		"short": "A free extra card",
		"text": "Does not use up your touch: you get 3 new cards and play one of them as well."},
	"drip_line": {"kind": "passive", "name": "Drip Line", "rarity": "rare",
		"short": "Wells reach 2 squares away",
		"text": "Every well serves the plants up to 2 squares away, not just the 4 touching it, and holds up to 9 drops."},
	"thick_roots": {"kind": "passive", "name": "Thick Roots", "rarity": "rare",
		"short": "Grown plants drink 1 less",
		"text": "Every grown plant drinks 1 drop less each night."},
	"mosh_pit": {"kind": "passive", "name": "Mosh Pit", "rarity": "rare",
		"short": "Bands earn more",
		"text": "Each bandmate gives +1 more Fan a night."},
	"roadie": {"kind": "passive", "name": "Roadie", "rarity": "rare",
		"short": "See 4 cards, not 3",
		"text": "Every touch shows you 4 cards to choose from."},
	"fan_club": {"kind": "passive", "name": "Fan Club", "rarity": "rare",
		"short": "Grand plants earn +3",
		"text": "Plants in their grand (last) form earn 3 more Fans every night."},
	"compost_heap": {"kind": "passive", "name": "Compost Heap", "rarity": "common",
		"short": "A death feeds its neighbours",
		"text": "When a plant dies, the plants touching it grow 2 nights closer to grown."},
	"rain_dance": {"kind": "passive", "name": "Rain Dance", "rarity": "common",
		"short": "The 2 driest plants get a drink",
		"text": "Every night, before anyone drinks, the 2 plants with the fewest drops get +1 drop."},
	"grow_lamp": {"kind": "passive", "name": "Grow Lamp", "rarity": "common",
		"short": "Seedlings grow twice as fast",
		"text": "A seedling that had its water grows 2 nights' worth each night instead of 1."},
	"second_wind": {"kind": "passive", "name": "Second Wind", "rarity": "common",
		"short": "One more dry night to live",
		"text": "A plant dies after 3 dry nights in a row instead of 2."},
}

static var _cards := {}

static func cards() -> Dictionary:
	if _cards.is_empty():
		_cards = BASE_CARDS.duplicate(true)
		for sp in SP.keys():
			var flower: bool = D.SPECIES[sp].kind == "flower"
			_cards["sow_" + sp] = {"kind": "active", "name": "Sow " + D.SPECIES[sp].common.capitalize(), "target": "soil_or_grave" if sp == "moss" else "soil",
				"species": sp, "rarity": "base" if sp in D.STARTER_SPECIES else "common",
				"short": SP[sp].tag,
				"text": (SP[sp].perk_help if flower else "Grown: %d Fans a night. Drinks %d. %s" % [SP[sp].power + STAGE_POWER[1], SP[sp].thirst, SP[sp].perk_help])
					+ " On a %s already growing: +1 night of growth and +1 drop." % D.SPECIES[sp].common}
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
## Epic is the choir (Nero 10:56 "Epic is a bit weak"): it counts its whole connected chain.
func bandmates(p: Vector2i) -> int:
	var c0 := at(p)
	if is_plant(c0) and not is_flower(c0) and D.SPECIES[c0.species].type == "epic":
		return chain(p).size() - 1
	return _near_mates(p)

## Every Epic plant linked to p through Epic neighbours (p included).
func chain(p: Vector2i) -> Array:
	var seen := {p: true}
	var todo: Array = [p]
	while not todo.is_empty():
		var q: Vector2i = todo.pop_back()
		for r in around(q):
			var o := at(r)
			if not seen.has(r) and is_plant(o) and not is_flower(o) and D.SPECIES[o.species].type == "epic":
				seen[r] = true
				todo.append(r)
	return seen.keys()

func _near_mates(p: Vector2i) -> int:
	var c := at(p)
	if not is_plant(c) or is_flower(c):
		return 0
	var n := 0
	for q in around(p):
		var o := at(q)
		if is_plant(o) and not is_flower(o) and D.SPECIES[o.species].type == D.SPECIES[c.species].type:
			n += 1
	return n

func type_of(p: Vector2i) -> String:
	var c := at(p)
	return D.SPECIES[c.species].type if is_plant(c) else ""

func has_beside(p: Vector2i, perk: String, grown_only := true) -> int:
	var n := 0
	for q in around(p):
		var o := at(q)
		if is_plant(o) and not is_flower(o) and SP[o.species].get("perk", "") == perk and (not grown_only or stage(o) >= 1):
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
	var mates := bandmates(p)
	pw += mates * (1 + (1 if has("mosh_pit") else 0) + (1 if D.SPECIES[c.species].type == "pit" else 0))
	match s.perk:
		"slow":
			pw += mini(5, c.get("held", 0))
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
				pw += 3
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
	if s.get("perk", "") == "slow" and stage(c) >= 1:
		t = 0
	t += has_beside(p, "sweaty")
	if not is_flower(c) and bandmates(p) > 0 and D.SPECIES[c.species].type == "doom":
		t -= 1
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
			if c.type == "soil":
				return true
		"soil_or_grave":
			if c.type == "soil" or c.type == "grave":
				return true
		"plant":
			return is_plant(c)
		"grown":
			return is_plant(c) and not is_flower(c) and stage(c) >= 1 and c.get("scars", 0) < 3
		"grave_or_plant":
			return c.type == "grave" or is_plant(c)
		"any":
			return true
	# any Sow card may also graft onto a growing plant of its own species
	if card(id).has("species") and is_plant(c) and c.species == card(id).species:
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
	if not inside(p):
		return
	if is_plant(at(p)):
		at(p).water = mini(MAX_WATER, at(p).water + n)
	elif at(p).type == "well":
		at(p).water = mini(well_max(), int(at(p).get("water", 0)) + n)

## What the Shovel pays for pulling up the plant at p: 2 nights of its Fans (0 for seedlings).
func harvest_value(p: Vector2i) -> int:
	return 2 * fans_of(p) if is_plant(at(p)) else 0

func well_max() -> int:
	return WELL_MAX + (3 if has("drip_line") else 0)

## The wells that serve p (reach 1, or 2 with Drip Line), in reading order.
func wells_for(p: Vector2i) -> Array:
	var out: Array = []
	var reach := 2 if has("drip_line") else 1
	for y in range(-reach, reach + 1):
		for x in range(-reach, reach + 1):
			var q := p + Vector2i(x, y)
			if (x != 0 or y != 0) and absi(x) + absi(y) <= reach and inside(q) and at(q).type == "well":
				out.append(q)
	return out

## Drops the wells around p hold right now (shared with their other plants).
func well_water(p: Vector2i) -> int:
	var n := 0
	for q in wells_for(p):
		n += int(at(q).get("water", 0))
	return n

## Will p go without a drink tonight, as the garden stands (wells counted as if p came first)?
func dry_tonight(p: Vector2i) -> bool:
	var c := at(p)
	return is_plant(c) and int(c.water) + well_water(p) < thirst(p)

## Night step: every plant short of a drink takes it from its wells, the thirstiest first.
func _wells_pour() -> void:
	var ps: Array = []
	for p in cells():
		if is_plant(at(p)) and not wells_for(p).is_empty():
			ps.append(p)
	ps.sort_custom(func(a, b):
		var sa: int = thirst(a) - int(at(a).water)
		var sb: int = thirst(b) - int(at(b).water)
		return sa > sb if sa != sb else (a.y * SIZE + a.x) < (b.y * SIZE + b.x))
	for p in ps:
		var c := at(p)
		var need: int = thirst(p) - int(c.water)
		for w in wells_for(p):
			if need <= 0:
				break
			var give: int = mini(need, int(at(w).get("water", 0)))
			at(w).water = int(at(w).get("water", 0)) - give
			c.water = int(c.water) + give
			need -= give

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
			put(p, {"type": "well", "water": WELL_START})
			line = "A well, cold and deep."
		"shovel":
			if at(p).type == "grave":
				put(p, {"type": "soil"})
				for q in around(p):
					if is_plant(at(q)):
						_grow(q, 1)
						_water(q, 1)
				line = "The grave feeds the soil."
			else:
				var f := harvest_value(p)
				put(p, {"type": "soil"})
				week_fans += f
				total_fans += f
				line = "Harvested: %d Fans." % f if f > 0 else "Pulled up."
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
			if cd.has("species") and is_plant(at(p)):
				_grow(p, 1)
				_water(p, 1)
				line = "Grafted: the %s grows." % D.SPECIES[cd.species].common
			elif cd.has("species"):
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
	var a := "B"   # the Card Run paints only the B line (art desk, 8 Dec)
	if c.form == "S" and c.growth >= s.grow:
		c.form = a
	if stage(c) == 1 and c.growth >= s.grand:
		c.form = c.form + "F"

# ------------------------------------------------------------------ the night

func night() -> void:
	var log := {"fans": {}, "wilted": [], "died": [], "grew": [], "total": 0}
	# 1. Rain Dance: the 2 driest plants get a drink first
	if has("rain_dance"):
		var ps: Array = cells().filter(func(q): return is_plant(at(q)))
		ps.sort_custom(func(a, b): return at(a).water < at(b).water if at(a).water != at(b).water else (a.y * SIZE + a.x) < (b.y * SIZE + b.x))
		for k in mini(2, ps.size()):
			_water(ps[k], 1)
	# 1b. Nightshade poison: plants beside a grown nightshade lose 1 water
	for p in cells():
		var c := at(p)
		if is_plant(c) and not (not is_flower(c) and c.species == "nightshade"):
			for k in has_beside(p, "loner"):
				c.water = maxi(0, c.water - 1)
	# 1c. Epic bands share water: a member short of a drink takes it from a wet bandmate
	for p in cells():
		var c := at(p)
		if not is_plant(c) or is_flower(c) or type_of(p) != "epic":
			continue
		var need := thirst(p) - int(c.water)
		for q in around(p):
			if need <= 0:
				break
			var o := at(q)
			if is_plant(o) and not is_flower(o) and type_of(q) == "epic":
				var spare: int = mini(need, int(o.water) - thirst(q))
				if spare <= 0:
					continue
				o.water -= spare
				c.water += spare
				need -= spare
	# 1d. wells pour for the plants short of a drink
	_wells_pour()
	# 2. drink, read from the evening's garden (anthems and wells as they stand at dusk)
	var plan := {}
	for p in cells():
		var c := at(p)
		if not is_plant(c):
			continue
		var t := thirst(p)
		var ok: bool = c.water >= t
		var extra := 0
		for a in anthems(p):
			if a == "grow":
				extra += 1
		if has("grow_lamp") and stage(c) == 0:
			extra += 1
		if not is_flower(c) and bandmates(p) > 0 and type_of(p) == "grim":
			extra += 1
		plan[p] = {"t": t, "ok": ok, "extra": extra, "ward": "ward" in anthems(p)}
	var dead: Array = []
	for p in plan.keys():
		var c := at(p)
		var pl: Dictionary = plan[p]
		c.nights = c.get("nights", 0) + 1
		c.water = maxi(0, c.water - pl.t)
		if pl.ok:
			c.wilt = 0
			var before: String = c.form
			_grow(p, 1 + pl.extra)
			if c.form != before:
				log.grew.append(p)
			elif stage(c) >= 1:
				c.held = c.get("held", 0) + 1   # nights spent grown (the fern's slow burn)
		else:
			c.wilt = c.get("wilt", 0) + 1
			if c.wilt >= wilt_limit() and not pl.ward:
				dead.append(p)
			else:
				log.wilted.append(p)
	for p in dead:
		var sp: String = at(p).species
		put(p, {"type": "grave", "species": sp})
		deaths += 1
		log.died.append(p)
		for q in around(p):
			var o := at(q)
			if not is_plant(o) or is_flower(o):
				continue
			# a daisy dies for the plants beside it; a rose feeds on any death beside it
			if (sp == "daisy" or o.species == "rose") and o.get("scars", 0) < 3:
				o.scars = o.get("scars", 0) + 1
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
	# groundwater seeps back into every well
	for p in cells():
		if at(p).type == "well":
			at(p).water = mini(well_max(), int(at(p).get("water", 0)) + WELL_REFILL)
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
			v += float(c.get("water", 0)) * 0.4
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
			elif r.dry_tonight(p):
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
