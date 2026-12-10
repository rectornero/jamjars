extends RefCounted
## Contrary Garden's parody gacha (Jam Jar kit, jj_gacha.gd): one banner of fence pennants.
## v0.13 (Nero 17:16): the common (3★) tier also holds 11 seed packets for the Quiet Plot (3 seeds
## each, shown with the seedling's painted model). Every packet can also be taken directly, and
## requests, sales and lifted seedlings pay seeds too, so play alone keeps the plot going.
## Cosmetic only: owned pennants hang on the Shout-Off fence. Nothing changes a run.
## Pulls cost Mulch (earned per finished year, fewer touches = more) or 1 Lumen.

const PULL_MULCH := 5

const BANNER := {
	"id": "merch_stand",
	"title": "Grimgor's Rusted Merch Stand",
	"tagline": "Pennants for your side of the fence. Grimgor swears he didn't hoard them. He did.",
	"cost": {"mulch": PULL_MULCH, "lumens": 1},
	"pool": [
		{"id": "seed_daisy", "name": "Seed packet: Daisy", "rarity": "common", "art": "res://assets/models/daisy_S.png", "blurb": "Three daisy seeds for the Quiet Plot. Grimgor found them. Somewhere."},
		{"id": "seed_fern", "name": "Seed packet: Fern", "rarity": "common", "art": "res://assets/models/fern_S.png", "blurb": "Three fern seeds for the Quiet Plot. Grimgor found them. Somewhere."},
		{"id": "seed_thistle", "name": "Seed packet: Thistle", "rarity": "common", "art": "res://assets/models/thistle_S.png", "blurb": "Three thistle seeds for the Quiet Plot. Grimgor found them. Somewhere."},
		{"id": "seed_rose", "name": "Seed packet: Rose", "rarity": "common", "art": "res://assets/models/rose_S.png", "blurb": "Three rose seeds for the Quiet Plot. Grimgor found them. Somewhere."},
		{"id": "seed_moss", "name": "Seed packet: Moss", "rarity": "common", "art": "res://assets/models/moss_S.png", "blurb": "Three moss seeds for the Quiet Plot. Grimgor found them. Somewhere."},
		{"id": "seed_nightshade", "name": "Seed packet: Nightshade", "rarity": "common", "art": "res://assets/models/nightshade_S.png", "blurb": "Three nightshade seeds for the Quiet Plot. Grimgor found them. Somewhere."},
		{"id": "seed_amp_lily", "name": "Seed packet: Amp Lily", "rarity": "common", "art": "res://assets/models/flowers_amp_lily_S.png", "blurb": "Three amp lily seeds for the Quiet Plot. Grimgor found them. Somewhere."},
		{"id": "seed_riot_poppy", "name": "Seed packet: Riot Poppy", "rarity": "common", "art": "res://assets/models/flowers_riot_poppy_S.png", "blurb": "Three riot poppy seeds for the Quiet Plot. Grimgor found them. Somewhere."},
		{"id": "seed_hush_tulip", "name": "Seed packet: Hush Tulip", "rarity": "common", "art": "res://assets/models/flowers_hush_tulip_S.png", "blurb": "Three hush tulip seeds for the Quiet Plot. Grimgor found them. Somewhere."},
		{"id": "seed_ballad_iris", "name": "Seed packet: Ballad Iris", "rarity": "common", "art": "res://assets/models/flowers_ballad_iris_S.png", "blurb": "Three ballad iris seeds for the Quiet Plot. Grimgor found them. Somewhere."},
		{"id": "seed_requiem_orchid", "name": "Seed packet: Requiem Orchid", "rarity": "common", "art": "res://assets/models/flowers_requiem_orchid_S.png", "blurb": "Three requiem orchid seeds for the Quiet Plot. Grimgor found them. Somewhere."},
		{"id": "pen_hands_off", "name": "Pennant: HANDS OFF", "rarity": "common", "blurb": "The house rule, in thorn letters."},
		{"id": "pen_still", "name": "Pennant: STILL LIFE", "rarity": "common", "blurb": "Lilac felt. Nothing moves on it."},
		{"id": "pen_mulch", "name": "Pennant: MULCH MOSH", "rarity": "common", "blurb": "Stained. Proudly."},
		{"id": "pen_frost", "name": "Pennant: SURVIVED THE FROST", "rarity": "common", "blurb": "Corpse-paint white."},
		{"id": "pen_quota", "name": "Pennant: QUOTA MET", "rarity": "common", "blurb": "A Marrow Country boast."},
		{"id": "pen_greenhorn", "name": "Pennant: GREENHORN AND PROUD", "rarity": "rare", "blurb": "Reclaimed, loudly."},
		{"id": "pen_pit", "name": "Pennant: THE PIT", "rarity": "rare", "blurb": "Ember orange, torn at one corner."},
		{"id": "pen_doom", "name": "Pennant: THE LONG CHORD", "rarity": "rare", "blurb": "Hangs very slowly."},
		{"id": "pen_hush", "name": "Pennant: ...LOUD.", "rarity": "epic", "blurb": "The Unbroken Hush's only review."},
		{"id": "pen_vorga", "name": "Pennant: SHOW ME THE SCARS", "rarity": "epic", "blurb": "Mother Vorga's own stitching."},
		{"id": "pen_bone", "name": "Pennant of Bone-White Silence", "rarity": "legend", "blurb": "Plain white. The loudest flag on the lane."},
	],
}

## Mulch for a finished year: fewer touches, more Mulch; a met commission adds 10.
static func mulch_for_year(touches: int, won: bool) -> int:
	return clampi(70 - touches, 5, 40) + (10 if won else 0)

static func pennant_color(rarity: String) -> Color:
	return {"common": Color("#bfe3c8"), "rare": Color("#a9c8f0"), "epic": Color("#c9a6dc"), "legend": Color("#efe3d3")}.get(rarity, Color.WHITE)
