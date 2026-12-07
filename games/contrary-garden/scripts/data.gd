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

const NEIGHBOUR_LINES := {
	"grimgor": [
		"Shameful. Everything over there is still alive.",
		"My thistles hunger for your border, little caretaker.",
		"I watered nothing today. Glorious.",
		"Your garden is calm. Disgusting. Keep going.",
		"A seed is just a war that has not started.",
	],
	"vex": [
		"I refuse to let my plants fight. The others call me a heretic.",
		"I left a seed by the fence. Take it, if you can bear the shame.",
		"Your daisies look ready to suffer beautifully.",
		"I pruned nothing. I simply asked them to be kind.",
		"The Gods of Death sent their regards. They like your soil.",
	],
}

# One dispatch per day of the year: the Skulled Ones' ordinary, brutal life,
# and the garden spoken of as the worst taboo. Teen-rated: fights, oaths and
# scars, nothing graphic. [speaker, line]
const DISPATCHES := [
	["grimgor", "Woke up. Headbutted my brother through the barn wall. A normal morning. Then I saw you kneeling by a seedling. I had to sit down."],
	["vex", "In the village, children earn their first horn-chip in the Pit at age six. I earned mine at five. I have since asked a daisy how it was feeling. I will never be forgiven."],
	["grimgor", "The Oath of the Clattering Bones says: never help a thing grow unless it can bite you back. Your fern cannot bite. Disgusting."],
	["vex", "My mother lost a horn in the Winter Brawl and wore the stump with pride. If she knew I watered moss at night, she would lose the other one from shame."],
	["grimgor", "Today I duelled the miller for the right to grind his own flour. He won. I thanked him. That is how friendship works."],
	["vex", "We do not say the word 'garden' indoors. We say 'the quiet place', and then we spit, and then we wash the floor, because the floor did nothing wrong."],
	["grimgor", "At the Feast of Cracked Skulls we eat standing up, in case someone attacks. Nobody ever does. We are very disappointed every year."],
	["vex", "The elders say plants are just soldiers who forgot to march. I think they are listening. That is the most shameful thing I have ever written down."],
	["grimgor", "I am bound by the Seventh Debt to fight my cousin every full moon until one of us apologises. It has been eleven years. Neither of us remembers why."],
	["vex", "Spring ends. In the Pit, this is when the young ones choose a rival for life. I chose a rose. The Pit-master fainted."],
	["grimgor", "Summer. The season of the Long March, when every Skulled One walks to the cliffs and back carrying a rock they hate. I hate my rock deeply."],
	["vex", "Someone left flowers on the Judge's doorstep. The whole street hid indoors for a week. It was me. I am telling only you."],
	["grimgor", "My grandfather was buried with his war-drum and his three favourite insults. When I go, bury me far from anything green. I mean it. Mostly."],
	["vex", "The law says a Skulled One who tends a garden must wear the Hat of Shame. We all wear the hat. Nobody admits why the hats are so popular."],
	["grimgor", "I lost my temper at a cloud today. Fought it for an hour. The cloud did not notice. Respect."],
	["vex", "In the Bone Choir we sing until our throats give out, then keep singing with our hooves. Gardening is quieter. Please do not tell the Choir."],
	["grimgor", "They say if you water a plant three days in a row, your horns grow soft. I checked. Still hard. Suspicious."],
	["vex", "The Gods of Death came to the market for fruit. They paid in silence. The baker wept with joy. This is a good town."],
	["grimgor", "I wrestled a goat for its name. Now I am also called Brian. I do not want to talk about it."],
	["vex", "Halfway through summer, the Trial of Thirst: no water for anyone, for a week, for character. Your plants are doing the Trial. You keep cheating for them."],
	["grimgor", "Autumn. The month of Falling Grudges, when every grudge must be settled before the leaves are down. I have nine left and very little time."],
	["vex", "Old Morga said the forbidden word out loud at a wedding. 'Compost.' The bride fainted, the groom proposed to Morga instead. True story."],
	["grimgor", "Today I punched the Mountain of Regret. It is a tradition. The mountain is winning, four hundred years to nothing."],
	["vex", "We carry our scars like medals and our medals like scars. My worst scar is a rose thorn. I tell everyone it was a dragon."],
	["grimgor", "If the Gods of Death ever judge a garden, it means the world is upside down. Then again, look at you. Look at all of us."],
	["vex", "The Pit-master asked why I smell like mint. I said I fought a mint. He nodded. He believed me. That is how bad things are."],
	["grimgor", "My son brought home a leaf today. I shouted for an hour. Then I pressed it in a book so it would last. Tell no one."],
	["vex", "Autumn is when we burn our old shields to stay warm and argue about whose shield burned best. Mine always wins. It is made of mostly guilt."],
	["grimgor", "The neighbours across the river grow nothing. They are respected people. I am starting to think they are also very boring."],
	["vex", "Winter is coming, and with it the Long Frost. The elders say it is the Gods of Death tidying up. I think it is a test. I think we can pass it."],
	["grimgor", "Winter. The Season of Endurance, when we stand outside all night to prove we can. I am outside now. Your seedlings look cold. I am not concerned. Hurry up."],
	["vex", "At the Midwinter Duel, the winner gets the loser's scarf. Nobody has a scarf left. We just duel now and shiver with dignity."],
	["grimgor", "The Frost does not argue, does not wait and does not lose. The Frost is the most Skulled thing in the world."],
	["vex", "A small confession: I gave a name to one of my moss patches. Its name is Margaret. I would fight a bear for Margaret."],
	["grimgor", "If anything in your garden is still a sprout when the Frost comes, it was never meant to fight. That is the law. I do not like the law tonight."],
	["vex", "The Gods of Death are gathering at the edge of the village. They are wearing their best hoods. Someone is going to be judged."],
	["grimgor", "Four nights left. I have stopped fighting my cousin to watch your garden. He has stopped too. We are both very ashamed."],
	["vex", "Three nights. Whatever happens, the Skulled will say you wasted a year. Some of us will say it quietly, with flowers."],
	["grimgor", "Two nights. I sharpened my horns for luck. Not for you. For me. Mostly."],
	["vex", "The last night. The Long Frost is walking up the road. Stand behind your plants, caretaker. That is the most metal thing a Skulled One can do."],
]
