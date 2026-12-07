extends RefCounted
## Jimmy and Jesse's Bootleg Rate-Up Stall. Hats for the guests who move in. Cosmetic only.

static func banners() -> Array:
	return [
		{
			"id": "rate_up",
			"title": "Totally Real Rate-Up",
			"tagline": "Hats for your guests. Every hat is rated up, which means none of them are. Odds on the sign, by law and by Laura.",
			"cost": {"notes": 1, "lumens": 1},
			"pool": [
				{"id": "party_cone", "name": "Party Cone", "rarity": "common", "blurb": "For a creature's first night aboard."},
				{"id": "paper_crown", "name": "Paper Crown", "rarity": "common", "blurb": "Folded from an old banner."},
				{"id": "beanie", "name": "Knitted Beanie", "rarity": "common", "blurb": "The engine room gets drafty."},
				{"id": "daisy_chain", "name": "Daisy Chain", "rarity": "common", "blurb": "Picked on the Mossway."},
				{"id": "bow", "name": "Little Bow", "rarity": "common", "blurb": "Goes with everything. Even eels."},
				{"id": "sailor_cap", "name": "Sailor Cap", "rarity": "common", "blurb": "Official crew. Unofficially."},
				{"id": "tricorne", "name": "Captain's Tricorne", "rarity": "rare", "blurb": "Nero says nobody wears it. Somebody should."},
				{"id": "witch_hat", "name": "Apprentice's Hat", "rarity": "rare", "blurb": "Lucene's spare. Diligence not included."},
				{"id": "beret", "name": "Ember Beret", "rarity": "rare", "blurb": "Like Charlotte's. Don't tell her."},
				{"id": "lantern_halo", "name": "Heart Lantern Halo", "rarity": "epic", "blurb": "Aria lit it. It never needs oil."},
				{"id": "goggles", "name": "Lookout Goggles", "rarity": "epic", "blurb": "For watching the stars while doing nothing."},
				{"id": "tiny_contrary", "name": "A Tiny Contrary", "rarity": "legend", "blurb": "The ship, on your head. Jimmy swears it's a model."},
			],
		},
	]
