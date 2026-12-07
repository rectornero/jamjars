extends RefCounted
## The Lost & Found Box at the Committee Hall: Contrary Walk's free parody gacha (JJ kit).
## Cosmetic only: things Ned can wear or carry on his walk. Nothing changes a single line of the story.
## Pebbles come from finished walks (never per day). 5 Pebbles or 1 Lumen a pull.

const ITEMS := [
	{"id": "flat_cap", "name": "Spare Flat Cap", "rarity": "common", "slot": "hat", "blurb": "Grey. Like the first one. Ned likes things like the first one."},
	{"id": "bobble_hat", "name": "Bobble Hat", "rarity": "common", "slot": "hat", "blurb": "Name tape inside: ABARA. They moved away."},
	{"id": "red_scarf", "name": "Red Scarf", "rarity": "common", "slot": "neck", "blurb": "Warm, long, slightly too cheerful."},
	{"id": "striped_scarf", "name": "Striped Scarf", "rarity": "common", "slot": "neck", "blurb": "Blue and white. Smells of the pond."},
	{"id": "umbrella", "name": "Umbrella", "rarity": "common", "slot": "hand", "blurb": "It has never rained on Linden Row. Not once."},
	{"id": "daisies", "name": "Bunch of Daisies", "rarity": "common", "slot": "hand", "blurb": "Picked from the verge. Nobody judges the verge."},
	{"id": "sun_hat", "name": "Mrs. Pell's Old Sun Hat", "rarity": "rare", "slot": "hat", "blurb": "Lost in a gust, 1998. She bought another the same day."},
	{"id": "baguette", "name": "Yesterday's Baguette", "rarity": "rare", "slot": "hand", "blurb": "Gerald's grandchild. Stale enough to lean on."},
	{"id": "bow_tie", "name": "Committee Bow Tie", "rarity": "rare", "slot": "neck", "blurb": "Green. Somebody has several."},
	{"id": "paper_crown", "name": "Bea's Paper Crown", "rarity": "epic", "slot": "hat", "blurb": "\"For the Queen of No. 6, if she wants it.\" She didn't."},
	{"id": "lantern", "name": "Hollis's Lantern", "rarity": "epic", "slot": "hand", "blurb": "Label: No. 9. Handed in by Mr. Fairweather, in March."},
	{"id": "pup", "name": "A Small Dog That Isn't Pudding", "rarity": "legend", "slot": "pal", "blurb": "Nobody claimed him. He claimed you. Follows Ned on every walk."},
]


static func banners() -> Array:
	return [{
		"id": "lost_found",
		"title": "The Lost & Found Box",
		"tagline": "Mrs. Dabney's box at the Committee Hall. Everything in here belonged to someone who moved away.",
		"cost": {"pebbles": 5, "lumens": 1},
		"pool": ITEMS,
	}]


static func slot_of(id: String) -> String:
	for it in ITEMS:
		if it.id == id:
			return it.slot
	return ""


static func names_in(slot: String) -> Array:
	var out := []
	for it in ITEMS:
		if it.slot == slot:
			out.append(it)
	return out
