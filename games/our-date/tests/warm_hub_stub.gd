extends RefCounted
## Stand-in evening data for the hub tests, so a room can be drawn before its person is in the game.

const OWN := {
	"clem": [["board", "The board", "A room that heckles back: bad jokes, fresh chalk, the marks going up."], ["places", "New places", "Somewhere she's never been. On a ship, that can be the next corridor."]],
	"delia": [["batch", "The batch", "A full batch, started and finished."], ["table", "Rosa's table", "Over, under, breathe. The plait she stopped making."]],
	"charlotte": [["mana", "Mana", "She runs out halfway through a sentence."], ["flame", "The small flame", "Small. On purpose. It takes a calm evening."]],
	"mara": [["still", "Still minutes", "Sitting still without it getting crowded."], ["letters", "Letters to Nadir", "She writes every port. Two straight lines come back."]],
	"wilhelm": [["hands", "Useful hands", "A hinge, a valve, a crate."], ["gentle", "Gentleness", "Big hands holding something small."]],
	"martin": [["quiet", "Quiet", "An hour where nobody kneels."], ["flock", "Flock", "His people looked after."]],
	"matilda": [["orders", "Orders done", "Her duty roster, ticked off."], ["kit", "Kit in order", "Ready means calm."]],
	"aria": [["timeoff", "Time off", "An evening the Hall doesn't get."], ["notes", "Treaty notes", "Four hours of paperwork a night."]],
}
const NAMES := {"clem": "Clem", "delia": "Delia", "charlotte": "Charlotte", "mara": "Mara", "wilhelm": "Wilhelm", "martin": "Martin", "matilda": "Matilda", "aria": "Aria"}
const MINI := {"clem": ["Last Orders", "Pour the crew's drinks with Clem at the galley counter"], "delia": ["Over, Under", "Plait the festival loaf with Delia"],
	"charlotte": ["Small On Purpose", "Keep a small flame steady with Charlotte"], "mara": ["Gerald's Rhythm", "Find the sandbag's swing with Mara"],
	"wilhelm": ["Two Cups", "Make chamomile with Wilhelm"], "martin": ["Sure Things", "Play Martin at higher-or-lower"],
	"matilda": ["Hold Still", "Let Matilda teach you to pick a lock"], "aria": ["In Step", "Dance with Aria on the shore"]}
const CARE := {"clem": ["The galley rush", "Chairs up"], "delia": ["Rosa's order", "No second rise"], "charlotte": ["The flickering ward", "Charging"], "mara": ["Patch day", "Between punches"],
	"wilhelm": ["The squeaky hinge list", "Sit, Wilhelm"], "martin": ["Sermon by lamplight", "House rules: sit"], "matilda": ["Kit inspection", "Stand down"], "aria": ["Two pens, one pile", "Sit. Stay."]}


static func fonts() -> Dictionary:
	return {"title": load("res://assets/fonts/Cinzel.ttf"), "body": load("res://assets/fonts/Nunito.ttf"), "hand": load("res://assets/fonts/Caveat.ttf")}


static func ctx(id: String, open: bool, values: Dictionary = {}) -> Dictionary:
	var v := {"rest": 82 if open else 38, "closeness": 88 if open else 46, "own0": 76 if open else 22, "own1": 64 if open else 58, "intimacy": 66 if open else 12}
	for k in values:
		v[k] = values[k]
	var own: Array = OWN[id]
	var needs := [
		{"key": "rest", "label": "Rest", "shared": true, "blurb": "A morning with nothing to open.", "value": v.rest},
		{"key": "closeness", "label": "Closeness", "shared": true, "blurb": "An evening that is only the two of you.", "value": v.closeness},
		{"key": own[0][0], "label": own[0][1], "shared": false, "blurb": own[0][2], "value": v.own0},
		{"key": own[1][0], "label": own[1][1], "shared": false, "blurb": own[1][2], "value": v.own1},
		{"key": "intimacy", "label": "Intimacy", "shared": true, "blurb": "Nights together. It grows when you share one and fades a little when you don't.", "value": v.intimacy},
	]
	var figs := {}
	for m in ["neutral", "bright", "flustered", "dozing"]:
		figs[m] = "res://assets/figures/%s_%s.png" % [id, m]
	return {
		"id": id, "room": id, "name": NAMES[id], "color": "#c0584a", "player": "Robin", "hearts": 13 if open else 6,
		"places": [
			{"id": "galley", "name": "The Galley", "line": "One lamp on. The kettle is still warm.", "fav": id == "clem"},
			{"id": "bridge", "name": "The Bridge", "line": "Moored at the resort pier for the night. The stars do all the work.", "fav": false},
			{"id": "dock", "name": "The Dock", "line": "Loading doors open onto the pier. Somebody left barley on a crate.", "fav": id == "mara"},
			{"id": "hall", "name": "The Summoning Hall", "line": "After hours. The banners hum low.", "fav": id == "charlotte"},
			{"id": "shore", "name": "Halcyon Shore", "line": "Two moons, warm sand, no shifts.", "fav": id == "delia"}],
		"help": CARE[id][0], "rest": CARE[id][1],
		"mini": {"name": MINI[id][0], "label": MINI[id][1], "used": false},
		"needs": needs,
		"gate": {"open": open, "has": open, "ended": false, "night": 3, "max": 10, "conds": [
			["Rest", v.rest >= 50, "She yawns in the middle of a punchline and doesn't notice. 'I'd fall asleep on you. Lovingly. Mid-sentence. Let me close up early one night first.'"],
			["Closeness", v.closeness >= 60, "'I'd like a whole evening of you first.'"],
			["Their life", v.own0 >= 45 and v.own1 >= 45, "'Help me wake the room up first?'"]]},
		"outfits": ["festival-best"] if open else [], "outfit": "", "outfit_labels": {"festival-best": "Festival Best"},
		"figures": figs,
	}
