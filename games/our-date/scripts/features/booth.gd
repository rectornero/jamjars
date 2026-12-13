extends RefCounted
## The photo booth at the Lantern Market (Nero 9 Dec 10:48, idea 2 of 6): on a date at the market with one of the
## four, you squeeze into the booth together and pick how to pose. The strip goes into the Moments album
## (album.gd: a code-drawn card until the art desk paints assets/album/<id>_booth_<n>.png). Up to three strips each.
## API: Booth.steps(save, id, place) -> Array ([] unless she's at the market and has strips left); records the strip.
## Save key: booth {id: strips}.

const Album := preload("res://scripts/features/album.gd")
const D := preload("res://scripts/data.gd")

const PLACE := "market"
const MAX := 3
const POSES := ["Something serious.", "Pull a face.", "Just look at her, not the lens."]
const KEYS := ["serious", "face", "look"]

const INTRO := {
	"aria": "A photo booth! Four pictures. I'll need to plan four expressions. ...I'll plan one. You plan the rest.",
	"delia": "A booth that takes four pictures for one coin. How wonderfully efficient. Shall we?",
	"clem": "Photo booth. Four shots, one coin, no witnesses. My kind of machine.",
	"mara": "PHOTO BOOTH! I'm going to be so still! For four whole flashes! Watch me!",
	"charlotte": "A photo booth. Four flashes. If I blink at the flash, a spark might come out. It's a joke. It's mostly a joke. Get in.",
}
const REPLY := {
	"aria": {"serious": ["neutral", "Serious. Like a portrait for the hall. ...I laughed on the third one. Don't look at the third one."],
		"face": ["bright", "A face? I don't know any faces. ...Oh. That one. That's a good one. I'm doing yours."],
		"look": ["flustered", "Look at me? In the booth? With the flash? ...It's going to be four pictures of me blushing."]},
	"delia": {"serious": ["bright", "Serious. Chin up, like the conductors in the hall portraits. ...You've made me laugh. It's ruined. It's perfect."],
		"face": ["flustered", "I don't pull faces. ...Very well. One. A small one. ...That wasn't small."],
		"look": ["flustered", "Oh. You're looking at me, not the lens. All four of them will show that."]},
	"clem": {"serious": ["neutral", "Serious. Spy face. Still got it. ...Third one I cracked. Your fault."],
		"face": ["bright", "Faces. Finally, a challenge. ...You'll never top that. Nobody tops that."],
		"look": ["flustered", "Hey. The lens is that way. ...Fine. Don't. I'm keeping the one where I noticed."]},
	"mara": {"serious": ["bright", "Serious! Grr! ...I laughed. I always laugh at grr. You did too!"],
		"face": ["bright", "FACES! YES! ...I think I broke the machine. No, it's fine. It's just scared."],
		"look": ["flustered", "Okay, I'll be still and you look at me and... oh. Oh, that's a lot. That's four very still pictures."]},
	"charlotte": {"serious": ["neutral", "Serious. Witch face. Very stern. ...The fourth one, I'm laughing. You made a noise. I heard it."],
		"face": ["bright", "Faces? I do a very good goat. The academy goat. ...That's the one. That's going in the jar."],
		"look": ["flustered", "The lens is over there. ...You're not looking at the lens. Four pictures of me going red. Hmph. Keep them."]},
}


static func count(save: Dictionary, id: String) -> int:
	return int((save.get("booth", {}) as Dictionary).get(id, 0))


static func steps(save: Dictionary, id: String, place: String) -> Array:
	if place != PLACE or not INTRO.has(id) or count(save, id) >= MAX:
		return []
	var n := count(save, id) + 1
	var b: Dictionary = save.get("booth", {})
	b[id] = n
	save["booth"] = b
	Album.add(save, id, "booth_%d" % n, "Photo booth strip with %s, at the Lantern Market" % D.CAST[id].name)
	var out: Array = []
	if n == 1:
		out.append(["n", "Between the stalls, a photo booth: a velvet curtain, a little stool for two, four flashes for one coin."])
		out.append(["s", "bright", INTRO[id]])
	else:
		out.append(["n", "Back at the photo booth. %s already has the coin out." % D.CAST[id].name])
	var ch: Array = []
	for k in 3:
		var r: Array = REPLY[id][KEYS[k]]
		ch.append([POSES[k], 1, [["s", r[0], r[1]], ["n", "The strip slides out, still warm: four little squares of the two of you. It goes in the album."]]])
	out.append(["c", ch])
	return out
