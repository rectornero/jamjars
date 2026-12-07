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
const CREW_ORDER := ["nero", "laura", "mara", "charlotte", "aria", "zephir", "matilda", "nadir"]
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
	{"title": "Barley run", "needs": {"bridge": 2, "galley": 4, "hold": 2, "engine": 1, "pumphouse": 3}, "twist": "",
		"intro": "Mara: We're out of barley bread. Someone bakes tonight or I start eating the ropes."},
	{"title": "A stowaway", "needs": {"bridge": 2, "galley": 2, "hold": 3, "engine": 2, "pumphouse": 3}, "twist": "cat",
		"intro": "Aria: There's a black cat in the Hold. It looks like it owns the ship."},
	{"title": "Sonnet in sight", "needs": {"bridge": 3, "galley": 3, "hold": 3, "engine": 3, "pumphouse": 3}, "twist": "",
		"intro": "Nero: Wake me when we're there. ...Fine. Wake me now."},
]

const TWISTS := {
	"thunder": {"name": "Thunder", "text": "The Bridge is noisy all night (noise reaches the Galley, Bunks and Hold)."},
	"cat": {"name": "Stowaway cat", "text": "The cat sits in the Hold: whoever is there gets +1, and Laura counts it twice."},
	"fog": {"name": "Fog", "text": "Nobody can see a thing: the Bridge needs 1 more, but nothing is heard either (no noise on the Bridge)."},
	"calm_sea": {"name": "Calm sea", "text": "The leak sulks: Pumphouse needs 1 less."},
}

const VERDICTS := [
	[19, "SMOOTH SAILING", "Laura: Every job done, nearly every night. I'm framing this page."],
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
