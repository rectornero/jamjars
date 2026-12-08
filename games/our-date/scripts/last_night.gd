extends RefCounted
## The last night of shore leave: one overall ending for the whole leave, after LEAVE_NIGHTS evenings.
## Picked from how each route ended. {who} is the person you were closest to, {name} is you.

const LEAVE_NIGHTS := 30   # Nero 17:29: 10 opportunities per story need room; was 14 (card 16:45)
const ORDER := ["together", "busy", "slow", "friends", "pigeon"]

const NAMES := {
	"together": "Someone to Come Home To",
	"busy": "A Very Busy Shore Leave",
	"slow": "Slow Burn",
	"friends": "Good Company",
	"pigeon": "The Pigeon's Plus-One",
}

const HINTS := {
	"together": "Stay the night with exactly one person.",
	"busy": "Stay the night with more than one person. The crew will notice.",
	"slow": "Say goodnight at the door, and mean 'not yet'.",
	"friends": "End a route as friends, and nothing more.",
	"pigeon": "Finish no route at all before the leave runs out.",
}

const OPEN := [
	["n", "The last night of shore leave. Lanterns all along Halcyon Shore, steam rising off the springs up the hill, and the whole crew pretending very hard not to watch anyone."],
	["n", "Tomorrow the Contrary lifts off. Tonight nobody is on duty, not even the Pigeon."],
]

## One line per dateable character for the together ending.
const TOGETHER_LINE := {
	"aria": "I asked for the whole night off tomorrow too. I said it with the word. Two letters, then 'thank you'. Come home with me, {name}. Home's the ship. You know what I mean.",
	"matilda": "Seven years, I always knew where the exits were. I've stopped checking. That's your fault. Keep it your fault.",
	"wilhelm": "I bought a third cup. In case. ...No. Not in case. For the morning. For all the mornings, if you want them.",
	"martin": "Twenty years of everyone else's secrets. Here's mine: I'd have bet everything on you. I did, actually. Sure thing.",
	"clem": "Your tab's open. I'm not closing it. I'm never closing it. Come home with me, {name}. The ship, the back rooms, a little bar with a little sign, wherever there's a stool with your name on it. You know what I mean.",
	"delia": "Thirty-nine chimes for the crew, and one extra. The extra one was always you. Come home with me, {name}. The ship, the Gardens, wherever there's a bench by a fountain with room on it. You know what I mean.",
	"charlotte": "It's still lit. I didn't check it once. Come with me, {name}, the ship, the hill, a classroom with a bucket in it. Wherever I'm exactly the right size. You know what I mean.",
	"mara": "I asked first. I always ask first. So, {name}: come home with me? The ship, Dimwick, a gym with a leaky roof, wherever there's a mat next to mine. You know what I mean.",
}

const STEPS := {
	"together": [
		["n", "{who} finds you at the end of the jetty, two drinks in hand, and doesn't bother pretending it's an accident."],
		["s", "bright", "There you are. I told the others I was getting some air. Nobody believed me. Laura applauded."],
		["s", "flustered", "{line}"],
		["c", [
			["'Yes. All of them.'", 0, [["s", "flustered", "...Good. That's settled, then. Sit down before my knees give out."]]],
			["Kiss {who} instead of answering", 0, [["n", "Somewhere behind you, the crew cheers. The Pigeon, for once, does not look away."]]],
			["'Only if I get the good pillow'", 0, [["s", "bright", "Negotiable. Everything is negotiable. Except you. You're staying."]]]]],
		["n", "The ship's log for the last night has one line in it, in two different handwritings: 'Shore leave over. Not the rest.'"],
	],
	"busy": [
		["n", "The crew's farewell dinner on the resort terrace. Someone has arranged the seating. Someone has arranged it so that everyone you stayed the night with is at your table."],
		["s", "neutral", "So. Lovely evening. Lovely shore leave. Pass the salt, {name}."],
		["n", "Several people reach for the salt at once. Nobody lets go."],
		["n", "The Interstellar Pigeon lands in the middle of the table and drops a tiny ship's log in front of you. On the cover, in surprisingly neat handwriting: COMPLICATIONS, VOL. 1."],
		["c", [
			["'I can explain'", 0, [["s", "flustered", "Can you? Can you really? ...Go on, then. We've got all night. We've got a whole voyage, actually."]]],
			["Raise a toast to a very good shore leave", 0, [["n", "There's a pause. Then, one by one, everyone at the table raises a glass. Grudgingly. Fondly. It's a crew, after all."]]],
			["Hide behind the Pigeon", 0, [["n", "The Pigeon steps aside. The Pigeon is not on your side. The Pigeon has never been on anyone's side."]]]]],
		["n", "Ship's log, last night of shore leave: 'Nothing to report.' Underneath, in five different hands: 'EVERYTHING to report.'"],
	],
	"slow": [
		["n", "{who} walks you to the gangway at midnight. Neither of you is in a hurry. Neither of you says why."],
		["s", "neutral", "We said goodnight at the door, that time. I keep thinking about the door."],
		["s", "flustered", "Next shore leave. Ask me again. I'll have a better answer ready. I've been practising it. Badly."],
		["c", [
			["'I'll ask on the first evening'", 0, [["s", "bright", "The first evening. Write it in the log. In ink."]]],
			["Kiss {who} goodnight again, slower", 0, [["s", "flustered", "...That's not fair. That's cheating. Do that on the first evening too."]]],
			["'No rush. I'm not going anywhere'", 0, [["s", "neutral", "We're literally going somewhere tomorrow. ...But I know what you mean. Me neither."]]]]],
		["n", "Ship's log: 'Shore leave over. To be continued.' Somebody has drawn a very small heart, then tried to rub it out, then given up."],
	],
	"friends": [
		["n", "The farewell bonfire on Halcyon Shore. {who} saves you a seat on the log and hands you a skewer of something mostly charred."],
		["s", "bright", "Good shore leave. Really good. I didn't think I'd say that, and here I am, saying it."],
		["s", "neutral", "Whatever happens out there, you've got a friend on this ship. That's not nothing. On the Contrary, it's nearly everything."],
		["c", [
			["'Same time next shore leave?'", 0, [["s", "bright", "Same time. Same log. Bring better skewers."]]],
			["Bump shoulders and watch the fire", 0, [["n", "You stay until the fire is embers and the stars are doing most of the work."]]]]],
		["n", "Ship's log, last night of shore leave: 'Good company. Ten out of ten. Would dock again.'"],
	],
	"pigeon": [
		["n", "The last night of shore leave. Everyone has somewhere to be. You have a bench on the boardwalk, a bag of crumbs, and a visitor."],
		["n", "The Interstellar Pigeon lands beside you. It looks at the crumbs. It looks at you. It looks back at the crumbs."],
		["c", [
			["Share the crumbs", 0, [["n", "The Pigeon accepts. It sits closer. It is, against all odds, a lovely evening."]]],
			["'Don't tell anyone about this'", 0, [["n", "The Pigeon makes no promises. The Pigeon has never made a promise in its life."]]]]],
		["n", "From the ship, {who} waves at you, then at the Pigeon, then seems to think better of it and just waves at you."],
		["n", "Ship's log: 'Shore leave over. Crew member {name} spent the final night with the ship's mascot. No further questions.' Next time, ask someone out sooner. There's always a next shore leave."],
	],
}


## Decide the overall ending from how routes ended. Returns [key, who_id].
static func pick(ended: Dictionary, hearts: Dictionary, order: Array) -> Array:
	var stays: Array = []
	var doors: Array = []
	var friends: Array = []
	for id in order:
		match String(ended.get(id, "")):
			"stay": stays.append(id)
			"door": doors.append(id)
			"friends": friends.append(id)
	var top := func(ids: Array) -> String:
		var best: String = ids[0]
		for i in ids:
			if int(hearts.get(i, 0)) > int(hearts.get(best, 0)):
				best = i
		return best
	if stays.size() == 1:
		return ["together", stays[0]]
	if stays.size() > 1:
		return ["busy", top.call(stays)]
	if not doors.is_empty():
		return ["slow", top.call(doors)]
	if not friends.is_empty():
		return ["friends", top.call(friends)]
	return ["pigeon", top.call(order)]


static func scene(key: String, who_id: String, who_name: String) -> Dictionary:
	var steps: Array = []
	for st in OPEN + STEPS[key]:
		steps.append(_fill(st, who_id, who_name))
	return {"title": "The last night of shore leave", "steps": steps}


static func _fill(st, who_id: String, who_name: String):
	if st is String:
		return st.replace("{who}", who_name).replace("{line}", TOGETHER_LINE.get(who_id, ""))
	if st is Array:
		var out: Array = []
		for x in st:
			out.append(_fill(x, who_id, who_name))
		return out
	return st
