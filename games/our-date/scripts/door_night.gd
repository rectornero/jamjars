extends Control
## "Do Not Disturb": Our Place's off-screen night (Nero's pick, 7 Dec 17:38). We stay OUTSIDE the closed cabin door.
## The whole screen bounces in time with the rattling door and the swinging DO NOT DISTURB sign, speeding up; hearts puff
## out from the gap under the door. A crewmate walks past, freezes, and slowly backs away: who it is changes each night.
## Then a warm Ship's Log morning line. Nothing beyond the door is ever shown. Passers-by are only verified adults.
## Drop-in for lights_out.gd / warm_night.gd: same interface. Click / Space / Enter skips to the morning, then ends.
## Nero (7 Dec 22:28): each person has their own rhythm (Aria slow, Mara fast, Clem high bounces, Delia low ones);
## the night comes in phases, with small embarrassed talk balloons drifting out between them; the fuller their
## needs and closeness ("fullness", 0..1), the more phases, the bigger the bounce, the more hearts. A night with
## little met is short and sweet, never cut or failed. Still nothing beyond the door is shown.
## Nero (22:31): every night ends the same way for everyone: a fast phase with medium bounces, then a slow fade to white.
## Nero (22:38-22:39): the night can happen in any of their places, their seaside spot or their hot spring, and the
## cover "doesn't need to be a door, as long as they are together off screen". The variations are data in
## scripts/warm/night_places.gd (cover, sign, the place's own particles on top of the hearts). Hearts always come
## from where they are hidden, so they show the way to them. Nothing behind any cover is ever drawn.

signal finished
## Every bump of the night, for a sound (Nero 22:57: the night needs at least a bounce sound; his pick comes from the
## build thread). strength 0..1 = how big this bump is, tempo = beats per second now, final = the shared last phase.
signal beat(strength: float, tempo: float, final: bool)
## On the black, just before the morning, when hold_morning is set (pillow talk, Nero 9 Dec 10:48): the night
## stops there until resume() is called.
signal before_morning

var hold_morning := false
var _held := false
var _paused := false

var reduced := false
var who := ""          # the date's display name
var who_id := ""       # the date
var night_no := 0      # which night together this is (picks the passer-by and the joke)
var fullness := -1.0   # 0..1: how much of their needs and closeness is met. < 0 = read it from the game's save.
var scene_override: Dictionary = {}   # a Night Scene Maker scene to play instead of data/night_scenes.json (tests)
var place := ""        # rest | life | together | seaside | springs. "" = read save.night_place[who_id] ("rest" if unset).
var font_title: Font
var font_body: Font
var font_hand: Font

const DUR := 11.0       # the classic length (fullness 0.5 with the default rhythm comes close to it)
const MORNING := 8.4
const PHASE := 2.9      # seconds of one phase of the rhythm (stretched a little by fullness)
const LULL := 5.0       # between two phases, when the talk balloons drift out (Nero 23:03, 23:39: longer, readable)
const FINAL_TEMPO := [3.2, 4.2]   # the shared last phase: fast, medium bounces
const WHITE := 6.0      # the fade to white after the last beat, with four waves of hearts; it comes up early (Nero 9 Dec 11:13)
const BLACK := 3.6      # then down to black, where they say good night (Nero 8 Dec 23:07), before the morning
## Each person's own touches (Nero 9 Dec 00:05: ideas 1, 2, 3 and 6). Aria's night is the v7 baseline and stays
## exactly as it is (Nero 00:07): her sea, her "bump", the soft bell, and no last word yet.
const THUD_OF := {"delia": "bump_low", "clem": "bump_spring", "mara": "bump_firm", "charlotte": "bump_warm"}   # warm_sfx.THUDS
const LOOP_OF := {"aria": "sea", "delia": "chimes", "clem": "rain", "charlotte": "stove", "mara": "surf"}       # warm_sfx.LOOPS
const MORNING_SFX := {"delia": "kettle", "clem": "glass", "charlotte": "match", "mara": "rope"}   # in place of the bell
## Their own last word on the black, after the good-night pair: one line only they would say. Draft words
## (the build thread owns the night's words and may reword them). Aria's is held until Nero wants it.
const LAST_WORDS := {
	"delia": "...I didn't count. Not once.",
	"clem": "...Nobody's listening. Good.",
	"charlotte": "...Still warm. That's you, this time.",
	"mara": "...Didn't move for ages. New record. Don't tell.",
}
const LAST_WORD_HELD := {"aria": "All these years saying welcome. Tonight someone said it to me."}
const LAST_HOLD := 2.4   # how much longer the black stays when there is a last word
## Their rhythm: beats per second from the first phase to the last, how high the bounce goes, and how it moves.
##   sway = a slow side-to-side, high = tall bounces, low = small heavy ones, jab = quick doubles,
##   drill = crisp and even, then loosening, flicker = uneven, then steady.
const RHYTHM := {
	"aria": {"tempo": [0.7, 1.7], "lift": 0.8, "move": "sway"},
	"mara": {"tempo": [2.3, 4.6], "lift": 1.0, "move": "jab"},
	"clem": {"tempo": [1.3, 2.8], "lift": 2.2, "move": "high"},
	"delia": {"tempo": [0.9, 2.0], "lift": 0.45, "move": "low"},
	"matilda": {"tempo": [1.6, 3.0], "lift": 1.0, "move": "drill"},
	"charlotte": {"tempo": [1.1, 3.1], "lift": 1.1, "move": "flicker"},
	"wilhelm": {"tempo": [0.8, 1.9], "lift": 1.3, "move": "low"},
	"martin": {"tempo": [1.4, 2.7], "lift": 1.0, "move": "high"},
}
## Words through the night (Nero 9 Dec 11:24): no balloons and no pause for them, only a short word or a "..."
## now and then, spread around the door, soft handwriting with a white glow that fades into the room, then gone.
## "her" are theirs, "you" are yours. Never explicit, never explaining.
const WHISPERS := {
	"aria": {"her": ["...", "Mm...", "Hi...", "Warm...", "...you.", "Oh...", "Again..."], "you": ["Aria...", "...", "Here."]},
	"delia": {"her": ["...", "Mm.", "Listen...", "There...", "Hush...", "...yes.", "Slow..."], "you": ["Delia...", "...", "Here."]},
	"clem": {"her": ["...", "Heh...", "Mm...", "Hey...", "Shh...", "...you.", "Oh..."], "you": ["Clem...", "...", "Here."]},
	"mara": {"her": ["...", "Mm.", "Still...", "Breathe...", "...you.", "Oh...", "Easy..."], "you": ["Mara...", "...", "Here."]},
	"charlotte": {"her": ["...", "Mm.", "Slowly...", "There.", "...you.", "Warm...", "Oh..."], "you": ["Charlotte...", "...", "Here."]},
}
const WHISPER_EVERY := 2.4   # seconds between two words
const WHISPER_LIFE := 2.8    # each word: in, a while, then a soft fade
const DOOR := Rect2(500, 150, 280, 450)
## A painted night (assets/night/<id>_<place>.png, 1920 x 1080) shows its cover inside DOOR unless it says otherwise
## here (1280 x 720 frame): "cover" = where the cover is, "hook" = where the sign hangs (default: its handle).
## A fit may also borrow one of their day paintings (assets/scenes/, no new art) when there is no painted night:
## "scene" = the painting, "shift" = how far left it is drawn (so a door near its edge comes fully into view),
## "night" = the colour it is dimmed by until the morning, "words" = where the night words gather (default: the
## middle of the cover, a little low), for a cover near the edge of the screen.
const NIGHT_FIT := {
	"aria_rest": {"cover": Rect2(513, 87, 257, 503), "hook": Vector2(750, 200)},   # her door off the corridor; the sign hangs on its brass hook
	# Charlotte's door night (provisional, 21 Dec): her own porch and reading nook (OD-053), the cover already shut in
	# the painting. Life and together are both the furnace-room door from the porch; rest is the door off her nook.
	"charlotte_together": {"scene": "res://assets/scenes/charlotte_together.png", "shift": -40.0, "night": Color(0.8, 0.76, 0.88),
		"cover": Rect2(1036, 13, 231, 595), "hook": Vector2(1151, 102), "words": Vector2(1000, 430)},
	"charlotte_life": {"scene": "res://assets/scenes/charlotte_together.png", "shift": -40.0, "night": Color(0.74, 0.7, 0.86),
		"cover": Rect2(1036, 13, 231, 595), "hook": Vector2(1151, 102), "words": Vector2(1000, 430)},
	"charlotte_rest": {"scene": "res://assets/scenes/charlotte_rest.png", "shift": -40.0, "night": Color(0.78, 0.74, 0.88),
		"cover": Rect2(1131, 66, 149, 521), "hook": Vector2(1174, 336), "words": Vector2(960, 420)},
}
## The pictures that open and close a night, when Nero has picked them (9 Dec 11:59): Aria barefoot in the short
## lilac gingham top and shorts on the bed first, then reading with her feet up in the morning.
const NIGHT_PICS := {"aria": {"before": "aria_before_crop", "after": "aria_after_reading"}}
const ADULTS := ["wilhelm", "martin", "matilda", "aria", "clem", "delia", "charlotte", "mara"]
## Hearts are red plus their colour (Nero 9 Dec 00:04): red + lilac for Aria, red + gold for Delia, and so on.
## Clem moved from coral to plum (her hair) so her colour stands apart from the red.
const HEART_RED := Color("#e0485e")
const COLORS := {"aria": Color("#c9a0dc"), "matilda": Color("#7fb89a"), "wilhelm": Color("#e0894f"), "martin": Color("#b48ad8"), "clem": Color("#9a5fb0"),
	"delia": Color("#c9944f"), "charlotte": Color("#f2743a"), "mara": Color("#7fae6a")}
const PASS_LINES := {
	"wilhelm": [
		"...I'll make tea. For later. Much later.",
		"Wrong corridor. Wrong ship, maybe.",
		"I didn't hear anything. I'm very old.",
		"Chamomile. Two cups. I'll leave them... somewhere else.",
		"I was a mercenary. I know when to retreat.",
		"Turning around. Slowly. Like a very large, polite bear.",
		"I'll guard the corridor. From the far end.",
		"...Good sign. Very clear. Well made. Goodnight.",
	],
	"martin": [
		"Sure thing. ...I wasn't here.",
		"I'll just say a little prayer. For the door hinges.",
		"Odds of me staying: zero.",
		"Sure thing. Wrong door, wrong hour, wrong chaplain.",
		"I'll hold my bell. Nobody needs a bell right now.",
		"Bless this door. From a respectful distance.",
		"I'd bet on breakfast running late. Sure thing.",
		"Forgive me, Father. I walked down this corridor.",
	],
	"matilda": [
		"Tactical withdrawal.",
		"Nope. Rerouting.",
		"I'm going to need a different corridor. And a drink.",
		"Locked. Good. I'm not picking that one.",
		"Noted. Sector closed until morning.",
		"Retreating in good order. Eyes front.",
		"Lockpicks stay in the pocket. Tonight, they stay in the pocket.",
		"Mission report: there is no mission report.",
	],
	"aria": [
		"I'll just... reschedule the Hall. Forever.",
		"Okay! Okay. Okay okay okay.",
		"That's a private event. I know a private event.",
		"Barley tea! I need barley tea. Lots. Elsewhere.",
		"Someone should hang a banner. Not me! Not now!",
		"Do Not Disturb. Yes. Not disturbing. Leaving!",
		"I'm putting this on the Hall calendar. No I'm not!",
		"Oh! Hello, door. Goodbye, door. Goodnight, door!",
	],
	"clem": [
		"Oh! Sorry. Wrong door. Right door. Not my door. Going.",
		"That's at least two marks. I'm not writing it down.",
		"Last orders were an hour ago, you two. ...Carry on.",
		"Old habit says listen at the door. New habit says walk. Walking.",
		"I'll just put the chairs up. Down the other end. Loudly.",
		"Do Not Disturb. Good sign. I want one for my bar. When I've got a bar.",
		"Nope. Not heckling. Not tonight. Professional courtesy.",
		"That's not a joke. That one doesn't go on the board.",
	],
	"delia": [
		"Oh! Sorry. Just... forks. Going. With the forks.",
		"I'll leave two cups on the step. For the morning. For both of you.",
		"Five o'clock's very early. Or very late. For you, it's late. Goodnight!",
		"Shh. Quiet corridor. I'm not listening. I can hear everything. I'm not listening.",
		"That door rings in D. ...I didn't hear that. I'm off duty. Walking.",
		"A chime on the step in the morning. They're for people you like.",
		"I'm checking this corridor once. Not twice. Once. Gone.",
		"Strike, listen, let it ring. ...Not you two. I meant the forks. Goodnight!",
	],
	"charlotte": [
		"Oh! Sorry. Wrong corridor. Right corridor. Going. Very fast.",
		"I didn't see anything. I didn't hear anything. I'm warm for other reasons.",
		"That door's warmer than mine. That's... no. Not my business. Goodnight!",
		"Do Not Disturb. Good. Sensible. I'll leave a bucket. Joke! Not a joke.",
		"I'm going to practise. Far away. Very loudly. Somewhere else.",
		"Hmph. Good for them. I mean it. Don't tell them I meant it.",
		"Nope. Turning round. My beret's on fire. It isn't. I'm leaving.",
		"Ugh. Sweet. That's sweet. I hate that it's sweet. Goodnight, door.",
	],
	"mara": [
		"Oh! Sorry! I wasn't listening! I was walking! Loudly! Going!",
		"Do Not Disturb. Got it. I'm the least disturbing person on this deck. Shh, feet.",
		"I'll go and punch Gerald. Quietly. Very far away.",
		"Good for you two! ...Too loud. Good for you two. Quieter.",
		"Nope. Not knocking. I'm learning not to knock. It's very hard.",
		"I'm putting this in the letter to Nadir. No I'm not! ...A little bit.",
		"Hi, door! Bye, door! Tell them I said nothing!",
		"I was going to ask if anyone wanted to spar. Never mind! Tomorrow!",
	],
}
## When the door is a v1.3 date's, each passer-by first notices something on it (every other round of passers):
## Clem's chalk, Delia's shell chime on the handle, Charlotte's warm scorched handle, Mara's hand-wraps on the handle.
const DOOR_REACT := {
	"clem": {
		"wilhelm": "Chalk on the door handle. ...I'll make tea. Later.",
		"martin": "Two chalk marks on the frame. Not counting. Sure thing.",
		"matilda": "Chalk mark on the frame. Occupied. Rerouting.",
		"aria": "A chalk heart on the door! Not welcoming anyone! Bye!",
		"delia": "Chalk on the door frame. Two marks. I'm not counting. I'm not listening either. Goodnight!",
		"charlotte": "Chalk on the door. One mark. ...I'm not counting. I'm not!",
		"mara": "Chalk marks on the frame! Is that a score? Don't tell me! Going!",
	},
	"delia": {
		"aria": "A little chime on the door handle! It's ringing! In time! Not reading into it! Bye!",
		"matilda": "Chime on the handle. Still swinging. Occupied. Rerouting.",
		"wilhelm": "The handle's singing. ...I'll make tea. For the morning. Much later.",
		"martin": "A chime on the handle, ringing steady. Odds of a quiet breakfast: excellent. Not stopping.",
		"clem": "Chime on the door, going like a metronome. That's two marks. I'm not writing it down.",
		"charlotte": "A chime. On the door. Ringing. Hmph. Not that I noticed. I didn't notice.",
		"mara": "Ooh, the door's ringing! Not knocking. I'm NOT knocking. Look at me walk past.",
	},
	"charlotte": {
		"aria": "Charlotte's door is warm to touch! ...I didn't touch it! Bye!",
		"matilda": "Heat signature behind that door. Friendly. Rerouting.",
		"wilhelm": "The door's warm. ...I'll make chamomile. For later. Much later.",
		"martin": "Smells of struck matches. Odds of anyone coming out: none.",
		"clem": "Scorch mark round the handle. That's going on the board. Quietly.",
		"delia": "Warm door. It's humming in F. I'll leave two cups on the step.",
		"mara": "CHARLOTTE'S DOOR IS WARM! ...that was my whisper. Going!",
	},
	"mara": {
		"aria": "Hand-wraps tied round the handle! That's a sign! I know signs! Bye!",
		"matilda": "Wraps on the handle. Understood. Rerouting via the long corridor.",
		"wilhelm": "Her wraps, on the handle. ...I'll make tea. Later. Much later.",
		"martin": "Wraps tied in a bow on the handle. Odds of a spar tonight: none.",
		"clem": "Wraps on the door. That's a mark. I'm not writing it down. I'm writing it down.",
		"delia": "Wraps on the handle. I'll leave a chime outside in the morning. A quiet one.",
		"charlotte": "Wraps on the handle. ...Good. Quietly, Mara. Quietly.",
	},
}
const MORNING_LINES := {
	"aria": [
		"Ship's log, 06:15. The Hall opened late. Its hostess was humming. Nobody asked why; everybody knew.",
		"Ship's log, 06:15. Aria poured two cups of barley tea without thinking. She has decided it is a habit worth keeping.",
		"Ship's log, 06:15. The Summoning Hall banners went up upside down. The hostess calls it a new style. The crew calls it a good night.",
		"Ship's log, 06:15. Aria's treaty notes now carry a small doodled heart in the margin. The other signatories have been told not to look.",
		"Ship's log, 06:15. The hostess greeted the same summoner twice, beamed both times, and forgot his name. He did not mind at all.",
		"Ship's log, 06:15. Aria hung the welcome banner, stepped back, and sighed happily at it for a full minute. It is a fairly ordinary banner.",
	],
	"matilda": [
		"Ship's log, 06:15. Lieutenant Matilda reported for duty smiling. The crew is advised not to comment.",
		"Ship's log, 06:15. Matilda's kit was packed in regulation order, save one item she declined to name. It was a scarf. Not hers.",
		"Ship's log, 06:15. The lieutenant picked the galley lock in four seconds, a personal best, while whistling. Nobody saw anything.",
		"Ship's log, 06:15. Matilda said 'good morning' to the quartermaster, unprompted. He has requested a day off to recover.",
		"Ship's log, 06:15. The former Empire lieutenant filed a report reading, in full: 'Fine.' Underlined twice. A rave review, by her standards.",
		"Ship's log, 06:15. Matilda's boots were found outside the wrong cabin, neatly paired. She maintains it was a tactical decision.",
	],
	"wilhelm": [
		"Ship's log, 06:15. Breakfast came with two cups and a flower on the tray. The galley says: about time.",
		"Ship's log, 06:15. Wilhelm had the kettle on before dawn and stood guard over it, beaming. The kettle has never been so safe.",
		"Ship's log, 06:15. At the workbench: a half-carved wooden heart and a very large, very bashful ex-mercenary. Both are coming along nicely.",
		"Ship's log, 06:15. Wilhelm walked into the doorway beam and apologised to it. He is in a very forgiving mood today.",
		"Ship's log, 06:15. Chamomile stocks are down by half. Wilhelm brewed for the whole crew 'because it's a lovely day.' It is raining.",
		"Ship's log, 06:15. The former mercenary hummed at his workbench all morning. Three hardened sailors have asked him for the tune.",
	],
	"martin": [
		"Ship's log, 06:15. Morning bell rung twice, warmly. The chaplain declines to explain the second one.",
		"Ship's log, 06:15. Martin answered everything at breakfast with 'sure thing,' including 'are you all right?' He very much is.",
		"Ship's log, 06:15. Martin lost three hands of cards before breakfast and paid up grinning. Says his luck went somewhere better.",
		"Ship's log, 06:15. The former priest blessed the porridge, the kettle and the mast. Asked why, he said 'sure thing.' That is not an answer.",
		"Ship's log, 06:15. Martin polished the old bell and rang it once, softly. 'For no one in particular,' he says. The log has doubts.",
		"Ship's log, 06:15. Martin won at solitaire for once and looked faintly scandalised. He blames the good mood. The cards blame him.",
	],
	"clem": [
		"Ship's log, 06:15. The galley chalkboard reads CLOSED. NOTHING TO REPORT. The kettle was on anyway.",
		"Ship's log, 06:15. Clem poured the crew's tea humming, then drank half of one. 'Barkeep's tax,' she told nobody, beaming.",
		"Ship's log, 06:15. One new mark on the galley board, in a column with no name. Clem declines to explain the column.",
		"Ship's log, 06:15. The specials board spells nothing at all this morning. Laura checked twice. Clem is delighted.",
		"Ship's log, 06:15. The barkeep was seen in the corridor at dawn in two odd lost-property socks. She says nothing else. Professionally.",
		"Ship's log, 06:15. Clem gave the Interstellar Pigeon three marks for 'general attitude'. The Pigeon accepted them without comment.",
	],
	"delia": [
		"Ship's log, 06:15. Forty chimes on the dock rang at once at dawn. Nobody touched them. Everybody knows.",
		"Ship's log, 06:15. Delia was heard saying good morning to the sea at five, and again at six, humming. The hull has hummed in tune ever since.",
		"Ship's log, 06:15. A tuning fork on the counter, still faintly ringing. A note beside it: NOT FOR THE CREW.",
		"Ship's log, 06:15. The galley kettle sang flat and nobody fixed it. The warden walked straight past it, smiling.",
		"Ship's log, 06:15. Zephir asked why the hull now hums a quarter-tone higher. Delia said it had been asked nicely. He is still calculating.",
		"Ship's log, 06:15. Delia slept through the dawn round for the first time in years. She came into the galley at seven, pink, and struck one fork for everyone.",
	],
	"charlotte": [
		"Ship's log, 06:15. The spell room lit every candle at once and none of them were bigger than a teacup. Charlotte declines to explain the good mood.",
		"Ship's log, 06:15. Charlotte warmed the whole galley's barley with both hands, humming. Mara asked if she was ill. She said 'insufferable' and beamed.",
		"Ship's log, 06:15. A new slip went into the jar on Charlotte's shelf. It was not a mistake, she says. She says nothing else.",
		"Ship's log, 06:15. The witch was seen in the corridor at dawn in an old academy jumper and no beret. The beret was seen elsewhere.",
		"Ship's log, 06:15. The toaster was used without incident. The crew is concerned. Charlotte is delighted.",
		"Ship's log, 06:15. Charlotte gave the Interstellar Pigeon a very small candle 'for general attitude'. The Pigeon accepted it without comment.",
		"Ship's log, 06:15. Ward runes found on the furnace-room door at the resort, rubbed out by hand, one at a time. Nobody asked who drew them.",
		"Ship's log, 06:15. Charlotte carried two cups of barley up from the galley herself, slowly, and spilt none. She was seen smiling at the cups.",
	],
	"mara": [
		"Ship's log, 06:15. Gerald the sandbag found with a towel over his head. Nobody has moved it. Nobody is going to.",
		"Ship's log, 06:15. Mara ate breakfast sitting down. The crew is concerned. She is delighted.",
		"Ship's log, 06:15. The training deck mats are square for the second day running. No investigation is planned.",
		"Ship's log, 06:15. Mara did forty push-ups in the corridor, very quietly, then said good morning to every door on the deck.",
		"Ship's log, 06:15. A letter left in the post bag for a brother in the hero's party. Five pages. One of them is folded over twice.",
		"Ship's log, 06:15. Mara named the galley kettle Small Doris. The kettle has not objected.",
	],
}

var t := 0.0
var _done := false
var _skipped := false
var _hearts: Array = []
var _next_puff := 0.0
var _beat_t := 0.0
var _beat := 0.0
var _soft := 0.0            # how much the room is moving: eases in and out, so a phase never stops dead (Nero 22:56)
var _wave := 0.0            # the soft up-and-down, 0..1, once per beat
var _last_tempo := 1.0
var _sg := 0.0              # the sign: a small pendulum, its angle and speed
var _sgv := 0.0
var _waves := 0
var _beat_at := -1.0        # when the last bump landed (the thud, the hearts and the low point share it)
## The heart waves (Nero 9 Dec 09:41, changed 10:47): the fade to white starts right after the fast last phase and
## is slower; in its first five seconds come five slow, soft bounces, one a second, a wave of hearts on each low
## point, all the same and as full as the biggest, out of the gap and both sides of the door. Each slow bounce
## sounds as a very soft, muffled water drop instead of the thud.
const PAT := false          # the soft slap (Nero 10:47) is off: back to v7's soft thud alone (Nero 11:13)
const SLOW_BEATS := 4       # four waves (Nero 11:13)
const SLOW_TEMPO := 1.0     # one bounce a second
const SLOW_LIFT := 0.55     # softer (Nero 10:47)
const WAVE_LOOK := [{"n": 36, "s": [10.0, 18.0], "mix": 0.55, "up": 1.4}]   # the same full wave, four times
const MIN_TEMPO := 1.05     # phases slower than this are cut (Nero 11:13: "the good ones come from second 18")
const FINAL_LEN := 1.3      # the last fast phase, in PHASEs (was 0.9; Nero 11:13: a bit longer)
const PHASE_HEARTS := 1.6   # more hearts on each thud in the phases, bursting out harder (Nero 11:13)
const PHASE_PUSH := 1.7
var _sfx: Node = null       # the warm sound kit (main's, or our own when the night runs alone)
## Nero 8 Dec 22:56: someone passing the door "breaks immersion and makes it a joke instead of warm". Off.
const PASSER_BY := false
var _rng := RandomNumberGenerator.new()
var _passer := ""
var _passer_tex: Texture2D
var _passer_tex2: Texture2D
var _line := ""
var _chime: AudioStreamPlayer
var _plan: Array = []          # [{a, b, lo, hi, k}] the phases; the gaps between them are the lulls
var _end_beat := 7.6           # when the last phase stops dead
var _morning := MORNING
var _dur := DUR
var _ry: Dictionary = {}
var _v: Dictionary = {}           # tonight's variation (night_places.gd)
var _bits: Array = []             # the place's own particles, on top of the hearts

const NightPlaces := preload("res://scripts/warm/night_places.gd")
## The art desk's painted door night (LIC-044, assets/night/PROVENANCE.md). Used when present; the code-drawn
## corridor, door and sign stay as the fallback, and every cover variation still draws on top of the painted wall.
const ART := {"wall": "res://assets/night/wall.png", "door": "res://assets/night/door.png",
	"dnd": "res://assets/night/sign_do_not_disturb.png", "gm": "res://assets/night/sign_good_morning.png"}
const PAINTED_DOOR := Rect2(486, 54, 308, 558)    # the painted door (frame included) over DOOR; its glow sits on the floor line
const PAINTED_KNOB := Vector2(0.847, 0.571)        # knob and sign hook, as fractions of door.png
const PAINTED_HOOK := Vector2(0.5, 0.165)
var _art: Dictionary = {}
const BIT_COL := {"paper": Color("#f3ead6"), "feather": Color("#ffffff"), "chalk": Color("#f4f1ea"), "flour": Color("#fbf6ec"),
	"smoke": Color("#cfc6d6"), "sparks": Color("#ffb347"), "sand": Color("#e8c98a"), "steam": Color("#ffffff"),
	"spray": Color("#cfe8f4"), "shavings": Color("#d9a866"), "notes": Color("#f2c86a")}


## How full tonight is, from the game's own save: closeness counts most, then their rest and own life, then intimacy.
static func fullness_of(save: Dictionary, id: String) -> float:
	var nd: Dictionary = (save.get("needs", {}) as Dictionary).get(id, {})
	if nd.is_empty():
		return 0.5
	var own: Array = []
	for k in nd:
		if not (k in ["rest", "closeness", "intimacy"]):
			own.append(float(nd[k]))
	var own_v := 55.0
	if not own.is_empty():
		own_v = 0.0
		for v in own:
			own_v += float(v) / own.size()
	var f := 0.45 * float(nd.get("closeness", 55)) + 0.2 * float(nd.get("rest", 55)) + 0.2 * own_v + 0.15 * float(nd.get("intimacy", 10))
	return clampf(f / 100.0, 0.0, 1.0)


## The timeline: 2 to 5 phases, each a little faster than the last, with a lull between each pair.
## A scene made in the Night Scene Maker (Nero 9 Dec 12:10): data/night_scenes.json, keyed by the person's id.
## When there is one, it wins: its phases, words, hearts, white and good night replace the built-in ones.
const SCENES_FILE := "res://data/night_scenes.json"
var _sc: Dictionary = {}
static func scene_of(id: String) -> Dictionary:
	if not FileAccess.file_exists(SCENES_FILE):
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(SCENES_FILE))
	return d.get(id, {}) if d is Dictionary and d.get(id, {}) is Dictionary else {}
## A talk at the start (over the intro picture, before the door closes) and at the end (over the morning picture),
## from the Night Scene Maker (Nero 9 Dec 12:38): she says one thing, you pick one of up to three answers, she
## answers back. Same screen as the pillow talk, as a panel over the picture. Scene keys talk_start / talk_end:
## {"ask": "...", "answers": [[yours, hers], ...]}; an empty ask means no talk.
const PillowTalk := preload("res://scripts/features/pillow.gd")
const TALK_AT := 1.0       # the start talk holds the night here, the intro picture fully up
const TALK_END_AT := 1.0   # the end talk comes this long into the morning
var _ts: Dictionary = {}
var _te: Dictionary = {}
var _ts_done := false
var _te_done := false
var _te_done_at := 0.0
var _talking := false
func _talk(key: String) -> Dictionary:
	var d = _sc.get(key, {})
	if not (d is Dictionary) or String(d.get("ask", "")).strip_edges() == "":
		return {}
	var ans: Array = []
	for a in d.get("answers", []):
		if a is Array and a.size() >= 2 and String(a[0]).strip_edges() != "":
			ans.append([String(a[0]), String(a[1])])
	return {"ask": String(d.ask), "answers": ans}
func _hold_talk(start: bool) -> void:
	_paused = true
	_talking = true
	var pv: Control = PillowTalk.make(_ts if start else _te, who_id,
		{"panel": true, "go": "Go on" if start else "Good morning", "her_color": _c2().lightened(0.35)})
	add_child(pv)
	pv.finished.connect(func():
		pv.queue_free()
		_talking = false
		if start:
			_ts_done = true
		else:
			_te_done = true
			_te_done_at = t
			_dur = maxf(_dur, t + 2.6)
		_paused = false
		queue_redraw())
func _scg(a: String, b: String, dflt):
	var sec = _sc.get(a, {})
	return sec.get(b, dflt) if sec is Dictionary else dflt
func _white_s() -> float:
	return float(_scg("fade_to_white", "seconds", WHITE))
func _slow_n() -> int:
	return int(_scg("fade_to_white", "waves", SLOW_BEATS))
func _c1() -> Color:
	return Color(String(_scg("hearts", "color1", HEART_RED.to_html(false))))
func _c2() -> Color:
	return Color(String(_scg("hearts", "color2", (COLORS.get(who_id, Color("#e46b8a")) as Color).to_html(false))))
func _last_word() -> String:
	if not _sc.is_empty():
		return String(_scg("good_night", "last_word", ""))
	return String(LAST_WORDS.get(who_id, ""))


func _make_plan() -> void:
	if _sc.is_empty() and scene_override.is_empty():
		_sc = scene_of(who_id)
	elif not scene_override.is_empty():
		_sc = scene_override
	if fullness < 0.0 or place == "":
		var sv: Dictionary = {}
		var n: Node = get_parent()
		while n != null:
			if "save" in n and n.get("save") is Dictionary:
				sv = n.get("save")
				break
			n = n.get_parent()
		if fullness < 0.0:
			fullness = fullness_of(sv, who_id) if not sv.is_empty() else 0.5
		if place == "":
			var np = sv.get("night_place", {})
			place = String((np as Dictionary).get(who_id, "rest")) if np is Dictionary else "rest"
	_v = NightPlaces.of(who_id, place)
	if _art.is_empty():
		for k in ART:
			if ResourceLoader.exists(ART[k]):
				_art[k] = load(ART[k])
		# their own painted night (art desk): the whole place with its cover closed, and the pajama before/after
		var own := {"scene": "res://assets/night/%s_%s.png" % [who_id, place], "before": "res://assets/night/%s_before.png" % who_id,
			"after": "res://assets/night/%s_after.png" % who_id}
		for k in own:
			if ResourceLoader.exists(own[k]):
				_art[k] = load(own[k])
		# more cosy pictures (<id>_before_2.png, _before_3.png, ... and the same for after): one each night, in turn
		for k in ["before", "after"]:
			var pool: Array = []
			if _art.has(k):
				pool.append(_art[k])
			for n in range(2, 9):
				var pth := "res://assets/night/%s_%s_%d.png" % [who_id, k, n]
				if ResourceLoader.exists(pth):
					pool.append(load(pth))
			if pool.size() > 1:
				_art[k] = pool[(night_no + (1 if k == "after" else 0)) % pool.size()]
		# no painted night: the fit may borrow their own day painting (Charlotte's door night)
		var fit_scene := String(_fit().get("scene", ""))
		if not _art.has("scene") and fit_scene != "" and ResourceLoader.exists(fit_scene):
			_art["scene"] = load(fit_scene)
		# Nero's picks win over the rotation (9 Dec 11:59-12:00)
		for k in NIGHT_PICS.get(who_id, {}):
			var pick := "res://assets/night/%s.png" % NIGHT_PICS[who_id][k]
			if ResourceLoader.exists(pick):
				_art[k] = load(pick)
	if not _sc.is_empty():   # the scene's own pictures, when it names new ones (files in assets/night/)
		for k in [["intro", "before"], ["door", "scene"], ["outro", "after"]]:
			var nm := String(_scg("art", k[0], "keep"))
			if nm != "keep" and nm != "" and ResourceLoader.exists("res://assets/night/" + nm):
				_art[k[1]] = load("res://assets/night/" + nm)
	fullness = clampf(fullness, 0.0, 1.0)
	_ry = RHYTHM.get(who_id, {"tempo": [1.1, 3.4], "lift": 1.0, "move": "high"})
	if not _sc.is_empty() and (_sc.get("phases", []) as Array).size() > 0:
		_ry = _ry.duplicate()
		_ry["move"] = String(_sc.get("movement", _ry.get("move", "high")))
		var at2 := 1.0
		_plan.clear()
		var rows: Array = _sc.phases
		for i in rows.size():
			var r: Dictionary = rows[i]
			var len2 := maxf(0.1, float(r.get("seconds", 3.0)))
			var ph := {"a": at2, "b": at2 + len2, "lo": float(r.get("speed_from", 1.2)), "hi": float(r.get("speed_to", 1.4)), "k": i, "st": float(r.get("strength", 1.0))}
			if i == rows.size() - 1:
				ph["final"] = true
			_plan.append(ph)
			at2 += len2
		_end_beat = at2
		_morning = _end_beat + _white_s() + BLACK + (LAST_HOLD if _last_word() != "" else 0.0)
		_dur = _morning + 2.6
		_ts = _talk("talk_start")
		_te = _talk("talk_end")
		_plan_whispers()
		return
	var count := 2 + int(round(fullness * 3.0))
	var len := PHASE * (0.9 + 0.3 * fullness)
	var at := 1.0
	_plan.clear()
	# the very slow opening phases are cut (Nero 9 Dec 11:13: "the good ones come from second 18"): the night starts
	# at MIN_TEMPO, keeping the same steps up from there, and never fewer than two phases before the last one
	var t0: float = _ry.tempo[0]
	var t1: float = _ry.tempo[1]
	var cut := 0
	for k in count - 1:
		if lerpf(t0, t1, float(k) / count) < MIN_TEMPO:
			cut += 1
	if cut > 0:
		count = maxi(2, count - cut)
		t0 = minf(maxf(t0, MIN_TEMPO), t1)
	for k in count:
		var lo := lerpf(t0, t1, float(k) / count)
		var hi := lerpf(t0, t1, float(k + 1) / count)
		_plan.append({"a": at, "b": at + len, "lo": lo, "hi": hi, "k": k})
		at += len + LULL
	_plan.append({"a": at, "b": at + PHASE * FINAL_LEN, "lo": FINAL_TEMPO[0], "hi": FINAL_TEMPO[1], "k": count, "final": true})
	at += PHASE * FINAL_LEN
	_end_beat = at
	_morning = _end_beat + _white_s() + BLACK + (LAST_HOLD if _last_word() != "" else 0.0)
	_dur = _morning + 2.6
	_plan_whispers()


## Where and when the words come: alternating sides of the door, never on the white (the moment words own it).
var _whispers: Array = []
func _plan_whispers() -> void:
	_whispers.clear()
	var src: Dictionary = WHISPERS.get(who_id, {"her": ["...", "Mm..."], "you": ["..."]})
	if not _sc.is_empty():
		src = {"her": _scg("words", "hers", []), "you": _scg("words", "yours", [])}
		if (src.her as Array).is_empty():
			src.her = src.you if not (src.you as Array).is_empty() else ["..."]
		if (src.you as Array).is_empty():
			src.you = src.her
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s%d" % [who_id, night_no])
	var dr := _cover_rect()
	# they come out of the door (Nero 11:33): centred a little under the middle of it, so the eye stays there
	var mid := dr.get_center() + Vector2(0.0, dr.size.y * 0.2)
	if _art.has("scene") and _fit().has("words"):   # a cover at the edge: the words gather in the room beside it
		mid = _fit().words
	var at := 2.2
	var n := 0
	while at + WHISPER_LIFE < _end_beat:
		var yours := n % 3 == 2
		var pool: Array = src.you if yours else src.her
		var k := (n / 3 if yours else n - n / 3) + night_no   # each list in turn, so no word repeats back to back
		var word := String(pool[k % pool.size()])
		var side := -1.0 if n % 2 == 0 else 1.0
		var off := Vector2(side * rng.randf_range(0.05, 0.4) * dr.size.x, rng.randf_range(-0.05, 0.12) * dr.size.y)   # clear of the sign
		var drift := Vector2(side * rng.randf_range(10.0, 22.0), rng.randf_range(-5.0, 3.0))   # drifting out of it
		_whispers.append({"t": at, "w": word, "p": mid + off, "d": drift, "you": yours})
		at += WHISPER_EVERY * rng.randf_range(0.85, 1.15)
		n += 1


## When the passer-by comes round the corner: early in the second phase.
func _passer_at() -> float:
	if _plan.size() < 2:
		return 2.2
	return float(_plan[1].a) - 0.3


func _in_final() -> bool:
	for p in _plan:
		if p.has("final"):
			return t >= float(p.a) and t < float(p.b) + 0.3 and not _in_slow()
	return false


## The slow bounces at the start of the fade to white, where the five waves come.
func _in_slow() -> bool:
	return not _plan.is_empty() and t >= _end_beat and t < _end_beat + _slow_n() / SLOW_TEMPO + 0.4


## Which lull we are in (0-based), or -1; and how far into it (0..1).
func _lull() -> Array:
	for i in _plan.size() - 1:
		var a: float = _plan[i].b
		var b: float = _plan[i + 1].a
		if t >= a and t < b:
			return [i, (t - a) / (b - a)]
	return [-1, 0.0]


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_rng.seed = 7 + night_no
	_make_plan()
	var others: Array = []
	for a in ADULTS:
		if a != who_id:
			others.append(a)
	_passer = others[night_no % others.size()]
	var lines: Array = PASS_LINES[_passer]
	var round_no: int = night_no / others.size()
	_line = lines[round_no % lines.size()]
	var react: Dictionary = DOOR_REACT.get(who_id, {})
	if react.has(_passer) and round_no % 2 == 0:
		_line = String(react[_passer])
	if PASSER_BY:
		_passer_tex = _load_fig(_passer, "neutral")
		_passer_tex2 = _load_fig(_passer, "flustered")
	var n: Node = get_parent()
	while n != null and _sfx == null:
		if "warm" in n and n.get("warm") != null and n.warm.get("sfx") != null:
			_sfx = n.warm.sfx
		n = n.get_parent()
	if _sfx == null:
		_sfx = preload("res://scripts/warm/warm_sfx.gd").new()
		add_child(_sfx)
		_sfx.setup(-4.0)
	if _sfx.has_method("loop_stream"):
		_sea = AudioStreamPlayer.new()
		_sea.bus = "Ambience" if AudioServer.get_bus_index("Ambience") != -1 else "Master"
		var ln := _loop_name()
		_sea.stream = _sfx.loop_stream(ln)
		_sea_base = -30.0 + float(_sfx.get("_bus_db")) + (float(_sfx.loop_gain(ln)) if _sfx.has_method("loop_gain") else 0.0)
		_sea.volume_db = _sea_base - 60.0
		add_child(_sea)
		_sea.play()
	var cs := "res://assets/place/audio/amb_chime.wav"
	if MORNING_SFX.has(who_id) and _sfx.has_method("_get_stream"):
		_sfx.call("_get_stream", MORNING_SFX[who_id])   # made now, so the morning never waits on it
		_sfx.call("_get_stream", THUD_OF.get(who_id, "bump"))
	elif ResourceLoader.exists(cs):
		_chime = AudioStreamPlayer.new()
		_chime.bus = "Sound" if AudioServer.get_bus_index("Sound") != -1 else "Master"
		_chime.stream = load(cs)
		_chime.volume_db = -16.0   # the morning bell, a little softer (Nero 9 Dec 00:02)
		add_child(_chime)
	if reduced:
		t = 2.0


func _morning_line() -> String:
	if String(_sc.get("morning_log", "")) != "":
		return String(_sc.morning_log)
	var m = MORNING_LINES.get(who_id, "Ship's log, 06:15. Nothing to report. Everything to report.")
	if m is Array:
		return String((m as Array)[night_no % (m as Array).size()])
	return String(m)


func _load_fig(id: String, mood: String) -> Texture2D:
	var p := "res://assets/figures/%s_%s.png" % [id, mood]
	if not ResourceLoader.exists(p):
		p = "res://assets/figures/%s_neutral.png" % id
	return load(p) as Texture2D


func _f(f: Font) -> Font:
	return f if f else ThemeDB.fallback_font


## Beats per second: their own rhythm, faster each phase, silent in the lulls, then it stops dead before the morning.
func _tempo() -> float:
	for p in _plan:
		if t >= p.a and t < p.b:
			var k := (t - float(p.a)) / (float(p.b) - float(p.a))
			var tp := lerpf(p.lo, p.hi, k)
			if String(_ry.get("move", "")) == "flicker" and k < 0.6 and not p.has("final") and not p.has("slow"):
				tp *= 0.75 + 0.5 * absf(sin(t * 3.7))     # uneven at first, then it steadies
			return tp
	return 0.0


func resume() -> void:
	_paused = false


func _process(delta: float) -> void:
	if _plan.is_empty():
		_make_plan()
	if _paused:
		return
	if not _ts.is_empty() and not _ts_done and t + delta >= TALK_AT:
		t = maxf(t, TALK_AT)
		_hold_talk(true)
		queue_redraw()
		return
	if not _te.is_empty() and not _te_done and t + delta >= _morning + TALK_END_AT:
		t = _morning + TALK_END_AT
		_hold_talk(false)
		queue_redraw()
		return
	if hold_morning and not _held and t + delta >= _morning - 0.05:
		t = _morning - 0.05
		_held = true
		_paused = true
		queue_redraw()
		before_morning.emit()
		return
	var was_morning := t >= _morning
	t += delta
	var tempo := _tempo()
	if tempo > 0.0:
		_last_tempo = tempo
	# the lulls keep moving too (Nero 23:03: "the bounce doesn't need to stop during balloons"): slower and gentler
	var in_lull := tempo == 0.0 and t > 1.0 and t < _end_beat
	# into the white the bounce carries on, slowing and settling, so the heart waves can land on its low points (23:39)
	var wu := (t - _end_beat) / _white_s()
	var in_white := wu >= 0.0 and wu < 0.95
	# into the white: five slow bounces, one a second (the waves), then settling slower still
	var slow_end := _slow_n() / SLOW_TEMPO / _white_s()
	var white_t := SLOW_TEMPO if wu < slow_end else SLOW_TEMPO * lerpf(1.0, 0.6, (wu - slow_end) / maxf(0.95 - slow_end, 0.01))
	var move_t := tempo if tempo > 0.0 else (_last_tempo if in_lull else (white_t if in_white else 0.0))
	# a softer up and down (Nero 22:56): the motion eases in and out of each phase and keeps rolling while it settles
	var aim := 1.0 if tempo > 0.0 else (1.0 if in_lull else (lerpf(0.9, 0.15, wu / 0.95) if in_white else 0.0))
	_soft = lerpf(_soft, aim, 1.0 - exp(-delta / 0.45))
	if move_t > 0.0 or _soft > 0.01:
		_beat_t += delta * (move_t if move_t > 0.0 else _last_tempo * 0.8)
		if _beat_t >= 1.0:   # the screen is at its lowest here: the hearts come out on it
			_beat_t -= 1.0
			if move_t > 0.0:
				_beat = 1.0 if (tempo > 0.0 or in_lull) else 0.8
				if _in_slow() and _waves < _slow_n():
					_wave_burst()    # the slow phase: one wave of many hearts on each low point (Nero 9 Dec 09:41)
				elif not in_white:
					var n := (2.0 + move_t) * (0.6 + 0.8 * fullness) * 1.3 * float(_scg("hearts", "per_bounce", 1.0))
					# the phases and the quiets between them alike (Nero 11:24): more hearts, pushed out hard on the thud
					if (tempo > 0.0 or in_lull) and not _in_final():
						_puff(int(round(n * PHASE_HEARTS)), false, PHASE_PUSH)
					else:
						_puff(int(round(n)))
				_sgv += _rng.randf_range(-1.0, 1.0) * 0.3 * (0.5 + 0.5 * _soft)   # each bump nudges the sign a little
				var grow := clampf((t - 1.0) / maxf(_end_beat - 1.0, 0.1), 0.0, 1.0)
				var st := clampf(_soft * (0.55 + 0.45 * grow), 0.0, 1.0)
				_beat_at = t
				beat.emit(st, move_t, _in_final())
				_bounce_sound(st, move_t)
	_wave = (0.5 - 0.5 * cos(TAU * _beat_t)) * _soft
	_beat = maxf(0.0, _beat - delta * 3.0)
	# the sign hangs from its hook: a light, damped pendulum with its own slow swing, whatever the rhythm
	var w0 := TAU * 0.8
	_sgv += (-w0 * w0 * _sg - 2.0 * 0.16 * w0 * _sgv) * delta
	_sg = clampf(_sg + _sgv * delta, -0.09, 0.09)
	# a wave that found no low point in time still comes (reduced motion)
	while not _plan.is_empty() and _waves < _slow_n() and t >= _end_beat + (_waves + 1.0) / SLOW_TEMPO + 0.25:
		_wave_burst()
	_sea_level(delta)
	for h in _hearts:
		h.age += delta
		h.p += h.v * delta
		h.v.y -= 30.0 * delta
		h.v.x *= 0.985
	_hearts = _hearts.filter(func(h): return h.age < h.life)
	for b in _bits:
		b.age += delta
		b.p += b.v * delta
		b.v *= 0.97
		b.r += delta * 3.0
	_bits = _bits.filter(func(b): return b.age < b.life)
	if not was_morning and t >= _morning:
		if MORNING_SFX.has(who_id) and _sfx:
			_sfx.play(MORNING_SFX[who_id])     # their own morning sound, in place of the bell
		elif _chime:
			_chime.play()
	if t >= _dur:
		_finish()
	queue_redraw()


## The bounce's sound (Nero 22:59, reworked 23:25 and 23:39): on every bump a warm, muffled "bend" (a bed part
## giving under weight) and a soft "flick" that starts low, repeats on one note through a phase, and steps up a
## little each phase. Scaled by the bump and how full tonight is. Code-made (warm_sfx), modest levels; Nero
## checks the volume on his PC.
func _phase_no() -> int:
	var k := 0
	for p in _plan:
		if t >= float(p.a):
			k = int(p.k)
	return k


func _bounce_sound(st: float, tempo: float) -> void:
	if _sfx == null:
		return
	# their own thud, as loud as their own bounce is deep (Nero 00:06): measured against Aria's at the same moment,
	# so Aria's stays exactly as in v7 and a taller bounce (Clem) lands heavier, a smaller one (Delia) lighter
	var depth := clampf(_depth() / _depth(0.8), 0.7, 1.5)
	var g := linear_to_db(clampf((0.35 + 0.65 * st) * (0.7 + 0.3 * fullness) * depth, 0.05, 1.3))
	_sfx.play(String(THUD_OF.get(who_id, "bump")), 1.0 + 0.03 * tempo + _rng.randf_range(-0.03, 0.03), g)
	if PAT:   # a soft slap on the wrist under the thud (Nero 10:47); their own thud stays on top, unchanged
		_sfx.play("pat", 1.0 + _rng.randf_range(-0.05, 0.05), g)
	# Nero 23:47: the flick goes; the thud alone, so the words can be read


## How tall their bounce is right now (pixels at the low point): their own lift, fuller nights higher, growing
## through the night; the last phase is the same medium bounce for everyone. The thud reads the same number.
func _lift(own := -1.0) -> float:
	if _in_slow():
		return SLOW_LIFT
	if own < 0.0 and not _sc.is_empty():   # a scene's own strength per phase (the last row's after the end)
		var st := float((_plan[0] as Dictionary).get("st", 1.0)) if not _plan.is_empty() else 1.0
		for p in _plan:
			if t >= float(p.a) and t < float(p.b) + (0.3 if p.has("final") else 0.0):
				st = float(p.get("st", st))
		return st
	if _in_final():
		return 1.0
	return (float(_ry.get("lift", 1.0)) if own < 0.0 else own) * (0.6 + 0.8 * fullness)


func _depth(own := -1.0) -> float:
	var grow := clampf((t - 1.0) / maxf(_end_beat - 1.0, 0.1), 0.0, 1.0)
	if _in_slow() and own < 0.0:
		return (18.0 + 14.0 * grow) * SLOW_LIFT * 0.8   # the slow bounces: soft (Nero 10:47)
	return (18.0 + 14.0 * grow) * (0.6 + 0.4 * _lift(own))


## Their quiet background: their own, or trickling water at the hot springs.
func _loop_name() -> String:
	if place == "springs":
		return "spring"
	return String(LOOP_OF.get(who_id, "sea"))


## One wave: all at once, from where they are; five of them, swelling to the third and falling away (a bell).
func _wave_burst() -> void:
	var look: Dictionary = WAVE_LOOK[mini(_waves, WAVE_LOOK.size() - 1)]
	_waves += 1
	var own: Color = _c2()
	for i in int(_scg("hearts", "per_wave", look.n)):
		var o := _spawn_at(true) if _has_spawn() else (_side_opening(i % 2 == 0) if i % 3 != 0 else _opening())   # two in three out of the sides (Nero 10:47)
		var col := own if _rng.randf() < float(look.mix) else _c1()
		_hearts.append({"p": o[0], "v": o[1] * float(look.up) + Vector2(0, -40), "age": 0.0, "life": _rng.randf_range(1.3, 1.9),
			"s": _rng.randf_range(look.s[0], look.s[1]), "c": col, "over": true})


## Nero 23:47 (idea 3): a very quiet sea outside, under the whole night, so the pauses feel warm. Code-made loop.
var _sea: AudioStreamPlayer = null
func _sea_level(delta: float) -> void:
	if _sea == null:
		return
	var aim := 1.0
	if t < 1.5:
		aim = t / 1.5
	elif t > _morning:
		aim = maxf(0.0, 1.0 - (t - _morning) / 2.0)
	var cur := db_to_linear(_sea.volume_db - _sea_base)
	_sea.volume_db = _sea_base + linear_to_db(maxf(lerpf(cur, aim, 1.0 - exp(-delta / 0.4)), 0.0001))
var _sea_base := -30.0


func _puff(n: int, over := false, push := 1.0) -> void:
	for i in n:
		var col: Color = _c2() if _rng.randf() < 0.5 else _c1()
		var o := _spawn_at(false)
		_hearts.append({"p": o[0], "v": o[1] * (1.25 if over else 1.0) * push, "age": 0.0,
			"life": _rng.randf_range(1.6, 2.6) if over else _rng.randf_range(1.2, 2.2), "s": _rng.randf_range(9, 18) if over else _rng.randf_range(7, 15),
			"c": col, "over": over})
	# the place's own particles come too, always on top of the hearts (Nero 22:37), never instead of them
	var kind := String(_v.get("bits", ""))
	if kind != "" and not reduced:
		for i in maxi(1, n / 2):
			var o := _opening()
			var up := -40.0 if kind in ["smoke", "steam", "sparks", "notes"] else 20.0
			_bits.append({"p": o[0], "v": o[1] + Vector2(0, up), "age": 0.0, "life": _rng.randf_range(0.9, 1.8),
				"s": _rng.randf_range(3, 8) * (2.4 if kind in ["smoke", "steam"] else 1.0), "r": _rng.randf_range(0, TAU), "k": kind})


## Where things come out of the cover: [position, velocity]. Hearts always come from where they are (Nero 22:35):
## the gap at the bottom, a small opening (the keyhole, a seam, the vent) and the side.
func _fit() -> Dictionary:
	return NIGHT_FIT.get("%s_%s" % [who_id, place], {})


func _cover_rect() -> Rect2:
	if _art.has("scene"):
		var bx = _scg("art", "door_box", [])
		if bx is Array and (bx as Array).size() == 4:
			return Rect2(float(bx[0]), float(bx[1]), float(bx[2]), float(bx[3]))
		return NIGHT_FIT.get("%s_%s" % [who_id, place], {}).get("cover", DOOR)
	return DOOR


func _opening() -> Array:
	var dr := _cover_rect()
	var cover := String(_v.get("cover", "door"))
	var roll := _rng.randf()
	var at := Vector2(_rng.randf_range(dr.position.x + 20, dr.end.x - 20), dr.end.y + 2)
	var v := Vector2(_rng.randf_range(-90, 90), _rng.randf_range(-40, -110))
	match cover:
		"steam", "water":   # out of the top of the cloud, or through the spray at the foot of the falls
			if roll > 0.5:
				at = Vector2(_rng.randf_range(dr.position.x + 30, dr.end.x - 30), dr.position.y + _rng.randf_range(10, 80))
				v = Vector2(_rng.randf_range(-50, 50), _rng.randf_range(-120, -60))
			return [at, v]
		"cloth":            # under the hem, and out of the seam down the middle
			if roll > 0.7:
				at = Vector2(dr.get_center().x + _rng.randf_range(-6, 6), _rng.randf_range(dr.position.y + 120, dr.end.y - 40))
				v = Vector2(_rng.randf_range(-70, 70), _rng.randf_range(-60, 0))
			return [at, v]
	if roll > 0.82:       # the keyhole, under the handle (a slat gap on a shutter)
		at = dr.position + Vector2(dr.size.x - 40, 262)
		if cover == "door" and _art.has("door") and not _art.has("scene"):
			at = PAINTED_DOOR.position + PAINTED_DOOR.size * PAINTED_KNOB + Vector2(0, 16)
		v = Vector2(_rng.randf_range(10, 80), _rng.randf_range(-60, 10))
	elif roll > 0.64:     # the crack on the hinge side
		at = Vector2(dr.position.x - 2, _rng.randf_range(dr.position.y + 40, dr.end.y - 60))
		v = Vector2(_rng.randf_range(-80, -20), _rng.randf_range(-50, 10))
	return [at, v]


## A scene's own heart spawn points (Night Scene Maker, Nero 9 Dec 12:24): a spot or strip, a direction and spread in
## degrees (0 right, -90 up), a speed range, and a share of the hearts on each bounce and in each wave.
func _has_spawn() -> bool:
	return (_sc.get("spawn", []) as Array).size() > 0


func _spawn_at(wave: bool) -> Array:
	if not _has_spawn():
		return _opening()
	var key := "wave_share" if wave else "bounce_share"
	var tot := 0.0
	for h in _sc.spawn:
		tot += maxf(0.0, float(h.get(key, 0.0)))
	if tot <= 0.0:
		return _opening()
	var r := _rng.randf() * tot
	var pick: Dictionary = _sc.spawn[0]
	for h in _sc.spawn:
		r -= maxf(0.0, float(h.get(key, 0.0)))
		if r <= 0.0:
			pick = h
			break
	var a := deg_to_rad(float(pick.get("direction", -90.0)) + _rng.randf_range(-0.5, 0.5) * float(pick.get("spread", 60.0)))
	var sp := _rng.randf_range(float(pick.get("speed_min", 40.0)), float(pick.get("speed_max", 110.0)))
	var at := Vector2(float(pick.get("x", 640.0)) + _rng.randf() * float(pick.get("w", 0.0)), float(pick.get("y", 600.0)) + _rng.randf() * float(pick.get("h", 0.0)))
	return [at, Vector2(cos(a), sin(a)) * sp]


## Out of either side of the cover: the hinge side or the latch side, all the way up, drifting outward.
func _side_opening(left: bool) -> Array:
	var dr := _cover_rect()
	var x := dr.position.x - 2 if left else dr.end.x + 2
	var at := Vector2(x, _rng.randf_range(dr.position.y + 30, dr.end.y - 30))
	var v := Vector2(_rng.randf_range(20, 90) * (-1.0 if left else 1.0), _rng.randf_range(-70, 0))
	return [at, v]


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		_skip()


func _unhandled_key_input(e: InputEvent) -> void:
	if e.pressed and not e.echo and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		get_viewport().set_input_as_handled()
		_skip()


func _skip() -> void:
	if _paused:
		return
	if t < _morning:
		t = _morning
		_ts_done = true
	elif not _te.is_empty() and not _te_done:
		t = maxf(t, _morning + TALK_END_AT - 0.01)
	else:
		_finish()


func _finish() -> void:
	if _done:
		return
	_done = true
	finished.emit()
	queue_free()


func _draw_one_heart(h: Dictionary) -> void:
	var k: float = h.age / h.life
	var c: Color = h.c
	draw_colored_polygon(_heart(h.p, h.s * (0.6 + 0.6 * minf(k * 4.0, 1.0))), Color(c, 1.0 - k))


func _heart(c: Vector2, s: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 24:
		var a := TAU * i / 24.0
		var x := 16.0 * pow(sin(a), 3)
		var y := -(13.0 * cos(a) - 5.0 * cos(2 * a) - 2.0 * cos(3 * a) - cos(4 * a))
		pts.append(c + Vector2(x, y) * s / 16.0)
	return pts


func _draw() -> void:
	var morning := clampf((t - _morning) / 0.8, 0.0, 1.0)
	# the whole screen bounces with the door (Nero: yes to screen bounce), in their own way
	var lift := _lift()
	var move := String(_ry.get("move", "high"))
	if _in_final() or _in_slow():   # the same ending for everyone: fast, medium bounces, then the slow waves
		move = "high"
	# bigger and softer (Nero 22:56): one smooth rise and fall per beat, never a jolt
	var bounce := 0.0 if reduced else -_wave * _depth()   # Nero 23:28: a bit more bounce
	var side := 0.0
	if not reduced and move == "sway":
		side = sin(PI * _beat_t) * 6.0 * lift * _soft
	var squash := 1.0 if reduced else 1.0 + _wave * (0.016 if move == "low" else 0.008)
	var shift := Vector2(640 * (1.0 - squash) + side, 360 * (1.0 - squash) + bounce)
	draw_set_transform(shift, 0.0, Vector2(squash, squash))
	_draw_set(morning)
	_draw_cover(morning, shift, squash)
	# hearts puffing out from under the door
	for h in _hearts:
		if not bool(h.get("over", false)):
			_draw_one_heart(h)
	for bt in _bits:
		_draw_bit(bt)
	# the passer-by: walks in during the second phase, freezes, backs away (before the lull's talk)
	var p0 := _passer_at()
	if PASSER_BY and _passer_tex and t > p0 and t < p0 + 3.8:
		var x := 0.0
		var flustered := false
		var u := t - p0
		if u < 1.1:
			x = lerpf(-260.0, 120.0, u / 1.1)
		elif u < 2.2:
			x = 120.0
			flustered = true
		else:
			x = lerpf(120.0, -300.0, clampf((u - 2.2) / 1.6, 0.0, 1.0))
			flustered = true
		var walk := 0.0 if (reduced or (u > 1.1 and u < 2.2)) else absf(sin(t * 9.0)) * -8.0
		var tex: Texture2D = _passer_tex2 if flustered else _passer_tex
		var h := 520.0
		var w := h * tex.get_width() / tex.get_height()
		draw_texture_rect(tex, Rect2(Vector2(x, 600 - h + walk), Vector2(w, h)), false)
		if u > 1.15 and u < 3.0:
			var bf := _f(font_hand)
			var bubble := Rect2(Vector2(x + w * 0.45, 92), Vector2(360, 86))
			draw_rect(bubble, Color(1, 1, 1, 0.92))
			draw_rect(bubble, Color("#e46b8a"), false, 2.0)
			draw_multiline_string(bf, bubble.position + Vector2(14, 34), _line, HORIZONTAL_ALIGNMENT_LEFT, 334, 24, 2, Color("#2b1d2e"))
			if u < 1.6:
				draw_string(_f(font_title), Vector2(x + w * 0.5, 86), "!", HORIZONTAL_ALIGNMENT_LEFT, -1, 48, Color("#e46b8a"))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# their pajama "before" picture holds for a moment, then the door closes on it (art desk, modest, optional)
	if _art.has("before") and t < 2.6 and not reduced:
		draw_texture_rect(_art.before, Rect2(0, 0, 1280, 720), false, Color(1, 1, 1, 1.0 - clampf((t - 1.8) / 0.8, 0.0, 1.0)))
	_draw_whispers()
	# the slow fade to white after the last beat, easing back into a warm morning
	var white := clampf((t - _end_beat) / _white_s(), 0.0, 1.0)
	if white > 0.0:
		white = 1.0 - (1.0 - white) * (1.0 - white)   # comes up early, then settles (Nero 11:13)
		draw_rect(Rect2(0, 0, 1280, 720), Color(1, 1, 1, white * (1.0 - 0.8 * morning)))
	# the waves of hearts float on top of everything (the slow phase before the white, and on into it)
	for h in _hearts:
		if bool(h.get("over", false)):
			_draw_one_heart(h)
	if white > 0.0:
		_draw_moment_words(white, t - _end_beat - _white_s())
	# then down to black: their good night, before the morning comes up
	var black := clampf((t - _end_beat - _white_s()) / 1.1, 0.0, 1.0)
	if black > 0.0:
		black = black * black * (3.0 - 2.0 * black)
		draw_rect(Rect2(0, 0, 1280, 720), Color(0.03, 0.02, 0.04, black * (1.0 - morning)))
		_draw_white_words(black, morning)
	# morning: warm light and the Ship's Log line
	if morning > 0.0:
		if _art.has("after"):   # their pajama "after" picture: morning light, asleep under the quilt
			draw_texture_rect(_art.after, Rect2(0, 0, 1280, 720), false, Color(1, 1, 1, morning))
		draw_rect(Rect2(0, 0, 1280, 720), Color(1.0, 0.85, 0.55, 0.18 * morning))
		var ca := morning if _te.is_empty() else (clampf((t - _te_done_at) / 0.8, 0.0, 1.0) if _te_done else 0.0)
		var card := Rect2(240, 560, 800, 120)
		draw_rect(card, Color(0.96, 0.91, 0.83, 0.95 * ca))
		draw_rect(card, Color(0.89, 0.42, 0.54, ca), false, 3.0)
		draw_multiline_string(_f(font_hand), card.position + Vector2(24, 44), _morning_line(), HORIZONTAL_ALIGNMENT_LEFT, 752, 26, 3, Color(0.17, 0.11, 0.18, ca))
	elif t < 2.4 and not _talking and (_ts.is_empty() or _ts_done):
		var bf2 := _f(font_hand)
		draw_string(bf2, Vector2(0, 680), String(_sc.get("opening", _v.get("open", NightPlaces.ORIGINAL.open))), HORIZONTAL_ALIGNMENT_CENTER, 1280, 26, Color(1, 0.93, 0.85, 1.0 - clampf((t - 2.0) / 0.4, 0.0, 1.0)))


## Between two phases: their line drifts up out of the gap under the door, then yours.
## In the moment, as it all goes white (Nero 8 Dec 23:07): close, shy and never explicit. One pair a night, in turn.
const MOMENT_LINES := {
	"aria": [["...Don't let go.", "I won't."], ["I'm not hosting. I'm just... here.", "Me too."],
		["Your name. I only wanted to say it.", "Say it again."]],
	"delia": [["...Listen. That's us.", "I hear it."], ["Stay. Right there. Don't move.", "I'm here."],
		["Everything's quiet. Except you.", "Except you."]],
	"clem": [["No jokes. Just... this.", "Just this."], ["Don't let go. That's not a bit.", "I know."],
		["I'm not hiding anything. Not one thing.", "I see you."]],
	"charlotte": [["...Hold on to me.", "Always."], ["Small flame. ...No. Not small.", "I know."],
		["Not too warm? Tell me. I'd stop. I'd—", "It's perfect."], ["I meant this. All of it. On purpose.", "So did I."],
		["Nothing's on fire. I checked. ...Only me, a little.", "I'll allow it."]],
	"mara": [["Don't let go. I'm... I'm still.", "I've got you."], ["Say my name. Quietly.", "Mara."],
		["This. This is the quiet.", "Stay in it."]],
}


## Their good night, on the black after the white, before the morning (Nero 23:06-23:07). One pair a night, in turn.
const WHITE_LINES := {
	"aria": [["...Good night, then. Properly, this time.", "Good night, Aria."], ["Don't let me set an alarm.", "I hid it."],
		["Thank you for staying. I mean it.", "I know."]],
	"delia": [["Listen. ...Nothing. Just us.", "Just us."], ["Wake me for the dawn round. ...Or don't.", "I won't."],
		["You're in tune. I checked.", "Go to sleep."]],
	"clem": [["That's not going on the board.", "Promise."], ["Same time tomorrow? ...I'm asking properly.", "Same time."],
		["Don't tell anyone I'm happy. Ruins my cover.", "Your secret."]],
	"charlotte": [["The candle's out. I didn't do that. ...Did you?", "Good night."], ["Don't move. You're warm. I mean— stay.", "Staying."],
		["Tell me in the morning if I snore. Gently.", "Gently."], ["There's a slip for the jar in the morning. A good one.", "Read it to me."],
		["Good night. ...I wanted to say it first. That's all.", "Good night, Charlotte."]],
	"mara": [["I'm smiling. In the dark. You can't see it. I am.", "I can tell."], ["Rule four: stay.", "Best rule yet."],
		["Wake me if I steal the blanket.", "You will."]],
}


## The good-night pair on the black: theirs once the black has settled, yours a beat later; both go with the morning.
func _draw_white_words(black: float, morning: float) -> void:
	var lines: Array = WHITE_LINES.get(who_id, [])
	if not _sc.is_empty():
		lines = [[String(_scg("good_night", "hers", "")), String(_scg("good_night", "yours", ""))]]
	if lines.is_empty() or black < 0.9:
		return
	var pair: Array = lines[night_no % lines.size()]
	var f := _f(font_hand)
	var s := t - _end_beat - _white_s() - 1.1      # seconds on black
	var fade := 1.0 - clampf(morning / 0.5, 0.0, 1.0)
	for j in 2:
		var a := clampf((s - (0.2 if j == 0 else 1.2)) / 0.5, 0.0, 1.0) * fade
		if a <= 0.0:
			continue
		var col: Color = _c2().lightened(0.25) if j == 0 else Color("#b8c6e0")
		draw_string(f, Vector2(0, 330 + j * 64), String(pair[j]), HORIZONTAL_ALIGNMENT_CENTER, 1280, 34, Color(col, a))
	# their last word, alone, once the pair has settled (Nero 00:05, idea 6)
	if _last_word() != "":
		var a2 := clampf((s - 2.5) / 0.7, 0.0, 1.0) * fade
		if a2 > 0.0:
			var c2: Color = _c2().lightened(0.45)
			draw_string(f, Vector2(0, 490), _last_word(), HORIZONTAL_ALIGNMENT_CENTER, 1280, 30, Color(c2, a2))


## The in-the-moment pair over the white: theirs as it begins, yours halfway; both melt as the black comes.
func _draw_moment_words(white: float, after_white: float) -> void:
	var lines: Array = MOMENT_LINES.get(who_id, [])
	if not _sc.is_empty():
		lines = [[String(_scg("fade_to_white", "words1", "")), String(_scg("fade_to_white", "words2", ""))]]
	if lines.is_empty():
		return
	var pair: Array = lines[night_no % lines.size()]
	var f := _f(font_hand)
	var gone := 1.0 - clampf(after_white / 0.6, 0.0, 1.0)
	for j in 2:
		var a := clampf((white - (0.08 if j == 0 else 0.42)) / 0.2, 0.0, 1.0) * gone
		if a <= 0.0:
			continue
		var col: Color = _c2().darkened(0.45) if j == 0 else Color("#5a6a8a")
		draw_string(f, Vector2(0, 318 + j * 64), String(pair[j]), HORIZONTAL_ALIGNMENT_CENTER, 1280, 34, Color(col, a))


func _draw_whispers() -> void:
	if t >= _end_beat:
		return
	var f := _f(font_hand)
	var fs := 42
	for wd in _whispers:
		var age: float = t - float(wd.t)
		if age < 0.0 or age > WHISPER_LIFE:
			continue
		var a := clampf(age / 0.6, 0.0, 1.0) * (1.0 - clampf((age - (WHISPER_LIFE - 1.2)) / 1.2, 0.0, 1.0))
		a = a * a * (3.0 - 2.0 * a)
		var s := String(wd.w)
		var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var pos: Vector2 = wd.p + Vector2(-w * 0.5, 0.0) + (Vector2.ZERO if reduced else (wd.d as Vector2) * age)
		# a white glow that fades into the room: wide and faint outside, closer and brighter near the letters
		for g in [[30, 0.12], [20, 0.22], [11, 0.4], [5, 0.75]]:   # more white, easier to read (Nero 11:59)
			draw_string_outline(f, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, int(g[0]), Color(1, 0.98, 0.96, float(g[1]) * a))
		var col: Color = Color("#5a6a8a") if bool(wd.you) else _c2().darkened(0.45)
		draw_string(f, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(col, a))


# --- the place: where they are, and what hides them (scripts/warm/night_places.gd) -------------------------

func _draw_set(morning: float) -> void:
	if _art.has("scene"):     # their own painted place, cover closed: a little oversize so the bounce never shows an edge
		var fit := _fit()
		var night_col: Color = fit.get("night", Color(1, 1, 1))
		draw_texture_rect(_art.scene, Rect2(-40.0 + float(fit.get("shift", 0.0)), -22.5, 1360, 765), false, night_col.lerp(Color(1.0, 0.92, 0.82), morning))
		return
	match String(_v.get("set", "ship")):
		"beach":
			var sky := Color("#1d2440").lerp(Color("#f0b890"), morning * 0.7)
			draw_rect(Rect2(-40, -40, 1360, 800), sky)
			for i in 40:   # stars, fading in the morning
				var sp := Vector2(fmod(i * 197.0, 1300.0) - 10.0, fmod(i * 83.0, 300.0))
				draw_circle(sp, 1.6, Color(1, 1, 1, 0.6 * (1.0 - morning)))
			draw_circle(Vector2(1080, 110), 36.0, Color(1.0, 0.96, 0.85, 0.9 * (1.0 - morning)))
			draw_rect(Rect2(-40, 430, 1360, 120), Color("#2a4a66").lerp(Color("#5a8ab0"), morning * 0.6))
			for i in 6:
				draw_line(Vector2(-40, 450 + i * 16), Vector2(1320, 450 + i * 16 + sin(t + i) * 3.0), Color(1, 1, 1, 0.08), 2.0)
			draw_rect(Rect2(-40, 550, 1360, 210), Color("#c8a878").lerp(Color("#e8cfa0"), morning * 0.5))
		"hills":
			var sky2 := Color("#1e2232").lerp(Color("#e8c8a0"), morning * 0.7)
			draw_rect(Rect2(-40, -40, 1360, 800), sky2)
			var pts := PackedVector2Array([Vector2(-40, 360), Vector2(200, 250), Vector2(420, 330), Vector2(700, 220), Vector2(980, 320), Vector2(1320, 240), Vector2(1320, 760), Vector2(-40, 760)])
			draw_colored_polygon(pts, Color("#243028").lerp(Color("#4a6a50"), morning * 0.5))
			for i in 7:    # pines
				var x := 40.0 + i * 190.0
				draw_colored_polygon(PackedVector2Array([Vector2(x, 330), Vector2(x - 40, 470), Vector2(x + 40, 470)]), Color("#1a241e"))
			draw_rect(Rect2(-40, 590, 1360, 170), Color("#3a3a36").lerp(Color("#6a6a60"), morning * 0.5))
			for i in 5:    # warm steam over the pools
				draw_circle(Vector2(120 + i * 260, 600 + sin(t * 0.8 + i) * 6.0), 60.0, Color(1, 1, 1, 0.06))
		_:
			if _art.has("wall"):
				# the painted corridor: its skirting top (87% down) on the floor line, its own lamp on the right
				var wt: Texture2D = _art.wall
				var hd := 830.0   # just enough to reach the bottom edge, so the lamp stays in view
				var wd := hd * wt.get_width() / wt.get_height()
				draw_rect(Rect2(-60, 600, 1400, 200), Color("#2a1018"))
				draw_texture_rect(wt, Rect2(1300.0 - wd, 612.0 - 0.868 * hd, wd, hd), false, Color(1, 1, 1).lerp(Color(1.0, 0.92, 0.82), morning))
				return
			# corridor: warm wood planks, a skirting board, the floor
			var night := Color("#3b2430").lerp(Color("#8a6a52"), morning * 0.6)
			draw_rect(Rect2(-40, -40, 1360, 800), night)
			for i in 18:
				var x2 := -40.0 + i * 78.0
				draw_rect(Rect2(x2, -40, 76, 650), night.lightened(0.04 + 0.03 * float(i % 3)))
			draw_rect(Rect2(-40, 600, 1360, 160), night.darkened(0.35))
			draw_rect(Rect2(-40, 592, 1360, 10), night.darkened(0.55))
	# a warm lamp beside where they are
	var lamp := Vector2(880, 250)
	for i in 6:
		draw_circle(lamp, 130.0 - i * 20.0, Color(1.0, 0.75, 0.4, 0.05 + 0.02 * morning))
	draw_rect(Rect2(lamp + Vector2(-10, -18), Vector2(20, 30)), Color(1.0, 0.86, 0.6))
	draw_rect(Rect2(lamp + Vector2(-14, 12), Vector2(28, 6)), Color(0.55, 0.38, 0.22))


func _draw_cover(morning: float, shift: Vector2, squash: float) -> void:
	if _art.has("scene"):     # the cover is in the painting: only the warm light at its foot and the sign
		var cr := _cover_rect()
		for i in 4:
			draw_rect(Rect2(cr.position.x - i * 14, cr.end.y + i * 6 - 4, cr.size.x + i * 28, 6), Color(1.0, 0.7, 0.4, (0.16 - i * 0.03) * (0.6 + _beat)))
		var fit: Dictionary = NIGHT_FIT.get("%s_%s" % [who_id, place], {})
		var hk: Vector2 = fit.get("hook", cr.position + Vector2(cr.size.x - 40, 240))
		var sh = _scg("art", "sign_hook", [])
		if sh is Array and (sh as Array).size() == 2:
			hk = Vector2(float(sh[0]), float(sh[1]))
		_draw_sign(morning, shift, squash, hk, true)
		return
	var rattle := 0.0 if reduced else sin(t * 40.0) * 0.8 * _beat
	var d := Rect2(DOOR.position + Vector2(rattle, 0), DOOR.size)
	var tint := Color(String(_v.get("tint", "#6b4630")))
	var glow := Color(1.0, 0.72, 0.42, 0.55 + 0.45 * _beat)
	match String(_v.get("cover", "door")):
		"cloth":     # an awning, a curtain, a coat, a tent: heavy cloth, never see-through, swaying with the beat
			var sway := 0.0 if reduced else sin(t * (2.0 + _tempo())) * (6.0 + 14.0 * _beat)
			draw_rect(Rect2(d.position.x - 30, d.position.y - 24, d.size.x + 60, 22), tint.darkened(0.45))
			var poly := PackedVector2Array([d.position + Vector2(-10, 0), d.position + Vector2(d.size.x + 10, 0)])
			for i in 9:
				var x := d.end.x + 10.0 - i * (d.size.x + 20.0) / 8.0
				poly.append(Vector2(x + sway * (0.4 + 0.6 * float(i % 2)), d.end.y + (8.0 if i % 2 == 0 else -2.0)))
			draw_colored_polygon(poly, tint)
			for i in 6:   # folds
				var x3 := d.position.x + 20.0 + i * (d.size.x - 40.0) / 5.0
				draw_line(Vector2(x3, d.position.y), Vector2(x3 + sway * 0.6, d.end.y - 4), tint.darkened(0.25), 4.0)
			draw_line(Vector2(d.get_center().x, d.position.y + 100), Vector2(d.get_center().x + sway * 0.5, d.end.y), tint.darkened(0.5), 3.0)
			draw_rect(Rect2(d.position.x, d.end.y, d.size.x, 6), glow)
		"shutter":   # wooden slats, closed tight
			draw_rect(d.grow(14), tint.darkened(0.55))
			draw_rect(d, tint.darkened(0.15))
			for i in 14:
				var y := d.position.y + 8.0 + i * (d.size.y - 16.0) / 14.0
				draw_rect(Rect2(d.position.x + 6, y, d.size.x - 12, (d.size.y - 16.0) / 14.0 - 4.0), tint.lightened(0.06 * float(i % 2)))
			draw_rect(Rect2(d.position.x + 8, d.end.y - 4, d.size.x - 16, 6), glow)
		"steam":     # a bath hut's plank wall, the doorway lost in thick steam
			draw_rect(d.grow(40), tint.darkened(0.35))
			for i in 8:
				draw_rect(Rect2(d.position.x - 40 + i * 45, d.position.y - 40, 43, d.size.y + 80), tint.darkened(0.25 + 0.05 * float(i % 2)))
			draw_rect(Rect2(d.position.x + 90, d.position.y - 34, 100, 16), Color(1.0, 0.8, 0.5, 0.5 + 0.4 * _beat))   # the roof vent
			for i in 26:   # opaque cloud: you see steam, never what is in it
				var c := d.position + Vector2(fmod(i * 61.0, d.size.x), fmod(i * 113.0, d.size.y))
				var r := 70.0 + fmod(i * 17.0, 40.0) + (0.0 if reduced else sin(t * 1.5 + i) * 6.0 + _beat * 6.0)
				draw_circle(c, r, Color(0.96, 0.94, 0.92, 0.9))
			draw_rect(Rect2(d.position.x, d.end.y, d.size.x, 6), glow)
		"water":     # a waterfall: thick white water; nothing shows through it
			draw_rect(d.grow(30), Color("#3a4a50"))
			draw_rect(d, Color("#dfeef4"))
			for i in 22:
				var x4 := d.position.x + 6.0 + i * (d.size.x - 12.0) / 22.0
				var off := fmod(t * (220.0 + 60.0 * _beat) + i * 37.0, 80.0)
				draw_line(Vector2(x4, d.position.y + off - 80.0), Vector2(x4, d.end.y), Color(1, 1, 1, 0.55), 3.0)
			draw_rect(Rect2(d.position.x - 40, d.end.y - 20, d.size.x + 80, 40), Color("#a8c8d8"))
			for i in 10:
				draw_circle(Vector2(d.position.x + i * d.size.x / 9.0, d.end.y - 10), 18.0 + _beat * 8.0, Color(1, 1, 1, 0.8))
		_:           # the door
			if _art.has("door"):
				var pd := Rect2(PAINTED_DOOR.position + Vector2(rattle, 0), PAINTED_DOOR.size)
				draw_texture_rect(_art.door, pd, false)
				draw_rect(Rect2(pd.position.x + 22, pd.end.y - 8, pd.size.x - 44, 6), Color(1.0, 0.72, 0.42, 0.25 + 0.55 * _beat))
				for i in 4:
					draw_rect(Rect2(pd.position.x - i * 14, pd.end.y + i * 6, pd.size.x + i * 28, 6), Color(1.0, 0.7, 0.4, (0.12 - i * 0.025) * (0.6 + _beat)))
				_draw_sign(morning, shift, squash, pd.position + pd.size * PAINTED_HOOK, true)
				return
			draw_rect(d.grow(14), Color("#2a1a14"))
			draw_rect(d, tint)
			draw_rect(Rect2(d.position + Vector2(24, 26), Vector2(d.size.x - 48, 170)), tint.lightened(0.08))
			draw_rect(Rect2(d.position + Vector2(24, 226), Vector2(d.size.x - 48, 190)), tint.lightened(0.08))
			draw_rect(Rect2(d.position.x + 8, d.end.y - 4, d.size.x - 16, 6), glow)
			for i in 4:
				draw_rect(Rect2(d.position.x - 10 - i * 14, d.end.y + 2 + i * 6, d.size.x + 20 + i * 28, 6), Color(1.0, 0.7, 0.4, (0.12 - i * 0.025) * (0.6 + _beat)))
			draw_circle(d.position + Vector2(d.size.x - 40, 240), 11.0, Color("#d9b46a"))
	_draw_sign(morning, shift, squash, d.position + Vector2(d.size.x - 40, 240), false)


## The sign, swinging from the handle (code-drawn door) or the brass hook (painted door). The painted card is used
## for the classic DO NOT DISTURB / GOOD MORNING; any other words go on the code-drawn card.
func _draw_sign(morning: float, shift: Vector2, squash: float, knob: Vector2, painted: bool) -> void:
	var lines: Array = _v.get("sign", []) if morning < 0.5 else _v.get("morning", [])
	if lines.is_empty():
		return
	var swing := 0.0 if reduced else _sg
	draw_set_transform(shift + knob * squash, swing, Vector2(squash, squash))
	var classic: bool = (_v.get("sign", []) as Array) == ["DO NOT", "DISTURB"]
	var face: String = "dnd" if morning < 0.5 else "gm"
	if painted and classic and _art.has(face):
		var st: Texture2D = _art[face]
		var sw := 172.0
		var sh := sw * st.get_height() / st.get_width()
		draw_texture_rect(st, Rect2(-sw / 2.0, -8.0, sw, sh), false)
		draw_set_transform(shift, 0.0, Vector2(squash, squash))
		return
	draw_line(Vector2.ZERO, Vector2(-34, 36), Color("#d9c7a0"), 2.0)
	draw_line(Vector2.ZERO, Vector2(34, 36), Color("#d9c7a0"), 2.0)
	var tf := _f(font_title)
	var w := 140.0
	for l in lines:
		w = maxf(w, tf.get_string_size(String(l), HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x + 24.0)
	var sign := Rect2(-w / 2.0, 36, w, 74)
	draw_rect(sign, Color("#f5e9d4") if morning < 0.5 else Color("#fff3d6"))
	draw_rect(sign, Color("#e46b8a"), false, 3.0)
	draw_string(tf, Vector2(-w / 2.0, 66), String(lines[0]), HORIZONTAL_ALIGNMENT_CENTER, w, 20, Color("#2b1d2e"))
	if lines.size() > 1:
		draw_string(tf, Vector2(-w / 2.0, 94), String(lines[1]), HORIZONTAL_ALIGNMENT_CENTER, w, 20, Color("#e46b8a"))
	draw_set_transform(shift, 0.0, Vector2(squash, squash))


func _draw_bit(b: Dictionary) -> void:
	var k: float = b.age / b.life
	var c: Color = BIT_COL.get(b.k, Color.WHITE)
	var a := 1.0 - k
	var p: Vector2 = b.p
	match String(b.k):
		"smoke", "steam":
			draw_circle(p, b.s * (0.6 + k), Color(c, 0.35 * a))
		"sparks":
			draw_line(p, p - (b.v as Vector2).normalized() * 7.0, Color(c, a), 2.0)
		"paper":
			draw_set_transform(p, b.r, Vector2.ONE)
			draw_rect(Rect2(-6, -4, 12, 8), Color(c, a))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"feather":
			draw_set_transform(p, b.r * 0.3, Vector2(1.0, 0.4))
			draw_circle(Vector2.ZERO, b.s, Color(c, 0.9 * a))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"shavings":
			draw_arc(p, b.s, b.r, b.r + 3.0, 8, Color(c, a), 2.0)
		"chalk":
			draw_rect(Rect2(p, Vector2(3, 3)), Color(c, a))
		"notes":    # a little music note: Delia's chimes and forks
			draw_set_transform(p, sin(b.r + b.age * 3.0) * 0.25, Vector2.ONE)
			draw_circle(Vector2.ZERO, 3.6, Color(c, a))
			draw_line(Vector2(3.2, 0), Vector2(3.2, -13), Color(c, a), 1.6)
			draw_line(Vector2(3.2, -13), Vector2(8, -9), Color(c, a), 1.6)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		_:
			draw_circle(p, b.s * 0.5, Color(c, 0.8 * a))
