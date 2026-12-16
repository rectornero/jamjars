extends RefCounted
## Skulled Ones vignettes (Nero 17:26: cute and kind with their plants, creepy in their preferences)
## and the shouts plants make when they grow, merge or fuse (Nero 17:32). Text only: the vignette
## art is on the art desk list (assets/quiet/stories/<id>.png is drawn when it exists).
## Writing rules: lore sheet section VII (teen, never evil, sincere, specific, the turn).

const STORIES := [
	{"id": "vorga_ladle", "title": "Mother Vorga's Ladle", "unlock": "Merge any two plants.",
		"text": "Mother Vorga broke her best ladle on a raider's helmet in the spring and has used the handle ever since to stir the soup and settle arguments. On Tuesdays, when the hall is empty, she uses it to measure the daisy by the woodpile. It has grown two notches. She has told nobody. She has carved the notches next to the ones for her sons, under the jar where she keeps their milk teeth, and she checks all three on the same evening."},
	{"id": "hush_name", "title": "The Unbroken Hush Names Something", "unlock": "Grow any plant to its final form.",
		"text": "The Unbroken Hush has not spoken since the siege of Cold Ford, which is how he won it. He communicates by tapping his shield. Behind the armoury there is a fern he taps for at night: three short, one long. The others think it is a battle code. It is the fern's name. He has also tapped out, very slowly, the names of everyone he ever knocked into a well, so the fern knows who to watch for."},
	{"id": "grimgor_tarp", "title": "What Is Under Grimgor's Tarp", "unlock": "Fuse two plants.",
		"text": "Grimgor's tarp says WEAPONS in red paint, and anyone who lifts it gets an axe in the doorframe beside their head, as a courtesy. Under it, in a row of cracked helmets, are eleven seedlings he grew from seeds he picked out of a horse. He sings to them. The song is about the horse. He thinks they like the part where the horse is eaten, because they lean towards him during it."},
	{"id": "vex_quince", "title": "Sister Vex's Quince", "unlock": "Move the fence out once.",
		"text": "Sister Vex has a quince tree she says she found already planted, which nobody believes, because it is in a barrel and the barrel has her initials burned into it. She polishes each quince with her sleeve and lines them up on the wall to be admired. When a quince goes soft she buries it with a small speech. The speeches are long. She has written them down, and they are mostly about the people she would rather bury."},
	{"id": "seldom_titan", "title": "Saint Seldom Measures a Titan", "unlock": "Raise a Titan.",
		"text": "Saint Seldom judges the Master Caretaker trials and has failed every candidate for nine years, which she calls mercy. She came to look at your Titan with a measuring chain and stood very close to it for a long time. Then she asked if she could hold its leaf. You let her. She said it was the right weight for a leaf to be, and that she would like to be buried under something like it, ideally soon, ideally with company."},
	{"id": "kettlebrand_ledger", "title": "Madam Kettlebrand's Other Ledger", "unlock": "See 15 different forms.",
		"text": "Madam Kettlebrand keeps the Armoury ledger in black ink: every spear, every shield strap, every tooth owed. She keeps a second ledger in mint-green ink under the counter. It lists every plant she has seen in a garden that is not supposed to exist, with a little drawing and a mark out of ten for posture. Yours are in it. She has given one of them an eleven. She has also written down where you sleep, in case it needs repotting."},
	{"id": "vigil", "title": "The Cold Vigil, Off Duty", "unlock": "Find 5 fusions.",
		"text": "The Cold Vigil is the night when every Skulled One stands on the wall in full armour until dawn and nobody is allowed to blink. This year, by the east tower, three of the guards brought a pot each under their cloaks and set them at their feet. They did not look at each other. By morning the pots had been nudged together, and something had crossed over in the dark. They are still deciding who has to tell the Quota."},
	{"id": "gift", "title": "Seeds in a Gauntlet", "unlock": "Give or open a friend's gift code.",
		"text": "Skulled Ones never give gifts. They leave things in each other's gauntlets on the rack and pretend it was a raid. Two seeds in a gauntlet means: I trust you with something I could be flogged for. One hybrid seed means more than that. There are no words in Marrow Country for what it means. The closest is the word for the moment before a duel, when you check the other one's straps are tight."},
	{"id": "second_ring", "title": "The Tree Nobody Draws", "unlock": "Find a fusion of the second ring.",
		"text": "In the Gardening Inquiry's records there is one page that was torn out, then pinned back in upside down, then sealed with three different wax seals. It shows a tree of plants, each made from two below it, getting stranger as it climbs. The inquisitor who drew it was demoted to cleaning the drop-pit. He says it was worth it. He keeps a copy in his boot and talks to it while he works, and the drop-pit has never been cleaner."},
	{"id": "gods_letter", "title": "A Letter from the Gods of Destruction", "unlock": "Raise a Colossus.",
		"text": "Dear little gardener. We heard the ground hum and came to see what it was. We are very big and very old and we have smashed a great many things, so we know a Colossus when we see one. Lovely work. Lovely posture. We stood on a village to get a better look, but it was an empty one, we checked. Please keep going. We would love to be invited to the next one. We will bring snacks. The snacks are a mountain."},
]

static func by_id(id: String) -> Dictionary:
	for s in STORIES:
		if s.id == id:
			return s
	return {}

## What a plant shouts when it grows, merges or fuses, by type. Short: they go in a bubble.
const SHOUTS := {
	"grow": {
		"pit": ["TALLER! LOUDER!", "I CAN SEE OVER THE FENCE!", "NEW LEAVES! SAME ATTITUDE!"],
		"doom": ["...I have... grown.", "Slowly. Like a glacier. Like a curse.", "The soil remembers me now."],
		"grim": ["I grew in the dark. Don't look.", "Taller, and nobody asked.", "My shadow is bigger. Good."],
		"epic": ["BEHOLD! A STEM OF DESTINY!", "The chorus swells! I swell!", "A second act! With leaves!"],
	},
	"merge": {
		"pit": ["TWO OF US! ONE OF US! MORE OF US!", "WE ARE A WALL OF SOUND!", "DOUBLE TIME!"],
		"doom": ["We are one... heavier... thing.", "Two dirges, one grave.", "We merge. As all things must."],
		"grim": ["There were two. Now there is me.", "I ate my twin. Politely.", "One shadow. Twice as long."],
		"epic": ["A DUET BECOMES AN ANTHEM!", "TWO VOICES! ONE LEGEND!", "THE HALL CAN'T HOLD US!"],
	},
	"fusion": {
		"pit": ["WHAT AM I? WHO CARES! MOSH!", "NEW GENRE! NO RULES!", "CROSSOVER! CROWD GOES WILD!"],
		"doom": ["I am... something else... now.", "Two roots. One slow heart.", "We fused. It hurt. Beautifully."],
		"grim": ["I am a secret even from myself.", "Half of me is whispering to the other half.", "Nobody planted this. Remember that."],
		"epic": ["A CONCEPT ALBUM IN ONE PLANT!", "TWO SAGAS! ONE TRILOGY!", "THE PROPHECY SAID THIS!"],
	},
}

static func shout(kind: String, ty: String, n: int) -> String:
	var t: Dictionary = SHOUTS.get(kind, SHOUTS.grow)
	var lines: Array = t.get(ty, t.pit)
	return lines[n % lines.size()]
