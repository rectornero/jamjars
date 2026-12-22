extends RefCounted
## Deep Cuts at the Merch Stand (Nero 21 Dec 15:46 card: "Own gacha banner"). The 24 Deep Cuts cards
## come from their own banner, open for good, the same way as the B-Sides (scripts/bsides_banner.gd):
## no packs, no money on chance (pulls cost Mulch earned by playing), odds printed, every card can be
## taken directly on the Merch Table for coins, and a card you own leaves the pool.
## Card rarity -> stand rarity: Common and Silver = 3 stars, Gold = 4 stars, Thorn = 5 stars.
const B = preload("res://scripts/battle/battle_rules.gd")
const BS = preload("res://scripts/bsides_banner.gd")

const ID := "deep_cuts"
const PREFIX := "dk_"

static func item_id(card_id: String) -> String:
	return PREFIX + card_id

static func card_of(item_id: String) -> String:
	return item_id.substr(PREFIX.length()) if item_id.begins_with(PREFIX) else ""

static func all_cards() -> Array:
	var out: Array = []
	for b in ["doom", "pit", "epic", "grim"]:
		out.append_array(B.DC.CARDS.get(b, []))
	return out

static func is_deep_cut(card_id: String) -> bool:
	return card_id in all_cards()

static func banner() -> Dictionary:
	var pool: Array = [{"id": "deep_cuts_coin2", "name": "2 Merch coins", "rarity": "common", "coins": 2,
		"art": "res://assets/merch/coins/coin_2.png", "blurb": "Two coins for the Merch Table. Found under a monitor wedge."}]
	for b in ["doom", "pit", "epic", "grim"]:
		for cid in B.DC.CARDS.get(b, []):
			var cd: Dictionary = B.card(cid)
			var r := str(B.RARITY.get(cid, ""))
			var rw: String = {"": "Common", "silver": "Silver", "gold": "Gold", "thorn": "Thorn"}[r]
			pool.append({"id": item_id(cid), "name": str(cd.get("name", cid)), "rarity": BS.STAR[r], "once": true,
				"card": cid, "band": b, "art": BS._art(cid),
				"blurb": "%s card for %s decks (%s). %s" % [rw, BS.BAND_NAME[b], "plant" if cid.begins_with("sow_") else "spell", str(cd.get("text", ""))]})
	return {"id": ID, "title": "Deep Cuts", "tagline": "Album tracks for the fans who stay until the lights come on.",
		"hero": "res://assets/battle/cards/dc_reunion_tour.jpg",
		"cost": {"mulch": 5, "lumens": 1}, "rates": BS.RATES.duplicate(), "pool": pool,
		"pity": preload("res://scripts/featured.gd").PITY.duplicate()}

## The Deep Cuts cards owned in this gacha.
static func owned_cards(gacha) -> Array:
	var out: Array = []
	for cid in all_cards():
		if gacha != null and gacha.owns(item_id(cid)):
			out.append(cid)
	return out
