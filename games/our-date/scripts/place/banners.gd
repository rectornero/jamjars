extends RefCounted
## The Little Contract: Aria's off-duty stall, a loving parody of the Hall's Contract.
## Everything is decoration for Our Place. Paid in Barley (earned per finished evening) or Lumens converted in.

const D := "res://assets/place/decor/"

static func banners() -> Array:
	return [
		{
			"id": "little_contract",
			"title": "The Little Contract",
			"tagline": "Aria's off-duty stall. Decor for Our Place. Odds on the sign, like a decent person.",
			"cost": {"barley": 10, "lumens": 1},
			"pool": [
				{"id": "plant_large", "name": "Big leafy plant", "rarity": "common", "tex": D + "prop_plant-large.png", "px": true, "slot": "floor"},
				{"id": "kettle", "name": "Barley kettle", "rarity": "common", "tex": D + "prop_kettle.png", "px": true, "slot": "table"},
				{"id": "lantern_standing", "name": "Standing lantern", "rarity": "common", "tex": D + "prop_lantern-standing.png", "px": true, "slot": "floor"},
				{"id": "armchair", "name": "Old armchair", "rarity": "common", "tex": D + "prop_armchair.png", "px": true, "slot": "floor"},
				{"id": "bookshelf", "name": "Bookshelf", "rarity": "common", "tex": D + "prop_bookshelf.png", "px": true, "slot": "floor"},
				{"id": "telescope", "name": "Brass telescope", "rarity": "common", "tex": D + "prop_telescope.png", "px": true, "slot": "floor"},
				{"id": "pressed_flower", "name": "Empty frame (waiting for a picture)", "rarity": "rare", "tex": D + "keepsake_frame_two_moons.png", "slot": "wall"},
				{"id": "star_lantern", "name": "Star lantern", "rarity": "rare", "tex": D + "keepsake_star_lantern.png", "slot": "wall"},
				{"id": "tin_figurine", "name": "Little tin figurine", "rarity": "rare", "tex": D + "keepsake_tin_figurine.png", "slot": "table"},
				{"id": "chamomile", "name": "Chamomile tin (city approved)", "rarity": "rare", "tex": D + "wish_calm_chamomile.png", "slot": "table"},
				{"id": "pc_concert_hall", "name": "Postcard: the Concert Hall", "rarity": "epic", "tex": D + "postcard_concert_hall.jpg", "slot": "wall"},
				{"id": "pc_canal_market", "name": "Postcard: Canal Market", "rarity": "epic", "tex": D + "postcard_canal_market.jpg", "slot": "wall"},
				{"id": "print_aurora", "name": "Print: the Aurora Balcony", "rarity": "legend", "tex": D + "print_aurora_balcony.jpg", "slot": "wall", "blurb": "Sonnet at dusk, framed. Aria says it's the view from her favourite bench."},
			],
		},
		{
			"id": "sonnet_post",
			"title": "Sonnet Post",
			"tagline": "Postcards and odds and ends from the city made of music.",
			"cost": {"barley": 10, "lumens": 1},
			"highlight": {"label": "for the Sonnet stopover", "ends_unix": 1765152000.0},
			"pool": [
				{"id": "herb_pot", "name": "Herb pot", "rarity": "common", "tex": D + "prop_herb-pot.png", "px": true, "slot": "table"},
				{"id": "stool", "name": "Three-legged stool", "rarity": "common", "tex": D + "prop_stool-a.png", "px": true, "slot": "floor"},
				{"id": "chest", "name": "Travel chest", "rarity": "common", "tex": D + "prop_chest-closed.png", "px": true, "slot": "floor"},
				{"id": "writing_desk", "name": "Writing desk", "rarity": "common", "tex": D + "prop_writing-desk.png", "px": true, "slot": "floor"},
				{"id": "tip_jar", "name": "A tip jar (empty, hopeful)", "rarity": "rare", "tex": D + "keepsake_tip_jar.png", "slot": "table"},
				{"id": "pc_ballroom", "name": "Postcard: the Ballroom", "rarity": "rare", "tex": D + "postcard_ballroom.jpg", "slot": "wall"},
				{"id": "pc_council_hall", "name": "Postcard: Council Hall", "rarity": "epic", "tex": D + "postcard_council_hall.jpg", "slot": "wall"},
				{"id": "pc_chestra_night", "name": "Postcard: Chestra at Night", "rarity": "legend", "tex": D + "postcard_chestra_night.jpg", "slot": "wall", "blurb": "No return address. Just a feather tucked behind it."},
			],
		},
	]
