extends RefCounted
## Two free stalls, decor only. Every item is a little prop that shows up in its room on the ship.
## Paid in Shift Chits (earned per finished night) or Lumens converted in. Odds come from the kit (70/22/7/1).

const P := "res://assets/props/"

static func banners() -> Array:
	return [
		{
			"id": "locker",
			"title": "Lost Property Locker",
			"tagline": "Matilda found all this lying around. Decor for the ship, nothing more. Odds on the door.",
			"cost": {"chits": 10, "lumens": 1},
			"pool": [
				{"id": "kettle", "name": "Barley kettle", "rarity": "common", "tex": P + "kettle.png", "room": "galley"},
				{"id": "mug", "name": "Somebody's mug", "rarity": "common", "tex": P + "mug.png", "room": "galley"},
				{"id": "crates", "name": "Crates (exactly forty)", "rarity": "common", "tex": P + "crates.png", "room": "hold"},
				{"id": "chest", "name": "Travel chest", "rarity": "common", "tex": P + "chest-closed.png", "room": "hold"},
				{"id": "stool", "name": "Wobbly stool", "rarity": "common", "tex": P + "stool-a.png", "room": "bunks"},
				{"id": "plant_medium", "name": "Bunk-room plant", "rarity": "common", "tex": P + "plant-medium.png", "room": "bunks"},
				{"id": "valve", "name": "Spare valve wheel", "rarity": "common", "tex": P + "valve-wheel.png", "room": "pumphouse"},
				{"id": "lantern_standing", "name": "Night-watch lantern", "rarity": "rare", "tex": P + "lantern-standing.png", "room": "bridge"},
				{"id": "telescope", "name": "Brass telescope (Nero's pillow)", "rarity": "rare", "tex": P + "telescope.png", "room": "bridge"},
				{"id": "lantern_hanging", "name": "Engine-room lamp", "rarity": "rare", "tex": P + "lantern-hanging-a.png", "room": "engine"},
				{"id": "chart_table", "name": "Chart table", "rarity": "epic", "tex": P + "chart-table.png", "room": "bridge"},
				{"id": "star_core", "name": "A spare star core (do not lick)", "rarity": "legend", "tex": P + "star-core.png", "room": "engine",
					"blurb": "Matilda has no idea whose this is. Neither does the Leech, which is why it's so nice to it."},
			],
		},
		{
			"id": "leftovers",
			"title": "Galley Leftovers",
			"tagline": "Mara's box of things nobody claimed after breakfast. Same odds, same rules.",
			"cost": {"chits": 10, "lumens": 1},
			"highlight": {"label": "for the Barley run", "ends_unix": 1765152000.0},
			"pool": [
				{"id": "bread", "name": "Barley bread basket", "rarity": "common", "tex": P + "bread-basket.png", "room": "galley"},
				{"id": "herb_pot", "name": "Herb pot", "rarity": "common", "tex": P + "herb-pot.png", "room": "galley"},
				{"id": "armchair", "name": "Armchair (claimed by Charlotte)", "rarity": "common", "tex": P + "armchair.png", "room": "bunks"},
				{"id": "plant_large", "name": "Big hold plant", "rarity": "common", "tex": P + "plant-large.png", "room": "hold"},
				{"id": "shelf_mugs", "name": "Shelf of mugs", "rarity": "rare", "tex": P + "shelf-mugs.png", "room": "galley"},
				{"id": "window_seat", "name": "Window seat", "rarity": "rare", "tex": P + "window-seat.png", "room": "bunks"},
				{"id": "pump_valve2", "name": "The backup valve for the backup valve", "rarity": "epic", "tex": P + "valve-wheel.png", "room": "pumphouse"},
				{"id": "golden_kettle", "name": "The Good Kettle", "rarity": "legend", "tex": P + "kettle.png", "room": "galley", "tint": "#ffd25a",
					"blurb": "The kettle Mara hides from Charlotte. It has never once been set on fire."},
			],
		},
	]
