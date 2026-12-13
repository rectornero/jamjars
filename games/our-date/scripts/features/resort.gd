extends RefCounted
## The resort grows (Nero 9 Dec 00:13, "implement all", idea 2 "more places"): four resort places open one by one
## as the leave goes on, beside the ship's five and their own seaside spot and hot spring. Each of the four dates
## (Aria, Delia, Clem, Mara: Nero's directive for now) has a place she loves (+1 heart, like her favourite) and a
## place she avoids. An avoided place costs nothing (Contrary rule: no punishment): the first time you take her
## there she tells you why, once, and after that she's fine with it.
##
## API (wiring in warm.gd hub_ctx/place/place_line and main._start_date):
##   Resort.open_places(save) -> Array of place ids open tonight (in order)
##   Resort.is_resort(pid) -> bool;  Resort.place(pid) -> {name, bg, line}
##   Resort.line(id, pid) -> String   her first line there
##   Resort.extra_steps(save, id, pid) -> Array   +1 heart where she loves it; the "why" beat the first time at her avoided place
##   Resort.is_new(save, pid) -> bool   opened tonight (the board marks it)
## Save key "resort_why": {id: true} once she has told you why she avoids her place.

const ORDER := ["market", "pier", "lighthouse", "cliff"]
const OPENS := {"market": 3, "pier": 5, "lighthouse": 8, "cliff": 11}    # evening it opens (from 1)
const PLACES := {
	"market": {"name": "The Lantern Market", "bg": "res://assets/bg/resort_market.jpg",
		"line": "Stalls under paper lanterns, the smell of grilled corn and sugar. Someone is selling one very large fish."},
	"pier": {"name": "The Night Pier", "bg": "res://assets/bg/resort_pier.jpg",
		"line": "The long pier after dark. The fishing boats knock softly together, and the lamps go all the way out to sea."},
	"lighthouse": {"name": "The Lighthouse Gallery", "bg": "res://assets/bg/resort_lighthouse.png",
		"line": "The iron walkway around the lamp, high above the resort. The beam goes round over your heads."},
	"cliff": {"name": "The Cliff Path", "bg": "res://assets/bg/resort_cliff.png",
		"line": "A narrow path above the sea, wildflowers on one side, a long drop on the other. A bench at the top."},
}
const LOVES := {"aria": "cliff", "delia": "pier", "clem": "pier", "mara": "market", "charlotte": "lighthouse"}
const AVOIDS := {"aria": "market", "delia": "lighthouse", "clem": "market", "mara": "lighthouse", "charlotte": "market"}

const LINES := {
	"aria": {
		"market": "So many stalls. So many people who might need directions. ...I'm not going to give anyone directions.",
		"pier": "The lamps go all the way out. Like a welcome mat for the sea.",
		"lighthouse": "Look how small the Hall is from here. You can cover it with your thumb. I'm covering it with my thumb.",
		"cliff": "Nobody comes up here. Nobody can find me up here. This is my favourite place on the whole planet."},
	"delia": {
		"market": "Everyone's haggling in a different key. It's lovely. Don't let me buy a fork.",
		"pier": "Listen. Every boat knocks a different note. I could stand here all night. I might.",
		"lighthouse": "It's very high. And very... loud. Let's not stay long. Please.",
		"cliff": "The wind plays the grass up here. Mostly in E. Sit with me a minute."},
	"clem": {
		"market": "Lots of faces. Lots of exits. ...Sorry. Old habit. I'm counting the lanterns instead.",
		"pier": "That's the Wren coming in. Hear her bell? I know them all by the bell. Best seat in the resort.",
		"lighthouse": "You can see every ship from up here. I used to pay good money for a view like this. In secrets.",
		"cliff": "Long way down. Good thing I'm holding on to you. For balance. Professionally."},
	"mara": {
		"market": "FOOD. Stalls and stalls of food. I'm having one of everything. You're having one of everything. Rule five.",
		"pier": "I could jump off the end. I won't. I'm going to sit on the end. Like a normal person. Watch me sit.",
		"lighthouse": "It's very tall. Taller than it looked. ...Hold my hand. Not because of anything. Just hold it.",
		"cliff": "Race you to the bench! ...You walked. You walked and you still got here. I'm sitting next to you now."},
	"charlotte": {
		"market": "Paper lanterns. Paper awnings. Paper everything. Walk on my left. The side away from the paper.",
		"pier": "Nothing out here burns. It's all wet. I love wet. Don't tell anyone a witch said that.",
		"lighthouse": "A fire that big, and it just goes round and round, steady, all night. Nobody shouts at it. I want to be that lamp.",
		"cliff": "The wind keeps blowing my hat off. It's not personal. It's just a lot of wind. Hold the hat. Hold me. Hold one of them."},
}

## The first time at the place she avoids: why, in her own words. Warm, a little brave, no penalty.
const WHY := {
	"aria": [["n", "She stops at the edge of the market and straightens a stall's sign without thinking."],
		["s", "flustered", "Markets are where I learned to work. Smile, welcome, help, smile. I was nine. I'm very good at it."],
		["s", "neutral", "So when I walk in, I start working. I can't help it. Somebody always needs a hand."],
		["n", "You take her hand before anyone else can need it."],
		["s", "bright", "...Oh. That's... I'm taken. For the evening. Sorry, everyone. Hostess off duty."]],
	"delia": [["n", "Halfway up, the foghorn sounds. Delia flinches like someone stepped on her foot."],
		["s", "flustered", "It's flat. It's been flat since we got here. A whole quarter-tone, every forty seconds."],
		["s", "neutral", "I can't tune it. It isn't mine. I've tried not hearing it. I can't do that either."],
		["n", "You put your hands over her ears, very gently, until the next one has gone."],
		["s", "bright", "...That's cheating. Keep doing it. Forty seconds. I'll count."]],
	"clem": [["n", "At the first stall Clem buys nothing, smiles at everyone, and walks you three times round the same corner."],
		["s", "flustered", "Sorry. Markets were my office. Who's buying what, who's lying about it. I'm still doing it."],
		["s", "neutral", "That one's overcharging. That one's in love with the fish man. That one's me, ten years ago."],
		["n", "You buy her a paper lantern, and she has to carry it, and her hands are busy."],
		["s", "bright", "...Clever. Can't take notes with a lantern. Off the record, then. For real."]],
	"mara": [["n", "Mara climbs the first forty steps at a run. On the forty-first she stops and holds the rail with both hands."],
		["s", "flustered", "I'm not scared. I'm just... very aware of the ground. Where it is. How far."],
		["s", "neutral", "Nadir climbed everything when we were small. I held the ladder. I never told him why."],
		["n", "You take the rail side and she takes your arm, all the way up, and you never once mention it."],
		["s", "bright", "...Okay. Okay! I'm up! I'm putting this on THE LIST. Under 'things I did'. With you."]],
	"charlotte": [["n", "Charlotte stops at the first stall and tucks both hands under her arms, like they might do something on their own."],
		["s", "flustered", "Three hundred paper lanterns. Every one of them looking at me. One sneeze and it's the galley curtains all over again."],
		["s", "neutral", "At the academy they kept me out of the lantern parade. For safety. I watched from the roof. It was lovely, from the roof."],
		["n", "You walk her down the middle of the lane, slowly, between the lanterns, and nothing catches."],
		["s", "bright", "...Nothing's on fire. I'm in a lantern parade. A small one. Of two. Hmph. I'll take it."]],
}
const WHY_DONE := {
	"aria": "The market again. I'm off duty. I keep telling the stalls. They keep not believing me.",
	"delia": "Ears ready? Forty seconds. ...You're getting very good at this.",
	"clem": "Lantern, please. Hands busy, mouth shut, heart on the record.",
	"mara": "Forty-one steps, then your arm. I know the rule. I made the rule.",
	"charlotte": "Middle of the lane. Hands in my pockets. Parade of two. I've got this. You've got me.",
}


static func open_places(save: Dictionary) -> Array:
	var ev := int(save.get("evenings", 0)) + 1
	var out: Array = []
	for pid in ORDER:
		if ev >= int(OPENS[pid]):
			out.append(pid)
	return out


static func is_new(save: Dictionary, pid: String) -> bool:
	return OPENS.has(pid) and int(save.get("evenings", 0)) + 1 == int(OPENS[pid])


static func is_resort(pid: String) -> bool:
	return PLACES.has(pid)


static func place(pid: String) -> Dictionary:
	var p: Dictionary = PLACES.get(pid, {}).duplicate()
	if not p.is_empty() and not ResourceLoader.exists(String(p.bg)):
		p.bg = "res://assets/bg/beach_night.jpg"
	return p


static func line(id: String, pid: String) -> String:
	return String(LINES.get(id, {}).get(pid, "I've never been up here. ...Down here. Over here. Lead the way."))


static func loves(id: String, pid: String) -> bool:
	return String(LOVES.get(id, "")) == pid


static func avoids(id: String, pid: String) -> bool:
	return String(AVOIDS.get(id, "")) == pid


static func extra_steps(save: Dictionary, id: String, pid: String) -> Array:
	if not is_resort(pid):
		return []
	if loves(id, pid):
		return [["heart", 1]]
	if avoids(id, pid):
		if not (save.get("resort_why") is Dictionary):
			save["resort_why"] = {}
		if not bool(save.resort_why.get(id, false)):
			save.resort_why[id] = true
			return (WHY[id] as Array).duplicate(true)
		return [["s", "neutral", String(WHY_DONE[id])]]
	return []
