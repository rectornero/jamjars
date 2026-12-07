extends RefCounted
## Crew Shift: every number and word in one place. Rules live in rules.gd, screens in main.gd.

const ROOMS := ["bridge", "galley", "bunks", "hold", "engine", "pumphouse"]
const WORK_ROOMS := ["bridge", "galley", "hold", "engine", "pumphouse"]
const CAP := 2  # crew per work room; the bunks hold everyone

const ROOM := {
	"bridge": {"name": "Bridge", "job": "watch", "verb": "Watch", "tex": "bridge"},
	"galley": {"name": "Galley", "job": "cook", "verb": "Cook", "tex": "galley"},
	"bunks": {"name": "Bunks", "job": "rest", "verb": "Rest", "tex": ""},
	"hold": {"name": "Hold", "job": "stow", "verb": "Stow", "tex": "hold"},
	"engine": {"name": "Engine room", "job": "hush", "verb": "Hush", "tex": "engine"},
	"pumphouse": {"name": "Pumphouse", "job": "pump", "verb": "Pump", "tex": "pumphouse"},
}

## Which rooms share a wall. Noise travels one room.
const ADJ := {
	"bridge": ["galley", "bunks", "hold"],
	"galley": ["bridge", "bunks", "engine"],
	"bunks": ["bridge", "galley", "hold"],
	"hold": ["bridge", "bunks", "pumphouse"],
	"engine": ["galley", "pumphouse"],
	"pumphouse": ["hold", "engine"],
}

const JOB_WORD := {"watch": "keep watch", "cook": "cook breakfast", "stow": "stow cargo", "hush": "keep the Leech asleep", "pump": "pump the leak"}

## Base output per job; anything not listed is 1 ("everyone can lend a hand").
const CREW_ORDER := ["nero", "laura", "mara", "charlotte", "aria", "zephir", "matilda", "nadir", "wilhelm", "martin"]
const CREW := {
	"nero": {"name": "Nero", "role": "Captain, lazy lookout", "skills": {"watch": 1},
		"quirks": ["Naps on watch (0) unless someone wakes him: Matilda or Laura beside him, or noise next door. Awake, he's the best lookout aboard (3)."]},
	"laura": {"name": "Laura", "role": "Ledger keeper", "skills": {"stow": 3},
		"quirks": ["Counts everything: rounds her room's total up to an even number.", "Beside Nero she logs his naps instead (-1). Beside Nadir, he moves the crates she just counted (-2)."]},
	"mara": {"name": "Mara", "role": "Brawler, fixes things by kicking them", "skills": {"pump": 2, "cook": 2},
		"quirks": ["In the Pumphouse she kicks the leak (+2). It's loud.", "Cooks loud too: pans in the Galley make noise.", "Same room as Nadir: they squabble (-1 each, loud). Next door: they cheer each other on (+1 each)."]},
	"charlotte": {"name": "Charlotte", "role": "Flame mage, one match short", "skills": {"cook": 3, "hush": 2},
		"quirks": ["Sleeps through anything: noise never spoils her rest.", "The Leech can't drain her; in the Engine room it copies her and dozes off, noise or not.", "Alone in a room she nods off (-1)."]},
	"aria": {"name": "Aria", "role": "Hall clerk, double shifts", "skills": {"watch": 2},
		"quirks": ["Her lantern: +1 to everyone sharing her room.", "Works double shifts: never tired."]},
	"zephir": {"name": "Zephir", "role": "Tide mage, rewinds a minute", "skills": {"pump": 3},
		"quirks": ["Rewind: the first job one short in his room or next door gets +1."]},
	"matilda": {"name": "Matilda", "role": "Keyholder, seven years in the Empire", "skills": {"watch": 2, "stow": 2},
		"quirks": ["Empire discipline: nobody in her room works tired.", "Keeps Nero awake on the Bridge."]},
	"nadir": {"name": "Nadir", "role": "Mara's family, quiet reader", "skills": {"hush": 2, "watch": 2},
		"quirks": ["Reads to the Leech (Hush 2).", "Squabbles with Mara in the same room; cheers her from next door."]},
	"wilhelm": {"name": "Wilhelm", "role": "Old mercenary, twenty years of night watches", "skills": {"watch": 3, "stow": 2},
		"quirks": ["Sleeps with one eye open: noise in the Bunks never makes him tired.", "Can't stand a fuss: if noise reaches the room he works in, he grumbles (-1)."]},
	"martin": {"name": "Martin", "role": "Ship's priest, very calm voice", "skills": {"hush": 2, "cook": 2},
		"quirks": ["Calm voice: noise that starts in his room stays there.", "Hums Nero to sleep: beside Martin, Nero naps whatever happens (0)."]},
}

## The Week to Sonnet: seven nights. needs per work room, plus an optional twist.
const NIGHTS := [
	{"title": "Casting off", "needs": {"bridge": 2, "galley": 2, "hold": 0, "engine": 0, "pumphouse": 2}, "twist": "",
		"intro": "Laura: First night out of the Reach. Three jobs, eight of us. Nobody panic. Logged, of course."},
	{"title": "Cargo from the Reach", "needs": {"bridge": 1, "galley": 2, "hold": 3, "engine": 1, "pumphouse": 2}, "twist": "",
		"intro": "Laura: Forty-one crates came aboard. Forty-one! I'll need to make it forty."},
	{"title": "The Leech stirs", "needs": {"bridge": 1, "galley": 2, "hold": 1, "engine": 3, "pumphouse": 3}, "twist": "",
		"intro": "Nadir: The thing in the engine room is snoring unevenly. That's never good."},
	{"title": "Squall", "needs": {"bridge": 3, "galley": 1, "hold": 3, "engine": 2, "pumphouse": 3}, "twist": "thunder",
		"intro": "Matilda: Weather. The thunder will rattle the Bridge and everything next to it."},
	{"title": "Barley run", "needs": {"bridge": 3, "galley": 4, "hold": 2, "engine": 1, "pumphouse": 3}, "twist": "",
		"intro": "Mara: We're out of barley bread. Someone bakes tonight or I start eating the ropes."},
	{"title": "A stowaway", "needs": {"bridge": 3, "galley": 2, "hold": 3, "engine": 2, "pumphouse": 3}, "twist": "cat",
		"intro": "Aria: There's a black cat in the Hold. It looks like it owns the ship."},
	{"title": "Sonnet in sight", "needs": {"bridge": 4, "galley": 3, "hold": 3, "engine": 3, "pumphouse": 3}, "twist": "",
		"intro": "Nero: Wake me when we're there. ...Fine. Wake me now."},
]

const TWISTS := {
	"thunder": {"name": "Thunder", "text": "The Bridge is noisy all night (noise reaches the Galley, Bunks and Hold)."},
	"cat": {"name": "Stowaway cat", "text": "The cat sits in the Hold: whoever is there gets +1, and Laura counts it twice."},
	"fog": {"name": "Fog", "text": "Nobody can see a thing: the Bridge needs 1 more, but nothing is heard either (no noise on the Bridge)."},
	"calm_sea": {"name": "Calm sea", "text": "The leak sulks: Pumphouse needs 1 less."},
	"souvenirs": {"name": "Souvenirs", "text": "Everyone bought things in Sonnet. The Hold needs 2 more, but Laura there counts double fun (+1)."},
	"band": {"name": "Band practice", "text": "Someone brought a drum from Sonnet. The Galley is noisy all night."},
	"meteor": {"name": "Meteor shower", "text": "Too pretty to miss: everyone on the Bridge does 1 more, and nobody naps there."},
}

## The Week Home: back from Sonnet with ten crew and new trouble.
const NIGHTS_HOME := [
	{"title": "Leaving Sonnet", "needs": {"bridge": 2, "galley": 2, "hold": 2, "engine": 1, "pumphouse": 2}, "twist": "souvenirs",
		"intro": "Laura: Wilhelm and Martin are coming home with us. Ten crew. I've redrawn the whole ledger."},
	{"title": "Band practice", "needs": {"bridge": 2, "galley": 2, "hold": 2, "engine": 2, "pumphouse": 3}, "twist": "band",
		"intro": "Mara: Who bought a drum. WHO bought a drum."},
	{"title": "Fog bank", "needs": {"bridge": 3, "galley": 2, "hold": 2, "engine": 2, "pumphouse": 3}, "twist": "fog",
		"intro": "Wilhelm: Fog. Can't see, can't hear. My favourite kind of watch."},
	{"title": "The Leech is hungry", "needs": {"bridge": 2, "galley": 3, "hold": 2, "engine": 4, "pumphouse": 2}, "twist": "",
		"intro": "Nadir: The Leech ate a whole crate of Sonnet sweets. It's very awake and very sticky."},
	{"title": "Meteor shower", "needs": {"bridge": 4, "galley": 2, "hold": 3, "engine": 2, "pumphouse": 3}, "twist": "meteor",
		"intro": "Aria: Everyone come and see! ...But also someone has to steer."},
	{"title": "Calm sea", "needs": {"bridge": 3, "galley": 3, "hold": 3, "engine": 3, "pumphouse": 3}, "twist": "calm_sea",
		"intro": "Martin: A calm night. Let's not waste it on arguing. (He looks at Mara and Nadir.)"},
	{"title": "Home port", "needs": {"bridge": 4, "galley": 3, "hold": 3, "engine": 3, "pumphouse": 4}, "twist": "",
		"intro": "Nero: Last night out. Make it a good one, I want to sleep in tomorrow."},
]

const WISHES_HOME := [
	{"crew": "martin", "room": "galley", "ask": "Martin: May I cook tonight? A quiet soup, for a loud crew.", "thanks": "Martin's soup is so calm that two people fall asleep in it. Metaphorically."},
	{"crew": "mara", "room": "bunks", "ask": "Mara: If someone's drumming tonight, it isn't me. Put me in the Bunks.", "thanks": "Mara slept. Mara is never letting anyone forget she slept."},
	{"crew": "wilhelm", "room": "bridge", "ask": "Wilhelm: Fog watch is mine. Twenty years, never missed one.", "thanks": "Wilhelm watched the fog all night. He says it watched back. He won."},
	{"crew": "charlotte", "room": "engine", "ask": "Charlotte: The Leech and I have an understanding. Engine room, please.", "thanks": "Charlotte and the Leech nap side by side. The engine purrs."},
	{"crew": "aria", "room": "bridge", "ask": "Aria: I want to see the meteors! Bridge, please, please.", "thanks": "Aria counted forty-one meteors. Laura insists it was forty."},
	{"crew": "nadir", "room": "galley", "ask": "Nadir: I'd like to cook beside someone who doesn't argue. Galley.", "thanks": "Nadir cooked in peace. He wrote a whole chapter about it."},
	{"crew": "nero", "room": "bunks", "ask": "Nero: Last night of the trip. Captain's privilege: the comfiest bunk.", "thanks": "Nero claims the comfiest bunk. He arrives home rested, for once."},
]

const VERDICTS := [
	[20, "SMOOTH SAILING", "Laura: Every job done, nearly every night. I'm framing this page."],
	[14, "LOGGED, OF COURSE", "Laura: A few leftovers, all written down. That's what the ledger is for."],
	[0, "WE GOT THERE", "Nero: We're in Sonnet. Nobody sank. I call that a win and a nap."],
]

## Morning lines when every job is done, picked by night number.
const MORNING_GOOD := [
	"Aria: Everyone's still speaking to each other. That's a record.",
	"Mara: Leak's beaten. Kicked it into next week.",
	"Laura: All boxes ticked. I added a box so I could tick it.",
	"Charlotte: Did something happen? I slept great.",
	"Zephir: I only rewound twice. Personal best.",
	"Matilda: Acceptable. Very acceptable.",
	"Nero: See? I told you I'd be awake for the important part.",
]
const MORNING_SHORT := [
	"Laura: Something's left over. It goes on tomorrow's page.",
	"Nadir: Not every night is a good chapter.",
	"Mara: Tomorrow I kick harder.",
]

const CHIT_PER_STAR := 3
const CHIT_BASE := 2
const PULL_COST := 10

## Other ways a line can come out (the first version lives in rules.gd). Picked by night number.
const VARIANTS := {
	"nero_nap": ["Nero 'checks the horizon' with both eyes closed. Thorough.", "Nero builds a pillow out of the star chart. The stars will have to wait."],
	"laura_logs_nero": ["Laura opens a new column: 'Captain, horizontal'. It fills up fast.", "Laura times Nero's naps to the second. Her own job waits."],
	"laura_nadir": ["Nadir stacks the crates by colour. Laura had them by number. Silence.", "Nadir 'helps' Laura by moving the counted crates into the uncounted pile."],
	"mara_kick": ["Mara kicks the pipe. The leak decides it has somewhere else to be. (Loud.)", "Mara gives the leak one warning. Then the boot. (Loud.)"],
	"squabble": ["Mara and Nadir discover, again, that they disagree about everything. (Loud.)", "Nadir quotes a book at Mara. Mara quotes a boot at Nadir. (Loud.)"],
	"charlotte_alone": ["Charlotte rests her chin on her hand. Her hand rests on the table. Everything rests.", "Nobody's watching, so Charlotte practises her nap. It's very good."],
	"leech_copies": ["The Leech wakes, sees Charlotte asleep without a care, and decides she has the right idea.", "The Leech starts to stir. Charlotte snores once. The Leech, outclassed, lies back down."],
	"laura_round": [],
	"charlotte_sleeps": ["Charlotte, through all the noise: 'Mm. Five more minutes.'", "Something crashes. Charlotte rolls over. Champion."],
	"aria_lantern": [],
	"cat_hold": ["The cat sits on the most important crate. Everyone works around it, carefully, faster."],
}

## The Ship's Notebook: every clash and click you've seen at least once (a collection, nothing more).
const NOTEBOOK := [
	["nero_nap", "Asleep on watch", "Nero alone on the Bridge"],
	["nero_awake", "Rudely awake", "Nero on the Bridge with Matilda, Laura or noise next door"],
	["laura_logs_nero", "The nap column", "Laura in the same room as Nero"],
	["laura_nadir", "Recount", "Laura in the same room as Nadir"],
	["laura_round", "Round numbers", "Laura's room ends on an odd number"],
	["laura_cat", "Counting the cat", "Laura in the Hold on the stowaway night"],
	["mara_kick", "The boot", "Mara in the Pumphouse"],
	["mara_pans", "Every pan at once", "Mara in the Galley"],
	["squabble", "Family meeting", "Mara and Nadir in one room"],
	["cheer", "Through the wall", "Mara and Nadir in rooms side by side"],
	["charlotte_alone", "One second", "Charlotte alone in a room"],
	["charlotte_sleeps", "Sleeps through it", "Charlotte in noisy Bunks"],
	["leech_copies", "Outclassed", "Noise reaches the Engine room while Charlotte is there"],
	["leech_wakes", "It's awake", "Noise reaches the Engine room without Charlotte"],
	["aria_lantern", "Lantern light", "Aria shares a room"],
	["zephir_rewind", "Second try", "Zephir next to a job one short"],
	["matilda_yawn", "The look", "Someone tired works in Matilda's room"],
	["bunks_noise", "Bad night", "Noise reaches the Bunks"],
	["inspection", "Inspected", "Order a Captain's inspection"],
	["wilhelm_grumble", "Back in my day", "Noise reaches Wilhelm's room"],
	["martin_hum", "A lullaby", "Nero beside Martin"],
	["martin_calm", "Indoor voices", "Noise starts in Martin's room"],
	["story_hour", "Story hour", "Order story hour with Nadir in the Bunks"],
	["meteor_bridge", "Look up", "Crew on the Bridge on the meteor night"],
	["souvenir_laura", "Forty-one souvenirs", "Laura in the Hold on the souvenir night"],
	["sing_along", "Badly, loudly, happily", "Order a Galley sing-along with someone in the Galley"],
	["wish", "Asked nicely", "Grant a crew member's wish"],
]

## One crew wish per night of the week: put them where they ask (or let them rest) for +3 Shift Chits.
const WISHES := [
	{"crew": "laura", "room": "hold", "ask": "Laura: I'd like the Hold tonight. I've been counting its crates in my sleep anyway.", "thanks": "Laura got the Hold. She's happier than anyone has ever been in a Hold."},
	{"crew": "nero", "room": "bunks", "ask": "Nero: Hear me out. What if the captain slept in an actual bed, for once?", "thanks": "Nero sleeps in a real bunk. He describes it at breakfast like a holiday."},
	{"crew": "nadir", "room": "engine", "ask": "Nadir: Let me sit with the Leech. I've got a new book to read to it.", "thanks": "Nadir reads to the Leech. It's a book about tides. They both enjoy it."},
	{"crew": "charlotte", "room": "bunks", "ask": "Charlotte: Can I take the Bunks tonight? I'll sleep through the storm, I promise.", "thanks": "Charlotte slept through the whole squall. She asks if there was weather."},
	{"crew": "mara", "room": "galley", "ask": "Mara: I'm baking. Don't argue. Galley, me, tonight.", "thanks": "Mara bakes. The bread is loud somehow, but excellent."},
	{"crew": "aria", "room": "hold", "ask": "Aria: Put me in the Hold? I want to make friends with the cat.", "thanks": "Aria and the cat are friends now. The cat has decided this was its idea."},
	{"crew": "zephir", "room": "bridge", "ask": "Zephir: I want to see Sonnet the first time it shows up. The Bridge, please.", "thanks": "Zephir sees Sonnet first. He rewinds the moment twice to see it again."},
]

## Free Shift picks a wish from this pool instead.
const FREE_WISHES := [
	{"crew": "matilda", "room": "bridge", "ask": "Matilda: Bridge. Someone has to keep an eye on the captain.", "thanks": "Matilda watched the captain all night. The captain did not enjoy it."},
	{"crew": "laura", "room": "galley", "ask": "Laura: I want to try cooking. With a recipe. A precise one.", "thanks": "Laura cooked by the gram. It's the tidiest breakfast in the Great Space Ocean."},
	{"crew": "mara", "room": "pumphouse", "ask": "Mara: The leak's been looking at me funny. Pumphouse.", "thanks": "Mara and the leak had words. Mara won."},
	{"crew": "aria", "room": "bunks", "ask": "Aria: I never tire, but I'd still like a pillow. Just one night.", "thanks": "Aria took a night off. She still woke up first."},
	{"crew": "nero", "room": "bridge", "ask": "Nero: Give me the Bridge. I'll be totally awake. Totally.", "thanks": "Nero had the Bridge, as he asked. Results may vary."},
	{"crew": "charlotte", "room": "galley", "ask": "Charlotte: Let me light the stove. I have one match left and a good feeling.", "thanks": "Charlotte lit the stove with her last match. Breakfast is warm and slightly smoky."},
	{"crew": "zephir", "room": "pumphouse", "ask": "Zephir: Water's my thing. Let me have the Pumphouse.", "thanks": "Zephir and the water get along fine tonight."},
	{"crew": "nadir", "room": "hold", "ask": "Nadir: The Hold, please. The crates need organising. Properly.", "thanks": "Nadir organised the Hold. Laura will have opinions in the morning."},
]

## Captain's orders: each night offers two (by night number). Pick one or none; each helps and costs.
const ORDERS := {
	"lights_out": {"name": "Lights out", "text": "Noise stays in its own room tonight. The Bridge needs 1 more (it's dark)."},
	"hot_barley": {"name": "Hot barley for all", "text": "Nobody works tired tonight. The Galley needs 1 more (someone has to brew it)."},
	"batten": {"name": "Batten the hatches", "text": "The Pumphouse needs 1 less. The Hold needs 1 more (everything gets tied down)."},
	"pillow_fort": {"name": "Pillow fort", "text": "The Bunks stay quiet, whatever happens. The Bridge needs 1 more (fewer people on watch)."},
	"sing_along": {"name": "Galley sing-along", "text": "Everyone in the Galley does 1 more. The Galley is loud."},
	"inspection": {"name": "Captain's inspection", "text": "Nero is wide awake wherever he works (3 at anything, before the Leech's drain). The Hold needs 1 more (tidy it for him)."},
	"story_hour": {"name": "Story hour", "text": "Nadir reads in the Bunks: everyone resting there wakes fresh, noise or not. Nadir can't work tonight."},
	"double_watch": {"name": "Double watch", "text": "Two on the Bridge each do 1 more. The Engine room needs 1 more (nobody checks on the Leech)."},
}
const ORDER_IDS := ["lights_out", "hot_barley", "batten", "pillow_fort", "sing_along", "inspection", "story_hour", "double_watch"]
