extends RefCounted
## Nonna's Biscuit Tin: the jar's one banner. Everything in it is cosmetic: card backs, tablecloths
## and teacups. Pulls cost Biscuits (earned per finished evening) or Lumens from the shared stub.

const DEFAULTS := {"back": "back_plain", "cloth": "cloth_pink", "cup": "cup_plain"}

const ITEMS := [
	{"id": "back_check", "name": "Kitchen Check", "rarity": "common", "kind": "back", "blurb": "The deck from the drawer with the elastic bands."},
	{"id": "back_stripes", "name": "Deckchair Stripes", "rarity": "common", "kind": "back", "blurb": "Smells faintly of sun cream."},
	{"id": "back_dots", "name": "Polka Pink", "rarity": "common", "kind": "back", "blurb": "A gift from Pia. Nonna uses it to be polite."},
	{"id": "cloth_blue", "name": "Blue Gingham", "rarity": "common", "kind": "cloth", "blurb": "The Tuesday tablecloth."},
	{"id": "cup_espresso", "name": "Espresso Cup", "rarity": "common", "kind": "cup", "blurb": "After nine in the evening. She says it helps her sleep."},
	{"id": "cup_mug", "name": "World's Okay-est Grandchild", "rarity": "common", "kind": "cup", "blurb": "You gave it to her as a joke. She uses it every day."},
	{"id": "back_lemons", "name": "Lemon Grove", "rarity": "rare", "kind": "back", "blurb": "Bought on a coach trip in 1974."},
	{"id": "back_waves", "name": "Postcard Sea", "rarity": "rare", "kind": "back", "blurb": "From the summer the beach umbrella flew away."},
	{"id": "back_tram", "name": "Tram Tickets", "rarity": "rare", "kind": "back", "blurb": "Line 7, every ticket she ever kept."},
	{"id": "cloth_lemons", "name": "Lemon Oilcloth", "rarity": "rare", "kind": "cloth", "blurb": "Wipes clean. Has seen things."},
	{"id": "cup_moka", "name": "The Moka Pot", "rarity": "rare", "kind": "cup", "blurb": "Straight from the stove. Nobody else is allowed to make the coffee."},
	{"id": "back_doily", "name": "Doily Deck", "rarity": "epic", "kind": "back", "blurb": "Hand-crocheted backs. Impossible to shuffle. Worth it."},
	{"id": "cloth_lace", "name": "Sunday Lace", "rarity": "epic", "kind": "cloth", "blurb": "Only comes out for birthdays and the priest."},
	{"id": "cup_gold", "name": "Gold-Rim Wedding Cup", "rarity": "epic", "kind": "cup", "blurb": "One of the six. Four survived. This is one of the four."},
	{"id": "back_boat", "name": "Nonno's Deck", "rarity": "legend", "kind": "back", "blurb": "Grandpa's fishing-boat deck. She lets you use it. That means something."},
	{"id": "cloth_linen", "name": "Plain Linen", "rarity": "common", "kind": "cloth", "blurb": "For when the cards should do the talking."},
]


static func banners() -> Array:
	return [{
		"id": "biscuit_tin",
		"title": "Nonna's Biscuit Tin",
		"tagline": "There are never biscuits in the biscuit tin. There are, however, card backs.",
		"cost": {"biscuits": 5, "lumens": 1},
		"pool": ITEMS,
	}]


static func kind_of(id: String) -> String:
	for it in ITEMS:
		if it.id == id:
			return it.kind
	return ""
