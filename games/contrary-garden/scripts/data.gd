extends RefCounted
class_name GardenData
## Static tables for Contrary Garden: species, forms, gestures, lines.

const SIZE := 6
const DAYS_PER_SEASON := 10
const SEASONS := ["Spring", "Summer", "Autumn", "Winter"]
const YEAR_DAYS := 40
const ABSTAINS_PER_SEASON := 3
const MAX_WATER := 4
const MAX_SCARS := 3

# Water change each night by season, added to the species' thirst.
# Spring rain helps, summer burns, winter is still.
const SEASON_THIRST := [-1, 1, 0, 0]

# form keys: S seedling, A adult near stone, B adult otherwise,
# AF / BF final forms (need a scar).
const SPECIES := {
	"daisy": {
		"kind": "plant", "common": "daisy", "type": "epic", "genre": "Power metal", "base": 1, "thirst": 1, "adult": 3, "final": 7,
		"petal": Color("#f6f1e7"), "heart": Color("#f2c14e"), "leaf": Color("#7fb069"),
		"trait": "martyr", "trait_name": "Martyr", "trait_help": "When a daisy dies, the plants beside it each gain a scar.",
		"wild": "grave", "wild_help": "Beside a grave.", "arrive": "graves_to_stones", "arrive_help": "Graves beside it become stones.",
		"prefix": "Dawn", "suffix": "eye",
		"forms": {
			"S": "Daisy Sprout",
			"A": "Daisy of the Cold Altar",
			"B": "Daisy of Ten Thousand Suns",
			"AF": "Daisy of the Eternal Void",
			"BF": "Daisy Who Devoured the Dawn",
			"W": "Daisy Who Mourns Nothing",
		},
	},
	"fern": {
		"kind": "plant", "common": "fern", "type": "doom", "genre": "Doom metal", "base": 1, "thirst": 1, "adult": 4, "final": 7,
		"petal": Color("#9ccf8a"), "heart": Color("#4f9a68"), "leaf": Color("#4f9a68"),
		"trait": "shade", "trait_name": "Shade-born", "trait_help": "Drinks nothing while a stone stands beside it.",
		"wild": "fury3", "wild_help": "Holding 3 Fury at nightfall.", "arrive": "scar_around", "arrive_help": "The plants beside it each gain a scar.",
		"prefix": "Frond", "suffix": "curl",
		"forms": {
			"S": "Fern Curl",
			"A": "Moon Fern",
			"B": "Rust Fern",
			"AF": "Fern of the Lunar Crypt",
			"BF": "Fern of the Iron Requiem",
			"W": "Fern of the Screaming Spiral",
		},
	},
	# v0.14.8: the first BANNER-ONLY species (Nero 10:07: new 4★ species appear only through
	# featured banners). Quiet Plot only; not in SPECIES_ORDER, so the classic year and the Card
	# Run never deal it. Painted by the art desk for Bloodmoon Gala (CG-026).
	"pitcher": {
		"kind": "plant", "common": "pitcher plant", "type": "doom", "genre": "Sludge metal", "base": 3, "thirst": 1, "adult": 4, "final": 8,
		"petal": Color("#c96b8a"), "heart": Color("#b6e35a"), "leaf": Color("#7d9a52"),
		"trait": "spite", "trait_name": "Digest", "trait_help": "Slow, heavy, and it remembers everything it swallows.",
		"wild": "alone", "wild_help": "No plant beside it.", "arrive": "is_stone", "arrive_help": "Counts as a stone from now on.",
		"prefix": "Sludge", "suffix": "maw",
		"forms": {
			"S": "Pitcher Sprout",
			"A": "Pitcher Grown",
			"B": "Pitcher in Bloom",
			"AF": "The Bottomless Maw",
			"BF": "The Bottomless Maw",
			"W": "The Maw Alone",
		},
	},
	# v0.15.0: second banner-only species, Stadium Anthem 4★ (art desk, CG-027). Quiet Plot only.
	"dandelion": {
		"kind": "plant", "common": "dandelion", "type": "pit", "genre": "Nu metal", "base": 3, "thirst": 1, "adult": 3, "final": 7,
		"petal": Color("#f2c94c"), "heart": Color("#c0392b"), "leaf": Color("#6f9a4a"),
		"trait": "spite", "trait_name": "Blow Away", "trait_help": "Baggy, loud and everywhere: its seed-puff drifts like smoke.",
		"wild": "alone", "wild_help": "No plant beside it.", "arrive": "is_stone", "arrive_help": "Counts as a stone from now on.",
		"prefix": "Puff", "suffix": "chain",
		"forms": {
			"S": "Dandelion Sprout",
			"A": "Dandelion Grown",
			"B": "Dandelion in Bloom",
			"AF": "The Wallet-Chain Clock",
			"BF": "The Wallet-Chain Clock",
			"W": "The Clock Alone",
		},
	},
	# 14 Dec: banner-only species, Masquerade Ball 4★ (Nero card 08:49). Quiet Plot + banner decks.
	"flytrap": {
		"kind": "plant", "common": "venus flytrap", "type": "epic", "genre": "Symphonic metal", "base": 3, "thirst": 1, "adult": 4, "final": 8,
		"petal": Color("#c2243b"), "heart": Color("#f2e14e"), "leaf": Color("#7d9a52"),
		"trait": "spite", "trait_name": "Snap", "trait_help": "Smiles behind a mask, then bites twice.",
		"wild": "alone", "wild_help": "No plant beside it.", "arrive": "is_stone", "arrive_help": "Counts as a stone from now on.",
		"prefix": "Snap", "suffix": "jaw",
		"forms": {
			"S": "Flytrap Sprout",
			"A": "Flytrap Grown",
			"B": "Flytrap in Bloom",
			"AF": "The Masked Jaw",
			"BF": "The Masked Jaw",
			"W": "The Jaw Alone",
		},
	},
	# 14 Dec: banner-only species, Frostbite Ballet 4★.
	"snowdrop": {
		"kind": "plant", "common": "snowdrop", "type": "grim", "genre": "Black metal", "base": 3, "thirst": 1, "adult": 3, "final": 7,
		"petal": Color("#f4f6ff"), "heart": Color("#9ec9ff"), "leaf": Color("#6f9a7a"),
		"trait": "spite", "trait_name": "Chill", "trait_help": "Pale, light on its feet, and cold enough to stop a heart.",
		"wild": "alone", "wild_help": "No plant beside it.", "arrive": "is_stone", "arrive_help": "Counts as a stone from now on.",
		"prefix": "Frost", "suffix": "bell",
		"forms": {
			"S": "Snowdrop Sprout",
			"A": "Snowdrop Grown",
			"B": "Snowdrop in Bloom",
			"AF": "The Frostbite Prima",
			"BF": "The Frostbite Prima",
			"W": "The Prima Alone",
		},
	},
	# 14 Dec: banner-only species, Thrash Rodeo 4★.
	"cactus": {
		"kind": "plant", "common": "cactus", "type": "pit", "genre": "Thrash metal", "base": 3, "thirst": 1, "adult": 4, "final": 8,
		"petal": Color("#e0447a"), "heart": Color("#f2c94c"), "leaf": Color("#6f9a4a"),
		"trait": "spite", "trait_name": "Needles", "trait_help": "Stands in the way and dares you to hit it.",
		"wild": "alone", "wild_help": "No plant beside it.", "arrive": "is_stone", "arrive_help": "Counts as a stone from now on.",
		"prefix": "Spine", "suffix": "horn",
		"forms": {
			"S": "Cactus Sprout",
			"A": "Cactus Grown",
			"B": "Cactus in Bloom",
			"AF": "The Chain-Spined Bull",
			"BF": "The Chain-Spined Bull",
			"W": "The Bull Alone",
		},
	},
	# 14 Dec (Nero 19:31 card): duel-only band plants. Card Run only; not in SPECIES_ORDER or the Quiet Plot.
	"strangler_fig": {
		"kind": "plant", "common": "strangler fig", "type": "doom", "genre": "Funeral doom", "base": 2, "thirst": 1, "adult": 4, "final": 8,
		"petal": Color("#8a6a4a"), "heart": Color("#c9a86a"), "leaf": Color("#5a7a3a"),
		"trait": "spite", "trait_name": "Roots", "trait_help": "Grips the soil and holds its friends up.",
		"wild": "alone", "wild_help": "No plant beside it.", "arrive": "is_stone", "arrive_help": "Counts as a stone from now on.",
		"prefix": "Choke", "suffix": "root", "duel_only": true,
		"forms": {"S": "Strangler Fig Sprout", "A": "Strangler Fig Grown", "B": "Strangler Fig in Bloom", "AF": "The Iron Strangler", "BF": "The Iron Strangler", "W": "The Iron Strangler"},
	},
	"burdock": {
		"kind": "plant", "common": "burdock", "type": "pit", "genre": "Hardcore", "base": 2, "thirst": 1, "adult": 4, "final": 8,
		"petal": Color("#b0507a"), "heart": Color("#e88ab0"), "leaf": Color("#6a8a3a"),
		"trait": "spite", "trait_name": "Grudge", "trait_help": "Every hit it takes makes it angrier.",
		"wild": "alone", "wild_help": "No plant beside it.", "arrive": "is_stone", "arrive_help": "Counts as a stone from now on.",
		"prefix": "Burr", "suffix": "fist", "duel_only": true,
		"forms": {"S": "Burdock Sprout", "A": "Burdock Grown", "B": "Burdock in Bloom", "AF": "The Burr Brawler", "BF": "The Burr Brawler", "W": "The Burr Brawler"},
	},
	"clover": {
		"kind": "plant", "common": "clover", "type": "epic", "genre": "Power metal", "base": 2, "thirst": 1, "adult": 4, "final": 8,
		"petal": Color("#f2f2e6"), "heart": Color("#e0a0c0"), "leaf": Color("#5aa84a"),
		"trait": "spite", "trait_name": "Huddle", "trait_help": "Small, loud, and braver in a crowd.",
		"wild": "alone", "wild_help": "No plant beside it.", "arrive": "is_stone", "arrive_help": "Counts as a stone from now on.",
		"prefix": "Lucky", "suffix": "leaf", "duel_only": true,
		"forms": {"S": "Clover Sprout", "A": "Clover Grown", "B": "Clover in Bloom", "AF": "The Four-Leaf Anthem", "BF": "The Four-Leaf Anthem", "W": "The Four-Leaf Anthem"},
	},
	"bindweed": {
		"kind": "plant", "common": "bindweed", "type": "grim", "genre": "Black metal", "base": 2, "thirst": 1, "adult": 4, "final": 8,
		"petal": Color("#e8e0f0"), "heart": Color("#9c7ac8"), "leaf": Color("#4a6a4a"),
		"trait": "spite", "trait_name": "Bind", "trait_help": "Wraps whatever it touches and never lets go.",
		"wild": "alone", "wild_help": "No plant beside it.", "arrive": "is_stone", "arrive_help": "Counts as a stone from now on.",
		"prefix": "Choke", "suffix": "vine", "duel_only": true,
		"forms": {"S": "Bindweed Sprout", "A": "Bindweed Grown", "B": "Bindweed in Bloom", "AF": "The Silent Coil", "BF": "The Silent Coil", "W": "The Silent Coil"},
	},
	# 16 Dec: B-SIDES expansion plants (Card Run only, like the duel band plants).
	"elder_oak": {
		"kind": "plant", "common": "elder oak", "type": "doom", "genre": "Funeral doom", "base": 3, "thirst": 1, "adult": 4, "final": 8,
		"petal": Color("#7a5a3a"), "heart": Color("#c9a86a"), "leaf": Color("#4a6a2a"),
		"trait": "spite", "trait_name": "Rings", "trait_help": "Adds a ring every round, whether you like it or not.",
		"wild": "alone", "wild_help": "No plant beside it.", "arrive": "is_stone", "arrive_help": "Counts as a stone from now on.",
		"prefix": "Ring", "suffix": "bark", "duel_only": true,
		"forms": {"S": "Elder Oak Acorn", "A": "Elder Oak Grown", "B": "Elder Oak in Leaf", "AF": "The Thousand Rings", "BF": "The Thousand Rings", "W": "The Thousand Rings"},
	},
	"nettle": {
		"kind": "plant", "common": "nettle", "type": "pit", "genre": "Grindcore", "base": 2, "thirst": 1, "adult": 4, "final": 8,
		"petal": Color("#9ab04a"), "heart": Color("#e8f08a"), "leaf": Color("#5a8a2a"),
		"trait": "spite", "trait_name": "Sting", "trait_help": "Comes in late and stings hardest.",
		"wild": "alone", "wild_help": "No plant beside it.", "arrive": "is_stone", "arrive_help": "Counts as a stone from now on.",
		"prefix": "Sting", "suffix": "leaf", "duel_only": true,
		"forms": {"S": "Nettle Sprout", "A": "Nettle Grown", "B": "Nettle in Bloom", "AF": "The Stinging Pit", "BF": "The Stinging Pit", "W": "The Stinging Pit"},
	},
	# 21 Dec: DEEP CUTS expansion plants (Card Run only, like the B-Sides plants).
	"bellflower": {
		"kind": "plant", "common": "bellflower", "type": "epic", "genre": "Gothic metal", "base": 2, "thirst": 1, "adult": 4, "final": 8,
		"petal": Color("#8a7ae0"), "heart": Color("#f0e8ff"), "leaf": Color("#4a8a4a"),
		"trait": "spite", "trait_name": "Toll", "trait_help": "Rings for every friend that falls.",
		"wild": "alone", "wild_help": "No plant beside it.", "arrive": "is_stone", "arrive_help": "Counts as a stone from now on.",
		"prefix": "Bell", "suffix": "toll", "duel_only": true,
		"forms": {"S": "Bellflower Sprout", "A": "Bellflower Grown", "B": "Bellflower in Bloom", "AF": "The Death Knell", "BF": "The Death Knell", "W": "The Death Knell"},
	},
	"mandrake": {
		"kind": "plant", "common": "mandrake", "type": "grim", "genre": "Deathcore", "base": 2, "thirst": 1, "adult": 4, "final": 8,
		"petal": Color("#c8b0e0"), "heart": Color("#e8d8a0"), "leaf": Color("#3a5a3a"),
		"trait": "spite", "trait_name": "Scream", "trait_help": "Pulled up, it screams. Planted, it screams anyway.",
		"wild": "alone", "wild_help": "No plant beside it.", "arrive": "is_stone", "arrive_help": "Counts as a stone from now on.",
		"prefix": "Scream", "suffix": "root", "duel_only": true,
		"forms": {"S": "Mandrake Sprout", "A": "Mandrake Grown", "B": "Mandrake in Bloom", "AF": "The Root Scream", "BF": "The Root Scream", "W": "The Root Scream"},
	},
	# 14 Dec: banner-only species, Total Eclipse 4★.
	"sunflower": {
		"kind": "plant", "common": "sunflower", "type": "doom", "genre": "Stoner doom", "base": 3, "thirst": 1, "adult": 4, "final": 8,
		"petal": Color("#f2a93b"), "heart": Color("#5a3a1a"), "leaf": Color("#7d9a3a"),
		"trait": "spite", "trait_name": "Sun", "trait_help": "Huge, slow and warm: it keeps the others standing.",
		"wild": "alone", "wild_help": "No plant beside it.", "arrive": "is_stone", "arrive_help": "Counts as a stone from now on.",
		"prefix": "Solar", "suffix": "seed",
		"forms": {
			"S": "Sunflower Sprout",
			"A": "Sunflower Grown",
			"B": "Sunflower in Bloom",
			"AF": "The Eclipse Head",
			"BF": "The Eclipse Head",
			"W": "The Head Alone",
		},
	},
	"thistle": {
		"kind": "plant", "common": "thistle", "type": "pit", "genre": "Thrash metal", "base": 3, "thirst": 1, "adult": 4, "final": 8,
		"petal": Color("#b48ad6"), "heart": Color("#6d4b8f"), "leaf": Color("#6f8f5a"),
		"trait": "spite", "trait_name": "Spite", "trait_help": "When it loses a Struggle, the winner loses 1 water too.",
		"wild": "alone", "wild_help": "No plant beside it.", "arrive": "is_stone", "arrive_help": "Counts as a stone from now on.",
		"prefix": "Thorn", "suffix": "spike",
		"forms": {
			"S": "Thistle Bud",
			"A": "Thistle Rampart",
			"B": "Wandering Thistle",
			"AF": "Throne of a Thousand Thorns",
			"BF": "Thistle of the Endless March",
			"W": "The Thistle Alone",
		},
	},
	"rose": {
		"kind": "plant", "common": "rose", "type": "epic", "genre": "Symphonic metal", "base": 2, "thirst": 2, "adult": 4, "final": 8,
		"petal": Color("#e8798c"), "heart": Color("#b23a48"), "leaf": Color("#5d8c4f"),
		"trait": "bloodthirst", "trait_name": "Bloodthirst", "trait_help": "Each Struggle it wins gives it 1 water.",
		"wild": "wins3", "wild_help": "Three Struggles won.", "arrive": "drink_around", "arrive_help": "Drinks 1 water from each plant beside it.",
		"prefix": "Blood", "suffix": "bloom",
		"forms": {
			"S": "Rose Bud",
			"A": "Glass Rose",
			"B": "Crimson Rose",
			"AF": "Rose of Shattered Cathedrals",
			"BF": "Rose of the Crimson Eclipse",
			"W": "Rose of a Hundred Duels",
		},
	},
	"moss": {
		"kind": "plant", "common": "moss", "type": "grim", "genre": "Death metal", "base": 0, "thirst": 0, "adult": 3, "final": 6,
		"petal": Color("#a6c48a"), "heart": Color("#6b8f4e"), "leaf": Color("#6b8f4e"),
		"trait": "soft", "trait_name": "Soft", "trait_help": "Losing badly never makes it wilt. It still takes the scar.",
		"wild": "hemmed", "wild_help": "All four sides filled.", "arrive": "calm_around", "arrive_help": "The plants beside it gain 2 stillness.",
		"prefix": "Grave", "suffix": "moss",
		"forms": {
			"S": "Moss Patch",
			"A": "Grave Moss",
			"B": "Velvet Moss",
			"AF": "Moss That Swallowed Kings",
			"BF": "Moss of the Silent Abyss",
			"W": "Moss That Became the Floor",
		},
	},
	"nightshade": {
		"kind": "plant", "common": "nightshade", "type": "grim", "genre": "Black metal", "base": 2, "thirst": 1, "adult": 5, "final": 9,
		"petal": Color("#7a5ea8"), "heart": Color("#2b1d40"), "leaf": Color("#3f6b4a"),
		"trait": "venom", "trait_name": "Venom", "trait_help": "A plant that loses to it also wilts.",
		"wild": "dry", "wild_help": "Bone dry (no water) at nightfall.", "arrive": "ward_around", "arrive_help": "Wards the seedlings beside it from the Long Frost.",
		"prefix": "Dusk", "suffix": "bell",
		"forms": {
			"S": "Nightshade Shoot",
			"A": "Bell of Dusk",
			"B": "Weeping Shade",
			"AF": "Nightshade of the Final Bell",
			"BF": "Nightshade, Mother of Storms",
			"W": "Nightshade of the Dry Hymn",
		},
	},
	# Flowers (Nero, 7 Dec 12:27: "include flowers... maybe they do something different").
	# They never fight. Bud -> bloom; a blooming flower left untouched plays its anthem on
	# the 4 squares around it, and pollinates two different adult plants within 2 steps, once a year.
	"amp_lily": {
		"kind": "flower", "common": "amp lily", "type": "doom", "genre": "Drone and post-metal", "base": 0, "thirst": 1, "adult": 3, "final": 99,
		"petal": Color("#e9dcf2"), "heart": Color("#1d1024"), "leaf": Color("#5d8c4f"),
		"anthem": "power", "anthem_name": "Wall of Sound", "anthem_help": "Plants beside it get +1 power.",
		"forms": {"S": "Amp Lily Bud", "BL": "Lily of the Wall of Sound"},
	},
	"riot_poppy": {
		"kind": "flower", "common": "riot poppy", "type": "pit", "genre": "Metalcore", "base": 0, "thirst": 1, "adult": 3, "final": 99,
		"petal": Color("#c2243b"), "heart": Color("#1d1024"), "leaf": Color("#5d8c4f"),
		"anthem": "fury", "anthem_name": "Riot", "anthem_help": "Plants beside it enter the Struggle with +1 Fury (a Fury win is a scar).",
		"forms": {"S": "Riot Poppy Bud", "BL": "Poppy of the Endless Riot"},
	},
	"hush_tulip": {
		"kind": "flower", "common": "hush tulip", "type": "epic", "genre": "Gothic metal", "base": 0, "thirst": 0, "adult": 4, "final": 99,
		"petal": Color("#2b1d40"), "heart": Color("#c9c4e8"), "leaf": Color("#5d8c4f"),
		"anthem": "shade", "anthem_name": "Black Veil", "anthem_help": "Plants beside it drink 1 less each night.",
		"forms": {"S": "Hush Tulip Bud", "BL": "Tulip of the Black Veil"},
	},
	"ballad_iris": {
		"kind": "flower", "common": "ballad iris", "type": "epic", "genre": "Glam metal (hair metal)", "base": 0, "thirst": 1, "adult": 4, "final": 99,
		"petal": Color("#7b3fe4"), "heart": Color("#ffb38a"), "leaf": Color("#5d8c4f"),
		"anthem": "still", "anthem_name": "Slow Ballad", "anthem_help": "Untouched plants beside it gain 1 extra stillness a night.",
		"forms": {"S": "Ballad Iris Bud", "BL": "Iris of the Slow Ballad"},
	},
	"requiem_orchid": {
		"kind": "flower", "common": "requiem orchid", "type": "doom", "genre": "Funeral doom", "base": 0, "thirst": 2, "adult": 5, "final": 99,
		"petal": Color("#efe3d3"), "heart": Color("#7b3fe4"), "leaf": Color("#5d8c4f"),
		"anthem": "ward", "anthem_name": "Last Requiem", "anthem_help": "Seedlings beside it survive the Long Frost.",
		"forms": {"S": "Requiem Orchid Bud", "BL": "Orchid of the Last Requiem"},
	},
}

# Metal types (Nero 7 Dec 14:03: "the metal types can be plant / flower types"; ring from the
# sub-genre thread, metal-genres.json v2). A plant whose type beats its foe's gets +1 power.
## UX audit P1 (Nero 17 Dec 19:18): ONE band colour table for every screen (Nero's 15 Dec pick:
## Overgrowth green, Mosh coral, Choir gold, Blight violet) and one player-facing name per band.
## Internal keys stay pit/doom/grim/epic. Colour never travels alone: pair it with the crest or name.
const BAND_COL := {"pit": Color("#ff7a4d"), "doom": Color("#7fd08a"), "grim": Color("#9b8cff"), "epic": Color("#ffd36b")}
const BAND_NAME := {"pit": "Mosh", "doom": "Overgrowth", "grim": "Blight", "epic": "Choir"}
## One rarity colour table (merch stand, wardrobe, gacha theme used to disagree on "rare").
const RARITY_COL := {"common": Color("#bfe3c8"), "rare": Color("#a9c8f0"), "epic": Color("#b48cf0"), "legend": Color("#ffc24a")}
const TYPES := {
	"pit": {"name": "Mosh", "tint": BAND_COL.pit, "sigil": "M"},
	"doom": {"name": "Overgrowth", "tint": BAND_COL.doom, "sigil": "O"},
	"grim": {"name": "Blight", "tint": BAND_COL.grim, "sigil": "B"},
	"epic": {"name": "Choir", "tint": BAND_COL.epic, "sigil": "C"},
}
const BEATS := {"pit": "epic", "epic": "grim", "grim": "doom", "doom": "pit"}
const RING_LINES := {
	"pit": "The mosh pit tramples the orchestra pit.",
	"epic": "A chorus the whole crowd sings beats a growl nobody can read.",
	"grim": "The blast beat breaks the long chord.",
	"doom": "The pit burns out. The riff is still ringing.",
}
const CROSSOVER := {"doom+pit": "Sludge", "epic+pit": "Speed", "grim+pit": "Deathcore", "doom+grim": "Death-doom", "doom+epic": "Epic doom", "epic+grim": "Symphonic black"}

static func crossover(t1: String, t2: String) -> String:
	if t1 == t2:
		return ""
	var k := [t1, t2]
	k.sort()
	return CROSSOVER.get(k[0] + "+" + k[1], "")

const PLANTS := ["daisy", "fern", "thistle", "rose", "moss", "nightshade"]
const BANNER_SPECIES := ["pitcher", "dandelion", "flytrap", "snowdrop", "cactus", "sunflower"]   # v0.14.8: species you only get from featured banners
const FLOWERS := ["amp_lily", "riot_poppy", "hush_tulip", "ballad_iris", "requiem_orchid"]
const SPECIES_ORDER := ["daisy", "fern", "thistle", "rose", "moss", "nightshade", "amp_lily", "riot_poppy", "hush_tulip", "ballad_iris", "requiem_orchid"]
const STARTER_SPECIES := ["daisy", "fern", "thistle", "amp_lily"]
# Each first final or wild form discovered unlocks the next of these for good.
const UNLOCK_ORDER := ["rose", "ballad_iris", "moss", "riot_poppy", "nightshade", "hush_tulip", "requiem_orchid"]

static func is_flower(sp: String) -> bool:
	return SPECIES.has(sp) and SPECIES[sp].kind == "flower"

## Hybrid seeds are keys "host+partner" (host earlier in PLANTS).
static func cross_key(a: String, b: String) -> String:
	if PLANTS.find(a) > PLANTS.find(b):
		var t := a
		a = b
		b = t
	return a + "+" + b

static func cross_name(key: String) -> String:
	var p := key.split("+")
	return SPECIES[p[0]].prefix + SPECIES[p[1]].suffix

static func seed_label(key: String) -> String:
	return cross_name(key) if "+" in key else SPECIES[key].common

# Gestures. Ripple shapes are offsets from the target square.
const GESTURES := {
	"baptise": {"label": "Baptise", "verb": "water", "help": "Water a plant at the roots: +3 water, and it stays still. The splash disturbs the four around it (+1 water each).",
		"ripple": [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]},
	"sever": {"label": "Sever", "verb": "prune", "help": "Prune a plant: it skips the Struggle for two nights, but loses half its stillness. Ripples only itself.",
		"ripple": [Vector2i(0, 0)]},
	"sow": {"label": "Sow", "verb": "plant", "help": "Plant a seed on an empty square. Ripples the whole 3 by 3.",
		"ripple": [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, 0), Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1)]},
	"stone": {"label": "Raise Stone", "verb": "place a stone", "help": "Place a stone on an empty square. A plant with two stones beside it is sheltered from ripples. Ripples a row of three.",
		"ripple": [Vector2i(-1, 0), Vector2i(0, 0), Vector2i(1, 0)]},
	"uproot": {"label": "Uproot", "verb": "dig up", "help": "Clear a square of a plant, grave or stone. Ripples the four diagonals.",
		"ripple": [Vector2i(0, 0), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]},
	"coax": {"label": "Coax", "verb": "coax", "help": "Whisper to one seedling: it will take the other adult form. Its stillness drops to zero. Ripples only itself.",
		"ripple": [Vector2i(0, 0)]},
}
const GESTURE_ORDER := ["baptise", "sever", "sow", "stone", "uproot", "coax"]

const EPITAPHS := {
	"thirst": [
		"Drank nothing for days. You were busy elsewhere.",
		"Thirsty. You noticed. You watered the neighbour.",
		"Asked for water in plain sight. Twice.",
	],
	"struggle": [
		"Lost to its neighbour. The Skulled Ones applauded.",
		"Fought bravely, and badly.",
		"The fittest survived. It was not the fittest.",
	],
	"frost": [
		"Never grew up. The Long Frost took it.",
		"Still a seedling when the cold came.",
	],
}

# Neighbour and dispatch lines live in lines.gd (written by the lore thread).
