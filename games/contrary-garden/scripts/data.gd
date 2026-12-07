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
		"common": "daisy", "base": 1, "thirst": 1, "adult": 3, "final": 6,
		"petal": Color("#f6f1e7"), "heart": Color("#f2c14e"), "leaf": Color("#7fb069"),
		"forms": {
			"S": "Daisy Sprout",
			"A": "Daisy of the Cold Altar",
			"B": "Daisy of Ten Thousand Suns",
			"AF": "Daisy of the Eternal Void",
			"BF": "Daisy Who Devoured the Dawn",
		},
	},
	"fern": {
		"common": "fern", "base": 1, "thirst": 1, "adult": 4, "final": 6,
		"petal": Color("#9ccf8a"), "heart": Color("#4f9a68"), "leaf": Color("#4f9a68"),
		"forms": {
			"S": "Fern Curl",
			"A": "Moon Fern",
			"B": "Rust Fern",
			"AF": "Fern of the Lunar Crypt",
			"BF": "Fern of the Iron Requiem",
		},
	},
	"thistle": {
		"common": "thistle", "base": 3, "thirst": 1, "adult": 4, "final": 7,
		"petal": Color("#b48ad6"), "heart": Color("#6d4b8f"), "leaf": Color("#6f8f5a"),
		"forms": {
			"S": "Thistle Bud",
			"A": "Thistle Rampart",
			"B": "Wandering Thistle",
			"AF": "Throne of a Thousand Thorns",
			"BF": "Thistle of the Endless March",
		},
	},
	"rose": {
		"common": "rose", "base": 2, "thirst": 2, "adult": 4, "final": 7,
		"petal": Color("#e8798c"), "heart": Color("#b23a48"), "leaf": Color("#5d8c4f"),
		"forms": {
			"S": "Rose Bud",
			"A": "Glass Rose",
			"B": "Crimson Rose",
			"AF": "Rose of Shattered Cathedrals",
			"BF": "Rose of the Crimson Eclipse",
		},
	},
	"moss": {
		"common": "moss", "base": 0, "thirst": 0, "adult": 3, "final": 5,
		"petal": Color("#a6c48a"), "heart": Color("#6b8f4e"), "leaf": Color("#6b8f4e"),
		"forms": {
			"S": "Moss Patch",
			"A": "Grave Moss",
			"B": "Velvet Moss",
			"AF": "Moss That Swallowed Kings",
			"BF": "Moss of the Silent Abyss",
		},
	},
	"nightshade": {
		"common": "nightshade", "base": 2, "thirst": 1, "adult": 5, "final": 8,
		"petal": Color("#7a5ea8"), "heart": Color("#2b1d40"), "leaf": Color("#3f6b4a"),
		"forms": {
			"S": "Nightshade Shoot",
			"A": "Bell of Dusk",
			"B": "Weeping Shade",
			"AF": "Nightshade of the Final Bell",
			"BF": "Nightshade, Mother of Storms",
		},
	},
}

const SPECIES_ORDER := ["daisy", "fern", "thistle", "rose", "moss", "nightshade"]
const STARTER_SPECIES := ["daisy", "fern", "thistle"]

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
