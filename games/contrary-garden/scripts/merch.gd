extends RefCounted
## Contrary Garden's parody gacha (Jam Jar kit, jj_gacha.gd): one banner of fence pennants.
## Cosmetic only: owned pennants hang on the Shout-Off fence. Nothing changes a run.
## Pulls cost Mulch (earned per finished year, fewer touches = more) or 1 Lumen.

const PULL_MULCH := 5

const BANNER := {
	"id": "merch_stand",
	"title": "Grimgor's Rusted Merch Stand",
	"tagline": "Pennants for your side of the fence. Grimgor swears he didn't hoard them. He did.",
	"cost": {"mulch": PULL_MULCH, "lumens": 1},
	"pool": [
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
