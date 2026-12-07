extends RefCounted
## Placeholder banners for the kit demo and tests. Each jar writes its own (Contrary Garden: plants, paid in Mulch).

static func banners() -> Array:
	return [
		{
			"id": "seed_riot",
			"title": "Seed Riot",
			"tagline": "Eleven fighters, one pot. Odds on the label, like jam.",
			"cost": {"mulch": 10, "lumens": 1},
			"pool": [
				{"id": "daisy_pot", "name": "Blade Daisy pot", "rarity": "common"},
				{"id": "fern_pot", "name": "Sickle Fern pot", "rarity": "common"},
				{"id": "thistle_pot", "name": "Mace Thistle pot", "rarity": "common"},
				{"id": "moss_pot", "name": "Golem Moss pot", "rarity": "common"},
				{"id": "rose_pot", "name": "Fanged Rose pot", "rarity": "rare"},
				{"id": "lily_amp", "name": "Amp Lily stack", "rarity": "rare"},
				{"id": "poppy_studs", "name": "Riot Poppy studs", "rarity": "rare"},
				{"id": "nightshade_bells", "name": "War Bell Nightshade", "rarity": "epic"},
				{"id": "orchid_requiem", "name": "Requiem Orchid shrine", "rarity": "epic"},
				{"id": "horned_pot", "name": "The Horned Pot", "rarity": "legend"},
			],
		},
		{
			"id": "frost_tour",
			"title": "Long Frost Tour",
			"tagline": "Corpse paint for your garden. Highlighted for the solstice, open forever after.",
			"cost": {"mulch": 12},
			"highlight": {"label": "until the solstice", "ends_unix": 1797897540.0},
			"pool": [
				{"id": "frost_daisy", "name": "Frostbitten Daisy", "rarity": "common"},
				{"id": "frost_fern", "name": "Rimed Fern", "rarity": "common"},
				{"id": "frost_rose", "name": "Corpse-paint Rose", "rarity": "rare"},
				{"id": "frost_crown", "name": "Crown of Hoarfrost", "rarity": "legend"},
			],
		},
	]
