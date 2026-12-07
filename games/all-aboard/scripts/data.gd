extends RefCounted
## Contrary Quest: All Aboard. Every number and word the rules read lives here.

const MESS_MAX := 25
const SHORE_FAVOURS := [0, 200, 150, 550]   # Shore leave: extra start favours on later maps
const START_FAVOURS := 150
const WAVE_GROWTH := 0.11     # creatures shine this much more each wave
const WAVE_BONUS := [15, 3]   # favours for settling a wave: base + per wave
const PLAY_TOP := 64.0
const PLAY_BOTTOM := 622.0
const PATH_CLEAR := 40.0      # crew can't stand closer than this to the route
const CREW_CLEAR := 50.0      # or this close to each other

# Crew. Arrays are per level (1, 2, 3). Every one of them is unique, so each is hired once.
const CREW_ORDER := ["nero", "laura", "charlotte", "zephir", "aria", "lucene", "mara"]
const CREW := {
	"nero": {"name": "Nero", "role": "Sits down with it", "cost": 60, "up": [50, 85],
		"range": [125.0, 140.0, 155.0], "period": [2.4, 2.0, 1.7], "calm": [30.0, 44.0, 62.0], "stop": 0.9,
		"blurb": "Slow. Sits down next to one creature and asks what it actually wanted. The longer he naps between visitors, the deeper the talk (up to double).",
		"lines": ["Sit down. What did you actually want?", "Same, honestly.", "No rush. I'm not going anywhere.", "Long day? Long day."],
		"up_lines": ["Fine. I'll sit up a bit.", "Okay, I'm actually trying. Don't tell anyone."]},
	"laura": {"name": "Laura", "role": "Rounds the shine down", "cost": 50, "up": [45, 70],
		"range": [135.0, 150.0, 165.0], "period": [1.3, 1.1, 0.9], "cap": [14.0, 22.0, 34.0],
		"blurb": "Cannot stand an uncomfortable number. Rounds a creature's shine down to the next tidy one (50, 25, 20, 10, 5, 0), up to a cap. Ignores armour.",
		"lines": ["There. That's better.", "Forty-seven? No.", "Round numbers only, please.", "I've noted it."],
		"up_lines": ["Upgraded. Logged, of course.", "Everything to the nearest fifty now."]},
	"charlotte": {"name": "Charlotte", "role": "Casts from nothing", "cost": 70, "up": [60, 90],
		"range": [110.0, 122.0, 136.0], "dps": [15.0, 23.0, 33.0],
		"blurb": "Her giant match never needs recharging, because recharging is boring. A steady flame on the leader. The Leech can't drain her. With Lucene close, half again as strong.",
		"lines": ["I'm not trying. It just works.", "Don't look at me like that.", "...Lucene, are you watching?", "Hmph."],
		"up_lines": ["It's not like I wanted to help more.", "...Fine. Full flame. Happy?"]},
	"zephir": {"name": "Zephir", "role": "Rewinds it a little", "cost": 65, "up": [55, 85],
		"range": [130.0, 140.0, 152.0], "period": [3.0, 2.6, 2.2], "rewind": [90.0, 120.0, 150.0], "calm": [6.0, 10.0, 14.0],
		"blurb": "Never prepares a spell; rewinds to before things went wrong. Sends a creature back along the route. Twice each at most. Goats refuse.",
		"lines": ["Again. From the top.", "That didn't happen.", "I'll allow one more try.", "Time is a suggestion."],
		"up_lines": ["One more rewind. Just for you.", "Time owes me a favour now."]},
	"aria": {"name": "Aria", "role": "Gives the pitch", "cost": 55, "up": [50, 75],
		"range": [105.0, 120.0, 135.0], "slow": [0.4, 0.5, 0.6], "aura": [4.0, 6.0, 9.0],
		"blurb": "Everyone stops to listen to Aria. Slows every creature near her heart lantern and softens them a little. Moths can't resist the lantern.",
		"lines": ["Welcome aboard! No, really!", "Have you heard about the Contrary?", "Limited offer: a home. Forever.", "Smile! You're nearly there."],
		"up_lines": ["New offer: twice the welcome!", "Everyone's welcome. Everyone!"]},
	"lucene": {"name": "Lucene", "role": "Takes the notes", "cost": 45, "up": [40, 60],
		"range": [120.0, 128.0, 136.0], "period": [0.9, 0.8, 0.7], "calm": [7.0, 10.0, 14.0], "buff": [0.2, 0.3, 0.4], "buff_range": 150.0,
		"blurb": "The diligent one. Small, quick spells, and everyone standing near her works faster. Charlotte most of all.",
		"lines": ["I wrote it down for you.", "Charlotte, your sleeve's on fire.", "Diligence is a kind of magic.", "Page forty, paragraph two."],
		"up_lines": ["I've started a second notebook.", "Appendix added. You're welcome."]},
	"mara": {"name": "Mara", "role": "Stomps the ground", "cost": 60, "up": [55, 80],
		"range": [95.0, 105.0, 118.0], "period": [2.8, 2.5, 2.2], "calm": [10.0, 15.0, 22.0],
		"blurb": "Very keen. Brings the hammer down next to the route: every creature close by loses a little shine and stops for a moment, startled. Best where the route bends.",
		"lines": ["Me! Me! Pick me!", "Do it again!", "I hit the ground. The ground was in the way.", "Did you see that?!"],
		"up_lines": ["Bigger stomp! Watch this!", "I'm ACTUALLY trying now!"]},
}
# Crew talk on the "map is quiet" card between maps (index = map just finished). {n} = guests so far.
const MAP_TALKS := [
	[["laura", "{n} guests so far. Logged, of course."], ["nero", "Can we nap before the next one?"], ["charlotte", "You napped the whole time."]],
	[["aria", "The ship's getting full! I love it!"], ["zephir", "The Pumphouse next. I could rewind us past it. I won't."], ["lucene", "I've packed extra notebooks. Just in case."]],
	[["charlotte", "Water. My least favourite element."], ["lucene", "Your flame did fine, Charlotte. Half fine."], ["nero", "The Hollow's next. Something big is sleeping down there."], ["mara", "Can I hit it? Can I? Gently?"]],
]
# The last coax picks a habit (names per crew): reach = +20% range, pace = +25% speed.
const HABIT_REACH := 1.2
const HABIT_PACE := 1.25
const HABITS := {
	"nero": {"reach": "Pulls up a chair", "pace": "Shorter naps"},
	"laura": {"reach": "Reading glasses", "pace": "Quick sums"},
	"charlotte": {"reach": "Bigger match", "pace": "Hotter match"},
	"zephir": {"reach": "Long memory", "pace": "Quick rewind"},
	"aria": {"reach": "Brighter lantern", "pace": "Faster pitch"},
	"lucene": {"reach": "Louder reading", "pace": "Shorthand"},
	"mara": {"reach": "Running jump", "pace": "Again! Again!"},
}
# Finds on the road between maps (canon Weary Reach items). Pick one.
const FINDS := [
	{"id": "jam", "name": "A Jar of Moonberry Jam", "what": "+60 Favours. Everyone is in a better mood."},
	{"id": "pearl", "name": "A Moss Pearl", "what": "Clears 5 Mess. Laura polishes the doorframe with it."},
	{"id": "oil", "name": "A Tin of Lamp Oil", "what": "Hedda's. Brighter lamps: shining creatures walk 12% slower on the next map."},
]
const LEVEL_NAMES := ["Lazy", "Mildly bothered", "Actually trying"]

# Fauna of the Weary Reach under the Creep's gold shine.
const FAUNA := {
	"slime": {"name": "Moss Slime", "shine": 40.0, "speed": 40.0, "favours": 3, "h": 46.0,
		"trait": "Weary: sits down every few steps."},
	"moth": {"name": "Lantern Moth", "shine": 26.0, "speed": 78.0, "favours": 2, "h": 50.0,
		"trait": "Quick. Can't resist Aria's lantern."},
	"armadillo": {"name": "Coin Armadillo", "shine": 70.0, "speed": 44.0, "favours": 5, "h": 44.0,
		"trait": "Armoured: half calm from everyone but Laura."},
	"eel": {"name": "Star Eel", "shine": 44.0, "speed": 96.0, "favours": 3, "h": 44.0,
		"trait": "Very quick."},
	"goat": {"name": "Star-Goat", "shine": 140.0, "speed": 34.0, "favours": 7, "h": 62.0,
		"trait": "Sturdy, and stubborn: refuses Zephir's rewind."},
	"jelly": {"name": "Gilt Jelly", "shine": 62.0, "speed": 46.0, "favours": 4, "h": 52.0,
		"trait": "Glows back: regains shine when nobody is talking to it."},
	"drip": {"name": "Tap Drip", "shine": 30.0, "speed": 62.0, "favours": 2, "h": 46.0,
		"trait": "Damp: Charlotte's flame only half works on it. Comes in puddles."},
	"leech": {"name": "The Stamina Leech", "shine": 3000.0, "speed": 20.0, "favours": 0, "h": 104.0, "boss": true,
		"trait": "Drains every crew member near it to half speed. Except Charlotte, who has nothing to drink."},
}

# Four maps of the Weary Reach (canon names). Paths run from the right edge to the Contrary.
# A wave is a list of groups: [kind, count, gap seconds, delay seconds].
const MAPS := [
	{"name": "The Landing", "bg": "res://assets/maps/landing_s0.jpg", "music": "res://assets/music/music_explore.ogg",
		"path": [Vector2(1310, 470), Vector2(1000, 470), Vector2(1000, 330), Vector2(720, 330), Vector2(720, 540),
			Vector2(430, 540), Vector2(430, 390), Vector2(250, 390), Vector2(160, 330)],
		"end": "ramp",
		"waves": [
			[["slime", 6, 1.7, 0.0]],
			[["slime", 5, 1.6, 0.0], ["moth", 6, 1.0, 5.0]],
			[["eel", 6, 1.2, 0.0], ["slime", 5, 1.4, 4.0]],
			[["armadillo", 4, 2.2, 0.0], ["moth", 8, 0.8, 3.0], ["slime", 4, 1.2, 9.0]],
		]},
	{"name": "The Mossway", "bg": "res://assets/maps/mossway_s0.jpg", "music": "res://assets/music/music_explore.ogg",
		"path": [Vector2(1310, 590), Vector2(900, 590), Vector2(900, 440), Vector2(1130, 440), Vector2(1130, 290),
			Vector2(640, 290), Vector2(640, 560), Vector2(330, 560), Vector2(330, 380), Vector2(-30, 380)],
		"end": "edge",
		"waves": [
			[["jelly", 6, 1.6, 0.0], ["eel", 6, 1.0, 4.0]],
			[["goat", 3, 3.2, 0.0], ["slime", 8, 1.1, 2.0]],
			[["armadillo", 6, 1.8, 0.0], ["jelly", 5, 1.6, 4.0], ["moth", 10, 0.7, 8.0]],
			[["goat", 5, 2.6, 0.0], ["eel", 10, 0.7, 3.0], ["armadillo", 4, 2.0, 10.0]],
		]},
	{"name": "The Pumphouse", "bg": "res://assets/maps/pumphouse_s1.jpg", "music": "res://assets/music/music_explore.ogg",
		"path": [Vector2(1310, 270), Vector2(1020, 270), Vector2(1020, 470), Vector2(680, 470), Vector2(680, 250),
			Vector2(500, 250), Vector2(500, 375), Vector2(-30, 375)],
		"end": "edge",
		"waves": [
			[["drip", 10, 0.8, 0.0], ["slime", 6, 1.4, 4.0]],
			[["drip", 8, 0.7, 0.0], ["jelly", 6, 1.6, 3.0], ["goat", 3, 3.0, 8.0]],
			[["eel", 10, 0.7, 0.0], ["drip", 12, 0.6, 4.0], ["armadillo", 5, 1.8, 8.0]],
		]},
	{"name": "The Drained Hollow", "bg": "res://assets/maps/hollow_s0.jpg", "music": "res://assets/music/music_explore.ogg",
		"path": [Vector2(1310, 420), Vector2(960, 420), Vector2(960, 600), Vector2(600, 600), Vector2(600, 300),
			Vector2(250, 300), Vector2(250, 520), Vector2(-30, 520)],
		"end": "edge",
		"waves": [
			[["jelly", 8, 1.3, 0.0], ["armadillo", 6, 1.7, 3.0], ["moth", 10, 0.6, 9.0]],
			[["goat", 6, 2.2, 0.0], ["eel", 12, 0.6, 2.0], ["slime", 10, 0.9, 6.0]],
			[["leech", 1, 1.0, 1.0], ["slime", 8, 1.6, 6.0], ["moth", 8, 1.2, 14.0], ["jelly", 6, 2.0, 22.0]],
		]},
]

const DIFFICULTY := {"calm": {"name": "Calm Seas", "shine": 0.75}, "standard": {"name": "Standard Shift", "shine": 1.0},
	"double": {"name": "Double Shift", "shine": 1.2}}

const VERDICTS := [
	[1.0, "ALL ABOARD", "Every single one of them moved in."],
	[0.9, "FULL HOUSE", "Nearly everyone found a cabin."],
	[0.6, "ROOM TO SPARE", "A good crowd, and a few who weren't ready."],
	[0.0, "DOORS CLOSED", "Laura shut the doors. Nobody got hurt. The ship just couldn't take more."],
]

const BARGE_LINES := ["Mind the paint!", "Someone just ate the map.", "That one's still shining. It went for the pantry.",
	"Laura is writing this down.", "The cat is unimpressed."]
const WAVE_LINES := ["Here they come. Look busy.", "The cat says this way.", "More guests. Lovely.", "Nobody panic. Especially not me."]
