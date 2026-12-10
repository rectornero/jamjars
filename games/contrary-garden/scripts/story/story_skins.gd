extends RefCounted
## Outfits earned in the Greenhorn Trials (Nero 10 Dec 12:37: "a skin for each base plant"): one per base fighting
## plant, each themed on the rival who teaches it. Same item shape as the featured outfits (scripts/featured.gd:
## "skin", "species", "art", "model", "shout"), so the Wardrobe can wear them. They are never on a banner and can't
## be pulled: the story grants them with gacha.grant_earned(). Art: assets/story/skins/<id>_full.jpg (1024x1536,
## painterly) and <id>_model_192.png (plot model); until the art desk paints them the Wardrobe's code look is used.

const ITEMS := [
	{"id": "story_thistle_beard", "name": "Beard Burr (Thistle outfit)", "rarity": "legend", "skin": true, "species": "thistle",
		"shout": "I CAME FROM THE BEARD. I RETURN TO THE BEARD.", "from": "e4",
		"blurb": "Grimgor's beard, braided round the stem, full of seeds nobody asked for. Looks only. Thistle only."},
	{"id": "story_daisy_halo", "name": "Notched Halo (Daisy outfit)", "rarity": "legend", "skin": true, "species": "daisy",
		"shout": "BLESSED ARE THE CULLED.", "from": "n4",
		"blurb": "A battle-nun's wimple and a halo of forty tiny shears. Looks only. Daisy only."},
	{"id": "story_fern_kettle", "name": "Kettle Born (Fern outfit)", "rarity": "legend", "skin": true, "species": "fern",
		"shout": "...", "from": "k4",
		"blurb": "A copper kettle for a helmet, forty years of steam curling off the fronds. Looks only. Fern only."},
	{"id": "story_moss_shawl", "name": "Lantern Shawl (Moss outfit)", "rarity": "legend", "skin": true, "species": "moss",
		"shout": "EVERYTHING RETURNS TO SERVICE, DEAR.", "from": "d4",
		"blurb": "Mother Mildew's mushroom shawl and a lantern of caught wishes. Looks only. Moss only."},
	{"id": "story_rose_inquiry", "name": "Inquisitor (Rose outfit)", "rarity": "legend", "skin": true, "species": "rose",
		"shout": "ACCUSE ME. I DARE YOU.", "from": "finale",
		"blurb": "A hooded red robe of the Gardening Inquiry, hood thrown back, horns green and proud. Looks only. Rose only."},
	{"id": "story_nightshade_vigil", "name": "Cold Vigil (Nightshade outfit)", "rarity": "legend", "skin": true, "species": "nightshade",
		"shout": "STAND IN THE RIVER UNTIL THE ICE HOLDS YOU.", "from": "finale",
		"blurb": "Frost on every petal, river ice round the roots, breath like a winter morning. Looks only. Nightshade only."},
]

static func item(id: String) -> Dictionary:
	for it in ITEMS:
		if it.id == id:
			var d: Dictionary = it.duplicate()
			var full := "res://assets/story/skins/%s_full.jpg" % id
			var model := "res://assets/story/skins/%s_model_192.png" % id
			if ResourceLoader.exists(full):
				d["art"] = full
			if ResourceLoader.exists(model):
				d["model"] = model
			return d
	return {}

static func names() -> Dictionary:
	var n := {}
	for it in ITEMS:
		n[it.id] = it.name
	return n

## Registers the outfits with the gacha so grant_earned() and owns() work, without showing a banner.
static func register(gacha) -> void:
	if gacha == null:
		return
	var pool: Array = []
	for it in ITEMS:
		pool.append(item(it.id))
	gacha.add_banner({"id": "story_rewards", "title": "The Greenhorn Trials", "cost": {"mulch": 999999}, "pool": pool})
	gacha.banner_order.erase("story_rewards")
