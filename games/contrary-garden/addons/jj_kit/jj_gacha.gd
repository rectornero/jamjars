extends RefCounted
## Jam Jars free gacha (parody). Shared by every Jam Jar; copy with tools/sync_kit.py.
##
## The rules this file enforces (see TEMPLATE.md, section "Free gacha"):
## - Pulls cost an in-game resource the game earns by play, or Lumens converted in
##   from the player's wallet. Nothing here is ever sold for money.
## - Odds are exact, computed from the banner and always printed on its face.
## - No spark, no rate-up tricks. Guarantees (pity) are opt-in per banner, key "pity" {rarity: N}:
##   at least one item of that rarity OR BETTER in every N pulls on that banner. Counters never
##   expire, never reset with time and never cost anything (Contrary Garden, Nero 21 Dec 15:55).
## - Every item can also be TAKEN directly at a fixed price, which is always cheaper
##   than pulling for that item on average. Pulling is for the ceremony.
## - "Open the greenhouse" (unlock_all) shows everything as owned, without seals.
## - Banners never close. A "Highlighted now" window is story only; after it the
##   banner says "Banner has ended." once and stays open forever.
## - Pulled items can't be traded. Only items earned by play can.
## - The game never grants Lumens. This file can only spend them.
## - Duplicates only add to a count. No refunds, no dupe currency.

const LUMENS := "lumens"

## Rarity table shared by every jar. Colour + shape + word, so rarity never relies on colour alone.
## take_pulls: the direct price, in pulls of the banner's cost.
const RARITIES := {
	"common": {"word": "Common", "shape": "●", "color": Color("#bfe3c8"), "take_pulls": 1, "order": 0},
	"rare": {"word": "Rare", "shape": "◆", "color": Color("#a9c8f0"), "take_pulls": 3, "order": 1},
	"epic": {"word": "Epic", "shape": "▲", "color": Color("#c9a6dc"), "take_pulls": 10, "order": 2},
	"legend": {"word": "Legend", "shape": "★", "color": Color("#ffc59e"), "take_pulls": 30, "order": 3},
}
const DEFAULT_RATES := {"common": 70.0, "rare": 22.0, "epic": 7.0, "legend": 1.0}

signal changed

## id -> banner dictionary. Banner keys:
##   id, title, tagline, pool: [{id, name, rarity, blurb?}], rates? {rarity: percent},
##   cost: {currency_id: amount per pull} (game resource and/or "lumens"),
##   highlight? {label, ends_unix}
var banners := {}
var banner_order: Array = []
## Game resources the player earned by play, e.g. {"mulch": 12}. Lumens live in the wallet, not here.
var resources := {}
## item id -> {count, source: "pulled" | "taken" | "earned", first_banner}
var owned := {}
var greenhouse := false
## Legal switch: false hides pulling and keeps Take and the collection (e.g. loot-box rules for minors).
var pulls_enabled := true
var gag_seen := {}
var pulls_total := 0
## Guarantees: banner id -> {rarity: pulls since the last item of that rarity or better}.
var since := {}
var wallet = null  # a jj_lumens_stub.gd instance, or null when the jar has no Lumens
var rng := RandomNumberGenerator.new()
var _items := {}  # item id -> item dictionary (with banner id)


func _init(seed_value: int = 0) -> void:
	rng.seed = seed_value if seed_value != 0 else int(Time.get_unix_time_from_system())


func add_banner(b: Dictionary) -> void:
	assert(b.has("id") and b.has("pool") and b.has("cost"), "banner needs id, pool, cost")
	if not b.has("rates"):
		b["rates"] = DEFAULT_RATES.duplicate()
	for it in b.pool:
		assert(RARITIES.has(it.rarity), "unknown rarity " + str(it.rarity))
		var copy: Dictionary = it.duplicate()
		copy["banner"] = b.id
		_items[it.id] = copy
	banners[b.id] = b
	if not banner_order.has(b.id):
		banner_order.append(b.id)


## A game may price direct takes in its own currency: currency -> {rarity: price} (Contrary Garden: coins).
var take_table := {}


func item(id: String) -> Dictionary:
	return _items.get(id, {})


# --- Odds -------------------------------------------------------------------

## Exact chance (0..1) of each item on one pull, from the banner rates.
## Rarities with no items in the pool hand their share to the others, pro rata.
## Items marked "once" (a game's cards and skins) leave the pool when owned, so they never repeat;
## their rarity's share goes to what is left by the same rule.
func odds(banner_id: String) -> Dictionary:
	var b: Dictionary = banners[banner_id]
	var counts := {}
	for it in b.pool:
		if _live(it):
			counts[it.rarity] = counts.get(it.rarity, 0) + 1
	var live_total := 0.0
	for r in counts:
		live_total += float(b.rates.get(r, 0.0))
	var out := {}
	for it in b.pool:
		if not _live(it) or live_total <= 0.0:
			out[it.id] = 0.0
			continue
		var share := float(b.rates.get(it.rarity, 0.0)) / live_total
		out[it.id] = share / counts[it.rarity]
	return out


func _live(it: Dictionary) -> bool:
	return not (it.get("once", false) and owned.has(it.id))


## Rows for the odds table printed on the banner: [{rarity, word, shape, percent, each_percent, items}]
func odds_table(banner_id: String) -> Array:
	var per_item := odds(banner_id)
	var rows := {}
	for it in banners[banner_id].pool:
		var r: String = it.rarity
		if not _live(it):
			continue
		if not rows.has(r):
			rows[r] = {"rarity": r, "word": RARITIES[r].word, "shape": RARITIES[r].shape, "percent": 0.0, "each_percent": per_item[it.id] * 100.0, "items": 0}
		rows[r].percent += per_item[it.id] * 100.0
		rows[r].items += 1
	var arr: Array = rows.values()
	arr.sort_custom(func(a, b): return RARITIES[a.rarity].order > RARITIES[b.rarity].order)
	return arr


# --- Paying -----------------------------------------------------------------

## Currencies the player can pay this banner with, in banner order.
func currencies(banner_id: String) -> Array:
	return banners[banner_id].cost.keys()


func balance(currency: String) -> int:
	if currency == LUMENS:
		return wallet.balance if wallet != null else 0
	return int(resources.get(currency, 0))


func pull_price(banner_id: String, currency: String, n: int = 1) -> int:
	return int(banners[banner_id].cost[currency]) * n


## Direct price of one item: its rarity's take_pulls times one pull, in that currency.
func take_price(item_id: String, currency: String) -> int:
	var it := item(item_id)
	if take_table.has(currency):
		return int(take_table[currency].get(it.rarity, 0))
	return int(RARITIES[it.rarity].take_pulls) * pull_price(it.banner, currency)


## Expected number of pulls to get this exact item once (1 / chance).
func expected_pulls_for(item_id: String) -> float:
	var it := item(item_id)
	var o := float(odds(it.banner).get(item_id, 0.0))
	return 1.0 / o if o > 0.0 else INF


func can_afford(currency: String, amount: int) -> bool:
	return balance(currency) >= amount


func _pay(currency: String, amount: int) -> bool:
	if not can_afford(currency, amount):
		return false
	if currency == LUMENS:
		return wallet.convert_into_game(amount, "pull")
	resources[currency] = int(resources.get(currency, 0)) - amount
	return true


## The game calls this when the player earns a resource by play (never for Lumens).
func add_resource(currency: String, amount: int) -> void:
	assert(currency != LUMENS, "games never reward Lumens")
	assert(amount >= 0)
	resources[currency] = int(resources.get(currency, 0)) + amount
	changed.emit()


# --- Pulling and taking -----------------------------------------------------

## Pull n times (1 or 10). Returns [] when the player can't pay.
## Each result: {id, name, rarity, new: bool, guaranteed: bool}. Order is the reveal order. Odds are the
## same on every pull, except that a due guarantee rolls only among its rarity and better.
func pull(banner_id: String, currency: String, n: int = 1) -> Array:
	if not pulls_enabled or not _pay(currency, pull_price(banner_id, currency, n)):
		return []
	var out: Array = []
	for i in n:
		# odds again on every roll: a card or skin pulled earlier in a ten-pull has left the pool
		var per_item := odds(banner_id)
		var forced := _forced_tier(banner_id)
		var was_forced := forced != ""
		if was_forced:
			# a guarantee is due: same odds, only among the guaranteed rarity and better
			var tier: int = RARITIES[forced].order
			var sum := 0.0
			for it in banners[banner_id].pool:
				if RARITIES[it.rarity].order < tier:
					per_item[it.id] = 0.0
				sum += float(per_item.get(it.id, 0.0))
			for k in per_item:
				per_item[k] = float(per_item[k]) / sum if sum > 0.0 else 0.0
		var roll := rng.randf()
		var picked := ""
		var acc := 0.0
		for it in banners[banner_id].pool:
			acc += float(per_item.get(it.id, 0.0))
			if roll < acc and float(per_item.get(it.id, 0.0)) > 0.0:
				picked = it.id
				break
		if picked == "":
			# float rounding at the very top: the last item still in the pool
			for it in banners[banner_id].pool:
				if float(per_item.get(it.id, 0.0)) > 0.0:
					picked = it.id
		_count(banner_id, str(item(picked).get("rarity", "common")))
		var g := _grant(picked, "pulled", banner_id)
		g["guaranteed"] = was_forced
		out.append(g)
	pulls_total += n
	changed.emit()
	return out


# --- Guarantees (pity) -------------------------------------------------------

## The banner's guarantees {rarity: N}, {} when it has none.
func pity(banner_id: String) -> Dictionary:
	return banners[banner_id].get("pity", {}) if banners.has(banner_id) else {}


## True while an item of this rarity or better is still in the pool (owned "once" items leave it).
func pity_live(banner_id: String, rarity: String) -> bool:
	var tier: int = RARITIES[rarity].order
	for it in banners[banner_id].pool:
		if RARITIES[it.rarity].order >= tier and _live(it) and float(banners[banner_id].rates.get(it.rarity, 0.0)) > 0.0:
			return true
	return false


## Pulls until the guarantee lands: 1 = the very next pull. 0 when the banner has no such guarantee.
func pity_left(banner_id: String, rarity: String) -> int:
	var n := int(pity(banner_id).get(rarity, 0))
	if n <= 0:
		return 0
	return maxi(1, n - int(since.get(banner_id, {}).get(rarity, 0)))


## The highest guaranteed rarity that is due on this pull, or "".
func _forced_tier(banner_id: String) -> String:
	var best := ""
	for r in pity(banner_id):
		if pity_left(banner_id, r) == 1 and pity_live(banner_id, r):
			if best == "" or RARITIES[r].order > RARITIES[best].order:
				best = r
	return best


func _count(banner_id: String, got: String) -> void:
	var p := pity(banner_id)
	if p.is_empty():
		return
	var s: Dictionary = since.get(banner_id, {})
	for r in p:
		s[r] = 0 if RARITIES[got].order >= RARITIES[r].order else int(s.get(r, 0)) + 1
	since[banner_id] = s


## Take one item directly, no chance involved.
func take(item_id: String, currency: String) -> bool:
	if not _pay(currency, take_price(item_id, currency)):
		return false
	_grant(item_id, "taken", item(item_id).banner)
	changed.emit()
	return true


## The game calls this for an item earned by play. Only these can ever be traded.
func grant_earned(item_id: String) -> void:
	_grant(item_id, "earned", item(item_id).get("banner", ""))
	changed.emit()


func _grant(item_id: String, source: String, banner_id: String) -> Dictionary:
	var it := item(item_id)
	var is_new := not owned.has(item_id)
	if is_new:
		owned[item_id] = {"count": 1, "source": source, "first_banner": banner_id}
	else:
		owned[item_id].count += 1
		if source == "earned":
			owned[item_id].source = "earned"
	return {"id": item_id, "name": it.get("name", item_id), "rarity": it.get("rarity", "common"), "new": is_new}


# --- Collection -------------------------------------------------------------

func owns(item_id: String) -> bool:
	return greenhouse or owned.has(item_id)


## Seal shown in the collection: "Pulled", "Taken", "Earned", "Greenhouse" (unlocked, no seal) or "".
func seal(item_id: String) -> String:
	if owned.has(item_id):
		return String(owned[item_id].source).capitalize()
	return "Greenhouse" if greenhouse else ""


func is_tradeable(item_id: String) -> bool:
	return owned.has(item_id) and owned[item_id].source == "earned"


func unlock_all(on: bool = true) -> void:
	greenhouse = on
	changed.emit()


func complete(banner_id: String) -> bool:
	for it in banners[banner_id].pool:
		if not owns(it.id):
			return false
	return true


# --- Highlight window and the gag -------------------------------------------

## "" while highlighted or never highlighted; "ended" after the window.
func highlight_state(banner_id: String, now_unix: float = -1.0) -> String:
	var b: Dictionary = banners[banner_id]
	if not b.has("highlight"):
		return ""
	var now := now_unix if now_unix >= 0.0 else Time.get_unix_time_from_system()
	return "ended" if now >= float(b.highlight.get("ends_unix", INF)) else "highlighted"


## True once per banner after its window: show "Banner has ended." then open it.
func take_ended_gag(banner_id: String, now_unix: float = -1.0) -> bool:
	if highlight_state(banner_id, now_unix) != "ended" or gag_seen.has(banner_id):
		return false
	gag_seen[banner_id] = true
	changed.emit()
	return true


# --- Save -------------------------------------------------------------------

func to_dict() -> Dictionary:
	return {"v": 1, "resources": resources.duplicate(), "owned": owned.duplicate(true), "greenhouse": greenhouse,
		"gag_seen": gag_seen.duplicate(), "pulls_total": pulls_total, "since": since.duplicate(true), "rng_seed": str(rng.seed), "rng_state": str(rng.state)}


func from_dict(d: Dictionary) -> void:
	resources = d.get("resources", {}).duplicate()
	owned = d.get("owned", {}).duplicate(true)
	greenhouse = bool(d.get("greenhouse", false))
	gag_seen = d.get("gag_seen", {}).duplicate()
	pulls_total = int(d.get("pulls_total", 0))
	since = d.get("since", {}).duplicate(true)
	if d.has("rng_seed"):
		rng.seed = int(d.rng_seed)
		rng.state = int(d.rng_state)
	changed.emit()
