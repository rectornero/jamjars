extends RefCounted
## Notes under her door (Nero 9 Dec 10:48, idea 1 of 6): at the end of an evening with one of the four you can
## slip a short note under her door, picked from three, in the tone of where you are (getting to know her, dating,
## together). Next morning her answer is on your phone, as a private message you can answer in turn.
## Only Aria, Delia, Clem and Mara for now (Nero's directive). Every note is a good one; nothing can go wrong.
##
## API: YourNotes.can_write(save, id) -> bool;  YourNotes.options(save, id) -> Array[String]
##      YourNotes.write(save, id, k);  YourNotes.deliver(save) -> bool (call each morning, before the picker)
## Save key: note_out {id, k, stage, ev} until it is delivered; notes_sent (count).

const Stages := preload("res://scripts/features/stages.gd")

const FOUR := ["aria", "delia", "clem", "mara", "charlotte"]   # the girls you can date (Charlotte joined 10 Dec)

const OPTS := {
	"strangers": ["Thanks for tonight. I mean it.", "Same time tomorrow? No pressure.", "I'm still thinking about what you said."],
	"dating": ["Couldn't sleep. Your fault.", "Save me a seat at breakfast.", "Tonight was my favourite so far."],
	"lovers": ["Breakfast is on me. All of it.", "I wrote this at four in the morning. Ignore the handwriting.", "Nothing important. I just wanted you to find something of mine."],
}

const REPLY := {
	"aria": {
		"strangers": ["Got your note! I've filed it. Under 'kind'. It's a new folder.", "No pressure received. Same time is in my diary. In pen. Pen!", "Which part? Don't answer. I'll enjoy guessing all day."],
		"dating": ["Then we're even. I read yours four times and lost my place in my own book.", "Seat saved. There's a little card with your name on it. Of course there's a card.", "Mine too. I wrote it on the back of today's schedule. Very small."],
		"lovers": ["All of it? You don't know what you've done. I have a list.", "Your handwriting at four in the morning looks a lot like your voice at four in the morning. I'm keeping it.", "I found it. It's in my pocket. My hand keeps checking it's still there."]},
	"delia": {
		"strangers": ["Thank you for your note. It was very kind. I've put it in my fork case, where good things go.", "Same time suits me very well. I'll be the one who's early.", "So am I. I'm glad it was you I said it to."],
		"dating": ["I'm sorry. Not very sorry. I didn't sleep much either. I tuned three forks.", "There's a roll buttered for you. Both halves. You know what that means.", "Mine too. I'm trying not to say it too loudly. It's ringing anyway."],
		"lovers": ["All of it? Then I'll have the honey. And you, across the table.", "Four in the morning is a lovely hour. I was awake too. I could hear the sea and I thought of you.", "I found it. It's in my pocket, next to the fork. I'm sure it hums a little now."]},
	"clem": {
		"strangers": ["Note received. Logged. One mark to you. Don't let it go to your head.", "Same time. Same stool. I'll have it polished.", "Course you are. I'm memorable. ...Which part, though? For the record."],
		"dating": ["Good. Suffer. I didn't sleep either, and I'm blaming you in writing too.", "Seat's saved. I'm sitting on it. Anyone else tries, they deal with me.", "Mine too. Don't tell the others. Actually, tell them. I want to watch."],
		"lovers": ["All of it? Big talk. I eat a lot when I'm happy. You've been warned.", "Your four a.m. handwriting looks like a ransom note. I love it. It's going up behind the bar.", "Found it. Read it twice. Folded it small. That's where I keep the things I don't give back."]},
	"mara": {
		"strangers": ["YOU WROTE ME A NOTE! It's on my wall! Next to Gerald! Gerald approves!", "YES. Same time! I'll be there before! I'll be there SO before!", "Me too!! Which part though? Was it the crab? It was the crab."],
		"dating": ["My fault? GOOD. I didn't sleep either! I did forty push-ups and thought about you!", "Seat saved! I've told everyone! Loudly! They know!", "MINE TOO! It's on THE LIST now! Underlined! Twice!"],
		"lovers": ["All of it?! I'm going to eat SO much. Then I'm going to sit very still next to you.", "Four in the morning! You're so silly! I was awake too! Being still! Thinking about you!", "I found it! It's under my pillow now. Don't tell anyone. Tell everyone."]},
	"charlotte": {
		"strangers": ["Found your note. It was very neat. I nearly singed it out of nerves. I didn't. It's in my jar. The good one.", "Same time. Bring the barley. That's the part I want. ...That's not the only part.", "Which part? The bit about the toaster? Everyone thinks about the toaster."],
		"dating": ["My fault? Good. I didn't sleep either. I practised small flames until two. Nine teacups. All fine.", "Seat saved. I put my hat on it. Nobody moves a witch's hat.", "Mine too. I'm not saying it out loud. I've written it on a match. A small one."],
		"lovers": ["All of it? I eat when I'm happy. And I'm very happy. You've been warned.", "Your four a.m. handwriting looks like a spell gone wrong. I love it. It's going on the wall, away from the candles.", "Found it. It's in my pocket, next to the letter with the sun. Yours is the one I keep reading."]},
}

## Your answer on the phone, two to pick from; her last word back is the same whichever you pick.
const ANSWERS := {
	"strangers": ["See you tonight.", "Glad you found it."],
	"dating": ["Tonight, then.", "Keep it somewhere safe."],
	"lovers": ["Come and find me.", "Keep it."],
}
const BACK := {
	"aria": {"strangers": "Tonight. It's in the diary. In pen.", "dating": "It's in my treaty folder. The safest place I own.", "lovers": "I will. I've cleared the whole evening. On purpose."},
	"delia": {"strangers": "Tonight. I'll be early. I always am, for you.", "dating": "Next to my best fork. It's in very good company.", "lovers": "I always do. It's the easiest thing I know how to do."},
	"clem": {"strangers": "Tonight. Stool's yours.", "dating": "Behind the bar. Nobody gets behind my bar.", "lovers": "Try and stop me."},
	"mara": {"strangers": "TONIGHT!!", "dating": "Under Gerald! Nobody moves Gerald!", "lovers": "Coming! Okay, not right now! But soon! Very soon!"},
	"charlotte": {"strangers": "Tonight. Don't be late. I'll pretend I wasn't waiting.", "dating": "In my jar. The good-things jar. It's filling up.", "lovers": "I will. I'm bringing the lantern. The glass one."},
}


static func can_write(save: Dictionary, id: String) -> bool:
	if not FOUR.has(id):
		return false
	var o = save.get("note_out", {})
	return not (o is Dictionary and not (o as Dictionary).is_empty())   # one note waiting at a time


static func options(save: Dictionary, id: String) -> Array:
	return (OPTS[Stages.stage(save, id)] as Array).duplicate()


static func write(save: Dictionary, id: String, k: int) -> void:
	if not can_write(save, id):
		return
	var st := Stages.stage(save, id)
	save["note_out"] = {"id": id, "k": clampi(k, 0, 2), "stage": st, "ev": int(save.get("evenings", 0))}
	save["notes_sent"] = int(save.get("notes_sent", 0)) + 1


## The morning after: her answer arrives on the phone (a private message). Returns true if one arrived.
static func deliver(save: Dictionary) -> bool:
	var o = save.get("note_out", {})
	if not (o is Dictionary) or (o as Dictionary).is_empty():
		return false
	save.erase("note_out")
	var id := String(o.id)
	var st := String(o.stage)
	var k := int(o.k)
	var back := String(BACK[id][st])
	var box: Dictionary = load("res://scripts/features/pocket.gd")._state(save)
	(box.inbox as Array).append({"t": "dm", "id": id, "key": "note:%d" % int(o.ev), "ev": int(save.get("evenings", 0)),
		"open": [String(REPLY[id][st][k])], "note": String(OPTS[st][k]), "opts": (ANSWERS[st] as Array).duplicate(),
		"pick": -1, "back": [], "backs": [[back], [back]], "read": false})
	return true
