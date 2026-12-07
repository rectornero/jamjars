extends RefCounted
## The Mystery Parcel: Contrary Cat's free parody gacha (JJ kit). Cosmetic only. Smug from finished days, or Lumens.

const BANNER := {
	"id": "parcel",
	"title": "The Mystery Parcel",
	"tagline": "Ines ordered you something. You only want the box.",
	"cost": {"smug": 5, "lumens": 1},
	"pool": [
		{"id": "collar_mint", "name": "Mint collar", "rarity": "common", "kind": "collar", "color": "#7fd1a0", "blurb": "Matches nothing. Perfect."},
		{"id": "collar_peach", "name": "Peach collar", "rarity": "common", "kind": "collar", "color": "#ffb38a", "blurb": "Ines says it's cute. Wear it ironically."},
		{"id": "collar_lilac", "name": "Lilac collar", "rarity": "common", "kind": "collar", "color": "#c9a6dc", "blurb": "Thorn Lilac. Very house style."},
		{"id": "collar_bell", "name": "Bell collar", "rarity": "common", "kind": "collar", "color": "#ffd65a", "blurb": "The bell is muffled. Nobody knows how."},
		{"id": "box_shoe", "name": "Shoebox", "rarity": "common", "kind": "box", "color": "#e6d3c3", "blurb": "Too small. Sit in it anyway."},
		{"id": "collar_bandana", "name": "Bandana of mild menace", "rarity": "rare", "kind": "collar", "color": "#c2243b", "blurb": "Outlaw energy. Indoor outlaw."},
		{"id": "tag_not", "name": "Name tag: NOT PUMPKIN", "rarity": "rare", "kind": "collar", "color": "#f1d6ff", "blurb": "Engraved by you, with a claw."},
		{"id": "box_pizza", "name": "Pizza box", "rarity": "rare", "kind": "box", "color": "#f4c07a", "blurb": "Still smells of victory."},
		{"id": "collar_bow", "name": "Bow tie", "rarity": "rare", "kind": "collar", "color": "#7b3fe4", "blurb": "For formal disobedience."},
		{"id": "collar_spikes", "name": "Pastel spiked collar", "rarity": "epic", "kind": "collar", "color": "#1d1024", "blurb": "A gift from the neighbour with horns."},
		{"id": "box_crate", "name": "Grimgor's merch crate", "rarity": "epic", "kind": "box", "color": "#8a5a44", "blurb": "Fell off a fence two jars over. Yours now."},
		{"id": "crown_rules", "name": "Crown of House Rules", "rarity": "legend", "kind": "crown", "color": "#ffffff", "blurb": "Folded from her list of rules. Worn with pride."},
	],
}


static func item(id: String) -> Dictionary:
	for it in BANNER.pool:
		if it.id == id:
			return it
	return {}
