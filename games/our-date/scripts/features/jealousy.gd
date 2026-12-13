extends RefCounted
## Gentle jealousy (Nero 9 Dec 00:13, "implement all", idea 6): when you are seeing two of the four, now and then
## she brings the other up, warmly and a little funny, says it out loud, and lets it go. Every reply is a good one
## (+1 heart); nothing is ever locked or taken away. Also the morning after a crew day she mentions who you
## teamed up with (crew_days.gd), once.
## Only Aria, Delia, Clem and Mara for now (Nero's directive).
##
## API: Jealousy.steps(save, id) -> Array (at most one beat an evening; [] most evenings)
## Save keys: jealous_seen {id: beats played}, jealous_last {id: evening}; reads crew_noticed (crew_days.gd).

const N := preload("res://scripts/needs.gd")
const D := preload("res://scripts/data.gd")
const Stages := preload("res://scripts/features/stages.gd")

const FOUR := ["aria", "delia", "clem", "mara", "charlotte"]   # the girls you can date (Charlotte joined 10 Dec)
const GAP := 4   # evenings between two beats with the same person

## After a crew day where you teamed up with someone else ({who}).
const NOTICED := {
	"aria": ["You and {who}, today. I saw. I waved. You didn't see the wave. It was a very good wave.",
		"I had a lovely day. I watched you and {who} for a reasonable amount of time. Then a slightly unreasonable amount."],
	"delia": ["You and {who} looked well together today. I mean that. I also mean I'd like a turn next time.",
		"I heard you laughing with {who} from the far end. It carried. A good sound. I'd like one of my own."],
	"clem": ["I saw you and {who} today. I see everything. Next crew day you're with me. That's not a request, it's a booking.",
		"{who} looked very pleased with herself today. I'll allow it. Once."],
	"mara": ["You and {who} were SO good today! Next time me! I'll be even better! I've been training!",
		"I cheered for you and {who}! Mostly you! Okay, also {who}. She was good."],
	"charlotte": ["You and {who}, today. I wasn't watching. I was watching a bit. The bit where you laughed.",
		"{who} picked a good partner. I'd have picked the same one. That's the annoying part."],
}
## After a crew day where you teamed up with her.
const PICKED := {
	"aria": "Thank you for today. For picking me. I wrote it in the margin, very small. It's the best bit of the page.",
	"delia": "Thank you for today. I'm still humming it. I don't know what it is yet. Something new.",
	"clem": "Good day today. Best partner I've had. Don't tell Nero, he thinks it's him.",
	"mara": "Today was the BEST! You and me! Again! Soon! I've already told Gerald!",
	"charlotte": "You picked me today. In front of everyone. Nobody picks the witch for teams. ...Thank you. Don't make it a thing.",
}

## Three beats each, {other} = the other one you are seeing. Each: [mood, line, [[reply, her answer mood, answer], x3]]
const BEATS := {
	"aria": [
		["flustered", "{other} waved at you at breakfast. A very good wave. I've been practising mine. ...That was a joke. Mostly.", [
			["Show me the wave.", "bright", "Absolutely not. ...Fine. Once. Don't look directly at it."],
			["I didn't see a wave. I was looking at the jam.", "flustered", "The jam. Of course. I put the jam near your seat. On purpose. Like a sensible host."],
			["Do you want to talk about it?", "neutral", "No. Yes. A little. ...Tell me one nice thing about her, and then tell me about tonight."]]],
		["neutral", "I made a chart of your week. Not to check! To plan. There's a column for {other}. I gave it a nice colour. I'm being very mature.", [
			["What colour did you give yourself?", "flustered", "...The rest of the page."],
			["Can I see the chart?", "neutral", "It's folded very small now. It's in my pocket. It can stay there."],
			["Throw it in the sea.", "bright", "You're right. I'll throw it in the sea. Tomorrow. It's laminated, it'll float for years."]]],
		["neutral", "My sister says I'm allowed to be a little jealous, as long as I say it out loud and then let it go. So. I'm a little jealous of {other}. ...There. It's gone. Mostly gone.", [
			["That was brave.", "flustered", "It was. I need to sit down. Sit with me while I recover from being brave."],
			["Thank you for saying it.", "neutral", "Thank you for hearing it. That's the clause. Say it, hear it, let it go."],
			["Is there a form I have to sign?", "bright", "There is now. I'll draft it. One line. 'Noted, with love.'"]]],
	],
	"delia": [
		["neutral", "{other} said you were lovely company. I agreed with her. Politely. Then I went and tuned a fork rather hard.", [
			["Which note?", "flustered", "A sharp one. It's all right now. I let it ring out."],
			["Did it help?", "neutral", "It did. A fork can't be jealous. It's only in tune or not. I'm in tune now."],
			["You can tell me these things.", "neutral", "I know. I'm telling you. Very quietly, in a polite key."]]],
		["neutral", "I'm not going to ask about {other}. The hall taught us never to ask one bell about another bell. ...How is she?", [
			["She's well. She asked after you.", "bright", "Did she? That's kind. Then I'll ask after her too. Properly, next time I see her."],
			["Different bell, different note.", "neutral", "Yes. And I'm only the one note. I'd like to be a good one."],
			["You're allowed to ask.", "flustered", "Then I've asked. And now I've stopped, and you have my whole evening."]]],
		["bright", "I made you a pot of tea, then made {other} one as well and sent it over. That's what grown-ups do, I'm told.", [
			["That was kind of you.", "neutral", "It was. I'm a little proud and a little cross. The tea doesn't know either way."],
			["Did you put sugar in hers?", "bright", "Two. I'm not a monster. ...Yours has three."],
			["Sit with me while it cools.", "neutral", "That was the plan after the tea. It's a good plan."]]],
	],
	"clem": [
		["bright", "Word at the bar is you've been seen with {other}. I hear everything at the bar. It's a curse. I've chalked it under 'competition'.", [
			["What else is under 'competition'?", "bright", "Just her name. And a little drawing of me winning."],
			["Rub it out.", "flustered", "It's chalk on slate, that's practically law. ...Fine. Watch. There. Gone. Mostly."],
			["Who told you?", "neutral", "I never reveal a source. It was Nero. It's always Nero."]]],
		["neutral", "I'm not jealous. I'm a professional. Professionals don't get jealous, they get information. ...Does {other} laugh at your jokes? For the record.", [
			["At one of them. You laugh at all of them.", "flustered", "Because yours are terrible and I'm generous. ...Keep telling them."],
			["Professional courtesy. I'm not saying.", "bright", "Ha! One mark. I'll find out anyway. I always do."],
			["Ask her yourself.", "neutral", "I might. We'd get on. That's what worries me."]]],
		["bright", "On the house. Two cherries: one for you, one for me, sulking very slightly about {other}. I'm eating mine. Sulk's over.", [
			["That was quick.", "bright", "Fast sulker. Twelve years' practice. Fine, eight."],
			["Can I have both?", "flustered", "Absolutely not. ...Here. That's how much I like you. Write it down."],
			["Thanks for telling me.", "neutral", "I tell you things. Not everything. Everything that's mine to tell."]]],
	],
	"mara": [
		["bright", "I saw you with {other}! She's so cool! I'm a bit jealous! Is that allowed? I asked Gerald. Gerald says yes, if I'm honest about it.", [
			["Gerald's very wise.", "bright", "He is! He's a sandbag! They know things!"],
			["It's allowed.", "bright", "Okay! Then I'm a bit jealous! ...Done! That felt great! Ask me something else!"],
			["What would help?", "flustered", "A hug. A long one. Five whole seconds. I'll count out loud. Don't laugh."]]],
		["neutral", "I put a new line on THE LIST: 'Be nicer than {other}.' Then I crossed it out and wrote 'Be Mara'. That one's harder. And better.", [
			["Be Mara sounds right.", "flustered", "It does, doesn't it? I underlined it twice. Two straight lines."],
			["Can I see THE LIST?", "bright", "Nope! ...Okay, one line. It's your name. A lot of times. Stop looking!"],
			["You don't need a list for that.", "neutral", "I need a list for everything. Otherwise I forget to be still."]]],
		["flustered", "I challenged {other} to arm-wrestling. About you. Not FOR you. About you. I won. I'm sorry. I'm a bit sorry.", [
			["Is she all right?", "bright", "She's fine! She laughed! We're friends now! That wasn't the plan at all!"],
			["Who won the rematch?", "neutral", "There wasn't one. We got ice cream instead. Ice cream's better than a rematch."],
			["You didn't have to.", "flustered", "I know! I had too much bounce! I'm putting it in a hug instead. Brace!"]]],
	],
	"charlotte": [
		["flustered", "I saw you with {other} at breakfast. My toast caught fire. Unrelated. Completely unrelated. Pass the butter.", [
			["Was it unrelated?", "flustered", "...It was a little related. It was a small fire. I put it out myself. Growth."],
			["I like my toast like that.", "bright", "Liar. ...A nice liar. I'll burn you a slice on purpose tomorrow."],
			["Do you want to talk about it?", "neutral", "No. Yes. A tiny bit. She's nice. That's the problem. I can't be cross at nice."]]],
		["neutral", "I've put a new label in my jar. 'Being jealous of {other}.' It's a mistake. A nice one, I'm told. I'm still deciding.", [
			["It's a very honest label.", "neutral", "Witches have to label things honestly. Otherwise you drink the wrong potion."],
			["Can I put one in too?", "flustered", "...What would yours say? No, don't tell me. Write it and fold it. I'll read it when I'm braver."],
			["You can take it out again.", "bright", "I can, can't I. Jars open. ...I'll leave it a day. Then out it goes."]]],
		["bright", "I made a small flame for {other} at the bonfire, so her cider stayed warm. Small. On purpose. I'm being a good person about this.", [
			["You are a good person.", "flustered", "Don't say it like that. Say it in a normal voice. ...Say it again in that voice."],
			["How small?", "bright", "Teacup. Perfect teacup. Prince Friedrich would weep."],
			["Make one for me?", "neutral", "I already did. It's this one. In my hand. It's been here all evening, waiting for you to ask."]]],
	],
}


static func _seeing(save: Dictionary, id: String) -> bool:
	return Stages.stage(save, id) != "strangers"


## The other one of the four you are seeing that she would notice: the closest one.
static func other_of(save: Dictionary, id: String) -> String:
	var best := ""
	var best_c := -1
	for o in FOUR:
		if o == id or not _seeing(save, o):
			continue
		var c := int(((save.get("needs", {}) as Dictionary).get(o, {}) as Dictionary).get("closeness", N.START)) if save.get("needs", {}) is Dictionary else N.START
		if c > best_c:
			best_c = c
			best = o
	return best


static func _name(id: String) -> String:
	return D.CAST[id].name if D.CAST.has(id) else id.capitalize()


static func steps(save: Dictionary, id: String) -> Array:
	if not FOUR.has(id):
		return []
	# 1. the crew day, mentioned once at your next evening with her
	var noticed = save.get("crew_noticed", {})
	if noticed is Dictionary and noticed.has(id):
		var n: Dictionary = noticed[id]
		noticed.erase(id)
		var w: String = str(n.get("with", ""))
		if w == id:
			return [["s", "bright", PICKED[id]]]
		if w != "":
			var pool: Array = NOTICED[id]
			var k := int(save.get("crew_count", 0)) % pool.size()
			return [["s", "flustered" if id in ["aria", "delia"] else "bright", str(pool[k]).replace("{who}", _name(w))]]
		# you stayed with the crew: nothing to say, carry on to the next check
	# 2. seeing two of the four: one of her three beats, spaced out
	if not _seeing(save, id):
		return []
	var other := other_of(save, id)
	if other == "":
		return []
	var seen_all: Dictionary = save.get("jealous_seen", {})
	var last_all: Dictionary = save.get("jealous_last", {})
	var k2 := int(seen_all.get(id, 0))
	var ev := int(save.get("evenings", 0))
	if k2 >= (BEATS[id] as Array).size():
		return []
	if last_all.has(id) and ev - int(last_all[id]) < GAP:
		return []
	seen_all[id] = k2 + 1
	last_all[id] = ev
	save["jealous_seen"] = seen_all
	save["jealous_last"] = last_all
	var b: Array = BEATS[id][k2]
	var on := _name(other)
	var choices: Array = []
	for r in b[2]:
		choices.append([r[0], 1, [["s", r[1], str(r[2]).replace("{other}", on)]]])
	return [["s", b[0], str(b[1]).replace("{other}", on)], ["c", choices]]
