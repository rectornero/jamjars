extends RefCounted
## B-Sides at the Merch Stand (Nero 17 Dec 06:52: "From the gacha"). The 24 B-Sides cards come from
## their own banner, open for good (no week, no end date). Studio gacha rules hold: no packs, no money
## on chance (pulls cost Mulch earned by playing), odds printed, every card can be taken directly on
## the Merch Table for coins, and a card you own leaves the pool, so pulls never repeat a card.
## Card rarity -> stand rarity: Common and Silver = 3 stars, Gold = 4 stars, Thorn = 5 stars.
## When every card is owned, the banner still pays coins (the coin item never leaves the pool).
const B = preload("res://scripts/battle/battle_rules.gd")

const ID := "b_sides"
const PREFIX := "bs_"
const STAR := {"": "common", "silver": "common", "gold": "rare", "thorn": "legend"}
## Thorns are 4 of 24 cards and 1 per deck: 6% keeps the whole set within reach of pulls alone.
const RATES := {"common": 70.0, "rare": 24.0, "legend": 6.0}
## Merch Table price of a B-Sides Common or Silver card (Gold 10 and Thorn 25 come from featured.TAKE_COINS).
const TAKE_COMMON := 3
const BAND_NAME := {"doom": "Overgrowth", "pit": "Mosh", "epic": "Choir", "grim": "Blight"}

static func item_id(card_id: String) -> String:
	return PREFIX + card_id

static func card_of(item_id: String) -> String:
	return item_id.substr(PREFIX.length()) if item_id.begins_with(PREFIX) else ""

static func all_cards() -> Array:
	var out: Array = []
	for b in ["doom", "pit", "epic", "grim"]:
		out.append_array(B.EXPANSION_CARDS.get(b, []))
	return out

static func is_bside(card_id: String) -> bool:
	return card_id in all_cards()

static func _art(cid: String) -> String:
	if cid.begins_with("sow_"):
		return "res://assets/merch/cards/%s.jpg" % cid.substr(4)
	return "res://assets/battle/cards/%s.jpg" % cid

static func banner() -> Dictionary:
	var pool: Array = [{"id": "b_sides_coin2", "name": "2 Merch coins", "rarity": "common", "coins": 2,
		"art": "res://assets/merch/coins/coin_2.png", "blurb": "Two coins for the Merch Table. Somebody's bus fare."}]
	for b in ["doom", "pit", "epic", "grim"]:
		for cid in B.EXPANSION_CARDS.get(b, []):
			var cd: Dictionary = B.card(cid)
			var r := str(B.RARITY.get(cid, ""))
			var rw: String = {"": "Common", "silver": "Silver", "gold": "Gold", "thorn": "Thorn"}[r]
			pool.append({"id": item_id(cid), "name": str(cd.get("name", cid)), "rarity": STAR[r], "once": true,
				"card": cid, "band": b, "art": _art(cid),
				"blurb": "%s card for %s decks (%s). %s" % [rw, BAND_NAME[b], "plant" if cid.begins_with("sow_") else "spell", str(cd.get("text", ""))]})
	return {"id": ID, "title": "B-Sides", "tagline": "Twenty-four deep cuts the bands never played live. Until tonight.",
		"hero": "res://assets/battle/cards/xp_bridge.jpg",
		"cost": {"mulch": 5, "lumens": 1}, "rates": RATES.duplicate(), "pool": pool,
		"pity": preload("res://scripts/featured.gd").PITY.duplicate()}

## The B-Sides cards owned in this gacha (greenhouse = all).
static func owned_cards(gacha) -> Array:
	var out: Array = []
	for cid in all_cards():
		if gacha != null and gacha.owns(item_id(cid)):
			out.append(cid)
	return out
