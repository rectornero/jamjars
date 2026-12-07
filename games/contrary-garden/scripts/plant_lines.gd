# Plant voices and extra lines for Contrary Garden (Jam Jars). Lore thread, 2026-12-07. Teen-rated.
# Plant ids from design/plant-index.md. Plants: seedling, adult, final, wild, thirsty, scarred, furious. Flowers: bud, bloom, silenced.
extends RefCounted

# Spoken with the Listen tool. First-person plant voice.
const PLANT_TALK = {
	"daisy": {
		"seedling": [
			"I am small, but I have already decided who I would die for. Everyone. I'd die for everyone.",
			"Don't water me in front of the others. They'll think I'm soft.",
			"My mother was a daisy. She fell in a hailstorm and the whole row got scars from it. Best day of their lives."
		],
		"adult": [
			"I've grown. I've also made a list of everyone I'm prepared to perish for. It's the whole garden. And you, sometimes.",
			"Petals out, chin up. If something has to fall tonight, pick me. I'm asking nicely.",
			"Every night I lose a little, and every morning the plants beside me look tougher for it. That's the job."
		],
		"final": [
			"I have become a Daisy of terrible renown. Please stop looking at me with that soft expression.",
			"They will write songs about my sacrifice. I haven't made it yet. I'm just very ready.",
			"I've been through the Struggle and come out the other side, and someone still wants to give me water. Unbelievable."
		],
		"wild": [
			"I grew beside a grave and I mourn nothing. I learned that from the grave. It's a very calm neighbour.",
			"Something ended here. I started. That's how it goes in the Marrow Country.",
			"The graves beside me turned to stone. They're stronger now. So am I. Nobody mourns. We all approve."
		],
		"thirsty": [
			"I'm parched, and I'm proud of it. ...Fine. A small splash. Don't let the moss see.",
			"Thirst is a teacher. I'd like a different teacher now.",
			"If you water me, do it fast and look away, like a decent criminal."
		],
		"scarred": [
			"A scar! Right on the stem! I'm going to show it to everyone who can't move.",
			"I was hit last night and I stayed up. My petals are crooked. I've never looked better.",
			"Mother always said a daisy without a scar is just a decoration."
		],
		"furious": [
			"I'm FURIOUS. Someone touched my row. Tonight I fight for all of them at once.",
			"Three times disturbed. Three times! Point me at something with thorns.",
			"I'm small and I'm angry and I'd like that written on my grave, eventually, not yet."
		]
	},
	"fern": {
		"seedling": [
			"I curl because the world is too bright and I have opinions about it.",
			"Put me beside a stone. Stones understand me. Stones don't hum at me.",
			"I'm a fern. I've been sulking since before flowers were invented."
		],
		"adult": [
			"I have unfurled. Grudgingly. Don't make it a whole thing.",
			"The shade is where I do my best brooding, and my best fighting.",
			"Every frond is a sentence. Most of them are complaints."
		],
		"final": [
			"I am a requiem now. Admire me from a distance, ideally in silence.",
			"I spent a whole season not being touched. It was the most beautiful season of my life.",
			"Do you hear that? That's the sound of nobody watering me. Glorious."
		],
		"wild": [
			"I turned while I was at my absolute angriest. Spiral form. The spiral is also angry.",
			"I held three Fury at nightfall and something snapped. It was me. In the best way.",
			"Everything beside me has a scar now. Consider it a group photo."
		],
		"thirsty": [
			"I'd like water. I'd also like you to not be the one bringing it. Can a stone bring it?",
			"Dry fronds, dry wit, dry everything. Don't make it worse by being kind.",
			"Beside a stone I need nothing. Out here in the open I need things. It's humiliating."
		],
		"scarred": [
			"Scarred. Finally I look the way I feel.",
			"Someone tore a frond last night. I'll be writing about it for weeks.",
			"This scar goes with my moods. All of them."
		],
		"furious": [
			"You keep touching my square. I'm curling into a fist.",
			"Fury: three. Patience: zero. Shade: irrelevant.",
			"Tonight I don't brood. Tonight I spiral."
		]
	},
	"thistle": {
		"seedling": [
			"Back off. Not you. Everyone. Fine, also you.",
			"I was born pointy. I plan to die pointier.",
			"I'm not prickly, I'm well-defended. There's a difference, and I'll stab you over it."
		],
		"adult": [
			"A rampart. That's what I am. Walk around.",
			"If I lose, my winner goes thirsty. That's not spite. That's accounting.",
			"I don't need neighbours. I need targets."
		],
		"final": [
			"A throne of thorns. Nobody sits on it. That's how thrones should work.",
			"I marched through the Struggle and I'm still marching. I don't know where. Away from you.",
			"They call me the final form. I call myself unapproachable."
		],
		"wild": [
			"No one near me. Finally. Now I'm a stone, practically. Stones don't get watered.",
			"I turned when I was alone. Tell everyone. From over there.",
			"Ripples stop at me now. I'm a wall. A spiky, happy wall."
		],
		"thirsty": [
			"Thirsty. Don't you dare. ...Dare a little.",
			"I'd rather wilt than be pampered. I'd rather not wilt, either. It's complicated.",
			"Leave the water by the fence. I'll pretend I found it."
		],
		"scarred": [
			"Another scar. I'm mostly scar now. And thorn. And grudge.",
			"The one who gave me this scar went thirsty for it. Good trade.",
			"Scars are just thorns on the inside."
		],
		"furious": [
			"FURY. I have spikes, and now I have reasons.",
			"Touch my row one more time and I'll make it personal. It's already personal.",
			"Tonight someone loses water. Possibly everyone."
		]
	},
	"rose": {
		"seedling": [
			"I've challenged the moss to a duel. It doesn't know yet. It'll find out tonight.",
			"Red is a fighting colour. I'll be red the moment I'm allowed.",
			"Water me twice. I'm not soft. I'm thirsty for glory. Also water."
		],
		"adult": [
			"Every victory, a drink. Every drink, another victory. I've found a system.",
			"I am a duellist. The petals are just for drama.",
			"Glass or crimson, I cut either way."
		],
		"final": [
			"Cathedrals shattered around me. I didn't flinch. I was a bud then.",
			"I've won enough to be beautiful and lost enough to be honest.",
			"A final form, earned in blood-red petals. Please don't sniff me. It's undignified."
		],
		"wild": [
			"Three victories, three toasts. Now I drink from everyone beside me. It's a tradition. I started it.",
			"A hundred duels. I counted. I'm still counting.",
			"Pour one out for my neighbours. I'll drink it."
		],
		"thirsty": [
			"Bring water, or bring an opponent. I'll take water from either.",
			"A dry rose is a rose with something to prove.",
			"Two waters, please. One for me and one for my legend."
		],
		"scarred": [
			"A scar across the petals. Finally I look like the poems.",
			"I lost one. Note the date. It won't happen again soon.",
			"Scars mean I was worth hitting."
		],
		"furious": [
			"En garde, everything.",
			"Fury! The best kind of thirst.",
			"I've been disturbed three times today. Three duels tonight, please. In order."
		]
	},
	"moss": {
		"seedling": [
			"I'm moss. Hi. I'm going to be here a long time.",
			"I don't fight well, but I lose beautifully.",
			"Please don't make a fuss. I'm practically floor already."
		],
		"adult": [
			"The others go to war every night. I go to war lying down.",
			"I've lost every fight this week and I'm fine. I'm moss. That's the trick.",
			"I'm soft. I know. Please don't tell the Skulled. They'd never stop sending me challenges."
		],
		"final": [
			"I swallowed a king once. Slowly. He didn't notice for a hundred years.",
			"The abyss is silent. So am I. We get along.",
			"I've reached my final form and I'm extremely comfortable."
		],
		"wild": [
			"I was surrounded on every side. I didn't panic. I became the floor.",
			"Everyone beside me grows calmer now. It's my one power. It's a good one.",
			"Floor. Fully floor. Walk on me. I'm proud of it."
		],
		"thirsty": [
			"I don't need water. I just like hearing about it.",
			"Thirsty? Me? I'm moss. I live on dew and gossip.",
			"Water me and the Skulled will call you a greenhorn. Don't. I'm fine. I'm fine."
		],
		"scarred": [
			"I got a scar! A soft one, but it counts.",
			"Lost badly. Didn't wilt. Wore the scar. Moss rules.",
			"Look at that. I've been through something."
		],
		"furious": [
			"I'm... furious? Is this furious? It's warm.",
			"Three ripples today. Even moss has limits. I think I've found mine.",
			"Tonight I fight. Gently. Lots."
		]
	},
	"nightshade": {
		"seedling": [
			"I'm small, but I'm poison. Act accordingly.",
			"Don't touch me. Not for my sake. For yours.",
			"The bell hasn't rung yet. When it does, someone wilts."
		],
		"adult": [
			"Lose to me and you lose twice. It's in the leaves.",
			"I'm a bell. I ring at dusk. Usually for someone else.",
			"Elegant, slow and absolutely no fun to fight. That's me."
		],
		"final": [
			"Mother of Storms. I raised thunder. It went into the family business.",
			"The final bell tolls. It tolls for whoever's next to me.",
			"I took eight still nights to become this. You held still. I almost respect you."
		],
		"wild": [
			"I had nothing and turned anyway. The dry hymn is sung with no water at all.",
			"The seedlings beside me won't freeze. Don't call it kindness. Call it a protection racket.",
			"Dry as a sermon, and twice as long."
		],
		"thirsty": [
			"A drink, please. Poison works better hydrated.",
			"I'm parched and dangerous. Mostly parched.",
			"Water me or don't. I've made peace with both. I'll still sulk."
		],
		"scarred": [
			"Someone managed to scar me. I'm almost impressed. They're wilting now, of course.",
			"This scar is a souvenir. The other plant got a funeral.",
			"Scarred, and venomous about it."
		],
		"furious": [
			"Fury suits me. It brings out the purple.",
			"Three times disturbed. I'm writing names on my leaves.",
			"Tonight the bell rings early."
		]
	},
	"amp_lily": {
		"bud": [
			"Soundcheck. One, two. Is this soil on?",
			"I don't fight. I play. The plants beside me fight harder when I play.",
			"Every band starts as a bud in somebody's garage. Mine's a garden. Don't tell anyone."
		],
		"bloom": [
			"THE WALL OF SOUND IS OPEN. Neighbours, plus one power each, you're welcome.",
			"I don't swing. I amplify. Fight to this.",
			"Turn me up. No, further. NOW we're gardening. Sorry. Now we're at war."
		],
		"silenced": [
			"You touched my stage. The amp's dead tonight.",
			"Silence. My least favourite song.",
			"One ripple and the whole gig's cancelled. Every night is a lesson in stillness."
		]
	},
	"riot_poppy": {
		"bud": [
			"I'm a riot waiting for an excuse.",
			"Poppies don't fight. We start fights and stand at the back cheering.",
			"Wait till I bloom. Everyone beside me will be furious, and they'll love it."
		],
		"bloom": [
			"THE ENDLESS RIOT. Everybody beside me, get angry!",
			"I hand out Fury like flyers. Take one. Take three.",
			"Somebody's winning a scar tonight, and it's because of my song."
		],
		"silenced": [
			"They cut the power. Riot postponed.",
			"A ripple came through and the crowd went home.",
			"Silenced. I'm furious. That's ironic. I'll write a song about it."
		]
	},
	"hush_tulip": {
		"bud": [
			"Shh. I'm composing.",
			"My music is so quiet the thirst forgets to come.",
			"I'm the only flower who asks for nothing. Nothing. Not even water."
		],
		"bloom": [
			"The Black Veil is drawn. Neighbours drink less tonight. You can thank me silently.",
			"Quietest anthem in the garden. Hardest to play.",
			"Under the veil, even thirst holds its breath."
		],
		"silenced": [
			"You made noise. I make none, and now neither does my song.",
			"Silenced. Which, for me, sounds the same. But I'll know.",
			"The veil slipped. Touch less."
		]
	},
	"ballad_iris": {
		"bud": [
			"I only know slow songs. Very slow. Pull up a stone.",
			"One day I'll play a ballad so long the plants beside me grow just from listening.",
			"Shy? No. I'm pacing myself."
		],
		"bloom": [
			"The Slow Ballad. Every untouched plant beside me grows an extra night's worth. Keep your hands off the chorus.",
			"This one's for the plants nobody touched today.",
			"Lighters up. Or don't. Lighters are dangerous near ferns."
		],
		"silenced": [
			"You interrupted the ballad on the long note.",
			"Silenced mid-verse. The worst way to be silenced.",
			"Stillness is the song. You stopped it."
		]
	},
	"requiem_orchid": {
		"bud": [
			"I'm rehearsing for the end of the year.",
			"My song is for the Long Frost. It's waiting. So am I.",
			"Elegant, expensive, thirsty. Every requiem has a cost."
		],
		"bloom": [
			"The Last Requiem plays. The seedlings beside me will see spring.",
			"A funeral march that keeps everyone alive. The Skulled find it deeply confusing.",
			"I sing to the Frost. The Frost listens. Nobody knows why."
		],
		"silenced": [
			"A requiem, interrupted. That's bad luck in four countries.",
			"Silenced. The seedlings beside me are cold tonight. Remember that.",
			"You touched the conductor."
		]
	}
}

const WILD_RIDDLES = {
	"daisy": "It blooms where something ended.",
	"fern": "It turns when it is angriest.",
	"thistle": "It turns when no one is near.",
	"rose": "It turns after its third victory.",
	"moss": "It turns when it is hemmed in.",
	"nightshade": "It turns when it has nothing."
}

# When a flower breeds two plants. Tokens: {flower}, {a}, {b}, {hybrid}.
const CROSS_LINES = [
	"{flower} played all night. By morning {a} and {b} had something to show for it: a seed of {hybrid}.",
	"{a} and {b} fought, {flower} sang, and somehow there's a {hybrid} seed. Nobody's talking about it.",
	"A {hybrid} seed. {flower} would like it known this was purely musical.",
	"{a} swears it was only fighting {b}. The {hybrid} seed suggests otherwise. {flower} is keeping quiet.",
	"{flower} carried pollen between {a} and {b}, which in the Marrow Country is a crime with no name. Here's a {hybrid}.",
	"Born of a feud and an anthem: one seed of {hybrid}. Thank {flower}. Quietly.",
	"{a} and {b} are mortified. {flower} is smug. You have a {hybrid} seed.",
	"The Struggle made {a} and {b} rivals. {flower} made them family. The seed is called {hybrid}, and it already has a grudge.",
	"A {hybrid} seed fell between {a} and {b}. {flower} took a bow. Nobody clapped. Clapping is for weddings."
]

# Merge into NEIGHBOUR_EVENT_LINES[id]. New keys: encore, bloom, pollinate, wild, listen.
const NEIGHBOUR_EVENT_LINES_EXTRA = {
	"grimgor": {
		"encore": [
			"Twice in one day! Neighbour, you'll be challenged by the soil itself.",
			"Another go? You keep your hands in that patch like it owes you coins.",
			"Three gestures in one day. I respect a man who doesn't know when to stop. I don't respect what he's doing."
		],
		"bloom": [
			"Something's blooming over there. I've closed my eyes. I can still hear it.",
			"A flower, open, in daylight, in my lifetime.",
			"Is that a band? In your garden? Is it any good? Don't tell me. Tell me."
		],
		"pollinate": [
			"Your flower's been going between plants. Whispering. Matchmaking. I've never been so scandalised.",
			"A seed made by a song. My grandfather would have fought the song.",
			"Pollen on the breeze. Close the windows, the children are home."
		],
		"wild": [
			"It went WILD. No hands, no scars, just a strange night. That's the purest fight there is.",
			"Wild form! I'd keep that. I'd keep it in my beard.",
			"It turned the wrong way, and the wrong way is magnificent."
		],
		"listen": [
			"You're... listening to it. Leaning in. With your ear.",
			"What did it say? Was it about me? Plants never like me. I keep too many of them.",
			"I listen to my plants too. Through a tube. From behind a wall. With a helmet on."
		]
	},
	"vex": {
		"encore": [
			"A second gesture. The Order would make you kneel on gravel for that. I'd watch.",
			"Again? Your hands are meddling. Your hands are a sin with fingers.",
			"Three times today. Not even the novices are that restless, and they're mostly elbows."
		],
		"bloom": [
			"A bloom. The Order would burn the hymnal. I'd hum it.",
			"Open. In public. With music. Have you no shame? Don't answer. You don't.",
			"That flower plays better than our choir. Don't you dare tell the choir."
		],
		"pollinate": [
			"It made a seed out of two enemies and a song. That's either heresy or a wedding.",
			"Pollination. I'm writing that word down so I can never say it.",
			"Your flower meddles more than you do. Impressive. Disgraceful."
		],
		"wild": [
			"Wild. Unpruned. Unplanned. I hate it. Give me a cutting.",
			"That plant broke a rule nobody wrote down. The Order approves, in secret.",
			"It found its own way. I've spent forty years trying to do that."
		],
		"listen": [
			"You listen to them. I cut mine short before they can say anything.",
			"Whatever it told you, it's lying. Plants exaggerate. Mine say I'm gentle.",
			"Lean closer. No, closer. I want to see your face when it insults you."
		]
	}
}

# End card stamps.
const TOUCH_STAMPS = {
	"UNTOUCHED": "You never once used more than you had to. The Gods of Death have asked for your name, which is either an honour or a summons.",
	"HANDS OF STONE": "Your hands stayed at your sides for most of the year. Grimgor wept. Sister Vex said nothing, which from her is a medal.",
	"ASCETIC": "You abstained like a battle-nun on a fast. The Order would like a word. A whispered one.",
	"MEDDLER": "Your hands were in the soil every day, often twice. The whole lane saw. The Inquiry has sent a polite note."
}

# One per power of ten: 10, 100, ... 1,000,000,000 touches on the optional Perfect Plant.
const PERFECT_PLANT = [
	"Ten touches. It purred. Grimgor had to sit on the woodpile.",
	"A hundred touches. Sister Vex says she's praying for you. With her eyes open. Facing your fence.",
	"A thousand touches. The pot is warm. The street is warmer, with outrage.",
	"Ten thousand touches. Grimgor has put up a sign facing your garden: SHAME. Then a second sign: HOW.",
	"A hundred thousand touches. The Gardening Inquiry has convened, attended, and left in tears.",
	"A million touches. The Order of the Notched Blade has added a new sin to the list. It is your name.",
	"Ten million touches. The Gods of Death came to look at it. One of them wants to touch it too. It is a scandal in the afterlife.",
	"A hundred million touches. The Long Frost tried to fall on it and apologised.",
	"A billion touches. It has never fought. It has never scarred. It has never changed. Grimgor has started visiting it on Sundays."
]

const PERFECT_PLAQUE = "This pot was touched a billion times and asked for more. It never fought, never bled, never turned. It is perfect. It does nothing."
