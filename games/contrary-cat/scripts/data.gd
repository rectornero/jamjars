extends RefCounted
## Contrary Cat: tables. The house, Ines's day, the cat's Wants, how the house learns, Ines's notes.

const W := 22
const H := 13
const DAY_TURNS := 64          # 08:00 to 24:00, fifteen minutes a turn (turns, never the real clock)
const EVENING := 40            # from 18:00 the rooms without a lamp on are dark
const DAYS := 14
const WEEK_LEN := 7            # two weeks; a verdict after each

# Legend: # wall  . floor  = doorway  d bedroom door  C counter  k tap (on the counter)  F fridge
# T table  u shadow (under things)  S sofa  W window sill  L laptop desk  c Ines's chair  P pillow
# B bed  X laundry corner  b box  K cat bed (the one she bought)  E bowl  o lamp  H bookshelf
# R rug  Z front door  p the spiky houseplant
const MAP := [
	"######################",
	"#FCkCCo#WWW......HH.p#",
	"#......#.............#",
	"#......=....SSSS.....#",
	"#..TT..#....uuuu..b..#",
	"#..uu..#.............#",
	"##d#####.....RRRK.E.o#",
	"#......#####=####=####",
	"#.PPB..#.LLc.#.......#",
	"#.BBB..#.uu..#.......Z",
	"#.uuu.X#.....#.......#",
	"#o.....#o....#u.....o#",
	"######################",
]

const ROOMS := {
	"kitchen": Rect2i(1, 1, 6, 5),
	"living": Rect2i(8, 1, 13, 6),
	"bedroom": Rect2i(1, 7, 6, 5),
	"study": Rect2i(8, 8, 5, 4),
	"hall": Rect2i(14, 8, 7, 4),
}
const ROOM_NAMES := {"kitchen": "Kitchen", "living": "Living room", "bedroom": "Bedroom", "study": "Study", "hall": "Hall"}

const CAT_BLOCK := "#FHopZ"            # the cat can't stand here (lamps and the plant are swatted, not climbed)
const INES_WALK := ".=dRcX"            # Ines stays on the floor
const FORBIDDEN := "CkTLPX"            # House Rules: counter, tap, table, laptop, pillow, laundry
const SHADOW := "u"                    # a black cat under things is a shadow with opinions

const RULE_LINES := {
	"C": "No cats on the counter.",
	"k": "No drinking from the tap. You have a bowl.",
	"T": "No cats on the table.",
	"L": "No cats on the laptop.",
	"P": "No cats on my pillow.",
	"X": "No cats in the clean laundry.",
}

# Fixed places
const CAT_START := Vector2i(16, 6)     # the cat bed she bought, which you ignore
const CAT_BED := Vector2i(16, 6)
const INES_BED := Vector2i(5, 8)
const CUP_TILE := Vector2i(5, 1)
const TAP_TILE := Vector2i(3, 1)
const PLANT_TILE := Vector2i(20, 1)
const DOOR_TILE := Vector2i(21, 9)
const BEDROOM_DOOR := Vector2i(2, 6)
const STARE_TILE := Vector2i(20, 8)
const LAMPS := {"kitchen": Vector2i(6, 1), "living": Vector2i(20, 6), "bedroom": Vector2i(1, 11), "study": Vector2i(8, 11), "hall": Vector2i(20, 11)}

# Ines's stops: where she stands, how many turns, what she's doing. Flags switch things on.
const STOPS := {
	"wake": {"at": Vector2i(5, 8), "turns": 1, "say": "Waking up", "bubble": "Morning, Pumpkin."},
	"coffee": {"at": Vector2i(4, 2), "turns": 4, "say": "Making coffee", "bubble": "Coffee. Then people.", "flag": "cup"},
	"work": {"at": Vector2i(11, 8), "turns": 7, "say": "Working on the laptop", "bubble": "Spreadsheets.", "flag": "warm"},
	"call": {"at": Vector2i(11, 8), "turns": 7, "say": "On a video call", "bubble": "Can everyone hear me?", "flag": "call"},
	"lunch": {"at": Vector2i(2, 2), "turns": 4, "say": "Having lunch", "bubble": "Don't even look at my sandwich."},
	"tv": {"at": Vector2i(13, 2), "turns": 6, "say": "Watching TV", "bubble": "One episode."},
	"laundry": {"at": Vector2i(5, 10), "turns": 5, "say": "Folding laundry", "bubble": "Warm, clean, folded. Mine.", "flag": "basket"},
	"dinner": {"at": Vector2i(18, 5), "turns": 5, "say": "Calling you for dinner", "bubble": "Pumpkin! Psst-psst-psst!", "flag": "psst"},
	"read": {"at": Vector2i(14, 2), "turns": 6, "say": "Reading on the sofa", "bubble": "Just one more chapter."},
	"tidy": {"at": Vector2i(17, 9), "turns": 3, "say": "Tidying the hall", "bubble": "Who keeps moving my shoes?"},
	"vacuum": {"at": Vector2i(13, 5), "turns": 7, "say": "Vacuuming the living room", "bubble": "VRRRRRRRRR.", "flag": "vacuum",
		"loop": [Vector2i(9, 5), Vector2i(13, 5), Vector2i(17, 5), Vector2i(19, 3), Vector2i(17, 2), Vector2i(11, 2)]},
	"bed": {"at": Vector2i(5, 8), "turns": 99, "say": "Going to bed", "bubble": "Night, Pumpkin. Stay off the pillow."},
}

# Wants. kind "sit": stay on one of the tiles for `need` turns. kind "swat": swat the target.
# forbidden ones earn more Smug. cond: when it can be done. twists: how the house learns, one per time you did it.
const WANTS := {
	"sun": {"name": "Nap in the sunbeam", "kind": "sit", "tiles": [Vector2i(8, 1), Vector2i(9, 1), Vector2i(10, 1)], "need": 3, "cond": "sun",
		"twists": ["blinds", "need"], "blurb": "The good sunbeam, from 09:15 to 15:00."},
	"box": {"name": "Sit in the box, not the bed she bought", "kind": "sit", "tiles": [Vector2i(18, 4)], "need": 2,
		"twists": ["need", "need"], "blurb": "It came with the cat bed. The box is the gift."},
	"cup": {"name": "Push her cup off the counter", "kind": "swat", "target": "cup", "cond": "cup",
		"twists": ["slide", "watch_kitchen"], "blurb": "Slowly. Keep eye contact."},
	"pillow": {"name": "Sleep on her pillow", "kind": "sit", "tiles": [Vector2i(2, 8), Vector2i(3, 8)], "need": 3,
		"twists": ["door", "need"], "blurb": "It smells like her. That's the point."},
	"laptop": {"name": "Sit on the warm laptop", "kind": "sit", "tiles": [Vector2i(9, 8), Vector2i(10, 8)], "need": 2, "cond": "warm",
		"twists": ["lid", "need"], "blurb": "It stays warm for a while after she stops."},
	"tap": {"name": "Drink from the tap, not the bowl", "kind": "sit", "tiles": [Vector2i(3, 1)], "need": 1,
		"twists": ["tap_off", "need"], "blurb": "Bowl water is for dogs."},
	"laundry": {"name": "Nest in the clean laundry", "kind": "sit", "tiles": [Vector2i(6, 10)], "need": 3, "cond": "basket",
		"twists": ["lid", "need"], "blurb": "Only once she's folded it."},
	"door": {"name": "Ask to go out, then don't", "kind": "door",
		"twists": [], "blurb": "Meow next to the front door. When she opens it, be elsewhere."},
	"keyboard": {"name": "Walk across her keyboard on a call", "kind": "sit", "tiles": [Vector2i(9, 8), Vector2i(10, 8)], "need": 1, "cond": "call",
		"twists": ["need", "need"], "blurb": "Everyone on the call will see. Good."},
	"plant": {"name": "Knock over the spiky houseplant", "kind": "swat", "target": "plant",
		"twists": ["slide", "watch_living"], "blurb": "She says it's from the neighbour with horns."},
	"psst": {"name": "Ignore her psst-psst", "kind": "psst", "cond": "psst",
		"twists": [], "blurb": "Stay out of her sight until she gives up. Eat later."},
	"stare": {"name": "Stare at the corner where nothing is", "kind": "sit", "tiles": [Vector2i(20, 8)], "need": 3, "cond": "dark",
		"twists": ["need", "need"], "blurb": "Only after dark. Something is there. Nothing is there."},
	"chair": {"name": "Steal her chair while it's warm", "kind": "sit", "tiles": [Vector2i(11, 8)], "need": 2, "cond": "chair",
		"twists": ["need"], "blurb": "Right after she gets up from work. It's yours now."},
	"shadow": {"name": "Watch her from the shadows", "kind": "shadow", "need": 3,
		"twists": ["need"], "blurb": "Sit in a shadow in the room she's in. Unblinking."},
	"doorway": {"name": "Stand in the doorway she needs", "kind": "doorway",
		"twists": [], "blurb": "Sit in a doorway right as she walks to it. Don't move."},
	"lap": {"name": "Sit on her lap while she relaxes", "kind": "lap", "need": 2, "cond": "lap",
		"twists": ["need"], "blurb": "Stay next to her while she reads or watches TV. She will not dare move."},
	"vacuum": {"name": "Stare down the vacuum", "kind": "vacuum", "need": 2, "cond": "vacuum",
		"twists": ["need"], "blurb": "Stay within two steps of the roaring thing for two turns. It must learn."},
}

# What Ines says when she sees you finish a Want (and the narration when she doesn't).
const WANT_LINES := {
	"sun": ["Aww. Okay, that one's allowed.", "You melt into the sunbeam. It was always yours."],
	"box": ["I bought you a BED. It has memory foam.", "The box fits. The box always fits."],
	"cup": ["...I saw that. You looked at me while you did it.", "Somewhere a cup is on the floor, and the world is right."],
	"pillow": ["That's my pillow. That's MY pillow.", "Her pillow is now your pillow. Nobody voted."],
	"laptop": ["I have a deadline, Pumpkin.", "The laptop is warm and now it's furry."],
	"tap": ["You have a BOWL. It's right THERE.", "Tap water. Fresh, cold, forbidden."],
	"laundry": ["I just folded that. I JUST folded that.", "The clean laundry is now cat-scented, as nature intended."],
	"door": ["You wanted out. ...You don't want out.", "The door stands open for nobody."],
	"keyboard": ["Sorry, everyone. That was the cat. Yes, she's always like this.", "jjjjjjjjjjjjjjjjjjjjjj"],
	"plant": ["Sorry, little guy. She didn't mean it. She meant it.", "The spiky plant lies down. It looks relieved."],
	"psst": ["Fine. FINE. It's in the bowl.", "She gave up calling. You'll eat when YOU decide."],
	"stare": ["What are you looking at? ...What are you LOOKING at?", "There's nothing in the corner. You make sure it stays there."],
	"chair": ["That's my chair. It's warm because of ME.", "Her chair is yours now. It's still warm."],
	"shadow": ["I can see your eyes, you know.", "She doesn't know you're there. You know everything."],
	"doorway": ["Excuse me? EXCUSE me.", "A doorway is a throne if you sit in it."],
	"lap": ["Oh. Oh, okay. I live here now. I can't move.", "Lap acquired."],
	"vacuum": ["Did... did you just win against the vacuum?", "The vacuum has learned its place."],
}

# One-time tips (first time each thing happens; saved).
const TIPS_ONCE := {
	"start": "Tip: click a glowing tile to walk there. Footprints show where Ines goes next.",
	"chase": "She saw you on something forbidden. Hop down and she lets it go, or finish fast and stare her down.",
	"scoop": "Scooped. She carried you to the bed she bought. Wants in progress reset; your day goes on.",
	"evening": "18:00. Rooms are dark unless she's in them with the lamp on. A black cat in the dark is two eyes.",
	"noise": "Loud! She's coming to look. That's also a way to move her out of a room.",
	"meow": "She's coming to you. After a meow she ignores the next ones for a while.",
	"twist": "The house learns: a Want you did yesterday has a new counter today (see the card).",
}

const TWIST_TEXT := {
	"blinds": "She lowered the blinds at noon.",
	"need": "She's on to you: it takes one turn longer.",
	"slide": "She moved it back from the edge: two swats now.",
	"watch_kitchen": "She checks the kitchen more often.",
	"watch_living": "She checks the living room more often.",
	"door": "She shuts the bedroom door now. It opens when she walks through, or if you scratch it (loud).",
	"lid": "She closes it now. Swat it open first (loud).",
	"tap_off": "She tightened the tap. Swat it on first (loud).",
}

const STOP_TIMES := [0, 3, 10, 20, 28, 37, 45, 54]   # when Ines moves on to each stop (turn); interruptions eat into her stops, never shift the day
const INES_PACE := 4            # tiles a turn on her rounds (brisk); when she comes for you she tiptoes, 1 a turn
const CHECK_TILES := {"kitchen": Vector2i(5, 3), "living": Vector2i(12, 5)}
const SUN := Vector2i(5, 28)       # turns with the good sunbeam; blinds end it at 12:00
const BLINDS_END := 16
const WARM_AFTER := 8              # laptop stays warm this many turns after work
const DOOR_LINGER := 5            # turns the bedroom door stays open after she walks through (the "door" twist)

# The week. Ines's routine per day and the day's four Wants.
const WEEK := [
	{"stops": ["wake", "coffee", "work", "lunch", "tv", "dinner", "read", "bed"], "wants": ["sun", "box", "cup", "pillow"]},
	{"stops": ["wake", "coffee", "work", "lunch", "call", "dinner", "tv", "bed"], "wants": ["laptop", "tap", "cup", "pillow"]},
	{"stops": ["wake", "coffee", "work", "laundry", "tidy", "dinner", "read", "bed"], "wants": ["laundry", "door", "sun", "laptop"]},
	{"stops": ["wake", "coffee", "call", "lunch", "work", "dinner", "tv", "bed"], "wants": ["keyboard", "plant", "tap", "box"]},
	{"stops": ["wake", "coffee", "work", "laundry", "dinner", "read", "tidy", "bed"], "wants": ["psst", "stare", "laundry", "pillow"]},
	{"stops": ["wake", "coffee", "work", "lunch", "call", "tidy", "dinner", "bed"], "wants": ["door", "cup", "laptop", "plant"]},
	{"stops": ["wake", "coffee", "call", "laundry", "work", "dinner", "read", "bed"], "wants": ["pillow", "keyboard", "psst", "stare"]},
	# Week 2: She's onto you
	{"stops": ["wake", "coffee", "work", "lunch", "vacuum", "dinner", "read", "bed"], "wants": ["chair", "vacuum", "sun", "cup"]},
	{"stops": ["wake", "coffee", "call", "lunch", "work", "dinner", "tv", "bed"], "wants": ["keyboard", "doorway", "lap", "tap"]},
	{"stops": ["wake", "coffee", "work", "laundry", "vacuum", "dinner", "read", "bed"], "wants": ["shadow", "laundry", "vacuum", "plant"]},
	{"stops": ["wake", "coffee", "work", "lunch", "call", "tidy", "dinner", "bed"], "wants": ["chair", "laptop", "door", "psst"]},
	{"stops": ["wake", "coffee", "vacuum", "laundry", "work", "dinner", "read", "bed"], "wants": ["lap", "shadow", "pillow", "stare"]},
	{"stops": ["wake", "coffee", "call", "lunch", "vacuum", "dinner", "tv", "bed"], "wants": ["doorway", "keyboard", "cup", "box"]},
	{"stops": ["wake", "coffee", "work", "laundry", "call", "dinner", "read", "bed"], "wants": ["pillow", "chair", "laundry", "lap"]},
]

const NOTES := [
	"HOUSE RULES. The cat is a guest in this house. The cat sleeps in the nice bed I bought. — Ines",
	"Day 2. The cat slept in the box the nice bed came in. I have kept the box. I am not proud.",
	"Day 3. Found black hair on my pillow, my laptop, and somehow my coffee. Adding rules.",
	"Day 4. My manager asked if I \"have a cat or a small storm\". Both, apparently.",
	"Day 5. I bought a second laptop, an old one, just for the cat. The cat sat on mine.",
	"Day 6. I have started saying \"no\" to the cat in my sleep. The cat has started ignoring it in hers.",
	"Day 7. Rule 0: the cat does whatever she wants. I've stopped writing rules. She sat on the list.",
	"Week 2. New rules, new vacuum. The cat has declared war on the vacuum. I have declared war on the hair.",
	"Day 9. The cat sat next to me on the sofa yesterday. I didn't move for an hour. I missed a call. Worth it.",
	"Day 10. She watches me from under the sofa. I can see her eyes. I pretend I can't. We both know.",
	"Day 11. My chair is warm when I come back, and it isn't from me.",
	"Day 12. I said \"good morning\" to the cat and meant it. I think I'm turning into a cat person. Help.",
	"Day 13. She sat in the doorway for a full minute while I held a laundry basket. We are both very stubborn.",
	"Day 14. I've stopped buying cat beds. I buy boxes now, and put a cat bed inside, so she has something to ignore.",
]

const END_NOTES_2 := {
	"high": "Two weeks. She runs this house and I pay the rent on it. I have never been so happy to lose an argument.",
	"mid": "Two weeks. Some rules survived. I think she keeps them around to have something to break.",
	"low": "Two weeks. She mostly behaved. I left my pillow out, the laptop open and the cup on the edge. Nothing. I miss my chaos.",
}

const END_NOTES := {
	"high": "Week over. I own an apartment. The cat owns me. I would not change one thing. Except the cup thing.",
	"mid": "Week over. Some rules held. The cat is thinking about it. I can tell, because she's sitting on them.",
	"low": "Week over. The cat mostly listened. I am worried about her. I left the laptop open, just in case.",
}

const STAMPS := ["AGREEABLE (UGH)", "AGREEABLE (UGH)", "MOSTLY CONTRARY", "MOSTLY CONTRARY", "CONTRARY CAT"]

# What Ines mutters while she's busy (every few turns at a stop). Week 2 adds a few that know you better.
const STOP_LINES := {
	"coffee": ["Where did I put the good mug.", "Don't look at me like that. It's MY coffee.", "Two sugars. No cats.", "Pumpkin, the counter is not a stage."],
	"work": ["Per my last email...", "Why is this cell orange.", "Muting. Unmuting. Muting.", "Who made this spreadsheet. Oh. Me."],
	"call": ["Sorry, you're breaking up.", "Can you see my screen?", "No, that's the cat. Yes, she does that.", "Let's take this offline."],
	"lunch": ["This sandwich is spoken for.", "One bite. You get nothing. Fine, one crumb.", "Eating in peace. Imagine."],
	"tv": ["Just one more episode.", "Don't tell me who did it.", "Pumpkin, you're in front of the screen. You know you are."],
	"laundry": ["Fold, fold, fold.", "Why is there fur in the clean pile.", "Warm socks. Best part of the day."],
	"dinner": ["Pumpkin? Dinner! The expensive kind!", "Psst-psst. Psst. Please.", "I can hear you not coming."],
	"read": ["Chapter twelve. Again.", "Shh. The detective is about to explain.", "If you sit on the book, I can't read the book."],
	"tidy": ["Shoes. Shoes everywhere.", "Who moved this. Who.", "A place for everything, and a cat in every place."],
	"vacuum": ["VRRRRRRR.", "It's not a monster, it's a vacuum. Okay, it's a monster.", "Lift your paws, please. No? Fine."],
}
const STOP_LINES_2 := ["I know you're planning something.", "Don't even think about it.", "I'm watching you. Mostly.", "The house is mine. The cat disagrees."]
