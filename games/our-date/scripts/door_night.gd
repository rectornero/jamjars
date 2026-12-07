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

signal finished

var reduced := false
var who := ""          # the date's display name
var who_id := ""       # the date
var night_no := 0      # which night together this is (picks the passer-by and the joke)
var fullness := -1.0   # 0..1: how much of their needs and closeness is met. < 0 = read it from the game's save.
var font_title: Font
var font_body: Font
var font_hand: Font

const DUR := 11.0       # the classic length (fullness 0.5 with the default rhythm comes close to it)
const MORNING := 8.4
const PHASE := 2.9      # seconds of one phase of the rhythm (stretched a little by fullness)
const LULL := 2.3       # the quiet between two phases, when the talk balloons drift out
const FINAL_TEMPO := [3.2, 4.2]   # the shared last phase: fast, medium bounces
const WHITE := 2.6      # the slow fade to white after the last beat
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
## Between phases: one soft line from them, then yours. Fluffy and a little embarrassed, never explicit.
const LULL_LINES := {
	"aria": [["Is it always this warm in here?", "Only when you're in it."], ["I forgot to say welcome.", "Say it now."],
		["Don't laugh. My hair's doing a thing.", "I like the thing."], ["Two cups was a visit. ...What's this?", "Home, I think."]],
	"matilda": [["Status report: fine. Very fine. Extremely—", "Breathe, soldier."], ["I didn't check the lock. Not once.", "I noticed."],
		["You're humming. ...Is that my song?", "Your gran's song."], ["Stay on watch with me a bit.", "All night, if you like."]],
	"clem": [["Knock knock. ...No, I forgot the rest.", "Best one yet."], ["That's a mark. On the back. You know which column.", "Mine?"],
		["My quilt has eleven colours and you're on all of them.", "That's not a joke."], ["Don't make me laugh, I'll snort.", "Snort, then."]],
	"delia": [["Flour. You've got flour... everywhere. Sorry.", "Worth it."], ["Rosa said never rush the second rise.", "We're not rushing."],
		["Your hands are warm. Like the oven. That's a compliment.", "I'll take it."], ["Five more minutes before the batch?", "Ten."]],
	"charlotte": [["Is this all right? ...Sorry. My turn to ask.", "It's all right."], ["The candle's still lit. I'm not doing that. I think.", "It's lovely."],
		["I'm out of mana. Completely. Don't go anywhere.", "Not going anywhere."], ["My beret's on your head again.", "It's mine now."]],
	"mara": [["Twenty minutes. I counted. Don't tell me I counted.", "You counted."], ["You get the side by the wall. Rule three.", "Rule three."],
		["I'm not loud. I'm happy-loud. It's different.", "I know."], ["Nadir's going to underline this. In his head.", "Let him."]],
	"wilhelm": [["My hands are too big for— oh. They're fine.", "They're perfect."], ["The kettle's whistling. Let it.", "Let it."],
		["I used to be very frightening. Ask anyone.", "You're a bear."], ["Gently. I underlined it three times.", "I read it."]],
	"martin": [["Odds I say something foolish? One in one.", "Say it anyway."], ["Bless this... no. Not appropriate. Is it?", "Probably not."],
		["Heads, you stay. ...It's always heads.", "I know."], ["The flock can wait till morning. Can't it?", "It can."]],
}
const DOOR := Rect2(500, 150, 280, 450)
const ADULTS := ["wilhelm", "martin", "matilda", "aria", "clem", "delia", "charlotte", "mara"]
const COLORS := {"aria": Color("#c9a0dc"), "matilda": Color("#7fb89a"), "wilhelm": Color("#e0894f"), "martin": Color("#b48ad8"), "clem": Color("#d0675a"),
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
		"Hedda would drop her teapot. I'm dropping mine. Elsewhere.",
		"I'll just put the chairs up. Down the other end. Loudly.",
		"Do Not Disturb. Good sign. I want one for the Long Sit.",
		"Nope. Not heckling. Not tonight. Professional courtesy.",
		"That's not a joke. That one doesn't go on the board.",
	],
	"delia": [
		"Oh! Sorry. Just... rolls. Going. With the rolls.",
		"I'll leave two on the step. For the morning. For both of you.",
		"Four o'clock's very early. Or very late. For you, it's late. Goodnight!",
		"Shh. Quiet corridor. The dough's proving next door. Nobody tell the dough.",
		"Rosa would have put this in the window. I'm not Rosa. I'm walking.",
		"End crusts on the step in the morning. They're for people you like.",
		"Hedda would say nothing, loudly. I'm saying nothing. Quietly. Gone.",
		"Over, under, breathe. ...Not you two. I meant the bread. Goodnight!",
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
## Clem's chalk, Delia's floury handprint, Charlotte's warm scorched handle, Mara's hand-wraps on the handle.
const DOOR_REACT := {
	"clem": {
		"wilhelm": "Chalk on the door handle. ...I'll make tea. Later.",
		"martin": "Two chalk marks on the frame. Not counting. Sure thing.",
		"matilda": "Chalk mark on the frame. Occupied. Rerouting.",
		"aria": "A chalk heart on the door! Not welcoming anyone! Bye!",
		"delia": "Chalk on the door frame. Two rolls on the step for the morning. Not counting them.",
		"charlotte": "Chalk on the door. One mark. ...I'm not counting. I'm not!",
		"mara": "Chalk marks on the frame! Is that a score? Don't tell me! Going!",
	},
	"delia": {
		"aria": "A floury handprint on the door! Right at hand height! Not reading into it! Bye!",
		"matilda": "Flour on the handle. Fresh. Occupied. Rerouting.",
		"wilhelm": "Smells of fresh bread out here. ...I'll make tea. For the morning. Much later.",
		"martin": "Flour on the door frame. Odds of a good breakfast: excellent. Not stopping.",
		"clem": "Floury handprint on the door. That's two marks. I'm not writing it down.",
		"charlotte": "Flour. On the door. Hmph. Not that I noticed. I didn't notice.",
		"mara": "Ooh, flour on the door! Not knocking. I'm NOT knocking. Look at me walk past.",
	},
	"charlotte": {
		"aria": "Charlotte's door is warm to touch! ...I didn't touch it! Bye!",
		"matilda": "Heat signature behind that door. Friendly. Rerouting.",
		"wilhelm": "The door's warm. ...I'll make chamomile. For later. Much later.",
		"martin": "Smells of struck matches. Odds of anyone coming out: none.",
		"clem": "Scorch mark round the handle. That's going on the board. Quietly.",
		"delia": "Warm door, warm buns. I'll leave the basket on the step.",
		"mara": "CHARLOTTE'S DOOR IS WARM! ...that was my whisper. Going!",
	},
	"mara": {
		"aria": "Hand-wraps tied round the handle! That's a sign! I know signs! Bye!",
		"matilda": "Wraps on the handle. Understood. Rerouting via the long corridor.",
		"wilhelm": "Her wraps, on the handle. ...I'll make tea. Later. Much later.",
		"martin": "Wraps tied in a bow on the handle. Odds of a spar tonight: none.",
		"clem": "Wraps on the door. That's a mark. I'm not writing it down. I'm writing it down.",
		"delia": "Wraps on the handle. I'll leave buns outside in the morning. Warm ones.",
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
		"Ship's log, 06:15. The galley chalkboard reads CLOSED FOR A LONG SIT. The kettle was on anyway.",
		"Ship's log, 06:15. Clem poured the crew's tea humming, then drank half of one. 'Innkeeper's tax,' she told nobody, beaming.",
		"Ship's log, 06:15. One new mark on the galley board, in a column with no name. Clem declines to explain the column.",
		"Ship's log, 06:15. Clem told the goose joke at breakfast and got the ending right for the first time in weeks. The crew is concerned. She is delighted.",
		"Ship's log, 06:15. The innkeeper was seen in the corridor at dawn in thick knitted socks. They were her mum's, she says. She says nothing else.",
		"Ship's log, 06:15. Clem gave the Interstellar Pigeon three marks for 'general attitude'. The Pigeon accepted them without comment.",
	],
	"delia": [
		"Ship's log, 06:15. Forty lamp buns on the galley table, still warm. Nobody saw who baked them. Everybody knows.",
		"Ship's log, 06:15. Delia was seen at the galley oven at four, and again at five, humming. The oven has run exactly right ever since.",
		"Ship's log, 06:15. A festival plait on the counter with a star pressed in the middle. A note beside it: NOT FOR THE CREW.",
		"Ship's log, 06:15. Flour found on the corridor ceiling. Nobody can explain the ceiling.",
		"Ship's log, 06:15. Zephir asked why the galley oven now runs four degrees warmer. Delia said it had been asked nicely. He is still calculating.",
		"Ship's log, 06:15. Delia slept past four for the first time in twelve years. She came into the galley at seven, pink, and gave everyone an end crust.",
	],
	"charlotte": [
		"Ship's log, 06:15. The spell room lit every candle at once and none of them were bigger than a teacup. Charlotte declines to explain the good mood.",
		"Ship's log, 06:15. Charlotte warmed the whole galley's barley with both hands, humming. Mara asked if she was ill. She said 'insufferable' and beamed.",
		"Ship's log, 06:15. A new slip went into the jar on Charlotte's shelf. It was not a mistake, she says. She says nothing else.",
		"Ship's log, 06:15. The witch was seen in the corridor at dawn in an old academy jumper and no beret. The beret was seen elsewhere.",
		"Ship's log, 06:15. The toaster was used without incident. The crew is concerned. Charlotte is delighted.",
		"Ship's log, 06:15. Charlotte gave the Interstellar Pigeon a very small candle 'for general attitude'. The Pigeon accepted it without comment.",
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
func _make_plan() -> void:
	if fullness < 0.0:
		fullness = 0.5
		var n: Node = get_parent()
		while n != null:
			if "save" in n and n.get("save") is Dictionary:
				fullness = fullness_of(n.get("save"), who_id)
				break
			n = n.get_parent()
	fullness = clampf(fullness, 0.0, 1.0)
	_ry = RHYTHM.get(who_id, {"tempo": [1.1, 3.4], "lift": 1.0, "move": "high"})
	var count := 2 + int(round(fullness * 3.0))
	var len := PHASE * (0.9 + 0.3 * fullness)
	var at := 1.0
	_plan.clear()
	for k in count:
		var lo := lerpf(_ry.tempo[0], _ry.tempo[1], float(k) / count)
		var hi := lerpf(_ry.tempo[0], _ry.tempo[1], float(k + 1) / count)
		_plan.append({"a": at, "b": at + len, "lo": lo, "hi": hi, "k": k})
		at += len + LULL
	_plan.append({"a": at, "b": at + PHASE * 0.9, "lo": FINAL_TEMPO[0], "hi": FINAL_TEMPO[1], "k": count, "final": true})
	at += PHASE * 0.9
	_end_beat = at
	_morning = _end_beat + WHITE
	_dur = _morning + 2.6


## When the passer-by comes round the corner: early in the second phase.
func _passer_at() -> float:
	if _plan.size() < 2:
		return 2.2
	return float(_plan[1].a) - 0.3


func _in_final() -> bool:
	var p: Dictionary = _plan.back() if not _plan.is_empty() else {}
	return not p.is_empty() and t >= float(p.a) and t < float(p.b) + 0.3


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
	_passer_tex = _load_fig(_passer, "neutral")
	_passer_tex2 = _load_fig(_passer, "flustered")
	var cs := "res://assets/place/audio/amb_chime.wav"
	if ResourceLoader.exists(cs):
		_chime = AudioStreamPlayer.new()
		_chime.stream = load(cs)
		_chime.volume_db = -10.0
		add_child(_chime)
	if reduced:
		t = 2.0


func _morning_line() -> String:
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
			if String(_ry.get("move", "")) == "flicker" and k < 0.6 and not p.has("final"):
				tp *= 0.75 + 0.5 * absf(sin(t * 3.7))     # uneven at first, then it steadies
			return tp
	return 0.0


func _process(delta: float) -> void:
	if _plan.is_empty():
		_make_plan()
	var was_morning := t >= _morning
	t += delta
	var tempo := _tempo()
	if tempo > 0.0:
		_beat_t += delta * tempo
		if _beat_t >= 1.0:
			_beat_t -= 1.0
			_beat = 1.0
			_puff(int(round((2.0 + tempo) * (0.6 + 0.8 * fullness))))
			if String(_ry.get("move", "")) == "jab" and not _in_final():
				_beat_t = maxf(_beat_t, 0.55) if _rng.randf() < 0.5 else _beat_t   # quick doubles
	_beat = maxf(0.0, _beat - delta * 5.0)
	if t > _end_beat - 0.05 and t < _end_beat + 0.1 and _hearts.size() < 60 + int(40.0 * fullness):
		_puff(int(10 + 14 * fullness))   # the last big one
	for h in _hearts:
		h.age += delta
		h.p += h.v * delta
		h.v.y -= 30.0 * delta
		h.v.x *= 0.985
	_hearts = _hearts.filter(func(h): return h.age < h.life)
	if not was_morning and t >= _morning and _chime:
		_chime.play()
	if t >= _dur:
		_finish()
	queue_redraw()


func _puff(n: int) -> void:
	for i in n:
		var col: Color = COLORS.get(who_id, Color("#e46b8a")) if _rng.randf() < 0.6 else Color(1.0, 0.78, 0.45)
		# Nero (22:35): hearts always come from where they are: the gap under the door, the keyhole, the hinge side
		var roll := _rng.randf()
		var at := Vector2(_rng.randf_range(DOOR.position.x + 20, DOOR.end.x - 20), DOOR.end.y + 2)
		var v := Vector2(_rng.randf_range(-90, 90), _rng.randf_range(-40, -110))
		if roll > 0.82:       # the keyhole, under the handle
			at = DOOR.position + Vector2(DOOR.size.x - 40, 262)
			v = Vector2(_rng.randf_range(10, 80), _rng.randf_range(-60, 10))
		elif roll > 0.64:     # the crack on the hinge side
			at = Vector2(DOOR.position.x - 2, _rng.randf_range(DOOR.position.y + 40, DOOR.end.y - 60))
			v = Vector2(_rng.randf_range(-80, -20), _rng.randf_range(-50, 10))
		_hearts.append({"p": at, "v": v, "age": 0.0,
			"life": _rng.randf_range(1.2, 2.2), "s": _rng.randf_range(7, 15), "c": col})


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		_skip()


func _unhandled_key_input(e: InputEvent) -> void:
	if e.pressed and not e.echo and e.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		get_viewport().set_input_as_handled()
		_skip()


func _skip() -> void:
	if t < _morning:
		t = _morning
	else:
		_finish()


func _finish() -> void:
	if _done:
		return
	_done = true
	finished.emit()
	queue_free()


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
	var grow := clampf((t - 1.0) / maxf(_end_beat - 1.0, 0.1), 0.0, 1.0)
	var lift := float(_ry.get("lift", 1.0)) * (0.6 + 0.8 * fullness)
	var move := String(_ry.get("move", "high"))
	if _in_final():         # the same ending for everyone: fast, medium bounces
		lift = 1.0
		move = "high"
	var bounce := 0.0 if reduced else -_beat * (6.0 + 6.0 * grow) * lift
	var side := 0.0
	if not reduced:
		match move:
			"sway": side = sin(t * PI * maxf(_tempo(), 0.6)) * 7.0 * lift * (0.4 + _beat)
			"drill": bounce = -(1.0 if _beat > 0.5 else 0.0) * 8.0 * lift * (1.0 - 0.5 * grow) - _beat * 4.0 * grow
	var squash := 1.0 if reduced else 1.0 + _beat * (0.024 if move == "low" else 0.012)
	var shift := Vector2(640 * (1.0 - squash) + side, 360 * (1.0 - squash) + bounce)
	draw_set_transform(shift, 0.0, Vector2(squash, squash))
	# corridor: warm wood planks, a skirting board, the floor
	var night := Color("#3b2430").lerp(Color("#8a6a52"), morning * 0.6)
	draw_rect(Rect2(-40, -40, 1360, 800), night)
	for i in 18:
		var x := -40.0 + i * 78.0
		draw_rect(Rect2(x, -40, 76, 650), night.lightened(0.04 + 0.03 * float(i % 3)))
	draw_rect(Rect2(-40, 600, 1360, 160), night.darkened(0.35))
	draw_rect(Rect2(-40, 592, 1360, 10), night.darkened(0.55))
	# a wall lamp beside the door, warm
	var lamp := Vector2(880, 250)
	for i in 6:
		draw_circle(lamp, 130.0 - i * 20.0, Color(1.0, 0.75, 0.4, 0.05 + 0.02 * morning))
	draw_rect(Rect2(lamp + Vector2(-10, -18), Vector2(20, 30)), Color(1.0, 0.86, 0.6))
	draw_rect(Rect2(lamp + Vector2(-14, 12), Vector2(28, 6)), Color(0.55, 0.38, 0.22))
	# the door (rattles sideways on each beat)
	var rattle := 0.0 if reduced else sin(t * 60.0) * 2.5 * _beat
	var d := Rect2(DOOR.position + Vector2(rattle, 0), DOOR.size)
	draw_rect(d.grow(14), Color("#2a1a14"))
	draw_rect(d, Color("#6b4630"))
	draw_rect(Rect2(d.position + Vector2(24, 26), Vector2(d.size.x - 48, 170)), Color("#7a5238"))
	draw_rect(Rect2(d.position + Vector2(24, 226), Vector2(d.size.x - 48, 190)), Color("#7a5238"))
	# the light under the door, warm, pulsing with the beat
	draw_rect(Rect2(d.position.x + 8, d.end.y - 4, d.size.x - 16, 6), Color(1.0, 0.72, 0.42, 0.55 + 0.45 * _beat))
	for i in 4:
		draw_rect(Rect2(d.position.x - 10 - i * 14, d.end.y + 2 + i * 6, d.size.x + 20 + i * 28, 6), Color(1.0, 0.7, 0.4, (0.12 - i * 0.025) * (0.6 + _beat)))
	# handle and the DO NOT DISTURB sign, swinging
	var knob := d.position + Vector2(d.size.x - 40, 240)
	draw_circle(knob, 11.0, Color("#d9b46a"))
	var swing := 0.0 if reduced else sin(t * (2.0 + _tempo() * 2.0)) * (0.10 + 0.35 * _beat)
	draw_set_transform(shift + knob * squash, swing, Vector2(squash, squash))
	draw_line(Vector2.ZERO, Vector2(-34, 36), Color("#d9c7a0"), 2.0)
	draw_line(Vector2.ZERO, Vector2(34, 36), Color("#d9c7a0"), 2.0)
	var sign := Rect2(-70, 36, 140, 74)
	draw_rect(sign, Color("#f5e9d4") if morning < 0.5 else Color("#fff3d6"))
	draw_rect(sign, Color("#e46b8a"), false, 3.0)
	var tf := _f(font_title)
	if morning < 0.5:
		draw_string(tf, Vector2(-70, 66), "DO NOT", HORIZONTAL_ALIGNMENT_CENTER, 140, 20, Color("#2b1d2e"))
		draw_string(tf, Vector2(-70, 94), "DISTURB", HORIZONTAL_ALIGNMENT_CENTER, 140, 20, Color("#e46b8a"))
	else:
		draw_string(tf, Vector2(-70, 66), "GOOD", HORIZONTAL_ALIGNMENT_CENTER, 140, 20, Color("#2b1d2e"))
		draw_string(tf, Vector2(-70, 94), "MORNING", HORIZONTAL_ALIGNMENT_CENTER, 140, 20, Color("#e46b8a"))
	draw_set_transform(shift, 0.0, Vector2(squash, squash))
	# hearts puffing out from under the door
	for h in _hearts:
		var k: float = h.age / h.life
		var c: Color = h.c
		draw_colored_polygon(_heart(h.p, h.s * (0.6 + 0.6 * minf(k * 4.0, 1.0))), Color(c, 1.0 - k))
	# the passer-by: walks in during the second phase, freezes, backs away (before the lull's talk)
	var p0 := _passer_at()
	if _passer_tex and t > p0 and t < p0 + 3.8:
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
	_draw_lull()
	# the slow fade to white after the last beat, easing back into a warm morning
	var white := clampf((t - _end_beat) / WHITE, 0.0, 1.0)
	if white > 0.0:
		white = white * white * (3.0 - 2.0 * white)
		draw_rect(Rect2(0, 0, 1280, 720), Color(1, 1, 1, white * (1.0 - 0.8 * morning)))
	# morning: warm light and the Ship's Log line
	if morning > 0.0:
		draw_rect(Rect2(0, 0, 1280, 720), Color(1.0, 0.85, 0.55, 0.18 * morning))
		var card := Rect2(240, 560, 800, 120)
		draw_rect(card, Color(0.96, 0.91, 0.83, 0.95 * morning))
		draw_rect(card, Color(0.89, 0.42, 0.54, morning), false, 3.0)
		draw_multiline_string(_f(font_hand), card.position + Vector2(24, 44), _morning_line(), HORIZONTAL_ALIGNMENT_LEFT, 752, 26, 3, Color(0.17, 0.11, 0.18, morning))
	elif t < 1.6:
		var bf2 := _f(font_hand)
		draw_string(bf2, Vector2(0, 680), "The cabin door closes. The corridor is very quiet. For a moment.", HORIZONTAL_ALIGNMENT_CENTER, 1280, 26, Color(1, 0.93, 0.85, 1.0 - clampf((t - 1.2) / 0.4, 0.0, 1.0)))


## Between two phases: their line drifts up out of the gap under the door, then yours.
func _draw_lull() -> void:
	var l := _lull()
	var i := int(l[0])
	if i < 0 or t >= _morning:
		return
	var lines: Array = LULL_LINES.get(who_id, [["...Hi.", "Hi."]])
	var pair: Array = lines[(night_no + i) % lines.size()]
	var k := float(l[1])
	var bf := _f(font_hand)
	for j in 2:
		var start := 0.3 + 0.25 * j
		var a := clampf((k - start) / 0.15, 0.0, 1.0) * (1.0 - clampf((k - 0.85) / 0.15, 0.0, 1.0))
		if a <= 0.0:
			continue
		var rise := (0.0 if reduced else (k - start) * 70.0)
		var s := String(pair[j])
		var w := minf(bf.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x + 36.0, 420.0)
		var lines_n := 1 if w < 420.0 else 2
		var hh := 26.0 * lines_n + 22.0
		var x := DOOR.get_center().x - w * 0.5 + (-70.0 if j == 0 else 70.0)
		var y := 300.0 - j * 74.0 - rise
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1, 0.97, 0.94, 0.94 * a)
		sb.set_corner_radius_all(int(hh * 0.5))
		sb.border_color = Color(COLORS.get(who_id, Color("#e46b8a")) if j == 0 else Color("#8fa6c9"), a)
		sb.set_border_width_all(2)
		sb.anti_aliasing = true
		draw_style_box(sb, Rect2(x, y, w, hh))
		draw_multiline_string(bf, Vector2(x + 18, y + 30), s, HORIZONTAL_ALIGNMENT_LEFT, w - 36.0, 24, 2, Color(0.17, 0.11, 0.18, a))
		# a little blush mark beside their balloon
		if j == 0:
			draw_circle(Vector2(x + w - 10, y + 8), 5.0, Color(0.95, 0.55, 0.6, 0.7 * a))
