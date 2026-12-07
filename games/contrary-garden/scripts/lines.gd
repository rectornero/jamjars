# Skulled Ones lines for Contrary Garden (Jam Jars). Written by the lore thread, 2026-12-07.
# Shapes match scripts/data.gd. Teen-rated. Speakers: grimgor, vex, notice (new), judges vorga, hush, seldom (new).
# Day 1-10 spring, 11-20 summer, 21-30 autumn, 31-40 winter. Day 40 is the Long Frost night.
extends RefCounted

const SPEAKERS = {
	"grimgor": {
		"name": "Grimgor the Hoarder",
		"side": "east",
		"style": "hoarder"
	},
	"vex": {
		"name": "Sister Vex",
		"side": "north",
		"style": "pruner"
	},
	"notice": {
		"name": "Fence Notice",
		"side": "none",
		"style": "notice"
	},
	"vorga": {
		"name": "Mother Vorga, Who Counts the Scars",
		"side": "judge",
		"style": "scars"
	},
	"hush": {
		"name": "The Unbroken Hush",
		"side": "judge",
		"style": "undefeated"
	},
	"seldom": {
		"name": "Saint Seldom, Keeper of Last Things",
		"side": "judge",
		"style": "rarest"
	}
}

const DISPATCHES = [
	[
		"grimgor",
		"My granddaughter won her name today. She knocked her uncle into the well before breakfast, so she's Wellbreaker now instead of Little Six. Proud morning. ...What's the can for? No. Don't tell me. I don't want to be a witness."
	],
	[
		"vex",
		"The Order rang the brawl bell at four. I fought three novices and a door. The door won, which is a lesson in humility. Keep your voice down over there. Someone on this street said \"compost\" yesterday and his mother had to sit down."
	],
	[
		"notice",
		"TOWN NOTICE. The Spring Quota is posted: eleven duels per household, two of them uphill. Anyone seen carrying seeds will be challenged by the whole street, which also counts toward the Quota."
	],
	[
		"grimgor",
		"Spring floods. Every year the river takes the bridge and every year we fight the river to get it back. Lost a boot, kept the bridge. Lovely morning. And you're out here giving a sprout a little roof so the rain won't bother it. I've seen a lot, neighbour. I've never seen that."
	],
	[
		"vex",
		"My brother challenged me for the top bunk again. Solstice is months away; he says he's training. He's eight. I respect it. ...Is that a seedling? Turn it away from the road. Children walk past here."
	],
	[
		"grimgor",
		"Wedding on the hill tonight. Bride and groom against all forty guests, as is proper. If they're still standing for the toast, it's a strong marriage. I'm bringing a gift-wrapped shield. Do NOT bring them a plant. Grandmothers will faint."
	],
	[
		"vex",
		"Today I swore the novices to the Oath of Hurt: refuse no challenge, ask no mercy, finish what you start. They wept. Beautiful ceremony. And you finished nothing. You stood beside a fern and let it be, for an hour. Disgusting. ...How long did it take you to learn that?"
	],
	[
		"grimgor",
		"I keep my patch under a tarp that says WEAPONS. Nobody checks. Everyone respects a man's weapons."
	],
	[
		"vex",
		"My grandmother still owes the Widow Krall a duel from forty years ago. She's ninety-one. She trains on the stairs. Grudges are heirlooms here, we polish them. What's your grudge, neighbour? ...No. \"Aphids\" doesn't count."
	],
	[
		"notice",
		"TOWN NOTICE. Springtide Brawl Fair this weekend: headbutting for the under-tens, boar-wrestling for the elderly. Bring your own teeth. Reminder: the word beginning with \"blos-\" is banned in public."
	],
	[
		"grimgor",
		"Hot one. We stood on the slag fields at noon to toughen the horns. I lasted till two. My son lasted till three, and I've never been prouder or redder. And you're shading your plants. SHADING them. Like a picnic."
	],
	[
		"vex",
		"A merchant came through selling sunhats. The whole market challenged him. He left with one sunhat, which he'd used as a shield, honourably. Your thistle is wearing a leaf like a sunhat, isn't it. I can see it. I'm looking away."
	],
	[
		"grimgor",
		"Settled a debt today. Old Brusk owed me three coins, so we fought in the bank vault, which is what banks are for. Got two coins and one of his teeth. Fair. What do caretakers do about debts? Do you... water them?"
	],
	[
		"vex",
		"Father Gaunt's funeral this morning. A hundred and four, and he went out mid-argument. We held a tournament in his honour; the winner gets his boots. I came second, so I get the hat. Don't you dare put flowers on anything. Flowers are for... I can't even say it."
	],
	[
		"notice",
		"TOWN NOTICE. Lost: one war-boar, answers to Pudding, bites. If found, wrestle it until it respects you, then walk it home."
	],
	[
		"grimgor",
		"The wife and I renewed our vows: best of seven. She took five. Twenty-six years and she still goes easy on the fourth round, out of love. ...Don't look at me like that. You're the one humming to a radish."
	],
	[
		"vex",
		"The novices asked what happens to a Skulled who tends a garden. I told them the truth: the hands go soft, the horns go green, and you start saying \"good morning\" and meaning it. One fainted. I put her in the shade. A different shade. Not garden shade."
	],
	[
		"grimgor",
		"In the Pit of Ninety Days they gave us one cup of water a week, and we fought for that too. Won it thirty times. So understand what it costs me to say this: that plant of yours looks thirsty. Not that I'd know. Not that I looked."
	],
	[
		"vex",
		"The lullaby the street sings to babies: \"Sleep, small horns, the night is long; wake up and hit the nearest wall.\" It made me cry as a child. Now it's just true. ...You hum to them. The plants. I heard it through the fence. Stop, or teach me. No. Stop."
	],
	[
		"notice",
		"TOWN NOTICE. Midsummer Duel of Siblings at dawn, every family, every pair. Losers sleep nearest the draught until winter. Also: someone on this lane was seen smelling a rose. The street knows who you are."
	],
	[
		"grimgor",
		"The leaves are falling, so we fight them. Not the trees, that would be silly. Just the leaves, one by one, on the way down. You'd be amazed how many get past you. ...You let yours land on the soil on purpose. Lucky no neighbours saw. Oh. I'm a neighbour. I saw nothing."
	],
	[
		"vex",
		"Horn Tithe tomorrow. Once a year every Skulled gives a chip of horn to the Gods of Death at the Bone Altar. I've given thirty. I look magnificent. Wear your worst coat. Caretakers who catch a god's eye at the Tithe get asked questions."
	],
	[
		"grimgor",
		"Harvest, for normal folk, means harvesting grudges. Everyone writes down who wronged them this year and reads it out at supper. Mine's a scroll. My grandson's is a napkin, but he's young. You'd harvest... vegetables. Out loud. In front of people."
	],
	[
		"vex",
		"My brother lost a tooth in the autumn brawl and put it under his pillow so the Tooth Warden would come and fight him for it. She did. Best night of his life. ...Your plants don't have pillows. Tell me your plants don't have pillows."
	],
	[
		"notice",
		"TOWN NOTICE. Fog is due. Fog-fighting is cancelled, as nobody has ever won. The Gardening Inquiry still meets on the first night of frost. Attendance is not optional for the accused."
	],
	[
		"grimgor",
		"Ran into an old rival from the Pit. We hugged, which round here means a nine-minute headlock. Then he asked how I spend my evenings now. I said \"weapons.\" He said \"what kind?\" I said \"leafy.\" I'm moving house."
	],
	[
		"vex",
		"The Order's first rule: never end a fight early. It's the cruellest thing you can do to someone. It tells them they weren't worth the whole fight. ...I think of that when I prune. Some days I don't cut. Write that down and I'll end you early."
	],
	[
		"grimgor",
		"Gathered the windfall apples and threw them at my children, which is how they learn to duck. Ate the rest. Planted one seed. Don't repeat that last bit. I'll fight anyone that last bit reaches."
	],
	[
		"vex",
		"A Skulled is bound to three things from birth: the Oath, the Quota and the Tithe. Nobody tells you about the fourth until you're grown. The fourth is the thing you'd die rather than admit you love. Mine's a quince. That's all I'm saying. Shut the gate."
	],
	[
		"notice",
		"TOWN NOTICE. The Long Frost comes at the end of the year, as it does. All citizens will stand outside and fight it, as we do. Anyone caught protecting a plant from it will be named at the Inquiry, which has never happened, because nobody has dared."
	],
	[
		"grimgor",
		"Cold Vigil tonight. You stand in the river till the ice holds you, and then you're a grown-up for another year. Seventy vigils. Lost the feeling in both hooves in '41, got it back in '43. Good years. ...Your plants never stand in any river. Who decided that? You? Who are you to decide that?"
	],
	[
		"vex",
		"Snowball season. We pack them with gravel, so they're more like opinions. The novices built a fort and I flattened it, which is a kindness. Your seedlings are under a tiny roof. Who built it? Don't answer. I heard the hammer. It was a very small hammer."
	],
	[
		"grimgor",
		"Mother is a hundred and nine. She challenged me at dinner because I passed the salt without being asked, and won with a ladle. She asked about you. Wanted to know if \"the trowel-hand next door\" is eating enough gravel. From her, that's love."
	],
	[
		"vex",
		"There's a word for people like us, and it's \"greenhorn.\" Sounds like nothing. It means your horns turn green from leaning over leaves too long, and people spit after they say it. I check my horns in the mirror every morning. Still grey. Still grey."
	],
	[
		"notice",
		"TOWN NOTICE. Midwinter Feast: every family brings one dish and one grudge. Last year's stuffed squash was traced to a garden, and the cook was challenged by the soup."
	],
	[
		"grimgor",
		"Winter's for the old stories. The First Skulled fought the mountain for a thousand years, won it, and lay down on top to sleep. The part we don't tell children: when she woke, something was growing on her, and she didn't brush it off. That's where it starts, neighbour. That's the whole problem."
	],
	[
		"vex",
		"Before the Frost the Order keeps a fast: one day with no fighting at all. It's the hardest thing we do. People shake. Somebody always punches a wall by noon and has to start over. You do that every day, don't you. Nothing, on purpose. ...How?"
	],
	[
		"grimgor",
		"Went to the Inquiry tonight to confess my garden. Got as far as the door. Challenged the doorman instead, beat him, went home and patted the turnip. Big night."
	],
	[
		"vex",
		"If the Frost takes my quince, I'll fight the Frost. If it doesn't, I'll fight anyone who looks at my quince. I'm fighting tomorrow either way, and for once I don't want to. Don't tell the novices. Don't tell the quince."
	],
	[
		"notice",
		"TOWN NOTICE. The Long Frost arrives tonight. Citizens will assemble in the square to shout at it. Judges have been seen walking the lanes. Do not look at their faces. Do not let them see your garden. ...Unless it's very good."
	]
]

const NEIGHBOUR_LINES = {
	"grimgor": [
		"Morning. I did my forty push-ups and my four fist-fights. And you, what, sat with a cabbage?",
		"If anyone asks, that's not a garden. That's a weapons drill with very slow weapons.",
		"Shameful. Everything over there is still alive.",
		"I've kept every seed I was ever given. Every one. Mostly in my beard.",
		"The Pit taught me two things: never yield, and never let anyone see you smell a flower.",
		"A good fight is like a good soup: you're tired, you're bruised, and there's gravel in it.",
		"Watering. In daylight. In front of the whole lane. You've got horns of iron, neighbour.",
		"My roots are coming through the fence. That's not an apology. That's a declaration.",
		"Nothing wrong with a little shade. Shade's just a place where something bigger won.",
		"Don't tell the wife I said this, but your fern's got a decent stance.",
		"I'd uproot something, but then I'd have less, and I don't believe in less.",
		"They call me the Hoarder. I call it never losing anything without a fight."
	],
	"vex": [
		"Sister Vex. Order of the Notched Blade. We do not say \"weeding\". We say \"the culling\".",
		"Hands off the soil when the bell rings. Brawl first, sin after.",
		"You let it grow wild. You let it GROW. Do you hear yourself?",
		"I cut what I love back to the bone. That's how it knows I'm serious.",
		"A plant that never lost a fight is a plant that never had one. Fix that.",
		"The novices think I spend my evenings at prayer. I spend them in mud. Keep it that way.",
		"If you must water, do it before dawn, like a decent criminal.",
		"Pruning is just a duel where only one of you has shears. Fair enough.",
		"I can see your stillness counts from here. Ugly. Promising. Ugly.",
		"Mercy is for the weak. Patience, though... patience is for the terrifying.",
		"Spare seeds, over the fence, no questions. We did not have this conversation.",
		"The Gods of Death walk this lane in autumn. Stand up straight. Hide the hose."
	]
}

# Optional: lines by game event. Keys: baptise, sever, sow, raise, uproot, coax, abstain, scar, wilt, evolve, death, frost, spread, offer.
const NEIGHBOUR_EVENT_LINES = {
	"grimgor": {
		"baptise": [
			"Splashing water on things that never asked for it. Brave.",
			"My mother used to water me with a bucket from the river. In winter. That's love. Yours looks soft."
		],
		"sever": [
			"Snip. Hear that? That's a rival losing a limb. Lovely.",
			"You cut it? I'd have kept that. I'd have kept that bit and the bit you didn't cut."
		],
		"sow": [
			"More seeds. Good. More of everything, always.",
			"Sowing in broad daylight. Somebody fetch the Inquiry. Not really. Don't."
		],
		"raise": [
			"A wall. Now you're speaking my language.",
			"Stones! Stones are just shields that gave up moving."
		],
		"uproot": [
			"You pulled it out whole? Didn't even keep the root? Monster.",
			"Uprooting's what we do to grudges. Never to anything we own."
		],
		"coax": [
			"You touched it on purpose. Just to change its mind. That's... that's almost a fight.",
			"Coaxing. My granddad coaxed a bear once. He's in a story now."
		],
		"abstain": [
			"You did nothing. I watched you do nothing. I've never been so uncomfortable.",
			"Standing there with your hands behind your back like a statue of a coward. Respect."
		],
		"scar": [
			"It got hit and it stayed up. Now THAT plant has a name.",
			"Look at that scar! Wear it with pride, little one. Not you, neighbour. The plant."
		],
		"wilt": [
			"Lost its fight. It'll want a rematch. I always want a rematch.",
			"Wilting's just resting with your face down. We've all been there."
		],
		"evolve": [
			"IT TURNED. It turned while nobody touched it. That's the most metal thing I've ever seen.",
			"Gods below, look at it. I'd go to war for that. I'd go to war about it."
		],
		"death": [
			"It fell. Good fight. I'll tell the boars.",
			"Gone. Plant a grudge where it stood."
		],
		"frost": [
			"The Long Frost's on us. Stand outside and shout at it with me, it helps.",
			"Anything that survives this night has earned a war name."
		],
		"spread": [
			"My weeds got into your bed. In war they call that an advance.",
			"Sorry about the creepers. I'm not sorry. They're winning."
		],
		"offer": [
			"Got too many seeds. I don't, I never have too many. But here's one."
		]
	},
	"vex": {
		"baptise": [
			"Water. In the open. You absolute heathen.",
			"The Order punishes softness with three laps of the cloister. You'd be lapping for weeks."
		],
		"sever": [
			"Clean cut. Decent angle. I hate that I'm impressed.",
			"Again. Lower. Make it mean it."
		],
		"sow": [
			"Another one? Do you plan to keep them ALL alive? Is that the plan?",
			"I sow at night, by the light of the brawl fires. You sow like it's legal."
		],
		"raise": [
			"A stone between them. So they can't fight. Coward. Clever coward.",
			"Hedges are just fences that hold grudges."
		],
		"uproot": [
			"Root and all. The Order would call that a clean ending.",
			"It's what I'd have done. Don't let it go to your head."
		],
		"coax": [
			"You whispered to it. I saw your lips move. Unforgivable. What did you say?",
			"Bending it to your will with one touch. That's not gardening. That's sorcery. Teach me."
		],
		"abstain": [
			"You held still while it was in danger. That's the hardest fight there is. I'd never admit that out loud.",
			"Not even a twitch. The novices couldn't do that for a minute."
		],
		"scar": [
			"A scar. Now it's one of us.",
			"It bled sap and kept the square. The Order would give it a blade."
		],
		"wilt": [
			"It lost. Good. Losing is a teacher with heavy hands.",
			"Down, but not finished. Don't you dare finish it early."
		],
		"evolve": [
			"It became something. Without a hand on it. I need to sit down.",
			"That form. That beautiful, terrible form. I'm reporting you. To myself. Later."
		],
		"death": [
			"Fell in honour. Mostly in honour. Partly your fault.",
			"The Order will sing for it. Quietly. Behind a door."
		],
		"frost": [
			"The Long Frost. I've stood in it forty winters. I've never wanted anything to survive it before.",
			"Brace. Whatever's still turning tonight won't make it."
		],
		"spread": [
			"My thorns are in your bed. Consider it a correspondence.",
			"Shade on your row. That's the culling, neighbour. It's nothing personal."
		],
		"offer": [
			"Seed. Over the fence. You didn't get it from me.",
			"Take it. It fights well. It'll hate you. That's how you'll know it's healthy."
		]
	}
}

# Season start cards (pick one), plus the Long Frost night.
const SEASON_LINES = {
	"spring": [
		"SPRING. The river is up and so are the children: brawl bells at four, floods by noon. Soft weather for a sinful hobby.",
		"Spring. Every seed in the Marrow Country is a confession waiting to be made."
	],
	"summer": [
		"SUMMER. The slag fields bake and the horns harden. Thirst comes for everything that doesn't fight back.",
		"Summer. The Midsummer Duel is near. The whole lane will be outside. Keep your watering can indoors."
	],
	"autumn": [
		"AUTUMN. Leaf-fighting season and the Horn Tithe. The Gods of Death walk the lanes and look over fences.",
		"Autumn. Shade falls with the leaves. Grudges are harvested and read at supper."
	],
	"winter": [
		"WINTER. Cold Vigils in the river. The Long Frost is on the horizon, and it judges everything not yet turned.",
		"Winter. The Inquiry meets on the first frost. Gardens go under tarps marked WEAPONS."
	],
	"frost_night": [
		"THE LONG FROST. The whole street is outside shouting at the sky. In your garden, nobody moves.",
		"The Frost comes down like a verdict. What has turned will stand. What has not will be a story."
	]
}

# Trial judges (Gods of Death). Comment band by score: high, mid, low.
const JUDGES = {
	"vorga": {
		"intro": "Mother Vorga has buried every war there ever was, and she remembers every bruise. She wants scars. A plant that has never been hit bores her to her bones.",
		"taste": "Scores scars.",
		"high": [
			"So many scars. You raised fighters. I'm putting this garden on the wall where I keep the good wars.",
			"Every one of them was hit and stayed standing. I could weep, and I've never wept."
		],
		"mid": [
			"Some scars. Some coddling. Next time let them get into worse trouble.",
			"Respectable. A little too safe. Danger is a vitamin, dear."
		],
		"low": [
			"Not a scratch on them. Who raised these, a pillow?",
			"Smooth as eggs. I don't judge eggs."
		]
	},
	"hush": {
		"intro": "The Unbroken Hush has never lost a contest, and never spoken above a whisper. It rewards plants that fought every night and never once lost.",
		"taste": "Scores plants that never lost a contest.",
		"high": [
			"Undefeated. ...Good.",
			"They fought. They held. Nothing more needs saying."
		],
		"mid": [
			"Most held. Some did not. I noticed which.",
			"Close. A loss is a door left open."
		],
		"low": [
			"They lost.",
			"...No."
		]
	},
	"seldom": {
		"intro": "Saint Seldom collects last things: the last flower of a species, the last word of a king. It rewards the rarest form in your garden, and finds the common ones painfully polite.",
		"taste": "Scores the rarest form.",
		"high": [
			"I have never seen this form. Nobody has. May I keep the memory? I'm keeping it.",
			"Rare as a quiet Skulled. Into the collection it goes."
		],
		"mid": [
			"One interesting specimen, surrounded by ferns making small talk.",
			"Almost rare. Like a fight that nearly started."
		],
		"low": [
			"I've seen all of these. Twice. At other people's houses.",
			"Common. Commonly common. I'll take a nap."
		]
	}
}

# Add to EPITAPHS by cause.
const EPITAPHS_EXTRA = {
	"thirst": [
		"Asked for water. The street would have been scandalised. You were too.",
		"Died thirsty, honourably, and entirely avoidably."
	],
	"struggle": [
		"Lost its last fight. Wanted a rematch. Grimgor says it'll get one.",
		"Fought its neighbour every night for a season. Lost on the one that mattered."
	],
	"frost": [
		"Shouted at the Long Frost with the whole street. The Frost didn't listen.",
		"Was two nights from turning. The Frost doesn't count nights."
	]
}
