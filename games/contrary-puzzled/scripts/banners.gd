extends RefCounted
## The Wardrobe banner. Cosmetic only: plates, capes and horns change how Hornwall looks, never a rule.
## Paid in Nerve (earned by finishing rooms) or 1 Lumen. Odds come from the kit (70/22/7/1) and are printed.

static func banners() -> Array:
	return [
		{
			"id": "brave_face",
			"title": "Hornwall's Brave Face",
			"tagline": "Look fearless. Be fearless later. Every item is looks only.",
			"cost": {"nerve": 3, "lumens": 1},
			"pool": [
				{"id": "plate_slag", "name": "Slag Plate", "rarity": "common", "blurb": "Forged in the slag fields. Smells of courage and gravel."},
				{"id": "plate_mint", "name": "Mint Plate", "rarity": "common", "blurb": "Calming. Allegedly."},
				{"id": "plate_peach", "name": "Peach Plate", "rarity": "common", "blurb": "Soft colour, hard metal, very scared man."},
				{"id": "cape_grey", "name": "Respectable Grey Cape", "rarity": "common", "blurb": "Grey, like a respectable horn."},
				{"id": "cape_mint", "name": "Mint Cape", "rarity": "common", "blurb": "Flutters less than a moth. Barely."},
				{"id": "plate_lavender", "name": "Lavender Plate", "rarity": "rare", "blurb": "The colour of a sky with no moths in it."},
				{"id": "plate_bone", "name": "Bone Plate", "rarity": "rare", "blurb": "Made from a war-boar's opinion of him."},
				{"id": "cape_ember", "name": "Ember Cape", "rarity": "rare", "blurb": "Moths love it. He does not know yet."},
				{"id": "horns_gilded", "name": "Gilded Horn Caps", "rarity": "rare", "blurb": "Shiny enough to be seen from the Altar."},
				{"id": "plate_ember", "name": "Ember Plate", "rarity": "epic", "blurb": "Glows. Which, given the moths, was a choice."},
				{"id": "cape_void", "name": "Void Cape", "rarity": "epic", "blurb": "Nothing small can hide in a void. He checked."},
				{"id": "horns_notched", "name": "Three Hundred Notches", "rarity": "epic", "blurb": "One notch per duel. None per crumb."},
				{"id": "cape_picnic", "name": "Picnic Blanket Cape", "rarity": "epic", "blurb": "Red and white check. The bravest thing he owns."},
				{"id": "plate_void", "name": "Void Plate", "rarity": "epic", "blurb": "Black as the inside of a sealed jar."},
				{"id": "plate_crumbproof", "name": "Crumbproof Plate", "rarity": "legend", "blurb": "Gold, polished, and not a single crumb has ever touched it. He made sure."},
				{"id": "horns_ladybug", "name": "Ladybug Horn Tips", "rarity": "legend", "blurb": "Exposure therapy. Painted, not real. Never real."},
			],
		},
	]


static func slot_of(item_id: String) -> Array:
	## "plate_void" -> ["plate", "void"]
	var i := item_id.find("_")
	return [item_id.substr(0, i), item_id.substr(i + 1)]
