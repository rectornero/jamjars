extends RefCounted
## The first-kiss place (Nero 9 Dec 10:48, idea 6 of 6): the game remembers where your first kiss with her was.
## Back there on a later date, she notices: a small callback scene. Twice each: once while dating, once more after
## you're together. Only Aria, Delia, Clem and Mara for now. Every reply +1; nothing to get wrong.
## API: KissPlace.note(save, id, place) (call when the kiss milestone plays tonight)
##      KissPlace.steps(save, id, place) -> Array
## Save keys: kiss_place {id: place}, kiss_back {id: {"n": callbacks played, "ev": evening of the last}}.

const Stages := preload("res://scripts/features/stages.gd")

const GAP := 5   # evenings at least between the kiss (or the last callback) and the next one

## Each: two scenes: [opening steps, [[your reply, her mood, her answer] x3]]
const SCENES := {
	"aria": [
		[[["n", "Aria stops at the exact spot. She checks it against something in her head."],
			["s", "flustered", "This is where. Right here. I wrote down the time. I didn't write down how it felt. I didn't need to."]],
		 [["Same spot. Same time?", "flustered", "...You remember the time? Then yes. Same time. Now."],
			["Want to stand here a minute?", "neutral", "A minute. Then another minute. I'm not counting."],
			["I think about it too.", "bright", "Good. I'd hate to be the only one."]]],
		[[["s", "neutral", "We should put a little plaque here. 'On this spot, a treaty was signed.' ...Too much? A very small plaque."]],
		 [["A very small plaque.", "bright", "Brass. Tiny. Only we'd know where to look."],
			["Sign it again.", "flustered", "...Gladly. Witness present. Signed."],
			["No plaque. Just us.", "neutral", "Just us. Yes. That's the better monument."]]],
	],
	"delia": [
		[[["n", "Delia slows down here, without seeming to decide to."],
			["s", "flustered", "This is the place. It has a note, you know. Every place does. This one's mine now."]],
		 [["What note?", "neutral", "A high one. A little out of breath. It suits it."],
			["Ours.", "flustered", "Ours. Yes. I'll let it be ours."],
			["Hum it?", "bright", "Only once. ...There. Now it's kept."]]],
		[[["s", "neutral", "I came back here on my own yesterday, early, before anyone was up. I just stood. I hope that isn't strange."]],
		 [["It isn't.", "bright", "Thank you. It felt like visiting a friend."],
			["Next time, wake me.", "flustered", "I will. It'll be very early. You'll grumble. I'll like that too."],
			["What did you hear?", "neutral", "The same note. Steadier now. So am I."]]],
	],
	"clem": [
		[[["n", "Clem stops dead, then pretends she hasn't."],
			["s", "flustered", "Don't. I know where we are. I'm a spy, I log locations. ...It's logged. Twice."]],
		 [["Logged under what?", "bright", "Classified. ...Under 'yes'."],
			["Make it three times?", "flustered", "Smooth. Annoyingly smooth. ...Come here, then."],
			["I wasn't going to say anything.", "neutral", "You were. Your face was. I could read it from the bar."]]],
		[[["s", "bright", "Scene of the crime. I've come back here a few times. Professional interest. Purely."]],
		 [["Purely.", "flustered", "Purely. Stop smiling. ...Fine. Don't stop."],
			["Any new evidence?", "bright", "One new piece. It's standing right in front of me."],
			["Confess.", "neutral", "Fine. I come here to think about you. Happy? ...I am."]]],
	],
	"mara": [
		[[["n", "Mara skids to a stop and points at the ground with both hands."],
			["s", "bright", "HERE! This is it! This is where! I marked it with a pebble! The pebble's gone! It doesn't matter! I KNOW!"]],
		 [["I know too.", "bright", "You KNOW too! We both know! Okay! Okay, I'm being calm!"],
			["Put down a new pebble.", "bright", "A big one! ...Too big. A medium one. Perfect. It's ours."],
			["Stand still here with me.", "flustered", "...Okay. Still. Here. ...This is even better than the pebble."]]],
		[[["s", "neutral", "I put this place on THE LIST, so I'd never forget it. Then I realised I couldn't forget it anyway."]],
		 [["Keep it on the list.", "bright", "Underlined. Twice. Two straight lines."],
			["Show me the line.", "flustered", "Here. My best letters. ...Don't laugh. You're laughing. Me too."],
			["Same.", "bright", "Same?! You have a list?! ...You have a me. That's better."]]],
	],
	"charlotte": [
		[[["n", "Charlotte stops where it happened and looks at the ground as if it might be scorched."],
			["s", "flustered", "It isn't burnt. I checked. Last time I checked. Nothing caught. I was very surprised. Mostly about you."]],
		 [["Nothing caught.", "flustered", "Something caught. Not a fire. Don't make me say it."],
			["Check again?", "bright", "...Fine. For safety. Come here. Purely for safety."],
			["I remember it too.", "neutral", "Good. I'd hate to remember it alone. I'm bad at being the only one."]]],
		[[["s", "neutral", "I put a label for this place in the good-things jar. It just says the name of the place. I didn't need more words."]],
		 [["Add one more word.", "flustered", "...'Again.' There. One more word. Happy?"],
			["Show me the label.", "bright", "It's very neat. My neatest label. I practised on three before that one."],
			["No words. Just this.", "neutral", "Just this. Yes. Witches like spells with no words. They're the strong ones."]]],
	],
}


static func note(save: Dictionary, id: String, place: String) -> void:
	if not SCENES.has(id):
		return
	var kp: Dictionary = save.get("kiss_place", {})
	if not kp.has(id):
		kp[id] = place
		save["kiss_place"] = kp
		var kb: Dictionary = save.get("kiss_back", {})
		kb[id] = {"n": 0, "ev": int(save.get("evenings", 0)) + 1}
		save["kiss_back"] = kb


static func steps(save: Dictionary, id: String, place: String) -> Array:
	if not SCENES.has(id) or String((save.get("kiss_place", {}) as Dictionary).get(id, "")) != place:
		return []
	var kb: Dictionary = save.get("kiss_back", {})
	var b: Dictionary = kb.get(id, {"n": 0, "ev": 0})
	var n := int(b.n)
	var ev := int(save.get("evenings", 0)) + 1
	if n >= 2 or ev - int(b.ev) < GAP or (n == 1 and Stages.stage(save, id) != "lovers"):
		return []
	kb[id] = {"n": n + 1, "ev": ev}
	save["kiss_back"] = kb
	var sc: Array = SCENES[id][n]
	var out: Array = (sc[0] as Array).duplicate(true)
	var ch: Array = []
	for r in sc[1]:
		ch.append([r[0], 1, [["s", r[1], r[2]]]])
	out.append(["c", ch])
	return out
